// A date field shows its day in Gloss's one format with the year
// (GlossFormat.mediumDate: in English its month short, the day, the year,
// as Material writes it), not the day's name in full.
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';
import 'package:gloss_ui/gloss_ui.dart';

import 'palette_fixtures.dart';

void main() {
  testWidgets('a date field shows the medium date with its year', (t) async {
    final day = DateTime(2026, 11, 26);
    late String medium, full;
    await t.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF0E7652),
        builder: (context, _) => GlossTheme(
          data: testTheme('jade', Brightness.light),
          child: Builder(
            builder: (context) {
              medium = GlossFormat.mediumDate(context, day);
              full = RawWidgetsLocalizations.of(context).formatFullDate(day);
              return Center(
                child: SizedBox(
                  width: 320,
                  child: GlossDatePicker(
                    labelText: 'Started',
                    value: day,
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2030),
                    onChanged: (_) {},
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
    expect(medium, 'Nov 26, 2026');
    expect(medium, isNot(full));
    expect(find.text(medium), findsOneWidget);
    expect(find.text(full), findsNothing);
  });
}
