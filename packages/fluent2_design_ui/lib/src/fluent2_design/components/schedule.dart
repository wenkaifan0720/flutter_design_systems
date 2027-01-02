/// An app's events by days and hours, as in a calendar app.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons.dart';
import '../parts/high_contrast.dart';
import '../parts/mobile.dart';
import '../parts/sizes.dart';
import '../parts/windows.dart';
import '../theme.dart';
import 'button/button.dart';
import 'date/date_picker.dart';
import 'feedback/spinner.dart';
import 'menu/menu.dart';
import 'message_bar/message_bar.dart';
import 'popover/popover.dart';
import 'pressable/pressable.dart';
import 'sheet.dart';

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
/// a month, a list, or people beside each other.
///
/// The [events] are of any type and in any order, and there may be years of
/// them. It fills the height it is given, so put it in an [Expanded] or a
/// [SizedBox]. On a phone it has other views than in a window: see [views].
///
/// ```dart
/// SizedBox(height: 600, child: Fluent2Schedule<DateTime>(events: [DateTime(2027, 1, 5, 9)], slotOf: (start) => RawScheduleSlot(start, start.add(const Duration(hours: 1))), labelOf: (start) => 'Review', onEventPressed: (start) {}))
/// ```
class Fluent2Schedule<T extends Object> extends StatefulWidget {
  /// A schedule of [events].
  const Fluent2Schedule({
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

  /// Draws an event; null for a [Fluent2ScheduleEvent]. Return one with a tone
  /// or a colour to tell kinds of events apart.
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
  /// events. While the future that it returns isn't done, a ring turns beside
  /// the title. When it ends with an error, a message there can try again.
  final FutureOr<void> Function(RawDateRange days)? onDaysChanged;

  /// Turns it, and says which days it shows; dispose it yourself.
  final RawScheduleController? controller;

  /// The views to choose from. Null has a day, a week, a month and a list, and
  /// three days in place of the week where it is narrow. With only one there is
  /// nothing to choose.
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
  State<Fluent2Schedule<T>> createState() => _Fluent2ScheduleState<T>();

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

class _Fluent2ScheduleState<T extends Object>
    extends State<Fluent2Schedule<T>> {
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
            ? RawScheduleView.days(_isLarge(context) ? 2 : 3)
            : const RawScheduleView.week(),
        const RawScheduleView.month(),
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

  Future<void> _list(
    BuildContext button,
    List<RawScheduleEventDetails<T>> events,
  ) async {
    final chosen = await Fluent2Menu.show<T>(
      button,
      semanticLabel: RawWidgetsLocalizations.of(context)
          .moreCountLabel(events.length),
      items: [
        for (final event in events)
          Fluent2MenuItem(event.data, event.label, secondary: event.timeLabel),
      ],
    );
    if (chosen != null) widget.onEventPressed?.call(chosen);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    final paper = _Paper.of(t);
    final isPhone = fluent2OnMobile(t);
    return LayoutBuilder(
      builder: (context, constraints) {
        final isNarrow = constraints.maxWidth < Fluent2Layout.medium;
        final views = _views(isNarrow: isNarrow);
        final view = _view(views);
        // What a day of a month opens.
        final day =
            views.where((v) => v == const RawScheduleView.day()).firstOrNull ??
            views
                .where((v) => v.kind == RawScheduleViewKind.resources)
                .firstOrNull;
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
          onDayPressed: day == null || view == day
              ? null
              : (date) {
                  _controller.date = date;
                  _choose(day);
                },
          onMonthPressed:
              view.kind != RawScheduleViewKind.year ||
                  !views.contains(const RawScheduleView.month())
              ? null
              : (date) {
                  _controller.date = date;
                  _choose(const RawScheduleView.month());
                },
          onMorePressed: (button, events) => unawaited(_list(button, events)),
          onDaysChanged: widget.onDaysChanged,
          workingHours: widget.workingHours,
          zone: widget.zone,
          zonesBeside: widget.zonesBeside,
          firstWeekday: widget.firstWeekday,
          sizes: RawScheduleSizes(
            hour: isPhone ? 60 : 52,
            target: isPhone ? Fluent2Layout.hitTargetOf(context) : 0,
            monthHead: isPhone ? 32 : 30,
          ),
          hourStyle: t.caption1.c(paper.quiet).figuresIn(t),
          headerBuilder: (context, header) => _Header(
            header: header,
            controller: _controller,
            views: views,
            view: view,
            onViewChanged: _choose,
            isNarrow: isNarrow,
            firstWeekday: widget.firstWeekday,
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
              (context, event) => Fluent2ScheduleEvent(event),
        );
      },
    );
  }
}

bool _isLarge(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(1) > 1.3;

// The colours of a schedule, which on Windows are WinUI's.
@immutable
class _Paper {
  const _Paper({
    required this.page,
    required this.work,
    required this.line,
    required this.faintLine,
    required this.rest,
    required this.ink,
    required this.quiet,
    required this.faint,
    required this.accent,
    required this.accentInk,
    required this.onAccent,
    required this.hover,
    required this.press,
  });

  factory _Paper.of(Fluent2ThemeData t) {
    final c = t.colors;
    if (fluent2OnWindows(t)) {
      final win = Fluent2WinColors.of(t);
      final accent = Fluent2WinAccent.of(t);
      return _Paper(
        page: c.neutralBackground1,
        work: win.layerFillColorAlt,
        line: win.controlStrokeColorSecondary,
        faintLine: win.dividerStrokeColorDefault,
        rest: win.controlAltFillColorSecondary,
        ink: win.textFillColorPrimary,
        quiet: win.textFillColorSecondary,
        faint: win.textFillColorTertiary,
        accent: accent.fill,
        accentInk: accent.text,
        onAccent: win.textOnAccentFillColorPrimary,
        hover: win.subtleFillColorSecondary,
        press: win.subtleFillColorTertiary,
      );
    }
    return _Paper(
      page: c.neutralBackground1,
      work: c.neutralBackground1,
      line: t.isDark ? c.neutralStroke3 : c.neutralStroke2,
      faintLine: c.neutralStroke3,
      rest: t.isDark ? c.neutralBackground2 : c.neutralBackground3,
      ink: c.neutralForeground1,
      quiet: c.neutralForeground2,
      faint: c.neutralForeground4,
      accent: c.compoundBrandBackground,
      accentInk: c.brandForeground1,
      onAccent: c.neutralForegroundOnBrand,
      hover: c.subtleBackgroundHover,
      press: c.subtleBackgroundPressed,
    );
  }

  // The hours in which one works, and the others.
  final Color work, rest;
  final Color page, line, faintLine;
  final Color ink, quiet, faint;
  final Color accent, accentInk, onAccent;
  final Color hover, press;

  Color? under(Set<WidgetState> states) => states.contains(WidgetState.pressed)
      ? press
      : states.contains(WidgetState.hovered)
      ? hover
      : null;

  @override
  bool operator ==(Object other) =>
      other is _Paper &&
      other.page == page &&
      other.work == work &&
      other.line == line &&
      other.faintLine == faintLine &&
      other.rest == rest &&
      other.ink == ink &&
      other.accent == accent;

  @override
  int get hashCode =>
      Object.hash(page, work, line, faintLine, rest, ink, accent);
}

// [child] with the colour of a pointer under it, and the ring of the focus
// inside it.
Widget _stated(
  Set<WidgetState> states, {
  required Widget child,
  Color? color,
  required double radius,
}) => Stack(
  fit: StackFit.passthrough,
  children: [
    DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
      ),
      child: child,
    ),
    if (states.contains(WidgetState.focused))
      Positioned.fill(
        child: IgnorePointer(child: Fluent2FocusRing(radius: radius)),
      ),
  ],
);

/// An event of a [Fluent2Schedule]: a block at its hours, a line over a day, a
/// row of a list, or a dot in a narrow month.
///
/// ```dart
/// Fluent2Schedule(events: bookings, slotOf: slotOf, labelOf: labelOf, eventBuilder: (context, event) => Fluent2ScheduleEvent(event, tone: Fluent2Tone.success))
/// ```
class Fluent2ScheduleEvent extends StatelessWidget {
  /// Draws [event].
  const Fluent2ScheduleEvent(
    this.event, {
    super.key,
    this.tone = Fluent2Tone.brand,
    this.color,
    this.isTentative = false,
  });

  /// What the schedule gives its `eventBuilder`.
  final RawScheduleEventDetails<Object?> event;

  /// What it means, which gives it its colour.
  final Fluent2Tone tone;

  /// A colour of your own, such as that of a calendar, for its bar and as a tint
  /// behind its text; null for the colours of [tone].
  final Color? color;

  /// Whether it isn't certain yet, such as an invitation without an answer: its
  /// bar has stripes.
  final bool isTentative;

  _Ink _ink(Fluent2ThemeData t, _Paper paper) {
    final c = t.colors;
    final tones = t.tone(tone);
    final color = this.color;
    final isPlain = color == null && tone == Fluent2Tone.informative;
    final bar =
        color ??
        (isPlain
            ? c.neutralForeground3
            : t.isDark
            ? tones.foreground
            : tones.solid);
    final isSelected = event.states.contains(WidgetState.selected);
    // A whole row in the full colour would be louder than all else on the page.
    if (isSelected && event.form != RawScheduleEventForm.row) {
      final fill =
          color ?? (isPlain ? c.neutralBackgroundInverted : tones.solid);
      final ink = color != null
          ? RawPalette.mostReadable(
              const [Color(0xFFFFFFFF), Color(0xFF242424)],
              on: [color],
            )
          : isPlain
          ? c.neutralForegroundInverted
          : tones.onSolid;
      return _Ink(fill: fill, bar: fill, name: ink, time: ink, mark: bar);
    }
    // The grey of a neutral tone is that of the hours outside work.
    final rest = color != null || isPlain
        ? Color.alphaBlend(
            bar.withValues(alpha: t.isDark ? 0.24 : 0.14),
            paper.page,
          )
        : tones.tint;
    final press = event.states.contains(WidgetState.pressed)
        ? 0.2
        : event.states.contains(WidgetState.hovered)
        ? 0.1
        : 0.0;
    return _Ink(
      fill: Color.lerp(rest, bar, press + (isSelected ? 0.1 : 0))!,
      bar: bar,
      name: c.neutralForeground1,
      time: c.neutralForeground2,
      mark: bar,
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    final paper = _Paper.of(t);
    final ink = _ink(t, paper);
    final drawn = switch (event.form) {
      RawScheduleEventForm.mark => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 1),
        child: SizedBox.square(
          dimension: 6,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: isTentative ? null : ink.mark,
              shape: BoxShape.circle,
              border: isTentative ? Border.all(color: ink.mark) : null,
            ),
          ),
        ),
      ),
      RawScheduleEventForm.row => _row(context, t, paper, ink),
      RawScheduleEventForm.line => _line(context, t, ink),
      RawScheduleEventForm.block => _block(context, t, ink),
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
        for (final edge in event.handles) _handle(paper, edge, ink.mark),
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
          color: paper.page,
          shape: BoxShape.circle,
          border: Border.all(color: color, width: 2),
        ),
      ),
    );
    return event.form == RawScheduleEventForm.line
        ? PositionedDirectional(
            start: isStart ? -size / 2 : null,
            end: isStart ? null : -size / 2,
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

  // The tile with its bar. It is cut off on the side where the event goes on.
  Widget _tile(
    BuildContext context,
    Fluent2ThemeData t,
    _Ink ink, {
    required Widget child,
  }) {
    final isBlock = event.form == RawScheduleEventForm.block;
    final radius = Radius.circular(t.radiusMedium);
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
            .resolve(Directionality.of(context));
    final isContrast = identical(t.colors, fluent2ContrastColors);
    Widget tile = CustomPaint(
      painter: _TilePainter(
        corners: corners,
        fill: ink.fill,
        // A bar at the start of what one sees, not where it goes on.
        bar: !isBlock && event.startsBefore ? null : ink.bar,
        under: ink.fill,
        side: isContrast ? t.colors.neutralForeground1 : null,
        isPill: fluent2OnWindows(t),
        hasStripes: isTentative,
        isStart: Directionality.of(context) == TextDirection.ltr,
      ),
      child: child,
    );
    // What is in the hand lies over the others.
    if (event.isPreview) {
      tile = DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: corners,
          boxShadow: t.shadows.shadow8,
        ),
        child: tile,
      );
    }
    if (!event.states.contains(WidgetState.focused)) return tile;
    return Stack(
      fit: StackFit.passthrough,
      children: [
        tile,
        Positioned.fill(
          child: IgnorePointer(child: Fluent2FocusRing(radius: t.radiusMedium)),
        ),
      ],
    );
  }

  Widget _text(Fluent2ThemeData t, _Ink ink) => RawScheduleEventText(
    event,
    style: t.caption1Strong.c(ink.name),
    timeStyle: t.caption1.c(ink.time).figuresIn(t),
  );

  Widget _block(BuildContext context, Fluent2ThemeData t, _Ink ink) => Padding(
    // A gap to the next event.
    padding: const EdgeInsetsDirectional.only(end: 2, bottom: 2),
    child: _tile(
      context,
      t,
      ink,
      child: Padding(
        padding: const EdgeInsetsDirectional.only(start: 10, end: 4),
        child: SizedBox.expand(child: _text(t, ink)),
      ),
    ),
  );

  Widget _line(BuildContext context, Fluent2ThemeData t, _Ink ink) => Padding(
    padding: EdgeInsetsDirectional.only(
      start: event.startsBefore ? 0 : 2,
      end: event.endsAfter ? 0 : 2,
      bottom: 2,
    ),
    child: _tile(
      context,
      t,
      ink,
      child: Padding(
        padding: EdgeInsetsDirectional.only(
          start: event.startsBefore ? 6 : 10,
          end: 4,
        ),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: _text(t, ink),
        ),
      ),
    ),
  );

  Widget _row(
    BuildContext context,
    Fluent2ThemeData t,
    _Paper paper,
    _Ink ink,
  ) {
    final isSelected = event.states.contains(WidgetState.selected);
    final name = Text(event.label, style: t.body1Strong.c(paper.ink));
    final time = Text(
      event.timeLabel,
      style: t.caption1.c(paper.quiet).figuresIn(t),
    );
    return _stated(
      event.states,
      color: isSelected ? ink.fill : paper.under(event.states),
      radius: t.radiusMedium,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: fluent2OnMobile(t)
              ? math.max(56, Fluent2Layout.hitTargetOf(context))
              : 40,
        ),
        child: LayoutBuilder(
          builder: (context, box) {
            // In a window the times stand under each other.
            final times = _timesIn(context, box.maxWidth);
            final bar = _Bar(
              color: ink.bar,
              hasStripes: isTentative,
              under: isSelected ? ink.fill : paper.page,
            );
            return Padding(
              padding: EdgeInsets.symmetric(
                horizontal: times == null ? 0 : Fluent2Spacing.s,
                vertical: Fluent2Spacing.sNudge,
              ),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (times != null)
                      SizedBox(
                        width: times,
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: time,
                        ),
                      ),
                    bar,
                    const SizedBox(width: Fluent2Spacing.m),
                    Expanded(
                      child: times != null
                          ? Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: name,
                            )
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [name, time],
                            ),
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

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('event', event.label))
      ..add(
        EnumProperty<Fluent2Tone>(
          'tone',
          tone,
          defaultValue: Fluent2Tone.brand,
        ),
      )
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
    required this.bar,
    required this.name,
    required this.time,
    required this.mark,
  });

  final Color fill, bar, name, time;

  /// On the page, as a dot or a handle.
  final Color mark;
}

