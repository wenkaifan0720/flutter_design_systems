// Decision 2 of the round-2 audit: every part that takes input shows an
// error. Wrapped in the look's field in error, each part draws its error
// itself (not the message alone), its control says it is invalid, and the
// keyboard's focus still shows on it.
import 'dart:ui' show Tristate;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:carbon_ui/carbon_parts.dart';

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
      CarbonApp(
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
    CarbonField(errorText: error, child: part);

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
  const _Part(this.name, this.type, this.build, {this.line = false});
  final String name;
  final Type type;
  final Widget Function() build;

  /// Draws its error as a rule of its own (a hairline in the error colour
  /// round the box or the ring), so the change is a line, full strength
  /// but small against the part.
  final bool line;
}

final _parts = <_Part>[
  _Part(
    'text field',
    CarbonTextField,
    () => const CarbonTextField(labelText: 'Title'),
  ),
  _Part(
    'password field',
    CarbonPasswordField,
    () => const CarbonPasswordField(labelText: 'Password'),
  ),
  _Part(
    'input group',
    CarbonInputGroup,
    () => const CarbonInputGroup(labelText: 'Weight', suffixText: 'kg'),
  ),
  _Part(
    'search field',
    CarbonSearchField,
    () => CarbonSearchField(hintText: 'Search', onChanged: (_) {}),
  ),
  _Part(
    'select',
    CarbonSelect<String>,
    () => CarbonSelect<String>(
      labelText: 'Paper',
      value: 'A4',
      items: const [
        CarbonSelectItem(value: 'A4', label: 'A4'),
        CarbonSelectItem(value: 'A5', label: 'A5'),
      ],
      onChanged: (_) {},
    ),
  ),
  _Part(
    'combobox',
    CarbonCombobox<String>,
    () => CarbonCombobox<String>(
      labelText: 'City',
      options: const ['Lima', 'Oslo'],
      onSelected: (_) {},
    ),
  ),
  _Part(
    'multi-select',
    CarbonTagInput<String>,
    () => CarbonTagInput<String>(
      labelText: 'Labels',
      options: const ['Work', 'Home'],
      values: const [],
      displayStringForOption: (n) => n,
      onChanged: (_) {},
    ),
  ),
  _Part(
    'date picker',
    CarbonDatePicker,
    () => CarbonDatePicker(
      labelText: 'Due',
      firstDate: DateTime(2026, 11),
      lastDate: DateTime(2026, 12, 31),
      value: DateTime(2026, 11, 20),
      onChanged: (_) {},
      currentDate: DateTime(2026, 11, 12),
    ),
  ),
  _Part(
    'date range picker',
    CarbonDateRangePicker,
    () => CarbonDateRangePicker(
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
    CarbonTimeField,
    () => CarbonTimeField(
      labelText: 'Reminder',
      value: const CarbonTime(hour: 9, minute: 30),
      onChanged: (_) {},
    ),
  ),
  _Part(
    'number field',
    CarbonNumberField,
    () => CarbonNumberField(
      semanticLabel: 'Copies',
      min: 1,
      max: 9,
      value: 2,
      onChanged: (_) {},
    ),
  ),
  _Part(
    'phone field',
    CarbonPhoneField,
    () => CarbonPhoneField(
      semanticLabel: 'Phone',
      value: const RawPhoneNumber('+442079460018'),
      onChanged: (_) {},
    ),
  ),
  _Part(
    'money field',
    CarbonMoneyField,
    () => CarbonMoneyField(
      semanticLabel: 'Rate',
      value: const RawMoney(8500, 'EUR'),
      currencies: const ['EUR', 'USD'],
      onChanged: (_) {},
    ),
  ),
  _Part(
    'one-time code',
    CarbonOtpField,
    () => CarbonOtpField(semanticLabel: 'Code', length: 4, onChanged: (_) {}),
  ),
  _Part(
    'checkbox',
    CarbonCheckbox,
    () => CarbonCheckbox(
      semanticLabel: 'Receipt',
      value: false,
      onChanged: (_) {},
    ),
  ),
  _Part(
    'radio group',
    CarbonRadioGroup<String>,
    () => CarbonRadioGroup<String>(
      semanticLabel: 'Delivery',
      options: const ['Pickup', 'Courier'],
      groupValue: 'Pickup',
      labelOf: (n) => n,
      onChanged: (_) {},
    ),
    line: true,
  ),
  _Part(
    'file upload',
    CarbonFileUpload,
    () => CarbonFileUpload(
      buttonLabel: const Text('Choose file'),
      labelText: 'Attachment',
      onPressed: () {},
      files: const [],
      onRemoved: (_) {},
    ),
    line: true,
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
          final change = wrong.since(rest);
          expect(
            part.line
                ? change.most > 96 && change.over24 >= 0.005 * change.pixels
                : change.drawn,
            isTrue,
            reason: '$change',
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
