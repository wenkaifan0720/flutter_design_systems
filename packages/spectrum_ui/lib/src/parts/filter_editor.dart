import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/theme.dart';
import 'action_button.dart';
import 'button.dart';
import 'calendar.dart';
import 'choices.dart';
import 'common.dart';
import 'field.dart';
import 'menu.dart';
import 'opening.dart';
import 'picker.dart';
import 'sheet.dart';
import 'tag.dart';
import 'tag_input.dart';
import 'text_field.dart';

/// Lets people put conditions together, such as "Due date: before Friday", to
/// see only the rows of your app that they ask for.
///
/// Each condition is a tag that opens to be changed. On a phone it opens in a
/// sheet.
///
/// ```dart
/// SpectrumFilterEditor(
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
/// {@category Inputs}
class SpectrumFilterEditor extends StatelessWidget {
  /// A bar with a tag for each condition of [filter].
  const SpectrumFilterEditor({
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
  const SpectrumFilterEditor.panel({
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
    gap: 8,
    margin: 12,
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
            motion: spectrumOpeningMotion,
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
            placement: _placement,
            motion: spectrumOpeningMotion,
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
        child: Row(spacing: 8, children: [...tags, add]),
      );

  // A condition in the bar.
  static Widget _tag(BuildContext context, RawFilterChipDetails details) =>
      ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: _inSheet(context)
              ? MediaQuery.sizeOf(context).width - 32
              : _Metrics.tag * _Metrics.scaleOf(context),
        ),
        // Backspace and Delete remove it, so Tab passes its cross by.
        child: SpectrumOneStop(
          child: SpectrumOpener(
            isOpen: details.isOpen,
            child: RawOpener(
              isOpen: details.isOpen,
              child: SpectrumTag(
                label: Text(
                  details.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                focusNode: details.focusNode,
                enabled: details.onPressed != null,
                onPressed: details.onPressed ?? () {},
                onRemoved: details.onDeleted,
                removeLabel: details.deleteLabel,
              ),
            ),
          ),
        ),
      );

  static Widget _add(BuildContext context, RawFilterAddDetails details) {
    final isOpen = !details.isGroup && details.isOpen;
    return RawOpener(
      isOpen: details.isGroup ? null : isOpen,
      child: SpectrumOpener(
        isOpen: isOpen,
        child: SpectrumActionButton(
          quiet: true,
          icon: const SpectrumIcon(SpectrumIcons.add),
          focusNode: details.focusNode,
          onPressed: details.onPressed,
          child: Text(details.label),
        ),
      ),
    );
  }

  static Widget _fields(BuildContext context, RawFilterSelectDetails details) {
    final rows = _Rows(
      semanticLabel: details.semanticLabel,
      rows: details.rows,
      hasTicks: false,
    );
    return _inSheet(context)
        ? rows
        : ConstrainedBox(
            constraints: const BoxConstraints(minWidth: _Metrics.fields),
            child: IntrinsicWidth(
              child: Padding(padding: const EdgeInsets.all(8), child: rows),
            ),
          );
  }

  static Widget _condition(
    BuildContext context,
    RawFilterConditionDetails details,
  ) => _Condition(details: details);

  static Widget _select(BuildContext context, RawFilterSelectDetails details) =>
      SpectrumPicker<int>(
        semanticLabel: details.semanticLabel,
        items: [
          for (final (i, label) in details.labels.indexed)
            SpectrumPickerItem(value: i, label: label),
        ],
        value: details.selected,
        onChanged: details.onSelected,
      );

  static Widget _surface(
    BuildContext context,
    RawPopoverInfo info,
    Widget child,
  ) => ConstrainedBox(
    constraints: BoxConstraints(maxHeight: info.maxSize.height),
    child: SpectrumFloating(
      info: info,
      layers: [SpectrumTheme.of(context).popoverStyle],
      clip: true,
      child: SingleChildScrollView(primary: false, child: child),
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
  }) => spectrumSheetRoute<T>(
    context: context,
    semanticLabel: semanticLabel,
    title: Text(title),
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

abstract final class _Metrics {
  // How much larger than usual the texts and the fields are, for widths that
  // hold them.
  static double scaleOf(BuildContext context) =>
      MediaQuery.textScalerOf(context).scale(14) /
      14 *
      SpectrumTheme.of(context).textTheme.scale.factor;

  static SpectrumPart partOf(BuildContext context) => SpectrumPart(
    context,
    const [],
    const {},
    size: SpectrumFormScope.sizeOf(context, null),
  );

  // The greatest width of a tag.
  static const double tag = 420;
  // The least width of the list of fields.
  static const double fields = 192;
  // The width of a popover with a value to type or to choose.
  static const double popover = 376;
  // The width of a popover with a group.
  static const double group = 680;
  // The widths of the field and the operator in a row of a panel.
  static const double part = 152;
  // From here on the three parts of a condition stand in one row.
  static const double row = 560;
  // The names of the dates, beside the calendar.
  static const double names = 184;
  // The space round what a popover holds.
  static const double inset = 16;
}

class _Condition extends StatelessWidget {
  const _Condition({required this.details});

  final RawFilterConditionDetails details;

  @override
  Widget build(BuildContext context) {
    final inSheet = SpectrumFilterEditor._inSheet(context);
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
        spacing: 16,
        children: [
          _stacked(null),
          SpectrumButton(
            variant: SpectrumButtonVariant.secondary,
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
    spacing: 8,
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
    spacing: 8,
    children: [
      Expanded(child: details.field),
      if (!_isLast) Expanded(child: details.operator),
      ?delete,
    ],
  );

  Widget _stacked(Widget? delete) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 8,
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
          padding: const EdgeInsets.all(_Metrics.inset).copyWith(top: 0),
          child: details.operator,
        ),
    ],
  );
}

// The button that removes a condition or a group.
class _Delete extends StatelessWidget {
  const _Delete({required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => SpectrumActionButton.icon(
    quiet: true,
    icon: const SpectrumIcon(SpectrumIcons.delete),
    semanticLabel: label,
    onPressed: onPressed,
    size: SpectrumFormScope.sizeOf(context, null),
  );
}

class _Group extends StatelessWidget {
  const _Group({required this.details, required this.isOpened});

  final RawFilterGroupDetails details;

  // Whether it stands in a popover or a sheet, opened by a tag of the bar.
  final bool isOpened;

  @override
  Widget build(BuildContext context) {
    final isInner = details.level > 0;
    final group = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          spacing: 8,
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
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [details.addFilter, ?details.addGroup],
        ),
      ],
    );
    if (isInner) {
      final part = _Metrics.partOf(context);
      return SpectrumSurface(
        face: SpectrumFace(
          line: part.colors.gray[part.colors.isDark ? 300 : 200],
          radius: part.corners.card,
        ),
        child: Padding(
          padding: const EdgeInsets.all(_Metrics.inset),
          child: group,
        ),
      );
    }
    return !isOpened || SpectrumFilterEditor._inSheet(context)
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
    // In a popover it stands clear of the edges; a sheet has room of its own.
    final isBare = details.isInPanel || SpectrumFilterEditor._inSheet(context);
    Widget inset(Widget child) => isBare
        ? child
        : Padding(
            padding: const EdgeInsets.all(_Metrics.inset).copyWith(top: 0),
            child: child,
          );
    return RawFilterValue(
      details: details,
      entryBuilder: (context, entry) =>
          details.operator == RawFilterOperator.between
          ? _Entry(entry: entry)
          : inset(_Entry(entry: entry)),
      rangeBuilder: (context, start, end) {
        final part = _Metrics.partOf(context);
        return inset(
          Row(
            spacing: 8,
            children: [
              Expanded(child: start),
              ExcludeSemantics(
                child: Text(
                  '–',
                  style: part.words.copyWith(color: part.colors.subdued),
                ),
              ),
              Expanded(child: end),
            ],
          ),
        );
      },
      dateBuilder: (context) => details.isInPanel
          ? _DateField(details: details, currentDate: currentDate)
          : _Dates(
              details: details,
              currentDate: currentDate,
              isBeside: !SpectrumFilterEditor._inSheet(context),
            ),
      // The rows stand as those of a menu.
      optionsBuilder: (context, rows) => Padding(
        padding: isBare
            ? EdgeInsets.zero
            : const EdgeInsets.all(8).copyWith(top: 0),
        child: _Rows(semanticLabel: details.field.label, rows: rows),
      ),
      searchBuilder: (context) => inset(_tags(context)),
      yesNoBuilder: (context, answers) {
        final radios = SpectrumRadioGroup<int>(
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
            minHeight: _Metrics.partOf(context).heightOf(context),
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
    return SpectrumTagInput<RawFilterOption>(
      semanticLabel: field.label,
      values: details.selectedOptions,
      options: field.options,
      search: field.search,
      debounceDuration: field.search == null
          ? null
          : const Duration(milliseconds: 250),
      displayStringForOption: (option) => option.label,
      enabled: details.onOptionsChanged != null,
      onChanged: details.onOptionsChanged ?? (_) {},
    );
  }
}

// A text field for words, a number or an amount, whose name is round it.
class _Entry extends StatelessWidget {
  const _Entry({required this.entry});

  final RawFilterEntryDetails entry;

  @override
  Widget build(BuildContext context) {
    final size = SpectrumFormScope.sizeOf(context, null);
    final layers = [SpectrumTheme.of(context).textFieldStyle];
    final part = SpectrumPart(context, layers, entry.states, size: size);
    final words = part.text(part.words, part.ink(part.inkOwn));
    final sign = switch (entry.sign) {
      final sign? => Padding(
        padding: entry.signFirst
            ? const EdgeInsetsDirectional.only(end: 4)
            : const EdgeInsetsDirectional.only(start: 4),
        child: ExcludeSemantics(
          child: RawCapCenter(
            child: Text(
              sign,
              style: part.text(
                part.words,
                entry.enabled ? part.colors.subdued : part.colors.disabled,
              ),
            ),
          ),
        ),
      ),
      null => null,
    };
    return RawTextField(
      controller: entry.controller,
      focusNode: entry.focusNode,
      enabled: entry.enabled,
      isError: entry.states.contains(WidgetState.error),
      keyboardType: entry.keyboardType,
      inputFormatters: entry.inputFormatters,
      onChanged: entry.onChanged,
      onEditingComplete: entry.onEditingComplete,
      style: words,
      cursorColor: part.ink(part.colors.body),
      cursorWidth: 1,
      builder: (context, details) => SpectrumFieldBox(
        layers: layers,
        states: {...details.states, ...entry.states},
        size: size,
        leading: entry.signFirst ? sign : null,
        trailing: entry.signFirst ? null : sign,
        child: spectrumEntry(
          details,
          part,
          words,
          hintText: null,
          oneLine: true,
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

  static double calendarOf(BuildContext context) =>
      SpectrumMonths.widthOf(context) + 2 * _Metrics.inset;

  static double widthOf(BuildContext context) =>
      _namesOf(context) + calendarOf(context);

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
    final calendar = SpectrumCalendar(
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
      final inSheet = SpectrumFilterEditor._inSheet(context);
      final round = inSheet
          ? EdgeInsets.zero
          : const EdgeInsets.symmetric(horizontal: _Metrics.inset);
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          // The single days, and below them the longer times.
          for (final dates in details.dateGroups)
            Padding(
              padding: round,
              child: RawFilterRows.chips(
                semanticLabel: details.field.label,
                rows: _closing(dates),
                chipBuilder: (context, row, node) => SpectrumTag(
                  label: Text(row.label),
                  selected: row.isChosen,
                  enabled: row.onPressed != null,
                  onSelected: (_) => row.onPressed?.call(),
                  focusNode: node,
                ),
              ),
            ),
          Padding(
            padding: round.copyWith(bottom: inSheet ? 0 : 16),
            child: Center(child: calendar),
          ),
        ],
      );
    }
    // As tall as the calendar, whatever number of names there is.
    return Stack(
      children: [
        Padding(
          padding: EdgeInsetsDirectional.fromSTEB(
            _namesOf(context) + _Metrics.inset,
            0,
            _Metrics.inset,
            _Metrics.inset,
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
            // Under the field's edge, with room for the ring of the focus.
            padding: const EdgeInsetsDirectional.only(start: 8, bottom: 8),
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
    if (SpectrumFilterEditor._inSheet(context)) {
      return _field(
        context,
        isOpen: false,
        onOpen: () => Navigator.of(context, rootNavigator: true).push(
          SpectrumFilterEditor._sheetRoute<void>(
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
      motion: spectrumOpeningMotion,
      placement: SpectrumFilterEditor._placement,
      anchorBuilder: (context, anchor) =>
          _field(context, isOpen: anchor.isOpen, onOpen: anchor.toggle),
      overlayBuilder: (context, info) {
        final width = _Dates.widthOf(context);
        final isBeside = info.maxSize.width >= width;
        return SpectrumFilterEditor._surface(
          context,
          info,
          Padding(
            padding: const EdgeInsets.only(top: _Metrics.inset),
            child: SizedBox(
              width: isBeside ? width : _Dates.calendarOf(context),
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
    final size = SpectrumFormScope.sizeOf(context, null);
    final layers = [SpectrumTheme.of(context).textFieldStyle];
    final value = details.value;
    final words = value is RawFilterDate ? details.words.dateLabel(value) : '';
    return RawButton(
      onPressed: details.onChanged == null ? null : onOpen,
      expanded: isOpen,
      semanticLabel: details.field.label,
      semanticValue: words,
      excludeSemantics: true,
      mouseCursor: SpectrumPart.cursor(
        layers,
        enabled: details.onChanged != null,
      ),
      builder: (context, states, _) {
        final part = SpectrumPart(context, layers, states, size: size);
        return SpectrumFieldBox(
          layers: layers,
          states: {...states, if (isOpen) WidgetState.hovered},
          size: size,
          padding: EdgeInsetsDirectional.only(
            start: part.edge,
            end: spectrumFieldKeysEnd(part),
          ),
          trailing: SpectrumFieldKey(
            sign: const SpectrumIcon(SpectrumIcons.calendar),
            // The ring is round the whole field.
            states: {
              ...states.difference(const {WidgetState.focused}),
              if (isOpen) WidgetState.hovered,
            },
            size: size,
          ),
          child: Text(
            words,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: part.text(
              part.words,
              part.ink(
                part.isDisabled ? part.colors.disabled : part.colors.body,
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
  const _Rows({
    required this.semanticLabel,
    required this.rows,
    this.hasTicks = true,
  });

  final String semanticLabel;
  final List<RawFilterRow> rows;

  // Whether a row can be chosen, not only pressed.
  final bool hasTicks;

  @override
  Widget build(BuildContext context) {
    final size = SpectrumFormScope.sizeOf(context, null);
    final columns = SpectrumMenuColumns(
      ticks: hasTicks,
      icons: rows.any((row) => row.leading != null),
    );
    return RawFilterRows(
      semanticLabel: semanticLabel,
      rows: rows,
      separator: SpectrumMenuLine(size: size),
      mouseCursor: SystemMouseCursors.basic,
      rowBuilder: (context, row, states) => SpectrumMenuRow(
        label: Text(row.label),
        leading: row.leading,
        chosen: row.isChosen,
        hasCheckbox: row.isCheckbox,
        states: states,
        columns: columns,
        size: size,
        isRingInside: true,
      ),
    );
  }
}
