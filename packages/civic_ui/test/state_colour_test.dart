import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:civic_ui/civic_ui.dart';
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
  final base = night ? CivicThemeData.dark() : CivicThemeData.light();
  final theme = s == null
      ? base
      : base.copyWith(
          primaryButtonStyle: (base.primaryButtonStyle ?? const RawStyle())
              .merge(s),
          secondaryButtonStyle: (base.secondaryButtonStyle ?? const RawStyle())
              .merge(s),
          startButtonStyle: (base.startButtonStyle ?? const RawStyle()).merge(
            s,
          ),
          destructiveButtonStyle:
              (base.destructiveButtonStyle ?? const RawStyle()).merge(s),
          iconButtonStyle: (base.iconButtonStyle ?? const RawStyle()).merge(s),
          linkStyle: (base.linkStyle ?? const RawStyle()).merge(s),
          textFieldStyle: (base.textFieldStyle ?? const RawStyle()).merge(s),
          searchButtonStyle: (base.searchButtonStyle ?? const RawStyle()).merge(
            s,
          ),
          selectStyle: (base.selectStyle ?? const RawStyle()).merge(s),
          checkboxStyle: (base.checkboxStyle ?? const RawStyle()).merge(s),
          radioStyle: (base.radioStyle ?? const RawStyle()).merge(s),
          switchStyle: (base.switchStyle ?? const RawStyle()).merge(s),
          tabStyle: (base.tabStyle ?? const RawStyle()).merge(s),
          navigationStyle: (base.navigationStyle ?? const RawStyle()).merge(s),
          topBarStyle: (base.topBarStyle ?? const RawStyle()).merge(s),
          paginationStyle: (base.paginationStyle ?? const RawStyle()).merge(s),
          listRowStyle: (base.listRowStyle ?? const RawStyle()).merge(s),
          tagStyle: (base.tagStyle ?? const RawStyle()).merge(s),
          detailsStyle: (base.detailsStyle ?? const RawStyle()).merge(s),
          tableStyle: (base.tableStyle ?? const RawStyle()).merge(s),
          summaryListStyle: (base.summaryListStyle ?? const RawStyle()).merge(
            s,
          ),
          timelineStyle: (base.timelineStyle ?? const RawStyle()).merge(s),
          insetStyle: (base.insetStyle ?? const RawStyle()).merge(s),
          panelStyle: (base.panelStyle ?? const RawStyle()).merge(s),
          bannerStyle: (base.bannerStyle ?? const RawStyle()).merge(s),
          errorSummaryStyle: (base.errorSummaryStyle ?? const RawStyle()).merge(
            s,
          ),
          dialogStyle: (base.dialogStyle ?? const RawStyle()).merge(s),
          toastStyle: (base.toastStyle ?? const RawStyle()).merge(s),
          toggleStyle: (base.toggleStyle ?? const RawStyle()).merge(s),
          chipStyle: (base.chipStyle ?? const RawStyle()).merge(s),
          sliderStyle: (base.sliderStyle ?? const RawStyle()).merge(s),
          ratingStyle: (base.ratingStyle ?? const RawStyle()).merge(s),
          calendarStyle: (base.calendarStyle ?? const RawStyle()).merge(s),
          wheelPickerStyle: (base.wheelPickerStyle ?? const RawStyle()).merge(
            s,
          ),
          colorPickerStyle: (base.colorPickerStyle ?? const RawStyle()).merge(
            s,
          ),
          kbdStyle: (base.kbdStyle ?? const RawStyle()).merge(s),
          menuStyle: (base.menuStyle ?? const RawStyle()).merge(s),
          popoverStyle: (base.popoverStyle ?? const RawStyle()).merge(s),
          tooltipStyle: (base.tooltipStyle ?? const RawStyle()).merge(s),
          sheetStyle: (base.sheetStyle ?? const RawStyle()).merge(s),
          commandPaletteStyle: (base.commandPaletteStyle ?? const RawStyle())
              .merge(s),
          cardStyle: (base.cardStyle ?? const RawStyle()).merge(s),
          accordionStyle: (base.accordionStyle ?? const RawStyle()).merge(s),
          stepIndicatorStyle: (base.stepIndicatorStyle ?? const RawStyle())
              .merge(s),
          pageDotsStyle: (base.pageDotsStyle ?? const RawStyle()).merge(s),
          carouselStyle: (base.carouselStyle ?? const RawStyle()).merge(s),
          scrollAreaStyle: (base.scrollAreaStyle ?? const RawStyle()).merge(s),
          splitViewStyle: (base.splitViewStyle ?? const RawStyle()).merge(s),
          reorderableListStyle: (base.reorderableListStyle ?? const RawStyle())
              .merge(s),
          swipeActionsStyle: (base.swipeActionsStyle ?? const RawStyle()).merge(
            s,
          ),
          treeStyle: (base.treeStyle ?? const RawStyle()).merge(s),
          avatarStyle: (base.avatarStyle ?? const RawStyle()).merge(s),
          badgeStyle: (base.badgeStyle ?? const RawStyle()).merge(s),
          imageStyle: (base.imageStyle ?? const RawStyle()).merge(s),
          keyFigureStyle: (base.keyFigureStyle ?? const RawStyle()).merge(s),
          spinnerStyle: (base.spinnerStyle ?? const RawStyle()).merge(s),
          progressBarStyle: (base.progressBarStyle ?? const RawStyle()).merge(
            s,
          ),
          skeletonStyle: (base.skeletonStyle ?? const RawStyle()).merge(s),
          meterStyle: (base.meterStyle ?? const RawStyle()).merge(s),
          chartStyle: (base.chartStyle ?? const RawStyle()).merge(s),
          pieChartStyle: (base.pieChartStyle ?? const RawStyle()).merge(s),
          pullToRefreshStyle: (base.pullToRefreshStyle ?? const RawStyle())
              .merge(s),
          actionBarStyle: (base.actionBarStyle ?? const RawStyle()).merge(s),
          sectionHeaderStyle: (base.sectionHeaderStyle ?? const RawStyle())
              .merge(s),
          pageHeadingStyle: (base.pageHeadingStyle ?? const RawStyle()).merge(
            s,
          ),
          amountStyle: (base.amountStyle ?? const RawStyle()).merge(s),
          emptyStateStyle: (base.emptyStateStyle ?? const RawStyle()).merge(s),
          listGroupStyle: (base.listGroupStyle ?? const RawStyle()).merge(s),
          breadcrumbsStyle: (base.breadcrumbsStyle ?? const RawStyle()).merge(
            s,
          ),
          backLinkStyle: (base.backLinkStyle ?? const RawStyle()).merge(s),
          fileUploadStyle: (base.fileUploadStyle ?? const RawStyle()).merge(s),
          fieldsetStyle: (base.fieldsetStyle ?? const RawStyle()).merge(s),
          dividerStyle: (base.dividerStyle ?? const RawStyle()).merge(s),
        );
  return CivicTheme(
    data: theme,
    child: ColoredBox(color: base.scaffoldBackground, child: child),
  );
}

