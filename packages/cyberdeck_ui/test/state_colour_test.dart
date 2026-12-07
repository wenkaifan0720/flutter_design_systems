import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:cyberdeck_ui/cyberdeck_ui.dart';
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
  final base = night ? CyberdeckThemeData.night() : CyberdeckThemeData.day();
  final theme = s == null
      ? base
      : base.copyWith(
          buttonStyle: (base.buttonStyle ?? const RawStyle()).merge(s),
          primaryButtonStyle: (base.primaryButtonStyle ?? const RawStyle())
              .merge(s),
          textButtonStyle: (base.textButtonStyle ?? const RawStyle()).merge(s),
          iconButtonStyle: (base.iconButtonStyle ?? const RawStyle()).merge(s),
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
          textFieldStyle: (base.textFieldStyle ?? const RawStyle()).merge(s),
          selectStyle: (base.selectStyle ?? const RawStyle()).merge(s),
          menuStyle: (base.menuStyle ?? const RawStyle()).merge(s),
          inputGroupStyle: (base.inputGroupStyle ?? const RawStyle()).merge(s),
          otpFieldStyle: (base.otpFieldStyle ?? const RawStyle()).merge(s),
          numberFieldStyle: (base.numberFieldStyle ?? const RawStyle()).merge(
            s,
          ),
          tagInputStyle: (base.tagInputStyle ?? const RawStyle()).merge(s),
          fileUploadStyle: (base.fileUploadStyle ?? const RawStyle()).merge(s),
          checkboxStyle: (base.checkboxStyle ?? const RawStyle()).merge(s),
          radioStyle: (base.radioStyle ?? const RawStyle()).merge(s),
          switchStyle: (base.switchStyle ?? const RawStyle()).merge(s),
          chipStyle: (base.chipStyle ?? const RawStyle()).merge(s),
          segmentedButtonStyle: (base.segmentedButtonStyle ?? const RawStyle())
              .merge(s),
          sliderStyle: (base.sliderStyle ?? const RawStyle()).merge(s),
          progressStyle: (base.progressStyle ?? const RawStyle()).merge(s),
          ratingStyle: (base.ratingStyle ?? const RawStyle()).merge(s),
          meterStyle: (base.meterStyle ?? const RawStyle()).merge(s),
          calendarStyle: (base.calendarStyle ?? const RawStyle()).merge(s),
          timePickerStyle: (base.timePickerStyle ?? const RawStyle()).merge(s),
          wheelPickerStyle: (base.wheelPickerStyle ?? const RawStyle()).merge(
            s,
          ),
          colorPickerStyle: (base.colorPickerStyle ?? const RawStyle()).merge(
            s,
          ),
          listTileStyle: (base.listTileStyle ?? const RawStyle()).merge(s),
          listHeaderStyle: (base.listHeaderStyle ?? const RawStyle()).merge(s),
          cardStyle: (base.cardStyle ?? const RawStyle()).merge(s),
          dataFrameStyle: (base.dataFrameStyle ?? const RawStyle()).merge(s),
          sectionHeaderStyle: (base.sectionHeaderStyle ?? const RawStyle())
              .merge(s),
          tagStyle: (base.tagStyle ?? const RawStyle()).merge(s),
          badgeStyle: (base.badgeStyle ?? const RawStyle()).merge(s),
          avatarStyle: (base.avatarStyle ?? const RawStyle()).merge(s),
          dividerStyle: (base.dividerStyle ?? const RawStyle()).merge(s),
          hazardStyle: (base.hazardStyle ?? const RawStyle()).merge(s),
          disclosureStyle: (base.disclosureStyle ?? const RawStyle()).merge(s),
          tableStyle: (base.tableStyle ?? const RawStyle()).merge(s),
          dataTableStyle: (base.dataTableStyle ?? const RawStyle()).merge(s),
          descriptionListStyle: (base.descriptionListStyle ?? const RawStyle())
              .merge(s),
          treeStyle: (base.treeStyle ?? const RawStyle()).merge(s),
          timelineStyle: (base.timelineStyle ?? const RawStyle()).merge(s),
          reorderableListStyle: (base.reorderableListStyle ?? const RawStyle())
              .merge(s),
          swipeActionsStyle: (base.swipeActionsStyle ?? const RawStyle()).merge(
            s,
          ),
          carouselStyle: (base.carouselStyle ?? const RawStyle()).merge(s),
          mediaStyle: (base.mediaStyle ?? const RawStyle()).merge(s),
          scrollAreaStyle: (base.scrollAreaStyle ?? const RawStyle()).merge(s),
          splitViewStyle: (base.splitViewStyle ?? const RawStyle()).merge(s),
          refreshIndicatorStyle:
              (base.refreshIndicatorStyle ?? const RawStyle()).merge(s),
          tabBarStyle: (base.tabBarStyle ?? const RawStyle()).merge(s),
          appBarStyle: (base.appBarStyle ?? const RawStyle()).merge(s),
          navigationStyle: (base.navigationStyle ?? const RawStyle()).merge(s),
          scaffoldStyle: (base.scaffoldStyle ?? const RawStyle()).merge(s),
          screenStyle: (base.screenStyle ?? const RawStyle()).merge(s),
          statusStripStyle: (base.statusStripStyle ?? const RawStyle()).merge(
            s,
          ),
          breadcrumbStyle: (base.breadcrumbStyle ?? const RawStyle()).merge(s),
          paginationStyle: (base.paginationStyle ?? const RawStyle()).merge(s),
          stepProgressStyle: (base.stepProgressStyle ?? const RawStyle()).merge(
            s,
          ),
          pageDotsStyle: (base.pageDotsStyle ?? const RawStyle()).merge(s),
          menuBarStyle: (base.menuBarStyle ?? const RawStyle()).merge(s),
          commandPaletteStyle: (base.commandPaletteStyle ?? const RawStyle())
              .merge(s),
          dialogStyle: (base.dialogStyle ?? const RawStyle()).merge(s),
          sheetStyle: (base.sheetStyle ?? const RawStyle()).merge(s),
          actionSheetStyle: (base.actionSheetStyle ?? const RawStyle()).merge(
            s,
          ),
          popoverStyle: (base.popoverStyle ?? const RawStyle()).merge(s),
          tooltipStyle: (base.tooltipStyle ?? const RawStyle()).merge(s),
          toastStyle: (base.toastStyle ?? const RawStyle()).merge(s),
          bannerStyle: (base.bannerStyle ?? const RawStyle()).merge(s),
          emptyStateStyle: (base.emptyStateStyle ?? const RawStyle()).merge(s),
          statusViewStyle: (base.statusViewStyle ?? const RawStyle()).merge(s),
          spinnerStyle: (base.spinnerStyle ?? const RawStyle()).merge(s),
          skeletonStyle: (base.skeletonStyle ?? const RawStyle()).merge(s),
          chartStyle: (base.chartStyle ?? const RawStyle()).merge(s),
        );
  return CyberdeckTheme(
    data: theme,
    child: ColoredBox(color: base.colors.background, child: child),
  );
}

