// Decision 2 of the round-2 audit: every part that takes input shows an
// error. Wrapped in the look's field in error, each part draws its error
// itself (not the message alone), its control says it is invalid, and the
// keyboard's focus still shows on it.
import 'dart:ui' show Tristate;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:ui_core/ui_core.dart' show RawTimeOfDay;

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
      CyberdeckApp(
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
    CyberdeckFormField(errorText: error, child: part);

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

  /// Draws its error as a line of its own (a ring in the danger tone round a
  /// radio), so the change is a line, full strength over few pixels, not a
  /// filled area.
  final bool line;
}

// Out of error, Tab lights a field's rim and sets the pips in its corners; in
// error the rim stays the danger colour (focus must not read as the error
// gone), so focus is the pips alone: a fifth of the change or more.
const _focusShare = 0.2;

final _parts = <_Part>[
  _Part(
    'text field',
    CyberdeckTextField,
    () => CyberdeckTextField(labelText: 'Title', onChanged: (_) {}),
  ),
  _Part(
    'password field',
    CyberdeckPasswordField,
    () => CyberdeckPasswordField(labelText: 'Password', onChanged: (_) {}),
  ),
  _Part(
    'text area',
    CyberdeckTextField,
    () => CyberdeckTextField(
      labelText: 'Note',
      minLines: 2,
      maxLines: 3,
      onChanged: (_) {},
    ),
  ),
  _Part(
    'input group',
    CyberdeckInputGroup,
    () => CyberdeckInputGroup(
      labelText: 'Weight',
      suffix: const Text('kg'),
      onChanged: (_) {},
    ),
  ),
  _Part(
    'search field',
    CyberdeckSearchField,
    () => CyberdeckSearchField(
      labelText: 'Find',
      hintText: 'Search',
      onChanged: (_) {},
    ),
  ),
  _Part(
    'select',
    CyberdeckSelect<String>,
    () => CyberdeckSelect<String>(
      labelText: 'Paper',
      value: 'A4',
      items: const [
        CyberdeckSelectItem(value: 'A4', label: Text('A4')),
        CyberdeckSelectItem(value: 'A5', label: Text('A5')),
      ],
      onChanged: (_) {},
    ),
  ),
  _Part(
    'combobox',
    CyberdeckCombobox<String>,
    () => CyberdeckCombobox<String>(
      labelText: 'City',
      options: const ['Lima', 'Oslo'],
      onSelected: (_) {},
    ),
  ),
  _Part(
    'multi-select',
    CyberdeckTagInput<String>,
    () => CyberdeckTagInput<String>(
      labelText: 'Labels',
      options: const ['Work', 'Home'],
      values: const [],
      onChanged: (_) {},
    ),
  ),
  _Part(
    'date picker',
    CyberdeckDatePicker,
    () => CyberdeckDatePicker(
      labelText: 'Due',
      firstDate: DateTime(2026, 11),
      lastDate: DateTime(2026, 12, 31),
      value: null,
      onChanged: (_) {},
    ),
  ),
  _Part(
    'date range picker',
    CyberdeckDateRangePicker,
    () => CyberdeckDateRangePicker(
      labelText: 'Stay',
      firstDate: DateTime(2026, 11),
      lastDate: DateTime(2026, 12, 31),
      value: null,
      onChanged: (_) {},
    ),
  ),
  _Part(
    'time picker',
    CyberdeckTimePicker,
    () => CyberdeckTimePicker(
      labelText: 'Reminder',
      value: const RawTimeOfDay(hour: 9, minute: 30),
      onChanged: (_) {},
    ),
  ),
  _Part(
    'number field',
    CyberdeckNumberField,
    () => CyberdeckNumberField(
      semanticLabel: 'Copies',
      min: 1,
      max: 9,
      value: 2,
      onChanged: (_) {},
    ),
  ),
  _Part(
    'one-time code',
    CyberdeckOtpField,
    () =>
        CyberdeckOtpField(semanticLabel: 'Code', length: 4, onChanged: (_) {}),
  ),
  _Part(
    'checkbox',
    CyberdeckCheckbox,
    () => CyberdeckCheckbox(
      semanticLabel: 'Receipt',
      value: false,
      onChanged: (_) {},
    ),
    line: true,
  ),
  _Part(
    'radio group',
    CyberdeckRadioGroup<String>,
    () => CyberdeckRadioGroup<String>(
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
    CyberdeckFileUpload,
    () => CyberdeckFileUpload(
      title: const Text('Attachment'),
      buttonLabel: const Text('Choose file'),
      files: const [],
      onPick: () {},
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
