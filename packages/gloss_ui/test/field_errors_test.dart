// Decision 2 of the round-2 audit: every part that takes input shows an
// error. Wrapped in the look's field in error, each part draws its error
// itself (not the message alone), its control says it is invalid, and the
// keyboard's focus still shows on it.
import 'dart:ui' show Tristate;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gloss_ui/gloss_ui.dart';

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
      GlossApp(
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
    GlossFormField(labelText: 'Field', errorText: error, child: part);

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

const _focusShare = 0.75;

final _parts = <_Part>[
  _Part(
    'text field',
    GlossTextField,
    () => GlossTextField(labelText: 'Title', onChanged: (_) {}),
  ),
  _Part(
    'password field',
    GlossPasswordField,
    () => GlossPasswordField(labelText: 'Password', onChanged: (_) {}),
  ),
  _Part(
    'text area',
    GlossTextArea,
    () => GlossTextArea(labelText: 'Note', onChanged: (_) {}),
  ),
  _Part(
    'input group',
    GlossInputGroup,
    () => GlossInputGroup(
      labelText: 'Weight',
      suffixText: 'kg',
      onChanged: (_) {},
    ),
  ),
  _Part(
    'search field',
    GlossSearchField,
    () => GlossSearchField(
      semanticLabel: 'Find',
      hintText: 'Search',
      onChanged: (_) {},
    ),
  ),
  _Part(
    'one-time code',
    GlossOtpField,
    () => GlossOtpField(length: 4, semanticLabel: 'Code', onChanged: (_) {}),
  ),
  _Part(
    'combobox',
    GlossCombobox<String>,
    () => GlossCombobox<String>(
      labelText: 'City',
      options: const ['Lima', 'Oslo'],
      onSelected: (_) {},
    ),
  ),
  _Part(
    'select',
    GlossSelect<String>,
    () => GlossSelect<String>(
      labelText: 'Paper',
      value: 'A4',
      items: const [
        GlossSelectItem(value: 'A4', label: Text('A4')),
        GlossSelectItem(value: 'A5', label: Text('A5')),
      ],
      onChanged: (_) {},
    ),
  ),
  _Part(
    'checkbox',
    GlossCheckbox,
    () => GlossCheckbox(
      semanticLabel: 'Receipt',
      value: false,
      onChanged: (_) {},
    ),
    line: true,
  ),
  _Part(
    'radio group',
    GlossRadioGroup<String>,
    () => GlossRadioGroup<String>(
      semanticLabel: 'Delivery',
      options: const ['Pickup', 'Courier'],
      groupValue: 'Pickup',
      labelOf: (o) => o,
      onChanged: (_) {},
    ),
    line: true,
  ),
  _Part(
    'radio',
    GlossRadio<String>,
    () => GlossRadio<String>(
      semanticLabel: 'Pickup',
      value: 'Pickup',
      groupValue: 'Pickup',
      onChanged: (_) {},
    ),
    line: true,
  ),
  _Part(
    'number field',
    GlossStepper,
    () => GlossStepper(
      semanticLabel: 'Copies',
      min: 1,
      max: 9,
      value: 2,
      onChanged: (_) {},
    ),
    line: true,
  ),
  _Part(
    'date picker',
    GlossDatePicker,
    () => GlossDatePicker(
      labelText: 'Due',
      firstDate: DateTime(2026, 11),
      lastDate: DateTime(2026, 12, 31),
      value: DateTime(2026, 11, 12),
      currentDate: DateTime(2026, 11, 12),
      onChanged: (_) {},
    ),
  ),
  _Part(
    'date range picker',
    GlossDateRangePicker,
    () => GlossDateRangePicker(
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
    GlossTimePicker,
    () => GlossTimePicker(
      semanticLabel: 'Reminder',
      value: const GlossTime(hour: 9, minute: 30),
      onChanged: (_) {},
    ),
    line: true,
  ),
  _Part(
    'file upload',
    GlossFileDrop,
    () => GlossFileDrop(labelText: 'Attachment', onChoose: () {}),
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
