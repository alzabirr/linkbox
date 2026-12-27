import 'package:flutter_test/flutter_test.dart';
import 'package:linkbox/app/launch_reveal.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  for (final reduced in [false, true]) {
    testWidgets('launch runs only once, reduced motion: $reduced', (
      tester,
    ) async {
      Widget scene(String name) => MediaQuery(
        data: MediaQueryData(
          size: const Size(390, 844),
          disableAnimations: reduced,
        ),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: LaunchReveal(child: Text(name)),
        ),
      );
      await tester.pumpWidget(scene('First'));
      expect(find.byType(Image), reduced ? findsNothing : findsOneWidget);
      await tester.pump(const Duration(milliseconds: 1200));
      expect(find.byType(Image), findsNothing);
      await tester.pumpWidget(scene('Second'));
      expect(find.text('Second'), findsOneWidget);
      expect(find.byType(Image), findsNothing);
    });
  }
}
