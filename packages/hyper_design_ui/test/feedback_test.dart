import 'package:flutter_test/flutter_test.dart';
import 'package:hyper_design_ui/hyper_design_ui.dart';

import 'support.dart';

void main() {
  buildsEverywhere({
    'A meter': () => const HyperMeter(value: 46, max: 64),
    'An empty meter': () => const HyperMeter(value: 0),
    'A full meter': () => const HyperMeter(value: 1),
    'A skeleton': () => const HyperSkeleton(),
    'A skeleton of a row': () => const Row(
      children: [
        HyperSkeleton.circle(),
        SizedBox(width: 12),
        Expanded(child: HyperSkeleton.text()),
      ],
    ),
  });

  group('A meter', () {
    testWidgets('says its reading', (tester) async {
      await show(
        tester,
        const HyperMeter(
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
        const HyperMeter(
          value: 0.5,
          style: HyperStyle(minimumSize: WidgetStatePropertyAll(Size(40, 10))),
        ),
      );
      expect(tester.getSize(find.byType(HyperMeter)).height, 10);
    });
  });

  group('A skeleton', () {
    testWidgets('stands still for someone who asks for less motion', (
      tester,
    ) async {
      await show(
        tester,
        const RawMotionScope(mode: RawMotionMode.off, child: HyperSkeleton()),
      );
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('of a line is as high as the words', (tester) async {
      await show(tester, const HyperSkeleton.text(), settle: false);
      final usual = tester.getSize(find.byType(HyperSkeleton)).height;
      await show(tester, const HyperSkeleton.text(), scale: 2, settle: false);
      expect(tester.getSize(find.byType(HyperSkeleton)).height, usual * 2);
    });
  });
}
