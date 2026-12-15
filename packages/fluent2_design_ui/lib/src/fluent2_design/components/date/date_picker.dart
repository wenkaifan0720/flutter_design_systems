import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/sizes.dart';
import '../../icons.dart';
import '../../localizations.dart';
import '../../parts/cap_label.dart';
import '../../parts/measure.dart';
import '../../parts/own_words.dart';
import '../../parts/well.dart';
import '../../theme.dart';
import '../button/button.dart';
import '../input/field_core.dart';
import '../pressable/pressable.dart';
import '../sheet.dart';

import '../../styled.dart';
import '../icon/icon.dart';
import '../../parts/words.dart';
import '../../parts/subtle.dart';

// The calendar's own idea of a day: midnight, local, as its controller holds one.
DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

double _dayGrowth(BuildContext context) {
  final style = context.fluent2Theme.body1Strong;
  final size = style.fontSize!;
  return math.max(0, MediaQuery.textScalerOf(context).scale(size) - size) *
      (style.height ?? 1);
}

/// A month calendar with a single selected date and optional marked days.
///
/// Arrow keys move by a day or week. Home and End move to the ends of the
/// week. Page Up and Page Down change the month, or the year with Shift.
/// Enter or Space selects the focused day.
///
/// ```dart
/// Fluent2Calendar(value: due, marks: {DateTime(2026, 11, 12)}, onChanged: (d) => setState(() => due = d))
/// ```
class Fluent2Calendar extends StatefulWidget {
  /// A month calendar showing [value].
  const Fluent2Calendar({
    required this.value,
    this.onChanged,
    this.month,
    this.today,
    this.firstDate,
    this.lastDate,
    this.marks = const {},
    this.showAdjacent = true,
    this.focusNode,
    this.style,
    super.key,
  });

  /// The selected day, or null for an empty selection.
  final DateTime? value;

  /// Called when the user selects a day. A null callback disables selection.
  final ValueChanged<DateTime>? onChanged;

  /// The initial month. Defaults to the month of [value] or [today].
  final DateTime? month;

  /// The date highlighted as today. Defaults to the current date.
  final DateTime? today;

  /// The earliest day that can be picked; null sets no bound.
  final DateTime? firstDate;

  /// The latest day that can be picked; null sets no bound.
  final DateTime? lastDate;

  /// Dates shown with a dot below the day number.
  final Set<DateTime> marks;

  /// Draw the last and next months' days round the month.
  final bool showAdjacent;

  /// The focus node for the day grid. The calendar supplies one when omitted.
  final FocusNode? focusNode;

