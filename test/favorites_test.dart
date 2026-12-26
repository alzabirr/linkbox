import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linkbox/core/models/link_item.dart';
import 'package:linkbox/core/widgets/scene_art.dart';
import 'package:linkbox/features/links/favorites.dart';

import 'helpers/test_app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'Favorites survive provider restart and preserve sort inside each group',
    () async {
      final overrides = await testOverrides();
      final c = ProviderContainer(overrides: overrides);
      addTearDown(c.dispose);
      final links = List.generate(
        4,
        (i) => LinkItem(
          id: i,
          url: 'https://example.com/$i',
          domain: 'example.com',
          kind: LinkKind.article,
          fetchStatus: FetchStatus.ok,
          createdAt: DateTime.utc(2026),
        ),
      );
      for (final i in [3, 1]) {
        await c.read(favoritesProvider.notifier).toggle(links[i]);
      }
      final d = ProviderContainer(overrides: overrides);
      addTearDown(d.dispose);
      expect(
        favoritesFirst(links, d.read(favoritesProvider)).map((l) => l.id),
        [1, 3, 0, 2],
      );
      await d.read(favoritesProvider.notifier).toggle(links[1]);
      expect(
        favoritesFirst(links, d.read(favoritesProvider)).map((l) => l.id),
        [3, 0, 1, 2],
      );
    },
  );
}