// The stripes of what isn't certain, in [bar] over [under].
void _stripe(Canvas canvas, Rect box, Color bar, Color under) {
  canvas
    ..save()
    ..clipRect(box)
    ..drawRect(box, Paint()..color = under);
  final pen = Paint()
    ..color = bar
    ..strokeWidth = 1.5;
  for (var y = box.top; y < box.bottom + box.width; y += 4) {
    canvas.drawLine(Offset(box.left, y), Offset(box.right, y - box.width), pen);
  }
  canvas.restore();
}

// The tile of an event, with a bar at its start: at its edge, or on Windows a
// pill inside it.
class _TilePainter extends CustomPainter {
  const _TilePainter({
    required this.corners,
    required this.fill,
    required this.bar,
    required this.under,
    required this.side,
    required this.isPill,
    required this.hasStripes,
    required this.isStart,
  });

  final BorderRadius corners;
  final Color fill, under;
  final Color? bar, side;
  final bool isPill, hasStripes, isStart;

  @override
  void paint(Canvas canvas, Size size) {
    final tile = corners.toRRect(Offset.zero & size);
    canvas.drawRRect(tile, Paint()..color = fill);
    if (bar case final bar?) {
      final width = isPill ? 3.0 : 4.0, inset = isPill ? 3.0 : 0.0;
      final box = Rect.fromLTWH(
        isStart ? inset : size.width - inset - width,
        inset,
        width,
        math.max(0, size.height - 2 * inset),
      );
      canvas.save();
      if (isPill) {
        canvas.clipRRect(
          RRect.fromRectAndRadius(box, const Radius.circular(1.5)),
        );
      } else {
        canvas.clipRRect(tile);
      }
      if (hasStripes) {
        _stripe(canvas, box, bar, under);
      } else {
        canvas.drawRect(box, Paint()..color = bar);
      }
      canvas.restore();
    }
    if (side case final side?) {
      canvas.drawRRect(
        tile.deflate(0.5),
        Paint()
          ..color = side
          ..style = PaintingStyle.stroke,
      );
    }
  }

