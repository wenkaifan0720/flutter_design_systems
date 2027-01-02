import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../icons/marks.dart';
import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/metrics.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'calendar.dart';
import 'choices.dart';
import 'common.dart';
import 'dropdown.dart';
import 'field.dart';
import 'input.dart';
import 'multi_select.dart';
import 'opening.dart';
import 'picker.dart';
import 'popup.dart';
import 'route_theme.dart';
import 'select.dart';
import 'tag.dart';

/// Lets people put conditions together, such as "Due date: before Friday", to
/// see only the rows of your app that they ask for.
///
/// Each condition is a label that opens to be changed, as in the LightFilter of
/// Ant Design's ProComponents. On a phone it opens in a sheet.
///
/// ```dart
/// AntFilterEditor(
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
class AntFilterEditor extends StatelessWidget {
  /// A bar with a label for each condition of [filter].
  const AntFilterEditor({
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
  const AntFilterEditor.panel({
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
    final isPhone = AntTheme.of(context).isMobile;
    const placement = RawPopoverPlacement(
      gap: 4,
      margin: 8,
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
            motion: antPopoverMotion,
            routeBuilder: isPhone ? _sheet : null,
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
            layoutBuilder: isPhone ? _line : null,
            surfaceBuilder: _surface,
            placement: placement,
            motion: antPopoverMotion,
            routeBuilder: isPhone ? _sheet : null,
            useRootNavigator: true,
            words: words,
            semanticLabel: semanticLabel,
          );
  }

  // A phone's bar is one line.
  static Widget _line(BuildContext context, List<Widget> chips, Widget add) =>
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(spacing: 8, children: [...chips, add]),
      );

  static Widget _chip(BuildContext context, RawFilterChipDetails details) =>
      _FilterLabel(details: details);

  // In the bar it has no frame, below the conditions of a group a dashed one.
  static Widget _add(BuildContext context, RawFilterAddDetails details) =>
      RawOpener(
        isOpen: details.isGroup ? null : details.isOpen,
        child: AntButton(
          type:
              details.isGroup ||
                  context.findAncestorWidgetOfExactType<_Group>() != null
              ? AntButtonType.dashed
              : AntButtonType.text,
          icon: const AntIcon(AntIcons.plusOutlined),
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
    return AntTheme.of(context).isMobile
        ? rows
        : ConstrainedBox(
            constraints: const BoxConstraints(minWidth: _Metrics.fields),
            child: IntrinsicWidth(
              child: Padding(padding: const EdgeInsets.all(4), child: rows),
            ),
          );
  }

  static Widget _condition(
    BuildContext context,
    RawFilterConditionDetails details,
  ) => _Condition(details: details);

  static Widget _select(BuildContext context, RawFilterSelectDetails details) =>
      _Select(details: details);

  static Widget _surface(
    BuildContext context,
    RawPopoverInfo info,
    Widget child,
  ) => AntFloating(
    info: info,
    layers: [AntTheme.of(context).popoverStyle],
    child: ConstrainedBox(
      constraints: BoxConstraints(maxHeight: info.maxSize.height),
      child: SingleChildScrollView(primary: false, child: child),
    ),
  );

  static Route<Object?> _sheet(
    BuildContext context,
    Widget child,
    String semanticLabel,
  ) {
    final theme = AntTheme.of(context);
    final dressed = antRouteTheme(context);
    return RawBottomSheetRoute<Object?>(
      motion: antPopupMotion,
      barrierBuilder: antPhoneMask(theme.colors.mask, motion: antPopupMotion),
      barrierColor: theme.colors.mask,
      semanticLabel: semanticLabel,
      coversNavigationBar: true,
      useSafeArea: true,
      builder: (context, details) => dressed(
        AntPopup(
          onClose: details.close,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [const _SheetHead(), child],
            ),
          ),
        ),
      ),
    );
  }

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
  // The least width of the list of fields.
  static const double fields = 144;
  // The width of a popover with a value to type or to choose.
  static const double popover = 320;
  // The width of a popover with a group.
  static const double group = 600;
  // The widths of the field and the operator in a row of a panel.
  static const double part = 160;
  // From here on the three parts of a condition stand in one row.
  static const double row = 540;
  // The names of the dates beside the calendar.
  static const double names = 144;
  // The sign at the end of a label, and the space round it.
  static const double sign = 12;
  static const double signEdge = 8;
  static const double signGap = 4;
  // The space round what a popover and a sheet hold.
  static const double inset = 16;
  static const double phoneInset = 12;

  // Round the field and the operator, which are as high on a phone as a finger
  // needs.
  static EdgeInsets roundNames(BuildContext context) =>
      AntTheme.of(context).isMobile
      ? const EdgeInsets.symmetric(horizontal: phoneInset, vertical: 4)
      : const EdgeInsets.all(inset);

  static EdgeInsets round(BuildContext context) =>
      EdgeInsets.all(AntTheme.of(context).isMobile ? phoneInset : inset);
}

// The title of a phone's sheet, as over a phone's calendar for a range.
class _SheetHead extends StatelessWidget {
  const _SheetHead();

