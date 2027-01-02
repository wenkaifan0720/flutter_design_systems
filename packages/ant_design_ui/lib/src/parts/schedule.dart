/// An app's events by days and hours, as in a calendar app.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/colors.dart';
import '../theme/metrics.dart';
import '../theme/palette.dart';
import '../theme/shape.dart';
import '../theme/theme.dart';
import 'alert.dart';
import 'button.dart';
import 'choices.dart';
import 'common.dart';
import 'date_picker.dart';
import 'dropdown.dart';
import 'picker.dart';
import 'select.dart';
import 'spin.dart';
import 'status.dart';

export 'package:ui_core/ui_core.dart'
    show
        RawDateRange,
        RawDragEdge,
        RawScheduleController,
        RawScheduleEventBuilder,
        RawScheduleEventDetails,
        RawScheduleEventForm,
        RawScheduleEventText,
        RawScheduleHours,
        RawScheduleResource,
        RawScheduleSlot,
        RawScheduleText,
        RawScheduleView,
        RawScheduleZone,
        RawTimeOfDay;

/// The events of an app by days and hours, as in a calendar app: a day, a week,
/// a month, a year, a list, or people beside each other.
///
/// The [events] are of any type and in any order, and there may be years of
/// them. It fills the height it is given, so put it in an [Expanded] or a
/// [SizedBox]. On a phone it has other views than in a window: see [views].
///
/// ```dart
/// SizedBox(height: 600, child: AntSchedule<DateTime>(events: [DateTime(2027, 1, 5, 9)], slotOf: (start) => RawScheduleSlot(start, start.add(const Duration(hours: 1))), labelOf: (start) => 'Review', onEventPressed: (start) {}))
/// ```
///
/// {@category Containers}
class AntSchedule<T extends Object> extends StatefulWidget {
  /// A schedule of [events].
  const AntSchedule({
    super.key,
    required this.events,
    required this.slotOf,
    required this.labelOf,
    this.eventBuilder,
    this.selected,
    this.onEventPressed,
    this.onCreate,
    this.onMove,
    this.canMove,
    this.onDaysChanged,
    this.controller,
    this.views,
    this.view,
    this.onViewChanged,
    this.workingHours,
    this.zone,
    this.zonesBeside = const [],
    this.firstWeekday,
  });

  /// All events, in any order.
  final List<T> events;

  /// When an event is, and whose.
  final RawScheduleSlot Function(T event) slotOf;

  /// What an event is called.
  final String Function(T event) labelOf;

  /// Draws an event; null for an [AntScheduleEvent]. Return one with a hue or a
  /// colour to tell kinds of events apart.
  final RawScheduleEventBuilder<T>? eventBuilder;

  /// The selected event, such as the one whose details are open beside the
  /// schedule; null for none. It is drawn in its full colour. Set it in
  /// [onEventPressed]: pressing it again doesn't clear it by itself.
  final T? selected;

  /// Called when an event is pressed; null for events that can't be pressed.
  final ValueChanged<T>? onEventPressed;

  /// Called with the time of a new event, drawn over free time with a mouse or
  /// with a finger that rests there; a click is an hour. Ask there what it is.
  /// Null when nothing can be added.
  final ValueChanged<RawScheduleSlot>? onCreate;

  /// Called when an event was moved or made longer, with its new time. Change it
  /// there and rebuild. Null when events stay where they are.
  ///
  /// A mouse drags an event, or its edge. A finger holds it first; then its edges
  /// have handles. With the keyboard Space takes it, the arrow keys move it, Shift
  /// with them moves its end, Enter puts it down and Escape puts it back. Not in
  /// the list, nor in the month of a phone.
  final void Function(T event, RawScheduleSlot slot)? onMove;

  /// Whether an event can go to a time; null allows each one. Asked with the time
  /// it has too: an event that can't be there stays where it is.
  final bool Function(T event, RawScheduleSlot slot)? canMove;

  /// Called with the days in sight, first when it is built, to load their
  /// events. While the future that it returns isn't done, a spinner is beside the
  /// month. When it ends with an error, an alert can try again.
  final FutureOr<void> Function(RawDateRange days)? onDaysChanged;

  /// Turns it, and says which days it shows; dispose it yourself.
  final RawScheduleController? controller;

  /// The views to choose from. Null has a day, a week, a month, a year and a
  /// list, and three days in place of the week where it is narrow. With only one
  /// there is nothing to choose.
  final List<RawScheduleView>? views;

  /// The view that is shown; null leaves the choice to the schedule.
  final RawScheduleView? view;

  /// Called with the view that is chosen.
  final ValueChanged<RawScheduleView>? onViewChanged;

  /// The hours in which one works on a day, or a person does; null for a day
  /// off. The others are grey.
  final RawScheduleHours? Function(DateTime day, Object? resource)?
  workingHours;

  /// The time zone of the hours; null for the device's.
  final RawScheduleZone? zone;

  /// Other time zones, each with its hours beside the first ones.
  final List<RawScheduleZone> zonesBeside;

  /// The first day of a week, from [DateTime.monday] to [DateTime.sunday]; null
  /// for the language's.
  final int? firstWeekday;

