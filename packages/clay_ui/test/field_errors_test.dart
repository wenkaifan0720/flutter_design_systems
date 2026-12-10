// Decision 2 of the round-2 audit: every part that takes input shows an
// error. Wrapped in the look's field in error, each part draws its error
// itself (not the message alone), its control says it is invalid, and the
// keyboard's focus still shows on it.
import 'dart:ui' show Tristate;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:clay_ui/clay_parts.dart';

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
      ClayApp(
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
    ClayFormField(errorText: error, child: part);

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
  const _Part(this.name, this.type, this.build, {this.focusShare = 0.75});
  final String name;
  final Type type;
  final Widget Function() build;

  // How much of its plain focus a part in error must draw. In error the
  // danger colour holds the edge and the focus ring runs inside it: on a
  // round mark that inner circle is a shorter line than the edge's.
  final double focusShare;
}

final _parts = <_Part>[
  _Part(
    'text field',
    ClayTextField,
    () => const ClayTextField(labelText: 'Title'),
  ),
  _Part(
    'password field',
    ClayPasswordField,
    () => const ClayPasswordField(labelText: 'Password'),
  ),
  _Part('text area', ClayTextArea, () => const ClayTextArea(labelText: 'Note')),
  _Part(
    'input group',
    ClayInputGroup,
    () => const ClayInputGroup(labelText: 'Weight', suffixText: 'kg'),
  ),
  _Part(
    'search field',
    ClaySearchField,
    () => ClaySearchField(semanticLabel: 'Find', onChanged: (_) {}),
  ),
  _Part(
    'select',
    ClaySelect<String>,
    () => ClaySelect<String>(
      labelText: 'Paper',
      value: 'A4',
      items: const [
        ClaySelectItem(value: 'A4', label: Text('A4')),
        ClaySelectItem(value: 'A5', label: Text('A5')),
      ],
      onChanged: (_) {},
    ),
  ),
  _Part(
    'combobox',
    ClayCombobox<String>,
    () => ClayCombobox<String>(
      labelText: 'City',
      options: const ['Lima', 'Oslo'],
      onSelected: (_) {},
    ),
  ),
  _Part(
    'multi-select',
    ClayTagInput<String>,
    () => ClayTagInput<String>(
      labelText: 'Labels',
      options: const ['Work', 'Home'],
      values: const [],
      onChanged: (_) {},
    ),
  ),
  _Part(
    'date picker',
    ClayDatePicker,
    () => ClayDatePicker(
      labelText: 'Due',
      firstDate: DateTime(2026, 11),
      lastDate: DateTime(2026, 12, 31),
      value: null,
      onChanged: (_) {},
      currentDate: DateTime(2026, 11, 12),
    ),
  ),
  _Part(
    'date range picker',
    ClayDateRangePicker,
    () => ClayDateRangePicker(
      labelText: 'Stay',
      firstDate: DateTime(2026, 11),
      lastDate: DateTime(2026, 12, 31),
      currentDate: DateTime(2026, 11, 12),
      value: null,
      onChanged: (_) {},
    ),
  ),
  _Part(
    'time picker',
    ClayTimePicker,
    () => ClayTimePicker(
      semanticLabel: 'Reminder',
      value: const ClayTime(hour: 9, minute: 30),
      onChanged: (_) {},
    ),
  ),
  _Part(
    'time field',
    ClayTimeField,
    () => ClayTimeField(
      labelText: 'Reminder',
      value: const RawTimeOfDay(hour: 9, minute: 30),
      onChanged: (_) {},
    ),
  ),
  _Part(
    'number field',
    ClayNumberField,
    () => ClayNumberField(
      semanticLabel: 'Copies',
      min: 1,
      max: 9,
      value: 2,
      onChanged: (_) {},
    ),
  ),
  _Part(
    'one-time code',
    ClayOtpField,
    () => const ClayOtpField(semanticLabel: 'Code', length: 4),
  ),
  _Part(
    'checkbox',
    ClayCheckbox,
    () =>
        ClayCheckbox(semanticLabel: 'Receipt', value: false, onChanged: (_) {}),
  ),
  _Part(
    'radio group',
    ClayRadio<String>,
    () => Row(
      children: [
        ClayRadio<String>(
          value: 'a',
          groupValue: 'a',
          semanticLabel: 'Pickup',
          onChanged: (_) {},
        ),
        ClayRadio<String>(
          value: 'b',
          groupValue: 'a',
          semanticLabel: 'Courier',
          onChanged: (_) {},
        ),
      ],
    ),
    focusShare: 0.6,
  ),
  _Part(
    'file upload',
    ClayFileDrop,
    () => ClayFileDrop(labelText: 'Attachment', onChoose: () {}),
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
          final rest = await paintOf(tester, at, around: 2);
          await _show(
            tester,
            _field(part.build(), error: 'Required'),
            brightness: brightness,
            direction: direction,
          );
          final wrong = await paintOf(tester, at, around: 2);
          expect(
            wrong.since(rest).drawn,
            isTrue,
            reason: '${wrong.since(rest)}',
          );
        });
      }
    }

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
          greaterThanOrEqualTo(part.focusShare * plain.over24),
          reason: 'plain: $plain, in error: $wrong',
        );
      });
    }
  }
}
