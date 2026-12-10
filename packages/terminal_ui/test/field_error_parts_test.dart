// Terminal 5.1.0: every part that takes a value shows an error (decision 2
// of the round-2 state audit). The number, combobox, tag, file and time
// fields take errorText and a radio takes isError, drawn as a field's error:
// the line or the value in the danger colour, the `✗` note, heard as
// invalid. A field round any of them in error (a RawInputDecorator) turns
// them the same, the checkbox, the select and the date field too.
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminal_ui/terminal_ui.dart';
import 'package:ui_core/ui_core.dart';

import 'support/part_frame.dart';

/// Pixels in [area] (the frame's coordinates) within a few levels of [ink].
int _inkIn((Uint8List, int) shot, Rect area, Color ink) {
  final (pixels, width) = shot;
  final height = pixels.length ~/ (4 * width);
  int level(double c) => (c * 255).round();
  final (r, g, b) = (level(ink.r), level(ink.g), level(ink.b));
  var count = 0;
  for (
    var y = area.top.floor().clamp(0, height);
    y < area.bottom.ceil().clamp(0, height);
    y++
  ) {
    for (
      var x = area.left.floor().clamp(0, width);
      x < area.right.ceil().clamp(0, width);
      x++
    ) {
      final i = (y * width + x) * 4;
      if ((pixels[i] - r).abs() <= 40 &&
          (pixels[i + 1] - g).abs() <= 40 &&
          (pixels[i + 2] - b).abs() <= 40) {
        count++;
      }
    }
  }
  return count;
}

/// The nodes a screen reader hears as invalid.
int _invalid(WidgetTester tester) {
  var count = 0;
  bool visit(SemanticsNode node) {
    if (!node.isMergedIntoParent &&
        node.getSemanticsData().validationResult ==
            SemanticsValidationResult.invalid) {
      count++;
    }
    node.visitChildren(visit);
    return true;
  }

  visit(
    tester.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!,
  );
  return count;
}

/// [part] in a bare field showing [error], as an app's form field is.
Widget _inField(Widget part, String? error) => RawInputDecorator(
  errorText: error,
  builder: (context, parts) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [parts.control, ?parts.error],
  ),
  child: part,
);

// Where the error is drawn: [find] the part's box, [top] only its top line
// (a frame's line, away from the note in its bottom line).
// [part] the part itself, which Tab must reach.
typedef _Where = ({Finder find, bool top, Finder part});

typedef _Case = ({Widget Function(bool wrong) make, _Where where});

const _time = TermTime(hour: 9, minute: 30);

final Map<String, _Case> _own = {
  'number field': (
    make: (wrong) => TermNumberField(
      value: 5,
      max: 9,
      onChanged: (_) {},
      semanticLabel: 'Guests',
      errorText: wrong ? 'Four at most' : null,
    ),
    where: (
      find: find.descendant(
        of: find.byType(TermNumberField),
        matching: find.byType(Row),
      ),
      top: false,
      part: find.byType(TermNumberField),
    ),
  ),
  'combobox': (
    make: (wrong) => TermCombobox<String>(
      labelText: 'City',
      options: const ['Lisbon', 'Porto'],
      errorText: wrong ? 'Choose a city' : null,
    ),
    where: (
      find: find.byType(TermCombobox<String>),
      top: true,
      part: find.byType(TermCombobox<String>),
    ),
  ),
  'tag input': (
    make: (wrong) => TermTagInput<String>(
      labelText: 'Tags',
      values: const ['ops'],
      onChanged: (_) {},
      errorText: wrong ? 'Two tags at least' : null,
    ),
    where: (
      find: find.byType(TermTagInput<String>),
      top: true,
      part: find.byType(TermTagInput<String>),
    ),
  ),
  'file field': (
    make: (wrong) => TermFileField(
      labelText: 'Receipt',
      files: const [],
      onBrowse: () {},
      errorText: wrong ? 'PDF only' : null,
    ),
    where: (
      find: find.byType(TermPane),
      top: true,
      part: find.byType(TermPane),
    ),
  ),
  'time field': (
    make: (wrong) => TermTimeField(
      labelText: 'Starts',
      value: _time,
      onChanged: (_) {},
      errorText: wrong ? 'Past closing' : null,
    ),
    where: (
      find: find.byType(TermTimeField),
      top: true,
      part: find.byType(TermTimeField),
    ),
  ),
  'radio': (
    make: (wrong) => TermRadio<int>(
      value: 1,
      groupValue: 2,
      onChanged: (_) {},
      label: const Text('Monthly'),
      isError: wrong,
    ),
    where: (
      find: find.byType(TermRadio<int>),
      top: false,
      part: find.byType(TermRadio<int>),
    ),
  ),
};

final Map<String, _Case> _wrapped = {
  for (final MapEntry(:key, :value) in _own.entries)
    key: (
      make: (wrong) => _inField(value.make(false), wrong ? 'Not this' : null),
      where: value.where,
    ),
  'checkbox': (
    make: (wrong) => _inField(
      TermCheckbox(value: false, onChanged: (_) {}, label: const Text('Terms')),
      wrong ? 'Not this' : null,
    ),
    where: (
      find: find.byType(TermCheckbox),
      top: false,
      part: find.byType(TermCheckbox),
    ),
  ),
  'select': (
    make: (wrong) => _inField(
      TermSelect<int>(
        labelText: 'Size',
        value: 1,
        onChanged: (_) {},
        items: const [
          TermSelectItem(value: 1, label: 'Small'),
          TermSelectItem(value: 2, label: 'Large'),
        ],
      ),
      wrong ? 'Not this' : null,
    ),
    where: (
      find: find.byType(TermSelect<int>),
      top: true,
      part: find.byType(TermSelect<int>),
    ),
  ),
};

Future<int> _danger(WidgetTester tester, _Where where) async {
  final danger = TermTheme.of(tester.element(where.find.first)).danger;
  var box = inPartFrame(tester, tester.getRect(where.find.first));
  if (where.top) box = Rect.fromLTWH(box.left, box.top, box.width, 16);
  return _inkIn(await partPixels(tester), box, danger);
}

void main() {
  for (final (title, cases) in [
    ('its own error', _own),
    ('the error of a field round it', _wrapped),
  ]) {
    for (final MapEntry(key: name, value: c) in cases.entries) {
      for (final brightness in Brightness.values) {
        for (final direction in TextDirection.values) {
          final where = '${brightness.name}, ${direction.name}';
          testWidgets('$name shows $title ($where)', (tester) async {
            final semantics = tester.ensureSemantics();
            await showPart(
              tester,
              c.make(false),
              brightness: brightness,
              direction: direction,
            );
            expect(await _danger(tester, c.where), 0);
            expect(_invalid(tester), 0);
            await showPart(
              tester,
              c.make(true),
              brightness: brightness,
              direction: direction,
            );
            final resting = await _danger(tester, c.where);
            expect(resting, greaterThanOrEqualTo(6));
            expect(_invalid(tester), greaterThanOrEqualTo(1));
            // Tab: the focus lands on it and the error stays drawn.
            await tester.sendKeyEvent(LogicalKeyboardKey.tab);
            await settleParts(tester);
            final focused = FocusManager.instance.primaryFocus?.context;
            expect(focused, isNotNull);
            expect(
              find.descendant(
                of: c.where.part.first,
                matching: find.byElementPredicate((e) => e == focused),
              ),
              findsOneWidget,
              reason: 'Tab reached the part',
            );
            expect(await _danger(tester, c.where), greaterThanOrEqualTo(6));
            semantics.dispose();
          });
        }
      }
    }
  }
}
