import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:clay_ui/clay_ui.dart';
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

class _Row {
  const _Row(
    this.name,
    this.build, {
    this.tap = '',
    this.label = 'Probe row',
    this.day = false,
  });
  final String name, tap, label;
  final bool day;
  final Widget Function(bool disabled) build;
}

Widget _host(bool night, RawStyle? s, Widget child) {
  final base = night ? ClayThemeData.dark() : ClayThemeData.light();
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
          checkboxStyle: (base.checkboxStyle ?? const RawStyle()).merge(s),
          radioStyle: (base.radioStyle ?? const RawStyle()).merge(s),
          switchStyle: (base.switchStyle ?? const RawStyle()).merge(s),
          segmentedButtonStyle: (base.segmentedButtonStyle ?? const RawStyle())
              .merge(s),
          chipStyle: (base.chipStyle ?? const RawStyle()).merge(s),
          listTileStyle: (base.listTileStyle ?? const RawStyle()).merge(s),
          groupStyle: (base.groupStyle ?? const RawStyle()).merge(s),
          cardStyle: (base.cardStyle ?? const RawStyle()).merge(s),
          sectionHeaderStyle: (base.sectionHeaderStyle ?? const RawStyle())
              .merge(s),
          tabBarStyle: (base.tabBarStyle ?? const RawStyle()).merge(s),
          topBarStyle: (base.topBarStyle ?? const RawStyle()).merge(s),
          navigationBarStyle: (base.navigationBarStyle ?? const RawStyle())
              .merge(s),
          navigationRailStyle: (base.navigationRailStyle ?? const RawStyle())
              .merge(s),
          sidebarStyle: (base.sidebarStyle ?? const RawStyle()).merge(s),
          dialogStyle: (base.dialogStyle ?? const RawStyle()).merge(s),
          sheetStyle: (base.sheetStyle ?? const RawStyle()).merge(s),
          menuStyle: (base.menuStyle ?? const RawStyle()).merge(s),
          toastStyle: (base.toastStyle ?? const RawStyle()).merge(s),
          progressStyle: (base.progressStyle ?? const RawStyle()).merge(s),
          buttonGroupStyle: (base.buttonGroupStyle ?? const RawStyle()).merge(
            s,
          ),
          toggleGroupStyle: (base.toggleGroupStyle ?? const RawStyle()).merge(
            s,
          ),
          splitButtonStyle: (base.splitButtonStyle ?? const RawStyle()).merge(
            s,
          ),
          linkStyle: (base.linkStyle ?? const RawStyle()).merge(s),
          kbdStyle: (base.kbdStyle ?? const RawStyle()).merge(s),
          searchFieldStyle: (base.searchFieldStyle ?? const RawStyle()).merge(
            s,
          ),
          inputGroupStyle: (base.inputGroupStyle ?? const RawStyle()).merge(s),
          otpFieldStyle: (base.otpFieldStyle ?? const RawStyle()).merge(s),
          numberFieldStyle: (base.numberFieldStyle ?? const RawStyle()).merge(
            s,
          ),
          comboboxStyle: (base.comboboxStyle ?? const RawStyle()).merge(s),
          tagInputStyle: (base.tagInputStyle ?? const RawStyle()).merge(s),
          sliderStyle: (base.sliderStyle ?? const RawStyle()).merge(s),
          ratingStyle: (base.ratingStyle ?? const RawStyle()).merge(s),
          fileDropStyle: (base.fileDropStyle ?? const RawStyle()).merge(s),
          calendarStyle: (base.calendarStyle ?? const RawStyle()).merge(s),
          timeFieldStyle: (base.timeFieldStyle ?? const RawStyle()).merge(s),
          breadcrumbStyle: (base.breadcrumbStyle ?? const RawStyle()).merge(s),
          paginationStyle: (base.paginationStyle ?? const RawStyle()).merge(s),
          stepProgressStyle: (base.stepProgressStyle ?? const RawStyle()).merge(
            s,
          ),
          pageDotsStyle: (base.pageDotsStyle ?? const RawStyle()).merge(s),
          menuBarStyle: (base.menuBarStyle ?? const RawStyle()).merge(s),
          commandPaletteStyle: (base.commandPaletteStyle ?? const RawStyle())
              .merge(s),
          popoverStyle: (base.popoverStyle ?? const RawStyle()).merge(s),
          tooltipStyle: (base.tooltipStyle ?? const RawStyle()).merge(s),
          dataTableStyle: (base.dataTableStyle ?? const RawStyle()).merge(s),
          scrollAreaStyle: (base.scrollAreaStyle ?? const RawStyle()).merge(s),
          splitViewStyle: (base.splitViewStyle ?? const RawStyle()).merge(s),
          treeStyle: (base.treeStyle ?? const RawStyle()).merge(s),
          iconTileStyle: (base.iconTileStyle ?? const RawStyle()).merge(s),
          disclosureStyle: (base.disclosureStyle ?? const RawStyle()).merge(s),
          tableStyle: (base.tableStyle ?? const RawStyle()).merge(s),
          timelineStyle: (base.timelineStyle ?? const RawStyle()).merge(s),
          avatarStyle: (base.avatarStyle ?? const RawStyle()).merge(s),
          badgeStyle: (base.badgeStyle ?? const RawStyle()).merge(s),
          tagStyle: (base.tagStyle ?? const RawStyle()).merge(s),
          meterStyle: (base.meterStyle ?? const RawStyle()).merge(s),
          bannerStyle: (base.bannerStyle ?? const RawStyle()).merge(s),
          stateViewStyle: (base.stateViewStyle ?? const RawStyle()).merge(s),
          lineChartStyle: (base.lineChartStyle ?? const RawStyle()).merge(s),
          areaChartStyle: (base.areaChartStyle ?? const RawStyle()).merge(s),
          barChartStyle: (base.barChartStyle ?? const RawStyle()).merge(s),
          pieChartStyle: (base.pieChartStyle ?? const RawStyle()).merge(s),
          sparklineStyle: (base.sparklineStyle ?? const RawStyle()).merge(s),
          datePickerStyle: (base.datePickerStyle ?? const RawStyle()).merge(s),
          dateRangePickerStyle: (base.dateRangePickerStyle ?? const RawStyle())
              .merge(s),
          wheelPickerStyle: (base.wheelPickerStyle ?? const RawStyle()).merge(
            s,
          ),
          timePickerStyle: (base.timePickerStyle ?? const RawStyle()).merge(s),
          colorPickerStyle: (base.colorPickerStyle ?? const RawStyle()).merge(
            s,
          ),
          carouselStyle: (base.carouselStyle ?? const RawStyle()).merge(s),
          reorderableListStyle: (base.reorderableListStyle ?? const RawStyle())
              .merge(s),
          swipeRowStyle: (base.swipeRowStyle ?? const RawStyle()).merge(s),
          pullToRefreshStyle: (base.pullToRefreshStyle ?? const RawStyle())
              .merge(s),
          descriptionListStyle: (base.descriptionListStyle ?? const RawStyle())
              .merge(s),
          avatarGroupStyle: (base.avatarGroupStyle ?? const RawStyle()).merge(
            s,
          ),
          mediaStyle: (base.mediaStyle ?? const RawStyle()).merge(s),
          skeletonStyle: (base.skeletonStyle ?? const RawStyle()).merge(s),
          formFieldStyle: (base.formFieldStyle ?? const RawStyle()).merge(s),
          spinnerStyle: (base.spinnerStyle ?? const RawStyle()).merge(s),
          grooveStyle: (base.grooveStyle ?? const RawStyle()).merge(s),
          scaffoldStyle: (base.scaffoldStyle ?? const RawStyle()).merge(s),
          contextMenuStyle: (base.contextMenuStyle ?? const RawStyle()).merge(
            s,
          ),
          fieldLabelStyle: (base.fieldLabelStyle ?? const RawStyle()).merge(s),
          fieldMessageStyle: (base.fieldMessageStyle ?? const RawStyle()).merge(
            s,
          ),
        );
  return ClayTheme(
    data: theme,
    child: ColoredBox(color: base.colors.background, child: child),
  );
}

