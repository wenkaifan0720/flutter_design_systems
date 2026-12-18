// A split button's main half takes what room is left beside the arrow, so
// a long label at a phone's 390 in Arabic at twice the text shortens with
// an ellipsis in place of running past the screen. A timeline entry is read
// by its words: its time, its title's text and its detail.
import 'package:flutter_test/flutter_test.dart';
import 'package:terminal_ui/terminal_parts.dart' show RawSplitAction;
import 'package:terminal_ui/terminal_ui.dart';
import 'package:ui_core_test/ui_core_test.dart';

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
    TermApp(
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

void main() {
  testWidgets('the main half shortens at 390, Arabic, 200%', (tester) async {
    await _show(
      tester,
      Align(
        alignment: AlignmentDirectional.topStart,
        child: TermSplitButton(
          label: const Text('انشر النسخة إلى بيئة الإنتاج'),
          onPressed: () {},
          actions: [RawSplitAction(label: 'معاينة', onPressed: () {})],
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    const DesignOverflowCheck(label: 'terminal')
        .check(tester.element(find.byType(TermSplitButton)))
        .verify();
    expect(
      tester.getRect(find.byType(TermSplitButton)).width,
      lessThanOrEqualTo(390 - 32),
    );
  });

  testWidgets("a timeline entry is read by its title's words", (tester) async {
    final semantics = tester.ensureSemantics();
    await _show(
      tester,
      const TermTimeline(
        entries: [
          TermTimelineEntry(
            time: '14:02',
            title: Text('build passed'),
            detail: 'in 2m',
            tone: TermTone.success,
          ),
        ],
      ),
      text: 1,
      locale: const Locale('en'),
    );
    expect(find.bySemanticsLabel('14:02, build passed, in 2m'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('Text')), findsNothing);
    semantics.dispose();
  });
}
