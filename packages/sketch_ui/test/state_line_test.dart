// A style's plain side sets a part's line, its width and its shape, in
// every state; wrong or off, the part keeps its own colour on that width,
// and only a value the style gives that state replaces it.
import 'package:flutter_test/flutter_test.dart';
import 'package:sketch_ui/sketch_ui.dart';
import 'package:ui_core/ui_core.dart';

import 'support/host.dart';

const _blue = Color(0xFF2040C0);
const _green = Color(0xFF1A7F37);

// A plain 2 px side in the app's blue, for every state.
const _plain = RawStyle(
  side: WidgetStatePropertyAll(BorderSide(color: _blue, width: 2)),
);

// A 2 px side, green when wrong or off, blue otherwise.
final _stated = RawStyle(
  side: WidgetStateProperty.resolveWith(
    (states) => BorderSide(
      color:
          states.contains(WidgetState.error) ||
              states.contains(WidgetState.disabled)
          ? _green
          : _blue,
      width: 2,
    ),
  ),
);

// The frames [part] draws.
List<SketchDecoration> _inks(WidgetTester tester, Finder part) => [
  for (final frame in tester.widgetList<SketchFrame>(
    find.descendant(of: part, matching: find.byType(SketchFrame)),
  ))
    frame.decoration,
];

// The frame [part] draws with a 2 px line.
SketchDecoration _wide(WidgetTester tester, Finder part) =>
    _inks(tester, part).singleWhere((ink) => ink.stroke == 2);

SketchColors _colors(WidgetTester tester, Finder part) =>
    SketchTheme.of(tester.element(part)).colors;

void main() {
  final field = find.byType(SketchTextField);

  testWidgets('a plain 2 px side on a wrong field: the danger ink at 2 px', (
    tester,
  ) async {
    await pumpSketch(
      tester,
      const SketchTextField(labelText: 'Title', style: _plain),
    );
    expect(_wide(tester, field).edge, _blue);
    await pumpSketch(
      tester,
      const SketchTextField(
        labelText: 'Title',
        errorText: 'A title is needed',
        style: _plain,
      ),
    );
    expect(_wide(tester, field).edge, _colors(tester, field).danger);
  });

  testWidgets("a side given for the wrong state is the app's colour", (
    tester,
  ) async {
    await pumpSketch(
      tester,
      SketchTextField(
        labelText: 'Title',
        errorText: 'A title is needed',
        style: _stated,
      ),
    );
    expect(_wide(tester, field).edge, _green);
  });

  testWidgets('a plain side on an off field: its own faint line at 2 px', (
    tester,
  ) async {
    await pumpSketch(
      tester,
      const SketchTextField(labelText: 'Title', enabled: false),
    );
    final own = {for (final ink in _inks(tester, field)) ink.edge};
    await pumpSketch(
      tester,
      const SketchTextField(labelText: 'Title', enabled: false, style: _plain),
    );
    final edge = _wide(tester, field).edge;
    expect(edge, isNot(_blue));
    expect(own, contains(edge));
    await pumpSketch(
      tester,
      SketchTextField(labelText: 'Title', enabled: false, style: _stated),
    );
    expect(_wide(tester, field).edge, _green);
  });

  testWidgets('a plain side on an off segmented row: its faint line', (
    tester,
  ) async {
    final row = find.byType(SketchSegmentedButton<int>);
    Widget segmented(RawStyle style) => SketchSegmentedButton<int>(
      segments: const [
        SketchSegment(value: 0, label: 'Day'),
        SketchSegment(value: 1, label: 'Week'),
      ],
      selected: const {0},
      onSelectionChanged: null,
      style: style,
    );
    await pumpSketch(tester, segmented(_plain));
    expect(_wide(tester, row).edge, _colors(tester, row).disabledLine);
    expect(row, isNot(paints..line(color: _blue)));
    await pumpSketch(tester, segmented(_stated));
    expect(_wide(tester, row).edge, _green);
  });

  testWidgets("a plain side on a wrong upload box: the danger ink's dashes", (
    tester,
  ) async {
    final upload = find.byType(SketchFileUpload);
    await pumpSketch(
      tester,
      SketchFileUpload(
        labelText: 'Cover',
        buttonLabel: const Text('Choose a picture'),
        errorText: 'A cover is needed',
        onPressed: () {},
        style: _plain,
      ),
    );
    expect(
      upload,
      paints..path(color: _colors(tester, upload).danger, strokeWidth: 2),
    );
    expect(upload, isNot(paints..path(color: _blue)));
    await pumpSketch(
      tester,
      SketchFileUpload(
        labelText: 'Cover',
        buttonLabel: const Text('Choose a picture'),
        errorText: 'A cover is needed',
        onPressed: () {},
        style: _stated,
      ),
    );
    expect(upload, paints..path(color: _green, strokeWidth: 2));
  });
}
