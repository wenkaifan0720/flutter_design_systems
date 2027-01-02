/// An app's events by days and hours, as in a calendar app.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../color.dart';
import '../component_themes.dart';
import '../elevation.dart';
import '../glyphs.dart';
import '../icons.dart';
import '../parts/focus_ring.dart';
import '../shape.dart';
import '../spacing.dart';
import '../states.dart' show ExpressiveFocusRing;
import '../theme.dart';
import 'buttons.dart';
import 'feedback.dart';
import 'icon_buttons.dart';
import 'loading.dart';
import 'menus.dart';
import 'pickers.dart';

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
/// For a finger the hours are tiles, as in an Android app. For a mouse they have
/// lines, as on the web.
///
/// ```dart
/// SizedBox(height: 600, child: ExpressiveSchedule<DateTime>(events: [DateTime(2027, 1, 5, 9)], slotOf: (start) => RawScheduleSlot(start, start.add(const Duration(hours: 1))), labelOf: (start) => 'Review', onEventPressed: (start) {}))
/// ```
class ExpressiveSchedule<T extends Object> extends StatefulWidget {
  /// A schedule of [events].
  const ExpressiveSchedule({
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

  /// Draws an event; null for an [ExpressiveScheduleEvent]. Return one with a
  /// tone or a colour to tell kinds of events apart.
  final RawScheduleEventBuilder<T>? eventBuilder;

  /// The selected event, such as the one whose details are open beside the
  /// schedule; null for none. It is raised, with an outline. Set it in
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
  /// events. While the future that it returns isn't done, a loading indicator is
  /// beside the title. When it ends with an error, a message there can try
  /// again.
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
  /// off. The others are darker.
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
  State<ExpressiveSchedule<T>> createState() => _ExpressiveScheduleState<T>();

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

class _ExpressiveScheduleState<T extends Object>
    extends State<ExpressiveSchedule<T>> {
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

  void _list(BuildContext button, List<RawScheduleEventDetails<T>> events) =>
      unawaited(
        showExpressiveMenu(
          button,
          label: RawWidgetsLocalizations.of(context)
              .moreCountLabel(events.length),
          entries: [
            for (final event in events)
              ExpressiveMenuItem(
                Text(event.label),
                supportingText: Text(event.timeLabel),
                onPressed: switch (widget.onEventPressed) {
                  null => null,
                  final press => () => press(event.data),
                },
              ),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    final paper = _Paper.of(context);
    final targets = RawTapTargets.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final isNarrow =
            RawWindowSizeClass.fromWidth(constraints.maxWidth) ==
            RawWindowSizeClass.compact;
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
          onMorePressed: _list,
          onDaysChanged: widget.onDaysChanged,
          workingHours: widget.workingHours,
          zone: widget.zone,
          zonesBeside: widget.zonesBeside,
          firstWeekday: widget.firstWeekday,
          sizes: RawScheduleSizes(
            hour: paper.hasTiles ? 56 : 48,
            target: paper.hasTiles ? targets.sizeOn().height : 0,
            monthHead: 32,
            listHead: _listHead(isNarrow: isNarrow),
            listGap: paper.hasTiles
                ? ExpressiveSpacing.s16
                : ExpressiveSpacing.s8,
          ),
          hourStyle: t.type.labelSmall.copyWith(
            color: paper.quiet,
            fontFeatures: _figures,
          ),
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
          listHeadBuilder: (context, day) =>
              _ListHead(day, paper, width: _listHead(isNarrow: isNarrow)),
          listMonthBuilder: (context, month) =>
              _ListMonth(month, paper, start: _listHead(isNarrow: isNarrow)),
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
              (context, event) => ExpressiveScheduleEvent(event),
        );
      },
    );
  }
}

// How wide the day is beside its events in a list: a weekday over a number, or
// in a window both beside each other.
double _listHead({required bool isNarrow}) => isNarrow ? 56 : 112;

bool _isLarge(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(1) > 1.3;

const _figures = [FontFeature.tabularFigures()];

// The colours of a schedule, and how its hours are drawn.
@immutable
class _Paper {
  const _Paper({
    required this.hasTiles,
    required this.page,
    required this.work,
    required this.rest,
    required this.line,
    required this.ink,
    required this.quiet,
    required this.corner,
  });

  factory _Paper.of(BuildContext context) {
    final t = context.expressiveTheme;
    final c = t.colors;
    final hasTiles = RawTapTargets.of(context).inputOn() == RawInput.touch;
    return _Paper(
      hasTiles: hasTiles,
      page: c.surface,
      work: hasTiles ? c.surfaceContainer : c.surface,
      rest: hasTiles ? c.surfaceContainerLow : c.surfaceContainerLow,
      line: c.outlineVariant,
      ink: c.onSurface,
      quiet: c.onSurfaceVariant,
      corner: t.shapes.extraSmall,
    );
  }

  // Whether each hour is a tile, as in an Android app. Otherwise there are
  // lines, as on the web.
  final bool hasTiles;

  // The hours in which one works, and the others.
  final Color work, rest;
  final Color page, line, ink, quiet;
  final ExpressiveCornerBorder corner;

  @override
  bool operator ==(Object other) =>
      other is _Paper &&
      other.hasTiles == hasTiles &&
      other.page == page &&
      other.work == work &&
      other.rest == rest &&
      other.line == line &&
      other.ink == ink &&
      other.quiet == quiet &&
      other.corner == corner;

  @override
  int get hashCode =>
      Object.hash(hasTiles, page, work, rest, line, ink, quiet, corner);
}

// The space between two tiles, half of it on each side.
const double _gap = 2;

// [child] on [color] with what a pointer adds, and the ring of the focus inside
// it.
class _Lit extends StatelessWidget {
  const _Lit(
    this.states, {
    required this.shape,
    required this.child,
    this.color,
    this.ink,
  });

  final Set<WidgetState> states;
  final ExpressiveCornerBorder shape;
  final Color? color, ink;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    final layer = t.stateLayers.layerOf(ink ?? t.colors.onSurface, {
      if (states.contains(WidgetState.pressed))
        WidgetState.pressed
      else if (states.contains(WidgetState.hovered))
        WidgetState.hovered,
    });
    final color = this.color;
    return _ringed(
      context,
      states,
      shape: shape,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: layer == null
              ? color
              : color == null
              ? layer
              : Color.alphaBlend(layer, color),
          shape: shape,
        ),
        child: child,
      ),
    );
  }
}