  @override
  State<AntSchedule<T>> createState() => _AntScheduleState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<T>('events', events))
      ..add(ObjectFlagProperty.has('slotOf', slotOf))
      ..add(ObjectFlagProperty.has('labelOf', labelOf))
      ..add(ObjectFlagProperty.has('eventBuilder', eventBuilder))
      ..add(DiagnosticsProperty<T>('selected', selected, defaultValue: null))
      ..add(ObjectFlagProperty.has('onEventPressed', onEventPressed))
      ..add(ObjectFlagProperty.has('onCreate', onCreate))
      ..add(ObjectFlagProperty.has('onMove', onMove))
      ..add(ObjectFlagProperty.has('canMove', canMove))
      ..add(ObjectFlagProperty.has('onDaysChanged', onDaysChanged))
      ..add(
        DiagnosticsProperty<RawScheduleController>(
          'controller',
          controller,
          defaultValue: null,
        ),
      )
      ..add(
        IterableProperty<RawScheduleView>('views', views, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<RawScheduleView>('view', view, defaultValue: null),
      )
      ..add(ObjectFlagProperty.has('onViewChanged', onViewChanged))
      ..add(ObjectFlagProperty.has('workingHours', workingHours))
      ..add(StringProperty('zone', zone?.label, defaultValue: null))
      ..add(
        IterableProperty<String>('zonesBeside', [
          for (final zone in zonesBeside) zone.label,
        ], ifEmpty: null),
      )
      ..add(IntProperty('firstWeekday', firstWeekday, defaultValue: null));
  }
}

class _AntScheduleState<T extends Object> extends State<AntSchedule<T>> {
  RawScheduleController? _own;
  RawScheduleController get _controller =>
      widget.controller ?? (_own ??= RawScheduleController());

  // The view chosen here, while the app leaves the choice to the schedule.
  RawScheduleView? _chosen;

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  List<RawScheduleView> _views({required bool isNarrow}) =>
      widget.views ??
      [
        const RawScheduleView.day(),
        // At a large text size three days have no room for a word.
        isNarrow
            ? RawScheduleView.days(_scaleOf(context) > 1.3 ? 2 : 3)
            : const RawScheduleView.week(),
        const RawScheduleView.month(),
        const RawScheduleView.year(),
        const RawScheduleView.agenda(),
      ];

  RawScheduleView _view(List<RawScheduleView> views) {
    if (widget.view case final view?) return view;
    if (_chosen case final chosen? when views.contains(chosen)) return chosen;
    // At first, and for a week in a window that became narrow.
    return widget.views?.firstOrNull ?? views[1];
  }

  void _choose(RawScheduleView view) {
    if (widget.view == null) setState(() => _chosen = view);
    widget.onViewChanged?.call(view);
  }

  // What a day or a month that is pressed opens; null where there is no such view
  // to go to.
  ValueChanged<DateTime>? _opens(
    RawScheduleView view,
    Iterable<RawScheduleView> to,
  ) {
    final next = to.firstOrNull;
    if (next == null || next == view) return null;
    return (date) {
      _controller.date = date;
      _choose(next);
    };
  }

  // The button of "3 more" has the menu, which opens at it.
  void _list(BuildContext button, List<RawScheduleEventDetails<T>> events) {
    void look(Element element) {
      if (element case StatefulElement(state: final _MoreState more)) {
        return more.open([
          for (final event in events)
            AntDropdownItem(
              label: event.label,
              extra: event.timeLabel,
              onPressed: () => widget.onEventPressed?.call(event.data),
            ),
        ]);
      }
      element.visitChildren(look);
    }

    button.visitChildElements(look);
  }

  @override
  Widget build(BuildContext context) {
    final part = AntPart(context, const [], const {});
    final paper = _Paper.of(part);
    final isFinger = part.theme.device != AntDevice.desktop;
    return LayoutBuilder(
      builder: (context, constraints) {
        final isNarrow = constraints.maxWidth < _narrow;
        final views = _views(isNarrow: isNarrow);
        final view = _view(views);
        return RawSchedule<T>(
          controller: _controller,
          view: view,
          events: widget.events,
          slotOf: widget.slotOf,
          labelOf: widget.labelOf,
          selected: widget.selected,
          onEventPressed: widget.onEventPressed,
          onCreate: widget.onCreate,
          onMove: widget.onMove,
          canMove: widget.canMove,
          onDayPressed: _opens(view, [
            ...views.where((v) => v == const RawScheduleView.day()),
            ...views.where((v) => v.kind == RawScheduleViewKind.resources),
          ]),
          onMonthPressed: _opens(
            view,
            views.where((v) => v.kind == RawScheduleViewKind.month),
          ),
          onMorePressed: _list,
          onDaysChanged: widget.onDaysChanged,
          workingHours: widget.workingHours,
          zone: widget.zone,
          zonesBeside: widget.zonesBeside,
          firstWeekday: widget.firstWeekday,
          sizes: RawScheduleSizes(
            hour: isFinger ? 60 : 48,
            target: isFinger ? RawTapTargets.of(context).sizeOn().height : 0,
            monthHead: 32,
          ),
          hourStyle: part.type.small.copyWith(
            color: paper.quiet,
            fontFeatures: _figures,
          ),
          headerBuilder: (context, header) => _Header(
            header: header,
            controller: _controller,
            views: views,
            view: view,
            onViewChanged: _choose,
            width: constraints.maxWidth,
          ),
          dayHeadBuilder: (context, day) => _DayHead(day, paper),
          monthDayBuilder: (context, day) => _MonthDay(day, paper),
          yearMonthBuilder: (context, month) => _YearMonth(month, paper),
          listHeadBuilder: (context, day) => _ListHead(day, paper),
          backgroundBuilder: (context, background) => CustomPaint(
            painter: _BackgroundPainter(
              background: background,
              paper: paper,
              isStart: Directionality.of(context) == TextDirection.ltr,
            ),
          ),
          nowBuilder: (context) => _Now(paper),
          freeBuilder: (context, free) => _Free(free, paper),
          moreBuilder: (context, more) => _More(more, paper),
          eventBuilder:
              widget.eventBuilder ??
              (context, event) => AntScheduleEvent(event),
        );
      },
    );
  }
}

// Below this three days stand in place of a week, as Ant Design's small screens
// begin there.
const double _narrow = 576;

const List<FontFeature> _figures = [FontFeature.tabularFigures()];

