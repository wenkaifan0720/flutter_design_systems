import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:comic_ui/comic_ui.dart';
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
  final mode = night ? Brightness.dark : Brightness.light;
  final base = ComicThemeData.offset(mode);
  final theme = s == null
      ? base
      : base.copyWith(
          components: base.components.copyWith(
            filledButtonStyle: base.components.filledButtonStyle.merge(s),
            buttonStyle: base.components.buttonStyle.merge(s),
            textButtonStyle: base.components.textButtonStyle.merge(s),
            iconButtonStyle: base.components.iconButtonStyle.merge(s),
            checkboxStyle: base.components.checkboxStyle.merge(s),
            radioStyle: base.components.radioStyle.merge(s),
            switchStyle: base.components.switchStyle.merge(s),
            textFieldStyle: base.components.textFieldStyle.merge(s),
            chipStyle: base.components.chipStyle.merge(s),
            sliderStyle: base.components.sliderStyle.merge(s),
            segmentedButtonStyle: base.components.segmentedButtonStyle.merge(s),
            cardStyle: base.components.cardStyle.merge(s),
            dialogStyle: base.components.dialogStyle.merge(s),
            sheetStyle: base.components.sheetStyle.merge(s),
            menuStyle: base.components.menuStyle.merge(s),
            snackBarStyle: base.components.snackBarStyle.merge(s),
            tooltipStyle: base.components.tooltipStyle.merge(s),
            badgeStyle: base.components.badgeStyle.merge(s),
            avatarStyle: base.components.avatarStyle.merge(s),
            optionStyle: base.components.optionStyle.merge(s),
            stepperStyle: base.components.stepperStyle.merge(s),
            datePickerStyle: base.components.datePickerStyle.merge(s),
            timePickerStyle: base.components.timePickerStyle.merge(s),
            listTileStyle: base.components.listTileStyle.merge(s),
            listSectionStyle: base.components.listSectionStyle.merge(s),
            tableStyle: base.components.tableStyle.merge(s),
            treeStyle: base.components.treeStyle.merge(s),
            appBarStyle: base.components.appBarStyle.merge(s),
            navigationBarStyle: base.components.navigationBarStyle.merge(s),
            navigationRailStyle: base.components.navigationRailStyle.merge(s),
            navigationDrawerStyle: base.components.navigationDrawerStyle.merge(
              s,
            ),
            tabBarStyle: base.components.tabBarStyle.merge(s),
            breadcrumbStyle: base.components.breadcrumbStyle.merge(s),
            paginationStyle: base.components.paginationStyle.merge(s),
            stepProgressStyle: base.components.stepProgressStyle.merge(s),
            bannerStyle: base.components.bannerStyle.merge(s),
            toastStyle: base.components.toastStyle.merge(s),
            popoverStyle: base.components.popoverStyle.merge(s),
            progressStyle: base.components.progressStyle.merge(s),
            meterStyle: base.components.meterStyle.merge(s),
            disclosureStyle: base.components.disclosureStyle.merge(s),
            sectionHeaderStyle: base.components.sectionHeaderStyle.merge(s),
            tagStyle: base.components.tagStyle.merge(s),
            dividerStyle: base.components.dividerStyle.merge(s),
            timelineStyle: base.components.timelineStyle.merge(s),
            chartStyle: base.components.chartStyle.merge(s),
            panelStyle: base.components.panelStyle.merge(s),
            captionStyle: base.components.captionStyle.merge(s),
            balloonStyle: base.components.balloonStyle.merge(s),
            burstStyle: base.components.burstStyle.merge(s),
            emptyStateStyle: base.components.emptyStateStyle.merge(s),
            scaffoldStyle: base.components.scaffoldStyle.merge(s),
            scrollAreaStyle: base.components.scrollAreaStyle.merge(s),
            splitButtonStyle: base.components.splitButtonStyle.merge(s),
            fileUploadStyle: base.components.fileUploadStyle.merge(s),
            ratingStyle: base.components.ratingStyle.merge(s),
          ),
        );
  return ComicTheme(
    data: theme,
    child: ColoredBox(color: base.colors.background, child: child),
  );
}

