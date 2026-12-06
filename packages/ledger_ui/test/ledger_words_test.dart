// Ledger's own words in an app's language: an app that registers its
// translation (LedgerLocalizations.delegateOf) hears it from the parts that
// fall back on Ledger's words, and a part's own text still stands over it.
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_ui.dart';
import 'package:ui_core/ui_core.dart';

class _Words extends LedgerLocalizations {
  const _Words();

  @override
  String get chooseOne => 'Eins wählen';

  @override
  String get working => 'Läuft…';
}

Widget _app(Widget child) => MaterialApp(
  debugShowCheckedModeBanner: false,
  localizationsDelegates: [
    LedgerLocalizations.delegateOf(const _Words()),
    RawWidgetsLocalizations.delegate,
    DefaultMaterialLocalizations.delegate,
    DefaultWidgetsLocalizations.delegate,
  ],
  builder: (context, page) => LedgerHost(currency: 'EUR', child: page!),
  home: Scaffold(body: Center(child: child)),
);

void main() {
  testWidgets("the app's words reach the parts that fall back on Ledger's", (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            LedgerSelect<String>(
              labelText: 'Währung',
              value: null,
              items: const [LedgerSelectItem(value: 'EUR', label: 'Euro')],
              onChanged: (_) {},
            ),
            const LedgerActionBar(label: Text('Zahlen'), busy: true),
          ],
        ),
      ),
    );
    expect(find.text('Eins wählen'), findsOneWidget);
    expect(find.text('Läuft…'), findsOneWidget);
  });

  testWidgets("a part's own words stand over the app's translation", (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        const LedgerActionBar(
          label: Text('Zahlen'),
          busy: true,
          busyLabel: Text('Bitte warten'),
        ),
      ),
    );
    expect(find.text('Bitte warten'), findsOneWidget);
    expect(find.text('Läuft…'), findsNothing);
  });

  testWidgets('a translation for German leaves an English page in English', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: [
          LedgerLocalizations.delegateOf(
            const _Words(),
            isSupported: (l) => l.languageCode == 'de',
          ),
          RawWidgetsLocalizations.delegate,
          DefaultMaterialLocalizations.delegate,
          DefaultWidgetsLocalizations.delegate,
        ],
        builder: (context, page) => LedgerHost(currency: 'USD', child: page!),
        home: const Scaffold(
          body: Center(child: LedgerActionBar(label: Text('Pay'), busy: true)),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.text('Working…'), findsOneWidget);
  });

  testWidgets("with no translation registered, Ledger's English", (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, page) => LedgerHost(currency: 'USD', child: page!),
        home: const Scaffold(
          body: Center(child: LedgerActionBar(label: Text('Pay'), busy: true)),
        ),
      ),
    );
    expect(find.text('Working…'), findsOneWidget);
  });
}
