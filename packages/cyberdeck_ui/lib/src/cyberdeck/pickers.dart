/// Cyberdeck's date, time, wheel, and color pickers built on ui_core's
/// headless behaviours: [CyberdeckCalendar], [CyberdeckDatePicker],
/// [CyberdeckDateRangePicker], [CyberdeckTimePicker], [CyberdeckWheelPicker],
/// and [CyberdeckColorPicker].
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'button.dart';
import 'cut.dart';
import 'label.dart';
import 'text_field.dart';
import 'theme.dart';

/// An inline cut-grid calendar built on ui_core's [RawCalendarDatePicker].
/// Chosen days invert into the fill ink; keyboard focus draws corner pips.
///
/// ```dart
/// CyberdeckCalendar(firstDate: DateTime(2025), lastDate: DateTime(2027), selectedDate: DateTime(2026, 11, 23), onChanged: (_) {})
/// ```
class CyberdeckCalendar extends StatefulWidget {
  /// A single-date or range calendar.
  const CyberdeckCalendar({
    super.key,
    required this.firstDate,
    required this.lastDate,
    this.selectedDate,
    this.selectedRange,
    this.mode = RawCalendarMode.single,
    this.controller,
    this.onChanged,
    this.onRangeChanged,
    this.style,
  });

  /// Earliest selectable date.
  final DateTime firstDate;

  /// Latest selectable date.
  final DateTime lastDate;

  /// Initially selected single date.
  final DateTime? selectedDate;

  /// Initially selected date range (when [mode] is [RawCalendarMode.range]).
  final RawDateRange? selectedRange;

  /// Selection mode (`single`, `range`, or `multi`).
  final RawCalendarMode mode;

  /// Optional external calendar controller.
  final RawCalendarController? controller;

  /// Called when a single day is selected.
  final ValueChanged<DateTime>? onChanged;

  /// Called when the selected range updates.
  final ValueChanged<RawDateRange?>? onRangeChanged;

  /// Overrides, over [CyberdeckThemeData.cardStyle].
  final CyberdeckStyle? style;

  @override
  State<CyberdeckCalendar> createState() => _CyberdeckCalendarState();
}

class _CyberdeckCalendarState extends State<CyberdeckCalendar> {
  RawCalendarController? _own;

