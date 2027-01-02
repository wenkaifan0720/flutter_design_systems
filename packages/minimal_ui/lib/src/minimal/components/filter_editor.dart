/// Conditions that people put together, as a bar or as a panel.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:ui_core/ui_core.dart';

import '../chrome_metrics.dart';
import '../glyphs.dart';
import '../helpers/cap_label.dart';
import '../helpers/controls.dart';
import '../helpers/edge_fade.dart';
import '../helpers/give_way_row.dart';
import '../helpers/kit_paint.dart';
import '../helpers/month_grid.dart';
import '../helpers/text_field_frame.dart';
import '../helpers/text_entry.dart';
import '../helpers/tap_band.dart';
import '../helpers/field.dart';
import '../helpers/styled.dart';
import '../localizations.dart';
import '../theme.dart';
import 'button.dart';
import 'calendar.dart';
import 'check.dart';
import 'chip.dart';
import 'combobox.dart';
import 'icon_button.dart';
import 'menu.dart';
import 'pressable.dart';
import 'radio.dart';
import 'sheet.dart';

export 'package:ui_core/ui_core.dart'
    show
        RawFilter,
        RawFilterCondition,
        RawFilterDate,
        RawFilterField,
        RawFilterGroup,
        RawFilterKind,
        RawFilterOperator,
        RawFilterOption,
        RawFilterWords,
        RawMoney;

/// Lets people put conditions together, such as "Due date: before Friday", to
/// see only the rows of your app that they ask for.
///
/// Each condition is a chip, which opens to be changed. On a phone it opens in
/// a sheet.
///
/// ```dart
/// MinimalFilterEditor(
///   fields: <RawFilterField<Task>>[
///     RawFilterField.text('title', label: 'Title', valueOf: (task) => task.title),
///     RawFilterField.date('due', label: 'Due date', valueOf: (task) => task.due),
///   ],
///   filter: filter,
///   onChanged: (next) => setState(() => filter = next),
/// )
/// ```
///
/// Then show `tasks.where(filter.matcher(fields))`.
class MinimalFilterEditor extends StatelessWidget {
  /// A bar with a chip for each condition of [filter].
  const MinimalFilterEditor({
    super.key,
    required this.fields,
    required this.filter,
    required this.onChanged,
    this.currentDate,
    this.words,
    this.semanticLabel,
  }) : _isPanel = false;

  /// A panel with the conditions open below each other, and groups of them, of
  /// which all or any count.
  const MinimalFilterEditor.panel({
    super.key,
    required this.fields,
    required this.filter,
    required this.onChanged,
    this.currentDate,
    this.words,
    this.semanticLabel,
  }) : _isPanel = true;

  final bool _isPanel;

  /// What people can ask, in the order they see it.
  final List<RawFilterField<Object?>> fields;

  /// The filter. Start with `RawFilterGroup.all([])`.
  final RawFilterGroup filter;

  /// Called with the new filter at each change, once a condition is whole; null
  /// disables it.
  final ValueChanged<RawFilterGroup>? onChanged;

  /// The day marked as today; null uses the device's date.
  final DateTime? currentDate;

  /// The texts; null uses those of the app's language.
  final RawFilterWords? words;