double _scaleOf(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(1);

// The colours of a schedule: those of a calendar for its days, those of a table
// for its hours.
@immutable
class _Paper {
  const _Paper({
    required this.work,
    required this.rest,
    required this.line,
    required this.split,
    required this.now,
    required this.primary,
    required this.ink,
    required this.quiet,
    required this.faint,
  });

  factory _Paper.of(AntPart part) {
    final c = part.colors;
    return _Paper(
      work: c.container,
      rest: Color.alphaBlend(c.fillQuaternary, c.container),
      line: c.borderSecondary,
      split: c.split,
      now: c.error.base,
      primary: c.primary.base,
      ink: c.text,
      quiet: c.textSecondary,
      faint: c.textQuaternary,
    );
  }

  // The hours in which one works, and the others.
  final Color work, rest;
  // Between the hours, and over the days.
  final Color line, split;
  final Color now, primary;
  final Color ink, quiet, faint;

  @override
  bool operator ==(Object other) =>
      other is _Paper &&
      other.work == work &&
      other.rest == rest &&
      other.line == line &&
      other.now == now &&
      other.primary == primary &&
      other.ink == ink;

  @override
  int get hashCode => Object.hash(work, rest, line, now, primary, ink);
}

// [child] over the colour of a pointer, with the ring of the focus inside it.
Widget _stated(
  BuildContext context,
  Set<WidgetState> states, {
  required Widget child,
  Color? color,
  double? radius,
}) {
  final part = AntPart(context, const [], states);
  final c = part.colors;
  return AntSurface(
    face: AntFace(
      fill:
          color ??
          (part.isPressed
              ? c.fillSecondary
              : c.fillTertiary.withValues(alpha: part.isHovered ? null : 0)),
      radius: radius ?? part.corners.sm,
      focus: part.isFocused,
      focusGap: -3,
    ),
    child: child,
  );
}

/// An event of an [AntSchedule], drawn as a tag at its hours or over its days, as
/// a dot with its name in a month, and as a row of a list.
///
/// ```dart
/// AntSchedule(
///   events: bookings,
///   slotOf: slotOf,
///   labelOf: labelOf,
///   eventBuilder: (context, event) =>
///       AntScheduleEvent(event, hue: AntHue.green),
/// )
/// ```
///
/// {@category Containers}
class AntScheduleEvent extends StatelessWidget {
  /// Draws [event].
  const AntScheduleEvent(
    this.event, {
    super.key,
    this.hue,
    this.status,
    this.color,
    this.isTentative = false,
  });

  /// What the schedule gives its `eventBuilder`.
  final RawScheduleEventDetails<Object?> event;

  /// One of Ant Design's colours, such as one for each kind of event. With none
  /// of [hue], [status] and [color] it has the main colour of the theme.
  final AntHue? hue;

  /// What it means, which gives it its colour where there is no [hue].
  final AntStatus? status;

  /// A colour of your own, such as that of a calendar, instead of [hue]. Its tag
  /// has a paler one behind it.
  final Color? color;

  /// Whether it isn't certain yet, such as an invitation without an answer: it
  /// has a dashed border and no colour behind it.
  final bool isTentative;

  // The colour behind it, its border, its dot, and the colour of a selected one.
  (Color, Color, Color, Color) _tones(AntColors c) {
    if (hue case final hue? when color == null) {
      final steps = c.hue(hue);
      // A step darker in light mode, where white can be read on it.
      return (steps[1], steps[3], steps[6], steps[c.isDark ? 6 : 7]);
    }
    final own = color ?? (status == null && c.isDark ? c.primary.base : null);
    if (own != null) {
      return (
        antMix(c.container, own, c.isDark ? 0.2 : 0.1),
        antMix(c.container, own, 0.45),
        RawPalette.readableTone(own, on: [c.container], ratio: 3),
        own,
      );
    }
    final tone = switch (status) {
      null => c.primary,
      final status => antStatusTone(c, status),
    };
    return (
      tone?.bg ?? Color.alphaBlend(c.fillTertiary, c.container),
      tone?.border ?? c.border,
      tone?.base ?? c.textTertiary,
      c.isDark ? tone?.base ?? c.fill : tone?.active ?? c.solid,
    );
  }

  _Ink _ink(AntPart part) {
    final c = part.colors;
    final (fill, line, dot, full) = _tones(c);
    if (part.isSelected && event.form != RawScheduleEventForm.row) {
      final ink = RawPalette.mostReadable(
        [const Color(0xFFFFFFFF), const Color(0xFF000000)],
        on: [Color.alphaBlend(full, c.container)],
      );
      return _Ink(
        fill: full,
        line: full,
        dot: event.form == RawScheduleEventForm.line && !event.isBar
            ? ink
            : dot,
        name: ink,
        time: ink,
      );
    }
    final strong = part.isPressed
        ? 0.16
        : part.isHovered
        ? 0.08
        : 0.0;
    return _Ink(
      fill: isTentative
          ? Color.lerp(c.container, dot, strong)!
          : Color.lerp(fill, dot, strong)!,
      line: isTentative ? dot : line,
      dot: dot,
      name: c.text,
      time: c.textSecondary,
    );
  }

  @override
  Widget build(BuildContext context) {
    final part = AntPart(context, const [], event.states);
    final paper = _Paper.of(part);
    final ink = _ink(part);
    final drawn = switch (event.form) {
      RawScheduleEventForm.mark => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 1),
        child: _Dot(ink.dot, isHollow: isTentative),
      ),
      RawScheduleEventForm.row => _row(part, paper, ink),
      RawScheduleEventForm.line => _line(part, ink),
      RawScheduleEventForm.block => _block(part, ink),
    };
    if (event.states.contains(WidgetState.dragged)) {
      return Opacity(opacity: 0.4, child: drawn);
    }
    if (event.handles.isEmpty) return drawn;
    return Stack(
      fit: StackFit.expand,
      clipBehavior: Clip.none,
      children: [
        drawn,
        for (final edge in event.handles) _handle(paper, edge, ink.dot),
      ],
    );
  }

  // A dot on an edge that a finger can drag, half of it over the edge.
  Widget _handle(_Paper paper, RawDragEdge edge, Color color) {
    const size = 12.0;
    final isStart = edge == RawDragEdge.start;
    final dot = SizedBox.square(
      dimension: size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: paper.work,
          shape: BoxShape.circle,
          border: Border.all(color: color, width: 2),
        ),
      ),
    );
    return event.form == RawScheduleEventForm.line
        ? PositionedDirectional(
            start: isStart ? 4 - size / 2 : null,
            end: isStart ? null : 4 - size / 2,
            top: 0,
            bottom: 2,
            child: Center(child: dot),
          )
        // At opposite corners, so that both are seen on a short event.
        : PositionedDirectional(
            start: isStart ? null : 10,
            end: isStart ? 12 : null,
            top: isStart ? -size / 2 : null,
            bottom: isStart ? null : 2 - size / 2,
            child: dot,
          );
  }

  // The tag. It is cut off on the side where the event goes on.
  Widget _tag(AntPart part, _Ink ink, {required Widget child}) {
    final isBlock = event.form == RawScheduleEventForm.block;
    final radius = Radius.circular(part.corners.sm);
    final start = event.startsBefore ? Radius.zero : radius;
    final end = event.endsAfter ? Radius.zero : radius;
    final corners =
        (isBlock
                ? BorderRadiusDirectional.only(
                    topStart: start,
                    topEnd: start,
                    bottomStart: end,
                    bottomEnd: end,
                  )
                : BorderRadiusDirectional.only(
                    topStart: start,
                    bottomStart: start,
                    topEnd: end,
                    bottomEnd: end,
                  ))
            .resolve(part.direction);
    return AntSurface(
      face: AntFace(
        fill: ink.fill,
        line: ink.line,
        dashed: isTentative,
        corners: corners,
        // What is in the hand lies over the others.
        shadows: event.isPreview
            ? AntElevation.floating.shadows(isDark: part.colors.isDark)
            : const [],
        focus: part.isFocused,
        focusGap: -2,
      ),
      child: child,
    );
  }

  Widget _text(AntPart part, _Ink ink) => RawScheduleEventText(
    event,
    style: part.type.small.copyWith(color: ink.name),
    timeStyle: part.type.small.copyWith(
      color: ink.time,
      fontFeatures: _figures,
    ),
  );

  Widget _block(AntPart part, _Ink ink) => Padding(
    // A gap to the next event.
    padding: const EdgeInsetsDirectional.only(end: 2, bottom: 2),
    child: _tag(
      part,
      ink,
      child: Padding(
        padding: const EdgeInsetsDirectional.only(start: 7, end: 4),
        child: SizedBox.expand(child: _text(part, ink)),
      ),
    ),
  );

  Widget _line(AntPart part, _Ink ink) {
    // At a time of its day it is a note of a calendar: a dot and its name.
    final isNote = !event.isBar;
    final text = Align(
      alignment: AlignmentDirectional.centerStart,
      child: _text(part, ink),
    );
    return Padding(
      padding: EdgeInsetsDirectional.only(
        start: event.startsBefore ? 0 : 4,
        end: event.endsAfter ? 0 : 4,
        bottom: 2,
      ),
      child: !isNote
          ? _tag(
              part,
              ink,
              child: Padding(
                padding: const EdgeInsetsDirectional.only(start: 7, end: 4),
                child: text,
              ),
            )
          : _stated(
              part.context,
              event.states,
              color: part.isSelected || event.isPreview ? ink.fill : null,
              child: Padding(
                padding: const EdgeInsetsDirectional.only(start: 8, end: 4),
                child: Row(
                  children: [
                    _Dot(ink.dot, isHollow: isTentative),
                    const SizedBox(width: 6),
                    Expanded(child: text),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _row(AntPart part, _Paper paper, _Ink ink) {
    final c = part.colors;
    final type = part.isMobile ? part.type.large : part.type.base;
    final name = Text(event.label, style: type.copyWith(color: paper.ink));
    final time = Text(
      event.timeLabel,
      style: (part.isMobile ? part.type.small : part.type.base).copyWith(
        color: paper.quiet,
        fontFeatures: _figures,
      ),
    );
    return _stated(
      part.context,
      event.states,
      color: !part.isSelected
          ? null
          : part.isHovered
          ? c.primary.bgHover
          : c.primary.bg,
      radius: 0,
      child: DecoratedBox(
        // As between the rows of a table.
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: paper.line)),
        ),
        child: LayoutBuilder(
          builder: (context, box) {
            // In a window the times stand under each other.
            final times = _timesIn(context, box.maxWidth);
            final dot = _Dot(ink.dot, isHollow: isTentative);
            return Padding(
              padding: EdgeInsets.symmetric(
                horizontal: times == null ? 0 : 16,
                vertical: part.isMobile ? 8 : 12,
              ),
              child: times != null
                  ? Row(
                      children: [
                        SizedBox(width: times, child: time),
                        dot,
                        const SizedBox(width: 8),
                        Expanded(child: name),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            dot,
                            const SizedBox(width: 8),
                            Expanded(child: name),
                          ],
                        ),
                        Padding(
                          padding: const EdgeInsetsDirectional.only(start: 14),
                          child: time,
                        ),
                      ],
                    ),
            );
          },
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('event', event.label))
      ..add(EnumProperty<AntHue>('hue', hue, defaultValue: null))
      ..add(EnumProperty<AntStatus>('status', status, defaultValue: null))
      ..add(ColorProperty('color', color, defaultValue: null))
      ..add(
        FlagProperty('isTentative', value: isTentative, ifTrue: 'tentative'),
      );
  }
}

// The colours of an event.
class _Ink {
  const _Ink({
    required this.fill,
    required this.line,
    required this.dot,
    required this.name,
    required this.time,
  });

  final Color fill, line, dot, name, time;
}

// The dot of a badge; a ring for what isn't certain.
class _Dot extends StatelessWidget {
  const _Dot(this.color, {this.isHollow = false});

  final Color color;
  final bool isHollow;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 6,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: isHollow ? null : color,
        shape: BoxShape.circle,
        border: isHollow ? Border.all(color: color) : null,
      ),
    ),
  );
}

