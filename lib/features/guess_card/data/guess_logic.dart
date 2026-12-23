import 'dart:convert';

/// Minigioco "Indovina la carta": una carta nascosta, si tirano a indovinare carte e
/// per ogni caratteristica si riceve un indizio (giusto, vicino, sbagliato, più alto/basso).
/// Questo file contiene solo logica pura (nessun accesso a database o UI).

/// Caratteristiche confrontate, nell'ordine in cui compaiono nella griglia.
enum GuessAttr { colors, manaValue, types, subtypes, rarity, year, powerToughness, popularity }

enum Verdict {
  /// Uguale.
  match,

  /// Vicino (in parte in comune, o differenza piccola).
  close,

  /// Diverso.
  miss,

  /// Non applicabile (es. popolarità sconosciuta).
  none,
}

/// Direzione dell'indizio: il valore della carta nascosta è più alto o più basso.
enum Direction { none, higher, lower }

class AttrFeedback {
  const AttrFeedback(this.attr, this.verdict, {this.direction = Direction.none, this.direction2 = Direction.none});
  final GuessAttr attr;
  final Verdict verdict;
  final Direction direction;

  /// Seconda direzione (costituzione, per Forza/Costituzione).
  final Direction direction2;

  @override
  bool operator ==(Object other) =>
      other is AttrFeedback &&
      other.attr == attr &&
      other.verdict == verdict &&
      other.direction == direction &&
      other.direction2 == direction2;

  @override
  int get hashCode => Object.hash(attr, verdict, direction, direction2);

  @override
  String toString() => '${attr.name}:${verdict.name}${direction == Direction.none ? '' : '/${direction.name}'}';
}

/// Tipi principali riconosciuti nella type line (inglese).
const kGuessCardTypes = [
  'Artifact', 'Battle', 'Creature', 'Enchantment', 'Instant', 'Kindred', 'Land', 'Planeswalker', 'Sorcery', 'Tribal',
];
const kGuessSupertypes = ['Basic', 'Legendary', 'Snow', 'World', 'Ongoing'];

/// Rarità in ordine crescente; "special" e "bonus" valgono come oltre la mitica.
int rarityRank(String? rarity) => switch (rarity) {
      'common' => 0,
      'uncommon' => 1,
      'rare' => 2,
      'mythic' => 3,
      'special' || 'bonus' => 4,
      _ => -1,
    };

/// Carta con le caratteristiche usate dal gioco.
class GuessCard {
  const GuessCard({
    required this.oracleId,
    required this.name,
    this.nameIt,
    this.faceNames = const [],
    this.manaCost,
    required this.manaValue,
    required this.typeLine,
    this.typeLineIt,
    this.text,
    this.textIt,
    this.power,
    this.toughness,
    required this.colors,
    this.edhrecRank,
    this.rarity,
    this.firstYear,
    this.scryfallUuid,
    this.printingId,
  });

  final int oracleId;
  final String name;
  final String? nameIt;

  /// Nomi delle facce (carte multi-faccia), per nasconderli nel testo dell'aiuto.
  final List<String> faceNames;
  final String? manaCost;
  final double manaValue;
  final String typeLine;
  final String? typeLineIt;
  final String? text;
  final String? textIt;
  final String? power;
  final String? toughness;
  final int colors;
  final int? edhrecRank;
  final String? rarity;
  final int? firstYear;
  final String? scryfallUuid;
  final int? printingId;

  String displayName({required bool italian}) => italian ? (nameIt ?? name) : name;

  /// Type line della prima faccia (le carte bifronte si confrontano sul fronte).
  String get frontTypeLine => typeLine.split(' // ').first;

  /// Supertipi e tipi della prima faccia (es. {Legendary, Creature}).
  Set<String> get types {
    final head = frontTypeLine.split(' — ').first;
    return {
      for (final w in head.split(' '))
        if (kGuessCardTypes.contains(w) || kGuessSupertypes.contains(w)) w == 'Tribal' ? 'Kindred' : w,
    };
  }