  /// How it looks over its component theme
  /// ([Fluent2ComponentThemes.calendar]): a plate, border, outline, padding and
  /// least size round the whole part, and the text colour of the text and icons it
  /// leaves unstyled ([Fluent2Styled]).
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize` and `tapTargetSize`.
  final Fluent2Style? style;

  @override
  State<Fluent2Calendar> createState() => _Fluent2CalendarState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
    );
    properties
      ..add(DiagnosticsProperty<DateTime>('value', value, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<DateTime>?>.has('onChanged', onChanged),
      )
      ..add(DiagnosticsProperty<DateTime>('month', month, defaultValue: null))
      ..add(DiagnosticsProperty<DateTime>('today', today, defaultValue: null))
      ..add(
        DiagnosticsProperty<DateTime>(
          'firstDate',
          firstDate,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<DateTime>('lastDate', lastDate, defaultValue: null),
      )
      ..add(IterableProperty<DateTime>('marks', marks, defaultValue: const {}))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(
        FlagProperty(
          'showAdjacent',
          value: showAdjacent,
          ifFalse: 'showAdjacent: false',
        ),
      );
  }
}

class _Fluent2CalendarState extends State<Fluent2Calendar> {
  late RawCalendarController _cal = _make();

  // A calendar with no onChanged only shows: nothing in it can be chosen.
  static bool _never(DateTime _) => false;

  RawCalendarController _make({DateTime? month}) => RawCalendarController(
    firstDate: widget.firstDate ?? DateTime(1900),
    lastDate: widget.lastDate ?? DateTime(2199, 12, 31),
    initialMonth: month ?? widget.month,
    selectedDate: widget.value,
    currentDate: widget.today,
    selectable: widget.onChanged == null ? _never : null,
  );

  bool _inBounds(DateTime d) =>
      (widget.firstDate == null || !d.isBefore(_day(widget.firstDate!))) &&
      (widget.lastDate == null || !d.isAfter(_day(widget.lastDate!)));

  @override
  void didUpdateWidget(Fluent2Calendar old) {
    super.didUpdateWidget(old);
    final bounds =
        old.firstDate != widget.firstDate ||
        old.lastDate != widget.lastDate ||
        old.today != widget.today ||
        (old.onChanged == null) != (widget.onChanged == null);
    final value = widget.value;
    final held = _cal.selectedDate;
    final drifted = value == null
        ? held != null
        : held == null || _day(value) != held;
    if (!bounds && !drifted) return;
    // The grid lets go of the old model as it rebuilds; free it after.
    final before = _cal;
    WidgetsBinding.instance.addPostFrameCallback((_) => before.dispose());
    if (drifted && value != null) {
      // A day chosen from outside: show its month, the keyboard on it.
      _cal = _make();
    } else {
      _cal = _make(month: before.month)..focus(before.focusedDay);
    }
  }

  @override
  void dispose() {
    _cal.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Fluent2Styled(
    layers: [widget.style, context.fluent2Theme.components.calendar],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.fluent2Theme;
    final c = t.colors;
    final words = RawWidgetsLocalizations.of(context);
    final wide = Fluent2Layout.popsOver(context);
    final marks = {for (final m in widget.marks) _day(m)};
    final change = widget.onChanged;
    String dayLabel(DateTime d) {
      final full = words.formatFullDate(d);
      return marks.contains(_day(d))
          ? Fluent2Localizations.of(context).markedDay(full)
          : full;
    }

    // A day is 32 square on the desktop, else its seventh of the room
    // between 32 and 44; under a finger at least the floor where an app
    // raises it past that, where seven fit: a day never reaches into its
    // neighbour's, where a tap would go to the wrong day.
    final touch = Fluent2Layout.padded(context);
    final target = Fluent2Layout.hitTargetOf(context);
    // The month buttons come before the grid, as they stand over it (the
    // grid's one focus spans the header too, so reading order alone would
    // put it first).
    Widget first(Widget button) =>
        FocusTraversalOrder(order: const NumericFocusOrder(0), child: button);
    return LayoutBuilder(
      builder: (context, box) {
        final room = box.maxWidth.isFinite ? box.maxWidth : 7 * 40.0;
        // A whole even number of pixels, so the disc and its day's number
        // sit on whole pixels in it rather than straddling one.
        double even(double v) => (v / 2).floorToDouble() * 2;
        final growth = _dayGrowth(context);
        final own = wide ? 32.0 : even((room / 7).clamp(32.0, 44.0));
        final usualCell = touch
            ? math.min(math.max(own, target), even(room / 7))
            : own;
        final cell = even(math.min(room / 7, usualCell + growth));
        final disc = math.max(
          0.0,
          math.min(cell - 4, (wide && !touch ? 28.0 : 40.0) + growth),
        );
        return FocusTraversalGroup(
          policy: OrderedTraversalPolicy(),
          child: SizedBox(
            width: cell * 7,
            child: FocusTraversalOrder(
              order: const NumericFocusOrder(1),
              child: RawCalendarDatePicker(
                controller: _cal,
                focusNode: widget.focusNode,
                // The week starts where the app's localizations say
                // (RawWidgetsLocalizations.firstDayOfWeek; English is Sunday).
                showOutsideDays: widget.showAdjacent,
                onChanged: change == null
                    ? null
                    : (day) => change(_cal.selectedDate ?? day),
                monthLabel: words.formatMonthYear,
                dayLabel: dayLabel,
                weekdayLabel: words.formatNarrowWeekday,
                headerBuilder: (context, h) => Padding(
                  padding: EdgeInsets.only(bottom: t.spacing.s),
                  child: Row(
                    children: [
                      Expanded(
                        child: Padding(
                          padding: EdgeInsetsDirectional.only(
                            start: t.spacing.xs,
                          ),
                          child: Text(h.label, style: t.body1Strong),
                        ),
                      ),
                      first(
                        Fluent2IconButton(
                          const Fluent2Icon(Fluent2Icons.arrowUp),
                          semanticLabel: RawWidgetsLocalizations.of(context)
                              .previousMonthTooltip,
                          size: Fluent2ButtonSize.small,
                          onPressed: h.previous,
                        ),
                      ),
                      SizedBox(width: t.spacing.xs),
                      first(
                        Fluent2IconButton(
                          const Fluent2Icon(Fluent2Icons.arrowDown),
                          semanticLabel: RawWidgetsLocalizations.of(context)
                              .nextMonthTooltip,
                          size: Fluent2ButtonSize.small,
                          onPressed: h.next,
                        ),
                      ),
                    ],
                  ),
                ),
                weekdayBuilder: (context, weekday, label) => Padding(
                  padding: EdgeInsets.only(bottom: t.spacing.xs),
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    style: t.caption1Strong.c(c.neutralForeground2),
                  ),
                ),
                dayBuilder: (context, day, states) => _Day(
                  day: day,
                  states: states,
                  cell: cell,
                  disc: disc,
                  marked: marks.contains(day.date),
                  live: change == null ? _inBounds(day.date) : day.enabled,
                  shows: change == null,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// One day's circle for RawCalendarDatePicker's grid: [live] is whether it can be chosen
/// (or, in a calendar that only [shows], whether it is in bounds).
class _Day extends StatelessWidget {
  const _Day({
    required this.day,
    required this.states,
    required this.cell,
    required this.disc,
    required this.marked,
    required this.live,
    required this.shows,
  });

  final RawCalendarDayDetails day;
  final Set<WidgetState> states;
  final double cell;
  final double disc;
  final bool marked;
  final bool live;
  final bool shows;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    final c = t.colors;
    final outside = !day.inMonth;
    final isToday = day.isToday;
    final chosen = day.selected;
    final press = shows ? Fluent2Press.rest : states.press;
    final off = !live;
    final tinted = fluent2OnTintedBackground(t);
    final Color fill;
    final Color ink;
    if (isToday && !off) {
      fill = press.pick(
        c.brandBackground,
        c.brandBackgroundHover,
        c.brandBackgroundPressed,
      );
      ink = c.neutralForegroundOnBrand;
    } else if (chosen && !off) {
      // Fluent's CalendarDayGrid: the chosen day stands on
      // `brandBackgroundInvertedSelected` in every state, a step deeper
      // than the day under the pointer, its number in the static ink. On
      // the tinted page, the brand well a shade deeper.
      fill = tinted
          ? fluent2BrandWell(t, press)
          : fluent2SubtleStep(t, c.brandBackgroundInvertedSelected);
      ink = tinted ? c.brandForeground2 : c.neutralForeground1Static;
    } else {
      // Under the pointer `brandBackgroundInvertedHover`, pressed
      // `brandBackgroundInvertedPressed`, the number in the static ink both
      // carry in light and dark (CalendarDayGrid's hover and pressed
      // styles), laid as steps so they show on the page as on a card. On
      // the tinted page, where that tint all but vanishes, the subtle steps.
      final lit =
          !tinted &&
          (press == Fluent2Press.hover || press == Fluent2Press.pressed);
      fill = tinted
          ? press.pick(
              c.transparentBackground,
              fluent2SubtleStep(t, c.subtleBackgroundHover),
              fluent2SubtleStep(t, c.subtleBackgroundPressed),
              c.transparentBackground,
            )
          : press.pick(
              c.transparentBackground,
              fluent2SubtleStep(t, c.brandBackgroundInvertedHover),
              fluent2SubtleStep(t, c.brandBackgroundInvertedPressed),
              c.transparentBackground,
            );
      ink = off
          ? c.neutralForegroundDisabled
          : lit
          ? c.neutralForeground1Static
          : outside
          ? c.neutralForeground3
          : c.neutralForeground1;
    }
    final type = (isToday || chosen) ? t.body1Strong : t.body1;
    // As tall as the look's tap floor where the month is narrower than
    // seven of it.
    return SizedBox(
      width: cell,
      height: math.max(cell, RawTapTargets.of(context).sizeOn().height),
      child: Center(
        child: Container(
          width: disc,
          height: disc,
          decoration: BoxDecoration(
            color: fill,
            shape: BoxShape.circle,
            border: chosen && isToday
                ? Border.all(color: c.neutralForegroundOnBrand)
                : null,
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Text(
                day.label,
                maxLines: 1,
                softWrap: false,
                style: type.c(ink).figuresIn(t),
              ),
              if (marked)
                Positioned(
                  bottom: disc * 0.12,
                  child: Container(
                    width: 4,
                    height: 4,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isToday
                          ? c.neutralForegroundOnBrand
                          : off
                          ? c.neutralForegroundDisabled
                          : c.brandForeground1,
                    ),
                  ),
                ),
              // RawCalendarDatePicker's grid holds the keyboard; the day it is on wears
              // the ring.
              if (states.contains(WidgetState.focused))
                Positioned.fill(
                  child: IgnorePointer(
                    child: Fluent2FocusRing(radius: disc / 2),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A date field that opens a [Fluent2Calendar].
///
/// The field displays [value] as a medium date with its year ("Nov 26,
/// 2026" in English, as `RawWidgetsLocalizations.formatMediumDate` writes
/// it in the app's language), or its [hintText] while [value] is null. In a [Fluent2Form] or a [Fluent2FormSection] it takes the column's
/// width, as a text field does. A
/// desktop or tablet opens a popover with keyboard focus in the calendar.
/// Escape closes the popover and returns focus to the field. A touch phone
/// opens a bottom sheet titled [semanticLabel]. Selecting a day calls [onChanged]
/// and closes the calendar. A null callback disables the field.
///
/// ```dart
/// Fluent2DatePicker(semanticLabel: 'Due date', value: due, onChanged: (d) => setState(() => due = d))
/// ```
class Fluent2DatePicker extends StatefulWidget {
  /// A date field showing [value] that opens a calendar.
  const Fluent2DatePicker({
    required this.value,
    required this.onChanged,
    this.semanticLabel,
    this.hintText,
    this.hint,
    this.firstDate,
    this.lastDate,
    this.today,
    this.format,
    this.appearance = Fluent2InputAppearance.outline,
    this.size = Fluent2InputSize.medium,
    this.invalid = false,
    this.focusNode,
    this.autofocus = false,
    this.style,
    super.key,
  });