// A free time with the focus, or a new event that is drawn there: its time, as
// nobody has named it yet.
class _Free extends StatelessWidget {
  const _Free(this.free, this.paper);

  final RawScheduleFreeDetails free;
  final _Paper paper;

  @override
  Widget build(BuildContext context) {
    if (!free.isDrawn) {
      return _stated(context, free.states, child: const SizedBox.expand());
    }
    final part = AntPart(context, const [], const {});
    final tone = part.colors.primary;
    final style = part.type.small.copyWith(
      color: paper.ink,
      fontFeatures: _figures,
    );
    final line =
        MediaQuery.textScalerOf(context).scale(style.fontSize!) * style.height!;
    final room = ((free.height - 2 - line) / 2).clamp(0.0, 4.0);
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 2, bottom: 2),
      child: AntSurface(
        face: AntFace(
          fill: tone.bg,
          line: tone.base,
          radius: part.corners.sm,
          shadows: AntElevation.floating.shadows(isDark: part.colors.isDark),
        ),
        child: Padding(
          padding: EdgeInsetsDirectional.only(start: 7, end: 4, top: room),
          child: OverflowBox(
            alignment: AlignmentDirectional.topStart,
            minHeight: 0,
            maxHeight: double.infinity,
            child: Text(
              free.timeLabel,
              style: style,
              maxLines: math.max(1, (free.height - 2 - 2 * room) ~/ line),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ),
    );
  }
}

// What turns the days, the year and the month to go to, and the views as joined
// buttons, as over Ant Design's calendar. A phone has the month as a title that
// opens wheels.
class _Header extends StatefulWidget {
  const _Header({
    required this.header,
    required this.controller,
    required this.views,
    required this.view,
    required this.onViewChanged,
    required this.width,
  });

