/// What the calendars share: the heading that leads to other months, whole weeks,
/// and the months, quarters and years.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../components/button/button.dart';
import '../components/icon/icon.dart';
import '../components/pressable/pressable.dart';
import '../icons.dart';
import '../theme.dart';
import 'corners.dart';
import 'mobile.dart';
import 'sizes.dart';
import 'subtle.dart';
import 'well.dart';
import 'windows.dart';

/// How much taller and wider a day is with large text.
double fluent2DayGrowth(BuildContext context) {
  final style = context.fluent2Theme.body1Strong;
  final size = style.fontSize!;
  return math.max(0, MediaQuery.textScalerOf(context).scale(size) - size) *
      (style.height ?? 1);
}

/// The width of a calendar on a desktop, with the numbers of its weeks or without.
double fluent2CalendarWidth(
  BuildContext context, {
  bool numbersWeeks = false,
}) =>
    (numbersWeeks ? 8 : 7) *
    ((fluent2OnWindows(context.fluent2Theme) ? fluent2WinDayCell : 32) +
        fluent2DayGrowth(context));

/// The width of a day on Windows with the room round it, and the height of a week.
const double fluent2WinDayCell = 42;

/// Says that a calendar in [child] already stands on a surface, as in the popover of
/// a date picker. On Windows a calendar on the page has a surface of its own.
class Fluent2CalendarSurface extends InheritedWidget {
  /// Marks [child].
  const Fluent2CalendarSurface({required super.child, super.key});

  /// Whether there is a surface round [context].
  static bool isRound(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<Fluent2CalendarSurface>() !=
      null;

  @override
  bool updateShouldNotify(Fluent2CalendarSurface old) => false;
}

/// Whether the number of each week stands beside it: [show], or else where the user
/// selects weeks that begin on Monday.
bool fluent2NumbersWeeks(
  BuildContext context, {
  required bool? show,
  required RawCalendarUnit unit,
  required int? firstDayOfWeek,
}) =>
    show ??
    unit == RawCalendarUnit.week &&
        (firstDayOfWeek ??
                RawWidgetsLocalizations.of(context).firstDayOfWeek) ==
            DateTime.monday;

/// The colours of a day, a month or a year in a calendar, [chosen] or not. [rest]
/// is its text when it is neither.
({Color fill, Color ink}) fluent2CalendarColors(
  Fluent2ThemeData t, {
  required Fluent2Press press,
  required bool live,
  required bool chosen,
  required bool isToday,
  required Color rest,
}) {
  final c = t.colors;
  final tinted = fluent2OnTintedBackground(t);
  Color subtle() => press.pick(
    c.transparentBackground,
    fluent2SubtleStep(t, c.subtleBackgroundHover),
    fluent2SubtleStep(t, c.subtleBackgroundPressed),
    c.transparentBackground,
  );
  if (live && fluent2OnMobile(t) && isToday && !chosen) {
    // Today is named by the colour of its number.
    return (fill: subtle(), ink: c.compoundBrandForeground1);
  }
  if (live && (fluent2OnMobile(t) ? chosen : isToday)) {
    return (
      fill: press.pick(
        c.brandBackground,
        c.brandBackgroundHover,
        c.brandBackgroundPressed,
      ),
      ink: c.neutralForegroundOnBrand,
    );
  }
  if (live && chosen) {
    // Fluent's CalendarDayGrid: the chosen day stands on
    // `brandBackgroundInvertedSelected` in every state, a step deeper than the
    // day under the pointer, its number in the static ink. On the tinted page,
    // the brand well a shade deeper.
    return tinted
        ? (fill: fluent2BrandWell(t, press), ink: c.brandForeground2)
        : (
            fill: fluent2SubtleStep(t, c.brandBackgroundInvertedSelected),
            ink: c.neutralForeground1Static,
          );
  }
  // Under the pointer `brandBackgroundInvertedHover`, pressed
  // `brandBackgroundInvertedPressed`, the number in the static ink both carry in
  // light and dark (CalendarDayGrid's hover and pressed styles), laid as steps so
  // they show on the page as on a card. On the tinted page, where that tint all
  // but vanishes, the subtle steps.
  final lit =
      !tinted && (press == Fluent2Press.hover || press == Fluent2Press.pressed);
  return (
    fill: tinted
        ? subtle()
        : press.pick(
            c.transparentBackground,
            fluent2SubtleStep(t, c.brandBackgroundInvertedHover),
            fluent2SubtleStep(t, c.brandBackgroundInvertedPressed),
            c.transparentBackground,
          ),
    ink: !live
        ? c.neutralForegroundDisabled
        : lit
        ? c.neutralForeground1Static
        : rest,
  );
}

/// The heading of a calendar: the name of the month, which leads to the months of
/// the year and on to other years, and the buttons to the one before and after.
class Fluent2CalendarHeading extends StatelessWidget {
  /// The heading for [header].
  const Fluent2CalendarHeading(
    this.header, {
    this.sideways = false,
    this.previous = true,
    this.next = true,
    super.key,
  });

