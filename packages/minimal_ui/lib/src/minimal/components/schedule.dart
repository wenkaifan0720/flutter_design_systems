/// An app's events by days and hours, as in a calendar app.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../chrome_metrics.dart';
import '../glyphs.dart';
import '../helpers/cap_label.dart';
import '../helpers/controls.dart';
import '../helpers/kit_paint.dart';
import '../helpers/styled.dart';
import '../helpers/tap_band.dart';
import '../helpers/today_mark.dart';
import '../localizations.dart';
import '../theme.dart';
import 'button.dart';
import 'feedback.dart';
import 'icon_button.dart';
import 'menu.dart';
import 'segmented.dart';
import 'tag.dart';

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
/// SizedBox(height: 600, child: MinimalSchedule<DateTime>(events: [DateTime(2027, 1, 5, 9)], slotOf: (start) => RawScheduleSlot(start, start.add(const Duration(hours: 1))), labelOf: (start) => 'Review', onEventPressed: (start) {}))
/// ```
class MinimalSchedule<T extends Object> extends StatefulWidget {
  /// A schedule of [events].
  const MinimalSchedule({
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

  /// Draws an event; null for a [MinimalScheduleEvent]. Return one with a tone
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
  /// the title.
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
  State<MinimalSchedule<T>> createState() => _MinimalScheduleState<T>();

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

class _MinimalScheduleState<T extends Object>
    extends State<MinimalSchedule<T>> {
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

  bool get _isLarge => MediaQuery.textScalerOf(context).scale(1) > 1.3;

  List<RawScheduleView> _views({required bool isNarrow}) =>
      widget.views ??
      [
        const RawScheduleView.day(),
        // At a large text size three days have no room for a word.
        isNarrow
            ? RawScheduleView.days(_isLarge ? 2 : 3)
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

  void _list(BuildContext button, List<RawScheduleEventDetails<T>> events) {
    final box = button.findRenderObject()! as RenderBox;
    final t = context.minimalTheme;
    unawaited(
      showMinimalMenu(
        button,
        anchor: box.localToGlobal(Offset.zero) & box.size,
        semanticLabel: RawWidgetsLocalizations.of(context)
            .moreCountLabel(events.length),
        items: [
          for (final event in events)
            MinimalMenuItem(
              '${event.label}, ${event.timeLabel}',
              labelWidget: Text.rich(
                TextSpan(
                  text: '${event.label}  ',
                  children: [
                    TextSpan(
                      text: event.timeLabel,
                      style: TextStyle(color: t.mutedForeground),
                    ),
                  ],
                ),
              ),
              onPressed: () => widget.onEventPressed?.call(event.data),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final isFinger =
        minimalTapTargetHeight(context) > MinimalChromeMetrics.control;
    return LayoutBuilder(
      builder: (context, constraints) {
        final isNarrow = constraints.maxWidth < MinimalLayout.compact;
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
            hour: isFinger ? 60 : 48,
            target: isFinger ? minimalTapTargetHeight(context) : 0,
            monthHead: 32,
          ),
          hourStyle: t.caption.c(t.mutedForeground),
          headerBuilder: (context, header) => _Header(
            header: header,
            controller: _controller,
            views: views,
            view: view,
            onViewChanged: _choose,
            width: constraints.maxWidth,
          ),
          dayHeadBuilder: (context, day) => _DayHead(day),
          monthDayBuilder: (context, day) => _MonthDay(day),
          yearMonthBuilder: (context, month) => _YearMonth(month),
          listHeadBuilder: (context, day) => _ListHead(day),
          backgroundBuilder: (context, background) => CustomPaint(
            painter: _BackgroundPainter(
              background: background,
              line: minimalLineSide(t.border, t.hairline),
              rest: t.sunken.withValues(alpha: t.sunken.a * 0.6),
              isStart: Directionality.of(context) == TextDirection.ltr,
            ),
          ),
          nowBuilder: (context) => const _Now(),
          freeBuilder: (context, free) => _Free(free),
          moreBuilder: (context, more) => _More(more),
          eventBuilder:
              widget.eventBuilder ??
              (context, event) => MinimalScheduleEvent(event),
        );
      },
    );
  }
}

/// An event of a [MinimalSchedule]: a block at its hours, a line over a day, a
/// row of a list, or a dot in a narrow month.
///
/// ```dart
/// MinimalSchedule(events: bookings, slotOf: slotOf, labelOf: labelOf, eventBuilder: (context, event) => MinimalScheduleEvent(event, tone: MinimalTone.success))
/// ```
class MinimalScheduleEvent extends StatelessWidget {
  /// Draws [event].
  const MinimalScheduleEvent(
    this.event, {
    super.key,
    this.tone = MinimalTone.primary,
    this.color,
  });

  /// What the schedule gives its `eventBuilder`.
  final RawScheduleEventDetails<Object?> event;

  /// What it means, which gives it its colour.
  final MinimalTone tone;

  /// A colour of your own, such as that of a project, for its bar and as a tint
  /// behind its text; null for the colours of [tone].
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final colors = t.tone(tone);
    final bar = color ?? colors.indicator;
    // The grey of a neutral tone is that of the hours outside work.
    final isTinted = color != null || tone == MinimalTone.neutral;
    final tint = isTinted ? _tint(t, color ?? t.foreground) : colors.background;
    final isSelected = event.states.contains(WidgetState.selected);
    final onBar = isSelected
        ? RawPalette.mostReadable([t.background, t.foreground], on: [bar])
        : null;
    final ink = (
      bar: bar,
      fill: isSelected ? bar : tint,
      name: onBar ?? t.foreground,
      time:
          onBar ??
          (isTinted
              ? Color.lerp(tint, t.foreground, 0.75)!
              : colors.foreground),
    );
    final drawn = switch (event.form) {
      RawScheduleEventForm.mark => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 1),
        child: SizedBox.square(
          dimension: 5,
          child: DecoratedBox(
            decoration: BoxDecoration(color: bar, shape: BoxShape.circle),
          ),
        ),
      ),
      RawScheduleEventForm.row => _row(context, t, ink),
      RawScheduleEventForm.line => _line(t, ink),
      RawScheduleEventForm.block => _block(t, ink),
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
        for (final edge in event.handles) _handle(t, edge, bar),
      ],
    );
  }

  // A dot on an edge that a finger can drag, half of it over the edge.
  Widget _handle(MinimalThemeData t, RawDragEdge edge, Color color) {
    const size = 10.0;
    final isStart = edge == RawDragEdge.start;
    final isLine = event.form == RawScheduleEventForm.line;
    final dot = SizedBox.square(
      dimension: size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: t.background,
          shape: BoxShape.circle,
          border: Border.all(color: color, width: 2),
        ),
      ),
    );
    return isLine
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

  // What is in the hand lies over the others.
  List<BoxShadow>? _shadows(MinimalThemeData t) =>
      event.isPreview ? t.shadowMd : null;

  // The shape, cut off on the side where the event goes on.
  OutlinedBorder _shape(MinimalThemeData t, Axis axis) => minimalCell(
    t.shapes.mark,
    index: event.startsBefore ? 1 : 0,
    count: 1 + (event.startsBefore ? 1 : 0) + (event.endsAfter ? 1 : 0),
    axis: axis,
  );

  Widget _text(MinimalThemeData t, _Ink ink) => RawScheduleEventText(
    event,
    style: t.caption.medium.c(ink.name),
    timeStyle: t.caption.c(ink.time),
  );

  Widget _block(MinimalThemeData t, _Ink ink) {
    final shape = _shape(t, Axis.vertical);
    return Padding(
      // A gap to the next event.
      padding: const EdgeInsetsDirectional.only(end: 2, bottom: 2),
      child: DecoratedBox(
        decoration: minimalFrame(shape, fill: ink.fill, shadows: _shadows(t)),
        child: DecoratedBox(
          decoration: minimalStateLayer(
            t,
            shape,
            event.states,
            inside: true,
            backgroundColor: ink.fill,
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              PositionedDirectional(
                start: 3,
                top: 3,
                bottom: 3,
                child: _bar(ink.bar),
              ),
              PositionedDirectional(
                start: 11,
                end: 3,
                top: 0,
                bottom: 0,
                child: _text(t, ink),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _line(MinimalThemeData t, _Ink ink) {
    final isSelected = event.states.contains(WidgetState.selected);
    // One of several days is a bar over them.
    final isFilled = event.isBar || isSelected;
    final shape = _shape(t, Axis.horizontal);
    return Padding(
      padding: EdgeInsetsDirectional.only(
        start: event.startsBefore ? 0 : 2,
        end: event.endsAfter ? 0 : 2,
        bottom: 2,
      ),
      child: DecoratedBox(
        decoration: minimalFrame(
          shape,
          fill: isFilled || event.isPreview ? ink.fill : null,
          shadows: _shadows(t),
        ),
        child: DecoratedBox(
          decoration: minimalStateLayer(
            t,
            shape,
            event.states,
            inside: true,
            backgroundColor: isFilled ? ink.fill : null,
          ),
          child: Padding(
            padding: const EdgeInsetsDirectional.only(start: 3, end: 4),
            child: Row(
              children: [
                if (!event.startsBefore) ...[
                  if (event.isBar)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: SizedBox(
                        height: double.infinity,
                        child: _bar(ink.bar),
                      ),
                    )
                  else
                    SizedBox.square(
                      dimension: 6,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: isSelected ? ink.name : ink.bar,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  const SizedBox(width: 5),
                ],
                Expanded(child: _text(t, ink)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _row(BuildContext context, MinimalThemeData t, _Ink ink) {
    final shape = minimalKitRowShape(t);
    final isSelected = event.states.contains(WidgetState.selected);
    return DecoratedBox(
      decoration: minimalFrame(shape, fill: isSelected ? ink.fill : null),
      child: DecoratedBox(
        decoration: minimalStateLayer(
          t,
          shape,
          event.states,
          inside: true,
          backgroundColor: isSelected ? ink.fill : null,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: math.max(
              MinimalChromeMetrics.row,
              minimalTapTargetHeight(context),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: MinimalSpacing.s8,
              vertical: MinimalSpacing.s4 + MinimalSpacing.s2,
            ),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _bar(isSelected ? ink.name : ink.bar),
                  const SizedBox(width: MinimalSpacing.s12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          event.label,
                          style: t.bodySmall.medium.c(ink.name),
                        ),
                        Text(
                          event.timeLabel,
                          style: t.caption.c(
                            isSelected ? ink.time : t.mutedForeground,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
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
      ..add(StringProperty('event', event.label))
      ..add(
        EnumProperty<MinimalTone>(
          'tone',
          tone,
          defaultValue: MinimalTone.primary,
        ),
      )
      ..add(ColorProperty('color', color, defaultValue: null));
  }
}

// The colours of an event.
typedef _Ink = ({Color bar, Color fill, Color name, Color time});

// The bar at the side of an event, in its colour.
Widget _bar(Color color) => SizedBox(
  width: 3,
  child: DecoratedBox(
    decoration: BoxDecoration(
      color: color,
      borderRadius: const BorderRadius.all(Radius.circular(1.5)),
    ),
  ),
);

// A free time with the focus, or a new event that is drawn there: its time, as
// nobody has named it yet.
class _Free extends StatelessWidget {
  const _Free(this.free);

  final RawScheduleFreeDetails free;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    if (!free.isDrawn) {
      return DecoratedBox(
        decoration: minimalStateLayer(
          t,
          t.shapes.mark,
          free.states,
          inside: true,
        ),
      );
    }
    final colors = t.tone(MinimalTone.primary);
    final style = t.caption.medium.c(t.foreground);
    final line =
        MediaQuery.textScalerOf(context).scale(style.fontSize!) * style.height!;
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 2, bottom: 2),
      child: DecoratedBox(
        decoration: minimalFrame(
          t.shapes.mark,
          fill: colors.background,
          shadows: t.shadowMd,
        ),
        child: Padding(
          padding: const EdgeInsets.all(3),
          child: Stack(
            fit: StackFit.expand,
            children: [
              PositionedDirectional(
                start: 0,
                top: 0,
                bottom: 0,
                child: _bar(colors.indicator),
              ),
              PositionedDirectional(
                start: 8,
                end: 0,
                top: 0,
                bottom: 0,
                child: OverflowBox(
                  alignment: AlignmentDirectional.topStart,
                  minHeight: 0,
                  maxHeight: double.infinity,
                  child: Text(
                    free.timeLabel,
                    style: style,
                    maxLines: math.max(1, (free.height - 8) ~/ line),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Color _tint(MinimalThemeData t, Color color) =>
    Color.alphaBlend(color.withValues(alpha: 0.1), t.background);

// How wide [text] is in one line.
double _widthOf(BuildContext context, String text, TextStyle style) {
  final painter = TextPainter(
    text: TextSpan(
      text: text,
      style: DefaultTextStyle.of(context).style.merge(style),
    ),
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
  )..layout();
  final width = painter.width;
  painter.dispose();
  return width;
}

// The title, what turns the days, and the switch between the views: in one line
// where there is room, else the switch under the others.
class _Header extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final words = MinimalLocalizations.of(context);
    final shared = RawWidgetsLocalizations.of(context);
    final isMonth = view.kind == RawScheduleViewKind.month && !header.isFolded;
    final isNarrow = width < MinimalLayout.compact;
    final isLarge = MediaQuery.textScalerOf(context).scale(1) > 1.3;

    final title = Row(
      children: [
        Flexible(
          child: Semantics(
            header: true,
            child: Text(header.title, style: t.h2.c(t.foreground)),
          ),
        ),
        if (header.isLoading)
          const Padding(
            padding: EdgeInsetsDirectional.only(start: MinimalSpacing.s8),
            child: MinimalCircularProgressIndicator(size: 14),
          ),
      ],
    );
    final turns = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        MinimalButton(
          variant: MinimalButtonVariant.secondary,
          size: MinimalButtonSize.small,
          // It stays where it is while today is in sight, so that the focus
          // does too.
          onPressed: controller.showToday,
          child: Text(shared.currentDateLabel),
        ),
        const SizedBox(width: MinimalSpacing.s4),
        MinimalIconButton(
          const MinimalGlyph(RawGlyph.chevronStart),
          semanticLabel: isMonth ? words.previousMonth : words.previousPage,
          size: MinimalButtonSize.small,
          onPressed: header.previous,
        ),
        SizedBox(width: minimalArrowGap(context)),
        MinimalIconButton(
          const MinimalGlyph(RawGlyph.chevronEnd),
          semanticLabel: isMonth ? words.nextMonth : words.nextPage,
          size: MinimalButtonSize.small,
          onPressed: header.next,
        ),
      ],
    );
    Widget? choice;
    if (views.length > 1) {
      final labels = [for (final view in views) view.labelOf(context)];
      // In a narrow schedule each has the same share of the width.
      final fits =
          views.length <= 4 &&
          !isLarge &&
          (!isNarrow ||
              labels.every(
                (label) =>
                    _widthOf(context, label, t.control) + MinimalSpacing.s16 <=
                    width / views.length,
              ));
      choice = fits && views.contains(view)
          ? MinimalSegmentedButton<RawScheduleView>(
              segments: [
                for (final view in views)
                  MinimalButtonSegment(view, Text(view.labelOf(context))),
              ],
              value: view,
              onChanged: onViewChanged,
              semanticLabel: shared.scheduleViewLabel,
              small: !isNarrow,
              expand: isNarrow,
            )
          : MinimalMenu.button(
              const MinimalGlyph(RawGlyph.calendar),
              text: Text(view.labelOf(context)),
              semanticLabel: shared.scheduleViewLabel,
              small: true,
              items: [
                for (final other in views)
                  MinimalMenuItem(
                    other.labelOf(context),
                    selected: other == view,
                    onPressed: () => onViewChanged(other),
                  ),
              ],
            );
    }
    final failure = header.error == null
        ? null
        : _Failure(onRetry: header.retry);
    return Padding(
      padding: const EdgeInsets.only(bottom: MinimalSpacing.s12),
      child: isLarge && isNarrow
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: MinimalSpacing.s8,
              children: [
                title,
                Wrap(
                  spacing: MinimalSpacing.s8,
                  runSpacing: MinimalSpacing.s8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [turns, ?choice],
                ),
                ?failure,
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: MinimalSpacing.s12,
              children: [
                Row(
                  children: [
                    Expanded(child: title),
                    const SizedBox(width: MinimalSpacing.s12),
                    if (!isNarrow && choice != null) ...[
                      choice,
                      const SizedBox(width: MinimalSpacing.s12),
                    ],
                    turns,
                  ],
                ),
                if (isNarrow && choice != null)
                  choice is MinimalMenu
                      ? Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: choice,
                        )
                      : choice,
                ?failure,
              ],
            ),
    );
  }
}

// The events of the days in sight couldn't be loaded.
class _Failure extends StatelessWidget {
  const _Failure({required this.onRetry});

  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    return Wrap(
      spacing: MinimalSpacing.s12,
      runSpacing: MinimalSpacing.s4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          spacing: MinimalSpacing.s8,
          children: [
            MinimalGlyph(
              RawGlyph.error,
              size: MinimalIconSize.i14,
              color: t.mutedForeground,
            ),
            Flexible(
              child: Semantics(
                liveRegion: true,
                child: Text(
                  RawWidgetsLocalizations.of(context).searchFailedMessage,
                  style: t.bodySmall.c(t.foreground),
                ),
              ),
            ),
          ],
        ),
        MinimalButton(
          onPressed: onRetry,
          variant: MinimalButtonVariant.secondary,
          size: MinimalButtonSize.small,
          child: Text(MinimalLocalizations.of(context).tryAgain),
        ),
      ],
    );
  }
}

// Over the hours of a day: its weekday and its number, or a person's name.
class _DayHead extends StatelessWidget {
  const _DayHead(this.day);

  final RawScheduleDayDetails day;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final number = day.numberLabel;
    final label = Text(
      day.label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: day.resource != null
          ? t.bodySmall.medium.c(t.foreground)
          : t.caption.c(day.isToday ? t.foreground : t.mutedForeground),
    );
    return DecoratedBox(
      decoration: minimalStateLayer(t, t.shapes.mark, day.states, inside: true),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: MinimalSpacing.s2),
        child: number == null
            ? Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: MinimalSpacing.s4,
                ),
                child: Center(heightFactor: 1, child: label),
              )
            : LayoutBuilder(
                builder: (context, box) => Flex(
                  // The number is under the weekday where a day is narrow.
                  direction:
                      box.maxWidth < MediaQuery.textScalerOf(context).scale(48)
                      ? Axis.vertical
                      : Axis.horizontal,
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: MinimalSpacing.s4,
                  children: [
                    label,
                    _DayNumber(number, width: null, isToday: day.isToday),
                  ],
                ),
              ),
      ),
    );
  }
}

// The number of a day, with the calendar's mark under today and round the day
// whose events are listed.
class _DayNumber extends StatelessWidget {
  const _DayNumber(
    this.number, {
    this.width = 26,
    this.isToday = false,
    this.isChosen = false,
    this.isQuiet = false,
  });

  final String number;

  /// Null: as wide as the number.
  final double? width;
  final bool isToday, isChosen, isQuiet;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final ink = isChosen
        ? t.primaryForeground
        : isQuiet
        ? t.textTertiary
        : t.foreground;
    final width = this.width;
    final child = Container(
      width: width == null ? null : minimalGrownHeight(context, width),
      height: minimalGrownHeight(context, 26),
      alignment: Alignment.center,
      decoration: minimalFrame(
        t.shapes.small,
        fill: isChosen ? t.primary : null,
      ),
      child: minimalTodayMark(
        today: isToday,
        color: isChosen ? ink : t.primary,
        figure: minimalCapLabel(
          Text(
            number,
            style: (isToday || isChosen ? t.mono.medium : t.mono).c(ink),
          ),
        ),
      ),
    );
    return width == null ? IntrinsicWidth(child: child) : child;
  }
}

class _MonthDay extends StatelessWidget {
  const _MonthDay(this.day);

  final RawScheduleDayDetails day;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final number = _DayNumber(
      day.numberLabel!,
      isToday: day.isToday,
      isChosen: day.isChosen,
      isQuiet: !day.isInMonth,
    );
    return LayoutBuilder(
      builder: (context, box) {
        // In a narrow month each day stands by itself, with its events as dots.
        final isNarrow =
            box.maxWidth <
            MediaQuery.textScalerOf(context).scale(1) *
                const RawScheduleSizes().monthDay;
        if (isNarrow) {
          return DecoratedBox(
            decoration: minimalStateLayer(
              t,
              t.shapes.small,
              day.states,
              inside: true,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                number,
                const SizedBox(height: 3),
                SizedBox(
                  height: 5,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: day.marks,
                  ),
                ),
              ],
            ),
          );
        }
        final line = minimalLineSide(t.border, t.hairline);
        return DecoratedBox(
          decoration: BoxDecoration(
            border: BorderDirectional(top: line, start: line),
          ),
          child: DecoratedBox(
            decoration: minimalStateLayer(
              t,
              t.shapes.mark,
              day.states,
              inside: true,
            ),
            child: Align(
              alignment: AlignmentDirectional.topStart,
              child: Padding(padding: const EdgeInsets.all(3), child: number),
            ),
          ),
        );
      },
    );
  }
}

// A month of a year, with how many events it has.
class _YearMonth extends StatelessWidget {
  const _YearMonth(this.month);

  final RawScheduleMonthDetails month;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final line = minimalLineSide(t.border, t.hairline);
    return DecoratedBox(
      decoration: BoxDecoration(
        border: BorderDirectional(top: line, start: line),
      ),
      child: DecoratedBox(
        decoration: minimalStateLayer(
          t,
          t.shapes.mark,
          month.states,
          inside: true,
        ),
        child: Padding(
          padding: const EdgeInsets.all(MinimalSpacing.s8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: MinimalSpacing.s4,
            children: [
              DecoratedBox(
                decoration: minimalFrame(
                  t.shapes.small,
                  fill: month.isChosen ? t.primary : null,
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: month.isChosen ? MinimalSpacing.s4 : 0,
                  ),
                  child: Text(
                    month.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: t.body.medium.c(
                      month.isChosen
                          ? t.primaryForeground
                          : month.isCurrent
                          ? t.primaryText
                          : t.foreground,
                    ),
                  ),
                ),
              ),
              if (month.eventCount > 0)
                Flexible(
                  child: Text(
                    RawWidgetsLocalizations.of(context)
                        .eventCountLabel(month.eventCount),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: t.caption.c(t.mutedForeground),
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
  const _ListHead(this.day);

  final RawScheduleDayDetails day;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final words = RawWidgetsLocalizations.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.only(
        start: MinimalSpacing.s8,
        end: MinimalSpacing.s8,
        top: MinimalSpacing.s16,
        bottom: MinimalSpacing.s4,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: MinimalSpacing.s4,
        children: [
          Text.rich(
            TextSpan(
              text: day.label,
              children: [
                if (day.isToday)
                  TextSpan(
                    text: '  ${words.currentDateLabel}',
                    style: TextStyle(color: t.primaryText),
                  ),
              ],
            ),
            style: t.caption.medium.c(t.mutedForeground),
          ),
          if (day.eventCount == 0)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: MinimalSpacing.s4),
              child: Text(
                words.eventCountLabel(0),
                style: t.bodySmall.c(t.textTertiary),
              ),
            ),
        ],
      ),
    );
  }
}

class _More extends StatelessWidget {
  const _More(this.more);

  final RawScheduleMoreDetails more;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final isBlock = more.form == RawScheduleEventForm.block;
    final fill = isBlock ? t.background : null;
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 2, end: 2, bottom: 2),
      child: DecoratedBox(
        // An outline, quieter than the events beside it.
        decoration: minimalFrame(
          t.shapes.mark,
          fill: fill,
          side: isBlock ? BorderSide(color: t.border) : BorderSide.none,
        ),
        child: DecoratedBox(
          decoration: minimalStateLayer(
            t,
            t.shapes.mark,
            more.states,
            inside: true,
            backgroundColor: fill,
          ),
          child: Align(
            alignment: isBlock
                ? Alignment.center
                : AlignmentDirectional.centerStart,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: MinimalSpacing.s4,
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
                    style: t.caption.medium.c(t.mutedForeground),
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
  const _Now();

  @override
  Widget build(BuildContext context) {
    final color = context.minimalTheme.destructive;
    return SizedBox(
      height: 8,
      child: Stack(
        alignment: AlignmentDirectional.centerStart,
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(top: 3, bottom: 3, child: ColoredBox(color: color)),
          PositionedDirectional(
            start: -4,
            child: SizedBox.square(
              dimension: 8,
              child: DecoratedBox(
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// The lines of the hours and of the days, and the hours in which nobody works.
class _BackgroundPainter extends CustomPainter {
  const _BackgroundPainter({
    required this.background,
    required this.line,
    required this.rest,
    required this.isStart,
  });

  final RawScheduleBackgroundDetails background;
  final BorderSide line;
  final Color rest;

  // Whether the day's start is on the left.
  final bool isStart;

  @override
  void paint(Canvas canvas, Size size) {
    final grey = Paint()..color = rest;
    for (final (:top, :bottom) in [...background.rest, ?background.leftOut]) {
      canvas.drawRect(Rect.fromLTRB(0, top, size.width, bottom), grey);
    }
    if (line == BorderSide.none) return;
    final paint = line.toPaint()..strokeWidth = line.width;
    final half = line.width / 2;
    for (var hour = 0; hour < 24; hour++) {
      final y = hour * background.hourHeight + half;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
    final x = isStart ? half : size.width - half;
    canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
  }

  @override
  bool shouldRepaint(_BackgroundPainter old) =>
      !identical(background, old.background) ||
      line != old.line ||
      rest != old.rest ||
      isStart != old.isStart;
}