  /// Sottotipi della prima faccia (es. {Elf, Warrior}).
  Set<String> get subtypes {
    final parts = frontTypeLine.split(' — ');
    if (parts.length < 2) return const {};
    return {for (final w in parts[1].split(' ')) if (w.trim().isNotEmpty) w.trim()};
  }

  bool get isCreature => types.contains('Creature');

  int get manaValueInt => manaValue.round();
}

int? _number(String? v) => v == null ? null : int.tryParse(v);

Direction _dir(num target, num guess) =>
    target > guess ? Direction.higher : (target < guess ? Direction.lower : Direction.none);

AttrFeedback _numeric(GuessAttr attr, num? target, num? guess, {required num closeWithin}) {
  if (target == null || guess == null) return AttrFeedback(attr, Verdict.none);
  if (target == guess) return AttrFeedback(attr, Verdict.match);
  return AttrFeedback(
    attr,
    (target - guess).abs() <= closeWithin ? Verdict.close : Verdict.miss,
    direction: _dir(target, guess),
  );
}

Verdict _sets<T>(Set<T> target, Set<T> guess) {
  if (target.length == guess.length && target.containsAll(guess)) return Verdict.match;
  return target.intersection(guess).isNotEmpty ? Verdict.close : Verdict.miss;
}

/// Confronta [guess] con la carta nascosta [target].
List<AttrFeedback> compareCards(GuessCard guess, GuessCard target) {
  // Colori: uguali / in parte in comune / nessuno in comune.
  final colors = target.colors == guess.colors
      ? Verdict.match
      : ((target.colors & guess.colors) != 0 ? Verdict.close : Verdict.miss);

  // Tipi: uguali, oppure almeno un tipo principale (non supertipo) in comune.
  final tTypes = target.types, gTypes = guess.types;
  final Verdict types;
  if (tTypes.length == gTypes.length && tTypes.containsAll(gTypes)) {
    types = Verdict.match;
  } else {
    final shared = tTypes.intersection(gTypes).where((t) => !kGuessSupertypes.contains(t));
    types = shared.isNotEmpty ? Verdict.close : Verdict.miss;
  }

  // Forza/Costituzione: solo tra creature con valori numerici.
  final AttrFeedback pt;
  if (!target.isCreature && !guess.isCreature) {
    pt = const AttrFeedback(GuessAttr.powerToughness, Verdict.match);
  } else if (target.isCreature != guess.isCreature) {
    pt = const AttrFeedback(GuessAttr.powerToughness, Verdict.miss);
  } else if (target.power == guess.power && target.toughness == guess.toughness) {
    pt = const AttrFeedback(GuessAttr.powerToughness, Verdict.match);
  } else {
    final tp = _number(target.power), gp = _number(guess.power);
    final tt = _number(target.toughness), gt = _number(guess.toughness);
    final dp = tp == null || gp == null ? Direction.none : _dir(tp, gp);
    final dt = tt == null || gt == null ? Direction.none : _dir(tt, gt);
    final near = tp != null && gp != null && tt != null && gt != null && (tp - gp).abs() <= 1 && (tt - gt).abs() <= 1;
    pt = AttrFeedback(GuessAttr.powerToughness, near ? Verdict.close : Verdict.miss, direction: dp, direction2: dt);
  }

  // Popolarità: posizione EDHREC (numero più basso = più giocata), vicina entro il 10% o 25 posizioni.
  final tr = target.edhrecRank, gr = guess.edhrecRank;
  final popularity = tr == null || gr == null
      ? const AttrFeedback(GuessAttr.popularity, Verdict.none)
      : _numeric(GuessAttr.popularity, tr, gr, closeWithin: (tr * 0.1).clamp(25, double.infinity));

  final tRarity = rarityRank(target.rarity), gRarity = rarityRank(guess.rarity);

  return [
    AttrFeedback(GuessAttr.colors, colors),
    _numeric(GuessAttr.manaValue, target.manaValueInt, guess.manaValueInt, closeWithin: 1),
    AttrFeedback(GuessAttr.types, types),
    AttrFeedback(GuessAttr.subtypes, _sets(target.subtypes, guess.subtypes)),
    _numeric(GuessAttr.rarity, tRarity < 0 ? null : tRarity, gRarity < 0 ? null : gRarity, closeWithin: 1),
    _numeric(GuessAttr.year, target.firstYear, guess.firstYear, closeWithin: 2),
    pt,
    popularity,
  ];
}

