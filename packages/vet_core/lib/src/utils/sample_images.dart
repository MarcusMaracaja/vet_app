import 'dart:convert';
import 'dart:typed_data';
import 'package:image/image.dart' as img;

/// Gera imagens clínicas de exemplo em PNG (base64) em memória para demonstrar
/// a galeria e o comparador "Antes / Depois" de lesões dermatológicas sem depender
/// de assets externos.
class SampleClinicalImages {
  static String? _lesionBefore;
  static String? _lesionAfter;

  static String lesionBeforeBase64() =>
      _lesionBefore ??= _generateClinicalPhoto(
        bgR: 224,
        bgG: 190,
        bgB: 162,
        spotR: 188,
        spotG: 54,
        spotB: 54,
        spotRadius: 72,
        ringR: 215,
        ringG: 108,
        ringB: 96,
      );

  static String lesionAfterBase64() =>
      _lesionAfter ??= _generateClinicalPhoto(
        bgR: 226,
        bgG: 196,
        bgB: 170,
        spotR: 210,
        spotG: 166,
        spotB: 146,
        spotRadius: 28,
        ringR: 220,
        ringG: 184,
        ringB: 160,
      );

  static String _generateClinicalPhoto({
    required int bgR,
    required int bgG,
    required int bgB,
    required int spotR,
    required int spotG,
    required int spotB,
    required int spotRadius,
    required int ringR,
    required int ringG,
    required int ringB,
  }) {
    const width = 360;
    const height = 240;
    final canvas = img.Image(width: width, height: height);

    final cx = width ~/ 2;
    final cy = height ~/ 2;

    for (var y = 0; y < height; y++) {
      for (var x = 0; x < width; x++) {
        // Sutil textura de pelagem/pele
        final grain = ((x * 13 + y * 7) % 11) - 5;
        final dx = x - cx;
        final dy = y - cy;
        final distSq = dx * dx + dy * dy;

        int r = bgR + grain;
        int g = bgG + grain;
        int b = bgB + grain;

        final outerR = spotRadius + 24;
        if (distSq <= spotRadius * spotRadius) {
          r = spotR + grain;
          g = spotG + grain;
          b = spotB + grain;
        } else if (distSq <= outerR * outerR) {
          r = ringR + grain;
          g = ringG + grain;
          b = ringB + grain;
        }

        // Marcação sutil de régua clínica na base
        if (y > height - 24 && x > 24 && x < width - 24 && (x % 20 == 0 || y == height - 12)) {
          r = 45;
          g = 75;
          b = 75;
        }

        canvas.setPixelRgb(
          x,
          y,
          r.clamp(0, 255),
          g.clamp(0, 255),
          b.clamp(0, 255),
        );
      }
    }

    final Uint8List pngBytes = Uint8List.fromList(img.encodePng(canvas));
    return base64Encode(pngBytes);
  }
}
