import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'choices.dart';
import 'entry.dart';
import 'icons.dart';
import 'layer.dart';
import 'lists.dart';
import 'overlays.dart';
import 'parts/field_box.dart';
import 'parts/menu.dart';
import 'parts/styled.dart';
import 'pickers.dart';
import 'theme.dart';

/// Lets people put conditions together, such as "Due date: before Friday", to
/// see only the rows of your app that they ask for.
///
/// Each condition is a block that opens to be changed, as in the condition
/// builder of IBM's products. On a phone it opens in a sheet.
///
/// ```dart
/// CarbonFilterEditor(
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
///
/// {@category Forms}
class CarbonFilterEditor extends StatelessWidget {
  /// A bar with a block for each condition of [filter].
  const CarbonFilterEditor({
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
  const CarbonFilterEditor.panel({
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

  static const _placement = RawPopoverPlacement(
    gap: CarbonSpacing.spacing02,
    margin: CarbonSpacing.spacing03,
    matchAnchorWidth: false,
    fit: RawPopoverFit.whole,
  );

  static RawMotion _motionOf(BuildContext context) {
    final spring = CarbonMotion.of(context).panelSpring;
    return RawMotion.spring(
      dampingRatio: spring.dampingRatio,
      stiffness: spring.stiffness,
    );
  }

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
            motion: _motionOf(context),
            routeBuilder: inSheet ? _sheet : null,
            useRootNavigator: true,
            words: words,
            semanticLabel: semanticLabel,
          )
        : RawFilterEditor(
            fields: fields,
            filter: filter,
            onChanged: onChanged,
            chipBuilder: (context, details) =>
                _Block(details: details, fields: fields),
            addButtonBuilder: _add,
            fieldsBuilder: _fields,
            conditionBuilder: _condition,
            selectBuilder: _select,
            valueBuilder: value,
            groupBuilder: group,
            layoutBuilder: inSheet ? _line : null,
            surfaceBuilder: _surface,
            placement: _placement,
            motion: _motionOf(context),
            routeBuilder: inSheet ? _sheet : null,
            useRootNavigator: true,
            words: words,
            semanticLabel: semanticLabel,
          );
  }

  // A phone's bar is one line.
  static Widget _line(BuildContext context, List<Widget> blocks, Widget add) =>
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          spacing: CarbonSpacing.spacing03,
          children: [...blocks, add],
        ),
      );

  static Widget _add(BuildContext context, RawFilterAddDetails details) =>
      RawOpener(
        isOpen: details.isGroup ? null : details.isOpen,
        child: CarbonButton.text(
          style: CarbonStyle.from(
            minimumSize: Size(0, _Metrics.blockOf(context)),
          ),
          icon: const CarbonIcon(CarbonIcons.add),
          focusNode: details.focusNode,
          onPressed: details.onPressed,
          child: Text(details.label),
        ),
      );

