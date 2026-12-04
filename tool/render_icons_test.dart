// Genera le icone Android dal logo disegnato in codice (AppLogoPainter).
// Non fa parte dei test normali: si lancia a mano quando il logo cambia.
//
//   flutter test tool/render_icons_test.dart
//
// Scrive in android/app/src/main/res:
//   mipmap-*/ic_launcher.png             icona classica (Android < 8), con sfondo
//   mipmap-*/ic_launcher_foreground.png  primo piano dell'icona adattiva e della splash
//   mipmap-*/ic_launcher_monochrome.png  icona tematizzata (Android 13+)
// e un'anteprima grande in build/logo_preview.png.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mtg_companion/shared/widgets/app_logo.dart';

/// Il disegno occupa ~0,61 del quadrato: dentro la zona sicura delle icone adattive (66/108).
const double kAdaptiveScale = 0.68;

const densities = {'mdpi': 1.0, 'hdpi': 1.5, 'xhdpi': 2.0, 'xxhdpi': 3.0, 'xxxhdpi': 4.0};

Future<void> _write(String path, int px, AppLogoPainter painter) async {
  final recorder = ui.PictureRecorder();
  painter.paint(Canvas(recorder), Size.square(px.toDouble()));
  final image = await recorder.endRecording().toImage(px, px);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  final file = File(path);
  await file.parent.create(recursive: true);
  await file.writeAsBytes(data!.buffer.asUint8List());
}

void main() {
  test('genera le icone', () async {
    const res = 'android/app/src/main/res';
    for (final MapEntry(key: name, value: d) in densities.entries) {
      await _write('$res/mipmap-$name/ic_launcher.png', (48 * d).round(),
          const AppLogoPainter(background: true, scale: 0.86));
      await _write('$res/mipmap-$name/ic_launcher_foreground.png', (108 * d).round(),
          const AppLogoPainter(scale: kAdaptiveScale));
      await _write('$res/mipmap-$name/ic_launcher_monochrome.png', (108 * d).round(),
          const AppLogoPainter(scale: kAdaptiveScale, monochrome: Color(0xFFFFFFFF)));
    }
    await _write('build/logo_preview.png', 512, const AppLogoPainter(background: true, scale: 0.86));
    await _write('build/logo_preview_mono.png', 256,
        const AppLogoPainter(background: true, scale: 0.86, monochrome: Color(0xFFFFFFFF)));
  });
}
