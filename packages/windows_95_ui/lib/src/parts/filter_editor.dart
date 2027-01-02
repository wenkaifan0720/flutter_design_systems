import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'calendar.dart';
import 'chip.dart';
import 'choices.dart';
import 'common.dart';
import 'defaults.dart';
import 'field_button.dart';
import 'group_box.dart';
import 'icon.dart';
import 'icon_button.dart';
import 'list_surface.dart';
import 'select.dart';
import 'select_face.dart';
import 'sheet.dart';
import 'tag_input.dart';
import 'text_field.dart';
import 'unroll.dart';

/// Lets people put conditions together, such as "Due date: before Friday", to see
/// only the rows of your app that they ask for.
///
/// Each condition is a button that opens to be changed, with one beside it that
/// removes it. With a finger it opens in a sheet.
///
/// ```dart
/// Win95FilterEditor(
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
///
/// {@category Forms}
class Win95FilterEditor extends StatelessWidget {
  /// A bar with a button for each condition of [filter].
  const Win95FilterEditor({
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
  const Win95FilterEditor.panel({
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

  @override
  Widget build(BuildContext context) {
    final grid = Win95Grid.of(context);
    final inSheet = Win95Theme.isTouched(context);
    final placement = RawPopoverPlacement(
      gap: grid.size(2),
      margin: grid.size(4),
      matchAnchorWidth: false,
      fit: RawPopoverFit.whole,
    );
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
            placement: placement,
            motion: win95MotionOf(context),
            closeMotion: RawMotion.none,
            routeBuilder: inSheet ? _sheet : null,
            useRootNavigator: true,
            words: words,
            semanticLabel: semanticLabel,
          )
        : RawFilterEditor(
            fields: fields,
            filter: filter,
            onChanged: onChanged,
            chipBuilder: (context, details) => _Block(details: details),
            addButtonBuilder: _add,
            fieldsBuilder: _fields,
            conditionBuilder: _condition,
            selectBuilder: _select,
            valueBuilder: value,
            groupBuilder: group,
            layoutBuilder: (context, blocks, add) => RawWrap(
              spacing: grid.size(6),
              runSpacing: grid.size(inSheet ? 8 : 6),
              children: [...blocks, add],
            ),
            surfaceBuilder: _surface,
            placement: placement,
            motion: win95MotionOf(context),
            closeMotion: RawMotion.none,
            routeBuilder: inSheet ? _sheet : null,
            useRootNavigator: true,
            words: words,
            semanticLabel: semanticLabel,
          );
  }

  static Widget _add(BuildContext context, RawFilterAddDetails details) =>
      RawOpener(
        isOpen: details.isGroup ? null : details.isOpen,
        child: Win95Opened(
          isOpen: details.isOpen,
          child: Win95Button(
            icon: const Win95Icon(Win95Icons.add),
            focusNode: details.focusNode,
            onPressed: details.onPressed,
            child: Text(details.label),
          ),
        ),
      );

  static Widget _fields(BuildContext context, RawFilterSelectDetails details) {
    final rows = _Rows(
      semanticLabel: details.semanticLabel,
      rows: details.rows,
    );
    return Win95Theme.isTouched(context)
        ? rows
        : ConstrainedBox(
            constraints: BoxConstraints(minWidth: _sizeOf(context, 120)),
            child: IntrinsicWidth(child: rows),
          );
  }

  static Widget _condition(
    BuildContext context,
    RawFilterConditionDetails details,
  ) => _Condition(details: details);

  static Widget _select(BuildContext context, RawFilterSelectDetails details) =>
      Win95Select<int>(
        semanticLabel: details.semanticLabel,
        items: [
          for (final (i, label) in details.labels.indexed)
            Win95SelectItem(value: i, label: label),
        ],
        value: details.selected,
        onChanged: details.onSelected,
      );

  static Widget _surface(
    BuildContext context,
    RawPopoverInfo info,
    Widget child,
  ) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final look = Win95StyleOf([theme.popoverStyle], const {});
    final room = Win95Grid.of(context).size(8);
    return Win95Unroll(
      animation: info.animation,
      from: () => win95EdgeAt(info.side),
      child: Win95Defaults(
        isDialog: true,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: info.maxSize.width,
            maxHeight: info.maxSize.height,
          ),
          child: Win95Paint(
            painter: (canvas) => canvas
              ..rect(
                0,
                0,
                canvas.width,
                canvas.height,
                look.backgroundColor ?? c.face,
              )
              ..edge(Win95Edge.window, c),
            child: SingleChildScrollView(
              primary: false,
              padding: EdgeInsets.all(room),
              child: child,
            ),
          ),
        ),
      ),
    );
  }