  final RawScheduleHeaderDetails header;
  final RawScheduleController controller;
  final List<RawScheduleView> views;
  final RawScheduleView view;
  final ValueChanged<RawScheduleView> onViewChanged;
  final double width;

  @override
  State<_Header> createState() => _HeaderState();
}

class _HeaderState extends State<_Header> {
  bool _picks = false;

  DateTime get _date => widget.controller.date;

  // To another month, on the same day where it has one.
  void _goTo(int year, int month) => widget.controller.date = DateTime(
    year,
    month,
    math.min(_date.day, DateTime(year, month + 1, 0).day),
  );

  bool get _hasDay => switch (widget.view.kind) {
    RawScheduleViewKind.resources => true,
    RawScheduleViewKind.days => widget.view.dayCount == 1,
    _ => false,
  };

  // The years that can be chosen, as far as Ant Design's calendar goes.
  static const _years = 10;

  Future<void> _wheels() async {
    final words = RawWidgetsLocalizations.of(context);
    final date = _date, hasDay = _hasDay;
    final isYear = widget.view.kind == RawScheduleViewKind.year;
    final first = date.year - _years;
    setState(() => _picks = true);
    final rows = await Navigator.of(context, rootNavigator: true).push(
      antPickerRoute(
        context,
        semanticLabel: words.datePickerHelpText,
        columnsAt: (rows) {
          final year = first + rows[0];
          return [
            AntPickerColumn(
              semanticLabel: words.dateFieldYearLabel,
              itemCount: 2 * _years + 1,
              itemLabel: (i) => words.formatYear(DateTime(first + i)),
            ),
            if (!isYear)
              AntPickerColumn(
                semanticLabel: words.dateFieldMonthLabel,
                itemCount: 12,
                itemLabel: (i) => words.formatShortMonth(DateTime(year, i + 1)),
              ),
            if (hasDay)
              AntPickerColumn(
                semanticLabel: words.dateFieldDayLabel,
                itemCount: DateTime(year, rows[1] + 2, 0).day,
                itemLabel: (i) => words.formatDecimal(i + 1),
              ),
          ];
        },
        selection: [
          _years,
          if (!isYear) date.month - 1,
          if (hasDay) date.day - 1,
        ],
      ),
    );
    if (!mounted) return;
    setState(() => _picks = false);
    if (rows == null) return;
    final year = first + rows[0];
    hasDay
        ? widget.controller.date = DateTime(year, rows[1] + 1, rows[2] + 1)
        : _goTo(year, isYear ? date.month : rows[1] + 1);
  }

