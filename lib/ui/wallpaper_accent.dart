import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

const fallbackAccent = Color(0xff475d70);

Future<Color> wallpaperAccent(File thumbnail) async {
  try {
    if (thumbnail.lengthSync() > 1024 * 1024) return fallbackAccent;
    final codec = await ui.instantiateImageCodec(
      thumbnail.readAsBytesSync(),
      targetWidth: 48,
      targetHeight: 48,
    );
    try {
      final frame = await codec.getNextFrame();
      try {
        final data = await frame.image.toByteData(
          format: ui.ImageByteFormat.rawRgba,
        );
        if (data != null) {
          return dominantAccent(
            data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
          );
        }
      } finally {
        frame.image.dispose();
      }
    } finally {
      codec.dispose();
    }
  } on Exception {
    // A missing or unreadable thumbnail must not prevent navigation.
  }
  return fallbackAccent;
}

// Weight hue by chroma so sky, foliage, etc. outweigh white clouds and shadows.
// Average nearby hues across bin boundaries, including the red wraparound.
Color dominantAccent(Uint8List rgba) {
  final weights = List.filled(24, 0.0);
  for (int i = 0; i + 3 < rgba.length; i += 4) {
    final hsl = HSLColor.fromColor(
      Color.fromARGB(255, rgba[i], rgba[i + 1], rgba[i + 2]),
    );
    final chroma = hsl.saturation * (1 - (2 * hsl.lightness - 1).abs());
    if (chroma < .06) continue;
    final pos = hsl.hue / 15;
    final bin = pos.floor();
    final weight = chroma * rgba[i + 3] / 255;
    weights[bin % 24] += weight * (1 - (pos - bin));
    weights[(bin + 1) % 24] += weight * (pos - bin);
  }
  double best = 0, hue = 0;
  for (var i = 0; i < 24; i++) {
    final left = weights[(i + 23) % 24], right = weights[(i + 1) % 24];
    final score = weights[i] + .5 * (left + right);
    if (score > best) {
      best = score;
      hue = (i + .5 * (right - left) / score) * 15;
    }
  }
  if (best == 0) return fallbackAccent;
  // Keep enough contrast against the selected row and frosted panels.
  var tone = HSLColor.fromAHSL(1, hue % 360, .58, .36);
  while (tone.toColor().computeLuminance() > .12) {
    tone = tone.withLightness(tone.lightness - .01);
  }
  return tone.toColor();
}
