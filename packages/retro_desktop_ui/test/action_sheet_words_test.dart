// An action sheet opened with no cancelLabel says Cancel in the app's
// language (ui_core's RawWidgetsLocalizations): "Abbrechen" in German,
// "Cancel" where no words are registered; a label given is said as given.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart'
    show GlobalMaterialLocalizations, MaterialApp;
import 'package:retro_desktop_ui/retro_desktop_ui.dart';
import 'package:ui_core/ui_core.dart';

Future<void> _open(
  WidgetTester t, {
  Locale? locale,
  String? cancelLabel,
}) async {
  t.view.physicalSize = const Size(390, 844);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      locale: locale,
      supportedLocales: locale == null
          ? const [Locale('en')]
          : RawWidgetsLocalizations.supportedLocales,
      localizationsDelegates: locale == null
          ? null
          : const [
              RawWidgetsLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
      builder: (context, page) =>
          RetroDesktopHost(brightness: Brightness.light, child: page!),
      home: Builder(
        builder: (context) => Center(
          child: RetroDesktopButton(
            const Text('More'),
            onPressed: () => showRetroDesktopActionSheet(
              context,
              title: 'Notes',
              cancelLabel: cancelLabel,
              actions: [
                RetroDesktopActionSheetAction('Duplicate', onPressed: () {}),
              ],
            ),
          ),
        ),
      ),
    ),
  );
  await t.tap(find.text('More'));
  await t.pumpAndSettle();
}

void main() {
  testWidgets('with no words registered it says Cancel', (t) async {
    await _open(t);
    expect(find.text('Cancel'), findsOneWidget);
  });

  testWidgets("in German it says the language's Cancel", (t) async {
    await _open(t, locale: const Locale('de'));
    expect(
      find.text(
        RawWidgetsLocalizations.forLocale(const Locale('de')).cancelButtonLabel,
      ),
      findsOneWidget,
    );
    expect(find.text('Abbrechen'), findsOneWidget);
    expect(find.text('Cancel'), findsNothing);
  });

  testWidgets('a label given is said as given, and closes the sheet', (
    t,
  ) async {
    await _open(t, cancelLabel: 'Keep');
    await t.tap(find.text('Keep'));
    await t.pumpAndSettle();
    expect(find.text('Duplicate'), findsNothing);
  });
}