  /// This field's own look, slot by slot, over the text field theme
  /// ([Fluent2ThemeData.textFieldTheme]): the slots [Fluent2FieldFrame]
  /// names.
  ///
  /// Reads only `fill`, `edge`, `side`, `shape`, `borderRadius`, `corners`,
  /// `padding`, `minimumSize`, `maximumSize`, `fixedSize`, `textStyle`,
  /// `iconSize`, `depth`, `shadows` and `tapTargetSize`.
  final Fluent2Style? style;

  /// The chosen day; null shows the hint.
  final DateTime? value;

  /// Called with the day the user picks; null puts it out of use.
  final ValueChanged<DateTime>? onChanged;

  /// What a screen reader calls the field; null reads the surrounding form
  /// field's label.
  final String? semanticLabel;

  /// The text before a date is chosen; null is "Select a date..." in the
  /// app's language.
  final String? hintText;

  /// [hintText] as a widget of the app's own, drawn in its place in the
  /// placeholder's type and text colour; [hintText] (or a [Text]'s words) still names
  /// the field to a screen reader.
  final Widget? hint;

  /// The earliest day that can be picked; null sets no bound.
  final DateTime? firstDate;

  /// The latest day that can be picked; null sets no bound.
  final DateTime? lastDate;

  /// The day the calendar marks as today; null is the clock's.
  final DateTime? today;