/// Testo delle regole con il nome della carta nascosto (anche nomi delle facce e nome breve
/// dei leggendari, es. "Aesi" per "Aesi, Tyrant of Gyre Strait").
String maskCardName(String text, GuessCard card, {String mask = '~'}) {
  final names = <String>{
    card.name,
    ?card.nameIt,
    ...card.faceNames,
    for (final n in [card.name, ?card.nameIt, ...card.faceNames]) ...n.split(' // '),
  };
  final short = <String>{
    for (final n in names)
      if (n.contains(', ')) n.split(', ').first,
  };
  final all = [...names, ...short].where((n) => n.trim().length > 1).toList()
    ..sort((a, b) => b.length.compareTo(a.length));
  var out = text;
  for (final n in all) {
    out = out.replaceAll(RegExp(RegExp.escape(n), caseSensitive: false), mask);
  }
  return out;
}

/// Aiuti, sbloccati uno dopo l'altro ogni N tentativi sbagliati.
enum GuessHint { art, manaCost, text, firstLetter }

/// Impostazioni del gioco (salvate nelle preferenze).
class GuessSettings {
  const GuessSettings({
    this.poolSize = 2000,
    this.minYear,
    this.maxYear,
    this.format,
    this.colors = kAllColorsFilter,
    this.types = 0,
    this.maxAttempts = 15,
    this.hintEvery = 3,
  });

  /// Bit dei colori W U B R G + bit 32 = incolore.
  static const kColorless = 32;
  static const kAllColorsFilter = 63;

  /// Solo le N carte più giocate (classifica EDHREC); null = tutte.
  final int? poolSize;
  final int? minYear;
  final int? maxYear;

  /// Solo carte legali in questo formato; null = qualsiasi.
  final String? format;

  /// Colori ammessi ("al massimo questi colori"), più il bit [kColorless].
  final int colors;

  /// Tipi (bit di `CardType`): la carta deve averne almeno uno; 0 = tutti.
  final int types;

  /// Tentativi a disposizione; null = illimitati.
  final int? maxAttempts;

  /// Un nuovo aiuto ogni N tentativi sbagliati; 0 = nessun aiuto.
  final int hintEvery;

  GuessSettings copyWith({
    int? Function()? poolSize,
    int? Function()? minYear,
    int? Function()? maxYear,
    String? Function()? format,
    int? colors,
    int? types,
    int? Function()? maxAttempts,
    int? hintEvery,
  }) =>
      GuessSettings(
        poolSize: poolSize != null ? poolSize() : this.poolSize,
        minYear: minYear != null ? minYear() : this.minYear,
        maxYear: maxYear != null ? maxYear() : this.maxYear,
        format: format != null ? format() : this.format,
        colors: colors ?? this.colors,
        types: types ?? this.types,
        maxAttempts: maxAttempts != null ? maxAttempts() : this.maxAttempts,
        hintEvery: hintEvery ?? this.hintEvery,
      );

  Map<String, dynamic> toJson() => {
        'pool': poolSize,
        'minYear': minYear,
        'maxYear': maxYear,
        'format': format,
        'colors': colors,
        'types': types,
        'attempts': maxAttempts,
        'hintEvery': hintEvery,
      };

  factory GuessSettings.fromJson(Map<String, dynamic> j) => GuessSettings(
        poolSize: j.containsKey('pool') ? j['pool'] as int? : 2000,
        minYear: j['minYear'] as int?,
        maxYear: j['maxYear'] as int?,
        format: j['format'] as String?,
        colors: j['colors'] as int? ?? kAllColorsFilter,
        types: j['types'] as int? ?? 0,
        maxAttempts: j.containsKey('attempts') ? j['attempts'] as int? : 15,
        hintEvery: j['hintEvery'] as int? ?? 3,
      );

  @override
  bool operator ==(Object other) => other is GuessSettings && jsonEncode(other.toJson()) == jsonEncode(toJson());

  @override
  int get hashCode => jsonEncode(toJson()).hashCode;
}