  static Route<Object?> _sheet(
    BuildContext context,
    Widget child,
    String semanticLabel,
  ) => win95SheetRoute<Object?>(
    context: context,
    semanticLabel: semanticLabel,
    title: Text(RawWidgetsLocalizations.of(context).filtersButtonLabel),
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

// So many pixels, and more where the letters are larger.
double _sizeOf(BuildContext context, int pixels) {
  final words = Win95Theme.of(context).textTheme.body;
  return Win95Grid.of(context)
      .size((pixels * math.max(1, win95LineOf(context, words) / 13)).round());
}

double _gapOf(BuildContext context) =>
    Win95Grid.of(context).size(Win95Theme.isTouched(context) ? 10 : 6);

// A condition in the bar, and right beside it the button that removes it.
class _Block extends StatelessWidget {
  const _Block({required this.details});

  final RawFilterChipDetails details;

  @override
  Widget build(BuildContext context) {
    final grid = Win95Grid.of(context);
    final touched = Win95Theme.isTouched(context);
    final height = grid.size(
      math.max(
        touched ? 40 : 23,
        win95LineOf(context, Win95Theme.of(context).textTheme.body) + 10,
      ),
    );
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: _sizeOf(context, 320)),
      child: IntrinsicHeight(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Flexible(
              child: RawOpener(
                isOpen: details.isOpen,
                child: Win95Opened(
                  isOpen: details.isOpen,
                  child: Win95Button(
                    focusNode: details.focusNode,
                    onPressed: details.onPressed,
                    style: Win95Style.from(minimumSize: Size(0, height)),
                    child: Text(details.label),
                  ),
                ),
              ),
            ),
            // Backspace and Delete remove it, so Tab passes it by.
            if (details.onDeleted case final onDeleted?)
              ExcludeFocus(
                child: Win95IconButton(
                  icon: const Win95Icon(Win95Icons.close),
                  semanticLabel: details.deleteLabel,
                  onPressed: onDeleted,
                  style: Win95Style.from(
                    minimumSize: Size(touched ? height : grid.size(21), height),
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

  bool get _hasDates =>
      details.kind == RawFilterKind.date && details.value != null;

  bool get _isLast => details.operatorComesLast && details.value != null;

  @override
  Widget build(BuildContext context) {
    final touched = Win95Theme.isTouched(context);
    final delete = _Delete(
      label: details.deleteLabel,
      onPressed: details.onDeleted,
    );
    if (details.isInPanel) {
      return LayoutBuilder(
        builder: (context, box) => box.maxWidth < _sizeOf(context, 360)
            ? _stacked(context, delete)
            : _inRow(context, delete),
      );
    }
    if (touched) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Win95Grid.of(context).size(14),
        children: [
          _stacked(context, null),
          Win95Button(
            onPressed: details.onDeleted,
            child: Text(
              RawWidgetsLocalizations.of(context).deleteButtonTooltip,
            ),
          ),
        ],
      );
    }
    return SizedBox(
      width: _hasDates ? null : _sizeOf(context, 260),
      child: _hasDates
          ? IntrinsicWidth(child: _stacked(context, delete))
          : _stacked(context, delete),
    );
  }

  Widget _inRow(BuildContext context, Widget delete) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: _gapOf(context),
    children: [
      for (final part in details.parts)
        identical(part, details.value)
            ? Expanded(child: part)
            : SizedBox(width: _sizeOf(context, 104), child: part),
      if (details.value == null) const Spacer(),
      delete,
    ],
  );

  Widget _stacked(BuildContext context, Widget? delete) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: _gapOf(context),
    children: [
      Row(
        spacing: _gapOf(context),
        children: [
          Expanded(child: details.field),
          if (!_isLast) Expanded(child: details.operator),
          ?delete,
        ],
      ),
      ?details.value,
      if (_isLast) details.operator,
    ],
  );
}

// The button that removes a condition or a group, as high as the fields.
class _Delete extends StatelessWidget {
  const _Delete({required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final touched = Win95Theme.isTouched(context);
    return Win95IconButton(
      icon: const Win95Icon(Win95Icons.close),
      semanticLabel: label,
      onPressed: onPressed,
      style: Win95Style.from(
        minimumSize: Size.square(Win95Grid.of(context).size(touched ? 40 : 21)),
      ),
    );
  }
}

class _Group extends StatelessWidget {
  const _Group({required this.details, required this.isOpened});

  final RawFilterGroupDetails details;

  // Whether it stands in a pane or a sheet, opened by a button of the bar.
  final bool isOpened;

  @override
  Widget build(BuildContext context) {
    final isInner = details.level > 0;
    final gap = _gapOf(context);
    final group = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Win95Grid.of(context)
          .size(Win95Theme.isTouched(context) ? 14 : 10),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: SizedBox(
                width: _sizeOf(context, 140),
                child: details.match,
              ),
            ),
            if (isInner)
              _Delete(label: details.deleteLabel, onPressed: details.onDeleted),
          ],
        ),
        ...details.children,
        RawWrap(
          spacing: gap,
          runSpacing: gap,
          children: [details.addFilter, ?details.addGroup],
        ),
      ],
    );
    if (isInner) return Win95GroupBox(child: group);
    return !isOpened || Win95Theme.isTouched(context)
        ? group
        : SizedBox(width: _sizeOf(context, 460), child: group);
  }
}

