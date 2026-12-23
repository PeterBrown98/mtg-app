import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../core/catalog_sync/catalog_providers.dart';
import '../../core/database/catalog/catalog_lookup.dart';
import '../../core/l10n/l10n.dart';
import '../../core/router/app_router.dart';
import '../../core/settings/settings.dart';
import 'data/web_card_link.dart';
import 'widgets/web_card_sheet.dart';

/// Browser integrato minimale: indietro, copia URL, apri nel browser di sistema, chiudi.
/// "Apri nel browser" è il ripiego per i siti che bloccano le WebView (es. Cloudflare).
/// Sulle pagine di una carta (EDHREC, Scryfall) compare il pulsante per aggiungerla a un mazzo.
class BrowserScreen extends ConsumerStatefulWidget {
  const BrowserScreen({super.key, required this.initialUri});
  final Uri initialUri;

  @override
  ConsumerState<BrowserScreen> createState() => _BrowserScreenState();
}

class _BrowserScreenState extends ConsumerState<BrowserScreen> {
  late final WebViewController _controller;
  double _progress = 0;
  String _title = '';
  late Uri _current = widget.initialUri;

  /// Carta riconosciuta nella pagina aperta e carte corrispondenti nel catalogo.
  WebCardLink? _link;
  List<CatalogCard> _cards = const [];

  void _setUrl(Uri uri) {
    setState(() => _current = uri);
    final link = WebCardLink.parse(uri);
    if (link == _link) return;
    setState(() {
      _link = link;
      _cards = const [];
    });
    if (link == null) return;
    () async {
      final handle = await ref.read(catalogProvider.future);
      if (handle == null) return;
      final cards = await link.resolve(handle.db);
      if (mounted && _link == link) setState(() => _cards = cards);
    }();
  }

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..enableZoom(true)
      ..setNavigationDelegate(NavigationDelegate(
        onProgress: (p) => mounted ? setState(() => _progress = p / 100) : null,
        onUrlChange: (change) {
          final url = change.url;
          if (url != null && mounted) _setUrl(Uri.parse(url));
          _allowPinchZoom();
        },
        onPageFinished: (_) async {
          _allowPinchZoom();
          final title = await _controller.getTitle();
          if (mounted) setState(() => _title = title ?? '');
        },
      ))
      ..loadRequest(widget.initialUri);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _setUrl(widget.initialUri);
    });
  }

  @override
  void didUpdateWidget(BrowserScreen old) {
    super.didUpdateWidget(old);
    // Nuovo link aperto mentre il browser era già aperto: si carica nella stessa pagina.
    if (widget.initialUri != old.initialUri) {
      _title = '';
      _setUrl(widget.initialUri);
      _controller.loadRequest(widget.initialUri);
    }
  }

  /// Molti siti per mobile bloccano lo zoom nel meta viewport (`user-scalable=no`,
  /// `maximum-scale=1`): lo si riscrive per permettere lo zoom con due dita.
  void _allowPinchZoom() {
    _controller.runJavaScript('''
      (function () {
        var content = 'width=device-width, initial-scale=1, minimum-scale=0.5, maximum-scale=5, user-scalable=yes';
        var metas = document.querySelectorAll('meta[name="viewport"]');
        if (metas.length === 0) {
          var m = document.createElement('meta');
          m.name = 'viewport';
          (document.head || document.documentElement).appendChild(m);
          metas = [m];
        }
        for (var i = 0; i < metas.length; i++) metas[i].setAttribute('content', content);
      })();
    ''').catchError((_) {});
  }

  void _close() => context.canPop() ? context.pop() : context.go(Routes.webHub);

  Future<void> _back() async {
    if (await _controller.canGoBack()) {
      await _controller.goBack();
    } else if (mounted) {
      _close();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(icon: const Icon(Icons.arrow_back_rounded), onPressed: _back),
          titleSpacing: 0,
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_title.isEmpty ? _current.host : _title,
                  maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
              Text(_current.host, maxLines: 1, style: TextStyle(fontSize: 12, color: muted)),
            ],
          ),
          actions: [
            IconButton(
              tooltip: l10n.copyUrl,
              icon: const Icon(Icons.link_rounded),
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: _current.toString()));
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.urlCopied)));
                }
              },
            ),
            IconButton(
              tooltip: l10n.openInBrowser,
              icon: const Icon(Icons.open_in_browser_rounded),
              onPressed: () => launchUrl(_current, mode: LaunchMode.externalApplication),
            ),
            IconButton(
              tooltip: l10n.close,
              icon: const Icon(Icons.close_rounded),
              onPressed: _close,
            ),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(2),
            child: AnimatedOpacity(
              opacity: _progress < 1 ? 1 : 0,
              duration: const Duration(milliseconds: 300),
              child: LinearProgressIndicator(value: _progress, minHeight: 2),
            ),
          ),
        ),
        floatingActionButton: _cards.isEmpty
            ? null
            : FloatingActionButton.extended(
                onPressed: () => showWebCardSheet(context, cards: _cards),
                icon: const Icon(Icons.playlist_add_rounded),
                label: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 200),
                  child: Text(
                    l10n.webAddCard(_cards
                        .map((c) => c.displayName(italian: ref.watch(settingsProvider).cardLanguage == AppLanguage.it))
                        .join(' + ')),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
        body: WebViewWidget(controller: _controller),
      ),
    );
  }
}
