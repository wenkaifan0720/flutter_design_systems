// CHANGELOG 5.0.0's "Moving from 4.x" lines, as an app writes them: Material
// widgets under Terminal get their words from the app.
import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoLocalizations, GlobalCupertinoLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart'
    show
        GlobalMaterialLocalizations,
        Material,
        MaterialLocalizations,
        MaterialType,
        TextField;
import 'package:terminal_ui/terminal_ui.dart';

late BuildContext _page;

Widget _app({
  Iterable<LocalizationsDelegate<dynamic>>? delegates,
  Locale? locale,
}) => TermApp(
  localizationsDelegates: delegates,
  supportedLocales: const [Locale('en'), Locale('de')],
  locale: locale,
  home: TermScreen(
    title: const Text('deploys'),
    body: Builder(
      builder: (context) {
        _page = context;
        return const Material(
          type: MaterialType.transparency,
          child: TextField(),
        );
      },
    ),
  ),
);

void main() {
  testWidgets("without the app's delegates a Material widget finds no words", (
    tester,
  ) async {
    await tester.pumpWidget(_app());
    expect(tester.takeException(), isFlutterError);
    expect(
      Localizations.of<MaterialLocalizations>(_page, MaterialLocalizations),
      isNull,
    );
  });

  testWidgets('with GlobalMaterialLocalizations.delegates it has them, in the '
      "app's language", (tester) async {
    await tester.pumpWidget(
      _app(
        delegates: GlobalMaterialLocalizations.delegates,
        locale: const Locale('de'),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(TextField), findsOneWidget);
    expect(MaterialLocalizations.of(_page).pasteButtonLabel, 'Einsetzen');
    expect(CupertinoLocalizations.of(_page).pasteButtonLabel, 'Einsetzen');
  });

  testWidgets('Cupertino widgets alone take GlobalCupertinoLocalizations', (
    tester,
  ) async {
    await tester.pumpWidget(
      TermApp(
        localizationsDelegates: GlobalCupertinoLocalizations.delegates,
        supportedLocales: const [Locale('en'), Locale('de')],
        locale: const Locale('de'),
        home: TermScreen(
          title: const Text('deploys'),
          body: Builder(
            builder: (context) {
              _page = context;
              return const SizedBox();
            },
          ),
        ),
      ),
    );
    expect(CupertinoLocalizations.of(_page).pasteButtonLabel, 'Einsetzen');
  });
}