  // A heading that is pressed, and not a button in a heading.
  Widget _title(AntPart part) => MergeSemantics(
    child: Semantics(
      header: true,
      child: RawOpener(
        isOpen: _picks,
        child: RawButton(
          onPressed: () => unawaited(_wheels()),
          builder: (context, states, _) => _stated(
            context,
            states,
            color: part.colors.fillTertiary.withValues(alpha: 0),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: part.metrics.controlHeight,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      widget.header.title,
                      style: part.type.heading4.copyWith(
                        color: states.contains(WidgetState.pressed)
                            ? part.colors.textSecondary
                            : null,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  AntIcon(
                    AntIcons.downOutlined,
                    size: 14,
                    color: part.colors.textTertiary,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );

  // The year and the month that are shown, each to choose another. They are the
  // heading too. Of several people a day is shown, and chosen.
  Widget _selects(RawWidgetsLocalizations words, {required bool isWide}) {
    final date = _date;
    Widget sized(double width, Widget child) => isWide
        ? SizedBox(width: width * _scaleOf(context), child: child)
        : Expanded(child: child);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      header: true,
      label: widget.header.title,
      child: Row(
        mainAxisSize: isWide ? MainAxisSize.min : MainAxisSize.max,
        spacing: 8,
        children: [
          if (widget.view.kind == RawScheduleViewKind.resources)
            sized(
              168,
              AntDatePicker(
                value: date,
                firstDate: DateTime(date.year - 100),
                lastDate: DateTime(date.year + 100, 12, 31),
                semanticLabel: words.dateFieldDayLabel,
                onChanged: (day) {
                  if (day != null) widget.controller.date = day;
                },
              ),
            )
          else ...[
            sized(
              92,
              AntSelect<int>(
                semanticLabel: words.dateFieldYearLabel,
                value: date.year,
                options: [
                  for (var i = -_years; i <= _years; i++)
                    AntSelectOption(
                      value: date.year + i,
                      label: words.formatYear(DateTime(date.year + i)),
                    ),
                ],
                onChanged: (year) => _goTo(year, date.month),
              ),
            ),
            if (widget.view.kind != RawScheduleViewKind.year)
              sized(
                92,
                AntSelect<int>(
                  semanticLabel: words.dateFieldMonthLabel,
                  value: date.month,
                  options: [
                    for (var month = 1; month <= 12; month++)
                      AntSelectOption(
                        value: month,
                        label: words.formatShortMonth(
                          DateTime(date.year, month),
                        ),
                      ),
                  ],
                  onChanged: (month) => _goTo(date.year, month),
                ),
              ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final part = AntPart(context, const [], const {});
    final words = RawWidgetsLocalizations.of(context);
    final header = widget.header;
    final isMonth =
        widget.view.kind == RawScheduleViewKind.month && !header.isFolded;
    final width = widget.width / _scaleOf(context);
    final isWide = width >= _narrow;

    final gap = part.isMobile ? 4.0 : 8.0;
    final arrows = Row(
      mainAxisSize: MainAxisSize.min,
      spacing: gap,
      children: [
        AntButton.icon(
          type: AntButtonType.text,
          icon: const AntIcon(AntIcons.leftOutlined),
          semanticLabel: isMonth
              ? words.previousMonthTooltip
              : words.previousPageTooltip,
          onPressed: header.previous,
        ),
        AntButton.icon(
          type: AntButtonType.text,
          icon: const AntIcon(AntIcons.rightOutlined),
          semanticLabel: isMonth
              ? words.nextMonthTooltip
              : words.nextPageTooltip,
          onPressed: header.next,
        ),
      ],
    );
    final turns = Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: gap,
      runSpacing: 8,
      children: [
        AntButton(
          // It stays where it is while today is in sight, so that the focus does
          // too.
          onPressed: widget.controller.showToday,
          child: Text(words.currentDateLabel),
        ),
        arrows,
      ],
    );
    final Widget? choice;
    if (widget.views.length < 2) {
      choice = null;
    } else if (isWide && !part.isMobile) {
      choice = AntRadioGroup<RawScheduleView>.buttons(
        semanticLabel: words.scheduleViewLabel,
        options: widget.views,
        groupValue: widget.view,
        labelOf: (view) => view.labelOf(context),
        onChanged: widget.onViewChanged,
      );
    } else {
      choice = AntDropdown(
        alignEnd: true,
        semanticLabel: words.scheduleViewLabel,
        items: [
          for (final view in widget.views)
            AntDropdownItem(
              label: view.labelOf(context),
              checked: view == widget.view,
              onPressed: () => widget.onViewChanged(view),
            ),
        ],
        builder: (context, anchor) => AntButton(
          icon: const AntIcon(AntIcons.downOutlined),
          iconAtEnd: true,
          semanticLabel:
              '${words.scheduleViewLabel}, ${widget.view.labelOf(context)}',
          onPressed: anchor.toggle,
          child: Text(widget.view.labelOf(context)),
        ),
      );
    }
    final spin = header.isLoading ? const AntSpin(size: AntSize.small) : null;
    return Padding(
      padding: EdgeInsets.only(bottom: part.metrics.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          if (isWide)
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 16,
              runSpacing: 8,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 8,
                  children: [
                    turns,
                    Flexible(
                      child: part.isMobile
                          ? _title(part)
                          : _selects(words, isWide: true),
                    ),
                    ?spin,
                  ],
                ),
                ?choice,
              ],
            )
          else ...[
            Row(
              spacing: 8,
              children: [
                if (part.isMobile)
                  Flexible(child: _title(part))
                else
                  Expanded(child: _selects(words, isWide: false)),
                ?spin,
              ],
            ),
            // With large text the views go below.
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [turns, ?choice],
            ),
          ],
          if (header.error != null)
            AntAlert(
              status: AntStatus.error,
              title: Text(words.searchFailedMessage),
              action: AntButton(
                size: AntSize.small,
                onPressed: header.retry,
                child: Text(words.retryButtonLabel),
              ),
            ),
        ],
      ),
    );
  }
}

// A cell of the calendar, with a line over it that is coloured for today.
class _Cell extends StatelessWidget {
  const _Cell({
    required this.states,
    required this.paper,
    required this.isNow,
    this.isChosen = false,
    required this.child,
  });

  final Set<WidgetState> states;
  final _Paper paper;
  final bool isNow, isChosen;
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 4),
    child: _stated(
      context,
      states,
      color: isChosen ? AntTheme.of(context).colors.primary.bg : null,
      radius: 0,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: isNow ? paper.primary : paper.split,
              width: 2,
            ),
          ),
        ),
        child: child,
      ),
    ),
  );
}