  /// What it shows.
  final RawCalendarHeaderDetails header;

  /// Whether its arrows point to the sides, as over months side by side.
  final bool sideways;

  /// Whether it has the button to the month before.
  final bool previous;

  /// Whether it has the button to the month after. Without [previous] the room for
  /// it stays, so that the weeks of several months stand level.
  final bool next;

  // The buttons come before the days, as they stand over them: the one focus of the
  // days spans the heading too, so that reading order alone would put it first.
  static Widget _first(Widget button) =>
      FocusTraversalOrder(order: const NumericFocusOrder(0), child: button);

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    if (!sideways && fluent2OnWindows(t)) return _windows(context);
    Widget arrow(IconData icon, String label, VoidCallback? onPressed) =>
        _first(
          Fluent2IconButton(
            Fluent2Icon(icon),
            semanticLabel: label,
            size: Fluent2ButtonSize.small,
            onPressed: onPressed,
          ),
        );
    return Padding(
      padding: EdgeInsets.only(bottom: t.spacing.s),
      child: Row(
        children: [
          Expanded(child: _name(context)),
          if (previous)
            arrow(
              sideways ? Fluent2Icons.chevronLeft : Fluent2Icons.arrowUp,
              header.previousLabel,
              header.previous,
            ),
          if (previous && !sideways) SizedBox(width: t.spacing.xs),
          if (next || !previous)
            Visibility(
              visible: next,
              maintainState: true,
              maintainAnimation: true,
              maintainSize: true,
              child: arrow(
                sideways ? Fluent2Icons.chevronRight : Fluent2Icons.arrowDown,
                header.nextLabel,
                header.next,
              ),
            ),
        ],
      ),
    );
  }

