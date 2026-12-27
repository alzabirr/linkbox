import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:linkbox/core/widgets/link_picture.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets(
    'local previews decode at cover size, respect density and never upscale',
    (tester) async {
      final folder = Directory.systemTemp.createTempSync('clipi-image');
      addTearDown(() => folder.deleteSync(recursive: true));
      final file = File('${folder.path}/test.png');
      await tester.runAsync(() async {
        final recorder = ui.PictureRecorder();
        Canvas(recorder).drawColor(const Color(0xff00ff00), BlendMode.src);
        final picture = recorder.endRecording();
        final source = await picture.toImage(800, 400);
        final data = await source.toByteData(format: ui.ImageByteFormat.png);
        file.writeAsBytesSync(data!.buffer.asUint8List());
        source.dispose();
        picture.dispose();
      });
      Future<void> check(
        double width,
        double height,
        int targetWidth,
        int targetHeight,
      ) async {
        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(devicePixelRatio: 2),
            child: Center(
              child: SizedBox(
                width: width,
                height: height,
                child: LinkPicture(
                  filePath: file.path,
                  fallback: const SizedBox(),
                ),
              ),
            ),
          ),
        );
        final provider = tester.widget<Image>(find.byType(Image)).image;
        final dimensions = await tester.runAsync(() async {
          await provider.evict();
          final stream = provider.resolve(ImageConfiguration.empty);
          final done = Completer<(int, int)>();
          final listener = ImageStreamListener((info, _) {
            done.complete((info.image.width, info.image.height));
            info.dispose();
          }, onError: (e, stack) => done.completeError(e, stack));
          stream.addListener(listener);
          try {
            return await done.future.timeout(const Duration(seconds: 5));
          } finally {
            stream.removeListener(listener);
          }
        });
        expect(dimensions, (targetWidth, targetHeight));
      }

      await check(50, 50, 200, 100);
      await check(200, 50, 400, 200);
      await check(500, 300, 800, 400);
    },
  );
}