Widget _app(bool night, RawStyle? style, Widget child) => _host(
  night,
  style,
  Builder(
    builder: (context) {
      final t = ClayTheme.of(context);
      return ClayApp(
        theme: t,
        darkTheme: t,
        brightness: night ? Brightness.dark : Brightness.light,
        home: child,
      );
    },
  ),
);

final _parts = <_Part>[
  _Part(
    'ToggleGroup',
    {WidgetState.disabled},
    (disabled, error) => ClayToggleGroup<int>(
      toggles: [
        const ClayToggle<int>(value: 1, label: Text('Shelf')),
        const ClayToggle<int>(value: 2, label: Text('Desk')),
      ],
      selected: {1},
      onSelectionChanged: disabled ? null : (_) {},
      semanticLabel: 'Sample',
    ),
  ),
  _Part(
    'SplitButton',
    {WidgetState.disabled},
    (disabled, error) => ClaySplitButton(
      label: const Text('Shelf'),
      onPressed: disabled ? null : () {},
      actions: [
        RawSplitAction(label: 'More', onPressed: () {}),
        RawSplitAction(label: 'More', onPressed: () {}),
      ],
    ),
  ),
  _Part(
    'SplitButton.filled',
    {WidgetState.disabled},
    (disabled, error) => ClaySplitButton.filled(
      label: const Text('Shelf'),
      onPressed: disabled ? null : () {},
      actions: [
        RawSplitAction(label: 'More', onPressed: () {}),
        RawSplitAction(label: 'More', onPressed: () {}),
      ],
    ),
  ),
  _Part(
    'Link',
    {WidgetState.disabled},
    (disabled, error) =>
        ClayLink(const Text('Shelf'), onPressed: disabled ? null : () {}),
  ),
  _Part(
    'Button',
    {WidgetState.disabled},
    (disabled, error) => ClayButton(
      onPressed: disabled ? null : () {},
      child: const Text('Shelf'),
    ),
  ),
  _Part(
    'Button.destructive',
    {WidgetState.disabled},
    (disabled, error) => ClayButton(
      isDestructiveAction: true,
      onPressed: disabled ? null : () {},
      child: const Text('Shelf'),
    ),
  ),
  _Part(
    'Button.filled',
    {WidgetState.disabled},
    (disabled, error) => ClayButton.filled(
      onPressed: disabled ? null : () {},
      child: const Text('Shelf'),
    ),
  ),
  _Part(
    'IconButton',
    {WidgetState.disabled},
    (disabled, error) => ClayIconButton(
      onPressed: disabled ? null : () {},
      icon: const Icon(IconData(0x2b), size: 16),
      tooltip: 'Options',
    ),
  ),
  _Part(
    'IconButton.filled',
    {WidgetState.disabled},
    (disabled, error) => ClayIconButton.filled(
      onPressed: disabled ? null : () {},
      icon: const Icon(IconData(0x2b), size: 16),
      tooltip: 'Options',
    ),
  ),
  _Part(
    'Checkbox',
    {WidgetState.disabled, WidgetState.error},
    (disabled, error) => ClayCheckbox(
      value: false,
      onChanged: disabled ? null : (_) {},
      isError: error,
      semanticLabel: 'Sample',
    ),
  ),
  _Part(
    'Checkbox.checked',
    {WidgetState.disabled, WidgetState.error},
    (disabled, error) => ClayCheckbox(
      value: true,
      onChanged: disabled ? null : (_) {},
      isError: error,
      semanticLabel: 'Sample',
    ),
  ),
  _Part(
    'Radio',
    {WidgetState.disabled},
    (disabled, error) => RadioGroup<int>(
      groupValue: 0,
      onChanged: (_) {},
      child: ClayRadio<int>(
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
      child: ClayRadio<int>(
        value: 1,
        onChanged: (_) {},
        enabled: !disabled,
        semanticLabel: 'Sample',
      ),
    ),
  ),
  _Part(
    'RadioGroup',
    {WidgetState.disabled},
    (disabled, error) => ClayRadioGroup<int>(
      options: [1, 2],
      groupValue: 0,
      labelOf: (v) => 'Shelf $v',
      onChanged: disabled ? null : (_) {},
      semanticLabel: 'Sample',
    ),
  ),
  _Part(
    'Switch',
    {WidgetState.disabled},
    (disabled, error) => ClaySwitch(
      value: false,
      onChanged: disabled ? null : (_) {},
      semanticLabel: 'Sample',
    ),
  ),
  _Part(
    'Switch.checked',
    {WidgetState.disabled},
    (disabled, error) => ClaySwitch(
      value: true,
      onChanged: disabled ? null : (_) {},
      semanticLabel: 'Sample',
    ),
  ),
  _Part(
    'SegmentedButton',
    {WidgetState.disabled},
    (disabled, error) => ClaySegmentedButton<int>(
      segments: [
        const ClaySegment<int>(value: 1, label: Text('Shelf')),
        const ClaySegment<int>(value: 2, label: Text('Desk')),
      ],
      selected: 1,
      onChanged: disabled ? null : (_) {},
      semanticLabel: 'Sample',
    ),
  ),
  _Part(
    'Chip',
    {WidgetState.disabled},
    (disabled, error) => ClayChip(
      label: const Text('Shelf'),
      selected: false,
      onSelected: disabled ? null : (_) {},
      onPressed: disabled ? null : () {},
    ),
  ),
  _Part(
    'Chip.selected',
    {WidgetState.disabled},
    (disabled, error) => ClayChip(
      label: const Text('Shelf'),
      selected: true,
      onSelected: disabled ? null : (_) {},
      onPressed: disabled ? null : () {},
    ),
  ),
  _Part(
    'TextArea',
    {WidgetState.disabled, WidgetState.error},
    (disabled, error) => ClayTextArea(
      labelText: 'Collection',
      errorText: error ? 'Invalid' : null,
      onChanged: (_) {},
      enabled: !disabled,
    ),
  ),
  _Part(
    'SearchField',
    {WidgetState.disabled},
    (disabled, error) => ClaySearchField(
      onChanged: (_) {},
      enabled: !disabled,
      semanticLabel: 'Sample',
    ),
  ),
  _Part(
    'PasswordField',
    {WidgetState.disabled, WidgetState.error},
    (disabled, error) => ClayPasswordField(
      labelText: 'Collection',
      errorText: error ? 'Invalid' : null,
      onChanged: (_) {},
      enabled: !disabled,
    ),
  ),
  _Part(
    'InputGroup',
    {WidgetState.disabled, WidgetState.error},
    (disabled, error) => ClayInputGroup(
      labelText: 'Collection',
      errorText: error ? 'Invalid' : null,
      onChanged: (_) {},
      enabled: !disabled,
    ),
  ),
  _Part(
    'OtpField',
    {WidgetState.disabled, WidgetState.error},
    (disabled, error) => ClayOtpField(
      length: 4,
      onChanged: (_) {},
      enabled: !disabled,
      isError: error,
      semanticLabel: 'Sample',
    ),
  ),
  _Part(
    'NumberField',
    {WidgetState.disabled},
    (disabled, error) => ClayNumberField(
      value: .5,
      onChanged: disabled ? null : (_) {},
      semanticLabel: 'Sample',
    ),
  ),
  _Part(
    'Combobox',
    {WidgetState.disabled, WidgetState.error},
    (disabled, error) => ClayCombobox<int>(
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
    {WidgetState.disabled, WidgetState.error},
    (disabled, error) => ClayTagInput<int>(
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
    'ListTile',
    {WidgetState.disabled},
    (disabled, error) => ClayListTile(
      title: const Text('Shelf'),
      onTap: () {},
      enabled: !disabled,
      semanticLabel: 'Sample',
    ),
  ),
  _Part(
    'Calendar',
    {WidgetState.disabled},
    (disabled, error) => ClayCalendar(
      firstDate: DateTime(2026, 1, 1),
      lastDate: DateTime(2026, 12, 31),
      onDateChanged: disabled ? null : (_) {},
    ),
  ),
  _Part(
    'Calendar.range',
    {WidgetState.disabled},
    (disabled, error) => ClayCalendar.range(
      firstDate: DateTime(2026, 1, 1),
      lastDate: DateTime(2026, 12, 31),
      onRangeChanged: disabled ? null : (_) {},
    ),
  ),
  _Part(
    'DatePicker',
    {WidgetState.disabled, WidgetState.error},
    (disabled, error) => ClayDatePicker(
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
    {WidgetState.disabled, WidgetState.error},
    (disabled, error) => ClayDateRangePicker(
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
    (disabled, error) => ClayWheelPicker<int>(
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
    (disabled, error) => ClayTimePicker(
      value: const RawTimeOfDay(hour: 9, minute: 30),
      onChanged: disabled ? null : (_) {},
      semanticLabel: 'Sample',
    ),
  ),
  _Part(
    'TimeField',
    {WidgetState.disabled, WidgetState.error},
    (disabled, error) => ClayTimeField(
      value: const RawTimeOfDay(hour: 9, minute: 30),
      onChanged: disabled ? null : (_) {},
      labelText: 'Collection',
      errorText: error ? 'Invalid' : null,
    ),
  ),
  _Part(
    'ColorPicker',
    {WidgetState.disabled},
    (disabled, error) => ClayColorPicker(
      value: const Color(0xff769683),
      onChanged: disabled ? null : (_) {},
    ),
  ),
  _Part(
    'Select',
    {WidgetState.disabled, WidgetState.error},
    (disabled, error) => ClaySelect<int>(
      items: [
        const ClaySelectItem<int>(value: 1, label: Text('Shelf')),
        const ClaySelectItem<int>(value: 2, label: Text('Desk')),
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
    (disabled, error) => ClaySlider(
      value: .5,
      onChanged: disabled ? null : (_) {},
      semanticLabel: 'Sample',
    ),
  ),
  _Part(
    'RangeSlider',
    {WidgetState.disabled},
    (disabled, error) => ClayRangeSlider(
      values: const RawRangeValues(.25, .75),
      onChanged: disabled ? null : (_) {},
    ),
  ),
  _Part(
    'Rating',
    {WidgetState.disabled},
    (disabled, error) => ClayRating(
      value: .5,
      onChanged: disabled ? null : (_) {},
      semanticLabel: 'Sample',
    ),
  ),
  _Part(
    'FileDrop',
    {WidgetState.disabled},
    (disabled, error) => ClayFileDrop(
      onChoose: disabled ? null : () {},
      onRemove: disabled ? null : (_) {},
      labelText: 'Collection',
    ),
  ),
  _Part(
    'TextField',
    {WidgetState.disabled, WidgetState.error},
    (disabled, error) => ClayTextField(
      labelText: 'Collection',
      errorText: error ? 'Invalid' : null,
      onChanged: (_) {},
      enabled: !disabled,
    ),
  ),
  _Part(
    'Pagination',
    {WidgetState.disabled},
    (disabled, error) => ClayPagination(
      page: 1,
      pageCount: 3,
      onPageChanged: disabled ? null : (_) {},
    ),
  ),
];
final _rows = <_Row>[
  _Row(
    'RadioGroup.item',
    (disabled) => ClayRadioGroup<int>(
      options: const [1, 2],
      groupValue: 2,
      labelOf: (v) => v == 1 ? 'Probe row' : 'Other',
      isEnabled: (v) => !disabled || v != 1,
      onChanged: (_) {},
    ),
    tap: '',
    label: 'Probe row',
    day: false,
  ),
  _Row(
    'ToggleGroup.item',
    (disabled) => ClayToggleGroup<int>(
      toggles: [
        ClayToggle<int>(
          value: 1,
          label: const Text('Probe row'),
          enabled: !disabled,
        ),
        const ClayToggle<int>(value: 2, label: Text('Other')),
      ],
      selected: const {2},
      onSelectionChanged: (_) {},
    ),
    tap: '',
    label: 'Probe row',
    day: false,
  ),
  _Row(
    'ActionSheet.item',
    (disabled) => Builder(
      builder: (context) => GestureDetector(
        onTap: () => showClayActionSheet<int>(
          context: context,
          actions: [
            ClaySheetAction(
              value: 1,
              label: const Text('Probe row'),
              enabled: !disabled,
            ),
            const ClaySheetAction(value: 2, label: Text('Other')),
          ],
        ),
        child: const Text('Open'),
      ),
    ),
    tap: 'Open',
    label: 'Probe row',
    day: false,
  ),
  _Row(
    'Calendar.day',
    (disabled) => ClayCalendar(
      firstDate: DateTime(2026, 6),
      lastDate: DateTime(2026, 6, 30),
      currentDate: DateTime(2026, 6, 8),
      onDateChanged: (_) {},
      selectableDayPredicate: (v) => !disabled || v.day != 17,
    ),
    tap: '',
    label: '17',
    day: true,
  ),
  _Row(
    'ButtonGroup.item',
    (disabled) => ClayButtonGroup(
      items: [
        ClayButtonGroupItem(
          label: const Text('Probe row'),
          onPressed: disabled ? null : () {},
        ),
        ClayButtonGroupItem(label: const Text('Other'), onPressed: () {}),
      ],
    ),
    tap: '',
  ),
  _Row(
    'Dialog.action',
    (disabled) => ClayDialog(
      title: const Text('Actions'),
      actions: [
        ClayDialogAction(
          label: const Text('Probe row'),
          onPressed: disabled ? null : () {},
        ),
        ClayDialogAction(label: const Text('Other'), onPressed: () {}),
      ],
    ),
    tap: '',
  ),
];
Future<Uint8List> _capture(
  WidgetTester t,
  bool night,
  RawStyle style,
  Widget child, {
  _Row? row,
}) async {
  final key = GlobalKey();
  final content = Align(
    alignment: Alignment.topLeft,
    child: SizedBox(width: 390, child: child),
  );
  final page = row == null
      ? MaterialApp(home: _host(night, style, content))
      : _app(night, style, content);
  await t.pumpWidget(RepaintBoundary(key: key, child: page));
  await t.pump(const Duration(milliseconds: 700));
  Rect? region;
  if (row != null) {
    if (row.tap.isNotEmpty) {
      if (row.tap == 'editor') {
        await t.tap(find.byType(EditableText).first);
        await t.enterText(find.byType(EditableText).first, 'Pro');
      } else {
        await t.tap(
          find.byWidgetPredicate((w) {
            final v = w is Text
                ? w.data ?? w.textSpan?.toPlainText()
                : (w is RichText ? w.text.toPlainText() : null);
            return v?.toLowerCase() == row.tap.toLowerCase();
          }).first,
        );
      }
      await t.pumpAndSettle();
    }
    final matches = find.byWidgetPredicate((w) {
      final value = w is Text
          ? w.data ?? w.textSpan?.toPlainText()
          : (w is RichText ? w.text.toPlainText() : null);
      return value?.toLowerCase() == row.label.toLowerCase();
    });
    expect(matches, findsWidgets, reason: 'Missing row: ${row.label}');
    final target = matches.first;
    expect(target, findsOneWidget, reason: row.name);
    final element = target.evaluate().single;
    final label = t.getRect(target);
    RenderBox? chosen;
    element.visitAncestorElements((e) {
      final ro = e.renderObject;
      if (ro is RenderBox &&
          ro.hasSize &&
          ro.size.height >= (row.day ? 23 : 28) &&
          ro.size.height <= (row.day ? 66 : 90) &&
          ro.size.width >= label.width + 2 &&
          (!row.day || ro.size.width <= 74)) {
        chosen ??= ro;
        if (e.widget is Semantics) {
          chosen = ro;
          return false;
        }
      }
      return true;
    });
    final box = chosen ?? element.renderObject! as RenderBox;
    final pos = box.localToGlobal(Offset.zero);
    final rect = pos & box.size;
    // Only the row that owns the state. Neighbouring controls and popup frames lie outside the sample.
    region = Rect.fromLTRB(
      rect.left.ceilToDouble(),
      rect.top.ceilToDouble(),
      rect.right.floorToDouble(),
      rect.bottom.floorToDouble(),
    );
  }
  final root = t.renderObject<RenderRepaintBoundary>(find.byKey(key));
  final clip = region ?? (Offset.zero & Size(400, root.size.height));
  final bytes = await t.runAsync(() async {
    final image = await (root.debugLayer! as OffsetLayer).toImage(clip);
    try {
      final data = (await image.toByteData(
        format: ui.ImageByteFormat.rawRgba,
      ))!;
      return data.buffer.asUint8List();
    } finally {
      image.dispose();
    }
  });
  await t.pumpWidget(const SizedBox.shrink());
  await t.pumpAndSettle();
  return bytes!;
}

Future<void> _check(
  WidgetTester t,
  WidgetState state,
  Widget child, {
  _Row? row,
}) async {
  const grey = Color(0xff808080), other = Color(0xffc23ce5);
  RawStyle side(double width, Color ordinary, {bool answering = false}) =>
      RawStyle(
        side: WidgetStateProperty.resolveWith(
          (states) => BorderSide(
            width: width,
            color: answering && states.contains(state) ? other : ordinary,
          ),
        ),
      );
  for (final night in [false, true]) {
    final plain = await _capture(t, night, side(2, grey), child, row: row);
    final answered = await _capture(
      t,
      night,
      side(2, grey, answering: true),
      child,
      row: row,
    );
    expect(
      listEquals(plain, answered),
      isFalse,
      reason: 'A state-specific colour reaches the outline.',
    );
    final otherPlain = await _capture(
      t,
      night,
      side(2, other),
      child,
      row: row,
    );
    expect(otherPlain.length, plain.length);
    var changed = 0, fadedPixels = 0;
    for (var i = 0; i < plain.length; i += 4) {
      // Only compare the pixels belonging to the stateful outline. Adjacent enabled actions can take the app ink.
      var onOutline = false, moved = false, faded = false;
      for (var channel = 0; channel < 4; channel++) {
        onOutline |= plain[i + channel] != answered[i + channel];
        moved |= plain[i + channel] != otherPlain[i + channel];
        faded |= otherPlain[i + channel] != answered[i + channel];
      }
      if (onOutline && moved) {
        changed++;
        if (faded) fadedPixels++;
      }
    }
    if (state == WidgetState.error) {
      expect(changed, 0, reason: 'The error rim keeps its signal colour.');
    } else {
      expect(
        fadedPixels,
        greaterThan(0),
        reason: 'The disabled rim fades the app colour while an explicit state answer prints its chosen colour.',
      );
    }
    final wider = await _capture(t, night, side(4, grey), child, row: row);
    expect(
      listEquals(plain, wider),
      isFalse,
      reason: 'The outline takes the app width.',
    );
  }
}

void main() {
  testWidgets('a disabled filled split action fades against the page', (
    t,
  ) async {
    final action = _parts.firstWhere(
      (part) => part.name == 'SplitButton.filled',
    );
    const grey = Color(0xff808080), cyan = Color(0xff00a5fc);
    RawStyle side(Color ordinary, {Color? disabled}) => RawStyle(
      side: WidgetStateProperty.resolveWith(
        (states) => BorderSide(
          width: 2,
          color: states.contains(WidgetState.disabled)
              ? disabled ?? ordinary
              : ordinary,
        ),
      ),
    );
    Color pixel(Uint8List bytes, int i) =>
        Color.fromARGB(bytes[i + 3], bytes[i], bytes[i + 1], bytes[i + 2]);
    Color rim(Uint8List sample, Uint8List first, Uint8List second) {
      final bins = <Color, int>{};
      var peak = 0;
      for (var i = 0; i < sample.length; i += 4) {
        var difference = 0;
        for (var ch = 0; ch < 3; ch++) {
          final delta = (first[i + ch] - second[i + ch]).abs();
          if (delta > difference) difference = delta;
        }
        if (difference > peak) {
          peak = difference;
          bins.clear();
        }
        if (difference > 0 && difference == peak) {
          final ink = pixel(sample, i);
          bins[ink] = (bins[ink] ?? 0) + 1;
        }
      }
      expect(bins, isNotEmpty);
      return bins.entries.reduce((a, b) => a.value >= b.value ? a : b).key;
    }

    for (final night in [false, true]) {
      final off = action.build(true, false), on = action.build(false, false);
      final faint = await _capture(t, night, side(grey), off);
      final white = await _capture(
        t,
        night,
        side(grey, disabled: const Color(0xffffffff)),
        off,
      );
      final blue = await _capture(t, night, side(grey, disabled: cyan), off);
      final active = await _capture(t, night, side(grey), on);
      final activeBlue = await _capture(t, night, side(cyan), on);
      final paper = pixel(active, (400 - 1) * 4);
      expect(
        RawPalette.contrastRatio(rim(faint, white, blue), paper),
        lessThan(
          RawPalette.contrastRatio(rim(active, active, activeBlue), paper),
        ),
        reason: 'The filled slab must not make the disabled rim stronger than the enabled one.',
      );
    }
  });

  for (final night in [false, true]) {
    testWidgets(
      'disabled checkbox has lower contrast than its enabled neighbour (${night ? "night" : "day"})',
      (t) async {
        const grey = Color(0xff808080);
        const style = RawStyle(
          side: WidgetStatePropertyAll(BorderSide(color: grey, width: 2)),
        );
        final checkbox = _parts.firstWhere((p) => p.name == 'Checkbox');
        final enabled = await _capture(
          t,
          night,
          style,
          checkbox.build(false, false),
        );
        final disabled = await _capture(
          t,
          night,
          style,
          checkbox.build(true, false),
        );
        final answering = await _capture(
          t,
          night,
          RawStyle(
            side: WidgetStateProperty.resolveWith(
              (states) => BorderSide(
                width: 2,
                color: states.contains(WidgetState.disabled)
                    ? const Color(0xff00a5fc)
                    : grey,
              ),
            ),
          ),
          checkbox.build(true, false),
        );
        Color pixel(Uint8List bytes, int i) =>
            Color.fromARGB(bytes[i + 3], bytes[i], bytes[i + 1], bytes[i + 2]);
        final paper = pixel(enabled, (400 - 1) * 4);
        final samples = <Color, int>{};
        for (var i = 0; i < enabled.length; i += 4) {
          if (pixel(enabled, i) != grey ||
              pixel(disabled, i) == pixel(answering, i)) {
            continue;
          }
          final shade = pixel(disabled, i);
          samples[shade] = (samples[shade] ?? 0) + 1;
        }
        expect(
          samples,
          isNotEmpty,
          reason:
              'The enabled and disabled checkboxes both expose the app rim.',
        );
        final shade = samples.entries
            .reduce((a, b) => a.value >= b.value ? a : b)
            .key;
        expect(
          RawPalette.contrastRatio(shade, paper),
          lessThan(RawPalette.contrastRatio(grey, paper)),
          reason:
              'The disabled rim ${shade.toARGB32().toRadixString(16)} must be quieter than the enabled grey rim.',
        );
      },
    );
  }

  for (final state in [WidgetState.error, WidgetState.disabled]) {
    testWidgets('state-specific edge colour in ${state.name}', (t) async {
      final part = _parts.firstWhere(
        (p) => p.name == 'TextField' && p.states.contains(state),
        orElse: () => _parts.firstWhere((p) => p.states.contains(state)),
      );
      final child = part.build(
        state == WidgetState.disabled,
        state == WidgetState.error,
      );
      const grey = Color(0xff808080), blue = Color(0xff0759e6);
      for (final night in [false, true]) {
        for (final withSide in [false, true]) {
          RawStyle style(Color value, {bool answering = false}) => RawStyle(
            side: withSide
                ? const WidgetStatePropertyAll(
                    BorderSide(color: grey, width: 2),
                  )
                : null,
            sideColor: WidgetStateProperty.resolveWith(
              (states) => answering && !states.contains(state) ? grey : value,
            ),
          );
          final a = await _capture(t, night, style(grey), child);
          final b = await _capture(t, night, style(blue), child);
          final c = await _capture(
            t,
            night,
            style(blue, answering: true),
            child,
          );
          expect(
            listEquals(a, b),
            state == WidgetState.error || withSide,
            reason: 'A plain side takes precedence. A plain edge alone supplies the disabled tint.',
          );
          expect(
            listEquals(a, c),
            isFalse,
            reason: 'Only an answering edge replaces the state ink.',
          );
        }
      }
    });
  }
  for (final part in _parts) {
    for (final state in part.states) {
      testWidgets('${part.name} uses its ${state.name} outline', (t) async {
        await _check(
          t,
          state,
          part.build(state == WidgetState.disabled, state == WidgetState.error),
        );
      });
    }
  }
  for (final row in _rows) {
    testWidgets('${row.name} uses its disabled outline', (t) async {
      await _check(t, WidgetState.disabled, row.build(true), row: row);
    });
  }
}
