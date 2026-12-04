import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Logo dell'app: una carta inclinata con bordo dorato e una scintilla al centro, dentro
/// un anello con cinque sfere colorate (i cinque colori del gioco).
///
/// È disegnato in codice così è l'unica fonte del logo: lo usano la schermata di
/// caricamento (animato) e `tool/render_icons_test.dart`, che genera le icone Android.
class AppLogoPainter extends CustomPainter {
  const AppLogoPainter({
    this.rotation = 0,
    this.pulse = 0,
    this.float = 0,
    this.scale = 1,
    this.background = false,
    this.monochrome,
  });

  /// Rotazione dell'anello di sfere (radianti).
  final double rotation;

  /// Intensità della scintilla, 0–1.
  final double pulse;

  /// Leggera oscillazione della carta, −1–1.
  final double float;

  /// Frazione del quadrato occupata dal disegno (le icone adattive usano ~0,62).
  final double scale;

  /// Sfondo a quadrato arrotondato (icone per Android < 8).
  final bool background;

  /// Se impostato, disegna tutto in un solo colore (icona tematizzata di Android 13+).
  final Color? monochrome;

  static const orbColors = [
    Color(0xFFF4E8C1), // bianco
    Color(0xFF4A9BE8), // blu
    Color(0xFF9B7FC2), // nero (viola, per leggerlo sul fondo scuro)
    Color(0xFFE5573F), // rosso
    Color(0xFF45B072), // verde
  ];

  static const gold = Color(0xFFF5C451);
  static const backgroundColor = Color(0xFF0D0E12);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final c = Offset(size.width / 2, size.height / 2);
    final k = s * scale;
    final mono = monochrome;

    if (background) {
      final rect = Offset.zero & size;
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, Radius.circular(s * 0.22)),
        Paint()
          ..shader = const RadialGradient(
            center: Alignment(0, -0.2),
            radius: 0.9,
            colors: [Color(0xFF232849), backgroundColor],
          ).createShader(rect),
      );
    }

    // Anello.
    final ringRadius = k * 0.36;
    canvas.drawCircle(
      c,
      ringRadius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = k * 0.014
        ..color = (mono ?? const Color(0xFFFFFFFF)).withValues(alpha: mono != null ? 1 : 0.16),
    );

    // Sfere.
    final orbRadius = k * 0.058;
    for (var i = 0; i < orbColors.length; i++) {
      final angle = -math.pi / 2 + i * 2 * math.pi / orbColors.length + rotation;
      final p = c + Offset(math.cos(angle), math.sin(angle)) * ringRadius;
      final color = orbColors[i];
      if (mono != null) {
        canvas.drawCircle(p, orbRadius, Paint()..color = mono);
        continue;
      }
      canvas.drawCircle(
        p,
        orbRadius * 1.5,
        Paint()
          ..color = color.withValues(alpha: 0.35)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, orbRadius * 0.7),
      );
      canvas.drawCircle(
        p,
        orbRadius,
        Paint()
          ..shader = RadialGradient(
            center: const Alignment(-0.35, -0.4),
            colors: [Color.lerp(color, const Color(0xFFFFFFFF), 0.55)!, color, Color.lerp(color, const Color(0xFF000000), 0.35)!],
            stops: const [0, 0.55, 1],
          ).createShader(Rect.fromCircle(center: p, radius: orbRadius)),
      );
    }

    // Carta inclinata.
    canvas.save();
    canvas.translate(c.dx, c.dy + float * k * 0.012);
    canvas.rotate(-0.17 + float * 0.03);
    final card = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset.zero, width: k * 0.34, height: k * 0.47),
      Radius.circular(k * 0.045),
    );
    if (mono != null) {
      canvas.drawRRect(
        card,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = k * 0.022
          ..color = mono,
      );
    } else {
      canvas.drawRRect(
        card.shift(Offset(0, k * 0.015)),
        Paint()
          ..color = const Color(0x99000000)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, k * 0.02),
      );
      canvas.drawRRect(
        card,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF2E3462), Color(0xFF141731)],
          ).createShader(card.outerRect),
      );
      canvas.drawRRect(
        card,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = k * 0.02
          ..shader = const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFFFE29A), gold, Color(0xFFB9781F)],
          ).createShader(card.outerRect),
      );
    }
    canvas.restore();

    // Scintilla a quattro punte.
    final sparkSize = k * 0.13 * (1 + 0.12 * pulse);
    final spark = _star(c, sparkSize, sparkSize * 0.22);
    if (mono != null) {
      canvas.drawPath(spark, Paint()..color = mono);
      return;
    }
    canvas.drawCircle(
      c,
      sparkSize * 0.9,
      Paint()
        ..color = gold.withValues(alpha: 0.25 + 0.25 * pulse)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, sparkSize * 0.5),
    );
    canvas.drawPath(
      spark,
      Paint()
        ..shader = const RadialGradient(colors: [Color(0xFFFFFFFF), Color(0xFFFFE7A8), gold])
            .createShader(Rect.fromCircle(center: c, radius: sparkSize)),
    );
  }

  /// Stella a quattro punte con lati concavi.
  static Path _star(Offset c, double r, double waist) {
    final path = Path()..moveTo(c.dx, c.dy - r);
    final points = [Offset(r, 0), Offset(0, r), Offset(-r, 0), Offset(0, -r)];
    var from = Offset(0, -r);
    for (final to in points) {
      final mid = Offset((from.dx + to.dx) / 2, (from.dy + to.dy) / 2);
      final control = mid.distance == 0 ? mid : mid / mid.distance * waist;
      path.quadraticBezierTo(c.dx + control.dx, c.dy + control.dy, c.dx + to.dx, c.dy + to.dy);
      from = to;
    }
    return path..close();
  }

  @override
  bool shouldRepaint(AppLogoPainter old) =>
      old.rotation != rotation ||
      old.pulse != pulse ||
      old.float != float ||
      old.scale != scale ||
      old.background != background ||
      old.monochrome != monochrome;
}

/// Logo animato: l'anello ruota piano, la scintilla pulsa e la carta ondeggia, in continuo.
class AnimatedAppLogo extends StatefulWidget {
  const AnimatedAppLogo({super.key, this.size = 160, this.scale = 1});
  final double size;
  final double scale;

  @override
  State<AnimatedAppLogo> createState() => _AnimatedAppLogoState();
}

class _AnimatedAppLogoState extends State<AnimatedAppLogo> with SingleTickerProviderStateMixin {
  // Un ciclo di 12 s: l'anello fa un giro, scintilla e carta fanno cicli interi.
  late final _controller = AnimationController(vsync: this, duration: const Duration(seconds: 12))..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final t = _controller.value * 2 * math.pi;
            return CustomPaint(
              size: Size.square(widget.size),
              painter: AppLogoPainter(
                rotation: t, // un giro completo per ciclo: nessuno scatto alla ripartenza
                pulse: (math.sin(t * 8) + 1) / 2,
                float: math.sin(t * 4),
                scale: widget.scale,
              ),
            );
          },
        ),
      );
}