  RawCalendarController get _controller =>
      widget.controller ??
      (_own ??= RawCalendarController(
        firstDate: widget.firstDate,
        lastDate: widget.lastDate,
        mode: widget.mode,
        selectedDate: widget.selectedDate,
        selectedRange: widget.selectedRange,
      ));

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onController);
  }

  @override
  void didUpdateWidget(CyberdeckCalendar old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller) {
      (old.controller ?? _own)?.removeListener(_onController);
      _controller.addListener(_onController);
    }
  }

  void _onController() {
    if (widget.mode == RawCalendarMode.range) {
      widget.onRangeChanged?.call(_controller.selectedRange);
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_onController);
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final dir = Directionality.of(context);
    final layered = RawStyleOf([widget.style, theme.cardStyle], const {});
    final frameBorder = cyberdeckBorder(
      theme,
      RawCorner.large,
      corners: layered.corners,
      shape: layered.shape,
    );
    final dayBorder = cyberdeckBorder(theme, RawCorner.extraSmall);
    final words = RawWidgetsLocalizations.of(context);
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: layered.fill ?? c.surface,
        shape: frameBorder.copyWith(
          side: BorderSide(color: layered.edge ?? c.edge, width: theme.stroke),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(CyberdeckSpacing.regular),
        child: RawCalendarDatePicker(
          controller: _controller,
          onChanged: widget.onChanged,
          headerBuilder: (context, header) => Padding(
            padding: const EdgeInsets.only(bottom: CyberdeckSpacing.small),
            child: Row(
              children: [
                CyberdeckIconButton(
                  icon: Icon(
                    dir == TextDirection.rtl
                        ? LucideIcons.chevronRight
                        : LucideIcons.chevronLeft,
                  ),
                  semanticLabel: words.previousMonthTooltip,
                  onPressed: header.previous,
                ),
                Expanded(
                  child: Center(
                    child: DefaultTextStyle(
                      style: cyberdeckLabelStyle(
                        context,
                        theme.textTheme.label,
                      ),
                      child: cyberdeckCaps(context, Text(header.label)),
                    ),
                  ),
                ),
                CyberdeckIconButton(
                  icon: Icon(
                    dir == TextDirection.rtl
                        ? LucideIcons.chevronLeft
                        : LucideIcons.chevronRight,
                  ),
                  semanticLabel: words.nextMonthTooltip,
                  onPressed: header.next,
                ),
              ],
            ),
          ),
          weekdayBuilder: (context, weekday, label) => Padding(
            padding: const EdgeInsets.only(bottom: CyberdeckSpacing.tight),
            child: Center(
              child: Text(
                label.toUpperCase(),
                style: theme.textTheme.mono.copyWith(
                  fontSize: 11,
                  color: c.inkMuted,
                ),
              ),
            ),
          ),
          dayBuilder: (context, day, states) {
            final chosen = day.selected || day.isRangeStart || day.isRangeEnd;
            final inSpan = day.inRange && !chosen;
            final fill = chosen
                ? c.fill
                : inSpan
                ? c.fill.withValues(alpha: 0.22)
                : c.surface;
            final ink = !day.enabled
                ? c.inkFaint
                : chosen
                ? c.onFill
                : day.inMonth
                ? c.ink
                : c.inkFaint;
            return RawTapTargetPadding(
              child: CyberdeckPips(
                shown: day.focused,
                color: c.focus,
                border: dayBorder,
                spec: const CyberdeckPipSpec.cut(4),
                child: CyberdeckFace(
                  fill: fill,
                  edge: chosen
                      ? c.fillEdge
                      : day.isToday
                      ? c.line
                      : c.surface,
                  width: theme.stroke * (chosen || day.isToday ? 1.5 : 1),
                  foreground: ink,
                  border: dayBorder,
                  builder: (context, fg) => SizedBox(
                    height: 36,
                    child: Center(
                      child: Text(
                        '${day.date.day}',
                        style: theme.textTheme.mono.copyWith(
                          fontSize: 13,
                          fontWeight: chosen || day.isToday
                              ? FontWeight.w700
                              : FontWeight.w400,
                          color: fg,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// A cut date-picker field displaying the chosen day in the app's locale
/// (`RawWidgetsLocalizations.formatMediumDate`, e.g. `"Nov 23, 2026"` in
/// English) and opening a [CyberdeckCalendar] popover.
///
/// ```dart
/// CyberdeckDatePicker(labelText: 'Date started', value: DateTime(2026, 11, 23), firstDate: DateTime(2020), lastDate: DateTime(2030), onChanged: (_) {})
/// ```
class CyberdeckDatePicker extends StatelessWidget {
  /// A date picker field for [value].
  const CyberdeckDatePicker({
    super.key,
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    this.labelText,
    this.hintText,
    this.errorText,
    this.style,
  });

  /// Currently chosen date, or null.
  final DateTime? value;

  /// Called when a date is chosen; null disables the picker.
  final ValueChanged<DateTime?>? onChanged;

  /// Earliest selectable date.
  final DateTime firstDate;

  /// Latest selectable date.
  final DateTime lastDate;

  /// Optional label above the field.
  final String? labelText;

  /// The words shown while [value] is null.
  ///
  /// Null: the reader's word for it ([RawPickerWords.datePickerHelpText]),
  /// in any of ui_core's languages; a string is shown as given.
  final String? hintText;

  /// Optional validation error message.
  final String? errorText;

  /// Overrides, over [CyberdeckThemeData.selectStyle].
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final words = RawWidgetsLocalizations.of(context);
    final enabled = onChanged != null;
    final isError = errorText != null;
    final hint = hintText ?? words.datePickerHelpText;
    final formatted = value == null ? null : words.formatMediumDate(value!);
    final picker = RawPopover(
      semanticLabel: labelText ?? hint,
      // A month never shrinks to the room under the field: it takes the
      // side that holds it whole, above the field near the screen's foot.
      placement: const RawPopoverPlacement(
        matchAnchorWidth: false,
        maxWidth: 340,
        fit: RawPopoverFit.whole,
      ),
      // The label stands in the anchor, so a month that opens above the
      // field opens above its label too, never over it.
      anchorBuilder: (context, anchor) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (labelText != null)
            // The picker's button says the label; the drawn one is silent.
            ExcludeSemantics(
              child: CyberdeckFieldLabel(
                labelText!,
                enabled: enabled,
                isError: isError,
              ),
            ),
          RawButton(
            onPressed: enabled ? anchor.toggle : null,
            semanticLabel: labelText ?? hint,
            semanticValue: formatted ?? hint,
            // The field's words are its value: heard once, from the value.
            excludeSemantics: true,
            builder: (context, states, _) {
              final focused = states.contains(WidgetState.focused);
              final layered = RawStyleOf([style, theme.selectStyle], states);
              final (:border, :defaultCut) = cyberdeckCut(
                theme,
                RawCorner.medium,
                corners: layered.corners,
                shape: layered.shape,
              );
              final edge = !enabled
                  ? c.rule
                  : isError
                  ? c.danger
                  : (anchor.isOpen || focused)
                  ? c.line
                  : c.edge;
              return RawTapTargetPadding(
                child: CyberdeckPips(
                  shown: focused,
                  color: isError ? c.danger : c.focus,
                  border: border,
                  spec: CyberdeckPipSpec.cut(defaultCut),
                  child: CyberdeckFace(
                    fill: layered.fill ?? (enabled ? c.well : c.disabled),
                    edge: layered.edge ?? edge,
                    width: theme.stroke * (anchor.isOpen || focused ? 1.5 : 1),
                    foreground: !enabled || formatted == null
                        ? c.inkFaint
                        : c.ink,
                    border: border,
                    builder: (context, fg) => RawControlBox(
                      minHeight: theme.controlHeight,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: CyberdeckSpacing.medium,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                formatted ?? hint,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.body.copyWith(color: fg),
                              ),
                            ),
                            const SizedBox(width: CyberdeckSpacing.small),
                            Icon(
                              LucideIcons.calendar,
                              size: 16,
                              color: enabled ? c.inkMuted : c.inkFaint,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
      overlayBuilder: (context, info) => CyberdeckTheme(
        data: theme,
        child: SizedBox(
          width: 312,
          child: CyberdeckCalendar(
            firstDate: firstDate,
            lastDate: lastDate,
            selectedDate: value,
            onChanged: (d) {
              info.close();
              onChanged?.call(d);
            },
          ),
        ),
      ),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        picker,
        if (errorText != null) CyberdeckFieldMessage(errorText: errorText),
      ],
    );
  }
}

/// A cut date-range picker field displaying start and end dates in the app's
/// locale (`RawWidgetsLocalizations.formatMediumDate`) and opening a range
/// [CyberdeckCalendar].
///
/// ```dart
/// CyberdeckDateRangePicker(labelText: 'Reading sprint', value: RawDateRange(DateTime(2026, 11, 20), DateTime(2026, 11, 27)), firstDate: DateTime(2025), lastDate: DateTime(2027), onChanged: (_) {})
/// ```
class CyberdeckDateRangePicker extends StatelessWidget {
  /// A date range picker field.
  const CyberdeckDateRangePicker({
    super.key,
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    this.labelText,
    this.hintText,
    this.style,
  });

  /// Selected range, or null.
  final RawDateRange? value;

  /// Called when the range changes; null disables the field.
  final ValueChanged<RawDateRange?>? onChanged;

  /// Earliest selectable date.
  final DateTime firstDate;

  /// Latest selectable date.
  final DateTime lastDate;

  /// Optional label above the field.
  final String? labelText;

  /// The words shown while [value] is null; null for none.
  final String? hintText;

  /// Overrides, over [CyberdeckThemeData.selectStyle].
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final words = RawWidgetsLocalizations.of(context);
    final enabled = onChanged != null;
    final formatted = value == null
        ? null
        : value!.end == null
        ? words.formatMediumDate(value!.start)
        : '${words.formatMediumDate(value!.start)} – '
              '${words.formatMediumDate(value!.end!)}';
    final picker = RawPopover(
      semanticLabel: labelText ?? hintText,
      // A month never shrinks to the room under the field: it takes the
      // side that holds it whole, above the field near the screen's foot.
      placement: const RawPopoverPlacement(
        matchAnchorWidth: false,
        maxWidth: 340,
        fit: RawPopoverFit.whole,
      ),
      // The label stands in the anchor, so a month that opens above the
      // field opens above its label too, never over it.
      anchorBuilder: (context, anchor) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (labelText != null)
            // The picker's button says the label; the drawn one is silent.
            ExcludeSemantics(
              child: CyberdeckFieldLabel(labelText!, enabled: enabled),
            ),
          RawButton(
            onPressed: enabled ? anchor.toggle : null,
            semanticLabel: labelText ?? hintText,
            semanticValue: formatted ?? hintText,
            // The field's words are its value: heard once, from the value.
            excludeSemantics: true,
            builder: (context, states, _) {
              final focused = states.contains(WidgetState.focused);
              final layered = RawStyleOf([style, theme.selectStyle], states);
              final (:border, :defaultCut) = cyberdeckCut(
                theme,
                RawCorner.medium,
                corners: layered.corners,
                shape: layered.shape,
              );
              return RawTapTargetPadding(
                child: CyberdeckPips(
                  shown: focused,
                  color: c.focus,
                  border: border,
                  spec: CyberdeckPipSpec.cut(defaultCut),
                  child: CyberdeckFace(
                    fill: layered.fill ?? (enabled ? c.well : c.disabled),
                    edge:
                        layered.edge ??
                        (anchor.isOpen || focused ? c.line : c.edge),
                    width: theme.stroke * (anchor.isOpen || focused ? 1.5 : 1),
                    foreground: !enabled || formatted == null
                        ? c.inkFaint
                        : c.ink,
                    border: border,
                    builder: (context, fg) => RawControlBox(
                      minHeight: theme.controlHeight,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: CyberdeckSpacing.medium,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                formatted ?? hintText ?? '',
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.body.copyWith(color: fg),
                              ),
                            ),
                            const SizedBox(width: CyberdeckSpacing.small),
                            Icon(
                              LucideIcons.calendarRange,
                              size: 16,
                              color: enabled ? c.inkMuted : c.inkFaint,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
      overlayBuilder: (context, info) => CyberdeckTheme(
        data: theme,
        child: SizedBox(
          width: 312,
          child: CyberdeckCalendar(
            firstDate: firstDate,
            lastDate: lastDate,
            mode: RawCalendarMode.range,
            selectedRange: value,
            onRangeChanged: (r) {
              onChanged?.call(r);
              if (r != null && r.isComplete) info.close();
            },
          ),
        ),
      ),
    );
    return picker;
  }
}

/// A segmented locale-aware time input built on ui_core's [RawTimeField].
///
/// ```dart
/// CyberdeckTimePicker(labelText: 'Reminder', value: const RawTimeOfDay(hour: 20, minute: 30), onChanged: (_) {})
/// ```
class CyberdeckTimePicker extends StatelessWidget {
  /// A time input for [value].
  const CyberdeckTimePicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.labelText,
    this.alwaysUse24HourFormat,
    this.style,
  });

  /// Current time of day, or null.
  final RawTimeOfDay? value;

  /// Called when the time updates; null disables input.
  final ValueChanged<RawTimeOfDay?>? onChanged;

  /// Optional label above the field.
  final String? labelText;

  /// Overrides 12/24-hour clock display.
  final bool? alwaysUse24HourFormat;

  /// Overrides, over [CyberdeckThemeData.textFieldStyle].
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final enabled = onChanged != null;
    final border = cyberdeckBorder(theme, RawCorner.medium);
    final segBorder = cyberdeckBorder(theme, RawCorner.extraSmall);
    final field = RawTimeField(
      value: value,
      onChanged: onChanged,
      alwaysUse24HourFormat: alwaysUse24HourFormat,
      semanticLabel:
          labelText ??
          RawWidgetsLocalizations.of(context).timePickerDialHelpText,
      frameBuilder: (context, states, segments) {
        final focused = states.contains(WidgetState.focused);
        return CyberdeckPips(
          shown: focused,
          color: c.focus,
          border: border,
          spec: const CyberdeckPipSpec.cut(10),
          child: CyberdeckFace(
            fill: enabled ? c.well : c.disabled,
            edge: !enabled
                ? c.rule
                : focused
                ? c.line
                : c.edge,
            width: theme.stroke * (focused ? 1.5 : 1),
            foreground: enabled ? c.ink : c.inkFaint,
            border: border,
            builder: (context, _) => Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: CyberdeckSpacing.small,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  segments,
                  const SizedBox(width: CyberdeckSpacing.small),
                  Icon(
                    LucideIcons.clock,
                    size: 16,
                    color: enabled ? c.inkMuted : c.inkFaint,
                  ),
                ],
              ),
            ),
          ),
        );
      },
      literalBuilder: (context, literal) => Text(
        literal,
        style: theme.textTheme.mono.copyWith(color: c.inkMuted),
      ),
      segmentBuilder: (context, seg) {
        final focused = seg.states.contains(WidgetState.focused);
        return RawTapTargetPadding(
          child: DecoratedBox(
            decoration: ShapeDecoration(
              color: focused ? c.fill : c.well.withValues(alpha: 0),
              shape: segBorder,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: CyberdeckSpacing.tight,
                vertical: CyberdeckSpacing.tight,
              ),
              child: Text(
                seg.text,
                style: theme.textTheme.mono.copyWith(
                  fontWeight: FontWeight.w700,
                  color: focused
                      ? c.onFill
                      : seg.isPlaceholder
                      ? c.inkFaint
                      : c.ink,
                ),
              ),
            ),
          ),
        );
      },
    );
    if (labelText == null) return field;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // The field's group says the label; the drawn one is silent.
        ExcludeSemantics(
          child: CyberdeckFieldLabel(labelText!, enabled: enabled),
        ),
        field,
      ],
    );
  }
}

/// A flat chamfered drum wheel selector built on ui_core's [RawPicker].
///
/// ```dart
/// CyberdeckWheelPicker(items: const ['12 books', '24 books', '36 books'], selectedIndex: 1, onChanged: (_) {})
/// ```
class CyberdeckWheelPicker extends StatelessWidget {
  /// A single-column wheel picker over [items].
  const CyberdeckWheelPicker({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onChanged,
    this.semanticLabel,
    this.style,
  });

  /// Display labels for each wheel row.
  final List<String> items;

  /// Currently selected index.
  final int selectedIndex;

  /// Called when the selection settles; null disables interaction.
  final ValueChanged<int>? onChanged;

  /// Screen-reader name.
  final String? semanticLabel;

  /// Overrides, over [CyberdeckThemeData.cardStyle].
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final border = cyberdeckBorder(theme, RawCorner.medium);
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: c.surface,
        shape: border.copyWith(
          side: BorderSide(color: c.edge, width: theme.stroke),
        ),
      ),
      child: SizedBox(
        height: 168,
        child: RawPicker(
          itemExtent: 36,
          visibleItemCount: 5,
          semanticLabel: semanticLabel,
          selection: [selectedIndex.clamp(0, items.length - 1)],
          columns: (_) => [
            RawPickerColumn(
              itemCount: items.length,
              itemLabel: (i) => items[i],
            ),
          ],
          onChanged: onChanged == null ? null : (sel) => onChanged!(sel.first),
          columnBuilder: (context, details, wheel) => Stack(
            alignment: Alignment.center,
            children: [
              IgnorePointer(
                child: SizedBox(
                  height: details.itemExtent,
                  width: double.infinity,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: c.fill.withValues(alpha: 0.16),
                      border: Border.symmetric(
                        horizontal: BorderSide(
                          color: c.fillEdge,
                          width: theme.stroke * 1.5,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              wheel,
            ],
          ),
          itemBuilder: (context, item) => Center(
            child: Text(
              item.label,
              style: theme.textTheme.mono.copyWith(
                fontWeight: item.selected ? FontWeight.w700 : FontWeight.w400,
                color: item.selected ? c.ink : c.inkMuted,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A flat cut color picker built on ui_core's [RawColorPicker] with a
/// saturation-value area, hue bar, and live mono hex readout.
///
/// ```dart
/// CyberdeckColorPicker(value: const Color(0xFFF3EE00), onChanged: (_) {})
/// ```
class CyberdeckColorPicker extends StatefulWidget {
  /// A color picker editing [value].
  const CyberdeckColorPicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.showAlpha = false,
    this.style,
  });

  /// The colour shown; the picker follows a new one.
  final Color value;

  /// Called as the colour changes; null turns the picker off.
  final ValueChanged<Color>? onChanged;

  /// Whether to include an alpha channel slider.
  final bool showAlpha;

  /// Overrides, over [CyberdeckThemeData.cardStyle].
  final CyberdeckStyle? style;

  @override
  State<CyberdeckColorPicker> createState() => _CyberdeckColorPickerState();
}

class _CyberdeckColorPickerState extends State<CyberdeckColorPicker> {
  late final RawColorController _controller = RawColorController(widget.value);

  @override
  void initState() {
    super.initState();
    _controller.addListener(_notify);
  }

  @override
  void didUpdateWidget(CyberdeckColorPicker old) {
    super.didUpdateWidget(old);
    if (old.value != widget.value && _controller.color != widget.value) {
      _controller.color = widget.value;
    }
  }

  void _notify() => widget.onChanged?.call(_controller.color);

  @override
  void dispose() {
    _controller.removeListener(_notify);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final border = cyberdeckBorder(theme, RawCorner.medium);
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: c.surface,
        shape: border.copyWith(
          side: BorderSide(color: c.edge, width: theme.stroke),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(CyberdeckSpacing.regular),
        child: ValueListenableBuilder<HSVColor>(
          valueListenable: _controller,
          builder: (context, hsv, _) {
            final col = hsv.toColor();
            final hex =
                '#${col.toARGB32().toRadixString(16).padLeft(8, '0').substring(2).toUpperCase()}';
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                IgnorePointer(
                  ignoring: widget.onChanged == null,
                  child: ExcludeFocus(
                    excluding: widget.onChanged == null,
                    child: RawColorPicker(
                      controller: _controller,
                      showAlpha: widget.showAlpha,
                      areaHeight: 140,
                      layoutBuilder: (context, parts) => Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (final (i, p) in parts.indexed) ...[
                            if (i > 0)
                              const SizedBox(height: CyberdeckSpacing.small),
                            p,
                          ],
                        ],
                      ),
                      areaBuilder: (context, area) {
                        final pure = HSVColor.fromAHSV(
                          1,
                          area.color.hue,
                          1,
                          1,
                        ).toColor();
                        return DecoratedBox(
                          decoration: BoxDecoration(
                            border: Border.all(color: c.edge),
                            gradient: LinearGradient(
                              colors: [const Color(0xFFFFFFFF), pure],
                            ),
                          ),
                          child: const DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [Color(0x00000000), Color(0xFF000000)],
                              ),
                            ),
                          ),
                        );
                      },
                      areaThumbBuilder: (context, area) => SizedBox.square(
                        dimension: 18,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: area.color.toColor(),
                            border: Border.all(
                              color: area.states.contains(WidgetState.focused)
                                  ? c.focus
                                  : const Color(0xFFFFFFFF),
                              width: 2,
                            ),
                          ),
                        ),
                      ),
                      trackBuilder: (context, channel, color) => SizedBox(
                        height: 16,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            border: Border.all(color: c.edge),
                            gradient: channel == RawColorChannel.hue
                                ? const LinearGradient(
                                    colors: [
                                      Color(0xFFFF0000),
                                      Color(0xFFFFFF00),
                                      Color(0xFF00FF00),
                                      Color(0xFF00FFFF),
                                      Color(0xFF0000FF),
                                      Color(0xFFFF00FF),
                                      Color(0xFFFF0000),
                                    ],
                                  )
                                : LinearGradient(
                                    colors: [
                                      color.toColor().withValues(alpha: 0),
                                      color.toColor().withValues(alpha: 1),
                                    ],
                                  ),
                          ),
                        ),
                      ),
                      thumbBuilder: (context, states) => CyberdeckFace(
                        fill: c.raised,
                        edge: states.contains(WidgetState.focused)
                            ? c.focus
                            : c.fillEdge,
                        width: 2,
                        foreground: c.ink,
                        border: cyberdeckBorder(theme, RawCorner.extraSmall),
                        builder: (context, _) =>
                            const SizedBox(width: 14, height: 22),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: CyberdeckSpacing.medium),
                Row(
                  children: [
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: col,
                        border: Border.all(color: c.edge),
                      ),
                    ),
                    const SizedBox(width: CyberdeckSpacing.small),
                    Text(
                      hex,
                      style: theme.textTheme.mono.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