  @override
  bool shouldRepaint(_TilePainter old) =>
      corners != old.corners ||
      fill != old.fill ||
      bar != old.bar ||
      side != old.side ||
      isPill != old.isPill ||
      hasStripes != old.hasStripes ||
      isStart != old.isStart;
}

// The bar at the side of a row.
class _Bar extends StatelessWidget {
  const _Bar({
    required this.color,
    required this.hasStripes,
    required this.under,
  });

  final Color color, under;
  final bool hasStripes;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 4,
    child: CustomPaint(
      painter: _BarPainter(color, under, hasStripes: hasStripes),
    ),
  );
}

class _BarPainter extends CustomPainter {
  const _BarPainter(this.color, this.under, {required this.hasStripes});

  final Color color, under;
  final bool hasStripes;

  @override
  void paint(Canvas canvas, Size size) {
    final box = Offset.zero & size;
    canvas.clipRRect(RRect.fromRectAndRadius(box, const Radius.circular(2)));
    hasStripes
        ? _stripe(canvas, box, color, under)
        : canvas.drawRect(box, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_BarPainter old) =>
      color != old.color || under != old.under || hasStripes != old.hasStripes;
}

// A free time with the focus, or a new event that is drawn there: its time, as
// nobody has named it yet.
class _Free extends StatelessWidget {
  const _Free(this.free, this.paper);