  @override
  Widget build(BuildContext context) {
    final theme = AntTheme.of(context);
    return Container(
      // Clear of the cross at the end.
      padding: const EdgeInsets.symmetric(horizontal: 42, vertical: 12),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: theme.colors.border)),
      ),
      child: Semantics(
        header: true,
        child: Text(
          RawWidgetsLocalizations.of(context).filtersButtonLabel,
          textAlign: TextAlign.center,
          style: theme.textTheme.large.copyWith(fontSize: 18),
        ),
      ),
    );
  }
}

// A condition in the bar. At its end it has an arrow, which is a cross under a
// mouse, and always one on a tablet and a phone.
class _FilterLabel extends StatefulWidget {
  const _FilterLabel({required this.details});

  final RawFilterChipDetails details;

  @override
  State<_FilterLabel> createState() => _FilterLabelState();
}

class _FilterLabelState extends State<_FilterLabel> {
  bool _isOver = false;
  // Whether the finger that is down came down on the arrow: it opens, as the
  // rest of the label.
  bool _isOnArrow = false;

  void _pressSign() =>
      (_isOnArrow ? widget.details.onPressed : widget.details.onDeleted)
          ?.call();

  @override
  Widget build(BuildContext context) {
    final details = widget.details;
    final enabled = details.onPressed != null;
    final isCross =
        enabled &&
        (_isOver || AntTheme.of(context).device != AntDevice.desktop);
    final end =
        _Metrics.signGap +
        MediaQuery.textScalerOf(context).scale(_Metrics.sign) +
        _Metrics.signEdge;
    return MouseRegion(
      onEnter: (_) => setState(() => _isOver = true),
      onExit: (_) => setState(() => _isOver = false),
      child: Stack(
        children: [
          RawOpener(
            isOpen: details.isOpen,
            child: Padding(
              padding: EdgeInsetsDirectional.only(end: end),
              child: RawButton(
                focusNode: details.focusNode,
                onPressed: details.onPressed,
                semanticLabel: details.label,
                mouseCursor: AntPart.cursor(const [], enabled: enabled),
                builder: (context, states, _) => _face(context, {
                  ...states,
                  if (_isOver && enabled) WidgetState.hovered,
                }, end),
              ),
            ),
          ),
          PositionedDirectional(
            end: 0,
            top: 0,
            bottom: 0,
            width: end,
            // By keys, Delete on the label does it.
            child: ExcludeFocus(
              child: Listener(
                onPointerDown: (_) => _isOnArrow = !isCross,
                onPointerUp: (_) => WidgetsBinding.instance
                    .addPostFrameCallback((_) => _isOnArrow = false),
                onPointerCancel: (_) => _isOnArrow = false,
                child: RawButton(
                  onPressed: enabled ? _pressSign : null,
                  semanticLabel: details.deleteLabel,
                  mouseCursor: AntPart.cursor(const [], enabled: enabled),
                  builder: (context, states, _) =>
                      _sign(context, states, isCross: isCross),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // The label, on a background that goes on under the sign, [end] wide.
  Widget _face(BuildContext context, Set<WidgetState> states, double end) {
    final part = AntPart(context, const [], states);
    final c = part.colors;
    final words = part.isMobile ? part.type.base : part.words;
    return AntPressable(
      child: antPale(
        part,
        Stack(
          clipBehavior: Clip.none,
          children: [
            PositionedDirectional(
              start: 0,
              end: -end,
              top: 0,
              bottom: 0,
              child: part.surface(
                AntFace(
                  fill: part.isDisabled
                      ? c.fillTertiary
                      : widget.details.isOpen
                      ? c.fill
                      : part.pick(c.fillSecondary, c.fill, c.fill),
                  radius: part.isMobile ? part.corner(6) : part.radius,
                ),
                child: const SizedBox.expand(),
              ),
            ),
            Container(
              constraints: BoxConstraints(
                minHeight: part.isMobile ? 32 : part.height,
              ),
              padding: const EdgeInsetsDirectional.only(
                start: _Metrics.signEdge,
              ),
              child: Align(
                widthFactor: 1,
                heightFactor: 1,
                child: Text(
                  widget.details.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: words.copyWith(color: part.inkOwn),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sign(
    BuildContext context,
    Set<WidgetState> states, {
    required bool isCross,
  }) {
    final part = AntPart(context, const [], states);
    final c = part.colors;
    return Padding(
      padding: const EdgeInsetsDirectional.only(
        start: _Metrics.signGap,
        end: _Metrics.signEdge,
      ),
      child: Center(
        child: AntIcon(
          isCross ? AntIcons.closeCircleFilled : AntIcons.downOutlined,
          size: _Metrics.sign,
          color: !isCross
              ? (part.isDisabled ? c.textQuaternary : c.textTertiary)
              : part.pick(
                  part.isMobile ? c.textTertiary : c.textQuaternary,
                  c.text,
                  c.text,
                ),
        ),
      ),
    );
  }
}

// The field, the operator, or whether all or any count.
class _Select extends StatelessWidget {
  const _Select({required this.details});

  final RawFilterSelectDetails details;

  @override
  Widget build(BuildContext context) => AntTheme.of(context).isMobile
      ? _PhoneSelect(details: details)
      : IntrinsicWidth(
          child: AntSelect<int>(
            semanticLabel: details.semanticLabel,
            popupMatchesWidth: false,
            options: [
              for (final (i, label) in details.labels.indexed)
                AntSelectOption(value: i, label: label),
            ],
            value: details.selected,
            onChanged: details.onSelected,
          ),
        );
}

// A control of a phone's that is only a text or an icon, on no background.
Widget _bare(AntPart part, AlignmentGeometry alignment, Widget child) =>
    AntPressable(
      alignment: alignment,
      child: antPale(
        part,
        part.surface(
          AntFace(
            fill: part.colors.fill.withValues(alpha: 0),
            radius: part.corners.sm,
            focusGap: 3,
          ),
          child: child,
        ),
      ),
    );

// The same on a phone, as the names in Ant Design Mobile's Dropdown: a text with
// a small arrow, which opens a wheel.
class _PhoneSelect extends StatefulWidget {
  const _PhoneSelect({required this.details});

  final RawFilterSelectDetails details;

  @override
  State<_PhoneSelect> createState() => _PhoneSelectState();
}

class _PhoneSelectState extends State<_PhoneSelect> {
  bool _isOpen = false;

  Future<void> _open() async {
    if (_isOpen) return;
    final labels = widget.details.labels;
    setState(() => _isOpen = true);
    final rows = await showAntPicker(
      context: context,
      semanticLabel: widget.details.semanticLabel,
      columns: [
        AntPickerColumn(
          semanticLabel: widget.details.semanticLabel,
          itemCount: labels.length,
          itemLabel: (i) => labels[i],
        ),
      ],
      selection: [widget.details.selected ?? 0],
    );
    if (!mounted) return;
    setState(() => _isOpen = false);
    if (rows != null) widget.details.onSelected?.call(rows.first);
  }

  @override
  Widget build(BuildContext context) {
    final details = widget.details;
    final selected = details.selected;
    final label = selected == null ? '' : details.labels[selected];
    final enabled = details.onSelected != null;
    return RawSelectKeys(
      isOpen: _isOpen,
      onOpen: enabled ? _open : null,
      child: RawOpener(
        isOpen: _isOpen,
        child: RawButton(
          onPressed: enabled ? _open : null,
          semanticLabel: details.semanticLabel,
          semanticValue: label,
          builder: (context, states, _) {
            final part = AntPart(context, const [], states);
            final c = part.colors;
            final ink = _isOpen || part.isPressed ? c.primary.base : c.text;
            return _bare(
              part,
              AlignmentDirectional.centerStart,
              ExcludeSemantics(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 4,
                  children: [
                    Flexible(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: part.type.base.copyWith(
                          fontSize: 15,
                          color: ink,
                        ),
                      ),
                    ),
                    AntIcon(
                      AntMarks.downFill,
                      size: 10,
                      color: _isOpen ? ink : c.textQuaternary,
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _Delete extends StatelessWidget {
  const _Delete({required this.semanticLabel, required this.onPressed});

  final String semanticLabel;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => !AntTheme.of(context).isMobile
      ? AntButton.icon(
          type: AntButtonType.text,
          icon: const AntIcon(AntIcons.deleteOutlined),
          semanticLabel: semanticLabel,
          onPressed: onPressed,
        )
      : RawButton(
          onPressed: onPressed,
          semanticLabel: semanticLabel,
          // The icon ends where the field below it does.
          builder: (context, states, _) {
            final part = AntPart(context, const [], states);
            return _bare(
              part,
              AlignmentDirectional.centerEnd,
              AntIcon(
                AntIcons.deleteOutlined,
                size: 18,
                color: part.isPressed
                    ? part.colors.textTertiary
                    : part.colors.text,
              ),
            );
          },
        );
}

class _Condition extends StatelessWidget {
  const _Condition({required this.details});

  final RawFilterConditionDetails details;

  @override
  Widget build(BuildContext context) {
    final isPhone = AntTheme.of(context).isMobile;
    final delete = _Delete(
      semanticLabel: details.deleteLabel,
      onPressed: details.onDeleted,
    );
    if (details.isInPanel) {
      return LayoutBuilder(
        builder: (context, box) {
          final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
          return isPhone || box.maxWidth < _Metrics.row * scale
              ? _stacked(context, delete)
              : _inRow(delete, scale);
        },
      );
    }
    final opened = _opened(context, isPhone ? null : delete);
    if (isPhone) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          opened,
          Padding(
            padding: const EdgeInsets.fromLTRB(
              _Metrics.phoneInset,
              16,
              _Metrics.phoneInset,
              16,
            ),
            child: AntButton(
              block: true,
              danger: true,
              onPressed: details.onDeleted,
              child: Text(
                RawWidgetsLocalizations.of(context).deleteButtonTooltip,
              ),
            ),
          ),
        ],
      );
    }
    return SizedBox(
      width: details.kind == RawFilterKind.date && details.value != null
          ? _Dates.widthOf(context)
          : _Metrics.popover,
      child: opened,
    );
  }

  Widget _inRow(Widget delete, double scale) => Row(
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

  bool get _isLast => details.operatorComesLast && details.value != null;

  // The field and the operator, each as wide as its text where there is room.
  Widget _names(BuildContext context, Widget? delete) => Row(
    spacing: AntTheme.of(context).isMobile ? 24 : 8,
    children: [
      Expanded(
        child: LayoutBuilder(
          builder: (context, box) => Row(
            spacing: AntTheme.of(context).isMobile ? 24 : 8,
            children: [
              Flexible(child: details.field),
              if (!_isLast)
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: 0.6 * box.maxWidth),
                  child: details.operator,
                ),
            ],
          ),
        ),
      ),
      ?delete,
    ],
  );

  Widget _stacked(BuildContext context, Widget delete) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 8,
    children: [
      _names(context, delete),
      if (details.value case final value?)
        SizedBox(width: double.infinity, child: value),
      if (_isLast) details.operator,
    ],
  );

  // Alone in a popover or a sheet, with the value below a line.
  Widget _opened(BuildContext context, Widget? delete) {
    final line = AntHairline(color: AntTheme.of(context).colors.split);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: _Metrics.roundNames(context),
          child: _names(context, delete),
        ),
        if (details.value case final value?) ...[line, value],
        if (_isLast) ...[
          line,
          Padding(
            padding: _Metrics.roundNames(context),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: details.operator,
            ),
          ),
        ],
      ],
    );
  }
}

class _Group extends StatelessWidget {
  const _Group({required this.details, required this.isOpened});

  final RawFilterGroupDetails details;

  // Whether it stands in a popover or a sheet, opened by a label of the bar.
  final bool isOpened;

  @override
  Widget build(BuildContext context) {
    final part = AntPart(context, const [], const {});
    final isInner = details.level > 0;
    final group = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(child: details.match),
            if (isInner)
              _Delete(
                semanticLabel: details.deleteLabel,
                onPressed: details.onDeleted,
              ),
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
      return AntSurface(
        face: AntFace(
          fill: part.colors.fillQuaternary,
          radius: part.corners.lg,
        ),
        child: Padding(padding: const EdgeInsets.all(12), child: group),
      );
    }
    if (!isOpened) return group;
    return SizedBox(
      width: part.isMobile ? null : _Metrics.group,
      child: Padding(padding: _Metrics.round(context), child: group),
    );
  }
}

// The control for a value, by what the field holds.
class _Value extends StatelessWidget {
  const _Value({required this.details, required this.currentDate});

  final RawFilterValueDetails details;
  final DateTime? currentDate;

  // A field stands clear of the edge of a popover; a list and a calendar go up
  // to it.
  Widget _inset(BuildContext context, Widget child) => details.isInPanel
      ? child
      : Padding(padding: _Metrics.round(context), child: child);

  @override
  Widget build(BuildContext context) => RawFilterValue(
    details: details,
    entryBuilder: (context, entry) =>
        details.operator == RawFilterOperator.between
        ? _Entry(entry: entry)
        : _inset(context, _Entry(entry: entry)),
    rangeBuilder: (context, start, end) => _inset(
      context,
      Row(
        spacing: 8,
        children: [
          Expanded(child: start),
          ExcludeSemantics(
            child: Text(
              '~',
              style: TextStyle(color: AntTheme.of(context).colors.textTertiary),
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
            isBeside: !AntTheme.of(context).isMobile,
          ),
    optionsBuilder: (context, rows) => Padding(
      padding: EdgeInsets.all(AntTheme.of(context).isMobile ? 0 : 4),
      child: _Rows(semanticLabel: details.field.label, rows: rows),
    ),
    searchBuilder: (context) => _inset(
      context,
      _PhoneBox(
        child: AntMultiSelect<RawFilterOption>(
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
      ),
    ),
    yesNoBuilder: (context, answers) => _inset(
      context,
      AntRadioGroup<int>(
        semanticLabel: answers.semanticLabel,
        groupValue: answers.selected,
        onChanged: answers.onSelected,
        options: const [0, 1],
        labelOf: (i) => answers.labels[i],
      ),
    ),
  );
}

// The grey box of a phone's field that stands alone, as AntSearch has it. In a
// group, which is grey itself, it is white.
class _PhoneBox extends StatelessWidget {
  const _PhoneBox({this.states = const {}, required this.child});

  /// Those of the button that it is; a field has none.
  final Set<WidgetState> states;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final part = AntPart(context, const [], states);
    final group = context.findAncestorWidgetOfExactType<_Group>();
    final isInGroup = group != null && group.details.level > 0;
    return !part.isMobile
        ? child
        : part.surface(
            AntFace(
              fill: part.isPressed
                  ? part.colors.fillSecondary
                  : isInGroup
                  ? part.colors.container
                  : part.colors.fillTertiary,
              radius: part.corner(6),
            ),
            child: Container(
              constraints: const BoxConstraints(minHeight: 40),
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
              alignment: AlignmentDirectional.centerStart,
              child: AntBareFields(child: child),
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
    final sign = switch (entry.sign) {
      final sign? => ExcludeSemantics(child: Text(sign)),
      null => null,
    };
    final layers = antFieldLayers(
      null,
      AntTheme.of(context).inputStyle,
      AntFieldVariant.outlined,
    );
    final part = AntPart(context, layers, entry.states);
    final style = antEntryStyle(part);
    return _PhoneBox(
      child: RawTextField(
        controller: entry.controller,
        focusNode: entry.focusNode,
        keyboardType: entry.keyboardType,
        inputFormatters: entry.inputFormatters,
        enabled: entry.enabled,
        isError: entry.states.contains(WidgetState.error),
        onChanged: entry.onChanged,
        onEditingComplete: entry.onEditingComplete,
        style: style,
        cursorColor: part.isMobile ? part.colors.primary.base : style.color!,
        cursorWidth: part.isMobile ? 2 : 1,
        builder: (context, details) => AntEntryBox(
          details: details,
          layers: layers,
          size: AntSize.middle,
          variant: AntFieldVariant.outlined,
          hintText: null,
          prefix: entry.signFirst ? sign : null,
          suffix: entry.signFirst ? null : sign,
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

  static double widthOf(BuildContext context) =>
      _Metrics.names + 1 + antCalendarWidth(context);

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
    final part = AntPart(context, const [], const {});
    final now = currentDate ?? DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final calendar = AntCalendar(
      firstDate: DateTime(today.year - 100),
      lastDate: DateTime(today.year + 100, 12, 31),
      currentDate: today,
      selectedDate: details.dayOn(today),
      onDateChanged: switch (details.onChanged) {
        final onChanged? => (day) {
          onChanged(RawFilterDate.day(day));
          onChosen?.call();
        },
        null => null,
      },
    );
    if (!isBeside) {
      final side = part.isMobile ? 12.0 : part.metrics.xs;
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // The single days, and below them the longer times.
          for (final dates in details.dateGroups)
            Padding(
              padding: EdgeInsets.fromLTRB(side, side, side, 0),
              child: RawFilterRows.chips(
                semanticLabel: details.field.label,
                rows: _closing(dates),
                chipBuilder: (context, row, node) => AntCheckableTag(
                  checked: row.isChosen,
                  focusNode: node,
                  onChanged: switch (row.onPressed) {
                    final choose? => (_) => choose(),
                    null => null,
                  },
                  child: Text(row.label),
                ),
              ),
            ),
          const SizedBox(height: 8),
          calendar,
        ],
      );
    }
    final line = part.type.base.fontSize! * part.type.base.height!;
    final row = math.max(
      MediaQuery.textScalerOf(context).scale(line) +
          antRowPadding(part).vertical,
      RawTapTargets.of(context).sizeOn().height,
    );
    // As tall as the calendar, whatever number of names there is.
    return Stack(
      children: [
        Container(
          margin: const EdgeInsetsDirectional.only(start: _Metrics.names),
          padding: const EdgeInsetsDirectional.only(start: 1),
          decoration: BoxDecoration(
            border: BorderDirectional(
              start: BorderSide(color: part.colors.split),
            ),
          ),
          child: calendar,
        ),
        PositionedDirectional(
          start: 0,
          top: 0,
          bottom: 0,
          width: _Metrics.names,
          child: SingleChildScrollView(
            primary: false,
            // The first name on the line of the month's.
            padding: EdgeInsets.fromLTRB(
              4,
              math.max(0, (antCalendarHead - row) / 2),
              4,
              4,
            ),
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
    final value = details.value;
    final text = value is RawFilterDate ? details.words.dateLabel(value) : '';
    final enabled = details.onChanged != null;
    Widget field(VoidCallback open, {required bool isOpen}) => RawButton(
      onPressed: enabled ? open : null,
      semanticLabel: details.field.label,
      semanticValue: text,
      mouseCursor: AntPart.cursor(const [], enabled: enabled),
      builder: (context, states, _) => _PhoneBox(
        states: states,
        child: ExcludeSemantics(
          child: _face(context, states, text, isOpen: isOpen),
        ),
      ),
    );
    if (AntTheme.of(context).isMobile) {
      return field(
        () => Navigator.of(context, rootNavigator: true).push(
          AntFilterEditor._sheet(
            context,
            Builder(
              builder: (context) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _Dates(
                  details: details,
                  currentDate: currentDate,
                  isBeside: false,
                  onChosen: () => Navigator.of(context).pop(),
                ),
              ),
            ),
            details.field.label,
          ),
        ),
        isOpen: false,
      );
    }
    return RawPopover(
      semanticLabel: details.field.label,
      motion: antPopoverMotion,
      placement: const RawPopoverPlacement(
        gap: 4,
        margin: 8,
        matchAnchorWidth: false,
        fit: RawPopoverFit.whole,
      ),
      anchorBuilder: (context, anchor) =>
          field(anchor.toggle, isOpen: anchor.isOpen),
      overlayBuilder: (context, info) {
        final width = _Dates.widthOf(context);
        final isBeside = info.maxSize.width >= width;
        return AntFilterEditor._surface(
          context,
          info,
          SizedBox(
            width: isBeside ? width : antCalendarWidth(context),
            child: _Dates(
              details: details,
              currentDate: currentDate,
              isBeside: isBeside,
              onChosen: info.close,
            ),
          ),
        );
      },
    );
  }

  Widget _face(
    BuildContext context,
    Set<WidgetState> states,
    String text, {
    required bool isOpen,
  }) {
    final part = AntPart(context, [
      antFieldLayers(
        null,
        AntTheme.of(context).selectStyle,
        AntFieldVariant.outlined,
      ).last,
    ], states);
    final c = part.colors;
    final row = Row(
      spacing: 8,
      children: [
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: antEntryStyle(part),
          ),
        ),
        AntIcon(
          AntIcons.calendarOutlined,
          size: part.em,
          color: part.iconInk(c.textQuaternary),
        ),
      ],
    );
    if (part.isMobile) return antPale(part, row);
    final active = isOpen || part.isFocused;
    return AntSurface(
      face: antFieldFace(
        part,
        variant: AntFieldVariant.outlined,
        active: active,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: part.height),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: antFieldEdge(part, AntFieldVariant.outlined),
          ),
          child: row,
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
  Widget build(BuildContext context) {
    final isPhone = AntTheme.of(context).isMobile;
    return RawFilterRows(
      semanticLabel: semanticLabel,
      rows: rows,
      separator: isPhone
          ? null
          : Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: AntHairline(color: AntTheme.of(context).colors.split),
            ),
      rowBuilder: isPhone ? _phoneRow : _row,
    );
  }

  Widget _row(
    BuildContext context,
    RawFilterRow row,
    Set<WidgetState> states,
  ) => AntRow(
    label: Text(row.label),
    states: states,
    chosen: row.isChosen && !row.isCheckbox,
    strongWhenChosen: true,
    icons: row.isCheckbox || rows.any((row) => row.leading != null),
    leading: !row.isCheckbox && row.leading == null
        ? null
        : Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              if (row.isCheckbox)
                antCheckFace(
                  AntPart(
                    context,
                    const [],
                    states.difference(const {WidgetState.focused}),
                  ),
                  value: row.isChosen,
                ),
              ?row.leading,
            ],
          ),
  );

  // A row of Ant Design Mobile's CheckList.
  Widget _phoneRow(
    BuildContext context,
    RawFilterRow row,
    Set<WidgetState> states,
  ) {
    final part = AntPart(context, const [], states);
    final c = part.colors;
    return AntPressable(
      child: antPale(
        part,
        part.surface(
          AntFace(
            fill: c.border.withValues(alpha: part.isPressed ? null : 0),
            focusGap: -3,
          ),
          child: Padding(
            padding: const EdgeInsetsDirectional.only(start: 12),
            child: Container(
              padding: const EdgeInsetsDirectional.only(
                top: 12,
                bottom: 12,
                end: 12,
              ),
              decoration: BoxDecoration(
                border: identical(row, rows.first)
                    ? null
                    : Border(top: BorderSide(color: c.border)),
              ),
              child: Row(
                spacing: 12,
                children: [
                  ?row.leading,
                  Expanded(child: Text(row.label, style: part.type.large)),
                  if (row.isChosen)
                    AntIcon(AntMarks.check, size: 20, color: c.primary.base),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
