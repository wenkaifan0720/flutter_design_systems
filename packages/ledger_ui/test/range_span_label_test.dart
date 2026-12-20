// A range picker writes its span in the app's words: a project's days in
// Arabic, not "102 days" pasted from an English unit.
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_ui.dart';
import 'package:ui_core/ui_core.dart';

void main() {
  testWidgets('a range picker writes its span with spanLabel', (t) async {
    t.view.physicalSize = const Size(390, 844);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF000000),
        locale: const Locale('ar'),
        supportedLocales: RawWidgetsLocalizations.supportedLocales,
        localizationsDelegates: const [RawWidgetsLocalizations.delegate],
        builder: (context, _) => Directionality(
          textDirection: TextDirection.rtl,
          child: LedgerHost(
            currency: 'USD',
            brightness: Brightness.light,
            child: Align(
              alignment: Alignment.topCenter,
              child: SizedBox(
                width: 340,
                child: LedgerDateRangePicker(
                  firstDate: DateTime(2026, 8),
                  lastDate: DateTime(2026, 8, 31),
                  currentDate: DateTime(2026, 8, 12),
                  value: LedgerDateRange(
                    DateTime(2026, 8, 10),
                    DateTime(2026, 8, 13),
                  ),
                  spanLabel: (nights) => 'عدد الأيام: ${nights + 1}',
                  onChanged: (_) {},
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(find.text('عدد الأيام: 4'), findsOneWidget);
    expect(find.textContaining('nights'), findsNothing);
  });
}
