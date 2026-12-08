// Each signature option drawn on a few parts (a raised pane with a field, a divider, a button and a checkbox), by
// day and by night, at 2x: the options sheet. `flutter test --update-goldens --tags goldens test/options_test.dart`
// records them; untagged, each option builds without an exception.
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminal_ui/terminal_ui.dart';

import 'faces.dart';
import 'support/plain_page.dart';

final bool _recorded =
    autoUpdateGoldenFiles || Directory('test/goldens').existsSync();

typedef _Option = ({
  String group,
  String name,
  TermThemeData Function(TermThemeData base) apply,
});

final List<_Option> _options = [
  for (final (name, box) in [
    ('light', TermBoxSet.light),
    ('heavy', TermBoxSet.heavy),
    ('doubled', TermBoxSet.doubled),
    ('rounded', TermBoxSet.rounded),
    ('dashed', TermBoxSet.dashed),
    ('ascii', TermBoxSet.ascii),
  ])
    (group: 'box', name: name, apply: (t) => t.copyWith(box: box)),
  for (final (name, brackets) in [
    ('standard', TermBracketSet.standard),
    (
      'angle',
      const TermBracketSet(
        button: TermBrackets.angle,
        checkbox: TermBrackets.angle,
      ),
    ),
    (
      'none',
      const TermBracketSet(
        button: TermBrackets.none,
        checkbox: TermBrackets.none,
      ),
    ),
    (
      'glyphs',
      const TermBracketSet(
        button: TermBrackets.glyphs('{', '}'),
        checkbox: TermBrackets.glyphs('|', '|'),
      ),
    ),
  ])
    (
      group: 'brackets',
      name: name,
      apply: (t) => t.copyWith(brackets: brackets),
    ),
  for (final (name, cursor) in [
    ('block', TermCursor.block),
    ('bar', TermCursor.bar),
    ('underline', TermCursor.underline),
    ('outline', TermCursor.outline),
  ])
    (group: 'cursor', name: name, apply: (t) => t.copyWith(cursor: cursor)),
  for (final (name, spinner) in [
    ('braille', TermSpinnerFrames.braille),
    ('dots', TermSpinnerFrames.dots),
    ('line', TermSpinnerFrames.line),
    ('pulse', TermSpinnerFrames.pulse),
  ])
    (group: 'spinner', name: name, apply: (t) => t.copyWith(spinner: spinner)),
  for (final (name, bars) in [
    ('blocks', TermBarGlyphs.blocks),
    ('shades', TermBarGlyphs.shades),
    ('ascii', TermBarGlyphs.ascii),
    ('braille', TermBarGlyphs.braille),
    ('dots', TermBarGlyphs.dots),
  ])
    (group: 'bars', name: name, apply: (t) => t.copyWith(bars: bars)),
  for (final (name, crt) in [
    ('off', TermCrt.off),
    ('subtle', TermCrt.subtle),
    ('phosphor', TermCrt.phosphor),
    ('amber', TermCrt.amber),
  ])
    (group: 'screen', name: name, apply: (t) => t.copyWith(crt: crt)),
  for (final (name, glyphs) in [
    ('standard', TermGlyphs.standard),
    (
      'ascii',
      const TermGlyphs(
        check: '+',
        cross: 'x',
        close: 'x',
        more: '~',
        dropdown: 'v',
        expanded: 'v',
        collapsed: '>',
        collapsedRtl: '<',
        chevronStart: '<',
        chevronEnd: '>',
        back: '<',
        forward: '>',
        up: '^',
        down: 'v',
        sortAscending: '^',
        sortDescending: 'v',
        filled: '*',
        hollow: 'o',
        dot: '.',
      ),
    ),
    (
      'soft',
      TermGlyphs.standard.copyWith(
        check: '✓',
        checkbox: '✓',
        cross: '×',
        close: '×',
        filled: '●',
        hollow: '○',
        collapsed: '›',
        collapsedRtl: '‹',
        chevronStart: '‹',
        chevronEnd: '›',
        dot: '·',
      ),
    ),
  ])
    (group: 'glyphs', name: name, apply: (t) => t.copyWith(glyphs: glyphs)),
  for (final (name, grid) in [
    ('standard 15 on 24', const TermGrid()),
    ('compact 13 on 20', const TermGrid(fontSize: 13, lineHeight: 20)),
    ('roomy 17 on 28', const TermGrid(fontSize: 17, lineHeight: 28)),
  ])
    (group: 'grid', name: name, apply: (t) => t.copyWith(grid: grid)),
  // Past Terminal's laws (an app's choice, not a preset's): a face of the
  // app's own, Terminal's standing in for the glyphs it lacks.
  (
    group: 'grid',
    name: 'off-law own face',
    apply: (t) => t.copyWith(
      font: const TermFont(
        family: 'LiberationMono',
        advance: 0.6,
        package: 'terminal_ui',
        fallback: ['JetBrainsMono'],
      ),
    ),
  ),
];