// Over the hours of a day: its weekday and its number, or a person's name; over a
// month a weekday.
class _DayHead extends StatelessWidget {
  const _DayHead(this.day, this.paper);

  final RawScheduleDayDetails day;
  final _Paper paper;

  @override
  Widget build(BuildContext context) {
    final part = AntPart(context, const [], const {});
    final type = part.type;
    final number = day.numberLabel;
    final ink = day.isToday && day.resource == null ? paper.primary : paper.ink;
    Text label({Color? color, TextAlign? align}) => Text(
      day.label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      textAlign: align,
      style: (part.isMobile ? type.small : type.base).copyWith(color: color),
    );
    // The weekdays of a month stand over its numbers.
    if (number == null && day.resource == null) {
      return LayoutBuilder(
        builder: (context, box) {
          final isNarrow = _isNarrow(context, box.maxWidth);
          return Padding(
            padding: EdgeInsetsDirectional.only(
              end: isNarrow ? 0 : 12,
              bottom: 4,
            ),
            child: label(
              color: isNarrow ? paper.quiet : paper.ink,
              align: isNarrow ? TextAlign.center : TextAlign.end,
            ),
          );
        },
      );
    }
    if (part.isMobile) {
      return _stated(
        context,
        day.states,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 2,
            children: [
              label(
                color: number == null
                    ? paper.ink
                    : day.isToday
                    ? paper.primary
                    : paper.quiet,
              ),
              if (number != null)
                _Number(number, paper, isFilled: day.isToday, color: paper.ink),
            ],
          ),
        ),
      );
    }
    return _Cell(
      states: day.states,
      paper: paper,
      isNow: day.isToday && day.resource == null,
      child: Padding(
        padding: const EdgeInsets.only(top: 6, bottom: 4),
        child: LayoutBuilder(
          builder: (context, box) {
            final isNarrow = _isNarrow(context, box.maxWidth);
            final weekday = label(
              color: number != null && !day.isToday ? paper.quiet : ink,
            );
            if (number == null) {
              return Padding(
                padding: EdgeInsets.symmetric(horizontal: isNarrow ? 2 : 8),
                child: weekday,
              );
            }
            final figure = Text(
              // A month that begins in the week is named, as the one over the week
              // is that of another day.
              day.date.day == 1 && !isNarrow
                  ? RawWidgetsLocalizations.of(context)
                        .formatShortMonthDay(day.date)
                  : number,
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.clip,
              style: type.heading5.copyWith(color: ink, fontFeatures: _figures),
            );
            if (isNarrow) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [weekday, figure],
              );
            }
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                // Over a wide day both stand at its start.
                spacing: 8,
                children: [
                  if (box.maxWidth > 320 * _scaleOf(context))
                    weekday
                  else
                    Expanded(child: weekday),
                  figure,
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

// Whether the days of a month have dots and no names.
bool _isNarrow(BuildContext context, double width) =>
    width < _scaleOf(context) * const RawScheduleSizes().monthDay;

// The number of a day on a phone, in a square when it is chosen.
class _Number extends StatelessWidget {
  const _Number(
    this.number,
    this.paper, {
    required this.isFilled,
    required this.color,
  });

  final String number;
  final _Paper paper;
  final bool isFilled;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final part = AntPart(context, const [], const {});
    return SizedBox.square(
      dimension: MediaQuery.textScalerOf(context).scale(30),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: isFilled ? paper.primary : null,
          borderRadius: BorderRadius.circular(part.corners.sm),
        ),
        child: Center(
          child: Text(
            number,
            maxLines: 1,
            softWrap: false,
            style: part.type.large.copyWith(
              height: 1,
              color: isFilled ? part.colors.onSolid : color,
            ),
          ),
        ),
      ),
    );
  }
}

class _MonthDay extends StatelessWidget {
  const _MonthDay(this.day, this.paper);

  final RawScheduleDayDetails day;
  final _Paper paper;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final ink = day.isToday
          ? paper.primary
          : day.isInMonth
          ? paper.ink
          : paper.faint;
      // In a narrow month each day stands by itself, with its events as dots.
      if (_isNarrow(context, box.maxWidth)) {
        return _stated(
          context,
          day.states,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 2,
            children: [
              _Number(
                day.numberLabel!,
                paper,
                isFilled: day.isChosen,
                color: ink,
              ),
              SizedBox(
                height: 6,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: day.marks,
                ),
              ),
            ],
          ),
        );
      }
      return _Cell(
        states: day.states,
        paper: paper,
        isNow: day.isToday,
        child: Align(
          alignment: AlignmentDirectional.topEnd,
          child: Padding(
            padding: const EdgeInsetsDirectional.only(top: 6, end: 8),
            child: Text(
              day.numberLabel!,
              style: AntPart(
                context,
                const [],
                const {},
              ).type.base.copyWith(color: ink, fontFeatures: _figures),
            ),
          ),
        ),
      );
    },
  );
}

// A month of a year, as large as its cell, with how many events it has.
class _YearMonth extends StatelessWidget {
  const _YearMonth(this.month, this.paper);

  final RawScheduleMonthDetails month;
  final _Paper paper;

