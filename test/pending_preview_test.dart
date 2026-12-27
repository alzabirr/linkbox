import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linkbox/core/providers.dart';
import 'package:linkbox/core/repositories/link_repository.dart';
import 'package:linkbox/core/services/backup_format.dart';
import 'package:linkbox/core/services/metadata_service.dart';

import 'helpers/test_app.dart';

class _RecordingQueue extends FetchQueue {
  final ids = <Object>[];
  @override
  void add(Object key, Future<void> Function() job) => ids.add(key);
}

void main() {
  test(
    'resume only enqueues pending visible links after a large import',
    () async {
      final c = ProviderContainer(overrides: await testOverrides());
      addTearDown(c.dispose);
      final db = c.read(databaseProvider);
      final queue = _RecordingQueue();
      final repo = LinkRepository(db, c.read(metadataServiceProvider), queue);
      await c
          .read(dataRepositoryProvider)
          .import(
            BackupData(
              collections: [],
              links: [
                for (int i = 0; i < 2000; i++)
                  BackupLink(
                    url: 'https://example.com/$i',
                    title: 'Title $i',
                    description: 'Saved $i',
                  ),
              ],
            ),
          );
      await db.customStatement(
        "UPDATE links SET fetch_status='pending' WHERE id > 1",
      );
      await repo.softDelete([2]);
      final samples = <int>[];
      for (int i = 0; i < 8; i++) {
        queue.ids.clear();
        final timer = Stopwatch()..start();
        await repo.resumePending();
        timer.stop();
        if (i > 0) samples.add(timer.elapsedMicroseconds);
        expect(queue.ids, hasLength(1998));
        expect(queue.ids.toSet(), {for (int j = 3; j <= 2000; j++) j});
      }
      if (const bool.fromEnvironment('BENCHMARK')) {
        // ignore: avoid_print
        print('pending us: $samples');
      }
    },
  );
}
