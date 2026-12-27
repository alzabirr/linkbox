import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linkbox/core/widgets/mascot.dart';

void main() {
  for (final mood in MascotMood.values) {
    testWidgets(
      '$mood animates without changing layout and respects reduced motion',
      (tester) async {
        Widget scene(bool reduce) => MediaQuery(
          data: MediaQueryData(disableAnimations: reduce),
          child: Center(child: Mascot(mood)),
        );
        await tester.pumpWidget(scene(false));
        await tester.pump(const Duration(seconds: 4));
        await tester.pump(const Duration(milliseconds: 80));
        expect(tester.binding.hasScheduledFrame, isTrue);
        expect(tester.getSize(find.byType(Mascot)), const Size.square(110));
        await tester.pumpWidget(scene(true));
        await tester.pump(const Duration(seconds: 4));
        expect(tester.binding.hasScheduledFrame, isFalse);
        await tester.pumpWidget(const SizedBox());
      },
    );
  }
}
