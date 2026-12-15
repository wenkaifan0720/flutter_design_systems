// Legends in capitals follow the app's language (a Turkish i keeps its dot,
// Greek capitals drop their accents), and a screen reader hears the words as
// written.
import 'package:appliance_ui/appliance_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

const _cases = [
  (Locale('tr'), 'Bilgi', 'BİLGİ', 'ılgaz işık', 'Iİ'),
  (Locale('el'), 'Κράτηση', 'ΚΡΑΤΗΣΗ', 'Άννα Ίριδα', 'ΑΙ'),
];

Future<void> _show(WidgetTester tester, Locale locale, Widget child) async {
  tester.view.devicePixelRatio = 2;
  tester.view.physicalSize = const Size(1200, 2400);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ApplianceApp(
      home: Localizations(
        locale: locale,
        delegates: const [
          RawWidgetsLocalizations.delegate,
          DefaultWidgetsLocalizations.delegate,
        ],
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: ApplianceHost(
            brightness: Brightness.light,
            child: SingleChildScrollView(child: child),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(applianceLoadFonts);

  for (final (locale, words, capitals, name, initials) in _cases) {
    testWidgets('legends and initials in ${locale.languageCode} capitals', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await _show(
        tester,
        locale,
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ApplianceTag(Text(words)),
            ApplianceStat(label: words, value: '12'),
            ApplianceSectionHeader(Text(words)),
            ApplianceDescriptionList(items: [(words, '12')]),
            ApplianceTable(
              columns: [ApplianceTableColumn(Text(words))],
              rows: const [
                ['12'],
              ],
            ),
            ApplianceMessageBubble(
              side: RawChatSide.incoming,
              text: '12',
              sender: words,
            ),
            SizedBox(
              height: 400,
              child: ApplianceSideNavigation(
                legend: words,
                selectedIndex: 0,
                onSelected: (_) {},
                destinations: const [
                  ApplianceDestination(
                    icon: SizedBox.square(),
                    label: Text('12'),
                  ),
                  ApplianceDestination(
                    icon: SizedBox.square(),
                    label: Text('13'),
                  ),
                ],
              ),
            ),
            ApplianceAvatar(name: name),
          ],
        ),
      );
      expect(find.text(capitals), findsNWidgets(7));
      expect(find.text(initials), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp(capitals)), findsNothing);
      expect(find.bySemanticsLabel(RegExp(words)), findsWidgets);
      semantics.dispose();
    });
  }
}