Widget _app(bool night, RawStyle? style, Widget child) => _host(
  night,
  style,
  Builder(
    builder: (context) {
      final t = ComicTheme.of(context);
      return ComicApp(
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
    'BackButton',
    {WidgetState.disabled},
    (disabled, error) => ComicBackButton(
      onPressed: disabled ? null : () {},
      semanticLabel: 'Sample',
    ),
  ),
  _Part(
    'Button',
    {WidgetState.disabled},
    (disabled, error) => ComicButton(
      onPressed: disabled ? null : () {},
      child: const Text('Shelf'),
    ),
  ),
  _Part(
    'Button.destructive',
    {WidgetState.disabled},
    (disabled, error) => ComicButton(
      isDestructiveAction: true,
      onPressed: disabled ? null : () {},
      child: const Text('Shelf'),
    ),
  ),
  _Part(
    'Button.filled',
    {WidgetState.disabled},
    (disabled, error) => ComicButton.filled(
      onPressed: disabled ? null : () {},
      child: const Text('Shelf'),
    ),
  ),
  _Part(
    'Button.text',
    {WidgetState.disabled},
    (disabled, error) => ComicButton.text(
      onPressed: disabled ? null : () {},
      child: const Text('Shelf'),
    ),
  ),
  _Part(
    'IconButton',
    {WidgetState.disabled},
    (disabled, error) => ComicIconButton(
      const Icon(IconData(0x2b), size: 16),
      semanticLabel: 'Sample',
      onPressed: disabled ? null : () {},
    ),
  ),
  _Part(
    'TextField',
    {WidgetState.disabled, WidgetState.error},
    (disabled, error) => ComicTextField(
      onChanged: (_) {},
      labelText: 'Collection',
      errorText: error ? 'Invalid' : null,
      enabled: !disabled,
    ),
  ),
  _Part(
    'SendButton',
    {WidgetState.disabled},
    (disabled, error) => ComicSendButton(
      onPressed: disabled ? null : () {},
      semanticLabel: 'Sample',
    ),
  ),
  _Part(
    'SelectField',
    {WidgetState.disabled},
    (disabled, error) => ComicSelectField(
      value: 'Shelf',
      labelText: 'Collection',
      onPressed: disabled ? null : () {},
    ),
  ),
  _Part(
    'Chip',
    {WidgetState.disabled},
    (disabled, error) => ComicChip(
      const Text('Shelf'),
      onPressed: disabled ? null : () {},
      selected: false,
    ),
  ),
  _Part(
    'Chip.selected',
    {WidgetState.disabled},
    (disabled, error) => ComicChip(
      const Text('Shelf'),
      onPressed: disabled ? null : () {},
      selected: true,
    ),
  ),
  _Part(
    'Chip.filter',
    {WidgetState.disabled},
    (disabled, error) => ComicChip.filter(
      const Text('Shelf'),
      selected: false,
      onSelected: disabled ? null : (_) {},
    ),
  ),
  _Part(
    'Chip.filter.selected',
    {WidgetState.disabled},
    (disabled, error) => ComicChip.filter(
      const Text('Shelf'),
      selected: true,
      onSelected: disabled ? null : (_) {},
    ),
  ),
  _Part(
    'Checkbox',
    {WidgetState.disabled, WidgetState.error},
    (disabled, error) => ComicCheckbox(
      value: false,
      onChanged: disabled ? null : (_) {},
      semanticLabel: 'Sample',
      isError: error,
    ),
  ),
  _Part(
    'Checkbox.checked',
    {WidgetState.disabled, WidgetState.error},
    (disabled, error) => ComicCheckbox(
      value: true,
      onChanged: disabled ? null : (_) {},
      semanticLabel: 'Sample',
      isError: error,
    ),
  ),
  _Part(
    'ChoiceBox',
    {WidgetState.disabled},
    (disabled, error) => ComicChoiceBox(
      onPressed: disabled ? null : () {},
      semanticLabel: 'Sample',
      child: const Text('Shelf'),
    ),
  ),
  _Part(
    'Choices',
    {WidgetState.disabled},
    (disabled, error) => ComicChoices(
      options: [const ComicChoice('Shelf'), const ComicChoice('Desk')],
      onChanged: disabled ? null : (_) {},
    ),
  ),
  _Part(
    'NumberField',
    {WidgetState.disabled},
    (disabled, error) =>
        ComicNumberField(value: 1, onChanged: disabled ? null : (_) {}),
  ),
  _Part(
    'Switch',
    {WidgetState.disabled},
    (disabled, error) => ComicSwitch(
      value: false,
      onChanged: disabled ? null : (_) {},
      semanticLabel: 'Sample',
    ),
  ),
  _Part(
    'Switch.checked',
    {WidgetState.disabled},
    (disabled, error) => ComicSwitch(
      value: true,
      onChanged: disabled ? null : (_) {},
      semanticLabel: 'Sample',
    ),
  ),
  _Part(
    'Rating',
    {WidgetState.disabled},
    (disabled, error) => ComicRating(
      semanticLabel: 'Sample',
      value: 1,
      onChanged: disabled ? null : (_) {},
    ),
  ),
  _Part(
    'ListTile',
    {WidgetState.disabled},
    (disabled, error) => ComicListTile(
      title: const Text('Shelf'),
      onTap: () {},
      semanticLabel: 'Sample',
      enabled: !disabled,
    ),
  ),
  _Part(
    'SwitchRow',
    {WidgetState.disabled},
    (disabled, error) => ComicSwitchRow(
      label: const Text('Shelf'),
      value: false,
      onChanged: disabled ? null : (_) {},
    ),
  ),
  _Part(
    'Menu',
    {WidgetState.disabled},
    (disabled, error) => ComicMenu<int>(
      items: [
        const ComicMenuItem<int>(1, 'Shelf'),
        const ComicMenuItem<int>(2, 'Desk'),
      ],
      onSelected: disabled ? null : (_) {},
    ),
  ),
  _Part(
    'TextArea',
    {WidgetState.disabled, WidgetState.error},
    (disabled, error) => ComicTextArea(
      labelText: 'Collection',
      errorText: error ? 'Invalid' : null,
      onChanged: (_) {},
      enabled: !disabled,
    ),
  ),
  _Part(
    'SearchField',
    {WidgetState.disabled},
    (disabled, error) => ComicSearchField(
      hintText: 'Enter text',
      onChanged: (_) {},
      enabled: !disabled,
    ),
  ),
  _Part(
    'Select',
    {WidgetState.disabled, WidgetState.error},
    (disabled, error) => ComicSelect<int>(
      options: [
        const ComicSelectOption<int>(1, 'Shelf'),
        const ComicSelectOption<int>(2, 'Desk'),
      ],
      onChanged: disabled ? null : (_) {},
      labelText: 'Collection',
      errorText: error ? 'Invalid' : null,
    ),
  ),
  _Part(
    'CheckRow',
    {WidgetState.disabled, WidgetState.error},
    (disabled, error) => ComicCheckRow(
      label: const Text('Shelf'),
      value: false,
      onChanged: disabled ? null : (_) {},
      isError: error,
    ),
  ),
  _Part(
    'RadioGroup',
    {WidgetState.disabled},
    (disabled, error) => ComicRadioGroup<int>(
      labelText: 'Collection',
      options: [
        const ComicRadio<int>(1, 'Shelf'),
        const ComicRadio<int>(2, 'Desk'),
      ],
      onChanged: disabled ? null : (_) {},
    ),
  ),
  _Part(
    'SegmentedButton',
    {WidgetState.disabled},
    (disabled, error) => ComicSegmentedButton<int>(
      semanticLabel: 'Sample',
      segments: [
        const ComicButtonSegment<int>(1, 'Shelf'),
        const ComicButtonSegment<int>(2, 'Desk'),
      ],
      onChanged: disabled ? null : (_) {},
    ),
  ),
  _Part(
    'FileUpload',
    {WidgetState.disabled, WidgetState.error},
    (disabled, error) => ComicFileUpload(
      labelText: 'Collection',
      onChoose: disabled ? null : () {},
      onRemove: disabled ? null : (_) {},
      errorText: error ? 'Invalid' : null,
    ),
  ),
  _Part(
    'TabBar',
    {WidgetState.disabled},
    (disabled, error) => ComicTabBar(
      tabs: ['Shelf', 'Desk'],
      onTap: disabled ? null : (_) {},
      semanticLabel: 'Sample',
    ),
  ),
  _Part(
    'Pagination',
    {WidgetState.disabled},
    (disabled, error) => ComicPagination(
      pageCount: 3,
      page: 1,
      onPageChanged: disabled ? null : (_) {},
      semanticLabel: 'Sample',
    ),
  ),
  _Part('DatePicker', {
    WidgetState.disabled,
  }, (disabled, error) => ComicDatePicker(onChanged: disabled ? null : (_) {})),
  _Part('TimePicker', {
    WidgetState.disabled,
  }, (disabled, error) => ComicTimePicker(onChanged: disabled ? null : (_) {})),
  _Part(
    'DateField',
    {WidgetState.disabled, WidgetState.error},
    (disabled, error) => ComicDateField(
      value: DateTime(2026, 6, 1),
      onChanged: disabled ? null : (_) {},
      labelText: 'Collection',
      errorText: error ? 'Invalid' : null,
    ),
  ),
  _Part(
    'Slider',
    {WidgetState.disabled},
    (disabled, error) => ComicSlider(
      label: 'Shelf',
      value: .5,
      onChanged: disabled ? null : (_) {},
    ),
  ),
  _Part(
    'Link',
    {WidgetState.disabled},
    (disabled, error) =>
        ComicLink(const Text('Shelf'), onPressed: disabled ? null : () {}),
  ),
  _Part(
    'ToggleGroup',
    {WidgetState.disabled},
    (disabled, error) => ComicToggleGroup<int>(
      values: [1, 2],
      selected: {1},
      onSelectionChanged: disabled ? null : (_) {},
      labelOf: (v) => 'Shelf $v',
      semanticLabel: 'Sample',
    ),
  ),
  _Part(
    'SplitButton',
    {WidgetState.disabled},
    (disabled, error) => ComicSplitButton(
      const Text('Shelf'),
      onPressed: disabled ? null : () {},
      actions: [
        ComicSplitAction('Shelf', onPressed: () {}),
        ComicSplitAction('Desk', onPressed: () {}),
      ],
    ),
  ),
  _Part(
    'PasswordField',
    {WidgetState.disabled, WidgetState.error},
    (disabled, error) => ComicPasswordField(
      labelText: 'Collection',
      errorText: error ? 'Invalid' : null,
      enabled: !disabled,
      onChanged: (_) {},
    ),
  ),
  _Part(
    'InputGroup',
    {WidgetState.disabled, WidgetState.error},
    (disabled, error) => ComicInputGroup(
      labelText: 'Collection',
      errorText: error ? 'Invalid' : null,
      enabled: !disabled,
      onChanged: (_) {},
    ),
  ),
  _Part(
    'MultiSelect',
    {WidgetState.disabled, WidgetState.error},
    (disabled, error) => ComicMultiSelect<int>(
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
    'RangeSlider',
    {WidgetState.disabled},
    (disabled, error) => ComicRangeSlider(
      label: 'Shelf',
      values: const RawRangeValues(.25, .75),
      onChanged: disabled ? null : (_) {},
    ),
  ),
  _Part(
    'DateRangePicker',
    {WidgetState.disabled},
    (disabled, error) => ComicDateRangePicker(
      firstDate: DateTime(2026, 1, 1),
      lastDate: DateTime(2026, 12, 31),
      onChanged: disabled ? null : (_) {},
    ),
  ),
  _Part(
    'WheelPicker',
    {WidgetState.disabled},
    (disabled, error) => ComicWheelPicker<int>(
      semanticLabel: 'Sample',
      values: [1, 2],
      value: 1,
      labelOf: (v) => 'Shelf $v',
      onChanged: disabled ? null : (_) {},
    ),
  ),
  _Part(
    'InputOtp',
    {WidgetState.disabled, WidgetState.error},
    (disabled, error) => ComicInputOtp(
      labelText: 'Collection',
      length: 4,
      onChanged: (_) {},
      errorText: error ? 'Invalid' : null,
      enabled: !disabled,
    ),
  ),
  _Part(
    'Reply.send',
    {WidgetState.disabled},
    (disabled, error) => ComicReply(
      person: ComicPerson.seeded('Ari'),
      onSend: disabled ? null : () {},
    ),
  ),
];
final _rows = <_Row>[
  _Row(
    'Menu.item',
    (disabled) => ComicMenu<int>(
      items: [
        const ComicMenuItem(3, 'First'),
        ComicMenuItem(1, 'Probe row', enabled: !disabled),
        const ComicMenuItem(2, 'Other'),
      ],
      onSelected: (_) {},
    ),
    tap: '',
    label: 'Probe row',
    day: false,
  ),
  _Row(
    'Select.item',
    (disabled) => ComicSelect<int>(
      options: [
        const ComicSelectOption<int>(1, 'Current'),
        ComicSelectOption<int>(2, 'Probe row', enabled: !disabled),
        const ComicSelectOption<int>(3, 'Last'),
      ],
      value: 1,
      onChanged: (_) {},
    ),
    tap: 'Current',
    label: 'Probe row',
    day: false,
  ),
  _Row(
    'Combobox.item',
    (disabled) => ComicCombobox<String>(
      options: const ['Probe row', 'Other'],
      isOptionEnabled: (v) => !disabled || v != 'Probe row',
      onSelected: (_) {},
      displayStringForOption: (v) => v,
    ),
    tap: 'editor',
    label: 'Probe row',
    day: false,
  ),
  _Row(
    'MultiSelect.item',
    (disabled) => ComicMultiSelect<String>(
      options: const ['Probe row', 'Other'],
      isOptionEnabled: (v) => !disabled || v != 'Probe row',
      values: const [],
      onChanged: (_) {},
      displayStringForOption: (v) => v,
    ),
    tap: 'editor',
    label: 'Probe row',
    day: false,
  ),
  _Row(
    'RadioGroup.item',
    (disabled) => ComicRadioGroup<int>(
      labelText: 'Pick one',
      options: [
        ComicRadio(1, 'Probe row', enabled: !disabled),
        const ComicRadio(2, 'Other'),
      ],
      groupValue: 2,
      onChanged: (_) {},
    ),
    tap: '',
    label: 'Probe row',
    day: false,
  ),
  _Row(
    'ToggleGroup.item',
    (disabled) => ComicToggleGroup<int>(
      values: const [1, 2],
      selected: const {2},
      labelOf: (v) => v == 1 ? 'Probe row' : 'Other',
      isEnabled: (v) => !disabled || v != 1,
      onSelectionChanged: (_) {},
    ),
    tap: '',
    label: 'Probe row',
    day: false,
  ),
  _Row(
    'ActionSheet.item',
    (disabled) => ComicActionSheet<int>(
      actions: [
        ComicSheetAction('Probe row', value: 1, enabled: !disabled),
        const ComicSheetAction('Other', value: 2),
      ],
      onSelected: (_) {},
    ),
    tap: '',
    label: 'Probe row',
    day: false,
  ),
  _Row(
    'Command.item',
    (disabled) => SizedBox(
      height: 420,
      child: ComicCommand(
        commands: [
          RawCommand(label: 'Other', onPressed: () {}),
          RawCommand(label: 'Probe row', enabled: !disabled, onPressed: () {}),
        ],
      ),
    ),
    tap: '',
  ),
  _Row(
    'ButtonGroup.item',
    (disabled) => ComicButtonGroup(
      items: [
        ComicButtonGroupItem('Probe row', onPressed: disabled ? null : () {}),
        ComicButtonGroupItem('Other', onPressed: () {}),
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
    var changedRimPixels = 0, fadedRimPixels = 0;
    for (var i = 0; i < plain.length; i += 4) {
      // Only compare the pixels belonging to the stateful outline. Adjacent enabled actions can take the app ink.
      var onOutline = false, moved = false, faded = false;
      for (var channel = 0; channel < 4; channel++) {
        onOutline |= plain[i + channel] != answered[i + channel];
        moved |= plain[i + channel] != otherPlain[i + channel];
        faded |= otherPlain[i + channel] != answered[i + channel];
      }
      if (onOutline && moved) {
        changedRimPixels++;
        if (faded) fadedRimPixels++;
      }
    }
    expect(
      changedRimPixels,
      state == WidgetState.error ? isZero : greaterThan(0),
      reason: state == WidgetState.error
          ? 'The error rim keeps its signal colour.'
          : 'The disabled rim responds to the app colour.',
    );
    if (state == WidgetState.disabled) {
      expect(
        fadedRimPixels,
        greaterThan(0),
        reason: 'The plain tint is faded. An explicit state answer prints its chosen colour.',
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
  for (final name in ['Button.filled', 'SendButton', 'SplitButton']) {
    testWidgets('$name fades its app rim against its own face', (t) async {
      const grey = Color(0xff808080),
          cyan = Color(0xff00a5fc),
          white = Color(0xffffffff),
          clear = Color(0x00000000);
      final part = _parts.firstWhere((part) => part.name == name);
      for (final night in [false, true]) {
        Future<double> faceContrast(bool disabled) async {
          final face = part.build(disabled, false);
          Future<Uint8List> capture(Color colour) => _capture(
            t,
            night,
            RawStyle(
              side: WidgetStateProperty.resolveWith(
                (states) => BorderSide(
                  width: 2,
                  color: !disabled || states.contains(WidgetState.disabled)
                      ? colour
                      : grey,
                ),
              ),
            ),
            face,
          );
          final rim = await _capture(
            t,
            night,
            const RawStyle(
              side: WidgetStatePropertyAll(BorderSide(width: 2, color: grey)),
            ),
            face,
          );
          final ground = await capture(clear),
              a = await capture(white),
              b = await capture(cyan);
          // White and cyan differ only slightly in green and blue. Their red channel locates fully covered rim pixels.
          var peak = 0;
          for (var i = 0; i < a.length; i += 4) {
            final delta = (a[i] - b[i]).abs();
            if (delta > peak) peak = delta;
          }
          expect(peak, greaterThan(0));
          Color pixel(Uint8List bytes, int i) => Color.fromARGB(
            bytes[i + 3],
            bytes[i],
            bytes[i + 1],
            bytes[i + 2],
          );
          final pairs = <(Color, Color), int>{};
          for (var i = 0; i < a.length; i += 4) {
            if ((a[i] - b[i]).abs() < peak - 1) continue;
            final pair = (pixel(rim, i), pixel(ground, i));
            pairs[pair] = (pairs[pair] ?? 0) + 1;
          }
          final (ink, paper) = pairs.entries
              .reduce((a, b) => a.value >= b.value ? a : b)
              .key;
          return RawPalette.contrastRatio(ink, paper);
        }

        final enabled = await faceContrast(false),
            disabled = await faceContrast(true);
        expect(
          disabled,
          lessThan(enabled),
          reason: 'The app rim must fade against the fill behind it.',
        );
      }
    });
  }

  for (final night in [false, true]) {
    testWidgets(
      'disabled checkbox has lower contrast than its enabled neighbour (${night ? "night" : "day"})',
      (t) async {
        const grey = Color(0xff808080);
        const style = RawStyle(
          side: WidgetStatePropertyAll(BorderSide(color: grey, width: 2)),
        );
        Future<Uint8List> checkbox(bool enabled) => _capture(
          t,
          night,
          style,
          ComicCheckbox(
            value: false,
            semanticLabel: 'Select',
            onChanged: enabled ? (_) {} : null,
          ),
        );
        final enabled = await checkbox(true);
        final disabled = await checkbox(false);
        final background = ComicThemeData.offset(
          night ? Brightness.dark : Brightness.light,
        ).colors.background;
        Color pixel(Uint8List bytes, int i) =>
            Color.fromARGB(bytes[i + 3], bytes[i], bytes[i + 1], bytes[i + 2]);
        final samples = <Color, int>{};
        for (var i = 0; i < enabled.length; i += 4) {
          if (pixel(enabled, i) != grey) continue;
          final ink = pixel(disabled, i);
          samples[ink] = (samples[ink] ?? 0) + 1;
        }
        expect(
          samples,
          isNotEmpty,
          reason: 'The enabled checkbox draws the app side.',
        );
        final rim = samples.entries
            .reduce((a, b) => a.value >= b.value ? a : b)
            .key;
        expect(
          RawPalette.contrastRatio(rim, background),
          lessThan(RawPalette.contrastRatio(grey, background)),
          reason:
              'The disabled rim ${rim.toARGB32().toRadixString(16)} must be quieter than the enabled grey rim.',
        );
      },
    );
  }

  for (final state in [WidgetState.error, WidgetState.disabled]) {
    testWidgets('an answering edge overrides a plain side in ${state.name}', (
      t,
    ) async {
      const grey = Color(0xff808080), blue = Color(0xff0759e6);
      final child = ComicTextField(
        enabled: state != WidgetState.disabled,
        errorText: state == WidgetState.error ? 'Missing' : null,
      );
      for (final night in [false, true]) {
        RawStyle style(
          Color ink, {
          bool answer = false,
          bool withSide = true,
        }) => RawStyle(
          side: withSide
              ? const WidgetStatePropertyAll(BorderSide(color: grey, width: 2))
              : null,
          sideColor: WidgetStateProperty.resolveWith(
            (states) => answer && !states.contains(state) ? grey : ink,
          ),
        );
        for (final withSide in [false, true]) {
          final native = await _capture(
            t,
            night,
            style(grey, withSide: withSide),
            child,
          );
          final plain = await _capture(
            t,
            night,
            style(blue, withSide: withSide),
            child,
          );
          final explicit = await _capture(
            t,
            night,
            style(blue, answer: true, withSide: withSide),
            child,
          );
          expect(
            listEquals(native, plain),
            state == WidgetState.error || withSide,
            reason: 'The plain side takes precedence. A plain edge alone changes the disabled tint.',
          );
          expect(
            listEquals(native, explicit),
            isFalse,
            reason: 'An explicit state edge takes precedence.',
          );
        }
      }
    });
  }

  testWidgets('a plain field side draws the published error ink at two pixels', (
    t,
  ) async {
    for (final night in [false, true]) {
      final theme = ComicThemeData.offset(
        night ? Brightness.dark : Brightness.light,
      );
      const field = ComicTextField(errorText: 'Missing');
      final expected = theme.colors.tones.danger;
      for (final style in <RawStyle?>[
        null,
        const RawStyle(
          side: WidgetStatePropertyAll(
            BorderSide(color: Color(0xff808080), width: 2),
          ),
        ),
      ]) {
        await t.pumpWidget(MaterialApp(home: _host(night, style, field)));
        await t.pump(const Duration(milliseconds: 700));
        final sides = <BorderSide>[
          for (final widget in t.widgetList<DecoratedBox>(
            find.descendant(
              of: find.byType(ComicTextField),
              matching: find.byType(DecoratedBox),
            ),
          ))
            if (widget.decoration case ShapeDecoration(
              shape: final OutlinedBorder shape,
            ))
              shape.side,
        ];
        expect(
          sides.any(
            (side) =>
                side.color == expected &&
                side.width == (style == null ? theme.borderWidth(2.5) : 2.0),
          ),
          isTrue,
          reason:
              'Expected ${expected.toARGB32().toRadixString(16)} at the requested error width.',
        );
      }
    }
    await t.pumpWidget(const SizedBox.shrink());
    await t.pumpAndSettle();
  });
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