Widget _app(bool night, RawStyle? style, Widget child) => _host(
  night,
  style,
  Builder(
    builder: (context) {
      final t = CyberdeckTheme.of(context);
      return CyberdeckApp(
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
    (disabled, error) => CyberdeckToggleGroup<int>(
      options: [1, 2],
      selected: {1},
      onSelectionChanged: disabled ? null : (_) {},
      labelOf: (v) => 'Shelf $v',
      semanticLabel: 'Sample',
    ),
  ),
  _Part(
    'SplitButton',
    {WidgetState.disabled},
    (disabled, error) => CyberdeckSplitButton(
      label: const Text('Shelf'),
      onPressed: disabled ? null : () {},
      actions: [
        RawSplitAction(label: 'More', onPressed: () {}),
        RawSplitAction(label: 'More', onPressed: () {}),
      ],
      semanticLabel: 'Sample',
    ),
  ),
  _Part(
    'Link',
    {WidgetState.disabled},
    (disabled, error) => CyberdeckLink(
      label: const Text('Shelf'),
      onPressed: disabled ? null : () {},
      semanticLabel: 'Sample',
    ),
  ),
  _Part(
    'Button',
    {WidgetState.disabled},
    (disabled, error) => CyberdeckButton(
      onPressed: disabled ? null : () {},
      semanticLabel: 'Sample',
      child: const Text('Shelf'),
    ),
  ),
  _Part(
    'Button.destructive',
    {WidgetState.disabled},
    (disabled, error) => CyberdeckButton(
      isDestructiveAction: true,
      onPressed: disabled ? null : () {},
      semanticLabel: 'Sample',
      child: const Text('Shelf'),
    ),
  ),
  _Part(
    'Button.primary',
    {WidgetState.disabled},
    (disabled, error) => CyberdeckButton.primary(
      onPressed: disabled ? null : () {},
      semanticLabel: 'Sample',
      child: const Text('Shelf'),
    ),
  ),
  _Part(
    'Button.text',
    {WidgetState.disabled},
    (disabled, error) => CyberdeckButton.text(
      onPressed: disabled ? null : () {},
      semanticLabel: 'Sample',
      child: const Text('Shelf'),
    ),
  ),
  _Part(
    'IconButton',
    {WidgetState.disabled},
    (disabled, error) => CyberdeckIconButton(
      icon: const Icon(IconData(0x2b), size: 16),
      semanticLabel: 'Sample',
      onPressed: disabled ? null : () {},
    ),
  ),
  _Part(
    'Checkbox',
    {WidgetState.disabled, WidgetState.error},
    (disabled, error) => CyberdeckCheckbox(
      value: false,
      onChanged: disabled ? null : (_) {},
      isError: error,
      semanticLabel: 'Sample',
    ),
  ),
  _Part(
    'Checkbox.checked',
    {WidgetState.disabled, WidgetState.error},
    (disabled, error) => CyberdeckCheckbox(
      value: true,
      onChanged: disabled ? null : (_) {},
      isError: error,
      semanticLabel: 'Sample',
    ),
  ),
  _Part(
    'Radio',
    {WidgetState.disabled},
    (disabled, error) => CyberdeckRadio<int>(
      value: 1,
      groupValue: 0,
      onChanged: disabled ? null : (_) {},
      semanticLabel: 'Sample',
    ),
  ),
  _Part(
    'Radio.alternate',
    {WidgetState.disabled},
    (disabled, error) => CyberdeckRadio<int>(
      value: 1,
      groupValue: 1,
      onChanged: disabled ? null : (_) {},
      semanticLabel: 'Sample',
    ),
  ),
  _Part(
    'RadioGroup',
    {WidgetState.disabled},
    (disabled, error) => CyberdeckRadioGroup<int>(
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
    (disabled, error) => CyberdeckSwitch(
      value: false,
      onChanged: disabled ? null : (_) {},
      semanticLabel: 'Sample',
    ),
  ),
  _Part(
    'Switch.checked',
    {WidgetState.disabled},
    (disabled, error) => CyberdeckSwitch(
      value: true,
      onChanged: disabled ? null : (_) {},
      semanticLabel: 'Sample',
    ),
  ),
  _Part(
    'SwitchListTile',
    {WidgetState.disabled},
    (disabled, error) => CyberdeckSwitchListTile(
      title: const Text('Shelf'),
      value: false,
      onChanged: disabled ? null : (_) {},
    ),
  ),
  _Part(
    'SwitchListTile.checked',
    {WidgetState.disabled},
    (disabled, error) => CyberdeckSwitchListTile(
      title: const Text('Shelf'),
      value: true,
      onChanged: disabled ? null : (_) {},
    ),
  ),
  _Part(
    'CheckboxListTile',
    {WidgetState.disabled},
    (disabled, error) => CyberdeckCheckboxListTile(
      title: const Text('Shelf'),
      value: false,
      onChanged: disabled ? null : (_) {},
    ),
  ),
  _Part(
    'CheckboxListTile.checked',
    {WidgetState.disabled},
    (disabled, error) => CyberdeckCheckboxListTile(
      title: const Text('Shelf'),
      value: true,
      onChanged: disabled ? null : (_) {},
    ),
  ),
  _Part(
    'Chip',
    {WidgetState.disabled},
    (disabled, error) => CyberdeckChip(
      label: const Text('Shelf'),
      selected: false,
      onSelected: disabled ? null : (_) {},
    ),
  ),
  _Part(
    'Chip.selected',
    {WidgetState.disabled},
    (disabled, error) => CyberdeckChip(
      label: const Text('Shelf'),
      selected: true,
      onSelected: disabled ? null : (_) {},
    ),
  ),
  _Part(
    'SegmentedButton',
    {WidgetState.disabled},
    (disabled, error) => CyberdeckSegmentedButton<int>(
      segments: [
        const CyberdeckSegment<int>(value: 1, label: Text('Shelf')),
        const CyberdeckSegment<int>(value: 2, label: Text('Desk')),
      ],
      value: 1,
      onChanged: disabled ? null : (_) {},
      semanticLabel: 'Sample',
    ),
  ),
  _Part(
    'SearchField',
    {WidgetState.disabled},
    (disabled, error) => CyberdeckSearchField(
      labelText: 'Collection',
      onChanged: (_) {},
      enabled: !disabled,
    ),
  ),
  _Part(
    'PasswordField',
    {WidgetState.disabled, WidgetState.error},
    (disabled, error) => CyberdeckPasswordField(
      labelText: 'Collection',
      errorText: error ? 'Invalid' : null,
      onChanged: (_) {},
      enabled: !disabled,
    ),
  ),
  _Part(
    'InputGroup',
    {WidgetState.disabled, WidgetState.error},
    (disabled, error) => CyberdeckInputGroup(
      labelText: 'Collection',
      errorText: error ? 'Invalid' : null,
      onChanged: (_) {},
      enabled: !disabled,
    ),
  ),
  _Part(
    'OtpField',
    {WidgetState.disabled, WidgetState.error},
    (disabled, error) => CyberdeckOtpField(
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
    (disabled, error) => CyberdeckNumberField(
      value: .5,
      onChanged: disabled ? null : (_) {},
      labelText: 'Collection',
    ),
  ),
  _Part(
    'Select',
    {WidgetState.disabled, WidgetState.error},
    (disabled, error) => CyberdeckSelect<int>(
      items: [
        const CyberdeckSelectItem<int>(value: 1, label: Text('Shelf')),
        const CyberdeckSelectItem<int>(value: 2, label: Text('Desk')),
      ],
      value: 1,
      onChanged: disabled ? null : (_) {},
      labelText: 'Collection',
      errorText: error ? 'Invalid' : null,
    ),
  ),
  _Part(
    'FileUpload',
    {WidgetState.disabled},
    (disabled, error) => CyberdeckFileUpload(
      title: const Text('Shelf'),
      buttonLabel: const Text('Shelf'),
      onPick: disabled ? null : () {},
    ),
  ),
  _Part(
    'TabBar',
    {WidgetState.disabled},
    (disabled, error) => CyberdeckTabBar(
      tabs: [const Text('Shelf'), const Text('Desk')],
      selectedIndex: 0,
      onChanged: disabled ? null : (_) {},
      semanticLabel: 'Sample',
    ),
  ),
  _Part(
    'DatePicker',
    {WidgetState.disabled, WidgetState.error},
    (disabled, error) => CyberdeckDatePicker(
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
    {WidgetState.disabled},
    (disabled, error) => CyberdeckDateRangePicker(
      value: null,
      onChanged: disabled ? null : (_) {},
      firstDate: DateTime(2026, 1, 1),
      lastDate: DateTime(2026, 12, 31),
      labelText: 'Collection',
    ),
  ),
  _Part(
    'TimePicker',
    {WidgetState.disabled},
    (disabled, error) => CyberdeckTimePicker(
      value: const RawTimeOfDay(hour: 9, minute: 30),
      onChanged: disabled ? null : (_) {},
      labelText: 'Collection',
    ),
  ),
  _Part(
    'WheelPicker',
    {WidgetState.disabled},
    (disabled, error) => CyberdeckWheelPicker(
      items: [const Text('Shelf'), const Text('Desk')],
      selectedIndex: 0,
      onChanged: disabled ? null : (_) {},
      semanticLabel: 'Sample',
    ),
  ),
  _Part(
    'ColorPicker',
    {WidgetState.disabled},
    (disabled, error) => CyberdeckColorPicker(
      value: const Color(0xff769683),
      onChanged: disabled ? null : (_) {},
    ),
  ),
  _Part(
    'Slider',
    {WidgetState.disabled},
    (disabled, error) => CyberdeckSlider(
      value: .5,
      onChanged: disabled ? null : (_) {},
      semanticLabel: 'Sample',
    ),
  ),
  _Part(
    'RangeSlider',
    {WidgetState.disabled},
    (disabled, error) => CyberdeckRangeSlider(
      values: const RawRangeValues(.25, .75),
      onChanged: disabled ? null : (_) {},
    ),
  ),
  _Part(
    'Rating',
    {WidgetState.disabled},
    (disabled, error) => CyberdeckRating(
      value: .5,
      onChanged: disabled ? null : (_) {},
      semanticLabel: 'Sample',
    ),
  ),
  _Part(
    'TextField',
    {WidgetState.disabled, WidgetState.error},
    (disabled, error) => CyberdeckTextField(
      labelText: 'Collection',
      errorText: error ? 'Invalid' : null,
      onChanged: (_) {},
      enabled: !disabled,
    ),
  ),
  _Part(
    'TextField.multiline',
    {WidgetState.disabled, WidgetState.error},
    (disabled, error) => CyberdeckTextField(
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
    (disabled, error) => CyberdeckPagination(
      page: 1,
      pageCount: 3,
      onPageChanged: disabled ? null : (_) {},
    ),
  ),
  _Part(
    'PageDots',
    {WidgetState.disabled},
    (disabled, error) => CyberdeckPageDots(
      count: 3,
      selectedIndex: 0,
      onChanged: disabled ? null : (_) {},
    ),
  ),
];
final _rows = <_Row>[
  _Row(
    'RadioGroup.item',
    (disabled) => CyberdeckRadioGroup<int>(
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
    'SegmentedButton.item',
    (disabled) => CyberdeckSegmentedButton<int>(
      segments: [
        CyberdeckSegment<int>(
          value: 1,
          label: const Text('Probe row'),
          enabled: !disabled,
        ),
        const CyberdeckSegment<int>(value: 2, label: Text('Other')),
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
  if (child is CyberdeckPasswordField &&
      child.enabled &&
      child.errorText != null) {
    final reveal = find.descendant(
      of: find.byType(CyberdeckPasswordField),
      matching: find.byType(CyberdeckIconButton),
    );
    // The live reveal button overlaps the error frame at its bevelled corners.
    // Compare the unobstructed frame here and both actual sides in the test below.
    region = Rect.fromLTRB(
      0,
      0,
      t.getRect(reveal).left.floorToDouble(),
      root.size.height,
    );
  }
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
  for (final name in ['Chip.selected', 'PageDots']) {
    testWidgets(
      '$name keeps the disabled rim quieter on the page even over a selected fill',
      (t) async {
        const grey = Color(0xff808080);
        const style = RawStyle(
          side: WidgetStatePropertyAll(BorderSide(color: grey, width: 2)),
        );
        final part = _parts.firstWhere((p) => p.name == name);
        for (final night in [false, true]) {
          final enabled = await _capture(
            t,
            night,
            style,
            part.build(false, false),
          );
          final disabled = await _capture(
            t,
            night,
            style,
            part.build(true, false),
          );
          final explicit = await _capture(
            t,
            night,
            RawStyle(
              side: WidgetStateProperty.resolveWith(
                (s) => BorderSide(
                  width: 2,
                  color: s.contains(WidgetState.disabled)
                      ? const Color(0xff00a5fc)
                      : grey,
                ),
              ),
            ),
            part.build(true, false),
          );
          Color pixel(Uint8List a, int i) =>
              Color.fromARGB(a[i + 3], a[i], a[i + 1], a[i + 2]);
          final page = pixel(enabled, (400 - 1) * 4);
          final expected = Color.lerp(page, grey, .4)!.toARGB32();
          final rim = Color(expected);
          bool near(int i) =>
              (disabled[i] - rim.r * 255).abs() <= 1 &&
              (disabled[i + 1] - rim.g * 255).abs() <= 1 &&
              (disabled[i + 2] - rim.b * 255).abs() <= 1;
          var pixels = 0;
          for (var i = 0; i < disabled.length; i += 4) {
            if (near(i) &&
                pixel(disabled, i) != pixel(explicit, i) &&
                pixel(enabled, i) == grey) {
              pixels++;
            }
          }
          expect(
            pixels,
            greaterThan(0),
            reason: 'The selected face keeps the app tint visible against its page.',
          );
          expect(
            RawPalette.contrastRatio(rim, page),
            lessThan(RawPalette.contrastRatio(grey, page)),
          );
        }
      },
    );
  }

  testWidgets(
    'the invalid password frame keeps its signal and the reveal button stays enabled',
    (t) async {
      const grey = Color(0xff808080);
      const appSide = RawStyle(
        side: WidgetStatePropertyAll(BorderSide(color: grey, width: 2)),
      );
      for (final night in [false, true]) {
        const field = CyberdeckPasswordField(errorText: 'Invalid');
        await t.pumpWidget(MaterialApp(home: _host(night, appSide, field)));
        await t.pumpAndSettle();
        final theme = CyberdeckTheme.of(
          t.element(find.byType(CyberdeckPasswordField)),
        );
        Iterable<BorderSide> sides(Finder owner) sync* {
          for (final box in t.widgetList<DecoratedBox>(
            find.descendant(of: owner, matching: find.byType(DecoratedBox)),
          )) {
            if (box.decoration case ShapeDecoration(
              shape: final OutlinedBorder shape,
            )) {
              yield shape.side;
            }
          }
        }

        expect(
          sides(find.byType(CyberdeckPasswordField)),
          contains(BorderSide(color: theme.colors.danger, width: 2)),
        );
        expect(
          sides(find.byType(CyberdeckIconButton)),
          contains(const BorderSide(color: grey, width: 2)),
        );
      }
      await t.pumpWidget(const SizedBox.shrink());
      await t.pumpAndSettle();
    },
  );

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
