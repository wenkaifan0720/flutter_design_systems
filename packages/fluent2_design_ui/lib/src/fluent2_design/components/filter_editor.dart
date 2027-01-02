import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons.dart';
import '../parts/calendar.dart';
import '../parts/cap_label.dart';
import '../parts/hit_slop.dart';
import '../parts/measure.dart';
import '../parts/one_stop.dart';
import '../parts/rise.dart';
import '../parts/sizes.dart';
import '../parts/well.dart';
import '../parts/windows.dart';
import '../styled.dart';
import '../theme.dart';
import 'button/button.dart';
import 'date/date_picker.dart';
import 'dropdown/dropdown.dart';
import 'icon/icon.dart';
import 'input/field_core.dart';
import 'radio/radio.dart';
import 'sheet.dart';
import 'tag/tag.dart';
import 'tag_picker/tag_picker.dart';

/// Lets people put conditions together, such as "Due date: before Friday", to
/// see only the rows of your app that they ask for.
///
/// Each condition is a tag that opens to be changed, as the filters over a list
/// in the Azure portal. On a phone it opens in a sheet.
///
/// ```dart
/// Fluent2FilterEditor(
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
class Fluent2FilterEditor extends StatelessWidget {
  /// A bar with a tag for each condition of [filter].
  const Fluent2FilterEditor({
    super.key,
    required this.fields,
    required this.filter,
    required this.onChanged,
    this.today,
    this.words,
    this.semanticLabel,
  }) : _isPanel = false;