  final RawScheduleFreeDetails free;
  final _Paper paper;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    if (!free.isDrawn) {
      return _stated(
        free.states,
        color: paper.under(free.states),
        radius: t.radiusMedium,
        child: const SizedBox.expand(),
      );
    }
    final tones = t.tone(Fluent2Tone.brand);
    final style = t.caption1Strong.c(paper.ink).figuresIn(t);
    final line =
        MediaQuery.textScalerOf(context).scale(style.fontSize!) * style.height!;
    final room = ((free.height - 2 - line) / 2).clamp(0.0, 4.0);
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 2, bottom: 2),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: tones.tint,
          borderRadius: BorderRadius.circular(t.radiusMedium),
          border: Border.all(color: paper.accent),
          boxShadow: t.shadows.shadow8,
        ),
        child: Padding(
          padding: EdgeInsetsDirectional.only(start: 10, end: 4, top: room),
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

// What turns the days and the title, which opens a calendar, and the views in a
// menu, as in Outlook.
class _Header extends StatefulWidget {
  const _Header({
    required this.header,
    required this.controller,
    required this.views,
    required this.view,
    required this.onViewChanged,
    required this.isNarrow,
    required this.firstWeekday,
  });

  final RawScheduleHeaderDetails header;
  final RawScheduleController controller;
  final List<RawScheduleView> views;
  final RawScheduleView view;
  final ValueChanged<RawScheduleView> onViewChanged;
  final bool isNarrow;
  final int? firstWeekday;

  @override
  State<_Header> createState() => _HeaderState();
}

class _HeaderState extends State<_Header> {
  bool _picks = false, _chooses = false;

  Future<void> _pickDay(BuildContext button) async {
    Widget calendar(BuildContext context) => Fluent2Calendar(
      value: widget.controller.date,
      firstDayOfWeek: widget.firstWeekday,
      onChanged: Navigator.of(context).pop,
    );
    setState(() => _picks = true);
    final day = await (Fluent2Layout.popsOver(context)
        ? Fluent2Flyout.show<DateTime>(
            button,
            withArrow: false,
            preferBelow: true,
            label: RawWidgetsLocalizations.of(context).datePickerHelpText,
            builder: calendar,
          )
        : Fluent2Sheet.show<DateTime>(
            context,
            title: RawWidgetsLocalizations.of(context).datePickerHelpText,
            builder: (context) => [Center(child: calendar(context))],
          ));
    if (!mounted) return;
    setState(() => _picks = false);
    if (day != null) widget.controller.date = day;
  }

  Future<void> _chooseView(BuildContext button) async {
    setState(() => _chooses = true);
    final view = await Fluent2Menu.show<RawScheduleView>(
      button,
      semanticLabel: RawWidgetsLocalizations.of(context).scheduleViewLabel,
      align: RawPopoverAlign.end,
      items: [
        for (final view in widget.views)
          Fluent2MenuItem(
            view,
            view.labelOf(context),
            checked: view == widget.view,
            isRadio: true,
          ),
      ],
    );
    if (!mounted) return;
    setState(() => _chooses = false);
    if (view != null) widget.onViewChanged(view);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    final words = RawWidgetsLocalizations.of(context);
    final header = widget.header;
    final isPhone = fluent2OnMobile(t);
    final isMonth =
        widget.view.kind == RawScheduleViewKind.month && !header.isFolded;

    // One heading that is pressed, and not a button in a heading.
    final title = MergeSemantics(
      child: Semantics(
        header: true,
        child: RawOpener(
          isOpen: _picks,
          child: Builder(
            builder: (button) => Fluent2Button(
              appearance: Fluent2ButtonAppearance.subtle,
              // In a line of its own it begins where the line below it does.
              style: widget.isNarrow
                  ? const Fluent2Style(
                      padding: WidgetStatePropertyAll(EdgeInsets.zero),
                    )
                  : null,
              icon: const Icon(Fluent2Icons.chevronDown16, size: 16),
              iconPosition: Fluent2IconPosition.after,
              onPressed: () => unawaited(_pickDay(button)),
              child: Text(
                header.title,
                style: isPhone ? t.subtitle1 : t.subtitle2,
              ),
            ),
          ),
        ),
      ),
    );
    final today = Fluent2Button(
      // It stays where it is while today is in sight, so that the focus does
      // too.
      onPressed: widget.controller.showToday,
      child: Text(words.currentDateLabel),
    );
    final turns = [
      Fluent2IconButton(
        const Icon(Fluent2Icons.chevronLeft),
        semanticLabel: isMonth
            ? words.previousMonthTooltip
            : words.previousPageTooltip,
        onPressed: header.previous,
      ),
      Fluent2IconButton(
        const Icon(Fluent2Icons.chevronRight),
        semanticLabel: isMonth ? words.nextMonthTooltip : words.nextPageTooltip,
        onPressed: header.next,
      ),
    ];
    final choice = widget.views.length < 2
        ? null
        : RawOpener(
            isOpen: _chooses,
            child: Builder(
              builder: (button) => Fluent2MenuButton(
                icon: widget.isNarrow
                    ? null
                    : const Icon(Fluent2Icons.calendarLtr),
                semanticLabel:
                    '${words.scheduleViewLabel}, '
                    '${widget.view.labelOf(context)}',
                onPressed: () => unawaited(_chooseView(button)),
                child: Text(widget.view.labelOf(context)),
              ),
            ),
          );
    final name = Row(
      children: [
        Flexible(child: title),
        if (header.isLoading) ...[
          const SizedBox(width: Fluent2Spacing.s),
          const Fluent2Spinner(size: Fluent2SpinnerSize.extraTiny),
        ],
      ],
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: Fluent2Spacing.s),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Fluent2Spacing.xs,
        children: [
          if (widget.isNarrow) ...[
            name,
            // With large text the views go below.
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: Fluent2Spacing.s,
              runSpacing: Fluent2Spacing.s,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    today,
                    const SizedBox(width: Fluent2Spacing.xs),
                    ...turns,
                  ],
                ),
                ?choice,
              ],
            ),
          ] else
            Row(
              children: [
                today,
                const SizedBox(width: Fluent2Spacing.xs),
                ...turns,
                const SizedBox(width: Fluent2Spacing.xs),
                Expanded(child: name),
                ?choice,
              ],
            ),
          if (header.error != null)
            Fluent2MessageBar(
              intent: Fluent2MessageIntent.error,
              body: Text(words.searchFailedMessage),
              actions: [
                Fluent2Button(
                  onPressed: header.retry,
                  child: Text(words.retryButtonLabel),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

// Over the hours of a day: its number and its weekday, or a person's name.
// Today has a thick line over it, and on a phone a disc.
class _DayHead extends StatelessWidget {
  const _DayHead(this.day, this.paper);

  final RawScheduleDayDetails day;
  final _Paper paper;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    final number = day.numberLabel;
    final isWeekday = day.resource == null;
    final isToday = day.isToday && isWeekday;
    final label = LayoutBuilder(
      builder: (context, box) => Text(
        // The whole weekday, as in Outlook, where a day is wide.
        isWeekday && box.maxWidth >= MediaQuery.textScalerOf(context).scale(84)
            ? RawWidgetsLocalizations.of(context)
                  .formatWeekday(day.date.weekday)
            : day.label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: isWeekday
            ? t.caption1.c(isToday ? paper.accentInk : paper.quiet)
            : t.body1Strong.c(paper.ink),
      ),
    );
    if (fluent2OnMobile(t)) {
      return _stated(
        day.states,
        color: paper.under(day.states),
        radius: t.radiusMedium,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            vertical: Fluent2Spacing.xs,
            horizontal: Fluent2Spacing.xs,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              label,
              if (number != null)
                _Number(number, paper, isFilled: isToday, isStrong: true),
            ],
          ),
        ),
      );
    }
    return DecoratedBox(
      decoration: BoxDecoration(
        border: BorderDirectional(
          start: BorderSide(color: paper.line),
          top: BorderSide(
            color: isToday ? paper.accent : paper.line,
            width: isToday ? 3 : 1,
          ),
        ),
      ),
      child: _stated(
        day.states,
        color: paper.under(day.states),
        radius: 0,
        child: Padding(
          padding: EdgeInsetsDirectional.only(
            start: Fluent2Spacing.s,
            end: Fluent2Spacing.xs,
            top: isToday ? Fluent2Spacing.xs : Fluent2Spacing.sNudge,
            bottom: Fluent2Spacing.xs,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (number != null)
                Text(
                  number,
                  style: (isToday ? t.subtitle1 : t.subtitle1.regular)
                      .c(isToday ? paper.accentInk : paper.ink)
                      .figuresIn(t),
                ),
              label,
            ],
          ),
        ),
      ),
    );
  }
}