  static Widget _fields(BuildContext context, RawFilterSelectDetails details) {
    final rows = _Rows(
      semanticLabel: details.semanticLabel,
      rows: details.rows,
    );
    return _inSheet(context)
        ? rows
        : ConstrainedBox(
            constraints: const BoxConstraints(minWidth: _Metrics.fields),
            child: IntrinsicWidth(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: CarbonSpacing.spacing02,
                ),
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
      CarbonSelect<int>(
        semanticLabel: details.semanticLabel,
        items: [
          for (final (i, label) in details.labels.indexed)
            CarbonSelectItem(value: i, label: label),
        ],
        value: details.selected,
        onChanged: details.onSelected,
      );

  static Widget _surface(
    BuildContext context,
    RawPopoverInfo info,
    Widget child,
  ) => CarbonPanelReveal(
    animation: info.animation,
    below: info.side != RawPopoverSide.above,
    child: ConstrainedBox(
      constraints: BoxConstraints(maxHeight: info.maxSize.height),
      child: CarbonPanel(
        padding: EdgeInsets.zero,
        style: RawStyleOf([CarbonTheme.of(context).popoverStyle], const {}),
        child: SingleChildScrollView(
          primary: false,
          // Its fields stand on a layer, as those in a card.
          child: CarbonLayer(level: 1, child: child),
        ),
      ),
    ),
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
  }) => carbonSheetRoute<T>(
    context: context,
    semanticLabel: semanticLabel,
    builder: (context) => CarbonSheet(
      title: Text(title),
      onClose: () => Navigator.of(context).maybePop(),
      child: child,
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
  static double scaleOf(BuildContext context) =>
      MediaQuery.textScalerOf(context).scale(14) / 14;

  // The height of a block and of the button beside it: 32, as IBM's, and 40
  // for a finger.
  static double blockOf(BuildContext context) => math.max(
    CarbonFilterEditor._inSheet(context)
        ? CarbonSpacing.spacing08
        : CarbonSpacing.spacing07,
    RawTapTargets.of(context).sizeOn().height,
  );

  // The greatest width of a block.
  static const double block = 480;
  // The least width of the list of fields.
  static const double fields = 192;
  // The width of a popover with a value to type or to choose.
  static const double popover = 400;
  // The width of a popover with a group.
  static const double group = 720;
  // The widths of the field and the operator in a row of a panel.
  static const double part = 168;
  // From here on the three parts of a condition stand in one row.
  static const double row = 600;
  // The names of the dates, and the calendar beside them.
  static const double names = 192;
  static const double calendar = 360;
  // Carbon's small row, which a popover has.
  static final CarbonStyle small = CarbonStyle.from(
    minimumSize: const Size(0, CarbonSpacing.spacing07),
    padding: const EdgeInsets.symmetric(
      horizontal: CarbonSpacing.spacing05,
      vertical: CarbonSpacing.spacing02,
    ),
  );
  // A chip of a date has room for a finger.
  static final CarbonStyle chip = CarbonStyle.from(
    tapTargetSize: const Size(0, CarbonSpacing.spacing08),
  );
  // The space round the calendar, and round what else a popover holds.
  static const double round = CarbonSpacing.spacing04;
  static const double inset = CarbonSpacing.spacing05;
}

// A condition in the bar, with a button that removes it.
class _Block extends StatelessWidget {
  const _Block({required this.details, required this.fields});

  final RawFilterChipDetails details;
  final List<RawFilterField<Object?>> fields;

  // The name of the field stands out, where the text begins with it.
  InlineSpan _spanOf(TextStyle name) {
    final label = details.label;
    var end = 0;
    for (final field in fields) {
      if (field.label.length > end && label.startsWith(field.label)) {
        end = field.label.length;
      }
    }
    return TextSpan(
      children: [
        TextSpan(text: label.substring(0, end), style: name),
        TextSpan(text: label.substring(end)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    final c = theme.colors;
    final height = _Metrics.blockOf(context);
    final level = CarbonLayer.levelOf(context) + 1;
    Widget face(Set<WidgetState> states, Widget child) => CarbonFocusBorder(
      shown: states.contains(WidgetState.focused),
      child: ColoredBox(
        color:
            details.isOpen ||
                states.contains(WidgetState.hovered) ||
                states.contains(WidgetState.pressed)
            ? c.layerHoverAt(level)
            : c.layerAt(level),
        child: child,
      ),
    );
    final text = theme.textTheme;
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: CarbonFilterEditor._inSheet(context)
            ? MediaQuery.sizeOf(context).width - 2 * CarbonSpacing.spacing05
            : _Metrics.block * _Metrics.scaleOf(context),
      ),
      child: IntrinsicHeight(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: CarbonSpacing.spacing01,
          children: [
            Flexible(
              child: RawButton(
                focusNode: details.focusNode,
                onPressed: details.onPressed,
                semanticLabel: details.label,
                excludeSemantics: true,
                expanded: details.isOpen,
                builder: (context, states, _) => face(
                  states,
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: carbonGrownHeight(context, height),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: CarbonSpacing.spacing03,
                      ),
                      child: Align(
                        widthFactor: 1,
                        child: RawCapCenter(
                          capHeightFactor: text.textCapHeightFactor,
                          child: Text.rich(
                            _spanOf(text.headingCompact01),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: text.bodyCompact01.copyWith(
                              color: details.onPressed == null
                                  ? c.textDisabled
                                  : c.textPrimary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            // Backspace and Delete remove it, so Tab passes it by.
            if (details.onDeleted case final onDeleted?)
              ExcludeFocus(
                child: RawButton(
                  onPressed: onDeleted,
                  semanticLabel: details.deleteLabel,
                  builder: (context, states, _) => face(
                    states,
                    SizedBox(
                      width: height,
                      child: Center(
                        child: carbonGlyph(
                          context,
                          RawGlyph.close,
                          size: 16,
                          color: c.iconPrimary,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Condition extends StatelessWidget {
  const _Condition({required this.details});

  final RawFilterConditionDetails details;

  @override
  Widget build(BuildContext context) {
    final inSheet = CarbonFilterEditor._inSheet(context);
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
        spacing: CarbonSpacing.spacing06,
        children: [
          _stacked(null),
          CarbonButton(
            expand: true,
            isDestructiveAction: true,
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
      child: _opened(delete),
    );
  }

  Widget _inRow(Widget delete, double scale) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: CarbonSpacing.spacing03,
    children: [
      for (final part in details.parts)
        identical(part, details.value)
            ? Expanded(child: part)
            : SizedBox(width: scale * _Metrics.part, child: part),
      if (details.value == null) const Spacer(),
      delete,
    ],
  );

  bool get _hasDates =>
      details.kind == RawFilterKind.date && details.value != null;

  bool get _isLast => details.operatorComesLast && details.value != null;

  Widget _names(Widget? delete) => Row(
    spacing: CarbonSpacing.spacing03,
    children: [
      Expanded(child: details.field),
      if (!_isLast) Expanded(child: details.operator),
      ?delete,
    ],
  );

  Widget _stacked(Widget? delete) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: CarbonSpacing.spacing03,
    children: [_names(delete), ?details.value, if (_isLast) details.operator],
  );

  // Alone in a popover.
  Widget _opened(Widget delete) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(
        padding: const EdgeInsets.all(_Metrics.inset),
        child: _names(delete),
      ),
      ?details.value,
      if (_isLast)
        Padding(
          padding: const EdgeInsets.all(_Metrics.inset)
              .copyWith(top: _hasDates ? null : 0),
          child: details.operator,
        ),
    ],
  );
}

// The button that removes a condition or a group, as high as the fields.
class _Delete extends StatelessWidget {
  const _Delete({required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => CarbonIconButton(
    icon: carbonGlyph(context, CarbonGlyph.delete),
    semanticLabel: label,
    onPressed: onPressed,
    style: CarbonStyle.from(
      minimumSize: Size.square(CarbonTheme.of(context).fieldHeight),
    ),
  );
}

class _Group extends StatelessWidget {
  const _Group({required this.details, required this.isOpened});

  final RawFilterGroupDetails details;

  // Whether it stands in a popover or a sheet, opened by a block of the bar.
  final bool isOpened;

  @override
  Widget build(BuildContext context) {
    final isInner = details.level > 0;
    final group = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CarbonSpacing.spacing05,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
        Wrap(children: [details.addFilter, ?details.addGroup]),
      ],
    );
    if (isInner) return CarbonCard(child: group);
    return !isOpened || CarbonFilterEditor._inSheet(context)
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
  const _Value({required this.details, required this.currentDate});

  final RawFilterValueDetails details;
  final DateTime? currentDate;

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    // In a popover it stands clear of the edges; a sheet has room of its own.
    final isBare = details.isInPanel || CarbonFilterEditor._inSheet(context);
    Widget inset(Widget child) => isBare
        ? child
        : Padding(
            padding: const EdgeInsets.fromLTRB(
              _Metrics.inset,
              0,
              _Metrics.inset,
              _Metrics.inset,
            ),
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
          spacing: CarbonSpacing.spacing03,
          children: [
            Expanded(child: start),
            ExcludeSemantics(
              child: Text(
                '–',
                style: theme.textTheme.bodyCompact01.copyWith(
                  color: theme.colors.textSecondary,
                ),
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
              isBeside: !CarbonFilterEditor._inSheet(context),
            ),
      // The rows of a list go from edge to edge.
      optionsBuilder: (context, rows) => Padding(
        padding: EdgeInsets.only(bottom: isBare ? 0 : CarbonSpacing.spacing02),
        child: _Rows(semanticLabel: details.field.label, rows: rows),
      ),
      searchBuilder: (context) => inset(_tags(context)),
      yesNoBuilder: (context, answers) {
        final radios = CarbonRadioGroup<int>(
          semanticLabel: answers.semanticLabel,
          direction: Axis.horizontal,
          options: [for (final (i, _) in answers.labels.indexed) i],
          labelOf: (i) => answers.labels[i],
          groupValue: answers.selected,
          onChanged: answers.onSelected,
        );
        if (!details.isInPanel) return inset(radios);
        // On the line of the fields beside it.
        return ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: carbonGrownHeight(context, theme.fieldHeight),
          ),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            heightFactor: 1,
            child: radios,
          ),
        );
      },
    );
  }

  Widget _tags(BuildContext context) {
    final field = details.field;
    final onChanged = details.onOptionsChanged;
    if (onChanged == null) {
      final theme = CarbonTheme.of(context);
      return CarbonPickerBox(
        styles: [theme.tagInputStyle, theme.textFieldStyle],
        onPressed: null,
        icon: carbonListArrow(
          context,
          open: false,
          child: carbonGlyph(context, RawGlyph.dropdown),
        ),
        text: [for (final option in details.selectedOptions) option.label]
            .join(', '),
        open: false,
        semanticLabel: field.label,
      );
    }
    return CarbonTagInput<RawFilterOption>(
      semanticLabel: field.label,
      values: details.selectedOptions,
      options: field.options,
      search: field.search,
      debounceDuration: field.search == null
          ? null
          : const Duration(milliseconds: 250),
      displayStringForOption: (option) => option.label,
      onChanged: onChanged,
    );
  }
}

// A text field for words, a number or an amount, whose name is round it.
class _Entry extends StatelessWidget {
  const _Entry({required this.entry});

  final RawFilterEntryDetails entry;

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    final c = theme.colors;
    final states = entry.states;
    final enabled = entry.enabled;
    final focused = states.contains(WidgetState.focused);
    final layered = RawStyleOf([theme.textFieldStyle], states);
    final sign = switch (entry.sign) {
      final sign? => ExcludeSemantics(
        child: RawCapCenter(
          capHeightFactor: theme.textTheme.textCapHeightFactor,
          child: Text(
            sign,
            style: theme.textTheme.bodyCompact01
                .merge(layered.textStyle)
                .copyWith(color: enabled ? c.textSecondary : c.textDisabled),
          ),
        ),
      ),
      null => null,
    };
    return MouseRegion(
      cursor: enabled ? SystemMouseCursors.text : MouseCursor.defer,
      // A press beside the text is the text's.
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTap: enabled ? entry.focusNode.requestFocus : null,
        child: CarbonFieldBox(
          style: layered,
          enabled: enabled,
          focused: focused,
          focusShown: focused,
          isError: states.contains(WidgetState.error),
          child: Row(
            spacing: CarbonSpacing.spacing02,
            children: [
              if (entry.signFirst) ?sign,
              Expanded(
                child: CarbonEditable(
                  controller: entry.controller,
                  focusNode: entry.focusNode,
                  enabled: enabled,
                  isError: states.contains(WidgetState.error),
                  keyboardType: entry.keyboardType,
                  inputFormatters: entry.inputFormatters,
                  onChanged: entry.onChanged,
                  onEditingComplete: entry.onEditingComplete,
                  textStyle: layered.textStyle,
                  color: layered.foregroundColor,
                ),
              ),
              if (!entry.signFirst) ?sign,
            ],
          ),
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

  static const double calendarWidth = _Metrics.calendar + 2 * _Metrics.round;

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
    final calendar = CarbonCalendar(
      firstDate: DateTime(day.year - 100),
      lastDate: DateTime(day.year + 100, 12, 31),
      currentDate: day,
      selectedDate: details.dayOn(day),
      onDateChanged: switch (details.onChanged) {
        final onChanged? => (day) {
          onChanged(RawFilterDate.day(day));
          onChosen?.call();
        },
        null => null,
      },
    );
    if (!isBeside) {
      final inSheet = CarbonFilterEditor._inSheet(context);
      final round = inSheet
          ? EdgeInsets.zero
          : const EdgeInsets.symmetric(horizontal: _Metrics.round);
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // The single days, and below them the longer times.
          for (final dates in details.dateGroups)
            Padding(
              padding: round,
              child: RawFilterRows.chips(
                semanticLabel: details.field.label,
                rows: _closing(dates),
                chipBuilder: (context, row, node) => CarbonChip(
                  style: _Metrics.chip,
                  label: Text(row.label),
                  selected: row.isChosen,
                  onSelected: switch (row.onPressed) {
                    final choose? => (_) => choose(),
                    null => null,
                  },
                  focusNode: node,
                ),
              ),
            ),
          Center(
            child: Padding(padding: round, child: calendar),
          ),
        ],
      );
    }
    // As tall as the calendar, whatever number of names there is.
    return Stack(
      children: [
        Padding(
          padding: EdgeInsetsDirectional.fromSTEB(
            _namesOf(context) + _Metrics.round,
            0,
            _Metrics.round,
            _Metrics.round,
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
            // The first name stands on the line of the month.
            padding: const EdgeInsets.only(top: CarbonSpacing.spacing03),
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
    if (CarbonFilterEditor._inSheet(context)) {
      return _field(
        context,
        isOpen: false,
        onOpen: () => Navigator.of(context, rootNavigator: true).push(
          CarbonFilterEditor._sheetRoute<void>(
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
      motion: CarbonFilterEditor._motionOf(context),
      placement: CarbonFilterEditor._placement,
      anchorBuilder: (context, anchor) =>
          _field(context, isOpen: anchor.isOpen, onOpen: anchor.toggle),
      overlayBuilder: (context, info) {
        final width = _Dates.widthOf(context);
        final isBeside = info.maxSize.width >= width;
        return CarbonFilterEditor._surface(
          context,
          info,
          Padding(
            padding: const EdgeInsets.only(top: _Metrics.round),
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
    final theme = CarbonTheme.of(context);
    final value = details.value;
    return CarbonPickerBox(
      styles: [theme.datePickerStyle, theme.textFieldStyle],
      onPressed: details.onChanged == null ? null : onOpen,
      icon: carbonGlyph(context, RawGlyph.calendar),
      text: value is RawFilterDate ? details.words.dateLabel(value) : '',
      open: isOpen,
      semanticLabel: details.field.label,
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
    separator: Padding(
      padding: const EdgeInsets.symmetric(vertical: CarbonSpacing.spacing02),
      child: CarbonRule(
        color: CarbonTheme.of(context).colors
            .borderSubtleAt(CarbonLayer.levelOf(context)),
        child: const SizedBox(height: 1),
      ),
    ),
    rowBuilder: (context, row, states) => CarbonMenuRow(
      styles: [if (!CarbonFilterEditor._inSheet(context)) _Metrics.small],
      label: row.label,
      leading: row.leading,
      enabled: !states.contains(WidgetState.disabled),
      hovered: states.contains(WidgetState.hovered),
      focused: states.contains(WidgetState.focused),
      isOption: true,
      selected: row.isChosen,
      hasCheckbox: row.isCheckbox,
    ),
  );
}