  /// The text for a date; null is the locale's short date (Nov 4, 2026).
  final String Function(DateTime date)? format;

  /// {@macro fluent2.appearance}
  final Fluent2InputAppearance appearance;

  /// Fluent's `size`: how large it is drawn.
  final Fluent2InputSize size;

  /// {@template fluent2.invalid}
  /// Whether it shows Fluent's invalid state, its edge in the danger colour.
  /// {@endtemplate}
  final bool invalid;

  /// {@macro fluent2.focusNode}
  final FocusNode? focusNode;

  /// {@macro fluent2.autofocus}
  final bool autofocus;

  @override
  State<Fluent2DatePicker> createState() => _Fluent2DatePickerState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
    );
    properties
      ..add(DiagnosticsProperty<DateTime>('value', value, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<DateTime>?>.has('onChanged', onChanged),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(fluent2WidgetProperty('hint', hint, defaultValue: null))
      ..add(
        DiagnosticsProperty<DateTime>(
          'firstDate',
          firstDate,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<DateTime>('lastDate', lastDate, defaultValue: null),
      )
      ..add(DiagnosticsProperty<DateTime>('today', today, defaultValue: null))
      ..add(
        ObjectFlagProperty<String Function(DateTime date)?>.has(
          'format',
          format,
        ),
      )
      ..add(
        EnumProperty<Fluent2InputAppearance>(
          'appearance',
          appearance,
          defaultValue: Fluent2InputAppearance.outline,
        ),
      )
      ..add(
        EnumProperty<Fluent2InputSize>(
          'size',
          size,
          defaultValue: Fluent2InputSize.medium,
        ),
      )
      ..add(FlagProperty('invalid', value: invalid, ifTrue: 'invalid'))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'));
  }
}

class _Fluent2DatePickerState extends State<Fluent2DatePicker> {
  final _portal = OverlayPortalController();
  final _gridFocus = FocusNode(debugLabel: 'date picker calendar');
  FocusNode? _ownFocus;
  FocusNode get _focus =>
      widget.focusNode ?? (_ownFocus ??= FocusNode(debugLabel: 'date picker'));

  @override
  void dispose() {
    _gridFocus.dispose();
    _ownFocus?.dispose();
    super.dispose();
  }

  String? get _name =>
      widget.semanticLabel ?? Fluent2FieldScope.maybeOf(context)?.label;

  String get _hint =>
      widget.hintText ??
      fluent2PlainText(widget.hint) ??
      Fluent2Localizations.of(context).selectADate;

  void _pick(DateTime d) {
    if (_portal.isShowing) setState(_portal.hide);
    _focus.requestFocus();
    widget.onChanged?.call(d);
  }

  Future<void> _open() async {
    if (Fluent2Layout.popsOver(context)) {
      if (_portal.isShowing) {
        setState(_portal.hide);
      } else {
        setState(_portal.show);
        _gridFocus.requestFocus();
      }
      return;
    }
    final picked = await Fluent2Sheet.show<DateTime>(
      context,
      title:
          _name ??
          fluent2LocalizedString(context, (w) => w.chooseDate) ??
          RawWidgetsLocalizations.of(context).datePickerHelpText,
      builder: (sheetContext) => [
        Center(
          child: Fluent2Calendar(
            value: widget.value,
            today: widget.today,
            firstDate: widget.firstDate,
            lastDate: widget.lastDate,
            onChanged: (d) => Navigator.of(sheetContext).pop(d),
          ),
        ),
      ],
    );
    if (mounted && picked != null) widget.onChanged?.call(picked);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    final c = t.colors;
    final live = widget.onChanged != null;
    final m = Fluent2FieldMetrics.of(widget.size);
    final value = widget.value;
    final words = value == null
        ? null
        : widget.format?.call(value) ??
              RawWidgetsLocalizations.of(context).formatMediumDate(value);
    final look = Fluent2StyleOf([widget.style, t.textFieldTheme], const {});
    final glyphSize = look.iconSize ?? m.glyph;
    final type = Fluent2FieldMetrics.typeOf(
      t,
      widget.size,
    ).merge(look.textStyle);
    final open = _portal.isShowing;
    // As a select: in a form's column, the column's width; elsewhere its
    // words (the hint, or a long date) with its room and glyph, at least
    // 250.
    final content =
        2 +
        m.combined +
        fluent2TextWidth(context, [
          _hint,
          ?words,
          RawWidgetsLocalizations.of(context)
              .formatMediumDate(DateTime(2026, 12, 28)),
        ], type) +
        m.inner +
        m.gap +
        glyphSize +
        m.root;
    return fluent2FieldWidth(
      context,
      content: content,
      child: Fluent2FieldPopover(
        controller: _portal,
        width: 7 * (32 + _dayGrowth(context)) + 2 * t.spacing.m + 2,
        onDismiss: () => setState(_portal.hide),
        popover: (context) => Fluent2PopoverSurface(
          padding: EdgeInsets.all(t.spacing.m),
          child: CallbackShortcuts(
            bindings: {
              const SingleActivator(LogicalKeyboardKey.escape): () {
                setState(_portal.hide);
                _focus.requestFocus();
              },
            },
            // In a window too short for the whole month (a tablet on its
            // side, its touch-tall header), the calendar scrolls rather
            // than run past the popover.
            child: SingleChildScrollView(
              child: Fluent2Calendar(
                focusNode: _gridFocus,
                value: widget.value,
                today: widget.today,
                firstDate: widget.firstDate,
                lastDate: widget.lastDate,
                onChanged: _pick,
              ),
            ),
          ),
        ),
        child: RawTapTargetPadding(
          minSize: fluent2TapArea(Fluent2Layout.minTapTargetOf(context), look),
          child: Fluent2FieldButton(
            autofocus: widget.autofocus,
            onOpen: live ? _open : null,
            semanticLabel: _name ?? _hint,
            value: words,
            hint: Fluent2Localizations.of(context).opensCalendar,
            expanded: open,
            focusNode: _focus,
            isError:
                widget.invalid ||
                (Fluent2FieldScope.maybeOf(context)?.invalid ?? false),
            builder: (context, focused, pressed) => Fluent2FieldFrame(
              appearance: widget.appearance,
              style: widget.style,
              focused: focused || open,
              enabled: live,
              pressed: pressed,
              invalid:
                  widget.invalid ||
                  (Fluent2FieldScope.maybeOf(context)?.invalid ?? false),
              cursor: SystemMouseCursors.click,
              minHeight: m.height,
              padding: EdgeInsetsDirectional.only(
                start: m.combined,
                end: m.root,
              ),
              child: Row(
                spacing: m.gap,
                children: [
                  Expanded(
                    child: Padding(
                      padding: EdgeInsetsDirectional.only(end: m.inner),
                      child: fluent2CapCentred(
                        fluent2Text(
                          words != null
                              ? Text(words)
                              : widget.hint ?? Text(_hint),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: type.c(
                            !live
                                ? c.neutralForegroundDisabled
                                : words == null
                                ? fluent2PlaceholderColor(t, widget.appearance)
                                : c.neutralForeground1,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Icon(
                    Fluent2Icons.calendarLtr,
                    size: glyphSize,
                    color: live
                        ? c.neutralForeground3
                        : c.neutralForegroundDisabled,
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
