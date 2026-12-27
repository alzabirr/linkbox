import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linkbox/core/providers.dart';
import 'package:linkbox/core/services/backup_format.dart';
import 'package:linkbox/features/links/links_providers.dart';

import 'helpers/test_app.dart';

void main() {
  test('live count follows save, soft delete and undo', () async {
    final c = ProviderContainer(overrides: await testOverrides());
    addTearDown(c.dispose);
    final repo = c.read(linkRepositoryProvider);
    final counts = StreamIterator(repo.watchLinkCount());
    addTearDown(counts.cancel);
    Future<void> check(int value) async {
      expect(await counts.moveNext(), isTrue);
      expect(counts.current, value);
    }

    await check(0);
    final id = await repo.add('https://example.com/1');
    await check(1);
    await repo.softDelete([id]);
    await check(0);
    await repo.undoDelete([id]);
    await check(1);
  });

  for (final size in [2000, 10000]) {
    test('global count with $size saved links', () async {
      final overrides = await testOverrides();
      final c = ProviderContainer(overrides: overrides);
      addTearDown(c.dispose);
      await c
          .read(dataRepositoryProvider)
          .import(
            BackupData(
              collections: const [],
              links: [
                for (var i = 0; i < size; i++)
                  BackupLink(
                    url: 'https://example.com/$i',
                    title: 'Recipe $i',
                    description: 'Saved recipe number $i',
                  ),
              ],
            ),
          );
      final samples = <int>[];
      for (var i = 0; i < 8; i++) {
        c.invalidate(linkCountProvider);
        await c.pump();
        final timer = Stopwatch()..start();
        final sub = c.listen(linkCountProvider.future, (_, _) {});
        final result = await sub.read();
        timer.stop();
        sub.close();
        expect(result, size);
        if (i > 0) samples.add(timer.elapsedMicroseconds);
      }
      // Diagnostic only. Host timings are not a CI threshold.
      printOnFailure('count $size in us: $samples');
      if (const bool.fromEnvironment('BENCHMARK')) {
        // ignore: avoid_print
        print('count $size in us: $samples');
      }
    });
  }
}