  // CalendarView_themeresources.xaml: CalendarViewHeaderNavigationButtonMargin and
  // -Padding, CalendarViewNavigationPreviousButtonMargin, -NextButtonMargin and
  // CalendarViewNavigationButtonPadding, and the line under them.
  Widget _windows(BuildContext context) {
    final t = context.fluent2Theme;
    final w = Fluent2WinColors.of(t);
    Widget button({
      required EdgeInsetsDirectional margin,
      required VoidCallback? onPressed,
      required Widget Function(Fluent2Press press) face,
      String? label,
    }) => Padding(
      padding: margin,
      child: _first(
        Fluent2Pressable(
          onPressed: onPressed,
          semanticLabel: label,
          radius: t.radiusMedium,
          childAlignment: AlignmentDirectional.centerStart,
          builder: (context, states) => DecoratedBox(
            decoration: BoxDecoration(
              color: states.press.pick(
                w.subtleFillColorTransparent,
                w.subtleFillColorSecondary,
                w.subtleFillColorTertiary,
                w.subtleFillColorTransparent,
              ),
              borderRadius: BorderRadius.circular(t.radiusMedium),
            ),
            child: face(states.press),
          ),
        ),
      ),
    );
    Widget arrow(
      String label,
      VoidCallback? onPressed, {
      required bool up,
      required double end,
    }) => button(
      margin: EdgeInsetsDirectional.fromSTEB(3, 6, end, 7),
      onPressed: onPressed,
      label: label,
      face: (press) => SizedBox(
        width: 32,
        height: 35 + fluent2DayGrowth(context),
        child: CustomPaint(
          painter: _WinArrow(
            onPressed == null
                ? w.controlStrongFillColorDisabled
                : w.controlStrongFillColorDefault,
            up: up,
            // CalendarViewNavigationButtonScalePressed.
            scale: press == Fluent2Press.pressed ? 0.875 : 1,
          ),
        ),
      ),
    );
    Widget name(Color ink) => Container(
      width: double.infinity,
      padding: const EdgeInsetsDirectional.fromSTEB(8, 7, 8, 8),
      child: Text(header.label, style: t.body1Strong.c(ink)),
    );
    const margin = EdgeInsetsDirectional.fromSTEB(7, 6, 3, 7);
    return Container(
      padding: const EdgeInsets.only(bottom: 1),
      foregroundDecoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: w.controlStrokeColorDefault)),
      ),
      child: Row(
        children: [
          Expanded(
            child: header.zoomOut == null
                ? Padding(padding: margin, child: name(w.textFillColorPrimary))
                : button(
                    margin: margin,
                    onPressed: header.zoomOut,
                    face: (press) => name(
                      press == Fluent2Press.pressed
                          ? w.textFillColorSecondary
                          : w.textFillColorPrimary,
                    ),
                  ),
          ),
          arrow(header.previousLabel, header.previous, up: true, end: 3),
          arrow(header.nextLabel, header.next, up: false, end: 7),
        ],
      ),
    );
  }

  Widget _name(BuildContext context) {
    final t = context.fluent2Theme;
    Widget name(Color ink) => Padding(
      // useCalendarDayStyles.styles.ts.
      padding: const EdgeInsetsDirectional.only(start: 10, end: 4),
      child: Text(header.label, style: t.body1Strong.c(ink)),
    );
    final zoom = header.zoomOut;
    if (zoom == null) return name(t.colors.neutralForeground1);
    final look = Fluent2ButtonLook(
      t,
      appearance: Fluent2ButtonAppearance.subtle,
      size: Fluent2ButtonSize.small,
      touch: Fluent2Layout.padded(context),
      minTapTargetSize: Fluent2Layout.minTapTargetOf(context).height,
    );
    return _first(
      Fluent2Pressable(
        onPressed: zoom,
        radius: look.radius,
        childAlignment: AlignmentDirectional.centerStart,
        builder: (context, states) {
          final face = look.colors(states);
          return Container(
            constraints: BoxConstraints(
              minWidth: double.infinity,
              minHeight: look.height,
            ),
            alignment: AlignmentDirectional.centerStart,
            decoration: BoxDecoration(
              color: face.fill,
              borderRadius: BorderRadius.circular(look.radius),
            ),
            child: name(
              states.press == Fluent2Press.rest
                  ? t.colors.neutralForeground1
                  : face.foreground,
            ),
          );
        },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<RawCalendarHeaderDetails>('header', header))
      ..add(FlagProperty('sideways', value: sideways, ifTrue: 'sideways'))
      ..add(FlagProperty('previous', value: previous, ifFalse: 'no previous'))
      ..add(FlagProperty('next', value: next, ifFalse: 'no next'));
  }
}

/// A month, a quarter or a year in a calendar.
class Fluent2CalendarPeriod extends StatelessWidget {
  /// Shows [day] in [states].
  const Fluent2CalendarPeriod(
    this.day,
    this.states, {
    required this.live,
    this.shows = false,
    this.inRangePicker = false,
    super.key,
  });

  /// What it is.
  final RawCalendarDayDetails day;

  /// Its states.
  final Set<WidgetState> states;

  /// Whether it can be selected.
  final bool live;

  /// Whether the calendar is only to look at.
  final bool shows;

  /// Whether the user selects a range. Its ends have the colour that today has
  /// elsewhere, and today an outline.
  final bool inRangePicker;

