import 'dart:async';
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/catalog_sync/catalog_providers.dart';
import '../../core/database/catalog/catalog_lookup.dart';
import '../../core/database/user/user_database.dart';
import '../../core/l10n/l10n.dart';
import '../../core/providers.dart';
import '../../core/router/app_router.dart';
import '../../core/scryfall/scryfall_links.dart';
import '../../core/settings/settings.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/add_to_sheet.dart';
import '../../shared/widgets/card_image.dart';
import '../cards_search/data/card_search_repository.dart';
import '../cards_search/data/search_query.dart';
import 'data/scan_parser.dart';

/// Scanner: inquadra una carta, l'OCR legge set e numero (o il nome) e la riconosce nel
/// catalogo locale. Funziona offline: ML Kit gira sul dispositivo.
class ScannerScreen extends ConsumerStatefulWidget {
  const ScannerScreen({super.key});

  @override
  ConsumerState<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends ConsumerState<ScannerScreen> with WidgetsBindingObserver {
  CameraController? _camera;
  final _recognizer = TextRecognizer(script: TextRecognitionScript.latin);
  bool _scanning = true;
  bool _busy = false;
  bool _torch = false;
  String? _error;
  CatalogCard? _found;

  /// Cosa ha letto l'ultimo scatto (mostrato sotto le istruzioni, utile per capire perché
  /// una carta non viene riconosciuta).
  String? _status;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initCamera();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _scanning = false;
    _camera?.dispose();
    _recognizer.close();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive) {
      _camera?.dispose();
      _camera = null;
    } else if (state == AppLifecycleState.resumed && _camera == null) {
      _initCamera();
    }
  }

  Future<void> _initCamera() async {
    try {
      final cameras = await availableCameras();
      final back = cameras.where((c) => c.lensDirection == CameraLensDirection.back).firstOrNull ?? cameras.first;
      // Risoluzione massima: il codice del set e il numero sono scritti molto piccoli.
      final controller = CameraController(back, ResolutionPreset.max, enableAudio: false);
      await controller.initialize();
      await controller.setFlashMode(FlashMode.off);
      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() {
        _camera = controller;
        _error = null;
      });
      _loop();
    } on CameraException catch (e) {
      if (mounted) setState(() => _error = e.description ?? e.code);
    }
  }

  /// Ciclo di scansione: scatta, legge il testo, cerca la carta; si ferma quando la trova.
  Future<void> _loop() async {
    while (mounted && _scanning && _found == null) {
      final camera = _camera;
      if (camera == null || !camera.value.isInitialized) return;
      if (!_busy) await _scanOnce(camera);
      await Future<void>.delayed(const Duration(milliseconds: 250));
    }
  }

  Future<void> _scanOnce(CameraController camera) async {
    _busy = true;
    XFile? shot;
    try {
      shot = await camera.takePicture();
      final text = await _recognizer.processImage(InputImage.fromFilePath(shot.path));
      // Righe in ordine di lettura: dall'alto in basso, poi da sinistra a destra.
      final lines = [
        for (final block in text.blocks)
          for (final line in block.lines) line,
      ]..sort((a, b) {
          final dy = a.boundingBox.top.compareTo(b.boundingBox.top);
          return dy != 0 ? dy : a.boundingBox.left.compareTo(b.boundingBox.left);
        });
      final candidate = parseScanText([for (final l in lines) l.text]);
      final card = await _resolve(candidate);
      if (!mounted) return;
      if (card != null) {
        HapticFeedback.heavyImpact();
        setState(() {
          _found = card;
          _status = null;
        });
      } else {
        setState(() => _status = _describe(candidate, lines.isEmpty));
      }
    } catch (e) {
      // Scatto o OCR falliti: si riprova al giro successivo, mostrando l'errore.
      if (mounted) setState(() => _status = context.l10n.scannerError('$e'));
    } finally {
      if (shot != null) {
        try {
          await File(shot.path).delete();
        } catch (_) {}
      }
      _busy = false;
    }
  }

  Future<CatalogCard?> _resolve(ScanCandidate c) async {
    final handle = await ref.read(catalogProvider.future);
    if (handle == null) return null;
    for (final (set, number) in c.pairs) {
      final card = await handle.db.cardBySetNumber(set, number);
      if (card != null) return card;
    }
    final title = c.title;
    if (title == null || title.length < 4) return null;
    final exact = await handle.db.cardByName(title);
    if (exact != null) return exact;
    // Nome letto con qualche errore: ricerca per sottostringa, solo se il risultato è unico.
    final results = await CardSearchRepository(handle.db).page(SearchQuery(text: title), 0);
    if (results.length != 1) return null;
    return (await handle.db.cardsByUuid([results.single.scryfallUuid]))[results.single.scryfallUuid];
  }

  String _describe(ScanCandidate c, bool noText) {
    final l10n = context.l10n;
    if (noText) return l10n.scannerNoText;
    final parts = [
      if (c.hasSetNumber) '${c.setCode!.toUpperCase()} ${c.collectorNumber}',
      if (c.title != null) '«${c.title}»',
    ];
    return parts.isEmpty ? l10n.scannerNoCode : l10n.scannerReadNotFound(parts.join(' · '));
  }

  void _continue() {
    setState(() => _found = null);
    _loop();
  }

  CardRef _refOf(CatalogCard c) =>
      CardRef(scryfallUuid: c.scryfallUuid, oracleUuid: c.oracleUuid, setCode: c.setCode, collectorNumber: c.collectorNumber);

  Future<void> _addTo(ListKind kind, String message) async {
    final card = _found;
    if (card == null) return;
    HapticFeedback.mediumImpact();
    await ref.read(userDatabaseProvider).addOneToSystemList(kind, _refOf(card));
    if (mounted) {
      showAddedSnackBar(context, message);
      _continue();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final camera = _camera;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          if (camera != null && camera.value.isInitialized)
            Center(child: CameraPreview(camera))
          else if (_error != null)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Text(l10n.cameraError(_error!), textAlign: TextAlign.center, style: const TextStyle(color: Colors.white)),
              ),
            )
          else
            const Center(child: CircularProgressIndicator()),
          const _GuideOverlay(),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Row(
                children: [
                  IconButton.filled(
                    style: IconButton.styleFrom(backgroundColor: Colors.black54),
                    onPressed: () => context.pop(),
                    icon: const Icon(Icons.close_rounded, color: Colors.white),
                  ),
                  const Spacer(),
                  IconButton.filled(
                    style: IconButton.styleFrom(backgroundColor: Colors.black54),
                    onPressed: camera == null
                        ? null
                        : () async {
                            _torch = !_torch;
                            await camera.setFlashMode(_torch ? FlashMode.torch : FlashMode.off);
                            setState(() {});
                          },
                    icon: Icon(_torch ? Icons.flash_on_rounded : Icons.flash_off_rounded, color: Colors.white),
                  ),
                ],
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: _found == null
                      ? Container(
                          key: const ValueKey('hint'),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(12)),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(l10n.scannerInstructions, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white)),
                              if (_status != null) ...[
                                const SizedBox(height: 6),
                                Text(
                                  _status!,
                                  textAlign: TextAlign.center,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(color: Colors.white.withValues(alpha: 0.65), fontSize: 12),
                                ),
                              ],
                            ],
                          ),
                        )
                      : _ResultPanel(
                          key: ValueKey(_found!.scryfallUuid),
                          card: _found!,
                          onCollection: () => _addTo(ListKind.collection, l10n.addedToCollection),
                          onWishlist: () => _addTo(ListKind.wishlist, l10n.addedToWishlist),
                          onAddTo: () => showAddToSheet(
                            context,
                            card: _refOf(_found!),
                            cardName: _found!.displayName(italian: ref.read(settingsProvider).cardLanguage == AppLanguage.it),
                          ),
                          onOpen: () => context.push(Routes.card(_found!.oracleId, printingId: _found!.printingId)),
                          onRetry: _continue,
                        ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Riquadro guida con le proporzioni di una carta; l'esterno è scurito.
class _GuideOverlay extends StatelessWidget {
  const _GuideOverlay();

  @override
  Widget build(BuildContext context) => const IgnorePointer(child: CustomPaint(painter: _GuidePainter(), size: Size.infinite));
}

class _GuidePainter extends CustomPainter {
  const _GuidePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final width = size.width * 0.78;
    final height = (width / kCardAspectRatio).clamp(0.0, size.height * 0.7);
    final hole = RRect.fromRectAndRadius(
      Rect.fromCenter(center: size.center(Offset.zero), width: height * kCardAspectRatio, height: height),
      Radius.circular(width * 0.05),
    );
    final shade = Path.combine(
      PathOperation.difference,
      Path()..addRect(Offset.zero & size),
      Path()..addRRect(hole),
    );
    canvas.drawPath(shade, Paint()..color = Colors.black.withValues(alpha: 0.45));
    canvas.drawRRect(
      hole,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = Colors.white.withValues(alpha: 0.8),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _ResultPanel extends ConsumerWidget {
  const _ResultPanel({
    super.key,
    required this.card,
    required this.onCollection,
    required this.onWishlist,
    required this.onAddTo,
    required this.onOpen,
    required this.onRetry,
  });

  final CatalogCard card;
  final VoidCallback onCollection;
  final VoidCallback onWishlist;
  final VoidCallback onAddTo;
  final VoidCallback onOpen;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final locale = Localizations.localeOf(context);
    final italian = ref.watch(settingsProvider).cardLanguage == AppLanguage.it;

    return Material(
      color: theme.colorScheme.surface,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            InkWell(
              onTap: onOpen,
              child: Row(
                children: [
                  SizedBox(width: 56, child: CardImage(scryfallUuid: card.scryfallUuid, name: '', size: ScryfallImageSize.small)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(card.displayName(italian: italian),
                            maxLines: 2, overflow: TextOverflow.ellipsis, style: theme.textTheme.titleMedium),
                        Text('${card.setName ?? card.setCode.toUpperCase()} · #${card.collectorNumber}',
                            style: TextStyle(color: muted, fontSize: 12)),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(formatEuro(card.priceCents ?? card.foilPriceCents, locale),
                          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700).tabular),
                      if (card.priceCents != null && card.foilPriceCents != null)
                        Text('${l10n.priceFoil} ${formatEuro(card.foilPriceCents, locale)}',
                            style: TextStyle(color: muted, fontSize: 12).tabular),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: onCollection,
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: Text(l10n.addCollection),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FilledButton.tonalIcon(
                  onPressed: onWishlist,
                  icon: const Icon(Icons.star_outline_rounded, size: 18),
                  label: Text(l10n.addWishlist),
                ),
              ),
            ]),
            const SizedBox(height: 4),
            Row(children: [
              TextButton.icon(onPressed: onAddTo, icon: const Icon(Icons.playlist_add_rounded), label: Text(l10n.addToDeck)),
              const Spacer(),
              TextButton.icon(onPressed: onRetry, icon: const Icon(Icons.refresh_rounded), label: Text(l10n.scanAgain)),
            ]),
          ],
        ),
      ),
    );
  }
}
