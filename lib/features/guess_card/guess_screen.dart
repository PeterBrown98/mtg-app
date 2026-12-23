import 'dart:async';
import 'dart:ui' show ImageFilter;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/database/catalog/catalog_constants.dart';
import '../../core/l10n/l10n.dart';
import '../../core/router/app_router.dart';
import '../../core/scryfall/scryfall_links.dart';
import '../../core/settings/settings.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/card_image.dart';
import '../../shared/widgets/mana_symbols.dart';
import '../../shared/widgets/placeholder_view.dart';
import '../cards_search/data/search_query.dart';
import '../cards_search/search_labels.dart';
import '../cards_search/search_providers.dart';
import 'data/guess_logic.dart';
import 'guess_providers.dart';
import 'widgets/guess_settings_sheet.dart';

/// Colori delle caselle degli indizi (uguali in tutti i temi, come rialzi e ribassi).
abstract final class GuessColors {
  static const match = Color(0xFF23915A);
  static const close = Color(0xFFC08A1E);
  static const miss = Color(0xFF7C2F3B);
}

/// Minigioco: indovina la carta nascosta con gli indizi sulle caratteristiche.
class GuessScreen extends ConsumerStatefulWidget {
  const GuessScreen({super.key});

  @override
  ConsumerState<GuessScreen> createState() => _GuessScreenState();
}

class _GuessScreenState extends ConsumerState<GuessScreen> {
  final _input = TextEditingController();
  final _focus = FocusNode();
  Timer? _debounce;
  String _text = '';

  @override
  void dispose() {
    _debounce?.cancel();
    _input.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _onChanged(String v) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 80), () => setState(() => _text = v.trim()));
  }

  Future<void> _guess(int oracleId) async {
    final ok = await ref.read(guessGameProvider.notifier).guess(oracleId);
    if (!ok) return;
    HapticFeedback.lightImpact();
    _input.clear();
    setState(() => _text = '');
    final session = ref.read(guessGameProvider).value?.session;
    if (session?.won ?? false) HapticFeedback.heavyImpact();
    if (session?.finished ?? false) _focus.unfocus();
  }

  Future<void> _giveUp() async {
    final l10n = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.guessGiveUp),
        content: Text(l10n.guessGiveUpConfirm),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l10n.cancel)),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(l10n.guessGiveUp)),
        ],
      ),
    );
    if (ok ?? false) {
      _focus.unfocus();
      await ref.read(guessGameProvider.notifier).giveUp();
    }
  }

  Future<void> _newGame() async {
    _input.clear();
    setState(() => _text = '');
    await ref.read(guessGameProvider.notifier).newGame();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final game = ref.watch(guessGameProvider);
    final session = game.value?.session;
    final italian = ref.watch(settingsProvider).cardLanguage == AppLanguage.it;
    final playing = session != null && !session.finished;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.guessTitle),
        actions: [
          IconButton(
            tooltip: l10n.guessHelpTitle,
            icon: const Icon(Icons.help_outline_rounded),
            onPressed: () => showGuessHelp(context),
          ),
          IconButton(
            tooltip: l10n.guessStatsTitle,
            icon: const Icon(Icons.leaderboard_outlined),
            onPressed: () => showGuessStats(context),
          ),
          IconButton(
            tooltip: l10n.guessSettingsTitle,
            icon: const Icon(Icons.tune_rounded),
            onPressed: () async {
              final restart = await showGuessSettingsSheet(context);
              if (restart ?? false) await _newGame();
            },
          ),
          PopupMenuButton<String>(
            onSelected: (v) => v == 'new' ? _newGame() : _giveUp(),
            itemBuilder: (_) => [
              PopupMenuItem(value: 'new', child: Text(l10n.guessNewGame)),
              if (playing) PopupMenuItem(value: 'giveUp', child: Text(l10n.guessGiveUp)),
            ],
          ),
        ],
      ),
      body: switch (game) {
        AsyncData(value: GuessGameState(session: null)) => PlaceholderView(
            icon: Icons.filter_alt_off_outlined,
            message: l10n.guessEmptyPool,
          ),
        AsyncError(:final error) => PlaceholderView(icon: Icons.error_outline_rounded, message: '$error'),
        _ when session == null => const Center(child: CircularProgressIndicator()),
        _ => Column(
            children: [
              if (playing)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                  child: TextField(
                    controller: _input,
                    focusNode: _focus,
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: l10n.guessInputHint,
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: _text.isEmpty
                          ? null
                          : IconButton(
                              icon: const Icon(Icons.close_rounded),
                              onPressed: () {
                                _input.clear();
                                setState(() => _text = '');
                              },
                            ),
                    ),
                    onChanged: _onChanged,
                  ),
                ),
              Expanded(
                child: Stack(
                  children: [
                    ListView(
                      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                      children: [
                        if (session.finished)
                          _EndPanel(session: session, italian: italian, onNewGame: _newGame)
                        else
                          _HintsPanel(session: session, italian: italian),
                        const SizedBox(height: 12),
                        if (session.guesses.isEmpty && !session.finished)
                          Padding(
                            padding: const EdgeInsets.all(12),
                            child: Text(
                              l10n.guessFirstGuess,
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
                            ),
                          ),
                        for (final (i, g) in session.guesses.indexed.toList().reversed)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: GuessRow(
                              key: ValueKey(g.oracleId),
                              number: i + 1,
                              guess: g,
                              feedback: compareCards(g, session.target),
                              italian: italian,
                              correct: g.oracleId == session.target.oracleId,
                            ),
                          ),
                      ],
                    ),
                    if (playing && _text.length >= 2)
                      _Suggestions(
                        text: _text,
                        italian: italian,
                        guessed: {for (final g in session.guesses) g.oracleId},
                        onPick: _guess,
                      ),
                  ],
                ),
              ),
            ],
          ),
      },
    );
  }
}

