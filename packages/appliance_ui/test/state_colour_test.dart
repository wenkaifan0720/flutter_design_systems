import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:appliance_ui/appliance_ui.dart';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

class _Part {
  const _Part(this.name, this.states, this.build);
  final String name;
  final Set<WidgetState> states;
  final Widget Function(bool disabled, bool error) build;
}

Widget _host(bool night, RawStyle? s, Widget child) {
  final base = night ? ApplianceThemeData.dark() : ApplianceThemeData.light();
  final theme = s == null
      ? base
      : base.copyWith(
          buttonStyle: (base.buttonStyle ?? const RawStyle()).merge(s),
          filledButtonStyle: (base.filledButtonStyle ?? const RawStyle()).merge(
            s,
          ),
          textButtonStyle: (base.textButtonStyle ?? const RawStyle()).merge(s),
          iconButtonStyle: (base.iconButtonStyle ?? const RawStyle()).merge(s),
          textFieldStyle: (base.textFieldStyle ?? const RawStyle()).merge(s),
          selectStyle: (base.selectStyle ?? const RawStyle()).merge(s),
          menuStyle: (base.menuStyle ?? const RawStyle()).merge(s),
          toggleStyle: (base.toggleStyle ?? const RawStyle()).merge(s),
          selectorStyle: (base.selectorStyle ?? const RawStyle()).merge(s),
          sliderStyle: (base.sliderStyle ?? const RawStyle()).merge(s),
          stepperStyle: (base.stepperStyle ?? const RawStyle()).merge(s),
          panelStyle: (base.panelStyle ?? const RawStyle()).merge(s),
          listTileStyle: (base.listTileStyle ?? const RawStyle()).merge(s),
          navigationStyle: (base.navigationStyle ?? const RawStyle()).merge(s),
          dialogStyle: (base.dialogStyle ?? const RawStyle()).merge(s),
          toastStyle: (base.toastStyle ?? const RawStyle()).merge(s),
          linkStyle: (base.linkStyle ?? const RawStyle()).merge(s),
          chipStyle: (base.chipStyle ?? const RawStyle()).merge(s),
          tagStyle: (base.tagStyle ?? const RawStyle()).merge(s),
          displayStyle: (base.displayStyle ?? const RawStyle()).merge(s),
          tooltipStyle: (base.tooltipStyle ?? const RawStyle()).merge(s),
          popoverStyle: (base.popoverStyle ?? const RawStyle()).merge(s),
          tableStyle: (base.tableStyle ?? const RawStyle()).merge(s),
          bannerStyle: (base.bannerStyle ?? const RawStyle()).merge(s),
          progressStyle: (base.progressStyle ?? const RawStyle()).merge(s),
          chartStyle: (base.chartStyle ?? const RawStyle()).merge(s),
          avatarStyle: (base.avatarStyle ?? const RawStyle()).merge(s),
          calendarStyle: (base.calendarStyle ?? const RawStyle()).merge(s),
          appBarStyle: (base.appBarStyle ?? const RawStyle()).merge(s),
          tabBarStyle: (base.tabBarStyle ?? const RawStyle()).merge(s),
          sheetStyle: (base.sheetStyle ?? const RawStyle()).merge(s),
          paginationStyle: (base.paginationStyle ?? const RawStyle()).merge(s),
          treeStyle: (base.treeStyle ?? const RawStyle()).merge(s),
          sectionHeaderStyle: (base.sectionHeaderStyle ?? const RawStyle())
              .merge(s),
          fieldLabelStyle: (base.fieldLabelStyle ?? const RawStyle()).merge(s),
          scrollAreaStyle: (base.scrollAreaStyle ?? const RawStyle()).merge(s),
          splitViewStyle: (base.splitViewStyle ?? const RawStyle()).merge(s),
          swipeActionsStyle: (base.swipeActionsStyle ?? const RawStyle()).merge(
            s,
          ),
          refreshStyle: (base.refreshStyle ?? const RawStyle()).merge(s),
          reorderableListStyle: (base.reorderableListStyle ?? const RawStyle())
              .merge(s),
        );
  return ApplianceTheme(
    data: theme,
    child: ColoredBox(color: base.colors.surface, child: child),
  );
}

