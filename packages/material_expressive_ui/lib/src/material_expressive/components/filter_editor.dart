/// Filters that people put together.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../component_themes.dart';
import '../icons.dart';
import '../elevation.dart';
import '../glyphs.dart';
import '../internal/tokens/behavior.g.dart';
import '../internal/tokens/outlined_text_field_tokens.g.dart';
import '../parts/cap_label.dart';
import '../parts/entering.dart';
import '../parts/state_container.dart';
import '../parts/style_layers.dart';
import '../spacing.dart';
import '../theme.dart';
import 'buttons.dart';
import 'chips.dart';
import 'icon_buttons.dart';
import 'menus.dart';
import 'pickers.dart' show ExpressiveCalendar;
import 'select.dart';
import 'sheet.dart';
import 'text_editing.dart';
import 'text_fields.dart';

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
        RawMoney,
        RawOptionSearch;

/// Lets people put conditions together, such as "Due date: before Friday", to
/// see only the rows of your app that they ask for.
///
/// Each condition is a chip that opens to be changed. On a phone it opens in a
/// sheet.
///
/// ```dart
/// ExpressiveFilterEditor(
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
class ExpressiveFilterEditor extends StatelessWidget {
  /// A bar with a chip for each condition of [filter].
  const ExpressiveFilterEditor({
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
  const ExpressiveFilterEditor.panel({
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

  /// The day marked as today; the device's date when null.
  final DateTime? currentDate;

  /// The texts; those of the app's language when null.
  final RawFilterWords? words;

  /// The name for a screen reader; "Filters" when null.
  final String? semanticLabel;

  static bool _inSheet(BuildContext context) =>
      MediaQuery.sizeOf(context).width < 600;

  // As a menu of an ExpressiveMenuBar.
  static const _motion = RawMotion.spring(dampingRatio: 1, stiffness: 1400);

  static const _placement = RawPopoverPlacement(
    gap: ExpressiveSpacing.s4,
    margin: ExpressiveSpacing.s8,
    align: RawPopoverAlign.start,
    matchAnchorWidth: false,
    fit: RawPopoverFit.whole,
  );

  @override
  Widget build(BuildContext context) {
    final inSheet = _inSheet(context);
    Widget value(BuildContext context, RawFilterValueDetails details) =>
        _Value(details: details, currentDate: currentDate);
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
            placement: _placement,
            motion: _motion,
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
            addButtonBuilder: _add,
            fieldsBuilder: _fields,
            conditionBuilder: _condition,
            selectBuilder: _select,
            valueBuilder: value,
            groupBuilder: group,
            layoutBuilder: _bar,
            surfaceBuilder: _surface,
            placement: _placement,
            motion: _motion,
            routeBuilder: inSheet ? _sheet : null,
            useRootNavigator: true,
            words: words,
            semanticLabel: semanticLabel,
          );
  }

  // A phone's bar is one line.
  static Widget _bar(BuildContext context, List<Widget> chips, Widget add) =>
      ExpressiveChipRow(
        scrollable: _inSheet(context),
        children: [...chips, add],
      );

  // A condition in the bar. It counts, so it is filled as a filter that is on.
  static Widget _chip(BuildContext context, RawFilterChipDetails details) =>
      ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: _inSheet(context)
              ? MediaQuery.sizeOf(context).width - 2 * ExpressiveSpacing.s16
              : _Metrics.chip * _Metrics.scaleOf(context),
        ),
        child: RawOpener(
          isOpen: details.isOpen,
          child: ExpressiveChip.input(
            Text(details.label),
            selected: true,
            focusNode: details.focusNode,
            enabled: details.onPressed != null,
            onPressed: details.onPressed,
            onDeleted: details.onDeleted,
            deleteLabel: details.deleteLabel,
            style: details.isOpen ? _opened(context, isFilled: true) : null,
          ),
        ),
      );

  static Widget _add(BuildContext context, RawFilterAddDetails details) {
    final isOpen = !details.isGroup && details.isOpen;
    return RawOpener(
      isOpen: details.isGroup ? null : isOpen,
      child: ExpressiveChip.assist(
        Text(details.label),
        icon: const Icon(ExpressiveSymbols.add),
        focusNode: details.focusNode,
        enabled: details.onPressed != null,
        onPressed: details.onPressed,
        style: isOpen ? _opened(context, isFilled: false) : null,
      ),
    );
  }

  // A chip looks pressed as long as what it opened is open.
  static ExpressiveComponentThemeData _opened(
    BuildContext context, {
    required bool isFilled,
  }) {
    final t = context.expressiveTheme;
    final c = t.colors;
    final states = {if (isFilled) WidgetState.selected};
    final layer = t.stateLayers.layerOf(
      isFilled ? c.onSecondaryContainer : c.onSurface,
      const {WidgetState.pressed},
    );
    final own =
        t.chipTheme.backgroundColor?.resolve(states) ??
        (isFilled ? c.secondaryContainer : null);
    return ExpressiveComponentThemeData(
      backgroundColor: WidgetStatePropertyAll(
        own == null || layer == null ? layer : Color.alphaBlend(layer, own),
      ),
    );
  }

  static Widget _fields(BuildContext context, RawFilterSelectDetails details) {
    final rows = _Rows(
      semanticLabel: details.semanticLabel,
      rows: details.rows,
    );
    return _inSheet(context)
        ? rows
        : ConstrainedBox(
            constraints: const BoxConstraints(minWidth: _Metrics.fields),
            child: IntrinsicWidth(child: _Inset(child: rows)),
          );
  }

  static Widget _condition(
    BuildContext context,
    RawFilterConditionDetails details,
  ) => _Condition(details: details);

  static Widget _select(BuildContext context, RawFilterSelectDetails details) =>
      ExpressiveSelect<int>(
        kind: ExpressiveTextFieldKind.outlined,
        semanticLabel: details.semanticLabel,
        options: [
          for (final (i, label) in details.labels.indexed)
            ExpressiveSelectOption(i, label),
        ],
        value: details.selected,
        onChanged: details.onSelected,
      );

  static Widget _surface(
    BuildContext context,
    RawPopoverInfo info,
    Widget child,
  ) => expressiveEntering(
    info.animation,
    ConstrainedBox(
      constraints: BoxConstraints(maxHeight: info.maxSize.height),
      child: ExpressivePopoverSurface(
        padding: EdgeInsets.zero,
        child: SingleChildScrollView(primary: false, child: child),
      ),
    ),
    above: info.side == RawPopoverSide.above,
  );

  static Route<Object?> _sheet(
    BuildContext context,
    Widget child,
    String semanticLabel,
  ) => _sheetRoute<Object?>(
    context,
    semanticLabel: semanticLabel,
    title: RawWidgetsLocalizations.of(context).filtersButtonLabel,
    child: child,
  );

  static Route<T> _sheetRoute<T>(
    BuildContext context, {
    required String semanticLabel,
    required String title,
    required Widget child,
  }) => expressiveBottomSheetRoute<T>(
    context,
    Navigator.of(context, rootNavigator: true),
    skipPartiallyExpanded: true,
    builder: (context) => Semantics(
      container: true,
      explicitChildNodes: true,
      namesRoute: true,
      label: semanticLabel,
      child: SingleChildScrollView(
        primary: true,
        padding: const EdgeInsets.only(bottom: ExpressiveSpacing.s16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.all(ExpressiveSpacing.s16)
                  .copyWith(top: 0),
              child: Semantics(
                header: true,
                child: Text(
                  title,
                  style: context.expressiveTheme.type.titleLarge,
                ),
              ),
            ),
            child,
          ],
        ),
      ),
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

abstract final class _Metrics {
  // How much larger than usual the texts are, for widths that hold them.
  static double scaleOf(BuildContext context) {
    final size = context.expressiveTheme.type.bodyLarge.fontSize ?? 16;
    return MediaQuery.textScalerOf(context).scale(size) / 16;
  }

  // The greatest width of a chip.
  static const double chip = 420;
  // The least width of the list of fields.
  static const double fields = 192;
  // The width of a popover with a value to type or to choose.
  static const double popover = 480;
  // The width of a popover with a group.
  static const double group = 760;
  // The widths of the field and the operator in a row of a panel.
  static const double part = 176;
  // From here on the three parts of a condition stand in one row.
  static const double row = 640;
  // The names of the dates, beside the calendar.
  static const double names = 184;
  // The width of the calendar.
  static const double calendar =
      DateTime.daysPerWeek * ExpressiveDatePickerBehavior.cellSize;
}

// [child] with the space that a popover or a sheet has at its sides.
class _Inset extends StatelessWidget {
  const _Inset({required this.child, this.isRow = true});

  final Widget child;

  // Whether it holds rows, which reach to the sides.
  final bool isRow;

  @override
  Widget build(BuildContext context) => Padding(
    padding: isRow
        ? const EdgeInsets.symmetric(vertical: ExpressiveSpacing.s4)
        : const EdgeInsets.symmetric(horizontal: ExpressiveSpacing.s16),
    child: child,
  );
}

// [child] on the middle of the fields beside it.
class _OnLine extends StatelessWidget {
  const _OnLine({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: BoxConstraints(minHeight: expressiveFieldHeight(context)),
    child: Align(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: 1,
      heightFactor: 1,
      child: child,
    ),
  );
}

class _Condition extends StatelessWidget {
  const _Condition({required this.details});

  final RawFilterConditionDetails details;

  @override
  Widget build(BuildContext context) {
    final inSheet = ExpressiveFilterEditor._inSheet(context);
    final delete = _Delete(
      label: details.deleteLabel,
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
        children: [
          ..._opened(null),
          const SizedBox(height: ExpressiveSpacing.s16),
          _Inset(
            isRow: false,
            child: ExpressiveOutlinedButton(
              expand: true,
              onPressed: details.onDeleted,
              child: Text(
                RawWidgetsLocalizations.of(context).deleteButtonTooltip,
              ),
            ),
          ),
        ],
      );
    }
    final hasDates =
        details.kind == RawFilterKind.date && details.value != null;
    return SizedBox(
      width: hasDates
          ? _Dates.widthOf(context)
          : _Metrics.popover * _Metrics.scaleOf(context),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: ExpressiveSpacing.s16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: _opened(delete),
        ),
      ),
    );
  }