// ------------------------------------------------------------------ suggerimenti

class _Suggestions extends ConsumerWidget {
  const _Suggestions({required this.text, required this.italian, required this.guessed, required this.onPick});
  final String text;
  final bool italian;
  final Set<int> guessed;
  final ValueChanged<int> onPick;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final results = ref.watch(searchPageProvider(SearchQuery(text: text, italian: italian), 0)).value;
    if (results == null || results.isEmpty) return const SizedBox.shrink();
    return Positioned(
      left: 16,
      right: 16,
      top: 0,
      child: Material(
        elevation: 8,
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 340),
          child: ListView(
            shrinkWrap: true,
            padding: EdgeInsets.zero,
            children: [
              for (final c in results.take(10))
                ListTile(
                  dense: true,
                  enabled: !guessed.contains(c.oracleId),
                  leading: SizedBox(
                    width: 30,
                    child: CardImage(scryfallUuid: c.scryfallUuid, name: '', size: ScryfallImageSize.small),
                  ),
                  title: Text(c.displayName(italian: italian), maxLines: 1, overflow: TextOverflow.ellipsis),
                  subtitle: guessed.contains(c.oracleId) ? Text(l10n.guessAlready) : null,
                  trailing: ManaCost(c.manaCost, size: 13),
                  onTap: () => onPick(c.oracleId),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// ------------------------------------------------------------------ aiuti e fine partita

class _HintsPanel extends StatelessWidget {
  const _HintsPanel({required this.session, required this.italian});
  final GuessSession session;
  final bool italian;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final muted = scheme.onSurfaceVariant;
    final target = session.target;
    final next = session.missesToNextHint;
    final attempt = session.guesses.length + 1;
    final text = italian ? (target.textIt ?? target.text) : target.text;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: scheme.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.quiz_outlined, size: 18, color: scheme.primary),
              const SizedBox(width: 8),
              Text(
                session.maxAttempts == null
                    ? l10n.guessAttemptsUnlimited(attempt)
                    : l10n.guessAttempts(attempt, session.maxAttempts!),
                style: const TextStyle(fontWeight: FontWeight.w700).tabular,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  next == null ? '' : l10n.guessNextHint(next),
                  textAlign: TextAlign.end,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: muted, fontSize: 12),
                ),
              ),
            ],
          ),
          if (session.hintsUnlocked > 0) ...[
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (session.hasHint(GuessHint.art) && target.scryfallUuid != null)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: SizedBox(
                      width: 140,
                      height: 104,
                      child: ImageFiltered(
                        imageFilter: ImageFilter.blur(
                          sigmaX: session.artBlur,
                          sigmaY: session.artBlur,
                          tileMode: TileMode.decal,
                        ),
                        child: CachedNetworkImage(
                          imageUrl: scryfallImageUrl(target.scryfallUuid!, size: ScryfallImageSize.artCrop),
                          fit: BoxFit.cover,
                          errorWidget: (_, _, _) => ColoredBox(color: scheme.surfaceContainerHigh),
                        ),
                      ),
                    ),
                  ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (session.hasHint(GuessHint.manaCost)) ...[
                        Text(l10n.guessHintManaCost, style: TextStyle(color: muted, fontSize: 12)),
                        const SizedBox(height: 4),
                        if ((target.manaCost ?? '').isEmpty)
                          const Text('—')
                        else
                          ManaCost(target.manaCost, size: 18),
                        const SizedBox(height: 10),
                      ],
                      if (session.hasHint(GuessHint.firstLetter))
                        Text(
                          l10n.guessHintFirstLetter(target.displayName(italian: italian).characters.first.toUpperCase()),
                          style: TextStyle(color: scheme.primary, fontWeight: FontWeight.w700, fontSize: 15),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            if (session.hasHint(GuessHint.text) && (text ?? '').isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(l10n.guessHintText, style: TextStyle(color: muted, fontSize: 12)),
              const SizedBox(height: 4),
              OracleText(maskCardName(text!, target), style: const TextStyle(fontSize: 13.5, height: 1.35)),
            ],
          ],
        ],
      ),
    );
  }
}