  /// A panel with the conditions open below each other, and groups of them, of
  /// which all or any count.
  const Fluent2FilterEditor.panel({
    super.key,
    required this.fields,
    required this.filter,
    required this.onChanged,
    this.today,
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

  /// The day marked as today; the device's date when null.
  final DateTime? today;

  /// The texts; those of the app's language when null.
  final RawFilterWords? words;

  /// The name for a screen reader; "Filters" when null.
  final String? semanticLabel;

  // As a select's list, it opens beside its tag or in a sheet.
  static bool _inSheet(BuildContext context) =>
      !Fluent2Layout.popsOver(context);

  @override
  Widget build(BuildContext context) {
    final inSheet = _inSheet(context);
    const placement = RawPopoverPlacement(
      gap: Fluent2Spacing.xs,
      matchAnchorWidth: false,
      fit: RawPopoverFit.whole,
    );
    Widget value(BuildContext context, RawFilterValueDetails details) =>
        _Value(details: details, today: today);
    Widget group(BuildContext context, RawFilterGroupDetails details) =>
        _Group(details: details, isOpened: !_isPanel && details.level == 0);
    return _isPanel
        ? RawFilterEditor.panel(
            fields: fields,
            filter: filter,
            onChanged: onChanged,
            addButtonBuilder: _add,
            fieldsBuilder: _fields,
            conditionBuilder: _condition,
            selectBuilder: _select,
            valueBuilder: value,
            groupBuilder: group,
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
            chipBuilder: _tag,
            addButtonBuilder: _add,
            fieldsBuilder: _fields,
            conditionBuilder: _condition,
            selectBuilder: _select,
            valueBuilder: value,
            groupBuilder: group,
            layoutBuilder: inSheet ? _line : null,
            surfaceBuilder: _surface,
            placement: placement,
            routeBuilder: inSheet ? _sheet : null,
            useRootNavigator: true,
            words: words,
            semanticLabel: semanticLabel,
          );
  }

  // A phone's bar is one line.
  static Widget _line(BuildContext context, List<Widget> tags, Widget add) =>
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(spacing: Fluent2Spacing.s, children: [...tags, add]),
      );

  static Widget _tag(BuildContext context, RawFilterChipDetails details) =>
      Fluent2OneStop(
        child: RawOpener(
          isOpen: details.isOpen,
          child: Fluent2InteractionTag(
            Text(details.label),
            appearance: Fluent2TagAppearance.brand,
            shape: _shape(context),
            focusNode: details.focusNode,
            onPressed: details.onPressed,
            onDeleted: details.onDeleted,
            deleteLabel: details.deleteLabel,
          ),
        ),
      );

  // Windows has no round controls.
  static Fluent2TagShape _shape(BuildContext context) =>
      fluent2OnWindows(context.fluent2Theme)
      ? Fluent2TagShape.rounded
      : Fluent2TagShape.circular;

  // In the bar it has no frame, below the conditions of a group it has one.
  static Widget _add(BuildContext context, RawFilterAddDetails details) =>
      RawOpener(
        isOpen: details.isGroup ? null : details.isOpen,
        child: Fluent2Button(
          appearance:
              details.isGroup ||
                  context.findAncestorWidgetOfExactType<_Group>() != null
              ? Fluent2ButtonAppearance.secondary
              : Fluent2ButtonAppearance.subtle,
          icon: const Fluent2Icon(Fluent2Icons.add),
          focusNode: details.focusNode,
          onPressed: details.onPressed,
          child: Text(details.label),
        ),
      );

  static Widget _fields(BuildContext context, RawFilterSelectDetails details) {
    final rows = _Rows(
      semanticLabel: details.semanticLabel,
      rows: details.rows,
      hasMarks: false,
    );
    return _inSheet(context)
        ? rows
        : ConstrainedBox(
            constraints: const BoxConstraints(minWidth: _Metrics.fields),
            child: IntrinsicWidth(
              child: Padding(
                padding: const EdgeInsets.all(Fluent2Spacing.xs),
                child: rows,
              ),
            ),
          );
  }

  static Widget _condition(
    BuildContext context,
    RawFilterConditionDetails details,
  ) => _Condition(details: details);

  static Widget _select(BuildContext context, RawFilterSelectDetails details) =>
      Fluent2Select<int>(
        semanticLabel: details.semanticLabel,
        options: [
          for (final (i, label) in details.labels.indexed)
            Fluent2Option(i, label),
        ],
        value: details.selected,
        onChanged: details.onSelected,
      );

  static Widget _surface(
    BuildContext context,
    RawPopoverInfo info,
    Widget child,
  ) => fluent2Rise(
    info.animation,
    info.side,
    ConstrainedBox(
      constraints: BoxConstraints(maxHeight: info.maxSize.height),
      child: Fluent2PopoverSurface(
        padding: EdgeInsets.zero,
        child: SingleChildScrollView(
          primary: false,
          child: Fluent2CalendarSurface(child: child),
        ),
      ),
    ),
  );

  static Route<Object?> _sheet(
    BuildContext context,
    Widget child,
    String semanticLabel,
  ) => fluent2SheetRoute<Object?>(
    context,
    title: semanticLabel,
    shell: (context) => Fluent2SheetShell(
      title: RawWidgetsLocalizations.of(context).filtersButtonLabel,
      safe: true,
      children: [Fluent2CalendarSurface(child: child)],
    ),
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
      ..add(DiagnosticsProperty<DateTime>('today', today, defaultValue: null))
      ..add(
        DiagnosticsProperty<RawFilterWords>('words', words, defaultValue: null),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

abstract final class _Metrics {
  // How much larger than usual the texts are, for widths that hold them.
  static double scaleOf(BuildContext context) =>
      MediaQuery.textScalerOf(context).scale(14) / 14;

  // The least width of the list of fields.
  static const double fields = 160;
  // The width of a popover with a value to type or to choose.
  static const double popover = 320;
  // The width of a popover with a group.
  static const double group = 640;
  // The widths of the field and the operator in a row of a panel.
  static const double part = 144;
  // From here on the three parts of a condition stand in one row.
  static const double row = 540;
  // The names of the dates beside the calendar.
  static const double names = 144;
  // The space round what a popover holds, and round rows with room of their own.
  static const double inset = Fluent2Spacing.l;
  static const double rows = inset - Fluent2Spacing.sNudge;
}

class _Condition extends StatelessWidget {
  const _Condition({required this.details});

  final RawFilterConditionDetails details;

  @override
  Widget build(BuildContext context) {
    final inSheet = Fluent2FilterEditor._inSheet(context);
    final delete = Fluent2IconButton(
      const Fluent2Icon(Fluent2Icons.delete),
      semanticLabel: details.deleteLabel,
      onPressed: details.onDeleted,
    );
    if (details.isInPanel) {
      return LayoutBuilder(
        builder: (context, box) {
          final scale = _Metrics.scaleOf(context);
          return inSheet || box.maxWidth < _Metrics.row * scale
              ? _stacked(delete)
              : _inRow(delete, scale);
        },
      );
    }
    if (inSheet) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Fluent2Spacing.l,
        children: [
          _stacked(null),
          Fluent2Button(
            expand: true,
            danger: true,
            onPressed: details.onDeleted,
            child: Text(
              RawWidgetsLocalizations.of(context).deleteButtonTooltip,
            ),
          ),
        ],
      );
    }
    return SizedBox(
      width: _hasDates
          ? _Dates.widthOf(context)
          : _Metrics.popover * _Metrics.scaleOf(context),
      child: _opened(context, delete),
    );
  }

  Widget _inRow(Widget delete, double scale) => Fluent2FieldRow(
    child: Row(
      spacing: Fluent2Spacing.s,
      children: [
        for (final part in details.parts)
          identical(part, details.value)
              ? Expanded(child: part)
              : SizedBox(width: scale * _Metrics.part, child: part),
        if (details.value == null) const Spacer(),
        delete,
      ],
    ),
  );

  bool get _hasDates =>
      details.kind == RawFilterKind.date && details.value != null;

  bool get _isLast => details.operatorComesLast && details.value != null;

  Widget _names(Widget? delete) => Row(
    spacing: Fluent2Spacing.s,
    children: [
      Expanded(child: details.field),
      if (!_isLast) Expanded(child: details.operator),
      ?delete,
    ],
  );

  Widget _stacked(Widget? delete) => Fluent2FormColumn(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Fluent2Spacing.s,
      children: [_names(delete), ?details.value, if (_isLast) details.operator],
    ),
  );

  // Alone in a popover.
  Widget _opened(BuildContext context, Widget delete) => Fluent2FormColumn(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.all(_Metrics.inset),
          child: _names(delete),
        ),
        ?details.value,
        if (_isLast)
          Container(
            padding: const EdgeInsets.all(_Metrics.inset)
                .copyWith(top: _hasDates ? null : 0),
            decoration: BoxDecoration(
              border: _hasDates ? Border(top: _Dates.lineOf(context)) : null,
            ),
            child: details.operator,
          ),
      ],
    ),
  );
}