  // useCalendarPickerStyles.styles.ts.
  static const double _height = 40, _gap = 12, _rowGap = 16;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    final c = t.colors;
    final press = shows ? Fluent2Press.rest : states.press;
    if (fluent2OnWindows(t) && !inRangePicker) {
      // Four of 72 in a row, each a circle of 71.
      const extent = 72.0;
      final height = extent + fluent2DayGrowth(context);
      return SizedBox(
        width: double.infinity,
        height: height,
        child: Center(
          child: SizedBox(
            height: height - 1,
            child: AspectRatio(
              aspectRatio: 1,
              child: Fluent2WinCalendarItem(
                day.label,
                size: height - 1,
                press: press,
                live: live,
                chosen: day.selected,
                isToday: day.isToday,
                focused: states.focused,
              ),
            ),
          ),
        ),
      );
    }
    final end =
        live && (day.isRangeStart || day.isRangeEnd || day.isPreviewEnd);
    final band = day.inRange || day.inPreview;
    final win = fluent2OnWindows(t) ? Fluent2WinColors.of(t) : null;
    final accent = win == null ? null : Fluent2WinAccent.of(t);
    final colors = end
        ? (
            fill: press.pick(
              accent?.fill ?? c.brandBackground,
              accent?.fillSecondary ?? c.brandBackgroundHover,
              accent?.fillTertiary ?? c.brandBackgroundPressed,
            ),
            ink:
                win?.textOnAccentFillColorPrimary ?? c.neutralForegroundOnBrand,
          )
        : win != null
        ? (
            fill: press.pick(
              win.subtleFillColorTransparent,
              win.subtleFillColorSecondary,
              win.subtleFillColorTertiary,
              win.subtleFillColorTransparent,
            ),
            ink: !live
                ? win.textFillColorDisabled
                : band
                ? accent!.text
                : win.textFillColorPrimary,
          )
        : fluent2CalendarColors(
            t,
            press: press,
            live: live,
            chosen: day.selected,
            isToday: day.isToday && !inRangePicker,
            rest: band
                ? c.brandForeground2
                : fluent2OnMobile(t)
                ? c.neutralForeground1
                : c.neutralForeground3,
          );
    final strong = end || day.selected || (day.isToday && !inRangePicker);
    final height = fluent2GrownHeight(context, _height);
    final radius = t.radiusMedium;
    Widget half({required bool filled}) => Expanded(
      child: ColoredBox(
        color: filled ? fluent2BrandWell(t) : const Color(0x00000000),
        // On whole pixels, so that the band is one piece.
        isAntiAlias: false,
      ),
    );
    return SizedBox(
      width: double.infinity,
      height: height + _rowGap,
      child: Center(
        child: SizedBox(
          height: height,
          child: Stack(
            fit: StackFit.passthrough,
            children: [
              if (band)
                Positioned.fill(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      half(filled: !day.isRangeStart),
                      half(filled: !day.isRangeEnd && !day.isPreviewEnd),
                    ],
                  ),
                ),
              Container(
                margin: const EdgeInsets.symmetric(horizontal: _gap / 2),
                padding: const EdgeInsets.symmetric(horizontal: 4),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: band && !end && press == Fluent2Press.rest
                      ? null
                      : colors.fill,
                  borderRadius: BorderRadius.circular(radius),
                  border: inRangePicker && day.isToday && !end
                      ? Border.all(color: accent?.fill ?? c.compoundBrandStroke)
                      : day.isToday &&
                            day.selected &&
                            !end &&
                            !fluent2OnMobile(t)
                      ? Border.all(color: c.neutralForegroundOnBrand)
                      : null,
                ),
                child: Text(
                  day.label,
                  maxLines: 1,
                  softWrap: false,
                  style: (strong ? t.body1Strong : t.body1)
                      .c(colors.ink)
                      .figuresIn(t),
                ),
              ),
              if (states.focused)
                Positioned.fill(
                  left: _gap / 2,
                  right: _gap / 2,
                  child: IgnorePointer(child: Fluent2FocusRing(radius: radius)),
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<RawCalendarDayDetails>('day', day))
      ..add(IterableProperty<WidgetState>('states', states))
      ..add(FlagProperty('live', value: live, ifFalse: 'not live'))
      ..add(FlagProperty('shows', value: shows, ifTrue: 'shows'))
      ..add(
        FlagProperty(
          'inRangePicker',
          value: inRangePicker,
          ifTrue: 'inRangePicker',
        ),
      );
  }
}

/// A day, a month or a year on Windows: today a filled circle, what is chosen a
/// ring.
class Fluent2WinCalendarItem extends StatelessWidget {
  /// Shows [label].
  const Fluent2WinCalendarItem(
    this.label, {
    required this.size,
    required this.press,
    required this.live,
    required this.chosen,
    required this.isToday,
    this.outside = false,
    this.struck = false,
    this.marked = false,
    this.inWeek = false,
    this.focused = false,
    super.key,
  });

  /// Its number or name.
  final String label;

  /// Its width and height.
  final double size;

  /// What a pointer does to it.
  final Fluent2Press press;

  /// Whether it can be selected.
  final bool live;

  /// Whether it is selected.
  final bool chosen;

  /// Whether it is today, or this month or year.
  final bool isToday;

  /// Whether it belongs to the month before or after.
  final bool outside;

  /// Whether it is a day that can't be selected among others that can: a line goes
  /// through it.
  final bool struck;

