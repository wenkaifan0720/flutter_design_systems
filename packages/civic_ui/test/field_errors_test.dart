// Decision 2 of the round-2 audit: every part that takes input shows an
// error. Wrapped in the look's field in error, each part draws its error
// itself (not the message alone), its control says it is invalid, and the
// keyboard's focus still shows on it.
import 'dart:ui' show Tristate;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:civic_ui/civic_parts.dart';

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
      CivicApp(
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

/// The look's field.
const _fieldType = CivicFieldset;

/// [part] in the look's field, in error or not.
// Civic has no form field of its own: a part takes its own errorText, and a
// fieldset's error stops at the fieldset, as GOV.UK marks the group of
// answers and not each one. A field an app builds round a part on ui_core's
// RawInputDecorator hands its error in, as the recipe's form field does; a
// checkbox or a radio group, whose error the group shows, stands in a
// fieldset.
Widget _field(Widget part, {String? error, bool group = false}) => group
    ? CivicFieldset(errorText: error, children: [part])
    : RawInputDecorator(
        errorText: error,
        isError: error != null,
        builder: (context, parts) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            parts.control,
            if (parts.errorText case final text?) Text(text),
          ],
        ),
        child: part,
      );

/// The nodes inside [part] that take the keyboard's focus, hold its value,
/// or stand for a field of them (a date field's group round its segments).
List<SemanticsData> _reachable(WidgetTester tester, Finder part) {
  final out = <SemanticsData>[];
  bool focusable(SemanticsNode n) =>
      n.getSemanticsData().flagsCollection.isFocused != Tristate.none;
  void visit(SemanticsNode n) {
    final d = n.getSemanticsData();
    var field = false;
    n.visitChildren((c) {
      field = field || focusable(c);
      return true;
    });
    if (focusable(n) || d.value.isNotEmpty || (d.label.isNotEmpty && field)) {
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
  const _Part(this.name, this.type, this.build, {this.byFrame = false});
  final String name;
  final Type type;
  final Widget Function() build;

  /// Draws no error of its own: as in its source, the field round it
  /// carries it (the error rule beside the group), so that is what is
  /// read.
  final bool byFrame;
}

final _parts = <_Part>[
  _Part(
    'text field',
    CivicTextField,
    () => const CivicTextField(labelText: 'Title'),
  ),
  _Part(
    'password field',
    CivicPasswordField,
    () => const CivicPasswordField(labelText: 'Password'),
  ),
  _Part(
    'search field',
    CivicSearchField,
    () => CivicSearchField(labelText: 'Find', onChanged: (_) {}),
  ),
  _Part(
    'select',
    CivicSelect<String>,
    () => CivicSelect<String>(
      labelText: 'Paper',
      value: 'A4',
      items: const [
        CivicSelectItem(value: 'A4', label: 'A4'),
        CivicSelectItem(value: 'A5', label: 'A5'),
      ],
      onChanged: (_) {},
    ),
  ),
  _Part(
    'combobox',
    CivicCombobox<String>,
    () => CivicCombobox<String>(
      labelText: 'City',
      options: const ['Lima', 'Oslo'],
      onSelected: (_) {},
    ),
  ),
  _Part(
    'multi-select',
    CivicMultiSelect<String>,
    () => CivicMultiSelect<String>(
      labelText: 'Labels',
      options: const ['Work', 'Home'],
      values: const [],
      onChanged: (_) {},
    ),
  ),
  _Part(
    'date input',
    CivicDateInput,
    () => const CivicDateInput(
      labelText: 'Due',
      dayLabel: 'Day',
      monthLabel: 'Month',
      yearLabel: 'Year',
    ),
  ),
  _Part(
    'date range picker',
    CivicDateRangePicker,
    () => CivicDateRangePicker(
      labelText: 'Stay',
      value: null,
      firstDate: DateTime(2026, 11),
      lastDate: DateTime(2026, 12, 31),
      onChanged: (_) {},
    ),
  ),
  _Part(
    'time input',
    CivicTimeInput,
    () => CivicTimeInput(
      labelText: 'Reminder',
      alwaysUse24HourFormat: true,
      value: const RawTimeOfDay(hour: 9, minute: 30),
      onChanged: (_) {},
    ),
  ),
  _Part(
    'number field',
    CivicNumberField,
    () => CivicNumberField(
      labelText: 'Copies',
      value: 2,
      min: 1,
      max: 10,
      onChanged: (_) {},
    ),
  ),
  _Part(
    'one-time code',
    CivicCodeField,
    () => const CivicCodeField(labelText: 'Code', length: 4),
  ),
  _Part(
    'color picker',
    CivicColorPicker,
    () => CivicColorPicker(
      labelText: 'Colour',
      value: const Color(0xFF1D70B8),
      onChanged: (_) {},
    ),
  ),
  _Part(
    'file upload',
    CivicFileUpload,
    () => CivicFileUpload(
      labelText: 'Attachment',
      onChoose: () {},
      chooseLabel: 'Choose a file',
      emptyLabel: 'No file selected',
    ),
  ),
  _Part(
    'checkbox',
    CivicCheckbox,
    () => CivicCheckbox(labelText: 'Receipt', value: false, onChanged: (_) {}),
    byFrame: true,
  ),
  _Part(
    'radio group',
    CivicRadioGroup<String>,
    () => CivicRadioGroup<String>(
      labelText: 'Delivery',
      groupValue: 'Pickup',
      children: const [
        CivicRadio(value: 'Pickup', labelText: 'Pickup'),
        CivicRadio(value: 'Courier', labelText: 'Courier'),
      ],
      onChanged: (_) {},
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
          // The field's rule moves the part aside, so its size changes: what
          // is read is whether it paints the danger colour (its border, as a
          // GOV.UK input in error; for a part that draws none, the rule).
          final at = part.byFrame
              ? find.byType(_fieldType).first
              : find.byType(part.type).first;
          for (final error in [null, 'Required']) {
            await _show(
              tester,
              _field(part.build(), error: error, group: part.byFrame),
              brightness: brightness,
              direction: direction,
            );
            final danger = tester.element(at).civicTheme.danger;
            expect(
              (await paintOf(tester, at, around: 2)).shows(danger),
              error != null,
              reason: error == null ? 'at rest' : 'in error',
            );
          }
        });
      }
    }

    testWidgets('${part.name} in a field in error says it is invalid', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await _show(
        tester,
        _field(part.build(), error: 'Required', group: part.byFrame),
      );
      final whose = part.byFrame ? _fieldType : part.type;
      final nodes = _reachable(tester, find.byType(whose).first);
      expect(nodes, isNotEmpty);
      expect(
        nodes.where(
          (d) => d.validationResult == SemanticsValidationResult.invalid,
        ),
        isNotEmpty,
        reason: '${nodes.map((d) => d.label)}',
      );
      await _show(tester, _field(part.build(), group: part.byFrame));
      expect(
        _reachable(
          tester,
          find.byType(whose).first,
        ).where((d) => d.validationResult == SemanticsValidationResult.invalid),
        isEmpty,
      );
      semantics.dispose();
    });

    testWidgets("${part.name} keeps the keyboard's focus as its field's "
        'error comes', (tester) async {
      await _show(tester, _field(part.build(), group: part.byFrame));
      await tab(tester);
      final focused = FocusManager.instance.primaryFocus;
      expect(focused, isNotNull);
      await _show(
        tester,
        _field(part.build(), error: 'Required', group: part.byFrame),
      );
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
            _field(part.build(), error: error, group: part.byFrame),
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
          greaterThanOrEqualTo(0.75 * plain.over24),
          reason: 'plain: $plain, in error: $wrong',
        );
      });
    }
  }

  // GOV.UK marks a date's wrong boxes itself; a fieldset's error stands the
  // group on the rule and stops there (ui_core's errorMarksInside: false).
  testWidgets("a fieldset's error stops at the fieldset", (tester) async {
    final semantics = tester.ensureSemantics();
    for (final error in [null, 'Enter a date']) {
      await _show(
        tester,
        CivicFieldset(
          errorText: error,
          children: const [
            CivicDateInput(
              labelText: 'Due',
              dayLabel: 'Day',
              monthLabel: 'Month',
              yearLabel: 'Year',
            ),
          ],
        ),
      );
      final boxes = find.byType(CivicDateInput);
      final danger = tester.element(boxes).civicTheme.danger;
      expect((await paintOf(tester, boxes)).shows(danger), isFalse);
      expect(
        _reachable(
          tester,
          boxes,
        ).where((d) => d.validationResult == SemanticsValidationResult.invalid),
        isEmpty,
      );
    }
    semantics.dispose();
  });
}