class _Group extends StatelessWidget {
  const _Group({required this.details, required this.isOpened});

  final RawFilterGroupDetails details;

  // Whether it stands in a popover or a sheet, opened by a tag of the bar.
  final bool isOpened;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    final isInner = details.level > 0;
    final group = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: t.spacing.m,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(child: details.match),
            if (isInner)
              Fluent2IconButton(
                const Fluent2Icon(Fluent2Icons.delete),
                semanticLabel: details.deleteLabel,
                onPressed: details.onDeleted,
              ),
          ],
        ),
        ...details.children,
        Wrap(
          spacing: t.spacing.s,
          runSpacing: t.spacing.s,
          children: [details.addFilter, ?details.addGroup],
        ),
      ],
    );
    if (isInner) {
      // A card on Windows, a well elsewhere.
      final win = fluent2OnWindows(t) ? Fluent2WinColors.of(t) : null;
      final rim = win?.cardStrokeColorDefault ?? fluent2WellRim(t);
      return DecoratedBox(
        decoration: BoxDecoration(
          color: win?.cardBackgroundFillColorSecondary ?? fluent2Well(t),
          borderRadius: BorderRadius.circular(t.radiusMedium),
          border: rim == null ? null : Border.all(color: rim),
        ),
        child: Padding(padding: EdgeInsets.all(t.spacing.m), child: group),
      );
    }
    return !isOpened || Fluent2FilterEditor._inSheet(context)
        ? group
        : SizedBox(
            width: _Metrics.group * _Metrics.scaleOf(context),
            child: Padding(
              padding: const EdgeInsets.all(_Metrics.inset),
              child: group,
            ),
          );
  }
}

// The control for a value, by what the field holds.
class _Value extends StatelessWidget {
  const _Value({required this.details, required this.today});

  final RawFilterValueDetails details;
  final DateTime? today;