final _parts = <_Part>[
  _Part(
    'ToggleGroup',
    {WidgetState.disabled},
    (disabled, error) => ApplianceToggleGroup<int>(
      options: [
        const ApplianceToggleOption<int>(value: 1, label: Text('Shelf')),
        const ApplianceToggleOption<int>(value: 2, label: Text('Desk')),
      ],
      selected: {1},
      onSelectionChanged: disabled ? null : (_) {},
      semanticLabel: 'Sample',
    ),
  ),
  _Part(
    'SplitButton',
    {WidgetState.disabled},
    (disabled, error) => ApplianceSplitButton(
      label: const Text('Shelf'),
      onPressed: disabled ? null : () {},
      actions: [
        RawSplitAction(label: 'More', onPressed: () {}),
        RawSplitAction(label: 'More', onPressed: () {}),
      ],
    ),
  ),
  _Part(
    'Button',
    {WidgetState.disabled},
    (disabled, error) => ApplianceButton(
      onPressed: disabled ? null : () {},
      child: const Text('Shelf'),
    ),
  ),
  _Part(
    'Button.destructive',
    {WidgetState.disabled},
    (disabled, error) => ApplianceButton(
      isDestructiveAction: true,
      onPressed: disabled ? null : () {},
      child: const Text('Shelf'),
    ),
  ),
  _Part(
    'Button.filled',
    {WidgetState.disabled},
    (disabled, error) => ApplianceButton.filled(
      onPressed: disabled ? null : () {},
      child: const Text('Shelf'),
    ),
  ),
  _Part(
    'Button.text',
    {WidgetState.disabled},
    (disabled, error) => ApplianceButton.text(
      onPressed: disabled ? null : () {},
      child: const Text('Shelf'),
    ),
  ),
  _Part(
    'IconButton',
    {WidgetState.disabled},
    (disabled, error) => ApplianceIconButton(
      icon: const Icon(IconData(0x2b), size: 16),
      semanticLabel: 'Sample',
      onPressed: disabled ? null : () {},
    ),
  ),
  _Part(
    'Checkbox',
    {WidgetState.disabled},
    (disabled, error) => ApplianceCheckbox(
      value: false,
      onChanged: disabled ? null : (_) {},
      semanticLabel: 'Sample',
    ),
  ),
  _Part(
    'Checkbox.checked',
    {WidgetState.disabled},
    (disabled, error) => ApplianceCheckbox(
      value: true,
      onChanged: disabled ? null : (_) {},
      semanticLabel: 'Sample',
    ),
  ),
  _Part(
    'Radio',
    {WidgetState.disabled},
    (disabled, error) => RadioGroup<int>(
      groupValue: 0,
      onChanged: (_) {},
      child: ApplianceRadio<int>(
        value: 1,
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
      child: ApplianceRadio<int>(
        value: 1,
        enabled: !disabled,
        semanticLabel: 'Sample',
      ),
    ),
  ),
  _Part(
    'RadioGroup',
    {WidgetState.disabled},
    (disabled, error) => ApplianceRadioGroup<int>(
      options: [1, 2],
      value: 1,
      labelOf: (v) => 'Shelf $v',
      onChanged: disabled ? null : (_) {},
      semanticLabel: 'Sample',
    ),
  ),
  _Part(
    'Switch',
    {WidgetState.disabled},
    (disabled, error) => ApplianceSwitch(
      value: false,
      onChanged: disabled ? null : (_) {},
      semanticLabel: 'Sample',
    ),
  ),
  _Part(
    'Switch.checked',
    {WidgetState.disabled},
    (disabled, error) => ApplianceSwitch(
      value: true,
      onChanged: disabled ? null : (_) {},
      semanticLabel: 'Sample',
    ),
  ),
  _Part(
    'SegmentedButton',
    {WidgetState.disabled},
    (disabled, error) => ApplianceSegmentedButton<int>(
      segments: [
        const ApplianceSegment<int>(value: 1, label: Text('Shelf')),
        const ApplianceSegment<int>(value: 2, label: Text('Desk')),
      ],
      value: 1,
      onChanged: disabled ? null : (_) {},
      semanticLabel: 'Sample',
    ),
  ),
  _Part(
    'TabBar',
    {WidgetState.disabled},
    (disabled, error) => ApplianceTabBar<int>(
      tabs: [
        const ApplianceSegment<int>(value: 1, label: Text('Shelf')),
        const ApplianceSegment<int>(value: 2, label: Text('Desk')),
      ],
      value: 1,
      onChanged: disabled ? null : (_) {},
      semanticLabel: 'Sample',
    ),
  ),
  _Part(
    'Stepper',
    {WidgetState.disabled},
    (disabled, error) => ApplianceStepper(
      value: 1,
      onChanged: disabled ? null : (_) {},
      semanticLabel: 'Sample',
    ),
  ),
  _Part(
    'DatePicker',
    {WidgetState.error, WidgetState.disabled},
    (disabled, error) => ApplianceDatePicker(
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
    (disabled, error) => ApplianceDateRangePicker(
      value: null,
      onChanged: disabled ? null : (_) {},
      firstDate: DateTime(2026, 1, 1),
      lastDate: DateTime(2026, 12, 31),
      labelText: 'Collection',
      errorText: error ? 'Invalid' : null,
    ),
  ),
  _Part(
    'TimePicker',
    {WidgetState.disabled},
    (disabled, error) => ApplianceTimePicker(
      value: const RawTimeOfDay(hour: 9, minute: 30),
      onChanged: disabled ? null : (_) {},
      semanticLabel: 'Sample',
    ),
  ),
  _Part(
    'SearchField',
    {WidgetState.disabled},
    (disabled, error) => ApplianceSearchField(
      semanticLabel: 'Sample',
      onChanged: (_) {},
      enabled: !disabled,
    ),
  ),
  _Part(
    'PasswordField',
    {WidgetState.error, WidgetState.disabled},
    (disabled, error) => AppliancePasswordField(
      labelText: 'Collection',
      errorText: error ? 'Invalid' : null,
      onChanged: (_) {},
      enabled: !disabled,
    ),
  ),
  _Part(
    'InputGroup',
    {WidgetState.error, WidgetState.disabled},
    (disabled, error) => ApplianceInputGroup(
      labelText: 'Collection',
      errorText: error ? 'Invalid' : null,
      onChanged: (_) {},
      enabled: !disabled,
    ),
  ),
  _Part(
    'OtpField',
    {WidgetState.error, WidgetState.disabled},
    (disabled, error) => ApplianceOtpField(
      length: 4,
      onChanged: (_) {},
      semanticLabel: 'Sample',
      isError: error,
      enabled: !disabled,
    ),
  ),
  _Part(
    'TextFormField',
    {WidgetState.error, WidgetState.disabled},
    (disabled, error) => ApplianceTextFormField(
      validator: error ? (_) => 'Invalid' : null,
      onChanged: disabled ? null : (_) {},
      autovalidateMode: AutovalidateMode.always,
      labelText: 'Collection',
      enabled: !disabled,
    ),
  ),
  _Part(
    'ListTile',
    {WidgetState.disabled},
    (disabled, error) => ApplianceListTile(
      title: const Text('Shelf'),
      onTap: () {},
      enabled: !disabled,
      semanticLabel: 'Sample',
    ),
  ),
  _Part(
    'Combobox',
    {WidgetState.error, WidgetState.disabled},
    (disabled, error) => ApplianceCombobox<int>(
      options: [1, 2],
      onSelected: (_) {},
      displayStringForOption: (v) => 'Shelf $v',
      labelText: 'Collection',
      errorText: error ? 'Invalid' : null,
      enabled: !disabled,
    ),
  ),
  _Part(
    'TagInput',
    {WidgetState.error, WidgetState.disabled},
    (disabled, error) => ApplianceTagInput<int>(
      values: <int>[],
      onChanged: disabled ? null : (_) {},
      options: [1, 2],
      displayStringForOption: (v) => 'Shelf $v',
      labelText: 'Collection',
      errorText: error ? 'Invalid' : null,
    ),
  ),
  _Part(
    'Chip',
    {WidgetState.disabled},
    (disabled, error) => ApplianceChip(
      const Text('Shelf'),
      selected: false,
      onSelected: disabled ? null : (_) {},
    ),
  ),
  _Part(
    'Chip.selected',
    {WidgetState.disabled},
    (disabled, error) => ApplianceChip(
      const Text('Shelf'),
      selected: true,
      onSelected: disabled ? null : (_) {},
    ),
  ),
  _Part(
    'DropZone',
    {WidgetState.disabled},
    (disabled, error) => ApplianceDropZone(
      label: const Text('Shelf'),
      onPressed: disabled ? null : () {},
    ),
  ),
  _Part(
    'Select',
    {WidgetState.error, WidgetState.disabled},
    (disabled, error) => ApplianceSelect<int>(
      items: [
        const ApplianceSelectItem<int>(value: 1, label: Text('Shelf')),
        const ApplianceSelectItem<int>(value: 2, label: Text('Desk')),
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
    (disabled, error) => ApplianceSlider(
      value: .5,
      onChanged: disabled ? null : (_) {},
      semanticLabel: 'Sample',
    ),
  ),
  _Part(
    'RangeSlider',
    {WidgetState.disabled},
    (disabled, error) => ApplianceRangeSlider(
      values: const RawRangeValues(.25, .75),
      onChanged: disabled ? null : (_) {},
    ),
  ),
  _Part(
    'TextField',
    {WidgetState.error, WidgetState.disabled},
    (disabled, error) => ApplianceTextField(
      labelText: 'Collection',
      errorText: error ? 'Invalid' : null,
      onChanged: (_) {},
      enabled: !disabled,
    ),
  ),
  _Part(
    'TextField.multiline',
    {WidgetState.error, WidgetState.disabled},
    (disabled, error) => ApplianceTextField(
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
    (disabled, error) => AppliancePagination(
      page: 1,
      pageCount: 3,
      onChanged: disabled ? null : (_) {},
      semanticLabel: 'Sample',
    ),
  ),
  _Part(
    'Calendar.day',
    {WidgetState.disabled},
    (disabled, error) => ApplianceCalendar(
      controller: _forThisTest(
        RawCalendarController(
          firstDate: DateTime(2026, 6),
          lastDate: DateTime(2026, 6, 30),
          initialMonth: DateTime(2026, 6),
          currentDate: DateTime(2026, 6, 8),
          selectable: (v) => !disabled || v.day != 17,
        ),
      ),
    ),
  ),
  _Part(
    'RadioGroup.item',
    {WidgetState.disabled},
    (disabled, error) => ApplianceRadioGroup<int>(
      options: const [1, 2],
      value: 2,
      labelOf: (v) => v == 1 ? 'Probe row' : 'Other',
      isEnabled: (v) => !disabled || v != 1,
      onChanged: (_) {},
    ),
  ),
  _Part(
    'ToggleGroup.item',
    {WidgetState.disabled},
    (disabled, error) => ApplianceToggleGroup<int>(
      options: [
        ApplianceToggleOption<int>(
          value: 1,
          label: const Text('Probe row'),
          enabled: !disabled,
        ),
        const ApplianceToggleOption<int>(value: 2, label: Text('Other')),
      ],
      selected: const {2},
      onSelectionChanged: (_) {},
    ),
  ),
];

Future<Uint8List> _draw(
  WidgetTester tester,
  ApplianceThemeData base,
  RawStyle? style,
  Widget child,
) async {
  final shot = GlobalKey();
  await tester.pumpWidget(
    ApplianceApp(
      home: _host(
        base.brightness == Brightness.dark,
        style,
        Align(
          alignment: Alignment.topLeft,
          child: RepaintBoundary(
            key: shot,
            child: SizedBox(width: 390, child: child),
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

/// [made], disposed of when the test is over.
T _forThisTest<T extends ChangeNotifier>(T made) {
  addTearDown(made.dispose);
  return made;
}

void main() {
  const grey = Color(0xff808080);
  const blue = Color(0xff0066ef);
  testWidgets('disabled checkbox widens its published rim', (tester) async {
    const side = RawStyle(
      side: WidgetStatePropertyAll(BorderSide(color: grey, width: 2)),
    );
    for (final base in [
      ApplianceThemeData.light(),
      ApplianceThemeData.dark(),
    ]) {
      final night = base.brightness == Brightness.dark;
      for (final checked in [false, true]) {
        final part = ApplianceCheckbox(
          value: checked,
          onChanged: null,
          semanticLabel: 'Shelf',
        );
        final alpha = checked
            ? .28 * (night ? .4 : .24)
            : .4 * (night ? .5 : .26);
        final expected = base.colors.shade.withValues(alpha: alpha).toARGB32();
        for (final style in <RawStyle?>[null, side]) {
          await _draw(tester, base, style, part);
          final target = find
              .descendant(
                of: find.byType(ApplianceSurface),
                matching: find.byWidgetPredicate(
                  (widget) => widget is CustomPaint && widget.painter != null,
                ),
              )
              .first;
          final canvas = TestRecordingCanvas();
          tester
              .widget<CustomPaint>(target)
              .painter!
              .paint(canvas, tester.getSize(target));
          final widths = [
            for (final call in canvas.invocations)
              if (call.invocation.memberName == #drawRRect)
                for (final p
                    in call.invocation.positionalArguments.whereType<Paint>())
                  if (p.style == PaintingStyle.stroke &&
                      p.color.toARGB32() == expected)
                    p.strokeWidth,
          ];
          expect(
            widths,
            [style == null ? 1.0 : 2.0],
            reason:
                'checked=$checked, night=$night, ink=0x${expected.toRadixString(16)}',
          );
        }
      }
    }
  });
  for (final state in [WidgetState.error, WidgetState.disabled]) {
    testWidgets(
      'a plain edge keeps the signal and an answering edge wins over a plain side in ${state.name}',
      (tester) async {
        final base = ApplianceThemeData.light();
        final part = ApplianceTextField(
          enabled: state != WidgetState.disabled,
          errorText: state == WidgetState.error ? 'Missing' : null,
        );
        final ink = state == WidgetState.error
            ? base.colors.danger
            : base.colors.shade.withValues(alpha: 0.5 * 0.24);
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
        for (final base in [
          ApplianceThemeData.light(),
          ApplianceThemeData.dark(),
        ]) {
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
          if (state == WidgetState.error) {
            final native = await _draw(
              tester,
              base,
              side(2, base.colors.danger),
              child,
            );
            expect(
              listEquals(plain, native),
              isTrue,
              reason: 'error uses the danger colour',
            );
          }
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
