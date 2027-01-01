import 'package:flutter_test/flutter_test.dart';
import 'package:one_design_ui/one_design_ui.dart';

import 'support.dart';

void main() {
  buildsEverywhere({
    'A meter': () => const OneMeter(value: 46, max: 64),
    'An empty meter': () => const OneMeter(value: 0),
    'A full meter': () => const OneMeter(value: 1),
    'A skeleton': () => const OneSkeleton(),
    'A skeleton of a row': () => const Row(
      children: [
        OneSkeleton.circle(),
        SizedBox(width: 12),
        Expanded(child: OneSkeleton.text()),
      ],
    ),
  });

  group('A meter', () {
    testWidgets('says its reading', (tester) async {
      await show(
        tester,
        const OneMeter(
          value: 46,
          max: 64,
          semanticLabel: 'Storage',
          semanticValue: '46 of 64 GB',
        ),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Storage')),
        isSemantics(value: '46 of 64 GB'),
      );
    });

    testWidgets('is as high as its style says', (tester) async {
      await show(
        tester,
        const OneMeter(
          value: 0.5,
          style: OneStyle(minimumSize: WidgetStatePropertyAll(Size(40, 10))),
        ),
      );
      expect(tester.getSize(find.byType(OneMeter)).height, 10);
    });
  });

  testWidgets('A ring says how far it has come', (tester) async {
    await show(
      tester,
      const OneProgressRing(value: 0.4, size: 40, semanticLabel: 'Upload'),
    );
    expect(tester.getSize(find.byType(OneProgressRing)), const Size(40, 40));
    expect(
      tester.getSemantics(find.bySemanticsLabel('Upload')),
      isSemantics(value: '40'),
    );
    // It fills from the top, the way the hands of a clock go.
    final box = tester.getRect(find.byType(OneProgressRing));
    final picture = await seen(tester);
    final right = colorAt(
      tester,
      picture,
      box.centerRight - const Offset(3, 0),
    );
    final left = colorAt(tester, picture, box.centerLeft + const Offset(3, 0));
    expect(near(right, OneThemeData.light().colors.accent, 0.04), isTrue);
    expect(near(left, right, 0.1), isFalse);
  });

  group('A skeleton', () {
    testWidgets('stands still for someone who asks for less motion', (
      tester,
    ) async {
      await show(
        tester,
        const RawMotionScope(mode: RawMotionMode.off, child: OneSkeleton()),
      );
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('of a line is as high as the words', (tester) async {
      await show(tester, const OneSkeleton.text(), settle: false);
      final usual = tester.getSize(find.byType(OneSkeleton)).height;
      await show(tester, const OneSkeleton.text(), scale: 2, settle: false);
      expect(tester.getSize(find.byType(OneSkeleton)).height, usual * 2);
    });
  });
}
