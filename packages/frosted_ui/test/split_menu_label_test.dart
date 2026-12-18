// A split button's chevron is named for what it opens: "More options" in
// English, the reader's words in another language (ui_core's), or the
// app's own menuLabel.
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_ui.dart';

/// Shows [part] on a page [width] wide, in [locale], its words at [text] times their size.
Future<void> _show(
  WidgetTester tester,
  Widget part, {
  double width = 390,
  double text = 2,
  Locale locale = const Locale('ar'),
}) async {
  tester.view
    ..physicalSize = Size(width, 1600)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  tester.platformDispatcher.textScaleFactorTestValue = text;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  await tester.pumpWidget(
    FrostedApp(
      locale: locale,
      supportedLocales: const [Locale('en'), Locale('ar'), Locale('de')],
      home: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: part,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Widget _split({String? menuLabel}) => FrostedSplitButton(
  label: const Text('Save'),
  onPressed: () {},
  menuLabel: menuLabel,
  actions: [FrostedSplitAction(label: const Text('Save as'), onPressed: () {})],
);

void main() {
  testWidgets('the chevron is "More options" by default', (tester) async {
    final semantics = tester.ensureSemantics();
    await _show(tester, _split(), text: 1, locale: const Locale('en'));
    expect(find.bySemanticsLabel('More options'), findsOneWidget);
    expect(find.bySemanticsLabel('More'), findsNothing);
    semantics.dispose();
  });

  testWidgets("the chevron takes the reader's language", (tester) async {
    final semantics = tester.ensureSemantics();
    await _show(tester, _split());
    expect(find.bySemanticsLabel('خيارات أخرى'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets("the chevron takes the app's menuLabel", (tester) async {
    final semantics = tester.ensureSemantics();
    await _show(
      tester,
      _split(menuLabel: 'Other ways to save'),
      text: 1,
      locale: const Locale('en'),
    );
    expect(find.bySemanticsLabel('Other ways to save'), findsOneWidget);
    semantics.dispose();
  });
}
