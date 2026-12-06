import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:brutal_ui/brutal_ui.dart';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_core/ui_core.dart';

class _Part {
  const _Part(this.name, this.states, this.build);
  final String name;
  final Set<WidgetState> states;
  final Widget Function(bool disabled, bool error) build;
}

final _parts = <_Part>[
  _Part(
    'ToggleGroup',
    {WidgetState.disabled},
    (disabled, error) => BrutalToggleGroup<int>(
      options: [1, 2],
      selected: {1},
      onSelectionChanged: disabled ? null : (_) {},
      labelOf: (v) => 'Shelf $v',
      semanticLabel: 'Sample',
    ),
  ),
  _Part(
    'Button',
    {WidgetState.disabled},
    (disabled, error) => BrutalButton(
      onPressed: disabled ? null : () {},
      child: const Text('Shelf'),
    ),
  ),
  _Part(
    'Button.destructive',
    {WidgetState.disabled},
    (disabled, error) => BrutalButton(
      isDestructiveAction: true,
      onPressed: disabled ? null : () {},
      child: const Text('Shelf'),
    ),
  ),
  _Part(
    'Button.filled',
    {WidgetState.disabled},
    (disabled, error) => BrutalButton.filled(
      onPressed: disabled ? null : () {},
      child: const Text('Shelf'),
    ),
  ),
  _Part(
    'IconButton',
    {WidgetState.disabled},
    (disabled, error) => BrutalIconButton(
      onPressed: disabled ? null : () {},
      icon: const Icon(IconData(0x2b), size: 16),
      tooltip: 'Options',
    ),
  ),
  _Part(
    'SplitButton',
    {WidgetState.disabled},
    (disabled, error) => BrutalSplitButton(
      onPressed: disabled ? null : () {},
      actions: [
        BrutalMenuItem(label: const Text('Shelf'), onPressed: () {}),
        BrutalMenuItem(label: const Text('Desk'), onPressed: () {}),
      ],
      child: const Text('Shelf'),
    ),
  ),
  _Part(
    'FloatingButton',
    {WidgetState.disabled},
    (disabled, error) => BrutalFloatingButton(
      onPressed: disabled ? null : () {},
      icon: const Icon(IconData(0x2b), size: 16),
      tooltip: 'Options',
    ),
  ),
  _Part(
    'Checkbox',
    {WidgetState.error, WidgetState.disabled},
    (disabled, error) => BrutalCheckbox(
      value: false,
      onChanged: disabled ? null : (_) {},
      semanticLabel: 'Sample',
      isError: error,
    ),
  ),
  _Part(
    'Checkbox.checked',
    {WidgetState.error, WidgetState.disabled},
    (disabled, error) => BrutalCheckbox(
      value: true,
      onChanged: disabled ? null : (_) {},
      semanticLabel: 'Sample',
      isError: error,
    ),
  ),
  _Part(
    'Radio',
    {WidgetState.disabled},
    (disabled, error) => RadioGroup<int>(
      groupValue: 0,
      onChanged: (_) {},
      child: BrutalRadio<int>(
        value: 1,
        onChanged: (_) {},
        enabled: !disabled,
        semanticLabel: 'Sample',
      ),
    ),
  ),
  _Part(
    'Radio.alternate',
    {WidgetState.disabled},
    (disabled, error) => RadioGroup<int>(
      groupValue: 1,
      onChanged: (_) {},
      child: BrutalRadio<int>(
        value: 1,
        onChanged: (_) {},
        enabled: !disabled,
        semanticLabel: 'Sample',
      ),
    ),
  ),
  _Part(
    'Switch',
    {WidgetState.disabled},
    (disabled, error) => BrutalSwitch(
      value: false,
      onChanged: disabled ? null : (_) {},
      semanticLabel: 'Sample',
    ),
  ),
  _Part(
    'Switch.checked',
    {WidgetState.disabled},
    (disabled, error) => BrutalSwitch(
      value: true,
      onChanged: disabled ? null : (_) {},
      semanticLabel: 'Sample',
    ),
  ),
  _Part(
    'SegmentedButton',
    {WidgetState.disabled},
    (disabled, error) => BrutalSegmentedButton<int>(
      segments: const [
        BrutalSegment<int>(value: 1, label: Text('Shelf')),
        BrutalSegment<int>(value: 2, label: Text('Desk')),
      ],
      value: 1,
      onChanged: disabled ? null : (_) {},
      semanticLabel: 'Sample',
    ),
  ),
  _Part(
    'Stepper',
    {WidgetState.disabled},
    (disabled, error) => BrutalStepper(
      value: 1,
      onChanged: disabled ? null : (_) {},
      semanticLabel: 'Sample',
    ),
  ),
  _Part(
    'SearchField',
    {WidgetState.disabled},
    (disabled, error) => BrutalSearchField(
      labelText: 'Collection',
      onChanged: (_) {},
      enabled: !disabled,
    ),
  ),
  _Part(
    'PasswordField',
    {WidgetState.error, WidgetState.disabled},
    (disabled, error) => BrutalPasswordField(
      labelText: 'Collection',
      errorText: error ? 'Invalid' : null,
      onChanged: (_) {},
      enabled: !disabled,
    ),
  ),
  _Part(
    'InputGroup',
    {WidgetState.error, WidgetState.disabled},
    (disabled, error) => BrutalInputGroup(
      labelText: 'Collection',
      errorText: error ? 'Invalid' : null,
      onChanged: (_) {},
      enabled: !disabled,
    ),
  ),
  _Part(
    'CodeField',
    {WidgetState.error, WidgetState.disabled},
    (disabled, error) => BrutalCodeField(
      length: 4,
      labelText: 'Collection',
      errorText: error ? 'Invalid' : null,
      onChanged: (_) {},
      enabled: !disabled,
    ),
  ),
  _Part(
    'Combobox',
    {WidgetState.error, WidgetState.disabled},
    (disabled, error) => BrutalCombobox<int>(
      options: [1, 2],
      displayStringForOption: (v) => 'Shelf $v',
      onSelected: (_) {},
      labelText: 'Collection',
      errorText: error ? 'Invalid' : null,
      enabled: !disabled,
    ),
  ),
  _Part(
    'TagInput',
    {WidgetState.error, WidgetState.disabled},
    (disabled, error) => BrutalTagInput<int>(
      values: <int>[],
      onChanged: (_) {},
      options: [1, 2],
      displayStringForOption: (v) => 'Shelf $v',
      labelText: 'Collection',
      errorText: error ? 'Invalid' : null,
      enabled: !disabled,
    ),
  ),
  _Part(
    'Calendar.day',
    {WidgetState.disabled},
    (disabled, error) => BrutalCalendar(
      firstDate: DateTime(2026, 6),
      lastDate: DateTime(2026, 6, 30),
      currentDate: DateTime(2026, 6, 8),
      onDateChanged: (_) {},
      selectableDayPredicate: (day) => !disabled || day.day != 17,
    ),
  ),
  _Part(
    'Calendar',
    {WidgetState.disabled},
    (disabled, error) => BrutalCalendar(
      firstDate: DateTime(2026, 1, 1),
      lastDate: DateTime(2026, 12, 31),
      onDateChanged: disabled ? null : (_) {},
    ),
  ),
  _Part(
    'Calendar.range',
    {WidgetState.disabled},
    (disabled, error) => BrutalCalendar.range(
      firstDate: DateTime(2026, 1, 1),
      lastDate: DateTime(2026, 12, 31),
      onRangeChanged: disabled ? null : (_) {},
    ),
  ),
  _Part(
    'DatePicker',
    {WidgetState.error, WidgetState.disabled},
    (disabled, error) => BrutalDatePicker(
      value: DateTime(2026, 6, 1),
      onChanged: disabled ? null : (_) {},
      firstDate: DateTime(2026, 1, 1),
      lastDate: DateTime(2026, 12, 31),
      labelText: 'Collection',
      errorText: error ? 'Invalid' : null,
    ),
  ),
  _Part(
    'DateRangePicker',
    {WidgetState.error, WidgetState.disabled},
    (disabled, error) => BrutalDateRangePicker(
      value: null,
      onChanged: disabled ? null : (_) {},
      firstDate: DateTime(2026, 1, 1),
      lastDate: DateTime(2026, 12, 31),
      labelText: 'Collection',
      errorText: error ? 'Invalid' : null,
    ),
  ),
  _Part(
    'WheelPicker',
    {WidgetState.disabled},
    (disabled, error) => BrutalWheelPicker<int>(
      items: [1, 2],
      value: 1,
      onChanged: disabled ? null : (_) {},
      labelOf: (v) => 'Shelf $v',
      semanticLabel: 'Sample',
    ),
  ),
  _Part(
    'TimePicker',
    {WidgetState.disabled},
    (disabled, error) => BrutalTimePicker(
      value: const BrutalTime(hour: 9, minute: 30),
      onChanged: disabled ? null : (_) {},
      semanticLabel: 'Sample',
    ),
  ),
  _Part(
    'ColorPicker',
    {WidgetState.disabled},
    (disabled, error) => BrutalColorPicker(
      value: const Color(0xff769683),
      onChanged: disabled ? null : (_) {},
    ),
  ),
  _Part(
    'Select',
    {WidgetState.error, WidgetState.disabled},
    (disabled, error) => BrutalSelect<int>(
      items: const [
        BrutalSelectItem<int>(value: 1, label: Text('Shelf')),
        BrutalSelectItem<int>(value: 2, label: Text('Desk')),
      ],
      value: 1,
      onChanged: disabled ? null : (_) {},
      labelText: 'Collection',
      errorText: error ? 'Invalid' : null,
    ),
  ),
  _Part(
    'Slider',
    {WidgetState.disabled},
    (disabled, error) => BrutalSlider(
      value: .5,
      onChanged: disabled ? null : (_) {},
      semanticLabel: 'Sample',
    ),
  ),
  _Part(
    'RangeSlider',
    {WidgetState.disabled},
    (disabled, error) => BrutalRangeSlider(
      values: const BrutalRangeValues(.25, .75),
      onChanged: disabled ? null : (_) {},
    ),
  ),
  _Part(
    'Chip',
    {WidgetState.disabled},
    (disabled, error) => BrutalChip(
      label: const Text('Shelf'),
      selected: false,
      onSelected: disabled ? null : (_) {},
    ),
  ),
  _Part(
    'Chip.selected',
    {WidgetState.disabled},
    (disabled, error) => BrutalChip(
      label: const Text('Shelf'),
      selected: true,
      onSelected: disabled ? null : (_) {},
    ),
  ),
  _Part(
    'Rating',
    {WidgetState.disabled},
    (disabled, error) => BrutalRating(
      value: 1,
      onChanged: disabled ? null : (_) {},
      semanticLabel: 'Sample',
    ),
  ),
  _Part(
    'FileDrop',
    {WidgetState.disabled},
    (disabled, error) => BrutalFileDrop(
      onChoose: disabled ? null : () {},
      onRemove: disabled ? null : (_) {},
      labelText: 'Collection',
    ),
  ),
  _Part(
    'TextField',
    {WidgetState.error, WidgetState.disabled},
    (disabled, error) => BrutalTextField(
      labelText: 'Collection',
      errorText: error ? 'Invalid' : null,
      onChanged: (_) {},
      enabled: !disabled,
    ),
  ),
  _Part(
    'TextField.multiline',
    {WidgetState.error, WidgetState.disabled},
    (disabled, error) => BrutalTextField(
      minLines: 3,
      maxLines: 3,
      labelText: 'Collection',
      errorText: error ? 'Invalid' : null,
      onChanged: (_) {},
      enabled: !disabled,
    ),
  ),
  _Part(
    'Pagination',
    {WidgetState.disabled},
    (disabled, error) => BrutalPagination(
      page: 1,
      pageCount: 3,
      onPageChanged: disabled ? null : (_) {},
      semanticLabel: 'Sample',
    ),
  ),
];

