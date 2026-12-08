// Fluent2App gives Flutter's widget words in ui_core's languages
// (RawWidgetsLocalizations.delegates): a reader in German hears a reorderable
// row's actions in German, and Arabic reads right to left.
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart' show RawWidgetsLocalizations;

Future<BuildContext> _home(WidgetTester tester, Locale locale) async {
  await tester.pumpWidget(
    Fluent2App(
      locale: locale,
      supportedLocales: RawWidgetsLocalizations.supportedLocales,
      home: const Text('Home'),
    ),
  );
  return tester.element(find.text('Home'));
}

void main() {
  testWidgets("in German, Flutter's widget words are German", (tester) async {
    final context = await _home(tester, const Locale('de'));
    final words = WidgetsLocalizations.of(context);
    expect(
      words.reorderItemUp,
      isNot(const DefaultWidgetsLocalizations().reorderItemUp),
    );
    expect(words.textDirection, TextDirection.ltr);
  });

  testWidgets('in Arabic, the app reads right to left', (tester) async {
    final context = await _home(tester, const Locale('ar'));
    expect(Directionality.of(context), TextDirection.rtl);
    expect(
      WidgetsLocalizations.of(context).reorderItemUp,
      isNot(const DefaultWidgetsLocalizations().reorderItemUp),
    );
  });

  testWidgets("an app's own WidgetsLocalizations delegate comes first", (
    tester,
  ) async {
    await tester.pumpWidget(
      const Fluent2App(
        locale: Locale('de'),
        supportedLocales: RawWidgetsLocalizations.supportedLocales,
        localizationsDelegates: [DefaultWidgetsLocalizations.delegate],
        home: Text('Home'),
      ),
    );
    final context = tester.element(find.text('Home'));
    expect(
      WidgetsLocalizations.of(context).reorderItemUp,
      const DefaultWidgetsLocalizations().reorderItemUp,
    );
  });
}