  /// Whether it has a dot.
  final bool marked;

  /// Whether the whole week is selected, which then has the ring.
  final bool inWeek;

  /// Whether the keyboard is on it.
  final bool focused;

  // CalendarView_themeresources.xaml. The pressed accent text is the accent itself
  // (AccentTextFillColorTertiary), and the disabled one the disabled text.
  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    final w = Fluent2WinColors.of(t);
    final a = Fluent2WinAccent.of(t);
    final off = !live && !struck;
    final Color fill;
    final Color ink;
    if (isToday) {
      fill = off
          ? w.accentFillColorDisabled
          : struck
          ? a.fillTertiary
          : press.pick(a.fill, a.fillSecondary, a.fillTertiary);
      ink = off
          ? w.textOnAccentFillColorDisabled
          : w.textOnAccentFillColorPrimary;
    } else {
      fill = off || struck || inWeek
          ? w.subtleFillColorTransparent
          : press.pick(
              w.subtleFillColorTransparent,
              w.subtleFillColorSecondary,
              w.subtleFillColorTertiary,
            );
      ink = off
          ? w.textFillColorDisabled
          : struck
          ? w.textFillColorPrimary
          : chosen
          ? press.pick(a.text, a.text, a.fill)
          : outside
          ? press.pick(
              w.textFillColorSecondary,
              w.textFillColorPrimary,
              w.textFillColorTertiary,
            )
          : press.pick(
              w.textFillColorPrimary,
              w.textFillColorPrimary,
              w.textFillColorSecondary,
            );
    }
    final corner = fluent2RoundEnd(t.shapeScheme.corners, size);
    Widget ring(Color color, {double inset = 0}) => Positioned.fill(
      left: inset,
      top: inset,
      right: inset,
      bottom: inset,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(math.max(0, corner - inset)),
          border: Border.all(color: color),
        ),
      ),
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(corner),
      ),
      child: Stack(
        alignment: Alignment.center,
        fit: StackFit.expand,
        children: [
          if (chosen && !inWeek) ...[
            ring(
              off
                  ? w.accentFillColorDisabled
                  : press.pick(
                      a.fill,
                      a.fillSecondary,
                      w.subtleFillColorTertiary,
                    ),
            ),
            if (isToday) ring(w.textOnAccentFillColorPrimary, inset: 1),
          ],
          Center(
            child: Text(
              label,
              maxLines: 1,
              softWrap: false,
              style: t.body1.c(ink).figuresIn(t),
            ),
          ),
          if (struck)
            Center(
              child: CustomPaint(
                size: const Size.square(18),
                painter: _Strike(w.controlStrongStrokeColorDefault),
              ),
            ),
          if (marked)
            Positioned(
              left: 0,
              right: 0,
              bottom: size * 0.12,
              child: Center(
                child: Container(
                  width: 4,
                  height: 4,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isToday
                        ? w.textOnAccentFillColorPrimary
                        : off
                        ? w.textFillColorDisabled
                        : a.fill,
                  ),
                ),
              ),
            ),
          if (focused)
            Positioned.fill(
              child: IgnorePointer(child: Fluent2FocusRing(radius: corner)),
            ),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('label', label))
      ..add(DoubleProperty('size', size))
      ..add(EnumProperty<Fluent2Press>('press', press))
      ..add(FlagProperty('live', value: live, ifFalse: 'not live'))
      ..add(FlagProperty('chosen', value: chosen, ifTrue: 'chosen'))
      ..add(FlagProperty('isToday', value: isToday, ifTrue: 'today'))
      ..add(FlagProperty('outside', value: outside, ifTrue: 'outside'))
      ..add(FlagProperty('struck', value: struck, ifTrue: 'struck'))
      ..add(FlagProperty('marked', value: marked, ifTrue: 'marked'))
      ..add(FlagProperty('inWeek', value: inWeek, ifTrue: 'inWeek'))
      ..add(FlagProperty('focused', value: focused, ifTrue: 'focused'));
  }
}

// The line through a day that can't be selected.
class _Strike extends CustomPainter {
  _Strike(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawLine(
    Offset(0, size.height),
    Offset(size.width, 0),
    Paint()
      ..color = color
      ..strokeWidth = 1,
  );

  @override
  bool shouldRepaint(_Strike old) => old.color != color;
}

// The glyphs CaretUpSolid8 and CaretDownSolid8 of Segoe Fluent Icons: a triangle 8
// wide with round corners.
class _WinArrow extends CustomPainter {
  _WinArrow(this.color, {required this.up, required this.scale});