Widget _ringed(
  BuildContext context,
  Set<WidgetState> states, {
  required ExpressiveCornerBorder shape,
  required Widget child,
}) {
  final c = context.expressiveTheme.colors;
  return CustomPaint(
    foregroundPainter: !states.contains(WidgetState.focused)
        ? null
        : _RingPainter(
            shape: shape,
            color: c.secondary,
            halo: c.surface,
            direction: Directionality.of(context),
          ),
    child: child,
  );
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.shape,
    required this.color,
    required this.halo,
    required this.direction,
  });

  final ExpressiveCornerBorder shape;
  final Color color, halo;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) => expressivePaintFocusRing(
    canvas,
    Offset.zero & size,
    shape,
    color: color,
    halo: halo,
    thickness: ExpressiveFocusRing.thickness,
    offset: ExpressiveFocusRing.offset,
    textDirection: direction,
    inward: true,
  );

  @override
  bool shouldRepaint(_RingPainter old) =>
      shape != old.shape ||
      color != old.color ||
      halo != old.halo ||
      direction != old.direction;
}

/// An event of an [ExpressiveSchedule]: a tile at its hours, a line over a day, a
/// row of a list, or a dot in a narrow month.
///
/// One that is over is paler.
///
/// ```dart
/// ExpressiveSchedule(events: bookings, slotOf: slotOf, labelOf: labelOf, eventBuilder: (context, event) => ExpressiveScheduleEvent(event, tone: ExpressiveTone.success))
/// ```
class ExpressiveScheduleEvent extends StatelessWidget {
  /// Draws [event].
  const ExpressiveScheduleEvent(
    this.event, {
    super.key,
    this.tone = ExpressiveTone.primary,
    this.color,
    this.isTentative = false,
  });

  /// What the schedule gives its `eventBuilder`.
  final RawScheduleEventDetails<Object?> event;

  /// What it means, which gives it its colour.
  final ExpressiveTone tone;

  /// A colour of your own, such as that of a calendar, or the theme's
  /// [ExpressiveColorScheme.tertiary]; null for the colours of [tone]. The text on
  /// it is black or white.
  final Color? color;

  /// Whether it isn't certain yet, such as an invitation without an answer: it is
  /// an outline.
  final bool isTentative;

  // The full colour with the text on it, and the paler one of an event that is
  // over.
  ({Color full, Color on, Color pale, Color onPale}) _tones(
    ExpressiveThemeData t,
  ) {
    final c = t.colors;
    if (color case final color?) {
      return (
        full: color,
        on: RawPalette.mostReadable(
          const [Color(0xFFFFFFFF), Color(0xFF000000)],
          on: [color],
        ),
        pale: Color.alphaBlend(color.withValues(alpha: .24), c.surface),
        onPale: c.onSurface,
      );
    }
    return switch (tone) {
      ExpressiveTone.neutral => (
        full: c.onSurfaceVariant,
        on: c.surface,
        pale: c.surfaceContainerHighest,
        onPale: c.onSurfaceVariant,
      ),
      ExpressiveTone.primary => (
        full: c.primary,
        on: c.onPrimary,
        pale: c.primaryContainer,
        onPale: c.onPrimaryContainer,
      ),
      ExpressiveTone.error => (
        full: c.error,
        on: c.onError,
        pale: c.errorContainer,
        onPale: c.onErrorContainer,
      ),
      ExpressiveTone.success => (
        full: t.status.success.color,
        on: t.status.success.onColor,
        pale: t.status.success.container,
        onPale: t.status.success.onContainer,
      ),
      ExpressiveTone.warning => (
        full: t.status.warning.color,
        on: t.status.warning.onColor,
        pale: t.status.warning.container,
        onPale: t.status.warning.onContainer,
      ),
    };
  }

