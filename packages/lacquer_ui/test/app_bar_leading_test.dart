import 'package:flutter_test/flutter_test.dart';
import 'package:lacquer_ui/lacquer_ui.dart';

void main() {
  for (final rtl in [false, true]) {
    testWidgets(
      'an app bar sets its leading before the title, after the back button (${rtl ? 'RTL' : 'LTR'})',
      (tester) async {
        const mark = Key('mark');
        await tester.pumpWidget(
          LacquerApp(
            home: Directionality(
              textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
              child: LacquerAppBar(
                title: const Text('Shelf'),
                onBack: () {},
                leading: const SizedBox(key: mark, width: 24, height: 24),
              ),
            ),
          ),
        );
        final back = tester.getRect(find.byType(LacquerIconButton));
        final lead = tester.getRect(find.byKey(mark));
        final title = tester.getRect(find.text('Shelf'));
        if (rtl) {
          expect(back.left, greaterThanOrEqualTo(lead.right));
          expect(lead.left, greaterThanOrEqualTo(title.right));
        } else {
          expect(back.right, lessThanOrEqualTo(lead.left));
          expect(lead.right, lessThanOrEqualTo(title.left));
        }
        expect((lead.center.dy - back.center.dy).abs(), lessThan(1));
      },
    );
  }
}
