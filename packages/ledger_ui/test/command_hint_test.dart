// The hint of an empty command palette: a plain English sentence, ui_core's hint in another language, and the app's own
// words over both.
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_ui.dart';

import 'support/plain_page.dart';

class _Words extends LedgerLocalizations {
  const _Words();

  @override
  String get commandHint => 'Befehl eingeben';
}

Widget _app(Locale locale, {String? hintText, LedgerLocalizations? words}) =>
    WidgetsApp(
      color: const Color(0xFF000000),
      locale: locale,
      supportedLocales: RawWidgetsLocalizations.supportedLocales,
      pageRouteBuilder: ledgerPages,
      debugShowCheckedModeBanner: false,
      localizationsDelegates: [
        if (words != null) LedgerLocalizations.delegateOf(words),
        RawWidgetsLocalizations.delegate,
      ],
      builder: (context, page) => LedgerHost(currency: 'EUR', child: page!),
      home: plainPage(
        LedgerCommandPalette(
          commands: const [LedgerCommand(label: 'Neue Buchung')],
          hintText: hintText,
        ),
      ),
    );

void main() {
  testWidgets('it says what to type in English', (tester) async {
    await tester.pumpWidget(_app(const Locale('en')));
    await tester.pumpAndSettle();
    expect(find.text('Type a command or search'), findsOneWidget);
  });

  for (final locale in const [Locale('de'), Locale('ja')]) {
    testWidgets("it is ui_core's hint in $locale", (tester) async {
      await tester.pumpWidget(_app(locale));
      await tester.pumpAndSettle();
      final shared = RawWidgetsLocalizations.of(
        tester.element(find.byType(LedgerCommandPalette)),
      );
      expect(find.text(shared.commandPaletteHint), findsOneWidget);
      expect(find.text('Type a command or search'), findsNothing);
    });
  }

  testWidgets("the app's words and the palette's own stand over it", (
    tester,
  ) async {
    await tester.pumpWidget(_app(const Locale('de'), words: const _Words()));
    await tester.pumpAndSettle();
    expect(find.text('Befehl eingeben'), findsOneWidget);
    await tester.pumpWidget(
      _app(const Locale('de'), words: const _Words(), hintText: 'Wohin?'),
    );
    await tester.pumpAndSettle();
    expect(find.text('Wohin?'), findsOneWidget);
    expect(find.text('Befehl eingeben'), findsNothing);
  });
}
