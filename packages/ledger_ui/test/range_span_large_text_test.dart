// A range picker's span keeps within its row at twice the text size, in
// Arabic: at its natural width it ran past the row's end.
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_ui.dart';
import 'package:ui_core/ui_core.dart';

void main() {
  testWidgets('a range picker fits 342 at 200% in Arabic', (t) async {
    t.view.physicalSize = const Size(390, 844);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF000000),
        locale: const Locale('ar'),
        supportedLocales: RawWidgetsLocalizations.supportedLocales,
        localizationsDelegates: const [RawWidgetsLocalizations.delegate],
        builder: (context, _) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(2)),
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: LedgerHost(
              currency: 'USD',
              brightness: Brightness.dark,
              child: Align(
                alignment: Alignment.topCenter,
                child: SizedBox(
                  width: 342,
                  child: SingleChildScrollView(
                    child: LedgerDateRangePicker(
                      firstDate: DateTime(2026),
                      lastDate: DateTime(2027, 12, 31),
                      currentDate: DateTime(2026, 11, 20),
                      value: LedgerDateRange(
                        DateTime(2026, 9, 7),
                        DateTime(2026, 12, 18),
                      ),
                      spanLabel: (nights) => 'عدد الأيام: ١٠٣',
                      onChanged: (_) {},
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
    expect(find.text('عدد الأيام: ١٠٣'), findsOneWidget);
  });
}