class _EndPanel extends StatelessWidget {
  const _EndPanel({required this.session, required this.italian, required this.onNewGame});
  final GuessSession session;
  final bool italian;
  final VoidCallback onNewGame;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final target = session.target;
    final won = session.won;
    void open() => context.push(Routes.card(target.oracleId, printingId: target.printingId, base: Routes.home));

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: (won ? GuessColors.match : scheme.surfaceContainer).withValues(alpha: won ? 0.18 : 1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: won ? GuessColors.match : scheme.outline),
      ),
      child: Row(
        children: [
          if (target.scryfallUuid != null)
            GestureDetector(
              onTap: open,
              child: SizedBox(
                width: 120,
                child: CardImage(scryfallUuid: target.scryfallUuid!, name: target.displayName(italian: italian)),
              ),
            ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  won ? Icons.emoji_events_rounded : Icons.visibility_rounded,
                  color: won ? AppColors.warning : scheme.onSurfaceVariant,
                  size: 30,
                ),
                const SizedBox(height: 6),
                Text(
                  won ? l10n.guessWon(session.guesses.length) : l10n.guessLost,
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Text(
                  target.displayName(italian: italian),
                  style: TextStyle(color: scheme.onSurfaceVariant, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 14),
                FilledButton.icon(
                  onPressed: onNewGame,
                  icon: const Icon(Icons.refresh_rounded),
                  label: Text(l10n.guessNewGame),
                ),
                const SizedBox(height: 6),
                TextButton(onPressed: open, child: Text(l10n.guessOpenCard)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------------ riga di un tentativo

/// Un tentativo: nome della carta e otto caselle con gli indizi (due righe da quattro).
class GuessRow extends StatelessWidget {
  const GuessRow({
    super.key,
    required this.number,
    required this.guess,
    required this.feedback,
    required this.italian,
    required this.correct,
  });

  final int number;
  final GuessCard guess;
  final List<AttrFeedback> feedback;
  final bool italian;
  final bool correct;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    Widget tiles(Iterable<AttrFeedback> items) => Row(
          children: [
            for (final (i, f) in items.indexed) ...[
              if (i > 0) const SizedBox(width: 6),
              Expanded(child: GuessTile(feedback: f, card: guess, italian: italian)),
            ],
          ],
        );

    return Container(
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: correct ? GuessColors.match : scheme.outline, width: correct ? 2 : 1),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Text('$number', style: TextStyle(color: scheme.onSurfaceVariant, fontWeight: FontWeight.w700).tabular),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  guess.displayName(italian: italian),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                ),
              ),
              if (correct) const Icon(Icons.check_circle_rounded, color: GuessColors.match, size: 20),
            ],
          ),
          const SizedBox(height: 8),
          tiles(feedback.take(4)),
          const SizedBox(height: 6),
          tiles(feedback.skip(4)),
        ],
      ),
    );
  }
}