  static Fluent2Option<RawFilterOption> _option(RawFilterOption option) =>
      Fluent2Option(option, option.label, icon: option.leading);

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    // In a popover it stands clear of the edges; a sheet has room of its own.
    final isBare = details.isInPanel || Fluent2FilterEditor._inSheet(context);
    Widget inset(Widget child, [double side = _Metrics.inset]) => isBare
        ? child
        : Padding(
            padding: EdgeInsets.fromLTRB(side, 0, side, side),
            child: child,
          );
    return RawFilterValue(
      details: details,
      entryBuilder: (context, entry) =>
          details.operator == RawFilterOperator.between
          ? _Entry(entry: entry)
          : inset(_Entry(entry: entry)),
      rangeBuilder: (context, start, end) => inset(
        Row(
          spacing: t.spacing.s,
          children: [
            Expanded(child: start),
            ExcludeSemantics(
              child: Text('–', style: t.body1.c(t.colors.neutralForeground3)),
            ),
            Expanded(child: end),
          ],
        ),
      ),
      dateBuilder: (context) => details.isInPanel
          ? _DateField(details: details, today: today)
          : _Dates(
              details: details,
              today: today,
              isBeside: !Fluent2FilterEditor._inSheet(context),
            ),
      optionsBuilder: (context, rows) => inset(
        _Rows(semanticLabel: details.field.label, rows: rows),
        _Metrics.rows,
      ),
      searchBuilder: (context) => inset(
        Fluent2MultiSelect<RawFilterOption>(
          semanticLabel: details.field.label,
          options: [
            for (final option in details.field.options) _option(option),
          ],
          selected: details.selectedOptions,
          search: switch (details.field.search) {
            final search? => (query) async => [
              for (final option in await search(query)) _option(option),
            ],
            null => null,
          },
          debounceDuration: details.field.search == null
              ? null
              : const Duration(milliseconds: 250),
          onChanged: details.onOptionsChanged,
        ),
      ),
      yesNoBuilder: (context, answers) => inset(
        Fluent2HangingIndent(
          child: Fluent2RadioGroup<int>(
            layout: Fluent2RadioLayout.horizontal,
            options: [
              for (final (i, label) in answers.labels.indexed)
                Fluent2Radio(i, Text(label)),
            ],
            value: answers.selected,
            onChanged: answers.onSelected,
          ),
        ),
      ),
    );
  }
}

// A text field for words, a number or an amount, whose name is round it.
class _Entry extends StatelessWidget {
  const _Entry({required this.entry});

  final RawFilterEntryDetails entry;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    final c = t.colors;
    final m = Fluent2FieldMetrics.of(Fluent2InputSize.medium, t);
    final style = Fluent2FieldMetrics.typeOf(
      t,
      Fluent2InputSize.medium,
    ).merge(Fluent2StyleOf([t.textFieldTheme], const {}).textStyle);
    final sign = switch (entry.sign) {
      final sign? => ExcludeSemantics(
        child: fluent2CapCentred(
          Text(
            sign,
            style: style.c(
              entry.enabled
                  ? c.neutralForeground3
                  : c.neutralForegroundDisabled,
            ),
          ),
        ),
      ),
      null => null,
    };
    final isError = entry.states.contains(WidgetState.error);
    return Fluent2FieldFrame(
      appearance: Fluent2InputAppearance.outline,
      focused: entry.states.contains(WidgetState.focused),
      enabled: entry.enabled,
      invalid: isError,
      editable: true,
      minHeight: m.height,
      padding: EdgeInsets.symmetric(horizontal: m.combined),
      child: Row(
        spacing: t.spacing.xs,
        children: [
          if (entry.signFirst) ?sign,
          Expanded(
            child: Fluent2FieldEditor(
              controller: entry.controller,
              focusNode: entry.focusNode,
              enabled: entry.enabled,
              keyboardType: entry.keyboardType,
              inputFormatters: entry.inputFormatters,
              isError: isError,
              onChanged: entry.onChanged,
              onEditingComplete: entry.onEditingComplete,
              style: style.c(
                entry.enabled
                    ? c.neutralForeground1
                    : c.neutralForegroundDisabled,
              ),
            ),
          ),
          if (!entry.signFirst) ?sign,
        ],
      ),
    );
  }
}

// The dates by their names, such as Friday or this week, and a calendar for any
// other day.
class _Dates extends StatelessWidget {
  const _Dates({
    required this.details,
    required this.today,
    required this.isBeside,
    this.onChosen,
  });

  final RawFilterValueDetails details;
  final DateTime? today;

  // Whether the names stand beside the calendar, not above it.
  final bool isBeside;

