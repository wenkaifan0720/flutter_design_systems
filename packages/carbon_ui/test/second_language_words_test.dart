// Carbon's tag in a second language: its close key's name is ui_core's word
// for dismiss with the tag's words, never Carbon's English "Dismiss". A name
// the app gives stays as given.
import 'package:carbon_ui/carbon_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

Future<void> _show(WidgetTester tester, Locale locale, Widget child) async {
  await tester.pumpWidget(
    CarbonApp(
      locale: locale,
      supportedLocales: RawWidgetsLocalizations.supportedLocales,
      home: Center(child: child),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('in German the close key says Schließen, Design', (tester) async {
    final semantics = tester.ensureSemantics();
    await _show(
      tester,
      const Locale('de'),
      CarbonTag(label: const Text('Design'), onClose: () {}),
    );
    expect(find.bySemanticsLabel('Schließen, Design'), findsOne);
    expect(find.bySemanticsLabel(RegExp('Dismiss')), findsNothing);
    semantics.dispose();
  });

  testWidgets('in Arabic, ui_core\'s word and its list separator', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _show(
      tester,
      const Locale('ar'),
      CarbonTag(label: const Text('تصميم'), onClose: () {}),
    );
    final words = RawWidgetsLocalizations.forLocale(const Locale('ar'));
    expect(
      find.bySemanticsLabel(
        '${words.modalBarrierDismissLabel}${words.listSeparator}تصميم',
      ),
      findsOne,
    );
    semantics.dispose();
  });

  testWidgets('English and a name of the app\'s own stay as they were', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _show(
      tester,
      const Locale('en'),
      CarbonTag(label: const Text('Design'), onClose: () {}),
    );
    expect(find.bySemanticsLabel('Dismiss Design'), findsOne);
    await _show(
      tester,
      const Locale('de'),
      CarbonTag(
        label: const Text('Design'),
        onClose: () {},
        closeSemanticLabel: 'Entfernen:',
      ),
    );
    expect(find.bySemanticsLabel('Entfernen: Design'), findsOne);
    semantics.dispose();
  });
}