class GuessTile extends StatelessWidget {
  const GuessTile({super.key, required this.feedback, required this.card, required this.italian});
  final AttrFeedback feedback;
  final GuessCard card;
  final bool italian;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final (bg, fg) = switch (feedback.verdict) {
      Verdict.match => (GuessColors.match, Colors.white),
      Verdict.close => (GuessColors.close, Colors.white),
      Verdict.miss => (GuessColors.miss, Colors.white),
      Verdict.none => (scheme.surfaceContainerHighest, scheme.onSurfaceVariant),
    };
    final valueStyle = TextStyle(color: fg, fontWeight: FontWeight.w700, fontSize: 13, height: 1.1).tabular;

    Widget arrow(Direction d) => d == Direction.none
        ? const SizedBox.shrink()
        : Icon(d == Direction.higher ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded, size: 14, color: fg);

    Widget withArrow(String text) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [Text(text, style: valueStyle), arrow(feedback.direction)],
        );

    final Widget value = switch (feedback.attr) {
      GuessAttr.colors => Wrap(
          spacing: 1,
          runSpacing: 1,
          alignment: WrapAlignment.center,
          children: [
            if (card.colors == 0)
              const ManaSymbol('C', size: 15)
            else
              for (final c in MtgColor.values)
                if ((card.colors & c.bit) != 0) ManaSymbol(c.symbol, size: 15),
          ],
        ),
      GuessAttr.manaValue => withArrow('${card.manaValueInt}'),
      GuessAttr.types => Text(
          _typesLabel(l10n, card),
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: valueStyle.copyWith(fontSize: 11),
        ),
      GuessAttr.subtypes => Text(
          card.subtypes.isEmpty ? '—' : card.subtypes.join(', '),
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: valueStyle.copyWith(fontSize: 11),
        ),
      GuessAttr.rarity => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                l10n.rarityName(card.rarity),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: valueStyle.copyWith(fontSize: 11),
              ),
            ),
            arrow(feedback.direction),
          ],
        ),
      GuessAttr.year => withArrow(card.firstYear?.toString() ?? '—'),
      GuessAttr.powerToughness => card.isCreature
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(card.power ?? '?', style: valueStyle),
                arrow(feedback.direction),
                Text('/', style: valueStyle),
                Text(card.toughness ?? '?', style: valueStyle),
                arrow(feedback.direction2),
              ],
            )
          : Text('—', style: valueStyle),
      GuessAttr.popularity => withArrow(card.edhrecRank == null ? '—' : '#${card.edhrecRank}'),
    };

    return Container(
      height: 54,
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(9)),
      child: Column(
        children: [
          Text(
            guessAttrLabel(l10n, feedback.attr),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: fg.withValues(alpha: 0.8), fontSize: 9.5, fontWeight: FontWeight.w600),
          ),
          Expanded(child: Center(child: FittedBox(fit: BoxFit.scaleDown, child: value))),
        ],
      ),
    );
  }
}