  /// The name for a screen reader; "Filters" when null.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final inSheet = MinimalLayout.isCompact(context);
    const placement = RawPopoverPlacement(
      gap: MinimalSpacing.s4,
      matchAnchorWidth: false,
      fit: RawPopoverFit.whole,
    );
    Widget value(BuildContext context, RawFilterValueDetails details) =>
        _Value(details: details, currentDate: currentDate, inSheet: inSheet);
    Widget fieldList(BuildContext context, RawFilterSelectDetails details) =>
        _fields(context, details, inSheet);
    Widget condition(BuildContext context, RawFilterConditionDetails details) =>
        _Condition(details: details, inSheet: inSheet);
    return _isPanel
        ? RawFilterEditor.panel(
            fields: fields,
            filter: filter,
            onChanged: onChanged,
            addButtonBuilder: _addButton,
            fieldsBuilder: fieldList,
            conditionBuilder: condition,
            selectBuilder: _select,
            valueBuilder: value,
            groupBuilder: _group,
            surfaceBuilder: _surface,
            placement: placement,
            routeBuilder: inSheet ? _sheet : null,
            useRootNavigator: true,
            words: words,
            semanticLabel: semanticLabel,
          )
        : RawFilterEditor(
            fields: fields,
            filter: filter,
            onChanged: onChanged,
            chipBuilder: _chip,
            addButtonBuilder: _addButton,
            fieldsBuilder: fieldList,
            conditionBuilder: condition,
            selectBuilder: _select,
            valueBuilder: value,
            groupBuilder: _group,
            layoutBuilder: _bar,
            surfaceBuilder: _surface,
            placement: placement,
            routeBuilder: inSheet ? _sheet : null,
            useRootNavigator: true,
            words: words,
            semanticLabel: semanticLabel,
          );
  }

  static Widget _bar(BuildContext context, List<Widget> chips, Widget add) =>
      MinimalChipRow(children: [...chips, add]);

  static Widget _chip(BuildContext context, RawFilterChipDetails details) =>
      _FilterChip(details: details);

  static Widget _addButton(BuildContext context, RawFilterAddDetails details) =>
      RawOpener(
        isOpen: details.isGroup ? null : details.isOpen,
        child: MinimalButton(
          variant: MinimalButtonVariant.ghost,
          size: MinimalButtonSize.small,
          icon: const MinimalGlyph(RawGlyph.add),
          focusNode: details.focusNode,
          onPressed: details.onPressed,
          child: Text(details.label),
        ),
      );

  static Widget _fields(
    BuildContext context,
    RawFilterSelectDetails details,
    bool inSheet,
  ) {
    final rows = _Rows(
      semanticLabel: details.semanticLabel,
      rows: details.rows,
    );
    return inSheet
        ? _Hanging(child: rows)
        : Container(
            width: _FilterMetrics.fields,
            padding: const EdgeInsets.all(MinimalSpacing.s4),
            child: rows,
          );
  }

  static Widget _select(BuildContext context, RawFilterSelectDetails details) =>
      _Select(details: details);

  static Widget _group(BuildContext context, RawFilterGroupDetails details) =>
      _Group(details: details);

  static Widget _surface(
    BuildContext context,
    RawPopoverInfo info,
    Widget child,
  ) => minimalKitPresence(
    context,
    info,
    MinimalKitPanel(
      maxHeight: info.maxSize.height,
      child: SingleChildScrollView(primary: false, child: child),
    ),
  );

  static Route<Object?> _sheet(
    BuildContext context,
    Widget child,
    String semanticLabel,
  ) => minimalBottomSheetRoute(
    context,
    title: Text(RawWidgetsLocalizations.of(context).filtersButtonLabel),
    semanticLabel: semanticLabel,
    builder: (context) => child,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<RawFilterField<Object?>>('fields', fields))
      ..add(DiagnosticsProperty<RawFilterGroup>('filter', filter))
      ..add(FlagProperty('panel', value: _isPanel, ifTrue: 'panel'))
      ..add(
        ObjectFlagProperty<ValueChanged<RawFilterGroup>>.has(
          'onChanged',
          onChanged,
        ),
      )
      ..add(
        DiagnosticsProperty<DateTime>(
          'currentDate',
          currentDate,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<RawFilterWords>('words', words, defaultValue: null),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

abstract final class _FilterMetrics {
  // The width of the list of fields, as a menu's.
  static const double fields = 232;
  // The width of a popover with a value to type or to choose.
  static const double popover = 320;
  // The widths of the field and the operator in a row of a panel.
  static const double field = 148;
  static const double operator = 148;
  // From here on the three parts of a condition stand in one row.
  static const double row = 540;
  // The names of the dates beside the calendar.
  static const double names = 168;
  static const double remove = 18;
}

// A condition in the bar. The remove key lies over the end of the chip, so that
// each is a button of its own.
class _FilterChip extends StatelessWidget {
  const _FilterChip({required this.details});

  final RawFilterChipDetails details;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final enabled = details.onPressed != null;
    final so = RawStyleOf(
      [t.components.chip],
      {if (!enabled) WidgetState.disabled},
    );
    final shape = so.outline(t, RawCorner.full);
    const key = _FilterMetrics.remove + 2 * MinimalSpacing.s4;
    return Stack(
      children: [
        RawOpener(
          isOpen: details.isOpen,
          child: MinimalPressable(
            focusNode: details.focusNode,
            onPressed: details.onPressed,
            enabled: enabled,
            shape: shape,
            style: so.press,
            child: Container(
              constraints: BoxConstraints(
                minHeight: minimalGrownHeight(
                  context,
                  t.density.height(MinimalChromeMetrics.controlSm),
                ),
              ),
              padding: const EdgeInsetsDirectional.only(
                start: MinimalControlMetrics.pillPad,
                end: key,
              ),
              decoration: minimalFrame(
                shape,
                fill: so.backgroundColor ?? t.card,
                side: so.borderSide(
                  details.isOpen ? t.ring : t.border,
                  t.borderWidth,
                ),
                shadows: so.lift(t, null),
              ),
              child: Align(
                widthFactor: 1,
                heightFactor: 1,
                child: minimalCapLabel(
                  Text(
                    details.label,
                    style: so.text(
                      t.control.copyWith(
                        fontSize: MinimalControlMetrics.pillLabel,
                      ),
                      t.foreground,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ),
          ),
        ),
        PositionedDirectional(
          end: 0,
          top: 0,
          bottom: 0,
          width: key,
          // By keys, Delete on the chip does it.
          child: ExcludeFocus(
            child: RawButton(
              onPressed: details.onDeleted,
              semanticLabel: details.deleteLabel,
              mouseCursor: SystemMouseCursors.basic,
              builder: (context, states, _) => Center(
                child: Opacity(
                  opacity: enabled ? 1 : t.disabledOpacity,
                  child: Container(
                    width: _FilterMetrics.remove,
                    height: _FilterMetrics.remove,
                    foregroundDecoration: minimalStateLayer(
                      t,
                      const CircleBorder(),
                      states,
                    ),
                    child: MinimalGlyph(
                      RawGlyph.close,
                      size: MinimalIconSize.i14,
                      color: t.mutedForeground,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// The field, the operator, or whether all or any count: a small button that
// says what is chosen and opens a menu.
class _Select extends StatefulWidget {
  const _Select({required this.details});

  final RawFilterSelectDetails details;

  @override
  State<_Select> createState() => _SelectState();
}

class _SelectState extends State<_Select> {
  bool _isOpen = false;

  Future<void> _open() async {
    if (_isOpen) return;
    final details = widget.details;
    final box = context.findRenderObject()! as RenderBox;
    setState(() => _isOpen = true);
    await showMinimalMenu(
      context,
      anchor: box.localToGlobal(Offset.zero) & box.size,
      semanticLabel: details.semanticLabel,
      items: [
        for (final (i, label) in details.labels.indexed)
          MinimalMenuItem(
            label,
            selected: i == details.selected,
            onPressed: () => details.onSelected?.call(i),
          ),
      ],
    );
    if (mounted) setState(() => _isOpen = false);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final details = widget.details;
    final selected = details.selected;
    final enabled = details.onSelected != null;
    final label = selected == null ? '' : details.labels[selected];
    final shape = t.shapes.small;
    return RawSelectKeys(
      isOpen: _isOpen,
      onOpen: enabled ? _open : null,
      child: RawOpener(
        isOpen: _isOpen,
        child: MinimalPressable(
          onPressed: enabled ? _open : null,
          enabled: enabled,
          shape: shape,
          semanticLabel: '${details.semanticLabel}, $label',
          child: Container(
            constraints: BoxConstraints(
              minHeight: minimalGrownHeight(
                context,
                t.density.height(MinimalChromeMetrics.control),
              ),
            ),
            padding: const EdgeInsetsDirectional.only(
              start: MinimalChromeMetrics.fieldInset,
              end: MinimalSpacing.s8,
            ),
            decoration: minimalFrame(
              shape,
              fill: enabled ? t.card : t.sunken,
              side: minimalLineSide(_isOpen ? t.ring : t.border, t.borderWidth),
            ),
            child: ExcludeSemantics(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                spacing: MinimalSpacing.s8,
                children: [
                  Flexible(
                    child: minimalCapLabel(
                      Text(
                        label,
                        style: t.control.c(t.foreground),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  MinimalGlyph(
                    RawGlyph.expand,
                    size: MinimalIconSize.i14,
                    color: t.textTertiary,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Condition extends StatelessWidget {
  const _Condition({required this.details, required this.inSheet});

  final RawFilterConditionDetails details;
  final bool inSheet;

  @override
  Widget build(BuildContext context) {
    final delete = MinimalIconButton(
      const MinimalIcon(LucideIcons.trash2),
      variant: MinimalIconButtonVariant.ghost,
      semanticLabel: details.deleteLabel,
      onPressed: details.onDeleted,
    );
    if (details.isInPanel) {
      return LayoutBuilder(
        builder: (context, box) {
          final scale = MediaQuery.textScalerOf(context).scale(1);
          return box.maxWidth < _FilterMetrics.row * scale
              ? _stacked(delete)
              : _inRow(delete, scale);
        },
      );
    }
    if (inSheet) {
      // Away from the cross that closes the sheet.
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: MinimalSpacing.s16,
        children: [
          _stacked(null),
          MinimalButton(
            variant: MinimalButtonVariant.secondary,
            icon: const MinimalIcon(LucideIcons.trash2),
            onPressed: details.onDeleted,
            child: Text(MinimalLocalizations.of(context).remove),
          ),
        ],
      );
    }
    return Padding(
      padding: const EdgeInsets.all(MinimalSpacing.s12),
      child: SizedBox(
        width: details.kind == RawFilterKind.date && details.value != null
            ? _Dates.widthOf(context)
            : _FilterMetrics.popover,
        child: _stacked(delete),
      ),
    );
  }

  Widget _inRow(Widget delete, double scale) {
    Widget sized(Widget part) => identical(part, details.value)
        ? Expanded(child: part)
        : SizedBox(
            width:
                scale *
                (identical(part, details.field)
                    ? _FilterMetrics.field
                    : _FilterMetrics.operator),
            child: part,
          );
    return Row(
      spacing: MinimalSpacing.s8,
      children: [
        for (final part in details.parts) sized(part),
        if (details.value == null) const Spacer(),
        delete,
      ],
    );
  }

  // The value in a line of its own, as wide as there is room.
  Widget _stacked(Widget? delete) {
    final value = details.value;
    final isLast = details.operatorComesLast && value != null;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: MinimalSpacing.s8,
      children: [
        Row(
          spacing: MinimalSpacing.s8,
          children: [
            Expanded(
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: MinimalGiveWayRow(
                  fixed: const {1},
                  children: [
                    details.field,
                    if (!isLast) ...[
                      const SizedBox(width: MinimalSpacing.s8),
                      details.operator,
                    ],
                  ],
                ),
              ),
            ),
            ?delete,
          ],
        ),
        if (value != null) SizedBox(width: double.infinity, child: value),
        if (isLast) details.operator,
      ],
    );
  }
}

class _Group extends StatelessWidget {
  const _Group({required this.details});

  final RawFilterGroupDetails details;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final isInner = details.level > 0;
    final group = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: MinimalSpacing.s12,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(child: details.match),
            if (isInner)
              MinimalIconButton(
                const MinimalIcon(LucideIcons.trash2),
                variant: MinimalIconButtonVariant.ghost,
                semanticLabel: details.deleteLabel,
                onPressed: details.onDeleted,
              ),
          ],
        ),
        ...details.children,
        Wrap(
          spacing: MinimalSpacing.s4,
          children: [details.addFilter, ?details.addGroup],
        ),
      ],
    );
    return isInner
        ? Container(
            padding: const EdgeInsets.all(MinimalSpacing.s12),
            decoration: minimalFrame(
              t.shapes.medium,
              side: minimalLineSide(t.border, t.hairline),
            ),
            child: group,
          )
        : group;
  }
}

// The control for a value, by what the field holds.
class _Value extends StatelessWidget {
  const _Value({
    required this.details,
    required this.currentDate,
    required this.inSheet,
  });

  final RawFilterValueDetails details;
  final DateTime? currentDate;
  final bool inSheet;

  @override
  Widget build(BuildContext context) => RawFilterValue(
    details: details,
    entryBuilder: (context, entry) => _Entry(entry: entry),
    rangeBuilder: (context, start, end) => Row(
      spacing: MinimalSpacing.s8,
      children: [
        Expanded(child: start),
        ExcludeSemantics(
          child: Text(
            '–',
            style: context.minimalTheme.body.c(
              context.minimalTheme.mutedForeground,
            ),
          ),
        ),
        Expanded(child: end),
      ],
    ),
    dateBuilder: (context) => details.isInPanel
        ? _DateField(details: details, currentDate: currentDate)
        : _Dates(
            details: details,
            currentDate: currentDate,
            isBeside: !inSheet,
          ),
    optionsBuilder: (context, rows) => _Hanging(
      child: _Rows(semanticLabel: details.field.label, rows: rows),
    ),
    searchBuilder: (context) => MinimalMultiSelect<RawFilterOption>(
      semanticLabel: details.field.label,
      values: details.selectedOptions,
      options: details.field.options,
      search: details.field.search,
      debounceDuration: details.field.search == null
          ? null
          : const Duration(milliseconds: 250),
      displayStringForOption: (option) => option.label,
      onChanged: details.onOptionsChanged,
    ),
    yesNoBuilder: (context, answers) => MinimalRadioGroup<int>(
      semanticLabel: answers.semanticLabel,
      direction: Axis.horizontal,
      value: answers.selected,
      onChanged: answers.onSelected,
      options: [
        for (final (i, label) in answers.labels.indexed)
          MinimalRadioOption(value: i, label: Text(label)),
      ],
    ),
  );
}

// A text field for words, a number or an amount, whose name is round it.
class _Entry extends StatelessWidget {
  const _Entry({required this.entry});

  final RawFilterEntryDetails entry;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final states = entry.states;
    final enabled = entry.enabled;
    final so = RawStyleOf([t.components.textField], states);
    final shape = so.outlineOr(t, RawCorner.small, t.shapes.small);
    final isWrong = states.contains(WidgetState.error);
    final height = minimalGrownHeight(
      context,
      t.density.height(MinimalChromeMetrics.control),
    );
    final style = so.text(
      entry.keyboardType == null ? t.body : t.monoValue,
      enabled ? t.foreground : t.mutedForeground,
    );
    final sign = entry.sign == null
        ? null
        : ExcludeSemantics(
            child: Text(
              entry.sign!,
              style: t.body.copyWith(
                fontSize: t.monoValue.fontSize,
                color: t.mutedForeground,
              ),
            ),
          );
    return MinimalTextFieldFrame(
      focusNode: entry.focusNode,
      frame: (text) => MinimalTapBand(
        childHeight: height,
        child: Container(
          constraints: BoxConstraints(minHeight: height),
          padding: EdgeInsetsDirectional.symmetric(
            horizontal: minimalFieldTextStart(context, null),
          ),
          decoration: minimalFrame(
            shape,
            fill: so.backgroundColor ?? (enabled ? t.card : t.sunken),
            side: so.borderSide(
              isWrong ? t.destructive : t.border,
              t.borderWidth,
            ),
          ),
          foregroundDecoration: minimalFocusEdge(
            t,
            shown: states.contains(WidgetState.focused),
            invalid: isWrong,
            shape: shape,
          ),
          child: Row(
            spacing: MinimalSpacing.s8,
            children: [
              if (entry.signFirst) ?sign,
              Expanded(child: minimalCapLabel(text)),
              if (!entry.signFirst) ?sign,
            ],
          ),
        ),
      ),
      child: MinimalBareTextField(
        controller: entry.controller,
        focusNode: entry.focusNode,
        keyboardType: entry.keyboardType,
        inputFormatters: entry.inputFormatters,
        enabled: enabled,
        onChanged: entry.onChanged,
        onEditingComplete: entry.onEditingComplete,
        style: style,
      ),
    );
  }
}

// The dates by their names, such as Friday or this week, and a calendar for any
// other day.
class _Dates extends StatelessWidget {
  const _Dates({
    required this.details,
    required this.currentDate,
    required this.isBeside,
  });

  final RawFilterValueDetails details;
  final DateTime? currentDate;

  // Whether the names stand beside the calendar, not above it.
  final bool isBeside;

  static double _monthOf(BuildContext context) =>
      7 *
      math.max(
        minimalTapTargetHeight(context),
        minimalGrownHeight(context, 36),
      );

  static double widthOf(BuildContext context) =>
      _FilterMetrics.names + MinimalSpacing.s12 + _monthOf(context);

  @override
  Widget build(BuildContext context) {
    final now = currentDate ?? DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final calendar = MinimalCalendar(
      firstDate: DateTime(today.year - 100),
      lastDate: DateTime(today.year + 100, 12, 31),
      currentDate: today,
      value: details.dayOn(today),
      onChanged: switch (details.onChanged) {
        final onChanged? => (day) => onChanged(RawFilterDate.day(day)),
        null => null,
      },
    );
    if (!isBeside) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: MinimalSpacing.s8,
        children: [
          // The single days, and below them the longer times.
          for (final dates in details.dateGroups)
            MinimalEdgeFade(
              child: RawFilterRows.chips(
                semanticLabel: details.field.label,
                rows: dates,
                chipBuilder: (context, row, node) => MinimalChip(
                  Text(row.label),
                  selected: row.isChosen,
                  focusNode: node,
                  onPressed: row.onPressed,
                ),
              ),
            ),
          MinimalWideMonth(child: calendar),
        ],
      );
    }
    // As tall as the calendar, whatever number of names there is.
    return Stack(
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.only(
            start: _FilterMetrics.names + MinimalSpacing.s12,
          ),
          child: calendar,
        ),
        PositionedDirectional(
          start: 0,
          top: 0,
          bottom: 0,
          width: _FilterMetrics.names,
          child: _Hanging(
            child: MinimalEdgeFade(
              axis: Axis.vertical,
              width: 32,
              child: SingleChildScrollView(
                primary: false,
                // The first name on the line of the month's, which is higher
                // than a row for a mouse.
                padding: EdgeInsets.only(
                  top: minimalTapTargetHeight(context) < MinimalSpacing.s40
                      ? MinimalSpacing.s4
                      : 0,
                ),
                child: _Rows(
                  semanticLabel: details.field.label,
                  rows: details.dateRows,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// A date in a row of a panel: a field that opens the dates.
class _DateField extends StatelessWidget {
  const _DateField({required this.details, required this.currentDate});

  final RawFilterValueDetails details;
  final DateTime? currentDate;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final value = details.value;
    final text = value is RawFilterDate ? details.words.dateLabel(value) : '';
    final enabled = details.onChanged != null;
    return RawPopover(
      semanticLabel: details.field.label,
      placement: const RawPopoverPlacement(
        gap: MinimalSpacing.s4,
        matchAnchorWidth: false,
        fit: RawPopoverFit.whole,
      ),
      anchorBuilder: (context, anchor) => MinimalPressable(
        onPressed: enabled ? anchor.toggle : null,
        enabled: enabled,
        shape: t.shapes.small,
        semanticLabel: text.isEmpty
            ? details.field.label
            : '${details.field.label}, $text',
        child: Container(
          constraints: BoxConstraints(
            minHeight: minimalGrownHeight(
              context,
              t.density.height(MinimalChromeMetrics.control),
            ),
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: MinimalChromeMetrics.fieldInset,
          ),
          decoration: minimalFrame(
            t.shapes.small,
            fill: enabled ? t.card : t.sunken,
            side: minimalLineSide(
              anchor.isOpen ? t.ring : t.border,
              t.borderWidth,
            ),
          ),
          child: ExcludeSemantics(
            child: Row(
              spacing: MinimalSpacing.s8,
              children: [
                Expanded(
                  child: minimalCapLabel(
                    Text(
                      text,
                      style: t.body.c(t.foreground),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                MinimalGlyph(
                  RawGlyph.calendar,
                  size: MinimalIconSize.i16,
                  color: t.textTertiary,
                ),
              ],
            ),
          ),
        ),
      ),
      overlayBuilder: (context, info) {
        final isBeside =
            info.maxSize.width >=
            _Dates.widthOf(context) + 2 * MinimalSpacing.s12;
        return MinimalFilterEditor._surface(
          context,
          info,
          Padding(
            padding: const EdgeInsets.all(MinimalSpacing.s12),
            child: SizedBox(
              width: isBeside
                  ? _Dates.widthOf(context)
                  : _Dates._monthOf(context),
              child: _Dates(
                details: details,
                currentDate: currentDate,
                isBeside: isBeside,
              ),
            ),
          ),
        );
      },
    );
  }
}

// The rows of a list in a popover or a sheet.
class _Rows extends StatelessWidget {
  const _Rows({required this.semanticLabel, required this.rows});

  final String semanticLabel;
  final List<RawFilterRow> rows;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    return RawFilterRows(
      semanticLabel: semanticLabel,
      rows: rows,
      mouseCursor: SystemMouseCursors.basic,
      separator: Padding(
        padding: const EdgeInsets.symmetric(vertical: MinimalSpacing.s4),
        child: Container(height: t.hairline, color: t.border),
      ),
      rowBuilder: (context, row, states) => MinimalKitRow(
        states: states,
        label: Text(row.label),
        leading: !row.isCheckbox && row.leading == null
            ? null
            : Row(
                mainAxisSize: MainAxisSize.min,
                spacing: MinimalSpacing.s8,
                children: [
                  if (row.isCheckbox) MinimalCheckMark(value: row.isChosen),
                  ?row.leading,
                ],
              ),
        checked: row.isChosen && !row.isCheckbox,
        ring: true,
      ),
    );
  }
}

// Rows whose texts and marks line up with the controls above them: the rows'
// own padding stands out at each side.
class _Hanging extends StatelessWidget {
  const _Hanging({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final width = box.maxWidth + 2 * MinimalSpacing.s8;
      return OverflowBox(
        fit: OverflowBoxFit.deferToChild,
        minWidth: width,
        maxWidth: width,
        child: child,
      );
    },
  );
}