enum GuessStatus { playing, won, lost }

/// Partita in corso: carta nascosta e tentativi (il più vecchio per primo).
class GuessSession {
  const GuessSession({
    required this.target,
    this.guesses = const [],
    this.gaveUp = false,
    this.maxAttempts,
    this.hintEvery = 3,
  });

  final GuessCard target;
  final List<GuessCard> guesses;
  final bool gaveUp;
  final int? maxAttempts;
  final int hintEvery;

  bool get won => guesses.isNotEmpty && guesses.last.oracleId == target.oracleId;

  GuessStatus get status {
    if (won) return GuessStatus.won;
    if (gaveUp || (maxAttempts != null && guesses.length >= maxAttempts!)) return GuessStatus.lost;
    return GuessStatus.playing;
  }

  bool get finished => status != GuessStatus.playing;

  int get misses => won ? guesses.length - 1 : guesses.length;

  bool alreadyGuessed(int oracleId) => guesses.any((g) => g.oracleId == oracleId);

  /// Aiuti sbloccati: uno ogni [hintEvery] errori, nell'ordine di [GuessHint].
  /// A partita finita non servono più (si vede la carta).
  int get hintsUnlocked => hintEvery <= 0 ? 0 : (misses ~/ hintEvery).clamp(0, GuessHint.values.length);

  bool hasHint(GuessHint hint) => hintsUnlocked > hint.index;

  /// Errori mancanti al prossimo aiuto (null se sono già tutti sbloccati o disattivati).
  int? get missesToNextHint {
    if (hintEvery <= 0 || hintsUnlocked >= GuessHint.values.length) return null;
    return (hintsUnlocked + 1) * hintEvery - misses;
  }

  /// Sfocatura dell'illustrazione: forte appena sbloccata, cala a ogni errore successivo.
  double get artBlur {
    if (finished) return 0;
    if (!hasHint(GuessHint.art)) return 0;
    final since = misses - hintEvery;
    return (22 - since * 3).clamp(3, 22).toDouble();
  }

  GuessSession copyWith({List<GuessCard>? guesses, bool? gaveUp}) => GuessSession(
        target: target,
        guesses: guesses ?? this.guesses,
        gaveUp: gaveUp ?? this.gaveUp,
        maxAttempts: maxAttempts,
        hintEvery: hintEvery,
      );

  /// Forma salvata nelle preferenze (solo gli id: le carte si rileggono dal catalogo).
  Map<String, dynamic> toJson() => {
        'target': target.oracleId,
        'guesses': [for (final g in guesses) g.oracleId],
        'gaveUp': gaveUp,
        'max': maxAttempts,
        'hintEvery': hintEvery,
      };
}

/// Statistiche delle partite.
class GuessStats {
  const GuessStats({
    this.played = 0,
    this.won = 0,
    this.streak = 0,
    this.bestStreak = 0,
    this.distribution = const {},
  });

  final int played;
  final int won;
  final int streak;
  final int bestStreak;

  /// Vittorie per numero di tentativi.
  final Map<int, int> distribution;

  int get lost => played - won;

  GuessStats record({required bool won, required int attempts}) {
    final streak = won ? this.streak + 1 : 0;
    return GuessStats(
      played: played + 1,
      won: this.won + (won ? 1 : 0),
      streak: streak,
      bestStreak: streak > bestStreak ? streak : bestStreak,
      distribution: won ? {...distribution, attempts: (distribution[attempts] ?? 0) + 1} : distribution,
    );
  }

  Map<String, dynamic> toJson() => {
        'played': played,
        'won': won,
        'streak': streak,
        'best': bestStreak,
        'dist': {for (final e in distribution.entries) '${e.key}': e.value},
      };

  factory GuessStats.fromJson(Map<String, dynamic> j) => GuessStats(
        played: j['played'] as int? ?? 0,
        won: j['won'] as int? ?? 0,
        streak: j['streak'] as int? ?? 0,
        bestStreak: j['best'] as int? ?? 0,
        distribution: {
          for (final e in ((j['dist'] as Map?) ?? const {}).entries) int.parse(e.key as String): e.value as int,
        },
      );
}
