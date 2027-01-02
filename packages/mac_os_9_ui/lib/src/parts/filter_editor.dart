import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../grid/row.dart';
import '../theme/theme.dart';
import 'bevel_button.dart';
import 'button.dart';
import 'button_group.dart';
import 'calendar.dart';
import 'chip.dart';
import 'choices.dart';
import 'common.dart';
import 'defaults.dart';
import 'group_box.dart';
import 'icon.dart';
import 'icon_button.dart';
import 'list.dart';
import 'menu_surface.dart';
import 'pane.dart';
import 'select.dart';
import 'sheet.dart';
import 'tag_input.dart';
import 'text_field.dart';
import 'window_scope.dart';

/// Lets people put conditions together, such as "Due date: before Friday", to see
/// only the rows of your app that they ask for.
///
/// Each condition is a button that opens to be changed, with one beside it that
/// removes it. With a finger it opens in a sheet. With
/// [MacOs9FilterEditor.panel] the conditions stand open in rows, as when one
/// looks for files.
///
/// ```dart
/// MacOs9FilterEditor(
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
class MacOs9FilterEditor extends StatelessWidget {
  /// A bar with a button for each condition of [filter].
  const MacOs9FilterEditor({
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
  const MacOs9FilterEditor.panel({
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
    final grid = MacOs9Grid.of(context);
    final inSheet = MacOs9Theme.isTouched(context);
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
            motion: RawMotion.none,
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
              runSpacing: grid.size(6),
              children: [...blocks, add],
            ),
            surfaceBuilder: _surface,
            placement: placement,
            motion: RawMotion.none,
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
        child: MacOs9Button(
          icon: const MacOs9Icon(MacOs9Icons.add),
          focusNode: details.focusNode,
          onPressed: details.onPressed,
          child: Text(details.label),
        ),
      );

  static Widget _fields(BuildContext context, RawFilterSelectDetails details) {
    final rows = _Rows(
      semanticLabel: details.semanticLabel,
      rows: details.rows,
      isMenu: true,
    );
    return MacOs9Theme.isTouched(context)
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
      MacOs9Select<int>(
        semanticLabel: details.semanticLabel,
        items: [
          for (final (i, label) in details.labels.indexed)
            MacOs9SelectItem(value: i, label: label),
        ],
        value: details.selected,
        onChanged: details.onSelected,
      );

  static Widget _surface(
    BuildContext context,
    RawPopoverInfo info,
    Widget child,
  ) => MacOs9Defaults(
    isDialog: true,
    child: ConstrainedBox(
      constraints: BoxConstraints.loose(info.maxSize),
      child: MacOs9Pane(
        layers: [MacOs9Theme.of(context).popoverStyle],
        child: child,
      ),
    ),
  );

  static Route<Object?> _sheet(
    BuildContext context,
    Widget child,
    String semanticLabel,
  ) => macOs9SheetRoute<Object?>(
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
double _sizeOf(BuildContext context, int pixels) => MacOs9Grid.of(
  context,
).size(pixels * macOs9TimesOf(context, MacOs9Theme.of(context).textTheme.body));

double _gapOf(BuildContext context) =>
    MacOs9Grid.of(context).size(MacOs9Theme.isTouched(context) ? 10 : 8);

// A condition in the bar, and joined to it the button that removes it.
class _Block extends StatelessWidget {
  const _Block({required this.details});

  final RawFilterChipDetails details;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: BoxConstraints(maxWidth: _sizeOf(context, 320)),
    child: MacOs9ButtonGroup(
      children: [
        RawOpener(
          isOpen: details.isOpen,
          child: MacOs9BevelButton(
            focusNode: details.focusNode,
            isSelected: details.isOpen,
            onPressed: details.onPressed,
            child: Text(details.label),
          ),
        ),
        // Backspace and Delete remove it, so Tab passes it by.
        if (details.onDeleted case final onDeleted?)
          ExcludeFocus(
            child: MacOs9IconButton(
              icon: const MacOs9Icon(MacOs9Icons.close),
              semanticLabel: details.deleteLabel,
              onPressed: onDeleted,
            ),
          ),
      ],
    ),
  );
}

class _Condition extends StatelessWidget {
  const _Condition({required this.details});

  final RawFilterConditionDetails details;

  bool get _hasDates =>
      details.kind == RawFilterKind.date && details.value != null;

  bool get _isLast => details.operatorComesLast && details.value != null;

  @override
  Widget build(BuildContext context) {
    final touched = MacOs9Theme.isTouched(context);
    final delete = _Delete(
      label: details.deleteLabel,
      onPressed: details.onDeleted,
    );
    if (details.isInPanel) {
      return LayoutBuilder(
        builder: (context, box) =>
            box.maxWidth < _sizeOf(context, touched ? 560 : 400)
            ? _stacked(context, delete)
            : _inRow(context, delete),
      );
    }
    if (touched) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: MacOs9Grid.of(context).size(14),
        children: [
          _stacked(context, null),
          MacOs9Button(
            onPressed: details.onDeleted,
            child: Text(
              RawWidgetsLocalizations.of(context).deleteButtonTooltip,
            ),
          ),
        ],
      );
    }
    return SizedBox(
      width: _hasDates ? null : _sizeOf(context, 290),
      child: _hasDates
          ? IntrinsicWidth(child: _stacked(context, delete))
          : _stacked(context, delete),
    );
  }

  Widget _inRow(BuildContext context, Widget delete) {
    final touched = MacOs9Theme.isTouched(context);
    // On the line of a text field, which is higher than a pop-up button.
    Widget level(Widget part) => touched
        ? part
        : Padding(
            padding: EdgeInsets.only(top: MacOs9Grid.of(context).size(2)),
            child: part,
          );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: _gapOf(context),
      children: [
        for (final part in details.parts)
          identical(part, details.value)
              ? Expanded(child: _hasDates ? level(part) : part)
              : SizedBox(
                  width: _sizeOf(context, touched ? 150 : 120),
                  child: level(part),
                ),
        if (details.value == null) const Spacer(),
        level(delete),
      ],
    );
  }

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

// The button that removes a condition or a group.
class _Delete extends StatelessWidget {
  const _Delete({required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => MacOs9IconButton(
    icon: const MacOs9Icon(MacOs9Icons.close),
    semanticLabel: label,
    onPressed: onPressed,
  );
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
      spacing: MacOs9Grid.of(context)
          .size(MacOs9Theme.isTouched(context) ? 14 : 10),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: SizedBox(
                width: _sizeOf(context, 150),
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
    if (isInner) return MacOs9GroupBox(child: group);
    return !isOpened || MacOs9Theme.isTouched(context)
        ? group
        : SizedBox(width: _sizeOf(context, 500), child: group);
  }
}

// The control for a value, by what the field holds.
class _Value extends StatelessWidget {
  const _Value({required this.details, required this.currentDate});

  final RawFilterValueDetails details;
  final DateTime? currentDate;

  @override
  Widget build(BuildContext context) => switch (details.field.kind) {
    // A field round the text makes it one control with the steps of a number.
    RawFilterKind.text ||
    RawFilterKind.number ||
    RawFilterKind.money => RawInputDecorator(
      builder: (context, parts) => parts.control,
      child: _value(context),
    ),
    _ => _value(context),
  };

  Widget _value(BuildContext context) => RawFilterValue(
    details: details,
    entryBuilder: (context, entry) => _Entry(entry: entry),
    rangeBuilder: (context, start, end) => Row(
      spacing: _gapOf(context),
      children: [
        Expanded(child: start),
        ExcludeSemantics(
          child: macOs9Label(
            const Text('–'),
            style: MacOs9Theme.of(context).textTheme.body,
            color: MacOs9Theme.of(context).colors.text,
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
    searchBuilder: (context) => MacOs9TagInput<RawFilterOption>(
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
        minHeight: MacOs9Grid.of(context)
            .size(MacOs9Theme.isTouched(context) ? macOs9TouchHeight : 24),
      ),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        heightFactor: 1,
        child: MacOs9RadioGroup<int>(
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
    final theme = MacOs9Theme.of(context);
    final c = theme.colors;
    final sign = switch (entry.sign) {
      final sign? => ExcludeSemantics(
        child: macOs9Label(
          Text(sign),
          style: theme.textTheme.body,
          color: entry.enabled ? c.secondaryText : c.disabledText,
        ),
      ),
      null => null,
    };
    return RawInputDecorator(
      isError: entry.states.contains(WidgetState.error),
      builder: (context, parts) => parts.control,
      child: MacOs9TextField(
        controller: entry.controller,
        focusNode: entry.focusNode,
        enabled: entry.enabled,
        keyboardType: entry.keyboardType,
        inputFormatters: entry.inputFormatters,
        onChanged: entry.onChanged,
        onEditingComplete: entry.onEditingComplete,
        leading: entry.signFirst ? sign : null,
        trailing: entry.signFirst ? null : sign,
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
    final grid = MacOs9Grid.of(context);
    final now = currentDate ?? DateTime.now();
    final day = DateTime(now.year, now.month, now.day);
    final calendar = MacOs9Calendar(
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
    if (MacOs9Theme.isTouched(context)) {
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
              chipBuilder: (context, row, node) => MacOs9Chip(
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
    final names = _sizeOf(context, 120);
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
    if (MediaQuery.sizeOf(context).width < _sizeOf(context, 340)) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: grid.size(6),
        children: [
          SizedBox(
            height: _sizeOf(context, 94),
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
    if (MacOs9Theme.isTouched(context)) {
      return _field(
        context,
        isOpen: false,
        onOpen: () => Navigator.of(context, rootNavigator: true).push(
          macOs9SheetRoute<void>(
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
      motion: RawMotion.none,
      closeMotion: RawMotion.none,
      placement: RawPopoverPlacement(
        gap: MacOs9Grid.of(context).size(2),
        matchAnchorWidth: false,
        fit: RawPopoverFit.whole,
      ),
      anchorBuilder: (context, anchor) =>
          _field(context, isOpen: anchor.isOpen, onOpen: anchor.toggle),
      overlayBuilder: (context, info) => MacOs9FilterEditor._surface(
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
    final layers = [MacOs9Theme.of(context).selectStyle];
    final value = details.value;
    final label = value is RawFilterDate
        ? details.words.dateLabel(value)
        : null;
    final shown = label == null
        ? null
        : MacOs9SelectItem<Object>(value: label, label: label);
    return RawTapTargetPadding(
      child: RawButton(
        onPressed: details.onChanged == null ? null : onOpen,
        expanded: isOpen,
        semanticLabel: details.field.label,
        semanticValue: label,
        mouseCursor: macOs9Cursor(layers),
        builder: (context, states, _) => MacOs9PopUpFace(
          items: [?shown],
          chosen: shown,
          isOpen: isOpen,
          states: states,
          layers: layers,
        ),
      ),
    );
  }
}

// The white box of a list.
class _ListFrame extends StatelessWidget {
  const _ListFrame({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = MacOs9Theme.of(context).colors;
    return MacOs9Paint(
      painter: (canvas) => macOs9ListFrame(canvas, c),
      child: Padding(
        padding: EdgeInsets.all(MacOs9Grid.of(context).size(2)),
        child: child,
      ),
    );
  }
}

// The rows of a list in a pane or a sheet.
class _Rows extends StatelessWidget {
  const _Rows({
    required this.semanticLabel,
    required this.rows,
    this.isMenu = false,
  });

  final String semanticLabel;
  final List<RawFilterRow> rows;

  // Whether they are commands, which are dark under the pointer.
  final bool isMenu;

  @override
  Widget build(BuildContext context) => RawFilterRows(
    semanticLabel: semanticLabel,
    rows: rows,
    mouseCursor: SystemMouseCursors.basic,
    separator: const MacOs9MenuLine(),
    rowBuilder: (context, row, states) => isMenu
        ? MacOs9MenuRow(label: row.label, states: states)
        : _row(context, row, macOs9Shown(context, states)),
  );

  Widget _row(BuildContext context, RawFilterRow row, Set<WidgetState> states) {
    final theme = MacOs9Theme.of(context);
    final c = theme.colors;
    final text = theme.textTheme.list;
    final times = macOs9TimesOf(context, text);
    final size = macOs9BoxSizeOf(context);
    final touched = MacOs9Theme.isTouched(context);
    final disabled = states.contains(WidgetState.disabled);
    final lit =
        !disabled &&
        !row.isCheckbox &&
        (row.isChosen || states.contains(WidgetState.pressed));
    final ink = disabled
        ? c.disabledText
        : lit
        ? c.onPressed
        : c.fieldText;
    final leading = row.isCheckbox
        ? MacOs9GridScope(
            grid: MacOs9Grid.of(context).enlarged(times),
            child: MacOs9Paint(
              size: (size, size),
              painter: (canvas) => macOs9CheckboxFace(
                canvas,
                0,
                0,
                c,
                states.difference(const {WidgetState.focused}),
                size: size,
                checked: row.isChosen,
              ),
            ),
          )
        : row.leading;
    return MacOs9Paint(
      minSize: (
        0,
        macOs9RowHeight(context, math.max(18 * times, (size + 6) * times)),
      ),
      painter: (canvas) {
        final w = canvas.width, h = canvas.height;
        if (lit) canvas.rect(0, 0, w, h, c.highlight);
        if (states.contains(WidgetState.focused)) {
          macOs9FocusLines(
            canvas,
            2,
            2,
            w - 4,
            h - 4,
            lit ? c.onPressed : c.focus,
          );
        }
      },
      child: macOs9Padding(
        context,
        MacOs9Row(
          children: [
            if (leading != null)
              macOs9Padding(
                context,
                ExcludeSemantics(child: leading),
                end: 6 * times,
              ),
            Expanded(
              child: macOs9Label(Text(row.label), style: text, color: ink),
            ),
          ],
        ),
        start: touched ? 10 : 6,
        end: touched ? 10 : 6,
      ),
    );
  }
}