// The control for a value, by what the field holds.
class _Value extends StatelessWidget {
  const _Value({required this.details, required this.currentDate});

  final RawFilterValueDetails details;
  final DateTime? currentDate;

  @override
  Widget build(BuildContext context) => RawFilterValue(
    details: details,
    entryBuilder: (context, entry) => _Entry(entry: entry),
    rangeBuilder: (context, start, end) => Row(
      spacing: _gapOf(context),
      children: [
        Expanded(child: start),
        ExcludeSemantics(
          child: win95Label(
            context,
            const Text('–'),
            style: Win95Theme.of(context).textTheme.body,
            color: Win95Theme.of(context).colors.text,
          ),
        ),
        Expanded(child: end),
      ],
    ),
    dateBuilder: (context) => details.isInPanel
        ? _DateField(details: details, currentDate: currentDate)
        : _Dates(details: details, currentDate: currentDate),
    optionsBuilder: (context, rows) => _ListFrame(
      child: _Rows(semanticLabel: details.field.label, rows: rows),
    ),
    searchBuilder: (context) => Win95TagInput<RawFilterOption>(
      values: details.selectedOptions,
      options: details.field.options,
      search: details.field.search,
      debounceDuration: details.field.search == null
          ? null
          : const Duration(milliseconds: 250),
      displayStringForOption: (option) => option.label,
      enabled: details.onOptionsChanged != null,
      onChanged: details.onOptionsChanged ?? (_) {},
    ),
    yesNoBuilder: (context, answers) => ConstrainedBox(
      // On the line of the fields beside it.
      constraints: BoxConstraints(
        minHeight: Win95Grid.of(context)
            .size(Win95Theme.isTouched(context) ? 38 : 21),
      ),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        heightFactor: 1,
        child: Win95RadioGroup<int>(
          semanticLabel: answers.semanticLabel,
          direction: Axis.horizontal,
          options: [for (final (i, _) in answers.labels.indexed) i],
          labelOf: (i) => answers.labels[i],
          groupValue: answers.selected,
          onChanged: answers.onSelected,
        ),
      ),
    ),
  );
}

// A text field for words, a number or an amount, whose name is round it. What isn't
// a number is red.
class _Entry extends StatelessWidget {
  const _Entry({required this.entry});

  final RawFilterEntryDetails entry;

  @override
  Widget build(BuildContext context) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final sign = switch (entry.sign) {
      final sign? => Win95InFieldLine(
        child: ExcludeSemantics(
          child: win95Label(
            context,
            Text(sign),
            style: theme.textTheme.body,
            color: entry.enabled ? c.secondaryText : c.disabledText,
          ),
        ),
      ),
      null => null,
    };
    // The steps of a number, which a screen reader makes, are round it too.
    return Win95FieldWithArrows(
      child: Win95TextField(
        controller: entry.controller,
        focusNode: entry.focusNode,
        enabled: entry.enabled,
        keyboardType: entry.keyboardType,
        inputFormatters: entry.inputFormatters,
        onChanged: entry.onChanged,
        onEditingComplete: entry.onEditingComplete,
        leading: entry.signFirst ? sign : null,
        trailing: entry.signFirst ? null : sign,
        style: entry.states.contains(WidgetState.error)
            ? Win95Style.from(foregroundColor: c.error)
            : null,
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
    this.onChosen,
  });

  final RawFilterValueDetails details;
  final DateTime? currentDate;

