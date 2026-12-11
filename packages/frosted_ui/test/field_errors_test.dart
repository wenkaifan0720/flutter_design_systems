// Decision 2 of the round-2 audit: every part that takes input shows an
// error. Wrapped in the look's field in error, each part draws its error
// itself (not the message alone), its control says it is invalid, and the
// keyboard's focus still shows on it.
import 'dart:ui' show Tristate;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_ui.dart';

import 'state_paint.dart';

Future<void> _show(
  WidgetTester tester,
  Widget child, {
  Brightness brightness = Brightness.light,
  TextDirection direction = TextDirection.ltr,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(700, 700);
  addTearDown(tester.view.reset);
  FocusManager.instance.highlightStrategy =
      FocusHighlightStrategy.alwaysTraditional;
  addTearDown(
    () => FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.automatic,
  );
  await tester.pumpWidget(
    stage(
      FrostedApp(
        brightness: brightness,
        builder: (context, page) =>
            Directionality(textDirection: direction, child: page!),
        home: Align(
          alignment: Alignment.topCenter,
          child: Padding(
            padding: const EdgeInsets.all(40),
            child: SizedBox(width: 360, child: child),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// [part] in the look's field, in error or not.
Widget _field(Widget part, {String? error}) =>
    FrostedFormField(labelText: 'Field', errorText: error, child: part);

/// The nodes inside [part] that take the keyboard's focus or hold its value.
List<SemanticsData> _reachable(WidgetTester tester, Finder part) {
  final out = <SemanticsData>[];
  void visit(SemanticsNode n) {
    final d = n.getSemanticsData();
    if (d.flagsCollection.isFocused != Tristate.none || d.value.isNotEmpty) {
      out.add(d);
    }
    n.visitChildren((c) {
      visit(c);
      return true;
    });
  }

  visit(tester.getSemantics(part));
  return out;
}

class _Part {
  const _Part(
    this.name,
    this.type,
    this.build, {
    this.focusAround = 6,
    this.tint = false,
    this.share = 0.005,
    this.focusFloor = 24,
    this.line = false,
    this.outside = 2,
  });
  final String name;
  final Type type;
  final Widget Function() build;

  /// Draws its error as a line of its own (a ring in the danger tone round a
  /// radio), so the change is a line, full strength over few pixels, not a
  /// filled area.
  final bool line;

  /// How far outside its box it draws its error (the stroke round a month).
  final double outside;

  /// How far past the part its focus is drawn.
  final double focusAround;

  /// Drawn in error as Frosted draws a wrong field's glass: the danger's
  /// tint over all of it, faint by strength, plain by hue and extent.
  final bool tint;

  /// The share of the part a [line] change covers.
  final double share;

  /// How strongly the focus of Tab is drawn out of error, at the least.
  final int focusFloor;
}

// An inline month is a grid of days, none marked invalid (ui_core's rule),
// and ARIA has no invalid on a group: the field round it says the error
// (the coordinator's ruling, 12-09).
const _hintOnly = {'date picker', 'date range picker'};

const _focusShare = 0.75;

/// How many pixels of a (focused, rest) pair moved by more than [level].
int _moved((StatePaint, StatePaint) shot, int level) {
  final (state, rest) = shot;
  var n = 0;
  for (var i = 0; i < state.rgba.length; i += 4) {
    for (var k = 0; k < 3; k++) {
      if ((state.rgba[i + k] - rest.rgba[i + k]).abs() > level) {
        n++;
        break;
      }
    }
  }
  return n;
}

final _parts = <_Part>[
  _Part(
    'text field',
    FrostedTextField,
    () => FrostedTextField(labelText: 'Title', onChanged: (_) {}),
  ),
  _Part(
    'password field',
    FrostedPasswordField,
    () => FrostedPasswordField(labelText: 'Password', onChanged: (_) {}),
  ),
  _Part(
    'text area',
    FrostedTextArea,
    () => FrostedTextArea(labelText: 'Note', onChanged: (_) {}),
  ),
  _Part(
    'input group',
    FrostedInputGroup,
    () => FrostedInputGroup(
      labelText: 'Weight',
      suffix: const Text('kg'),
      onChanged: (_) {},
    ),
  ),
  _Part(
    'search field',
    FrostedSearchField,
    () => FrostedSearchField(
      labelText: 'Find',
      hintText: 'Search',
      onChanged: (_) {},
    ),
  ),
  _Part(
    'select',
    FrostedSelect<String>,
    () => FrostedSelect<String>(
      labelText: 'Paper',
      value: 'A4',
      options: const [
        FrostedSelectOption('A4', Text('A4')),
        FrostedSelectOption('A5', Text('A5')),
      ],
      onChanged: (_) {},
    ),
  ),
  _Part(
    'combobox',
    FrostedCombobox<String>,
    () => FrostedCombobox<String>(
      labelText: 'City',
      options: const ['Lima', 'Oslo'],
      onSelected: (_) {},
    ),
  ),
  _Part(
    'multi-select',
    FrostedMultiSelect<String>,
    () => FrostedMultiSelect<String>(
      labelText: 'Labels',
      options: const ['Work', 'Home'],
      values: const [],
      onChanged: (_) {},
    ),
  ),
  _Part(
    'number field',
    FrostedNumberField,
    () => FrostedNumberField(
      labelText: 'Copies',
      min: 1,
      step: 1,
      max: 9,
      value: 2,
      onChanged: (_) {},
    ),
  ),
  _Part(
    'checkbox',
    FrostedCheckbox,
    () => FrostedCheckbox(
      semanticLabel: 'Receipt',
      value: false,
      onChanged: (_) {},
    ),
    line: true,
    focusAround: 14,
    // By day a Frosted check's focus is its lit rim and its rise: a change
    // of 23 of 255 at most, by night a plain ring.
    focusFloor: 16,
  ),
  _Part(
    'radio group',
    FrostedRadioGroup<String>,
    () => FrostedRadioGroup<String>(
      labelText: 'Delivery',
      value: 'Pickup',
      options: const [
        FrostedRadio('Pickup', Text('Pickup')),
        FrostedRadio('Courier', Text('Courier')),
      ],
      onChanged: (_) {},
    ),
    line: true,
    share: 0.001,
  ),
  _Part(
    'date picker',
    FrostedDatePicker,
    () => FrostedDatePicker(
      firstDate: DateTime(2026, 11),
      lastDate: DateTime(2026, 12, 31),
      value: DateTime(2026, 11, 12),
      currentDate: DateTime(2026, 11, 12),
      onChanged: (_) {},
    ),
    tint: true,
    outside: 6,
  ),
  _Part(
    'date range picker',
    FrostedDateRangePicker,
    () => FrostedDateRangePicker(
      months: 1,
      firstDate: DateTime(2026, 11),
      lastDate: DateTime(2026, 12, 31),
      currentDate: DateTime(2026, 11, 12),
      value: null,
      onChanged: (_) {},
    ),
    tint: true,
    outside: 6,
  ),
  _Part(
    'time picker',
    FrostedTimePicker,
    () => FrostedTimePicker(
      value: const FrostedTime(hour: 9, minute: 30),
      onChanged: (_) {},
    ),
    tint: true,
    outside: 6,
  ),
  _Part(
    'file upload',
    FrostedFileUpload,
    () => FrostedFileUpload(
      labelText: 'Attachment',
      onPressed: () {},
      files: const [],
      onRemoved: (_) {},
    ),
  ),
];

void main() {
  for (final part in _parts) {
    for (final brightness in [Brightness.light, Brightness.dark]) {
      for (final direction in TextDirection.values) {
        final how = '${brightness.name}, ${direction.name}';
        testWidgets('${part.name} in a field in error draws its error ($how)', (
          tester,
        ) async {
          final at = find.byType(part.type).first;
          await _show(
            tester,
            _field(part.build()),
            brightness: brightness,
            direction: direction,
          );
          final rest = await paintOf(tester, at, around: part.outside);
          await _show(
            tester,
            _field(part.build(), error: 'Required'),
            brightness: brightness,
            direction: direction,
          );
          final wrong = await paintOf(tester, at, around: part.outside);
          final change = wrong.since(rest);
          expect(
            // At night the danger ring and the cream ring are both pale: they
            // part by hue more than by strength.
            part.tint
                ? change.over8 >= 0.1 * change.pixels
                : part.line
                ? change.most > 48 &&
                      change.over24 >= part.share * change.pixels
                : change.drawn,
            isTrue,
            reason: '$change',
          );
        });
      }
    }

    if (_hintOnly.contains(part.name)) continue;
    testWidgets('${part.name} in a field in error says it is invalid', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await _show(tester, _field(part.build(), error: 'Required'));
      final nodes = _reachable(tester, find.byType(part.type).first);
      expect(nodes, isNotEmpty);
      expect(
        nodes.where(
          (d) => d.validationResult == SemanticsValidationResult.invalid,
        ),
        isNotEmpty,
        reason: '${nodes.map((d) => d.label)}',
      );
      await _show(tester, _field(part.build()));
      expect(
        _reachable(
          tester,
          find.byType(part.type).first,
        ).where((d) => d.validationResult == SemanticsValidationResult.invalid),
        isEmpty,
      );
      semantics.dispose();
    });

    testWidgets("${part.name} keeps the keyboard's focus as its field's "
        'error comes', (tester) async {
      await _show(tester, _field(part.build()));
      await tab(tester);
      final focused = FocusManager.instance.primaryFocus;
      expect(focused, isNotNull);
      await _show(tester, _field(part.build(), error: 'Required'));
      expect(FocusManager.instance.primaryFocus, same(focused));
    });

    for (final brightness in [Brightness.light, Brightness.dark]) {
      testWidgets('${part.name} in error shows the focus of Tab as it does '
          'out of error (${brightness.name})', (tester) async {
        final at = find.byType(part.type).first;
        final change = <PaintChange>[];
        final shots = <(StatePaint, StatePaint)>[];
        for (final error in [null, 'Required']) {
          await _show(
            tester,
            _field(part.build(), error: error),
            brightness: brightness,
          );
          final rest = await paintOf(tester, at, around: part.focusAround);
          await tab(tester);
          final focused = await paintOf(tester, at, around: part.focusAround);
          change.add(focused.since(rest));
          shots.add((focused, rest));
          await tester.pumpWidget(const SizedBox());
        }
        final [plain, wrong] = change;
        expect(
          plain.most,
          greaterThan(part.focusFloor),
          reason: 'plain: $plain',
        );
        // As many pixels move strongly in error as out of it. The error's
        // tint under a ring may take a level off its light (by night a text
        // area's ring moves 25 along its foot out of error, 24 in it), so in
        // error a pixel counts from 20 of 255.
        expect(
          _moved(shots[1], 20),
          greaterThanOrEqualTo(_focusShare * _moved(shots[0], 24)),
          reason: 'plain: $plain, in error: $wrong',
        );
      });
    }
  }
}
