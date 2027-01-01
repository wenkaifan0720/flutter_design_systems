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
import 'mobile.dart';
import 'sizes.dart';
import 'subtle.dart';
import 'well.dart';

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
}) => (numbersWeeks ? 8 : 7) * (32 + fluent2DayGrowth(context));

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
    final end =
        live && (day.isRangeStart || day.isRangeEnd || day.isPreviewEnd);
    final band = day.inRange || day.inPreview;
    final colors = end
        ? (
            fill: press.pick(
              c.brandBackground,
              c.brandBackgroundHover,
              c.brandBackgroundPressed,
            ),
            ink: c.neutralForegroundOnBrand,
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
                      ? Border.all(color: c.compoundBrandStroke)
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
    final ground = fluent2CalendarColors(
      t,
      press: states.press,
      live: states.enabled,
      chosen: states.selected,
      isToday: false,
      rest: t.colors.neutralForeground1,
    ).fill;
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
              borderRadius: BorderRadius.circular(t.radiusMedium),
            ),
          ),
        ),
        _WeekStates(states: states, child: days),
        if (states.focused)
          around(
            IgnorePointer(child: Fluent2FocusRing(radius: t.radiusMedium)),
          ),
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
    return Container(
      height: height,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        border: BorderDirectional(
          end: BorderSide(color: t.colors.neutralStroke2),
        ),
      ),
      child: Text(
        label,
        maxLines: 1,
        softWrap: false,
        style: t.caption1.c(t.colors.neutralForeground4).figuresIn(t),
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
