import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:linkbox/app/app.dart';
import 'package:linkbox/app/theme/app_theme.dart';
import 'package:linkbox/app/theme/tokens.dart';
import 'package:linkbox/core/widgets/bold_card.dart';
import 'package:linkbox/core/widgets/motion_switcher.dart';
import 'package:linkbox/features/collections/collections_page.dart';
import 'package:linkbox/features/links/home_page.dart';
import 'package:linkbox/features/settings/settings_page.dart';

import 'helpers/test_app.dart';

void main() {
  for (final reduced in [false, true]) {
    testWidgets(
      'quick taps activate immediately and settle, reduced=$reduced',
      (tester) async {
        int taps = 0;
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light(AppColors.primary),
            home: MediaQuery(
              data: MediaQueryData(disableAnimations: reduced),
              child: Center(
                child: BoldCard(
                  shadow: 4,
                  onTap: () => taps++,
                  child: const Text('Press'),
                ),
              ),
            ),
          ),
        );
        final label = find.text('Press');
        final start = tester.getTopLeft(label);
        await tester.tap(label);
        expect(taps, 1);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));
        final delta = tester.getTopLeft(label) - start;
        expect(delta.dx, reduced ? equals(0) : greaterThan(0));
        expect(delta.dy, delta.dx);
        await tester.pumpAndSettle();
        expect(tester.getTopLeft(label), start);
      },
    );
  }

  testWidgets('outgoing controls ignore taps during the exit', (tester) async {
    var count = 0;
    Widget host(bool visible) => MaterialApp(
      home: Center(
        child: MotionSwitcher(
          panel: true,
          child: visible
              ? GestureDetector(onTap: () => count++, child: const Text('Undo'))
              : const SizedBox.shrink(),
        ),
      ),
    );
    await tester.pumpWidget(host(true));
    await tester.pumpWidget(host(false));
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('Undo'), findsOneWidget);
    await tester.tapAt(tester.getCenter(find.text('Undo')));
    expect(count, 0);
    await tester.pumpAndSettle();
    expect(find.text('Undo'), findsNothing);
  });

  testWidgets(
    'rapid tab changes preserve the home branch and settle on one tab',
    (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: await testOverrides(),
          child: const LinkboxApp(),
        ),
      );
      await tester.pumpAndSettle();
      final home = tester.element(find.byType(HomePage));
      await tester.tap(find.text('Collections'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 80));
      expect(find.byType(HomePage), findsOneWidget);
      expect(find.byType(CollectionsPage), findsOneWidget);
      await tester.tap(find.text('Settings').last);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 70));
      await tester.tap(find.text('Links').last);
      await tester.pumpAndSettle();
      expect(tester.element(find.byType(HomePage)), same(home));
      expect(find.byType(CollectionsPage), findsNothing);
      expect(find.byType(SettingsPage), findsNothing);
    },
  );
}