  final Color color;
  final bool up;
  final double scale;

  @override
  void paint(Canvas canvas, Size size) => canvas
    ..save()
    ..translate(size.width / 2, size.height / 2)
    ..scale(scale, up ? scale : -scale)
    ..drawPath(
      Path()
        ..moveTo(-3.3, 1.5)
        ..lineTo(-0.8, -2.4)
        ..quadraticBezierTo(0, -3.4, 0.8, -2.4)
        ..lineTo(3.3, 1.5)
        ..quadraticBezierTo(4.2, 3, 2.6, 3)
        ..lineTo(-2.6, 3)
        ..quadraticBezierTo(-4.2, 3, -3.3, 1.5)
        ..close(),
      Paint()..color = color,
    )
    ..restore();

  @override
  bool shouldRepaint(_WinArrow old) =>
      old.color != color || old.up != up || old.scale != scale;
}

/// A whole week in a calendar: the highlight goes round its seven days.
class Fluent2CalendarWeek extends StatelessWidget {
  /// The week of [days] in [states].
  const Fluent2CalendarWeek(
    this.states, {
    required this.height,
    required this.days,
    super.key,
  });

  /// The states of the week.
  final Set<WidgetState> states;

  /// The height of the highlight.
  final double height;

  /// Its days.
  final Widget days;

  /// The states of the week around [context], for the colour of its numbers; null
  /// where each day is selected by itself.
  static Set<WidgetState>? statesOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_WeekStates>()?.states;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    // Windows has no weeks to select: the ring of a selected day, as long as the
    // week.
    final win = fluent2OnWindows(t) ? Fluent2WinColors.of(t) : null;
    final accent = win == null ? null : Fluent2WinAccent.of(t);
    final ground = win != null
        ? states.press.pick(
            win.subtleFillColorTransparent,
            win.subtleFillColorSecondary,
            win.subtleFillColorTertiary,
            win.subtleFillColorTransparent,
          )
        : fluent2CalendarColors(
            t,
            press: states.press,
            live: states.enabled,
            chosen: states.selected,
            isToday: false,
            rest: t.colors.neutralForeground1,
          ).fill;
    final radius = win == null
        ? t.radiusMedium
        : fluent2RoundEnd(t.shapeScheme.corners, height);
    Widget around(Widget child) => Positioned.fill(
      child: Center(
        child: SizedBox(height: height, width: double.infinity, child: child),
      ),
    );
    return Stack(
      alignment: Alignment.center,
      children: [
        around(
          DecoratedBox(
            decoration: BoxDecoration(
              color: ground,
              borderRadius: BorderRadius.circular(radius),
              border: accent != null && states.selected
                  ? Border.all(
                      color: states.enabled
                          ? accent.fill
                          : win!.accentFillColorDisabled,
                    )
                  : null,
            ),
          ),
        ),
        _WeekStates(states: states, child: days),
        if (states.focused)
          around(IgnorePointer(child: Fluent2FocusRing(radius: radius))),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<WidgetState>('states', states))
      ..add(DoubleProperty('height', height));
  }
}

class _WeekStates extends InheritedWidget {
  const _WeekStates({required this.states, required super.child});

  final Set<WidgetState> states;

  @override
  bool updateShouldNotify(_WeekStates old) => old.states != states;
}

/// The number of a week, [label], beside its days, with a line between.
class Fluent2WeekNumber extends StatelessWidget {
  /// The number [label] in a row that is [height] tall.
  const Fluent2WeekNumber(this.label, {required this.height, super.key});

  /// The number in the digits of the app's language.
  final String label;

  /// The height of the row.
  final double height;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    final win = fluent2OnWindows(t) ? Fluent2WinColors.of(t) : null;
    return Container(
      height: height,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        border: BorderDirectional(
          end: BorderSide(
            color: win?.dividerStrokeColorDefault ?? t.colors.neutralStroke2,
          ),
        ),
      ),
      child: Text(
        label,
        maxLines: 1,
        softWrap: false,
        style: t.caption1
            .c(win?.textFillColorSecondary ?? t.colors.neutralForeground4)
            .figuresIn(t),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('label', label))
      ..add(DoubleProperty('height', height));
  }
}