  Widget _inRow(Widget delete, double scale) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: ExpressiveSpacing.s8,
    children: [
      for (final part in details.parts)
        identical(part, details.value)
            ? Expanded(child: part)
            : SizedBox(width: scale * _Metrics.part, child: part),
      if (details.value == null) const Spacer(),
      delete,
    ],
  );

  bool get _isLast => details.operatorComesLast && details.value != null;

  Widget _names(Widget? delete) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: ExpressiveSpacing.s8,
    children: [
      Expanded(child: details.field),
      if (!_isLast) Expanded(child: details.operator),
      ?delete,
    ],
  );

  Widget _stacked(Widget delete) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: ExpressiveSpacing.s8,
    children: [_names(delete), ?details.value, if (_isLast) details.operator],
  );

  // Alone in a popover or a sheet.
  List<Widget> _opened(Widget? delete) => [
    _Inset(isRow: false, child: _names(delete)),
    if (details.value case final value?) ...[
      const SizedBox(height: ExpressiveSpacing.s8),
      value,
    ],
    if (_isLast) ...[
      const SizedBox(height: ExpressiveSpacing.s8),
      _Inset(isRow: false, child: details.operator),
    ],
  ];
}

// The button that removes a condition or a group.
class _Delete extends StatelessWidget {
  const _Delete({required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => _OnLine(
    child: ExpressiveIconButton(
      const Icon(ExpressiveSymbols.delete),
      semanticLabel: label,
      onPressed: onPressed,
    ),
  );
}

class _Group extends StatelessWidget {
  const _Group({required this.details, required this.isOpened});

  final RawFilterGroupDetails details;

  // Whether it stands in a popover or a sheet, opened by a chip of the bar.
  final bool isOpened;

  @override
  Widget build(BuildContext context) {
    final isInner = details.level > 0;
    final group = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: ExpressiveSpacing.s16,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          spacing: ExpressiveSpacing.s8,
          children: [
            Flexible(
              child: SizedBox(
                width: _Metrics.part * _Metrics.scaleOf(context),
                child: details.match,
              ),
            ),
            if (isInner)
              _Delete(label: details.deleteLabel, onPressed: details.onDeleted),
          ],
        ),
        ...details.children,
        ExpressiveChipRow(children: [details.addFilter, ?details.addGroup]),
      ],
    );
    if (isInner) {
      final t = context.expressiveTheme;
      return ExpressiveSurface(
        shape: t.shapes.large,
        color: details.level.isOdd
            ? t.colors.surfaceContainerHigh
            : t.colors.surface,
        padding: const EdgeInsets.all(ExpressiveSpacing.s16),
        child: group,
      );
    }
    if (!isOpened) return group;
    return SizedBox(
      width: ExpressiveFilterEditor._inSheet(context)
          ? null
          : _Metrics.group * _Metrics.scaleOf(context),
      child: Padding(
        padding: const EdgeInsets.all(ExpressiveSpacing.s16),
        child: group,
      ),
    );
  }
}

