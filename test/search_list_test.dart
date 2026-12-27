import 'dart:collection';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linkbox/app/theme/app_theme.dart';
import 'package:linkbox/app/theme/tokens.dart';
import 'package:linkbox/core/models/link_item.dart';
import 'package:linkbox/core/widgets/scene_art.dart';
import 'package:linkbox/features/links/links_providers.dart';
import 'package:linkbox/features/links/search_page.dart';
import 'package:linkbox/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/test_app.dart';

class _Results extends ListBase<LinkItem> {
  final indices = <int>{};
  @override
  int get length => 10000;
  @override
  set length(int value) => throw UnsupportedError('immutable');
  @override
  void operator []=(int index, LinkItem value) =>
      throw UnsupportedError('immutable');
  @override
  LinkItem operator [](int index) {
    RangeError.checkValidIndex(index, this);
    indices.add(index);
    return LinkItem(
      id: index,
      url: 'https://example.com/$index',
      domain: 'example.com',
      kind: LinkKind.article,
      fetchStatus: FetchStatus.ok,
      createdAt: DateTime.utc(2026),
    );
  }
}

void main() {
  testWidgets('opening a collection never reads unrelated Home results', (
    tester,
  ) async {
    final home = _Results();
    final filtered = _Results();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...await testOverrides(),
          collectionsProvider.overrideWith((ref) => Stream.value([])),
          homeLinksProvider.overrideWith((ref) => Stream.value(home)),
          searchResultsProvider.overrideWith((ref) {
            expect(ref.watch(searchCollectionProvider), 42);
            return Stream.value(filtered);
          }),
        ],
        child: MaterialApp(
          theme: AppTheme.light(AppColors.sun),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const SearchPage(collectionId: 42),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(home.indices, isEmpty);
    expect(filtered.indices, contains(0));
  });

  testWidgets('search only reads nearby results and scrolls to more', (
    tester,
  ) async {
    final rows = _Results();
    var searches = 0;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...await testOverrides(),
          collectionsProvider.overrideWith((ref) => Stream.value([])),
          homeLinksProvider.overrideWith((ref) => Stream.value(rows)),
          searchResultsProvider.overrideWith((ref) {
            searches++;
            return Stream.value(rows);
          }),
        ],
        child: MaterialApp(
          theme: AppTheme.light(AppColors.sun),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const SearchPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey(0)), findsOneWidget);
    expect(searches, 0);
    final initial = rows.indices.length;
    if (const bool.fromEnvironment('BENCHMARK')) {
      // ignore: avoid_print
      print('initial search indices: $initial');
    }
    expect(initial, lessThan(100));
    await tester.enterText(find.byType(EditableText), 'example');
    await tester.pumpAndSettle();
    expect(searches, 1);
    expect(find.text('10000 links match “example”'), findsOneWidget);
    expect(find.byKey(const ValueKey(0)), findsOneWidget);
    final beforeDrag = rows.indices.length;
    await tester.drag(find.byType(ListView), const Offset(0, -450));
    await tester.pumpAndSettle();
    expect(rows.indices.length, greaterThan(beforeDrag));
  });
}
