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
import 'input.dart';
import 'input_group.dart';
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
///   fields: [
///     RawFilterField.text('title', label: 'Title', valueOf: (Task task) => task.title),
///     RawFilterField.date('due', label: 'Due date', valueOf: (Task task) => task.due),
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
      rows: [
        for (final (i, label) in details.labels.indexed)
          _Row(
            label: label,
            onPressed: switch (details.onSelected) {
              final choose? => () => choose(i),
              null => null,
            },
          ),
      ],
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
  // More choices than these are found by typing.
  static const int choices = 12;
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
  Widget build(BuildContext context) {
    final field = details.field;
    final value = details.value;
    final onChanged = details.onChanged;
    final inRange = details.operator == RawFilterOperator.between;
    switch (field.kind) {
      case RawFilterKind.text:
        return _TextValue(details: details);
      case RawFilterKind.number:
        final range = value is (num?, num?) ? value : (null, null);
        return inRange
            ? _range(
                context,
                (label) => _number(label, range.$1, (a) => (a, range.$2)),
                (label) => _number(label, range.$2, (b) => (range.$1, b)),
              )
            : _number(field.label, value is num ? value : null, (a) => a);
      case RawFilterKind.money:
        final range = value is (RawMoney?, RawMoney?) ? value : (null, null);
        return inRange
            ? _range(
                context,
                (label) => _money(label, range.$1, (a) => (a, range.$2)),
                (label) => _money(label, range.$2, (b) => (range.$1, b)),
              )
            : _money(field.label, value is RawMoney ? value : null, (a) => a);
      case RawFilterKind.date:
        return details.isInPanel
            ? _DateField(details: details, currentDate: currentDate)
            : _Dates(
                details: details,
                currentDate: currentDate,
                isBeside: !inSheet,
              );
      case RawFilterKind.choice || RawFilterKind.choices:
        return details.isInPanel ||
                field.search != null ||
                field.options.length > _FilterMetrics.choices
            ? MinimalMultiSelect<RawFilterOption>(
                semanticLabel: field.label,
                values: details.selectedOptions,
                options: field.options,
                search: field.search,
                debounceDuration: field.search == null
                    ? null
                    : const Duration(milliseconds: 250),
                displayStringForOption: (option) => option.label,
                onChanged: details.onOptionsChanged,
              )
            : _choices(field);
      case RawFilterKind.yesNo:
        return MinimalRadioGroup<bool>(
          semanticLabel: field.label,
          direction: Axis.horizontal,
          value: value is bool ? value : null,
          onChanged: onChanged,
          options: [
            MinimalRadioOption(
              value: true,
              label: Text(details.words.yesLabel),
            ),
            MinimalRadioOption(
              value: false,
              label: Text(details.words.noLabel),
            ),
          ],
        );
    }
  }

  Widget _range(
    BuildContext context,
    Widget Function(String label) first,
    Widget Function(String label) last,
  ) {
    final words = RawWidgetsLocalizations.of(context);
    final name = details.field.label;
    return Row(
      spacing: MinimalSpacing.s8,
      children: [
        Expanded(child: first('$name, ${words.rangeSliderStartLabel}')),
        ExcludeSemantics(
          child: Text(
            '–',
            style: context.minimalTheme.body.c(
              context.minimalTheme.mutedForeground,
            ),
          ),
        ),
        Expanded(child: last('$name, ${words.rangeSliderEndLabel}')),
      ],
    );
  }

  Widget _number(
    String label,
    num? value,
    Object? Function(num? number) changed,
  ) {
    final onChanged = details.onChanged;
    final set = onChanged == null
        ? null
        : (double? number) => onChanged(
            changed(
              number != null && number == number.truncateToDouble()
                  ? number.toInt()
                  : number,
            ),
          );
    return RawNumberField(
      semanticLabel: label,
      value: value?.toDouble(),
      fractionDigits: _decimals,
      onChanged: set,
      layoutBuilder: (context, field, _, _) => field,
      buttonBuilder: (context, button) => const SizedBox.shrink(),
      fieldBuilder: (context, field) => _NumberEntry(
        field: field,
        // At every key, as the other values. The number field itself waits
        // for Enter.
        onChanged: set == null
            ? null
            : (text) {
                final number = RawWidgetsLocalizations.of(context)
                    .parseDecimal(text.trim());
                if (number == null && text.trim().isNotEmpty) return;
                set(
                  number == null
                      ? null
                      : double.parse(number.toStringAsFixed(_decimals)),
                );
              },
        onSubmitted: details.onSubmitted,
      ),
    );
  }

  static const int _decimals = 3;

  Widget _money(
    String label,
    RawMoney? value,
    Object? Function(RawMoney? amount) changed,
  ) => RawMoneyField(
    value: value,
    currencies: [details.field.currency!],
    onChanged: switch (details.onChanged) {
      final onChanged? => (amount) => onChanged(changed(amount)),
      null => null,
    },
    fieldBuilder: (context, field) => Semantics(
      label: '$label, ${field.currency}',
      child: MinimalInputGroup(
        controller: field.controller,
        focusNode: field.focusNode,
        keyboardType: field.keyboardType,
        inputFormatters: field.inputFormatters,
        enabled: details.onChanged != null,
        mono: true,
        prefixText: field.signFirst ? field.sign : null,
        suffixText: field.signFirst ? null : field.sign,
        onSubmitted: (_) => details.onSubmitted?.call(),
      ),
    ),
  );

  Widget _choices(RawFilterField<Object?> field) {
    final chosen = details.selectedOptions;
    final onChanged = details.onOptionsChanged;
    return _Hanging(
      child: _Rows(
        semanticLabel: field.label,
        rows: [
          for (final option in {...field.options, ...chosen})
            _Row(
              label: option.label,
              leading: option.leading,
              isCheckbox: true,
              isChosen: chosen.contains(option),
              onPressed: onChanged == null
                  ? null
                  : () => onChanged([
                      for (final other in chosen)
                        if (other != option) other,
                      if (!chosen.contains(option)) option,
                    ]),
            ),
        ],
      ),
    );
  }
}