  // Called after a date was chosen, to close what it is in.
  final VoidCallback? onChosen;

  // Round the calendar, which has room of its own on Windows.
  static double _roundOf(BuildContext context) =>
      fluent2OnWindows(context.fluent2Theme) ? 0 : Fluent2Spacing.m;

  static double calendarWidthOf(BuildContext context) =>
      fluent2CalendarWidth(context) + 2 * _roundOf(context);

  static double widthOf(BuildContext context) =>
      _namesOf(context) + 1 + calendarWidthOf(context);

  static double _namesOf(BuildContext context) =>
      _Metrics.names * _Metrics.scaleOf(context);

  // The line round the names and the calendar.
  static BorderSide lineOf(BuildContext context) {
    final t = context.fluent2Theme;
    return BorderSide(
      color: fluent2OnWindows(t)
          ? Fluent2WinColors.of(t).dividerStrokeColorDefault
          : t.colors.neutralStroke2,
      width: t.strokes.thin,
    );
  }

  List<RawFilterRow> _closing(List<RawFilterRow> rows) => onChosen == null
      ? rows
      : [
          for (final row in rows)
            RawFilterRow(
              label: row.label,
              isChosen: row.isChosen,
              startsGroup: row.startsGroup,
              onPressed: switch (row.onPressed) {
                final choose? => () {
                  choose();
                  onChosen!();
                },
                null => null,
              },
            ),
        ];

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    final now = today ?? DateTime.now();
    final day = DateTime(now.year, now.month, now.day);
    final calendar = Fluent2Calendar(
      firstDate: DateTime(day.year - 100),
      lastDate: DateTime(day.year + 100, 12, 31),
      today: day,
      value: details.dayOn(day),
      onChanged: switch (details.onChanged) {
        final onChanged? => (day) {
          onChanged(RawFilterDate.day(day));
          onChosen?.call();
        },
        null => null,
      },
    );
    if (!isBeside) {
      final inSheet = Fluent2FilterEditor._inSheet(context);
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: t.spacing.s,
        children: [
          // The single days, and below them the longer times.
          for (final dates in details.dateGroups)
            Padding(
              padding: inSheet
                  ? EdgeInsets.zero
                  : EdgeInsets.fromLTRB(t.spacing.m, t.spacing.s, 0, 0),
              child: RawFilterRows.chips(
                semanticLabel: details.field.label,
                rows: _closing(dates),
                chipBuilder: (context, row, node) => Fluent2InteractionTag(
                  Text(row.label),
                  selected: row.isChosen,
                  shape: Fluent2FilterEditor._shape(context),
                  focusNode: node,
                  onPressed: row.onPressed,
                ),
              ),
            ),
          Center(
            child: Padding(
              padding: inSheet
                  ? EdgeInsets.zero
                  : EdgeInsets.all(_roundOf(context)),
              child: calendar,
            ),
          ),
        ],
      );
    }
    final win = fluent2OnWindows(t);
    final side = lineOf(context);
    // As tall as the calendar, whatever number of names there is.
    return DecoratedBox(
      decoration: BoxDecoration(border: Border(top: side)),
      child: Stack(
        children: [
          Container(
            margin: EdgeInsetsDirectional.only(start: _namesOf(context)),
            padding: EdgeInsetsDirectional.only(start: t.strokes.thin),
            decoration: BoxDecoration(border: BorderDirectional(start: side)),
            child: Padding(
              padding: EdgeInsets.all(_roundOf(context)),
              child: calendar,
            ),
          ),
          PositionedDirectional(
            start: 0,
            top: 0,
            bottom: 0,
            width: _namesOf(context),
            child: SingleChildScrollView(
              primary: false,
              // The first name stands on the line of the month.
              padding: EdgeInsets.all(t.spacing.xs)
                  .copyWith(top: win ? t.spacing.l : t.spacing.s),
              child: _Rows(
                semanticLabel: details.field.label,
                rows: _closing(details.dateRows),
                // Windows marks a chosen row with a bar and a fill instead.
                hasMarks: !win,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// A date in a row of a panel: a field that opens the dates.
class _DateField extends StatelessWidget {
  const _DateField({required this.details, required this.today});

  final RawFilterValueDetails details;
  final DateTime? today;

  @override
  Widget build(BuildContext context) {
    final value = details.value;
    final text = value is RawFilterDate ? details.words.dateLabel(value) : '';
    if (Fluent2FilterEditor._inSheet(context)) {
      return _field(
        context,
        text,
        isOpen: false,
        onOpen: () => Navigator.of(context, rootNavigator: true).push(
          fluent2SheetRoute<void>(
            context,
            title: details.field.label,
            shell: (context) => Fluent2SheetShell(
              title: details.field.label,
              safe: true,
              children: [
                Fluent2CalendarSurface(
                  child: _Dates(
                    details: details,
                    today: today,
                    isBeside: false,
                    onChosen: () => Navigator.of(context).pop(),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }
    return RawPopover(
      semanticLabel: details.field.label,
      placement: const RawPopoverPlacement(
        gap: Fluent2Spacing.xs,
        matchAnchorWidth: false,
        fit: RawPopoverFit.whole,
      ),
      anchorBuilder: (context, anchor) =>
          _field(context, text, isOpen: anchor.isOpen, onOpen: anchor.toggle),
      overlayBuilder: (context, info) {
        final width = _Dates.widthOf(context);
        final isBeside = info.maxSize.width >= width;
        return Fluent2FilterEditor._surface(
          context,
          info,
          SizedBox(
            width: isBeside ? width : _Dates.calendarWidthOf(context),
            child: _Dates(
              details: details,
              today: today,
              isBeside: isBeside,
              onChosen: info.close,
            ),
          ),
        );
      },
    );
  }

  Widget _field(
    BuildContext context,
    String text, {
    required bool isOpen,
    required VoidCallback onOpen,
  }) {
    final t = context.fluent2Theme;
    final c = t.colors;
    final enabled = details.onChanged != null;
    final m = Fluent2FieldMetrics.of(Fluent2InputSize.medium, t);
    final look = Fluent2StyleOf([t.textFieldTheme], const {});
    return RawTapTargetPadding(
      minSize: fluent2TapArea(Fluent2Layout.minTapTargetOf(context), look),
      child: Fluent2FieldButton(
        onOpen: enabled ? onOpen : null,
        semanticLabel: details.field.label,
        value: text,
        expanded: isOpen,
        builder: (context, focused, pressed) => Fluent2FieldFrame(
          appearance: Fluent2InputAppearance.outline,
          focused: focused || isOpen,
          enabled: enabled,
          pressed: pressed,
          cursor: SystemMouseCursors.click,
          minHeight: m.height,
          padding: EdgeInsetsDirectional.only(start: m.combined, end: m.root),
          child: Row(
            spacing: m.gap,
            children: [
              Expanded(
                child: fluent2CapCentred(
                  Text(
                    text,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style:
                        Fluent2FieldMetrics.typeOf(t, Fluent2InputSize.medium)
                            .merge(look.textStyle)
                            .c(
                              enabled
                                  ? c.neutralForeground1
                                  : c.neutralForegroundDisabled,
                            ),
                  ),
                ),
              ),
              Icon(
                Fluent2Icons.calendarLtr,
                size: look.iconSize ?? m.glyph,
                color: enabled
                    ? c.neutralForeground3
                    : c.neutralForegroundDisabled,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// The rows of a list in a popover or a sheet.
class _Rows extends StatelessWidget {
  const _Rows({
    required this.semanticLabel,
    required this.rows,
    this.hasMarks = true,
  });

  final String semanticLabel;
  final List<RawFilterRow> rows;

  // Whether there is room for a check mark before the texts.
  final bool hasMarks;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    final hasIcons = rows.any((row) => row.leading != null);
    const start = Fluent2Spacing.mNudge;
    return RawFilterRows(
      semanticLabel: semanticLabel,
      rows: rows,
      separator: Padding(
        padding: EdgeInsets.symmetric(vertical: t.spacing.xs),
        child: SizedBox(
          height: t.strokes.thin,
          child: ColoredBox(color: t.colors.neutralStroke2),
        ),
      ),
      rowBuilder: (context, row, states) => Fluent2OptionSurface(
        label: row.label,
        selected: row.isChosen,
        states: states,
        icon: row.leading,
        multiselect: row.isCheckbox,
        columns: hasMarks
            ? null
            : (icon: start, label: start + (hasIcons ? 24 : 0)),
      ),
    );
  }
}