  @override
  Widget build(BuildContext context) {
    final part = AntPart(context, const [], const {});
    final words = RawWidgetsLocalizations.of(context);
    return _Cell(
      states: month.states,
      paper: paper,
      isNow: month.isCurrent,
      isChosen: month.isChosen,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 6, 8, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              month.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.end,
              style: part.type.base.copyWith(
                color: month.isCurrent || month.isChosen
                    ? paper.primary
                    : paper.ink,
              ),
            ),
            if (month.eventCount > 0)
              Flexible(
                child: Text(
                  words.eventCountLabel(month.eventCount),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: part.type.small.copyWith(color: paper.quiet),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// How wide the times of a list are in a room of [width], where they stand under
// each other. Null where it is too narrow: a time is below its name there, and
// both begin at the edge of the page.
double? _timesIn(BuildContext context, double width) {
  final times = MediaQuery.textScalerOf(context).scale(168);
  return width > 3 * times ? times : null;
}

// The head of a day in the list, as that of a table.
class _ListHead extends StatelessWidget {
  const _ListHead(this.day, this.paper);

  final RawScheduleDayDetails day;
  final _Paper paper;

  @override
  Widget build(BuildContext context) {
    final part = AntPart(context, const [], const {});
    final words = RawWidgetsLocalizations.of(context);
    return LayoutBuilder(
      builder: (context, box) {
        final isWide = _timesIn(context, box.maxWidth) != null;
        final room = EdgeInsets.symmetric(
          horizontal: isWide ? 16 : 0,
          vertical: isWide ? 8 : 4,
        );
        return Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: isWide ? paper.rest : null,
                  border: Border(bottom: BorderSide(color: paper.line)),
                ),
                child: Padding(
                  padding: room,
                  child: Text(
                    [
                      if (day.isToday) words.currentDateLabel,
                      day.label,
                    ].join(words.listSeparator),
                    style: part.type.base.copyWith(
                      fontWeight: FontWeight.w600,
                      color: day.isToday ? paper.primary : paper.ink,
                    ),
                  ),
                ),
              ),
              if (day.eventCount == 0)
                Padding(
                  padding: room + const EdgeInsets.symmetric(vertical: 4),
                  child: Text(
                    words.eventCountLabel(0),
                    style: part.type.base.copyWith(color: paper.quiet),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

// "3 more", with the menu that lists them.
class _More extends StatefulWidget {
  const _More(this.more, this.paper);

  final RawScheduleMoreDetails more;
  final _Paper paper;

  @override
  State<_More> createState() => _MoreState();
}

class _MoreState extends State<_More> {
  final MenuController _menu = MenuController();
  List<AntDropdownItem> _items = const [];

  void open(List<AntDropdownItem> items) {
    final label = widget.more.label;
    if (AntTheme.of(context).isMobile) {
      unawaited(antShowActions(context, items, semanticLabel: label));
      return;
    }
    if (_menu.isOpen) return _menu.close();
    setState(() => _items = items);
    _menu.open();
  }

  Widget _button(BuildContext context) {
    final more = widget.more, paper = widget.paper;
    final part = AntPart(context, const [], more.states);
    final c = part.colors;
    final isBlock = more.form == RawScheduleEventForm.block;
    final text = LayoutBuilder(
      builder: (context, box) {
        // "+12" where the words have no room.
        final isShort =
            more.count > 0 &&
            box.maxWidth < MediaQuery.textScalerOf(context).scale(48);
        return Text(
          isShort
              ? '+${RawWidgetsLocalizations.of(context).formatDecimal(more.count)}'
              : more.label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: part.type.small.copyWith(color: paper.quiet),
        );
      },
    );
    if (!isBlock) {
      return Padding(
        padding: const EdgeInsetsDirectional.only(start: 4, end: 4, bottom: 2),
        child: _stated(
          context,
          more.states,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: text,
            ),
          ),
        ),
      );
    }
    // A button, quieter than the events beside it.
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 2, bottom: 2),
      child: AntSurface(
        face: AntFace(
          fill: c.container,
          line: part.isPressed
              ? c.primary.active
              : part.isHovered
              ? c.primary.hover
              : c.border,
          radius: part.corners.sm,
          focus: part.isFocused,
          focusGap: -2,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: Center(child: text),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) =>
      // A press shows the day in a month, and all lines over the hours.
      widget.more.form != RawScheduleEventForm.block ||
          AntTheme.of(context).isMobile
      ? _button(context)
      : antMenuAt(
          controller: _menu,
          items: _items,
          semanticLabel: widget.more.label,
          anchorBuilder: (context, _) => _button(context),
        );
}

// The line of now, with the red dot of a badge at its start.
class _Now extends StatelessWidget {
  const _Now(this.paper);

  final _Paper paper;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 8,
    child: Stack(
      alignment: AlignmentDirectional.centerStart,
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          top: 3.5,
          bottom: 3.5,
          child: ColoredBox(color: paper.now),
        ),
        PositionedDirectional(
          start: -3,
          child: SizedBox.square(
            dimension: 6,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: paper.now,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

// The lines of the hours and of the days, as in a table, and the hours in which
// nobody works.
class _BackgroundPainter extends CustomPainter {
  const _BackgroundPainter({
    required this.background,
    required this.paper,
    required this.isStart,
  });

  final RawScheduleBackgroundDetails background;
  final _Paper paper;

  // Whether the day's start is on the left.
  final bool isStart;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = paper.work);
    final rest = Paint()..color = paper.rest;
    for (final (:top, :bottom) in [...background.rest, ?background.leftOut]) {
      canvas.drawRect(Rect.fromLTRB(0, top, size.width, bottom), rest);
    }
    final pen = Paint()
      ..color = paper.line
      ..strokeWidth = 1;
    for (var hour = 0; hour < 24; hour++) {
      final y = hour * background.hourHeight + 0.5;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), pen);
    }
    final x = isStart ? 0.5 : size.width - 0.5;
    canvas.drawLine(Offset(x, 0), Offset(x, size.height), pen);
  }

  @override
  bool shouldRepaint(_BackgroundPainter old) =>
      !identical(background, old.background) ||
      paper != old.paper ||
      isStart != old.isStart;
}