// The control for a value, by what the field holds.
class _Value extends StatelessWidget {
  const _Value({required this.details, required this.currentDate});

  final RawFilterValueDetails details;
  final DateTime? currentDate;

  @override
  Widget build(BuildContext context) {
    Widget inset(Widget child) =>
        details.isInPanel ? child : _Inset(isRow: false, child: child);
    final t = context.expressiveTheme;
    return RawFilterValue(
      details: details,
      entryBuilder: (context, entry) =>
          details.operator == RawFilterOperator.between
          ? _Entry(entry: entry)
          : inset(_Entry(entry: entry)),
      rangeBuilder: (context, start, end) => inset(
        Row(
          spacing: ExpressiveSpacing.s8,
          children: [
            Expanded(child: start),
            ExcludeSemantics(
              child: Text(
                '–',
                style: TextStyle(color: t.colors.onSurfaceVariant),
              ),
            ),
            Expanded(child: end),
          ],
        ),
      ),
      dateBuilder: (context) => details.isInPanel
          ? _DateField(details: details, currentDate: currentDate)
          : _Dates(
              details: details,
              currentDate: currentDate,
              isBeside: !ExpressiveFilterEditor._inSheet(context),
            ),
      optionsBuilder: (context, rows) =>
          _Rows(semanticLabel: details.field.label, rows: rows),
      searchBuilder: (context) => inset(_choices(t)),
      yesNoBuilder: (context, answers) => inset(
        _OnLine(
          child: Semantics(
            container: true,
            explicitChildNodes: true,
            label: answers.semanticLabel,
            child: ExpressiveSegmentedButton<int>(
              kind: ExpressiveToggleButtonKind.tonal,
              expand: false,
              segments: [
                for (final (i, label) in answers.labels.indexed)
                  ExpressiveButtonSegment(i, Text(label)),
              ],
              value: answers.selected,
              onChanged: answers.onSelected,
            ),
          ),
        ),
      ),
    );
  }