// The parts the glyphs' options show on: a check, two radios, a chosen chip,
// a closed disclosure, a select and a notice.
class _Marks extends StatelessWidget {
  const _Marks();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(12),
    child: TermPane(
      raised: true,
      title: const Text('deploy'),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 18,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              TermCheckbox(
                value: true,
                onChanged: (_) {},
                label: const Text('dry run'),
              ),
              TermRadio<String>(
                value: 'staging',
                groupValue: 'staging',
                onChanged: (_) {},
                label: const Text('staging'),
              ),
              TermRadio<String>(
                value: 'live',
                groupValue: 'staging',
                onChanged: (_) {},
                label: const Text('live'),
              ),
            ],
          ),
          TermChip(
            label: const Text('failed'),
            selected: true,
            onSelected: (_) {},
          ),
          const TermDisclosure(
            title: Text('details'),
            child: SizedBox.shrink(),
          ),
          TermSelect<String>(
            labelText: 'env',
            items: const [TermSelectItem(value: 'staging', label: 'staging')],
            value: 'staging',
            onChanged: (_) {},
          ),
          const TermBanner(
            tone: TermTone.warning,
            message: Text('disk almost full'),
          ),
        ],
      ),
    ),
  );
}

// The parts a spinner's and a bar's options show on: a spinner, a bar part
// full, one waiting and a meter.
class _Progress extends StatelessWidget {
  const _Progress();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(12),
    child: TermPane(
      raised: true,
      title: const Text('deploy'),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const TermSpinner(),
              Text(
                ' pushing atlas-api',
                style: TermTheme.of(context).textStyle,
              ),
            ],
          ),
          const TermProgressBar(value: 0.43, cols: 24),
          const TermProgressBar(value: null, cols: 24),
          const TermMeter(value: 0.78, label: Text('disk'), cols: 16),
        ],
      ),
    ),
  );
}

class _Scene extends StatelessWidget {
  const _Scene({this.cursor = false, this.button});

  /// Whether a prompt's caret shows, for the cursor's options.
  final bool cursor;

  /// The button's focus, for the test to bring the keyboard's cursor to it.
  final FocusNode? button;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(12),
    child: TermPane(
      raised: true,
      title: const Text('deploy'),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TermTextField(labelText: 'branch'),
          const TermDivider(),
          if (cursor)
            Row(
              children: [
                Text(r'$ deploy ', style: TermTheme.of(context).textStyle),
                const TermCaret(),
              ],
            ),
          Row(
            children: [
              TermButton(
                label: const Text('run'),
                focusNode: button,
                onPressed: () {},
              ),
              const SizedBox(width: 18),
              TermCheckbox(
                value: true,
                onChanged: (_) {},
                label: const Text('dry run'),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

Widget _app(
  TermThemeData theme, {
  bool cursor = false,
  bool progress = false,
  bool marks = false,
  FocusNode? button,
}) => WidgetsApp(
  color: const Color(0xFF000000),
  pageRouteBuilder: termPages,
  debugShowCheckedModeBanner: false,
  home: TermTheme(
    data: theme,
    // As TermHost draws it: the screen over the whole app.
    child: TermCrtScreen(
      child: ColoredBox(
        color: theme.background,
        child: Align(
          alignment: Alignment.topLeft,
          child: progress
              ? const _Progress()
              : marks
              ? const _Marks()
              : _Scene(cursor: cursor, button: button),
        ),
      ),
    ),
  ),
);

String _slug(String name) =>
    name.toLowerCase().replaceAll(RegExp('[^a-z0-9]+'), '_');

void main() {
  setUpAll(loadFaces);

  for (final o in _options) {
    for (final b in Brightness.values) {
      final mode = b == Brightness.light ? 'day' : 'night';
      TermThemeData theme() => o.apply(
        b == Brightness.light ? TermThemeData.light() : TermThemeData.dark(),
      );
      testWidgets('${o.group}: ${o.name} by $mode matches its golden', (
        tester,
      ) async {
        // At 2x, as an app on a high-density screen shows it.
        tester.view.physicalSize = switch (o.group) {
          'glyphs' => const Size(420, 400) * 2,
          'grid' => const Size(460, 300) * 2,
          _ => const Size(420, 260) * 2,
        };
        tester.view.devicePixelRatio = 2;
        addTearDown(tester.view.reset);
        final cursor = o.group == 'cursor';
        final button = FocusNode();
        addTearDown(button.dispose);
        await tester.pumpWidget(
          _app(
            theme(),
            cursor: cursor,
            progress: o.group == 'spinner' || o.group == 'bars',
            marks: o.group == 'glyphs',
            button: cursor ? button : null,
          ),
        );
        // A key first, then the focus on the button: its cursor shows.
        if (cursor) {
          await tester.sendKeyEvent(LogicalKeyboardKey.shiftLeft);
          button.requestFocus();
          await tester.pump();
        }
        await tester.pump(const Duration(milliseconds: 400));
        expect(tester.takeException(), isNull);
        if (!_recorded) return;
        await expectLater(
          find.byType(WidgetsApp),
          matchesGoldenFile(
            'goldens/options/${_slug(o.group)}/${_slug(o.name)}_$mode.png',
          ),
        );
      }, tags: const ['goldens']);
    }
  }
}
