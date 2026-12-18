// A select in a popover: a pick in its list takes the option, and the
// popover it was opened from stays open.
import 'package:flutter_test/flutter_test.dart';
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:ui_core/ui_core.dart' show RawButton, RawPopover;

// ui_core's popover under a button, holding [content]: the case a Stint
// screen met, a select in a popover.
Widget _inPopover(Widget content) => RawPopover(
  anchorBuilder: (context, anchor) => RawButton(
    onPressed: anchor.toggle,
    builder: (context, states, _) => const Text('Filters'),
  ),
  overlayBuilder: (context, info) => SizedBox(
    width: 320,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [const Text('In the popover'), content],
    ),
  ),
);

Finder get _surface => find.text('In the popover');

Future<void> _openPopover(WidgetTester tester) async {
  await tester.tap(find.text('Filters'));
  await tester.pumpAndSettle();
  expect(_surface, findsOneWidget);
}

// Opens the list from [trigger], picks [option] in it.
Future<void> _pick(WidgetTester tester, Finder trigger, String option) async {
  await tester.tap(trigger);
  await tester.pumpAndSettle();
  await tester.tap(find.text(option).last);
  await tester.pumpAndSettle();
}

Future<void> _pump(WidgetTester tester, Widget child, Size size) async {
  tester.view.physicalSize = size * 2;
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    Fluent2App(
      builder: (c, home) => Fluent2Host(child: home!),
      home: Builder(
        builder: (context) => ColoredBox(
          color: context.fluent2Theme.background,
          child: Align(alignment: Alignment.topCenter, child: child),
        ),
      ),
    ),
  );
}

void main() {
  const options = [
    Fluent2Option('general', 'General'),
    Fluent2Option('design', 'Design'),
  ];

  // The desk's list over the page, the phone's sheet.
  for (final size in const [Size(1280, 800), Size(390, 844)]) {
    testWidgets('at ${size.width.toInt()} a pick in the list of a select in '
        'a popover takes the option and leaves the popover open', (
      tester,
    ) async {
      String? value;
      await _pump(
        tester,
        _inPopover(
          StatefulBuilder(
            builder: (context, set) => Fluent2Select<String>(
              semanticLabel: 'Channel',
              prompt: 'Choose a channel',
              options: options,
              value: value,
              onChanged: (v) => set(() => value = v),
            ),
          ),
        ),
        size,
      );
      await _openPopover(tester);
      await _pick(tester, find.text('Choose a channel'), 'Design');
      expect(value, 'design');
      expect(_surface, findsOneWidget, reason: 'the popover stays open');
    });
  }

  testWidgets('a pick in a menu opened in a popover leaves the popover open', (
    tester,
  ) async {
    String? picked;
    await _pump(
      tester,
      _inPopover(
        Builder(
          builder: (context) => Fluent2Button(
            onPressed: () async => picked = await showFluent2Menu<String>(
              context,
              items: const [
                Fluent2MenuItem('rename', 'Rename'),
                Fluent2MenuItem('move', 'Move'),
              ],
            ),
            child: const Text('More'),
          ),
        ),
      ),
      const Size(1280, 800),
    );
    await _openPopover(tester);
    await _pick(tester, find.text('More'), 'Move');
    expect(picked, 'move');
    expect(_surface, findsOneWidget, reason: 'the popover stays open');
  });
}