Widget _app(bool night, RawStyle? style, Widget child) => _host(
  night,
  style,
  Builder(
    builder: (context) {
      final t = CivicTheme.of(context);
      return CivicApp(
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
    'Button',
    {WidgetState.disabled},
    (disabled, error) => CivicButton(
      onPressed: disabled ? null : () {},
      child: const Text('Shelf'),
    ),
  ),
  _Part(
    'Button.destructive',
    {WidgetState.disabled},
    (disabled, error) => CivicButton(
      isDestructiveAction: true,
      onPressed: disabled ? null : () {},
      child: const Text('Shelf'),
    ),
  ),
  _Part(
    'Button.label',
    {WidgetState.disabled},
    (disabled, error) =>
        CivicButton.label('Shelf', onPressed: disabled ? null : () {}),
  ),
  _Part(
    'Button.secondary',
    {WidgetState.disabled},
    (disabled, error) => CivicButton.secondary(
      onPressed: disabled ? null : () {},
      child: const Text('Shelf'),
    ),
  ),
  _Part(
    'Button.start',
    {WidgetState.disabled},
    (disabled, error) => CivicButton.start(
      onPressed: disabled ? null : () {},
      child: const Text('Shelf'),
    ),
  ),
  _Part(
    'Checkbox',
    {WidgetState.disabled},
    (disabled, error) => CivicCheckbox(
      value: false,
      onChanged: disabled ? null : (_) {},
      labelText: 'Collection',
    ),
  ),
  _Part(
    'Checkbox.checked',
    {WidgetState.disabled},
    (disabled, error) => CivicCheckbox(
      value: true,
      onChanged: disabled ? null : (_) {},
      labelText: 'Collection',
    ),
  ),
  _Part(
    'Chip',
    {WidgetState.disabled},
    (disabled, error) => CivicChip(
      label: const Text('Shelf'),
      selected: false,
      onSelected: disabled ? null : (_) {},
    ),
  ),
  _Part(
    'Chip.selected',
    {WidgetState.disabled},
    (disabled, error) => CivicChip(
      label: const Text('Shelf'),
      selected: true,
      onSelected: disabled ? null : (_) {},
    ),
  ),
  _Part(
    'CodeField',
    {WidgetState.disabled, WidgetState.error},
    (disabled, error) => CivicCodeField(
      length: 4,
      labelText: 'Collection',
      errorText: error ? 'Invalid' : null,
      onChanged: (_) {},
      enabled: !disabled,
    ),
  ),
  _Part(
    'ColorPicker',
    {WidgetState.error},
    (disabled, error) => CivicColorPicker(
      onChanged: disabled ? null : (_) {},
      labelText: 'Collection',
      errorText: error ? 'Invalid' : null,
    ),
  ),
  _Part(
    'Combobox',
    {WidgetState.disabled, WidgetState.error},
    (disabled, error) => CivicCombobox<int>(
      options: [1, 2],
      displayStringForOption: (v) => 'Shelf $v',
      onSelected: (_) {},
      labelText: 'Collection',
      errorText: error ? 'Invalid' : null,
      enabled: !disabled,
    ),
  ),
  _Part(
    'DateInput',
    {WidgetState.disabled, WidgetState.error},
    (disabled, error) => CivicDateInput(
      dayLabel: 'Day',
      monthLabel: 'Month',
      yearLabel: 'Year',
      labelText: 'Collection',
      errorText: error ? 'Invalid' : null,
      onChanged: disabled ? null : (_, _) {},
      enabled: !disabled,
    ),
  ),
  _Part(
    'DatePicker',
    {WidgetState.disabled, WidgetState.error},
    (disabled, error) => CivicDatePicker(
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
    (disabled, error) => CivicDateRangePicker(
      value: null,
      onChanged: disabled ? null : (_) {},
      firstDate: DateTime(2026, 1, 1),
      lastDate: DateTime(2026, 12, 31),
      labelText: 'Collection',
      errorText: error ? 'Invalid' : null,
    ),
  ),
  _Part(
    'TimeInput',
    {WidgetState.disabled, WidgetState.error},
    (disabled, error) => CivicTimeInput(
      value: const RawTimeOfDay(hour: 9, minute: 30),
      onChanged: disabled ? null : (_) {},
      labelText: 'Collection',
      errorText: error ? 'Invalid' : null,
    ),
  ),
  _Part(
    'Fieldset',
    {WidgetState.error},
    (disabled, error) => CivicFieldset(
      labelText: 'Collection',
      errorText: error ? 'Invalid' : null,
      children: [const Text('Shelf'), const Text('Desk')],
    ),
  ),
  _Part(
    'FileUpload',
    {WidgetState.disabled, WidgetState.error},
    (disabled, error) => CivicFileUpload(
      chooseLabel: 'Choose',
      emptyLabel: 'No file',
      onChoose: disabled ? null : () {},
      labelText: 'Collection',
      errorText: error ? 'Invalid' : null,
    ),
  ),
  _Part(
    'FileUpload.isError',
    {WidgetState.error},
    (disabled, error) => CivicFileUpload(
      chooseLabel: 'Choose',
      emptyLabel: 'No file',
      onChoose: disabled ? null : () {},
      labelText: 'Collection',
      isError: error,
    ),
  ),
  _Part(
    'IconButton',
    {WidgetState.disabled},
    (disabled, error) => CivicIconButton(
      icon: const Icon(IconData(0x2b), size: 16),
      semanticLabel: 'Sample',
      onPressed: disabled ? null : () {},
    ),
  ),
  _Part(
    'MultiSelect',
    {WidgetState.disabled, WidgetState.error},
    (disabled, error) => CivicMultiSelect<int>(
      values: [1, 2],
      onChanged: (_) {},
      options: [1, 2],
      displayStringForOption: (v) => 'Shelf $v',
      labelText: 'Collection',
      errorText: error ? 'Invalid' : null,
      enabled: !disabled,
    ),
  ),
  _Part(
    'NumberField',
    {WidgetState.disabled, WidgetState.error},
    (disabled, error) => CivicNumberField(
      value: .5,
      onChanged: disabled ? null : (_) {},
      labelText: 'Collection',
      errorText: error ? 'Invalid' : null,
    ),
  ),
  _Part(
    'PasswordField',
    {WidgetState.disabled, WidgetState.error},
    (disabled, error) => CivicPasswordField(
      labelText: 'Collection',
      errorText: error ? 'Invalid' : null,
      enabled: !disabled,
      onChanged: (_) {},
    ),
  ),
  _Part(
    'RadioGroup',
    {WidgetState.disabled, WidgetState.error},
    (disabled, error) => CivicRadioGroup<int>(
      groupValue: 0,
      onChanged: disabled ? null : (_) {},
      labelText: 'Collection',
      errorText: error ? 'Invalid' : null,
      children: [const CivicRadio<int>(value: 1, labelText: 'Shelf')],
    ),
  ),
  _Part(
    'Radio',
    {WidgetState.disabled},
    (disabled, error) => RadioGroup<int>(
      groupValue: 0,
      onChanged: (_) {},
      child: CivicRadio<int>(
        value: 1,
        labelText: 'Collection',
        enabled: !disabled,
      ),
    ),
  ),
  _Part(
    'Radio.alternate',
    {WidgetState.disabled},
    (disabled, error) => RadioGroup<int>(
      groupValue: 1,
      onChanged: (_) {},
      child: CivicRadio<int>(
        value: 1,
        labelText: 'Collection',
        enabled: !disabled,
      ),
    ),
  ),
  _Part(
    'Rating',
    {WidgetState.disabled, WidgetState.error},
    (disabled, error) => CivicRating(
      value: .5,
      onChanged: disabled ? null : (_) {},
      labelText: 'Collection',
      errorText: error ? 'Invalid' : null,
    ),
  ),
  _Part(
    'SearchField',
    {WidgetState.disabled},
    (disabled, error) => CivicSearchField(
      labelText: 'Collection',
      enabled: !disabled,
      onChanged: (_) {},
    ),
  ),
  _Part(
    'Select',
    {WidgetState.disabled, WidgetState.error},
    (disabled, error) => CivicSelect<int>(
      value: 1,
      onChanged: disabled ? null : (_) {},
      items: [
        const CivicSelectItem<int>(value: 1, label: 'Shelf'),
        const CivicSelectItem<int>(value: 2, label: 'Desk'),
      ],
      labelText: 'Collection',
      errorText: error ? 'Invalid' : null,
    ),
  ),
  _Part(
    'Slider',
    {WidgetState.disabled, WidgetState.error},
    (disabled, error) => CivicSlider(
      value: .5,
      onChanged: disabled ? null : (_) {},
      labelText: 'Collection',
      errorText: error ? 'Invalid' : null,
    ),
  ),
  _Part(
    'RangeSlider',
    {WidgetState.disabled, WidgetState.error},
    (disabled, error) => CivicRangeSlider(
      values: const RawRangeValues(.25, .75),
      onChanged: disabled ? null : (_) {},
      labelText: 'Collection',
      errorText: error ? 'Invalid' : null,
    ),
  ),
  _Part(
    'SplitButton',
    {WidgetState.disabled},
    (disabled, error) => CivicSplitButton(
      label: const Text('Shelf'),
      onPressed: disabled ? null : () {},
      actions: [
        CivicSplitAction('Shelf', onPressed: () {}),
        CivicSplitAction('Desk', onPressed: () {}),
      ],
    ),
  ),
  _Part(
    'SplitButton.secondary',
    {WidgetState.disabled},
    (disabled, error) => CivicSplitButton.secondary(
      label: const Text('Shelf'),
      onPressed: disabled ? null : () {},
      actions: [
        CivicSplitAction('Shelf', onPressed: () {}),
        CivicSplitAction('Desk', onPressed: () {}),
      ],
    ),
  ),
  _Part(
    'Switch',
    {WidgetState.disabled},
    (disabled, error) => CivicSwitch(
      value: false,
      onChanged: disabled ? null : (_) {},
      labelText: 'Collection',
    ),
  ),
  _Part(
    'Switch.checked',
    {WidgetState.disabled},
    (disabled, error) => CivicSwitch(
      value: true,
      onChanged: disabled ? null : (_) {},
      labelText: 'Collection',
    ),
  ),
  _Part(
    'TabBar',
    {WidgetState.disabled},
    (disabled, error) => CivicTabBar(
      tabs: [
        const CivicTab(label: Text('Shelf')),
        const CivicTab(label: Text('Desk')),
      ],
      selectedIndex: 0,
      onTap: disabled ? null : (_) {},
    ),
  ),
  _Part(
    'TextArea',
    {WidgetState.disabled, WidgetState.error},
    (disabled, error) => CivicTextArea(
      labelText: 'Collection',
      errorText: error ? 'Invalid' : null,
      enabled: !disabled,
      onChanged: (_) {},
    ),
  ),
  _Part(
    'TextField',
    {WidgetState.disabled, WidgetState.error},
    (disabled, error) => CivicTextField(
      labelText: 'Collection',
      errorText: error ? 'Invalid' : null,
      enabled: !disabled,
      onChanged: (_) {},
    ),
  ),
  _Part(
    'TextField.isError',
    {WidgetState.error},
    (disabled, error) => CivicTextField(
      labelText: 'Collection',
      isError: error,
      enabled: !disabled,
      onChanged: (_) {},
    ),
  ),
  _Part(
    'ToggleGroup',
    {WidgetState.disabled, WidgetState.error},
    (disabled, error) => CivicToggleGroup<int>(
      segments: [
        const CivicSegment<int>(value: 1, label: 'Shelf'),
        const CivicSegment<int>(value: 2, label: 'Desk'),
      ],
      selected: {1},
      onSelectionChanged: disabled ? null : (_) {},
      labelText: 'Collection',
      errorText: error ? 'Invalid' : null,
    ),
  ),
  _Part(
    'SegmentedControl',
    {WidgetState.disabled, WidgetState.error},
    (disabled, error) => CivicSegmentedControl<int>(
      segments: [
        const CivicSegment<int>(value: 1, label: 'Shelf'),
        const CivicSegment<int>(value: 2, label: 'Desk'),
      ],
      value: 1,
      onChanged: disabled ? null : (_) {},
      labelText: 'Collection',
      errorText: error ? 'Invalid' : null,
    ),
  ),
];
final _rows = <_Row>[
  _Row(
    'ToggleGroup.item',
    (disabled) => CivicToggleGroup<int>(
      segments: [
        CivicSegment<int>(value: 1, label: 'Probe row', enabled: !disabled),
        const CivicSegment<int>(value: 2, label: 'Other'),
      ],
      selected: const {2},
      onSelectionChanged: (_) {},
    ),
    tap: '',
    label: 'Probe row',
    day: false,
  ),
  _Row(
    'SegmentedControl.item',
    (disabled) => CivicSegmentedControl<int>(
      segments: [
        CivicSegment<int>(value: 1, label: 'Probe row', enabled: !disabled),
        const CivicSegment<int>(value: 2, label: 'Other'),
      ],
      value: 2,
      onChanged: (_) {},
    ),
    tap: '',
    label: 'Probe row',
    day: false,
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
  for (final night in [false, true]) {
    testWidgets(
      'focused invalid field keeps the app width and its separate focus ring ($night)',
      (t) async {
        const style = RawStyle(
          side: WidgetStatePropertyAll(
            BorderSide(color: Color(0xff808080), width: 2),
          ),
        );
        final theme = night ? CivicThemeData.dark() : CivicThemeData.light();
        await t.pumpWidget(
          MaterialApp(
            home: _host(
              night,
              style,
              const CivicTextField(errorText: 'Invalid', autofocus: true),
            ),
          ),
        );
        await t.pump();
        await t.pump(const Duration(seconds: 1));
        final box = find.byWidgetPredicate(
          (w) =>
              w is CustomPaint &&
              w.painter.runtimeType.toString() == 'CivicWellPainter',
        );
        expect(box, findsOneWidget);
        expect(
          box,
          paints
            ..rect(style: PaintingStyle.fill)
            ..rect(
              color: theme.danger,
              strokeWidth: 2,
              style: PaintingStyle.stroke,
            )
            ..rect(color: theme.focus, style: PaintingStyle.stroke),
        );
      },
    );
    for (final name in ['Slider', 'RangeSlider']) {
      testWidgets('$name invalid track keeps the app width ($night)', (
        t,
      ) async {
        const style = RawStyle(
          side: WidgetStatePropertyAll(
            BorderSide(color: Color(0xff808080), width: 4),
          ),
        );
        final theme = night ? CivicThemeData.dark() : CivicThemeData.light();
        await t.pumpWidget(
          MaterialApp(
            home: _host(
              night,
              style,
              _parts.firstWhere((p) => p.name == name).build(false, true),
            ),
          ),
        );
        final track = find.byWidgetPredicate(
          (w) =>
              w is CustomPaint &&
              w.painter.runtimeType.toString() == 'CivicTrackPainter',
        );
        expect(track, findsOneWidget);
        expect(
          track,
          paints
            ..rect(style: PaintingStyle.fill)
            ..rect(style: PaintingStyle.fill)
            ..rect(
              color: theme.danger,
              strokeWidth: 4,
              style: PaintingStyle.stroke,
            ),
        );
      });
    }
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
