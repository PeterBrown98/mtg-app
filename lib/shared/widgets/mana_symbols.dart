import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

/// Colori dei simboli di mana (palette classica delle carte).
abstract final class ManaColors {
  static const white = Color(0xFFF8F6D8);
  static const blue = Color(0xFFC1D7E9);
  static const black = Color(0xFFBAB1AB);
  static const red = Color(0xFFE49977);
  static const green = Color(0xFFA3C095);
  static const generic = Color(0xFFCAC5C0);
  static const glyph = Color(0xFF15171D);

  static Color? of(String symbol) => switch (symbol) {
        'W' => white,
        'U' => blue,
        'B' => black,
        'R' => red,
        'G' => green,
        _ => null,
      };
}

final _symbolPattern = RegExp(r'\{([^}]+)\}');

/// Estrae i simboli da una stringa come "{2}{W/U}{G}".
List<String> parseManaSymbols(String? cost) =>
    cost == null ? const [] : [for (final m in _symbolPattern.allMatches(cost)) m.group(1)!];

/// Simboli disponibili come SVG in `assets/mana/` (simbologia Scryfall; nome = simbolo senza `/`).
const _svgSymbols = {'0', '1', '10', '100', '1000000', '11', '12', '13', '14', '15', '16', '17', '18', '19', '2', '20', '2B', '2G', '2R', '2U', '2W', '3', '4', '5', '6', '7', '8', '9', 'A', 'B', 'BG', 'BGP', 'BP', 'BR', 'BRP', 'C', 'CB', 'CG', 'CHAOS', 'CP', 'CR', 'CU', 'CW', 'D', 'E', 'G', 'GP', 'GU', 'GUP', 'GW', 'GWP', 'H', 'HALF', 'HR', 'HW', 'L', 'P', 'PW', 'Q', 'R', 'RG', 'RGP', 'RP', 'RW', 'RWP', 'S', 'T', 'TK', 'U', 'UB', 'UBP', 'UP', 'UR', 'URP', 'W', 'WB', 'WBP', 'WP', 'WU', 'WUP', 'X', 'Y', 'Z'};

/// Singolo simbolo di mana o di costo ({T}, {X}, ibridi, phyrexiani…): icona ufficiale in SVG,
/// con un disegno di ripiego per i simboli non inclusi.
class ManaSymbol extends StatelessWidget {
  const ManaSymbol(this.symbol, {super.key, this.size = 18});

  final String symbol;
  final double size;

  @override
  Widget build(BuildContext context) {
    final asset = symbol == '½' ? 'HALF' : symbol.replaceAll('/', '');
    if (_svgSymbols.contains(asset)) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: size * 0.04),
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.35), offset: Offset(0, size * 0.06))],
          ),
          child: SvgPicture.asset('assets/mana/$asset.svg', width: size, height: size),
        ),
      );
    }
    return _DrawnSymbol(symbol, size: size);
  }
}

class _DrawnSymbol extends StatelessWidget {
  const _DrawnSymbol(this.symbol, {required this.size});

  final String symbol;
  final double size;

  @override
  Widget build(BuildContext context) {
    final parts = symbol.split('/');
    final phyrexian = parts.length > 1 && parts.last == 'P';
    final colorParts = phyrexian ? parts.sublist(0, parts.length - 1) : parts;
    final colors = [for (final p in colorParts) ManaColors.of(p) ?? ManaColors.generic];

    final background = colors.length >= 2
        ? BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              stops: const [0.5, 0.5],
              colors: [colors[0], colors[1]],
            ),
          )
        : BoxDecoration(shape: BoxShape.circle, color: colors.first);

    // Ibridi colorati: solo le due metà di colore; ibridi {2/W}: il numero; phyrexiani: Φ.
    final label = switch (symbol) {
      _ when phyrexian => 'Φ',
      _ when colorParts.length == 2 && int.tryParse(colorParts.first) != null => colorParts.first,
      _ when colorParts.length >= 2 => '',
      _ => symbol,
    };

    return Container(
      width: size,
      height: size,
      margin: EdgeInsets.symmetric(horizontal: size * 0.04),
      decoration: background.copyWith(
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.35), offset: Offset(0, size * 0.06))],
      ),
      alignment: Alignment.center,
      child: switch (symbol) {
        'T' => Icon(Icons.turn_right_rounded, size: size * 0.78, color: ManaColors.glyph),
        'Q' => Icon(Icons.turn_left_rounded, size: size * 0.78, color: ManaColors.glyph),
        _ when label.isEmpty => const SizedBox.shrink(),
        _ => Text(
            label,
            style: TextStyle(
              fontSize: size * (label.length > 2 ? 0.42 : 0.62),
              height: 1,
              fontWeight: FontWeight.w700,
              color: ManaColors.glyph,
            ),
          ),
      },
    );
  }
}

/// Costo di mana completo, es. {2}{U}{U}.
class ManaCost extends StatelessWidget {
  const ManaCost(this.cost, {super.key, this.size = 18});

  final String? cost;
  final double size;

  @override
  Widget build(BuildContext context) {
    final symbols = parseManaSymbols(cost);
    if (symbols.isEmpty) return const SizedBox.shrink();
    return Wrap(
      spacing: 1,
      runSpacing: 2,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (final part in cost!.split(' // ').indexed) ...[
          if (part.$1 > 0)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: size * 0.2),
              child: Text('//', style: TextStyle(fontSize: size * 0.7)),
            ),
          for (final s in parseManaSymbols(part.$2)) ManaSymbol(s, size: size),
        ],
      ],
    );
  }
}

/// Testo delle regole con i simboli {X} disegnati inline e il reminder text in corsivo.
class OracleText extends StatelessWidget {
  const OracleText(this.text, {super.key, this.style});

  final String text;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final base = style ?? DefaultTextStyle.of(context).style;
    final symbolSize = (base.fontSize ?? 15) * 1.05;
    final spans = <InlineSpan>[];
    var italic = 0;

    void addText(String chunk) {
      // Il reminder text tra parentesi è in corsivo.
      final buffer = StringBuffer();
      void flush() {
        if (buffer.isEmpty) return;
        spans.add(TextSpan(
          text: buffer.toString(),
          style: italic > 0 ? const TextStyle(fontStyle: FontStyle.italic) : null,
        ));
        buffer.clear();
      }

      for (final ch in chunk.split('')) {
        if (ch == '(') {
          flush();
          italic++;
          buffer.write(ch);
        } else if (ch == ')') {
          buffer.write(ch);
          flush();
          if (italic > 0) italic--;
        } else {
          buffer.write(ch);
        }
      }
      flush();
    }

    var last = 0;
    for (final m in _symbolPattern.allMatches(text)) {
      addText(text.substring(last, m.start));
      spans.add(WidgetSpan(
        alignment: PlaceholderAlignment.middle,
        child: ManaSymbol(m.group(1)!, size: symbolSize),
      ));
      last = m.end;
    }
    addText(text.substring(last));

    return Text.rich(TextSpan(style: base, children: spans));
  }
}
