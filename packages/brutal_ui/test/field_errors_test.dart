// Decision 2 of the round-2 audit: every part that takes input shows an
// error. Wrapped in the look's field in error, each part draws its error
// itself (not the message alone), its control says it is invalid, and the
// keyboard's focus still shows on it.
import 'dart:ui' show Tristate;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:brutal_ui/brutal_parts.dart';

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
      BrutalApp(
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
    BrutalFormField(errorText: error, child: part);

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
  const _Part(this.name, this.type, this.build, {this.at});
  final String name;
  final Type type;
  final Widget Function() build;

  /// Where its error is drawn, when not across the whole part.
  final Finder Function()? at;
}

final _parts = <_Part>[
  _Part(
    'text field',
    BrutalTextField,
    () => const BrutalTextField(labelText: 'Title'),
  ),
  _Part(
    'password field',
    BrutalPasswordField,
    () => const BrutalPasswordField(labelText: 'Password'),
  ),
  _Part(
    'input group',
    BrutalInputGroup,
    () => const BrutalInputGroup(labelText: 'Weight', after: 'kg'),
  ),
  _Part(
    'search field',
    BrutalSearchField,
    () => BrutalSearchField(labelText: 'Find', onChanged: (_) {}),
  ),
  _Part(
    'select',
    BrutalSelect<String>,
    () => BrutalSelect<String>(
      labelText: 'Paper',
      value: 'A4',
      items: const [
        BrutalSelectItem(value: 'A4', label: Text('A4')),
        BrutalSelectItem(value: 'A5', label: Text('A5')),
      ],
      onChanged: (_) {},
    ),
  ),
  _Part(
    'combobox',
    BrutalCombobox<String>,
    () => BrutalCombobox<String>(
      labelText: 'City',
      options: const ['Lima', 'Oslo'],
      displayStringForOption: (n) => n,
      onSelected: (_) {},
    ),
  ),
  _Part(
    'multi-select',
    BrutalTagInput<String>,
    () => BrutalTagInput<String>(
      labelText: 'Labels',
      options: const ['Work', 'Home'],
      values: const [],
      displayStringForOption: (n) => n,
      onChanged: (_) {},
    ),
  ),
  _Part(
    'date picker',
    BrutalDatePicker,
    () => BrutalDatePicker(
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
    BrutalDateRangePicker,
    () => BrutalDateRangePicker(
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
    BrutalTimePicker,
    () => BrutalTimePicker(
      semanticLabel: 'Reminder',
      value: const BrutalTime(hour: 9, minute: 30),
      onChanged: (_) {},
    ),
  ),
  _Part(
    'number field',
    BrutalStepper,
    () => BrutalStepper(
      semanticLabel: 'Copies',
      min: 1,
      max: 9,
      value: 2,
      onChanged: (_) {},
    ),
    at: () => find.byType(BrutalStepper).first,
  ),
  _Part(
    'one-time code',
    BrutalCodeField,
    () => BrutalCodeField(labelText: 'Code', length: 4, onChanged: (_) {}),
  ),
  _Part(
    'checkbox',
    BrutalCheckbox,
    () => BrutalCheckbox(
      semanticLabel: 'Receipt',
      value: false,
      onChanged: (_) {},
    ),
  ),
  _Part(
    'radio group',
    BrutalRadio<String>,
    () => Row(
      children: [
        BrutalRadio<String>(
          value: 'a',
          groupValue: 'a',
          semanticLabel: 'Pickup',
          onChanged: (_) {},
        ),
        BrutalRadio<String>(
          value: 'b',
          groupValue: 'a',
          semanticLabel: 'Courier',
          onChanged: (_) {},
        ),
      ],
    ),
  ),
  _Part(
    'file upload',
    BrutalFileDrop,
    () => BrutalFileDrop(
      labelText: 'Attachment',
      onChoose: () {},
      files: const [],
      onRemove: (_) {},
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
          final at = part.at?.call() ?? find.byType(part.type).first;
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
          greaterThanOrEqualTo(0.75 * plain.over24),
          reason: 'plain: $plain, in error: $wrong',
        );
      });
    }
  }
}