Future<Uint8List> _draw(
  WidgetTester tester,
  BrutalThemeData base,
  RawStyle style,
  Widget child,
) async {
  final shot = GlobalKey();
  final theme = base.copyWith(
    filledButtonStyle: (base.filledButtonStyle ?? const RawStyle()).merge(
      style,
    ),
    framedButtonStyle: (base.framedButtonStyle ?? const RawStyle()).merge(
      style,
    ),
    destructiveButtonStyle: (base.destructiveButtonStyle ?? const RawStyle())
        .merge(style),
    iconButtonStyle: (base.iconButtonStyle ?? const RawStyle()).merge(style),
    floatingButtonStyle: (base.floatingButtonStyle ?? const RawStyle()).merge(
      style,
    ),
    checkboxStyle: (base.checkboxStyle ?? const RawStyle()).merge(style),
    radioStyle: (base.radioStyle ?? const RawStyle()).merge(style),
    switchStyle: (base.switchStyle ?? const RawStyle()).merge(style),
    segmentedButtonStyle: (base.segmentedButtonStyle ?? const RawStyle()).merge(
      style,
    ),
    stepperStyle: (base.stepperStyle ?? const RawStyle()).merge(style),
    textFieldStyle: (base.textFieldStyle ?? const RawStyle()).merge(style),
    calendarStyle: (base.calendarStyle ?? const RawStyle()).merge(style),
    colorPickerStyle: (base.colorPickerStyle ?? const RawStyle()).merge(style),
    wheelPickerStyle: (base.wheelPickerStyle ?? const RawStyle()).merge(style),
    sliderStyle: (base.sliderStyle ?? const RawStyle()).merge(style),
    chipStyle: (base.chipStyle ?? const RawStyle()).merge(style),
    ratingStyle: (base.ratingStyle ?? const RawStyle()).merge(style),
    fileDropStyle: (base.fileDropStyle ?? const RawStyle()).merge(style),
    toggleGroupStyle: (base.toggleGroupStyle ?? const RawStyle()).merge(style),
    paginationStyle: (base.paginationStyle ?? const RawStyle()).merge(style),
  );
  await tester.pumpWidget(
    MaterialApp(
      home: BrutalTheme(
        data: theme,
        child: Align(
          alignment: Alignment.topLeft,
          child: RepaintBoundary(
            key: shot,
            child: SizedBox(
              width: 390,
              child: ColoredBox(color: theme.colors.paper, child: child),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 600));
  final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(shot));
  return (await tester.runAsync(() async {
    final image = await boundary.toImage();
    try {
      final data = (await image.toByteData(
        format: ui.ImageByteFormat.rawRgba,
      ))!;
      return data.buffer.asUint8List();
    } finally {
      image.dispose();
    }
  }))!;
}

void main() {
  const grey = Color(0xff808080);
  const blue = Color(0xff0066ef);
  for (final base in [BrutalThemeData.light(), BrutalThemeData.dark()]) {
    testWidgets(
      'disabled rule is quieter than the enabled app rule on ${base.colors.brightness.name} paper',
      (tester) async {
        const style = RawStyle(
          side: WidgetStatePropertyAll(BorderSide(color: grey, width: 2)),
        );
        final part = _parts.firstWhere((p) => p.name == 'Checkbox');
        final live = await _draw(tester, base, style, part.build(false, false));
        final off = await _draw(tester, base, style, part.build(true, false));
        final explicit = await _draw(
          tester,
          base,
          RawStyle(
            side: WidgetStateProperty.resolveWith(
              (states) => BorderSide(
                width: 2,
                color: states.contains(WidgetState.disabled) ? blue : grey,
              ),
            ),
          ),
          part.build(true, false),
        );
        Color at(Uint8List bytes, int i) =>
            Color.fromARGB(bytes[i + 3], bytes[i], bytes[i + 1], bytes[i + 2]);
        final counts = <Color, int>{};
        for (var i = 0; i < off.length; i += 4) {
          if (at(live, i) != grey || at(explicit, i) != blue) continue;
          final ink = at(off, i);
          counts[ink] = (counts[ink] ?? 0) + 1;
        }
        expect(counts, isNotEmpty);
        final actual = counts.entries
            .reduce((a, b) => a.value >= b.value ? a : b)
            .key;
        expect(
          RawPalette.contrastRatio(actual, base.colors.paper),
          lessThan(RawPalette.contrastRatio(grey, base.colors.paper)),
        );
      },
    );
  }
  for (final state in [WidgetState.error, WidgetState.disabled]) {
    testWidgets(
      'a plain edge keeps the signal and an answering edge wins over a plain side in ${state.name}',
      (tester) async {
        final base = BrutalThemeData.light();
        final part = BrutalTextField(
          enabled: state != WidgetState.disabled,
          errorText: state == WidgetState.error ? 'Missing' : null,
        );
        final ink = state == WidgetState.error
            ? base.colors.danger
            : Color.lerp(grey, base.colors.paper, .45)!;
        RawStyle edge(Color? answer, {bool side = false}) => RawStyle(
          side: side
              ? const WidgetStatePropertyAll(BorderSide(color: grey, width: 2))
              : null,
          sideColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(state) ? answer ?? grey : grey,
          ),
        );
        for (final side in [false, true]) {
          final plain = await _draw(tester, base, edge(null, side: side), part);
          final kept = await _draw(tester, base, edge(ink, side: side), part);
          final own = await _draw(tester, base, edge(blue, side: side), part);
          expect(listEquals(plain, kept), isTrue);
          expect(listEquals(plain, own), isFalse);
        }
      },
    );
  }
  for (final p in _parts) {
    for (final state in p.states) {
      testWidgets('${p.name} keeps its ${state.name} rule', (tester) async {
        for (final base in [BrutalThemeData.light(), BrutalThemeData.dark()]) {
          final stateInk = state == WidgetState.error
              ? base.colors.danger
              : Color.lerp(grey, base.colors.paper, .45)!;
          final child = p.build(
            state == WidgetState.disabled,
            state == WidgetState.error,
          );
          RawStyle side(double width, [Color? answer]) => RawStyle(
            side: WidgetStateProperty.resolveWith(
              (states) => BorderSide(
                width: width,
                color: states.contains(state) ? answer ?? grey : grey,
              ),
            ),
          );
          final plain = await _draw(tester, base, side(2), child);
          final native = await _draw(tester, base, side(2, stateInk), child);
          expect(
            listEquals(plain, native),
            isTrue,
            reason:
                'plain side uses the danger colour or fades the supplied ink',
          );
          final explicit = await _draw(tester, base, side(2, blue), child);
          expect(
            listEquals(plain, explicit),
            isFalse,
            reason: 'state-specific side sets the colour',
          );
          final wider = await _draw(tester, base, side(4), child);
          expect(
            listEquals(plain, wider),
            isFalse,
            reason: 'the state uses the supplied width',
          );
        }
      });
    }
  }
}
