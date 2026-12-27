import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linkbox/app/app.dart';
import 'package:linkbox/core/models/link_item.dart';
import 'package:linkbox/core/models/collection_item.dart';
import 'package:linkbox/app/theme/tokens.dart';
import 'package:linkbox/core/widgets/bold_search_field.dart';
import 'package:linkbox/core/widgets/scene_art.dart';
import 'package:linkbox/features/links/links_providers.dart';
import 'package:linkbox/features/links/search_page.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/test_app.dart';

void main() {
  testWidgets('Links pins filters, hands off search and expands at the top', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final links = List.generate(
      60,
      (i) => LinkItem(
        id: i,
        url: 'https://example.com/$i',
        title: 'Weekend reading $i',
        domain: 'example.com',
        kind: LinkKind.article,
        fetchStatus: FetchStatus.ok,
        createdAt: DateTime.utc(2026),
      ),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...await testOverrides(),
          homeLinksProvider.overrideWith((ref) => Stream.value(links)),
          linkCountProvider.overrideWith((ref) => Stream.value(links.length)),
          collectionsProvider.overrideWith(
            (ref) => Stream.value([
              for (final (i, name) in [
                'Design',
                'Reading',
                'Recipes',
                'Work',
              ].indexed)
                CollectionItem(
                  id: i + 1,
                  name: name,
                  color: [
                    AppColors.sun,
                    AppColors.grape,
                    AppColors.primary,
                    AppColors.sun,
                  ][i],
                  icon: 'star',
                  pinned: false,
                  createdAt: DateTime.utc(2026),
                ),
            ]),
          ),
        ],
        child: const LinkboxApp(),
      ),
    );
    await tester.pumpAndSettle();
    final bar = find.byType(BoldSearchField);
    final chip = find.text('All');
    final icon = find.byTooltip('Search links');
    final toggle = find.byTooltip('Switch to list view');
    final initial = tester.getCenter(chip).dy;
    final target = tester.getCenter(bar).dy;
    expect(icon, findsNothing);
    final scroll = tester
        .state<ScrollableState>(
          find
              .descendant(
                of: find.byType(CustomScrollView),
                matching: find.byType(Scrollable),
              )
              .first,
        )
        .position;
    final initialTop = tester.getTopLeft(toggle).dy;
    scroll.jumpTo(32);
    await tester.pump();
    expect(tester.getCenter(chip).dy, closeTo(initial - 34.5, 1));
    scroll.jumpTo(140);
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(toggle).dy, closeTo(initialTop - 10, 1));
    expect(bar, findsNothing);
    expect(tester.getCenter(chip).dy, closeTo(target - 10, 1));
    expect(tester.getCenter(icon).dx, greaterThan(tester.getCenter(toggle).dx));
    final pinned = tester.getCenter(chip).dy;
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -280));
    await tester.pumpAndSettle();
    expect(tester.getCenter(chip).dy, pinned);
    expect(tester.getCenter(find.text('Design')).dy, pinned);
    expect(tester.getRect(icon).right, closeTo(374, 1));
    expect(tester.getRect(toggle).right, lessThan(tester.getRect(icon).left));
    expect(tester.getRect(chip).left, greaterThanOrEqualTo(16));
    final work = find.text('Work');
    await tester.drag(find.text('Design'), const Offset(-600, 0));
    await tester.pumpAndSettle();
    expect(tester.getRect(work).right, lessThanOrEqualTo(374));
    expect(tester.getCenter(work).dy, pinned);
    await tester.drag(work, const Offset(600, 0));
    await tester.pumpAndSettle();
    await tester.tap(icon);
    await tester.pumpAndSettle();
    expect(find.byType(SearchPage), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(tester.getCenter(chip).dy, pinned);
    scroll.jumpTo(0);
    await tester.pumpAndSettle();
    expect(tester.getCenter(chip).dy, initial);
    expect(icon, findsNothing);
    expect(bar, findsOneWidget);
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -210));
    await tester.pumpAndSettle();
    expect(tester.getCenter(chip).dy, pinned);
    expect(icon, findsOneWidget);
  });
}
