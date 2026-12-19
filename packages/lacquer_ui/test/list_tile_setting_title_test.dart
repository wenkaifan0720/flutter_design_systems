// A LacquerListTile pressed to change its value (a setting) is drawn as
// LacquerSwitchListTile beside it is, its title and height the same; one
// that only shows its value draws the title as a quiet key.
import 'package:flutter_test/flutter_test.dart';
import 'package:lacquer_ui/lacquer_ui.dart';

import 'law_support.dart';

TextStyle _titleStyle(WidgetTester tester, String words) {
  final text = tester.widget<RichText>(
    find.byWidgetPredicate(
      (w) => w is RichText && w.text.toPlainText() == words,
    ),
  );
  return text.text.style!;
}

void main() {
  setUpAll(loadLacquerFonts);

  testWidgets('a setting row keeps the row title; a fact row keys it', (
    tester,
  ) async {
    await tester.pumpWidget(
      LacquerApp(
        home: Align(
          alignment: Alignment.topCenter,
          child: SizedBox(
            width: 360,
            child: LacquerListGroup(
              children: [
                LacquerSwitchListTile(
                  title: const Text('Reminder'),
                  value: true,
                  onChanged: (_) {},
                ),
                LacquerListTile(
                  title: const Text('Reminder time'),
                  value: const Text('09:00'),
                  onTap: () {},
                ),
                const LacquerListTile(
                  title: Text('Created'),
                  value: Text('Monday'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final row = _titleStyle(tester, 'Reminder');
    final setting = _titleStyle(tester, 'Reminder time');
    final fact = _titleStyle(tester, 'Created');
    expect(setting.fontSize, row.fontSize);
    expect(setting.fontWeight, row.fontWeight);
    expect(setting.color, row.color);
    expect(fact.color, isNot(row.color));
    expect(
      tester.getSize(find.byType(LacquerListTile).first).height,
      tester.getSize(find.byType(LacquerSwitchListTile)).height,
    );
  });
}