String guessAttrLabel(AppLocalizations l10n, GuessAttr attr) => switch (attr) {
      GuessAttr.colors => l10n.guessAttrColors,
      GuessAttr.manaValue => l10n.guessAttrManaValue,
      GuessAttr.types => l10n.guessAttrTypes,
      GuessAttr.subtypes => l10n.guessAttrSubtypes,
      GuessAttr.rarity => l10n.guessAttrRarity,
      GuessAttr.year => l10n.guessAttrYear,
      GuessAttr.powerToughness => l10n.guessAttrPT,
      GuessAttr.popularity => l10n.guessAttrPopularity,
    };

/// Supertipi e tipi tradotti (es. "Leggendario Creatura").
String _typesLabel(AppLocalizations l10n, GuessCard card) {
  final known = {for (final t in CardType.values) t.typeLine: l10n.cardType(t)};
  final types = card.types.toList()
    ..sort((a, b) => (kGuessSupertypes.contains(a) ? 0 : 1).compareTo(kGuessSupertypes.contains(b) ? 0 : 1));
  return types.map((t) => known[t] ?? t).join(' ');
}

// ------------------------------------------------------------------ aiuto e statistiche

Future<void> showGuessHelp(BuildContext context) {
  final l10n = context.l10n;
  Widget legend(Color color, String text) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(children: [
          Container(width: 22, height: 22, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(6))),
          const SizedBox(width: 12),
          Expanded(child: Text(text)),
        ]),
      );
  return showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(l10n.guessHelpTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.guessHelpIntro),
            const SizedBox(height: 14),
            legend(GuessColors.match, l10n.guessHelpMatch),
            legend(GuessColors.close, l10n.guessHelpClose),
            legend(GuessColors.miss, l10n.guessHelpMiss),
            const SizedBox(height: 6),
            Text(l10n.guessHelpArrows),
            const SizedBox(height: 10),
            Text(l10n.guessHelpHints),
          ],
        ),
      ),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.close))],
    ),
  );
}

Future<void> showGuessStats(BuildContext context) => showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (_) => const _StatsSheet(),
    );

class _StatsSheet extends ConsumerWidget {
  const _StatsSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final stats = ref.watch(guessStatsProvider);
    final rate = stats.played == 0 ? 0 : (stats.won * 100 / stats.played).round();
    final rows = stats.distribution.keys.toList()..sort();
    final maxCount = [...stats.distribution.values, stats.lost, 1].reduce((a, b) => a > b ? a : b);

    Widget number(String value, String label) => Expanded(
          child: Column(children: [
            Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800).tabular),
            Text(label, style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 12)),
          ]),
        );

    Widget bar(String label, int count, Color color) => Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Row(children: [
            SizedBox(width: 44, child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600).tabular)),
            Expanded(
              child: Align(
                alignment: Alignment.centerLeft,
                child: FractionallySizedBox(
                  widthFactor: (count / maxCount).clamp(0.08, 1.0),
                  child: Container(
                    height: 22,
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(5)),
                    child: Text(
                      '$count',
                      style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700).tabular,
                    ),
                  ),
                ),
              ),
            ),
          ]),
        );

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.guessStatsTitle, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            Row(children: [
              number('${stats.played}', l10n.guessStatsPlayed),
              number('$rate%', l10n.guessStatsWinRate),
              number('${stats.streak}', l10n.guessStatsStreak),
              number('${stats.bestStreak}', l10n.guessStatsBest),
            ]),
            if (stats.played > 0) ...[
              const SizedBox(height: 20),
              Text(l10n.guessStatsDistribution, style: const TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 10),
              for (final n in rows) bar('$n', stats.distribution[n]!, GuessColors.match),
              if (stats.lost > 0) bar('✗', stats.lost, GuessColors.miss),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => ref.read(guessStatsProvider.notifier).reset(),
                  child: Text(l10n.guessStatsReset),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