class _TextValue extends StatefulWidget {
  const _TextValue({required this.details});

  final RawFilterValueDetails details;

  @override
  State<_TextValue> createState() => _TextValueState();
}

class _TextValueState extends State<_TextValue> {
  late final TextEditingController _text = TextEditingController(
    text: _valueOf(widget),
  );

  static String _valueOf(_TextValue widget) =>
      widget.details.value as String? ?? '';

  @override
  void didUpdateWidget(_TextValue old) {
    super.didUpdateWidget(old);
    final value = _valueOf(widget);
    if (value != _valueOf(old) && value != _text.text) _text.text = value;
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MinimalTextField(
    controller: _text,
    enabled: widget.details.onChanged != null,
    onChanged: (text) =>
        widget.details.onChanged?.call(text.isEmpty ? null : text),
    onSubmitted: (_) => widget.details.onSubmitted?.call(),
    fieldBuilder: (field) =>
        Semantics(label: widget.details.field.label, child: field),
  );
}

// A text field for a number. The number field round it says its name and its
// value to a screen reader, so it has neither.
class _NumberEntry extends StatelessWidget {
  const _NumberEntry({
    required this.field,
    required this.onChanged,
    required this.onSubmitted,
  });

  final RawNumberFieldDetails field;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final enabled = onChanged != null;
    final so = RawStyleOf([t.components.textField], field.states);
    final shape = so.outlineOr(t, RawCorner.small, t.shapes.small);
    final isWrong = field.states.contains(WidgetState.error);
    final height = minimalGrownHeight(
      context,
      t.density.height(MinimalChromeMetrics.control),
    );
    return MinimalTextFieldFrame(
      focusNode: field.focusNode,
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
            shown: field.states.contains(WidgetState.focused),
            invalid: isWrong,
            shape: shape,
          ),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            widthFactor: 1,
            heightFactor: 1,
            child: minimalCapLabel(text),
          ),
        ),
      ),
      child: MinimalBareTextField(
        controller: field.controller,
        focusNode: field.focusNode,
        keyboardType: field.keyboardType,
        inputFormatters: field.inputFormatters,
        enabled: enabled,
        onChanged: onChanged,
        onEditingComplete: () {
          field.onEditingComplete();
          onSubmitted?.call();
        },
        style: so.text(t.monoValue, enabled ? t.foreground : t.mutedForeground),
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
    final value = details.value;
    final chosen = value is RawFilterDate ? value : null;
    final days = chosen?.rangeOn(today);
    final calendar = MinimalCalendar(
      firstDate: DateTime(today.year - 100),
      lastDate: DateTime(today.year + 100, 12, 31),
      currentDate: today,
      value: days != null && days.start == days.end ? days.start : null,
      onChanged: switch (details.onChanged) {
        final onChanged? => (day) => onChanged(RawFilterDate.day(day)),
        null => null,
      },
    );
    bool isDay(RawFilterDate date) {
      final days = date.rangeOn(today);
      return days.start == days.end;
    }

    final dates = details.dates;
    VoidCallback? choose(RawFilterDate date) => switch (details.onChanged) {
      final onChanged? => () => onChanged(date),
      null => null,
    };
    if (!isBeside) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: MinimalSpacing.s8,
        children: [
          // The single days, and below them the longer times.
          for (final single in [true, false])
            MinimalEdgeFade(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  spacing: MinimalSpacing.s8,
                  children: [
                    for (final date in dates)
                      if (isDay(date) == single)
                        _ShownWhenChosen(
                          isChosen: date == chosen,
                          child: MinimalChip(
                            Text(details.words.dateTitle(date)),
                            selected: date == chosen,
                            onPressed: choose(date),
                          ),
                        ),
                  ],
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
                  rows: [
                    for (final (i, date) in dates.indexed)
                      _Row(
                        label: details.words.dateTitle(date),
                        isChosen: date == chosen,
                        // A line between single days and longer times.
                        startsGroup:
                            i > 0 && isDay(date) != isDay(dates[i - 1]),
                        onPressed: choose(date),
                      ),
                  ],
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

@immutable
class _Row {
  const _Row({
    required this.label,
    required this.onPressed,
    this.leading,
    this.isCheckbox = false,
    this.isChosen = false,
    this.startsGroup = false,
  });

  final String label;
  final Widget? leading;
  final bool isCheckbox;
  final bool isChosen;
  final bool startsGroup;
  final VoidCallback? onPressed;
}

// The rows of a list in a popover or a sheet. Tab reaches it once, the arrow
// keys move in it, and letters go to a row.
class _Rows extends StatefulWidget {
  const _Rows({required this.semanticLabel, required this.rows});

  final String semanticLabel;
  final List<_Row> rows;

  @override
  State<_Rows> createState() => _RowsState();
}

class _RowsState extends State<_Rows> {
  final List<FocusNode> _nodes = [];

  @override
  void dispose() {
    for (final node in _nodes) {
      node.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    while (_nodes.length < widget.rows.length) {
      _nodes.add(FocusNode(debugLabel: 'MinimalFilterEditor row'));
    }
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: widget.semanticLabel,
      child: RawRovingFocusGroup(
        orientation: Axis.vertical,
        child: RawTypeToFind(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, row) in widget.rows.indexed) ...[
                if (row.startsGroup)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: MinimalSpacing.s4,
                    ),
                    child: Container(height: t.hairline, color: t.border),
                  ),
                RawRovingFocusItem(
                  focusNode: _nodes[i],
                  selected: !row.isCheckbox && row.isChosen,
                  child: _ShownWhenChosen(
                    isChosen: row.isChosen && !row.isCheckbox,
                    child: RawTapTargetPadding(child: _button(_nodes[i], row)),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _button(FocusNode node, _Row row) {
    final leading = row.leading;
    return RawButton(
      focusNode: node,
      onPressed: row.onPressed,
      semanticLabel: row.label,
      role: row.isCheckbox ? RawButtonRole.checkbox : RawButtonRole.button,
      checked: row.isCheckbox ? row.isChosen : null,
      semanticSelected: row.isChosen && !row.isCheckbox ? true : null,
      mouseCursor: SystemMouseCursors.basic,
      builder: (context, states, _) => MinimalKitRow(
        states: states,
        label: Text(row.label),
        leading: !row.isCheckbox && leading == null
            ? null
            : ExcludeSemantics(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: MinimalSpacing.s8,
                  children: [
                    if (row.isCheckbox) MinimalCheckMark(value: row.isChosen),
                    ?leading,
                  ],
                ),
              ),
        checked: row.isChosen && !row.isCheckbox,
        ring: true,
      ),
    );
  }
}

// Scrolls to [child] at the start, when it is the chosen one.
class _ShownWhenChosen extends StatefulWidget {
  const _ShownWhenChosen({required this.isChosen, required this.child});

  final bool isChosen;
  final Widget child;

  @override
  State<_ShownWhenChosen> createState() => _ShownWhenChosenState();
}

class _ShownWhenChosenState extends State<_ShownWhenChosen> {
  @override
  void initState() {
    super.initState();
    if (!widget.isChosen) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      // Only the list around it, not the popover or the sheet.
      Scrollable.maybeOf(context)?.position
          .ensureVisible(context.findRenderObject()!, alignment: 0.5);
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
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