// The number of a day in a disc, as in a phone's calendar.
class _Number extends StatelessWidget {
  const _Number(
    this.number,
    this.paper, {
    this.isFilled = false,
    this.isStrong = false,
    this.color,
  });

  final String number;
  final _Paper paper;
  final bool isFilled, isStrong;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    final side = fluent2GrownHeight(context, 30);
    return SizedBox.square(
      dimension: side,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: isFilled ? paper.accent : null,
          shape: BoxShape.circle,
        ),
        child: Center(
          child: Text(
            number,
            maxLines: 1,
            softWrap: false,
            style: (isStrong || isFilled ? t.body1Strong : t.body1)
                .c(isFilled ? paper.onAccent : color ?? paper.ink)
                .figuresIn(t),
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
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    return LayoutBuilder(
      builder: (context, box) {
        // In a narrow month each day stands by itself, with its events as dots.
        final isNarrow =
            box.maxWidth <
            MediaQuery.textScalerOf(context).scale(1) *
                const RawScheduleSizes().monthDay;
        final ink = day.isToday
            ? paper.accentInk
            : day.isInMonth
            ? paper.ink
            : paper.faint;
        if (isNarrow) {
          return _stated(
            day.states,
            color: paper.under(day.states),
            radius: t.radiusMedium,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _Number(
                  day.numberLabel!,
                  paper,
                  isFilled: day.isChosen,
                  isStrong: day.isToday,
                  color: ink,
                ),
                const SizedBox(height: Fluent2Spacing.xxs),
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
        return DecoratedBox(
          decoration: BoxDecoration(
            color: day.isInMonth ? paper.work : paper.rest,
            border: BorderDirectional(
              start: BorderSide(color: paper.line),
              top: BorderSide(
                color: day.isToday ? paper.accent : paper.line,
                width: day.isToday ? 3 : 1,
              ),
            ),
          ),
          child: _stated(
            day.states,
            color: paper.under(day.states),
            radius: 0,
            child: Align(
              alignment: AlignmentDirectional.topStart,
              child: Padding(
                padding: const EdgeInsetsDirectional.only(
                  start: Fluent2Spacing.s,
                  top: Fluent2Spacing.xs,
                ),
                child: Text(
                  day.numberLabel!,
                  style: (day.isToday ? t.body1Strong : t.body1)
                      .c(ink)
                      .figuresIn(t),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// How wide the times of a list are in a room of [width], where they stand under
/// each other. Null where it is too narrow: a time is below its name there, and
/// both begin at the edge of the page.
double? _timesIn(BuildContext context, double width) {
  final times = MediaQuery.textScalerOf(context).scale(152);
  return width > 3 * times ? times : null;
}

// A month of a year, with how many events it has.
class _YearMonth extends StatelessWidget {
  const _YearMonth(this.month, this.paper);

  final RawScheduleMonthDetails month;
  final _Paper paper;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: paper.work,
        border: BorderDirectional(
          start: BorderSide(color: paper.line),
          top: BorderSide(
            color: month.isCurrent ? paper.accent : paper.line,
            width: month.isCurrent ? 3 : 1,
          ),
        ),
      ),
      child: _stated(
        month.states,
        color:
            paper.under(month.states) ??
            (month.isChosen ? t.tone(Fluent2Tone.brand).tint : null),
        radius: 0,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: Fluent2Spacing.s,
            vertical: Fluent2Spacing.xs,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                month.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: (month.isCurrent ? t.body1Strong : t.body1).c(
                  month.isCurrent ? paper.accentInk : paper.ink,
                ),
              ),
              if (month.eventCount > 0)
                Flexible(
                  child: Text(
                    RawWidgetsLocalizations.of(context)
                        .eventCountLabel(month.eventCount),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: t.caption1.c(paper.quiet),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ListHead extends StatelessWidget {
  const _ListHead(this.day, this.paper);

  final RawScheduleDayDetails day;
  final _Paper paper;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    final words = RawWidgetsLocalizations.of(context);
    final isPhone = fluent2OnMobile(t);
    final name = Text.rich(
      TextSpan(
        children: [
          if (day.isToday) TextSpan(text: '${words.currentDateLabel}  '),
          TextSpan(
            text: day.label,
            style: day.isToday && !isPhone ? t.body1.c(paper.accentInk) : null,
          ),
        ],
      ),
      style: (isPhone ? t.caption1Strong : t.body1Strong).c(
        day.isToday ? paper.accentInk : paper.ink,
      ),
    );
    return LayoutBuilder(
      builder: (context, box) {
        final side = _timesIn(context, box.maxWidth) == null
            ? 0.0
            : Fluent2Spacing.s;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.only(
                top: Fluent2Spacing.m,
                bottom: Fluent2Spacing.xxs,
              ),
              child: DecoratedBox(
                // In a window a line parts the days.
                decoration: BoxDecoration(
                  border: isPhone
                      ? null
                      : Border(
                          bottom: BorderSide(
                            color: day.isToday ? paper.accent : paper.line,
                          ),
                        ),
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: side,
                    vertical: Fluent2Spacing.sNudge,
                  ),
                  child: name,
                ),
              ),
            ),
            if (day.eventCount == 0)
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: side,
                  vertical: Fluent2Spacing.s,
                ),
                child: Text(
                  words.eventCountLabel(0),
                  style: t.body1.c(paper.quiet),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _More extends StatelessWidget {
  const _More(this.more, this.paper);

  final RawScheduleMoreDetails more;
  final _Paper paper;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    final isBlock = more.form == RawScheduleEventForm.block;
    final under = paper.under(more.states);
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 2, end: 2, bottom: 2),
      child: _stated(
        more.states,
        color: isBlock
            ? Color.alphaBlend(
                under ?? paper.rest.withValues(alpha: 0),
                paper.page,
              )
            : under,
        radius: t.radiusMedium,
        child: DecoratedBox(
          // An outline, quieter than the events beside it.
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(t.radiusMedium),
            border: isBlock ? Border.all(color: paper.line) : null,
          ),
          child: Align(
            alignment: isBlock
                ? Alignment.center
                : AlignmentDirectional.centerStart,
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: isBlock ? Fluent2Spacing.xxs : Fluent2Spacing.s,
              ),
              child: LayoutBuilder(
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
                    style: t.caption1Strong.c(paper.quiet),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// The line of now, with a dot at its start.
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
          top: 3,
          bottom: 3,
          child: ColoredBox(color: paper.accent),
        ),
        PositionedDirectional(
          start: -4,
          child: SizedBox.square(
            dimension: 8,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: paper.accent,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

// The lines of the hours, with fainter ones at the half hours, those of the
// days, and the hours in which nobody works.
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
    final work = Paint()..color = paper.work;
    final rest = Paint()..color = paper.rest;
    Rect hours(double top, double bottom) =>
        Rect.fromLTRB(0, top, size.width, bottom);
    var end = 0.0;
    for (final (:top, :bottom) in background.rest) {
      if (top > end) canvas.drawRect(hours(end, top), work);
      canvas.drawRect(hours(top, bottom), rest);
      end = bottom;
    }
    if (end < size.height) canvas.drawRect(hours(end, size.height), work);
    if (background.leftOut case (:final top, :final bottom)?) {
      canvas.drawRect(hours(top, bottom), rest);
    }
    final pen = Paint()
      ..color = paper.line
      ..strokeWidth = 1;
    final faint = Paint()
      ..color = paper.faintLine
      ..strokeWidth = 1;
    for (var hour = 0; hour < 24; hour++) {
      final y = hour * background.hourHeight + 0.5;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), pen);
      final half = (y + background.hourHeight / 2).floorToDouble() + 0.5;
      for (var x = 2.0; x < size.width; x += 4) {
        canvas.drawLine(Offset(x, half), Offset(x + 2, half), faint);
      }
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
