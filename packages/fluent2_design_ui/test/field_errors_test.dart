// Decision 2 of the round-2 audit: every part that takes input shows an
// error. Wrapped in the look's field in error, each part draws its error
// itself (not the message alone), its control says it is invalid, and the
// keyboard's focus still shows on it.
import 'dart:ui' show Tristate;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
      Fluent2App(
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

RawCalendarController _range() {
  final controller = RawCalendarController(
    initialMonth: DateTime(2026, 11),
    firstDate: DateTime(2026, 11),
    lastDate: DateTime(2026, 12, 31),
    mode: RawCalendarMode.range,
  );
  addTearDown(controller.dispose);
  return controller;
}

/// [part] in the look's field, in error or not.
Widget _field(Widget part, {String? error}) =>
    Fluent2FormField(labelText: 'Field', validationMessage: error, child: part);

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
}

// An inline month is a grid of days, none marked invalid (ui_core's rule),
// and ARIA has no invalid on a group: the field round it says the error
// (the coordinator's ruling, 12-09).
const _hintOnly = {'date range picker'};

// Out of error, focus darkens a field's side strokes and grows the brand
// underline; in error the sides stay red (Fluent's invalid input keeps its
// danger stroke while focused), so focus is the underline alone.
const _focusShare = 0.6;

final _parts = <_Part>[
  _Part(
    'text field',
    Fluent2TextField,
    () => Fluent2TextField(onChanged: (_) {}),
  ),
  _Part('text area', Fluent2TextArea, () => Fluent2TextArea(onChanged: (_) {})),
  _Part(
    'search box',
    Fluent2SearchBox,
    () => Fluent2SearchBox(
      semanticLabel: 'Find',
      hintText: 'Search',
      onChanged: (_) {},
    ),
  ),
  _Part(
    'input group',
    Fluent2InputGroup,
    () => Fluent2InputGroup(
      semanticLabel: 'Weight',
      suffix: const Text('kg'),
      onChanged: (_) {},
    ),
  ),
  _Part(
    'select',
    Fluent2Select<String>,
    () => Fluent2Select<String>(
      semanticLabel: 'Paper',
      value: 'A4',
      options: const [Fluent2Option('A4', 'A4'), Fluent2Option('A5', 'A5')],
      onChanged: (_) {},
    ),
  ),
  _Part(
    'combobox',
    Fluent2Combobox<String>,
    () => Fluent2Combobox<String>(
      semanticLabel: 'City',
      options: const [
        Fluent2Option('Lima', 'Lima'),
        Fluent2Option('Oslo', 'Oslo'),
      ],
      value: null,
      onChanged: (_) {},
    ),
  ),
  _Part(
    'multi-select',
    Fluent2MultiSelect<String>,
    () => Fluent2MultiSelect<String>(
      semanticLabel: 'Labels',
      options: const [
        Fluent2Option('Work', 'Work'),
        Fluent2Option('Home', 'Home'),
      ],
      selected: const [],
      onChanged: (_) {},
    ),
  ),
  _Part(
    'number field',
    Fluent2SpinButton,
    () => Fluent2SpinButton(
      semanticLabel: 'Copies',
      min: 1,
      max: 9,
      value: 2,
      onChanged: (_) {},
    ),
  ),
  _Part(
    'date picker',
    Fluent2DatePicker,
    () => Fluent2DatePicker(
      semanticLabel: 'Due',
      firstDate: DateTime(2026, 11),
      lastDate: DateTime(2026, 12, 31),
      value: DateTime(2026, 11, 12),
      today: DateTime(2026, 11, 12),
      onChanged: (_) {},
    ),
  ),
  _Part(
    'time picker',
    Fluent2TimePicker,
    () => Fluent2TimePicker(
      semanticLabel: 'Reminder',
      value: const Fluent2Time(9, 30),
      onChanged: (_) {},
    ),
  ),
  _Part(
    'time range picker',
    Fluent2TimeRangePicker,
    () => Fluent2TimeRangePicker(
      semanticLabel: 'Hours',
      value: const RawTimeRange(
        RawTimeOfDay(hour: 9, minute: 0),
        RawTimeOfDay(hour: 17, minute: 0),
      ),
      onChanged: (_) {},
    ),
  ),
  _Part(
    'phone field',
    Fluent2PhoneField,
    () => Fluent2PhoneField(
      semanticLabel: 'Phone',
      value: const RawPhoneNumber('+442079460018'),
      onChanged: (_) {},
    ),
  ),
  _Part(
    'money field',
    Fluent2MoneyField,
    () => Fluent2MoneyField(
      semanticLabel: 'Rate',
      value: const RawMoney(8500, 'EUR'),
      currencies: const ['EUR', 'GBP'],
      onChanged: (_) {},
    ),
  ),
  _Part(
    'date range picker',
    Fluent2DateRangePicker,
    () => Fluent2DateRangePicker(controller: _range(), months: 1),
    line: true,
    outside: 6,
  ),
  _Part(
    'checkbox',
    Fluent2Checkbox,
    () => Fluent2Checkbox(
      label: const Text('Receipt'),
      value: false,
      onChanged: (_) {},
    ),
    line: true,
  ),
  _Part(
    'radio group',
    Fluent2RadioGroup<String>,
    () => Fluent2RadioGroup<String>(
      label: const Text('Delivery'),
      value: 'Pickup',
      options: const [
        Fluent2Radio('Pickup', Text('Pickup')),
        Fluent2Radio('Courier', Text('Courier')),
      ],
      onChanged: (_) {},
    ),
    line: true,
  ),
  _Part(
    'file upload',
    Fluent2FileUpload,
    () => Fluent2FileUpload(label: const Text('Attachment'), onPressed: () {}),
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
            part.line
                ? change.most > 48 && change.over24 >= 0.005 * change.pixels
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
        for (final error in [null, 'Required']) {
          await _show(
            tester,
            _field(part.build(), error: error),
            brightness: brightness,
          );
          final rest = await paintOf(tester, at, around: 6);
          await tab(tester);
          change.add((await paintOf(tester, at, around: 6)).since(rest));
          await tester.pumpWidget(const SizedBox());
        }
        final [plain, wrong] = change;
        expect(plain.most, greaterThan(24), reason: 'plain: $plain');
        expect(
          wrong.over24,
          greaterThanOrEqualTo(_focusShare * plain.over24),
          reason: 'plain: $plain, in error: $wrong',
        );
      });
    }
  }
}