  Widget _choices(ExpressiveThemeData t) {
    final field = details.field;
    final search = field.search;
    ExpressiveSelectOption<RawFilterOption> option(RawFilterOption option) =>
        ExpressiveSelectOption(option, option.label);
    final chosen = details.selectedOptions;
    return ExpressiveMultiSelect<RawFilterOption>(
      labelText: field.label,
      // With the corners of the fields beside it.
      style: ExpressiveComponentThemeData(
        shape: WidgetStatePropertyAll(
          t.shapes.of(ExpressiveOutlinedTextFieldTokens.containerShape),
        ),
      ).layeredUnder(t.multiSelectTheme),
      options: [
        for (final each in search == null ? field.options : chosen)
          option(each),
      ],
      values: chosen,
      search: search == null
          ? null
          : (query) => switch (search(query)) {
              final Future<Iterable<RawFilterOption>> found => found.then(
                (found) => found.map(option),
              ),
              final Iterable<RawFilterOption> found => found.map(option),
            },
      debounceDuration: search == null
          ? null
          : const Duration(milliseconds: 250),
      onChanged: details.onOptionsChanged,
    );
  }
}

// A text field for words, a number or an amount, whose name is round it.
class _Entry extends StatelessWidget {
  const _Entry({required this.entry});

  final RawFilterEntryDetails entry;

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    final c = t.colors;
    Color ink(Color color) =>
        entry.enabled ? color : c.onSurface.withValues(alpha: .38);
    final words = t.type.bodyLarge.copyWith(color: ink(c.onSurface));
    final sign = switch (entry.sign) {
      final sign? => ExcludeSemantics(
        child: expressiveCapLabel(
          Text(sign, style: words.copyWith(color: ink(c.onSurfaceVariant))),
        ),
      ),
      null => null,
    };
    // Not an ExpressiveTextField: a screen reader hears a number, its name and
    // its two steps on one node.
    return RawTextField(
      controller: entry.controller,
      focusNode: entry.focusNode,
      enabled: entry.enabled,
      isError: entry.states.contains(WidgetState.error),
      keyboardType: entry.keyboardType,
      inputFormatters: entry.inputFormatters,
      onChanged: entry.onChanged,
      onEditingComplete: entry.onEditingComplete,
      contextMenuBuilder: ExpressiveTextContextMenu.editable,
      selectionControls: ExpressiveTextSelectionControls.of(
        RawPlatformScope.of(context),
      ),
      magnifierConfiguration: ExpressiveTextMagnifier.configuration,
      keyboardAppearance: t.brightness,
      style: words,
      cursorColor: c.role(
        entry.states.contains(WidgetState.error)
            ? ExpressiveOutlinedTextFieldTokens.errorFocusCaretColor
            : ExpressiveOutlinedTextFieldTokens.caretColor,
      ),
      builder: (context, field) => ExpressiveFieldFrame(
        states: field.states,
        padding: const EdgeInsets.symmetric(horizontal: ExpressiveSpacing.s16),
        child: Row(
          spacing: ExpressiveSpacing.s4,
          children: [
            if (entry.signFirst) ?sign,
            Expanded(child: expressiveCapLabel(field.editableText)),
            if (!entry.signFirst) ?sign,
          ],
        ),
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
    this.onChosen,
  });

