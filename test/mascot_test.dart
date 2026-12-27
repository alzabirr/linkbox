import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linkbox/core/widgets/mascot.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'each Clipi mood has distinct artwork with transparent margins',
    () async {
      final paths = MascotMood.values.map((m) => m.asset).toSet();
      expect(paths, hasLength(9));
      for (final path in paths) {
        final bytes = await rootBundle.load(path);
        final codec = await ui.instantiateImageCodec(
          bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes),
        );
        final image = (await codec.getNextFrame()).image;
        final rgba = (await image.toByteData())!;
        final w = image.width;
        final h = image.height;
        int alpha(int x, int y) => rgba.getUint8((y * w + x) * 4 + 3);
        expect(alpha(w ~/ 2, h ~/ 2), greaterThan(200), reason: path);
        for (final edge in [
          for (int x = 0; x < w; x++) ...[alpha(x, 0), alpha(x, h - 1)],
          for (int y = 0; y < h; y++) ...[alpha(0, y), alpha(w - 1, y)],
        ]) {
          expect(edge, lessThan(32), reason: path);
        }
        image.dispose();
        codec.dispose();
      }
    },
  );
}