  bool get _isSelected => event.states.contains(WidgetState.selected);

  // What is in the hand, and what is selected, is raised and never pale.
  bool get _isRaised => event.isPreview || _isSelected;

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    final paper = _Paper.of(context);
    final tones = _tones(t);
    final isPale = event.isPast && !_isRaised;
    final mark = tones.full;
    final ink = _Ink(
      fill: isTentative
          ? (event.form == RawScheduleEventForm.block ? paper.work : paper.page)
          : isPale
          ? tones.pale
          : tones.full,
      text: isTentative
          ? (isPale ? paper.quiet : paper.ink)
          : isPale
          ? tones.onPale
          : tones.on,
      mark: isPale && !isTentative ? Color.lerp(mark, paper.page, .5)! : mark,
      side: isTentative ? mark : null,
    );
    final drawn = switch (event.form) {
      RawScheduleEventForm.mark => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 1),
        child: _Dot(ink.mark, size: 6, isHollow: isTentative),
      ),
      RawScheduleEventForm.row => _row(context, t, paper, ink),
      RawScheduleEventForm.line => _line(context, t, paper, ink),
      RawScheduleEventForm.block => _block(context, t, ink),
    };
    if (event.states.contains(WidgetState.dragged)) {
      return Opacity(opacity: .38, child: drawn);
    }
    if (event.handles.isEmpty) return drawn;
    return Stack(
      fit: StackFit.expand,
      clipBehavior: Clip.none,
      children: [
        drawn,
        for (final edge in event.handles) _handle(paper, edge, mark),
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
            bottom: 0,
            child: Center(child: dot),
          )
        // At opposite corners, so that both are seen on a short event.
        : PositionedDirectional(
            start: isStart ? null : 12,
            end: isStart ? 14 : null,
            top: isStart ? _gap / 2 - size / 2 : null,
            bottom: isStart ? null : _gap / 2 - size / 2,
            child: dot,
          );
  }

  // The tile. It is cut off on the side where the event goes on, and rounder
  // while it is pressed or selected.
  Widget _tile(
    BuildContext context,
    ExpressiveThemeData t,
    _Ink ink, {
    required ExpressiveCornerBorder shape,
    required Widget child,
  }) {
    final isPressed = event.states.contains(WidgetState.pressed);
    var outline = isPressed || _isRaised ? t.shapes.medium : shape;
    if (event.form == RawScheduleEventForm.block) {
      if (event.startsBefore) outline = outline.bottom();
      if (event.endsAfter) outline = outline.top();
    } else {
      if (event.startsBefore) outline = outline.end();
      if (event.endsAfter) outline = outline.start();
    }
    final layer = t.stateLayers.layerOf(ink.text, {
      if (isPressed)
        WidgetState.pressed
      else if (event.states.contains(WidgetState.hovered))
        WidgetState.hovered,
    });
    Widget tile = AnimatedContainer(
      duration: RawMotionScope.of(context) == RawMotionMode.off
          ? Duration.zero
          : const Duration(milliseconds: 150),
      curve: Curves.easeOutCubic,
      decoration: ShapeDecoration(
        color: layer == null ? ink.fill : Color.alphaBlend(layer, ink.fill),
        shape: outline.copyWith(
          side: _isSelected
              ? BorderSide(color: t.colors.onSurface, width: 2)
              : ink.side == null
              ? BorderSide.none
              : BorderSide(color: ink.side!, width: 1.5),
        ),
      ),
      child: child,
    );
    if (_isRaised) {
      tile = CustomPaint(
        painter: _ShadowPainter(
          outline,
          t.elevation,
          Directionality.of(context),
        ),
        child: tile,
      );
    }
    return _ringed(context, event.states, shape: outline, child: tile);
  }

  Widget _text(ExpressiveThemeData t, _Ink ink) => RawScheduleEventText(
    event,
    style: t.type.labelMedium.copyWith(color: ink.text),
    timeStyle: t.type.bodySmall.copyWith(
      color: ink.text,
      fontFeatures: _figures,
    ),
  );

  Widget _block(BuildContext context, ExpressiveThemeData t, _Ink ink) =>
      Padding(
        // A gap to the next event, and to the hours before and after it.
        padding: EdgeInsetsDirectional.only(
          end: _gap,
          top: event.startsBefore ? 0 : _gap / 2,
          bottom: event.endsAfter ? 0 : _gap / 2,
        ),
        child: _tile(
          context,
          t,
          ink,
          shape: t.shapes.small,
          child: Padding(
            padding: const EdgeInsetsDirectional.only(
              start: ExpressiveSpacing.s8,
              end: ExpressiveSpacing.s4,
            ),
            child: SizedBox.expand(child: _text(t, ink)),
          ),
        ),
      );

  Widget _line(
    BuildContext context,
    ExpressiveThemeData t,
    _Paper paper,
    _Ink ink,
  ) {
    final padding = EdgeInsetsDirectional.only(
      start: event.startsBefore ? 0 : (paper.hasTiles ? 0 : _gap),
      end: event.endsAfter ? 0 : _gap,
      top: _gap / 2,
      bottom: _gap / 2,
    );
    // On the web an event at a time of its day has only a dot of its colour, so
    // that whole days stand out.
    if (!paper.hasTiles && !event.isBar && !_isRaised) {
      return Padding(
        padding: padding,
        child: _Lit(
          event.states,
          shape: t.shapes.extraSmall,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: ExpressiveSpacing.s6,
            ),
            child: Row(
              spacing: ExpressiveSpacing.s6,
              children: [
                _Dot(ink.mark, size: 8, isHollow: isTentative),
                Expanded(
                  child: RawScheduleEventText(
                    event,
                    style: t.type.labelMedium.copyWith(
                      color: event.isPast ? paper.quiet : paper.ink,
                    ),
                    timeStyle: t.type.bodySmall.copyWith(
                      color: paper.quiet,
                      fontFeatures: _figures,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }
    return Padding(
      padding: padding,
      child: _tile(
        context,
        t,
        ink,
        shape: t.shapes.extraSmall,
        child: Padding(
          padding: const EdgeInsetsDirectional.only(
            start: ExpressiveSpacing.s6,
            end: ExpressiveSpacing.s4,
          ),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: _text(t, ink),
          ),
        ),
      ),
    );
  }

  Widget _row(
    BuildContext context,
    ExpressiveThemeData t,
    _Paper paper,
    _Ink ink,
  ) => LayoutBuilder(
    builder: (context, box) {
      final times = MediaQuery.textScalerOf(context).scale(152);
      // In a window the times stand under each other.
      if (!paper.hasTiles && box.maxWidth > 3 * times) {
        return _Lit(
          event.states,
          color: _isSelected ? t.colors.secondaryContainer : null,
          ink: _isSelected ? t.colors.onSecondaryContainer : null,
          shape: t.shapes.small,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: _rowHeight),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: ExpressiveSpacing.s12,
                vertical: ExpressiveSpacing.s8,
              ),
              child: Row(
                spacing: ExpressiveSpacing.s12,
                children: [
                  _Dot(ink.mark, size: 10, isHollow: isTentative),
                  SizedBox(
                    width: times,
                    child: Text(
                      event.timeLabel,
                      style: t.type.bodyMedium.copyWith(
                        color: paper.quiet,
                        fontFeatures: _figures,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      event.label,
                      style: t.type.titleSmall.copyWith(
                        color: event.isPast ? paper.quiet : paper.ink,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }
      return Padding(
        padding: const EdgeInsets.only(bottom: ExpressiveSpacing.s4),
        child: _tile(
          context,
          t,
          ink,
          shape: t.shapes.medium,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: _headHeight(context)),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: ExpressiveSpacing.s16,
                vertical: ExpressiveSpacing.s8,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    event.label,
                    style: t.type.titleSmall.copyWith(color: ink.text),
                  ),
                  Text(
                    event.timeLabel,
                    style: t.type.bodySmall.copyWith(
                      color: ink.text,
                      fontFeatures: _figures,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('event', event.label))
      ..add(
        EnumProperty<ExpressiveTone>(
          'tone',
          tone,
          defaultValue: ExpressiveTone.primary,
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
    required this.text,
    required this.mark,
    required this.side,
  });

  final Color fill, text;

  /// On the page, as a dot.
  final Color mark;

  /// The outline of what isn't certain.
  final Color? side;
}

class _Dot extends StatelessWidget {
  const _Dot(this.color, {required this.size, required this.isHollow});

  final Color color;
  final double size;
  final bool isHollow;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: isHollow ? null : color,
        shape: BoxShape.circle,
        border: isHollow
            ? Border.all(color: color, width: size > 6 ? 2 : 1)
            : null,
      ),
    ),
  );
}

// The shadow of a tile that is raised.
class _ShadowPainter extends CustomPainter {
  const _ShadowPainter(this.shape, this.elevation, this.direction);

  final ExpressiveCornerBorder shape;
  final ExpressiveElevation elevation;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) => elevation.paintShapeShadow(
    canvas,
    shape,
    Offset.zero & size,
    ExpressiveElevationLevel.level3.dp,
    textDirection: direction,
  );

  @override
  bool shouldRepaint(_ShadowPainter old) =>
      shape != old.shape || direction != old.direction;
}

// A free time with the focus, or a new event that is drawn there: its time, as
// nobody has named it yet.
class _Free extends StatelessWidget {
  const _Free(this.free, this.paper);

  final RawScheduleFreeDetails free;
  final _Paper paper;

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    if (!free.isDrawn) {
      return Padding(
        padding: const EdgeInsetsDirectional.only(
          end: _gap,
          top: _gap / 2,
          bottom: _gap / 2,
        ),
        child: _Lit(
          free.states,
          shape: t.shapes.extraSmall,
          child: const SizedBox.expand(),
        ),
      );
    }
    final c = t.colors;
    final style = t.type.labelMedium.copyWith(
      color: c.onPrimary,
      fontFeatures: _figures,
    );
    final line =
        MediaQuery.textScalerOf(context).scale(style.fontSize!) * style.height!;
    final room = ((free.height - _gap - line) / 2).clamp(0.0, 4.0);
    return Padding(
      padding: const EdgeInsetsDirectional.only(
        end: _gap,
        top: _gap / 2,
        bottom: _gap / 2,
      ),
      child: CustomPaint(
        painter: _ShadowPainter(
          t.shapes.medium,
          t.elevation,
          Directionality.of(context),
        ),
        child: DecoratedBox(
          decoration: ShapeDecoration(color: c.primary, shape: t.shapes.medium),
          child: Padding(
            padding: EdgeInsetsDirectional.only(
              start: ExpressiveSpacing.s8,
              end: ExpressiveSpacing.s4,
              top: room,
            ),
            child: OverflowBox(
              alignment: AlignmentDirectional.topStart,
              minHeight: 0,
              maxHeight: double.infinity,
              child: Text(
                free.timeLabel,
                style: style,
                maxLines: math.max(1, (free.height - _gap - 2 * room) ~/ line),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// What turns the days and the title, which opens a calendar. The views are in a
// menu, or on a phone beside each other.
class _Header extends StatelessWidget {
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

  // Whether the names of all views have room beside each other in [width].
  bool _fit(BuildContext context, double width) {
    if (views.length > 5) return false;
    final each = (width - 2 * (views.length - 1)) / views.length;
    final style = context.expressiveTheme.type.labelLargeEmphasized;
    return views.every((view) {
      final painter = TextPainter(
        text: TextSpan(text: view.labelOf(context), style: style),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
      )..layout();
      final needed = painter.width + 2 * ExpressiveSpacing.s12 + 1;
      painter.dispose();
      return needed <= each;
    });
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final words = RawWidgetsLocalizations.of(context);
      final isMonth =
          view.kind == RawScheduleViewKind.month && !header.isFolded;
      final name = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: _Title(
              header.title,
              isAtEdge: isNarrow,
              controller: controller,
              firstWeekday: firstWeekday,
            ),
          ),
          if (header.isLoading)
            SizedBox.square(
              dimension: 24,
              child: FittedBox(
                child: ExpressiveLoadingIndicator(
                  semanticLabel: words.loadingLabel,
                ),
              ),
            ),
        ],
      );
      final turns = [
        ExpressiveIconButton(
          const ExpressiveGlyph(RawGlyph.chevronStart),
          semanticLabel: isMonth
              ? words.previousMonthTooltip
              : words.previousPageTooltip,
          onPressed: header.previous,
        ),
        ExpressiveIconButton(
          const ExpressiveGlyph(RawGlyph.chevronEnd),
          semanticLabel: isMonth
              ? words.nextMonthTooltip
              : words.nextPageTooltip,
          onPressed: header.next,
        ),
      ];
      final hasChoice = views.length > 1;
      final isBeside = hasChoice && isNarrow && _fit(context, box.maxWidth);
      final menu = ExpressiveMenu(
        label: words.scheduleViewLabel,
        entries: [
          for (final view in views)
            ExpressiveMenuRadioItem(
              Text(view.labelOf(context)),
              selected: view == this.view,
              onSelected: () => onViewChanged(view),
            ),
        ],
        builder: (context, menu) => ExpressiveOutlinedButton(
          trailingIcon: const ExpressiveGlyph(RawGlyph.dropdown),
          semanticLabel: '${words.scheduleViewLabel}, ${view.labelOf(context)}',
          onPressed: menu.toggle,
          child: Text(view.labelOf(context)),
        ),
      );
      return Padding(
        padding: const EdgeInsets.only(bottom: ExpressiveSpacing.s8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: ExpressiveSpacing.s8,
          children: [
            if (isNarrow) ...[
              // With large text or a long title the buttons go below.
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                runSpacing: ExpressiveSpacing.s4,
                children: [
                  name,
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ...turns,
                      ExpressiveIconButton(
                        const Icon(ExpressiveSymbols.today),
                        semanticLabel: words.currentDateLabel,
                        onPressed: controller.showToday,
                      ),
                    ],
                  ),
                ],
              ),
              if (isBeside)
                ExpressiveSegmentedButton<RawScheduleView>(
                  expand: true,
                  kind: ExpressiveToggleButtonKind.tonal,
                  segments: [
                    for (final view in views)
                      ExpressiveButtonSegment(
                        view,
                        Text(view.labelOf(context)),
                      ),
                  ],
                  value: view,
                  onChanged: onViewChanged,
                )
              else if (hasChoice)
                Align(alignment: AlignmentDirectional.centerStart, child: menu),
            ] else
              Row(
                children: [
                  ExpressiveOutlinedButton(
                    // It stays where it is while today is in sight, so that the
                    // focus does too.
                    onPressed: controller.showToday,
                    child: Text(words.currentDateLabel),
                  ),
                  const SizedBox(width: ExpressiveSpacing.s8),
                  ...turns,
                  const SizedBox(width: ExpressiveSpacing.s4),
                  Expanded(
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: name,
                    ),
                  ),
                  if (hasChoice) menu,
                ],
              ),
            if (header.error != null)
              ExpressiveBanner(
                tone: ExpressiveTone.error,
                style: const ExpressiveComponentThemeData(
                  padding: WidgetStatePropertyAll(
                    // A banner without actions adds 8 under its message.
                    EdgeInsetsDirectional.only(
                      start: ExpressiveSpacing.s16,
                      end: ExpressiveSpacing.s4,
                      top: ExpressiveSpacing.s8,
                    ),
                  ),
                ),
                // One line, with the button below only where it has no room.
                message: RawBesideOrUnder(
                  spacing: ExpressiveSpacing.s8,
                  end: ExpressiveTextButton(
                    style: ExpressiveComponentThemeData(
                      foregroundColor: WidgetStatePropertyAll(
                        context.expressiveTheme.colors.onErrorContainer,
                      ),
                    ),
                    onPressed: header.retry,
                    child: Text(words.retryButtonLabel),
                  ),
                  child: Semantics(
                    liveRegion: true,
                    child: Text(words.searchFailedMessage),
                  ),
                ),
              ),
          ],
        ),
      );
    },
  );
}

// The title, which opens a calendar.
class _Title extends StatefulWidget {
  const _Title(
    this.title, {
    required this.isAtEdge,
    required this.controller,
    required this.firstWeekday,
  });

  final String title;

  // Whether it is the first in its row, where its text begins at the edge and not
  // its button.
  final bool isAtEdge;
  final RawScheduleController controller;
  final int? firstWeekday;

  @override
  State<_Title> createState() => _TitleState();
}

class _TitleState extends State<_Title> {
  bool _isOpen = false;

  Future<void> _pickDay(BuildContext button) async {
    final from = widget.controller.date;
    DateTime? day;
    setState(() => _isOpen = true);
    await showExpressivePickerPopover(
      button,
      label: RawWidgetsLocalizations.of(context).datePickerHelpText,
      builder: (context) => ExpressiveCalendar(
        firstDate: DateTime(from.year - 100),
        lastDate: DateTime(from.year + 100, 12, 31),
        value: from,
        firstDayOfWeek: widget.firstWeekday,
        onChanged: (chosen) {
          day = chosen;
          ExpressivePopover.close(context);
        },
      ),
    );
    if (!mounted) return;
    setState(() => _isOpen = false);
    if (day case final day?) widget.controller.date = day;
  }

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    const inset = ExpressiveSpacing.s12;
    // One heading that is pressed, and not a button in a heading.
    final title = MergeSemantics(
      child: Semantics(
        header: true,
        child: RawOpener(
          isOpen: _isOpen,
          child: Builder(
            builder: (button) => ExpressiveTextButton(
              style: const ExpressiveComponentThemeData(
                padding: WidgetStatePropertyAll(
                  EdgeInsetsDirectional.only(
                    start: inset,
                    end: ExpressiveSpacing.s8,
                  ),
                ),
              ),
              trailingIcon: const ExpressiveGlyph(RawGlyph.dropdown),
              onPressed: () => unawaited(_pickDay(button)),
              child: Text(
                widget.title,
                style: t.type.titleLarge.copyWith(color: t.colors.onSurface),
              ),
            ),
          ),
        ),
      ),
    );
    if (!widget.isAtEdge) return title;
    final isStart = Directionality.of(context) == TextDirection.ltr;
    return Transform.translate(
      offset: Offset(isStart ? -inset : inset, 0),
      child: title,
    );
  }
}

// Over the hours of a day: its weekday and its number, today's in a disc, or a
// person's name.
class _DayHead extends StatelessWidget {
  const _DayHead(this.day, this.paper);

  final RawScheduleDayDetails day;
  final _Paper paper;

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    final number = day.numberLabel;
    final isWeekday = day.resource == null;
    final isToday = day.isToday && isWeekday;
    return LayoutBuilder(
      builder: (context, box) {
        // A day alone has its name where its events begin.
        final isAlone =
            isWeekday &&
            box.maxWidth > MediaQuery.textScalerOf(context).scale(320);
        return Padding(
          padding: const EdgeInsetsDirectional.only(end: _gap),
          child: _Lit(
            day.states,
            shape: t.shapes.medium,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                vertical: ExpressiveSpacing.s4,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: isAlone
                    ? CrossAxisAlignment.start
                    : CrossAxisAlignment.center,
                children: [
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      minWidth: isAlone ? _discSize(context) : 0,
                    ),
                    child: Text(
                      day.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style:
                          (isWeekday ? t.type.labelMedium : t.type.titleSmall)
                              .copyWith(
                                color: isToday
                                    ? t.colors.primary
                                    : isWeekday
                                    ? paper.quiet
                                    : paper.ink,
                              ),
                    ),
                  ),
                  if (number != null)
                    _Number(
                      number,
                      isFilled: isToday,
                      size: _discSize(context),
                      style: t.type.titleLarge,
                      color: paper.ink,
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

// How large the disc of a day is over its hours, and beside its events.
double _discSize(BuildContext context) =>
    math.max(36, MediaQuery.textScalerOf(context).scale(36));

// The number of a day, in a disc when it is today.
class _Number extends StatelessWidget {
  const _Number(
    this.number, {
    required this.isFilled,
    required this.size,
    required this.style,
    required this.color,
  });

  final String number;
  final bool isFilled;
  final double size;
  final TextStyle style;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    return SizedBox.square(
      dimension: size,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: isFilled ? t.colors.primary : null,
          shape: t.shapes.full,
        ),
        child: Center(
          child: Text(
            number,
            maxLines: 1,
            softWrap: false,
            style: style.copyWith(
              color: isFilled ? t.colors.onPrimary : color,
              fontFeatures: _figures,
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
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    return LayoutBuilder(
      builder: (context, box) {
        final scale = MediaQuery.textScalerOf(context).scale(1);
        // In a narrow month each day stands by itself, with its events as dots.
        final isNarrow =
            box.maxWidth < scale * const RawScheduleSizes().monthDay;
        final isChosen = isNarrow && day.isChosen;
        final number = _Number(
          day.numberLabel!,
          isFilled: day.isToday,
          size: math.max(24, 24 * scale),
          style: t.type.labelLarge,
          color: isChosen
              ? t.colors.onSecondaryContainer
              : day.isInMonth
              ? paper.ink
              : paper.quiet,
        );
        final tile = _Lit(
          day.states,
          color: isChosen
              ? t.colors.secondaryContainer
              : !paper.hasTiles
              ? null
              : day.isInMonth
              ? paper.work
              : paper.rest,
          shape: paper.hasTiles || isNarrow
              ? t.shapes.extraSmall
              : t.shapes.none,
          child: isNarrow
              ? Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    number,
                    const SizedBox(height: ExpressiveSpacing.s4),
                    SizedBox(
                      height: 6,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: day.marks,
                      ),
                    ),
                  ],
                )
              : Align(
                  alignment: Alignment.topCenter,
                  child: Padding(
                    padding: const EdgeInsets.only(top: ExpressiveSpacing.s4),
                    child: number,
                  ),
                ),
        );
        if (paper.hasTiles || isNarrow) {
          return Padding(
            padding: const EdgeInsetsDirectional.only(end: _gap, bottom: _gap),
            child: tile,
          );
        }
        return DecoratedBox(
          decoration: BoxDecoration(
            border: BorderDirectional(
              start: BorderSide(color: paper.line),
              top: BorderSide(color: paper.line),
            ),
          ),
          child: tile,
        );
      },
    );
  }
}

// A month of a year, with how many events it has.
class _YearMonth extends StatelessWidget {
  const _YearMonth(this.month, this.paper);

  final RawScheduleMonthDetails month;
  final _Paper paper;

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    return Padding(
      padding: const EdgeInsetsDirectional.only(
        end: 2 * _gap,
        bottom: 2 * _gap,
      ),
      child: _Lit(
        month.states,
        color: month.isChosen
            ? t.colors.secondaryContainer
            : t.colors.surfaceContainer,
        shape: t.shapes.medium,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: ExpressiveSpacing.s12,
            vertical: ExpressiveSpacing.s8,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                month.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style:
                    (month.isCurrent
                            ? t.type.titleSmallEmphasized
                            : t.type.titleSmall)
                        .copyWith(
                          color: month.isCurrent ? t.colors.primary : paper.ink,
                        ),
              ),
              if (month.eventCount > 0)
                Flexible(
                  child: Text(
                    RawWidgetsLocalizations.of(context)
                        .eventCountLabel(month.eventCount),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: t.type.bodySmall.copyWith(color: paper.quiet),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// How high a row of a list is with a mouse, and the day beside the first one.
const double _rowHeight = 40;

// How high a day is beside its events, and the tile of an event there.
double _headHeight(BuildContext context) =>
    _discSize(context) + MediaQuery.textScalerOf(context).scale(16);

// The name of a month over its days in a list.
class _ListMonth extends StatelessWidget {
  const _ListMonth(this.month, this.paper, {required this.start});

  final RawScheduleMonthDetails month;
  final _Paper paper;
  final double start;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsetsDirectional.only(
      start: MediaQuery.textScalerOf(context).scale(start),
      top: ExpressiveSpacing.s8,
      bottom: ExpressiveSpacing.s16,
    ),
    child: Text(
      RawWidgetsLocalizations.of(context).formatMonthYear(month.month),
      style: context.expressiveTheme.type.titleLarge.copyWith(color: paper.ink),
    ),
  );
}

// A day beside its events in a list.
class _ListHead extends StatelessWidget {
  const _ListHead(this.day, this.paper, {required this.width});

  final RawScheduleDayDetails day;
  final _Paper paper;
  final double width;

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    final number = _Number(
      day.numberLabel!,
      isFilled: day.isToday,
      size: _discSize(context),
      style: t.type.titleLarge,
      color: paper.ink,
    );
    final name = Text(
      day.label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: t.type.labelMedium.copyWith(
        color: day.isToday ? t.colors.primary : paper.quiet,
      ),
    );
    final head = width < 100
        ? SizedBox(
            height: _headHeight(context),
            child: Column(children: [name, number]),
          )
        : ConstrainedBox(
            constraints: const BoxConstraints(minHeight: _rowHeight),
            child: Row(
              spacing: ExpressiveSpacing.s8,
              children: [
                number,
                Flexible(child: name),
              ],
            ),
          );
    if (day.eventCount > 0) return head;
    return Row(
      children: [
        SizedBox(
          width: MediaQuery.textScalerOf(context).scale(width),
          child: head,
        ),
        Expanded(
          child: Text(
            RawWidgetsLocalizations.of(context).eventCountLabel(0),
            style: t.type.bodyMedium.copyWith(color: paper.quiet),
          ),
        ),
      ],
    );
  }
}

class _More extends StatelessWidget {
  const _More(this.more, this.paper);

  final RawScheduleMoreDetails more;
  final _Paper paper;

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    final isBlock = more.form == RawScheduleEventForm.block;
    return Padding(
      padding: const EdgeInsetsDirectional.only(
        end: _gap,
        top: _gap / 2,
        bottom: _gap / 2,
      ),
      child: _Lit(
        more.states,
        // Quieter than the events beside it.
        color: isBlock ? t.colors.surfaceContainerHighest : null,
        shape: isBlock ? t.shapes.small : t.shapes.extraSmall,
        child: Align(
          alignment: isBlock
              ? Alignment.center
              : AlignmentDirectional.centerStart,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: isBlock ? ExpressiveSpacing.s2 : ExpressiveSpacing.s6,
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
                  style: t.type.labelMedium.copyWith(color: paper.quiet),
                );
              },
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
  Widget build(BuildContext context) {
    final color = context.expressiveTheme.colors.error;
    return SizedBox(
      height: 12,
      child: Stack(
        alignment: AlignmentDirectional.centerStart,
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(top: 5, bottom: 5, child: ColoredBox(color: color)),
          PositionedDirectional(
            start: -6,
            child: _Dot(color, size: 12, isHollow: false),
          ),
        ],
      ),
    );
  }
}

// The hours of a day as tiles, or with lines between them, and those in which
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
    final work = Paint()..color = paper.work;
    final rest = Paint()..color = paper.rest;
    final hour = background.hourHeight;
    final free = [...background.rest, ?background.leftOut];
    if (paper.hasTiles) {
      final left = isStart ? 0.0 : _gap;
      final tiles = Path();
      for (var i = 0; i < 24; i++) {
        final tile = Rect.fromLTWH(
          left,
          i * hour + _gap / 2,
          math.max(0, size.width - _gap),
          math.max(0, hour - _gap),
        );
        if (paper.corner.style == RawCornerStyle.round) {
          tiles.addRRect(paper.corner.radiiOn(tile).toRRect(tile));
        } else {
          tiles.addPath(paper.corner.getOuterPath(tile), Offset.zero);
        }
      }
      canvas.drawPath(tiles, work);
      for (final (:top, :bottom) in free) {
        canvas
          ..save()
          ..clipRect(Rect.fromLTRB(0, top, size.width, bottom))
          ..drawPath(tiles, rest)
          ..restore();
      }
      return;
    }
    for (final (:top, :bottom) in free) {
      canvas.drawRect(Rect.fromLTRB(0, top, size.width, bottom), rest);
    }
    final pen = Paint()
      ..color = paper.line
      ..strokeWidth = 1;
    for (var i = 0; i < 24; i++) {
      final y = i * hour + 0.5;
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