  final RawFilterValueDetails details;
  final DateTime? currentDate;

  // Whether the names stand beside the calendar, not above it.
  final bool isBeside;

  // Called after a date was chosen, to close what it is in.
  final VoidCallback? onChosen;

  static const double calendarWidth =
      _Metrics.calendar + 2 * ExpressiveSpacing.s16;

  static double widthOf(BuildContext context) =>
      _namesOf(context) + calendarWidth;

  static double _namesOf(BuildContext context) =>
      _Metrics.names * _Metrics.scaleOf(context);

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
    final now = currentDate ?? DateTime.now();
    final day = DateTime(now.year, now.month, now.day);
    final calendar = ExpressiveCalendar(
      firstDate: DateTime(day.year - 100),
      lastDate: DateTime(day.year + 100, 12, 31),
      currentDate: day,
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
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // The single days, and below them the longer times.
          for (final dates in details.dateGroups)
            _Inset(
              isRow: false,
              child: RawFilterRows.chips(
                semanticLabel: details.field.label,
                rows: _closing(dates),
                chipBuilder: (context, row, node) => ExpressiveChip.filter(
                  Text(row.label),
                  selected: row.isChosen,
                  enabled: row.onPressed != null,
                  onPressed: row.onPressed,
                  focusNode: node,
                ),
              ),
            ),
          Center(
            child: SizedBox(width: _Metrics.calendar, child: calendar),
          ),
        ],
      );
    }
    // As tall as the calendar, whatever number of names there is.
    return Stack(
      children: [
        Padding(
          padding: EdgeInsetsDirectional.only(
            start: _namesOf(context) + ExpressiveSpacing.s16,
            end: ExpressiveSpacing.s16,
          ),
          child: calendar,
        ),
        PositionedDirectional(
          start: 0,
          top: 0,
          bottom: 0,
          width: _namesOf(context),
          child: SingleChildScrollView(
            primary: false,
            // The first name on the line of the month.
            padding: const EdgeInsets.only(top: ExpressiveSpacing.s4),
            child: _Rows(
              semanticLabel: details.field.label,
              rows: _closing(details.dateRows),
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
    if (ExpressiveFilterEditor._inSheet(context)) {
      return _field(
        context,
        isOpen: false,
        onOpen: () => Navigator.of(context, rootNavigator: true).push(
          ExpressiveFilterEditor._sheetRoute<void>(
            context,
            semanticLabel: details.field.label,
            title: details.field.label,
            child: Builder(
              builder: (context) => _Dates(
                details: details,
                currentDate: currentDate,
                isBeside: false,
                onChosen: () => Navigator.of(context).pop(),
              ),
            ),
          ),
        ),
      );
    }
    return RawPopover(
      semanticLabel: details.field.label,
      motion: ExpressiveFilterEditor._motion,
      placement: ExpressiveFilterEditor._placement,
      anchorBuilder: (context, anchor) =>
          _field(context, isOpen: anchor.isOpen, onOpen: anchor.toggle),
      overlayBuilder: (context, info) {
        final width = _Dates.widthOf(context);
        final isBeside = info.maxSize.width >= width;
        return ExpressiveFilterEditor._surface(
          context,
          info,
          Padding(
            padding: const EdgeInsets.symmetric(vertical: ExpressiveSpacing.s8),
            child: SizedBox(
              width: isBeside ? width : _Dates.calendarWidth,
              child: _Dates(
                details: details,
                currentDate: currentDate,
                isBeside: isBeside,
                onChosen: info.close,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _field(
    BuildContext context, {
    required bool isOpen,
    required VoidCallback onOpen,
  }) {
    final t = context.expressiveTheme;
    final value = details.value;
    final words = value is RawFilterDate ? details.words.dateLabel(value) : '';
    final enabled = details.onChanged != null;
    Color ink(Color color) =>
        enabled ? color : t.colors.onSurface.withValues(alpha: .38);
    return RawButton(
      onPressed: enabled ? onOpen : null,
      expanded: isOpen,
      semanticLabel: details.field.label,
      semanticValue: words,
      excludeSemantics: true,
      mouseCursor: enabled ? SystemMouseCursors.click : null,
      builder: (context, states, _) => ExpressiveFieldFrame(
        // It keeps its focus while its dates are open, as a select does.
        states: {...states, if (isOpen) WidgetState.focused},
        padding: const EdgeInsetsDirectional.only(
          start: ExpressiveSpacing.s16,
          end: ExpressiveSpacing.s12,
        ),
        child: Row(
          spacing: ExpressiveSpacing.s8,
          children: [
            Expanded(
              child: expressiveCapLabel(
                Text(
                  words,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: t.type.bodyLarge.copyWith(
                    color: ink(t.colors.onSurface),
                  ),
                ),
              ),
            ),
            ExpressiveGlyph(
              RawGlyph.calendar,
              size: ExpressiveSpacing.s24,
              color: ink(t.colors.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

// The rows of a list in a popover or a sheet.
class _Rows extends StatelessWidget {
  const _Rows({required this.semanticLabel, required this.rows});

  final String semanticLabel;
  final List<RawFilterRow> rows;

  @override
  Widget build(BuildContext context) => RawFilterRows(
    semanticLabel: semanticLabel,
    rows: rows,
    separator: expressiveMenuLine(context),
    mouseCursor: WidgetStateMouseCursor.adaptiveClickable,
    rowBuilder: (context, row, states) => expressiveChoiceRow(
      context,
      states,
      label: row.label,
      isChosen: row.isChosen,
      hasCheckbox: row.isCheckbox,
      leading: row.leading,
    ),
  );
}