  // Called after a date was chosen, to close what it is in.
  final VoidCallback? onChosen;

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
    final grid = Win95Grid.of(context);
    final now = currentDate ?? DateTime.now();
    final day = DateTime(now.year, now.month, now.day);
    final calendar = Win95Calendar(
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
    if (Win95Theme.isTouched(context)) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // The single days, and below them the longer times.
          for (final dates in details.dateGroups)
            RawFilterRows.chips(
              semanticLabel: details.field.label,
              rows: _closing(dates),
              spacing: grid.size(6),
              chipBuilder: (context, row, node) => Win95Chip(
                label: Text(row.label),
                selected: row.isChosen,
                onSelected: switch (row.onPressed) {
                  final choose? => (_) => choose(),
                  null => null,
                },
                enabled: row.onPressed != null,
                focusNode: node,
              ),
            ),
          SizedBox(height: grid.size(10)),
          // As wide as a month gets, and no wider.
          Align(heightFactor: 1, child: calendar),
        ],
      );
    }
    // The names as high as the calendar, whatever number of them there is.
    final names = _sizeOf(context, 104);
    Widget list() => _ListFrame(
      child: SingleChildScrollView(
        primary: false,
        child: _Rows(
          semanticLabel: details.field.label,
          rows: _closing(details.dateRows),
        ),
      ),
    );
    // With large text in a narrow window they stand above it.
    if (MediaQuery.sizeOf(context).width < _sizeOf(context, 300)) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: grid.size(6),
        children: [
          SizedBox(
            height: _sizeOf(context, 82),
            width: double.infinity,
            child: list(),
          ),
          calendar,
        ],
      );
    }
    return Stack(
      children: [
        Padding(
          padding: EdgeInsetsDirectional.only(start: names + grid.size(6)),
          child: calendar,
        ),
        PositionedDirectional(
          start: 0,
          top: 0,
          bottom: 0,
          width: names,
          child: list(),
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
    if (Win95Theme.isTouched(context)) {
      return _field(
        context,
        isOpen: false,
        onOpen: () => Navigator.of(context, rootNavigator: true).push(
          win95SheetRoute<void>(
            context: context,
            title: Text(details.field.label),
            builder: (context) => _Dates(
              details: details,
              currentDate: currentDate,
              onChosen: () => Navigator.of(context).pop(),
            ),
          ),
        ),
      );
    }
    return RawPopover(
      semanticLabel: details.field.label,
      motion: win95MotionOf(context),
      closeMotion: RawMotion.none,
      placement: const RawPopoverPlacement(
        gap: 0,
        matchAnchorWidth: false,
        fit: RawPopoverFit.whole,
      ),
      anchorBuilder: (context, anchor) =>
          _field(context, isOpen: anchor.isOpen, onOpen: anchor.toggle),
      overlayBuilder: (context, info) => Win95FilterEditor._surface(
        context,
        info,
        _Dates(
          details: details,
          currentDate: currentDate,
          onChosen: info.close,
        ),
      ),
    );
  }

  Widget _field(
    BuildContext context, {
    required bool isOpen,
    required VoidCallback onOpen,
  }) {
    final layers = [Win95Theme.of(context).selectStyle];
    final value = details.value;
    final label = value is RawFilterDate
        ? details.words.dateLabel(value)
        : null;
    return RawTapTargetPadding(
      child: RawButton(
        onPressed: details.onChanged == null ? null : onOpen,
        focusOnClick: true,
        expanded: isOpen,
        semanticLabel: details.field.label,
        semanticValue: label,
        mouseCursor: win95Cursor(layers),
        builder: (context, states, _) => Win95SelectFace(
          label: label,
          isOpen: isOpen,
          states: states,
          layers: layers,
        ),
      ),
    );
  }
}

// The sunk frame of a list.
class _ListFrame extends StatelessWidget {
  const _ListFrame({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = Win95Theme.of(context).colors;
    return Win95Paint(
      painter: (canvas) => win95ListFrame(canvas, c),
      child: Padding(
        padding: EdgeInsets.all(Win95Grid.of(context).size(2)),
        child: child,
      ),
    );
  }
}

// The rows of a list in a pane or a sheet.
class _Rows extends StatelessWidget {
  const _Rows({required this.semanticLabel, required this.rows});

  final String semanticLabel;
  final List<RawFilterRow> rows;

  @override
  Widget build(BuildContext context) {
    final c = Win95Theme.of(context).colors;
    return RawFilterRows(
      semanticLabel: semanticLabel,
      rows: rows,
      mouseCursor: SystemMouseCursors.basic,
      separator: Win95Paint(
        size: (1, 5),
        painter: (canvas) => canvas.rect(0, 2, canvas.width, 1, c.divider),
        child: const SizedBox(width: double.infinity),
      ),
      rowBuilder: (context, row, states) {
        final size = win95TickBoxSize(context);
        final times = win95TimesOf(
          context,
          Win95Theme.of(context).textTheme.body,
        );
        return Win95ListRow(
          label: row.label,
          icon: row.isCheckbox
              ? Win95Paint(
                  size: (size * times, size * times),
                  painter: (canvas) => win95TickBox(
                    canvas,
                    c,
                    size: size,
                    times: times,
                    checked: row.isChosen,
                  ),
                )
              : row.leading,
          states: states,
          isChosen: row.isChosen && !row.isCheckbox,
          dotted: states.contains(WidgetState.focused),
        );
      },
    );
  }
}
