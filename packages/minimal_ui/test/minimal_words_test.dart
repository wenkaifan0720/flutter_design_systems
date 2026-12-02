// The words Minimal's parts say with no ui_core key are MinimalLocalizations'
// (English built in): an app's own words reach a date picker's pill, a
// table's sort action and a stat's change, where they were English in every
// language.
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:minimal_ui/minimal_ui.dart';

class _Words extends MinimalLocalizationsEn {
  const _Words();

  @override
  String get date => 'Datum';

  @override
  String get time => 'Uhrzeit';

  @override
  String get sort => 'sortieren';

  @override
  String trend(String change, {required bool up}) =>
      '${up ? 'gestiegen' : 'gefallen'} $change';
}

Widget _app(Widget child) => MaterialApp(
  localizationsDelegates: [
    MinimalLocalizations.delegateOf(const _Words()),
    RawWidgetsLocalizations.delegate,
    DefaultMaterialLocalizations.delegate,
    DefaultWidgetsLocalizations.delegate,
  ],
  builder: (context, app) => MinimalHost(
    light: MinimalThemeData.standard(Brightness.light),
    dark: MinimalThemeData.standard(Brightness.dark),
    brightness: Brightness.light,
    child: app!,
  ),
  home: Scaffold(
    body: Padding(padding: const EdgeInsets.all(24), child: child),
  ),
);

void main() {
  setUpAll(minimalLoadFonts);

  testWidgets("a date picker's pills say the app's words", (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      _app(
        MinimalDatePicker(
          labelText: 'Fällig',
          value: DateTime(2026, 3, 12, 9),
          mode: MinimalDatePickerMode.dateAndTime,
          onChanged: (_) {},
        ),
      ),
    );
    expect(find.bySemanticsLabel(RegExp(r'^Fällig, Datum')), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp(r'^Fällig, Uhrzeit')), findsOneWidget);
    semantics.dispose();
  });

  testWidgets("a table's sort action and a stat's change say the app's words", (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      _app(
        Column(
          children: [
            MinimalTable(
              columns: const [
                MinimalColumn(
                  'Menge',
                  width: 60,
                  numeric: true,
                  sortable: true,
                ),
                MinimalColumn('Name'),
              ],
              rows: const [
                MinimalTableRow([MinimalCell('3'), MinimalCell('Hanna')]),
              ],
              onSort: (_, _) {},
            ),
            const MinimalStat(label: 'Umsatz', value: '4,2k', delta: '12%'),
          ],
        ),
      ),
    );
    expect(find.bySemanticsLabel('Menge, sortieren'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('gestiegen 12%')), findsOneWidget);
    semantics.dispose();
  });
}
