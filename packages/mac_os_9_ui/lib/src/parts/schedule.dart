import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/align.dart';
import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/colors.dart';
import '../theme/theme.dart';
import 'bevel_button.dart';
import 'button.dart';
import 'column_head.dart';
import 'common.dart';
import 'icon.dart';
import 'icon_button.dart';
import 'list.dart';
import 'menu.dart';
import 'open_menu.dart';
import 'scroll_behavior.dart';
import 'segmented_control.dart';
import 'select.dart';
import 'tone.dart';
import 'window_scope.dart';
import 'work_mark.dart';

/// The events of an app by days and hours, as in an appointment book: a day, a
/// week, a month, a list, or people beside each other.
///
/// The [events] are of any type and in any order, and there may be years of them.
/// It fills the height it is given, so put it in an [Expanded] or a [SizedBox]. On
/// a phone it has other views than in a window: see [views].
///
/// ```dart
/// MacOs9Schedule<Visit>(
///   events: visits,
///   slotOf: (visit) => RawScheduleSlot(visit.start, visit.end),
///   labelOf: (visit) => visit.name,
///   onEventPressed: open,
/// )
/// ```
///
/// {@category Dates & times}
class MacOs9Schedule<T extends Object> extends StatefulWidget {
  /// A schedule of [events].
  const MacOs9Schedule({
    super.key,
    required this.events,
    required this.slotOf,
    required this.labelOf,
    this.eventBuilder,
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

  /// Draws an event; null for a [MacOs9ScheduleEvent]. Return one with a tone or a
  /// colour to tell kinds of events apart.
  final RawScheduleEventBuilder<T>? eventBuilder;

  /// Called when an event is pressed; null for events that can't be pressed.
  final ValueChanged<T>? onEventPressed;

  /// Called with the time of a new event, drawn over free time with a mouse or
  /// with a finger that rests there; a click is an hour. Ask there what it is. Null
  /// when nothing can be added.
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

  /// Called with the days in sight, first when it is built, to load their events.
  /// While the future that it returns isn't done, an hourglass stands beside the
  /// title.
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

  /// The hours in which one works on a day, or a person does; null for a day off.
  /// The others are darker.
  final RawScheduleHours? Function(DateTime day, Object? resource)?
  workingHours;

  /// The time zone of the hours; null for the device's.
  final RawScheduleZone? zone;

  /// Other time zones, each with its hours beside the first ones.
  final List<RawScheduleZone> zonesBeside;

  /// The first day of a week, from [DateTime.monday] to [DateTime.sunday]; null for
  /// the language's.
  final int? firstWeekday;

  @override
  State<MacOs9Schedule<T>> createState() => _MacOs9ScheduleState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<T>('events', events))
      ..add(ObjectFlagProperty.has('slotOf', slotOf))
      ..add(ObjectFlagProperty.has('labelOf', labelOf))
      ..add(ObjectFlagProperty.has('eventBuilder', eventBuilder))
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

// The page of an appointment book.
extension on MacOs9Colors {
  // The hours in which one works, and the others.
  Color get paper => isDark ? list : field;
  Color get rest => isDark ? shades[7] : shades[13];

  // Between the days and the hours, and in the middle of an hour.
  Color get line => shades[isDark ? 11 : 10];
  Color get hourLine => shades[isDark ? 10 : 11];
  Color get halfLine => shades[isDark ? 9 : 13];
}

TextStyle _wordsOf(BuildContext context) =>
    MacOs9Theme.of(context).textTheme.caption;

class _MacOs9ScheduleState<T extends Object> extends State<MacOs9Schedule<T>> {
  final GlobalKey _stack = GlobalKey();

  RawScheduleController? _own;
  RawScheduleController get _controller =>
      widget.controller ?? (_own ??= RawScheduleController());

  // The view chosen here, while the app leaves the choice to the schedule.
  RawScheduleView? _chosen;

  // What has no room, listed in a menu below its "3 more".
  (Rect, List<RawScheduleEventDetails<T>>)? _more;

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  List<RawScheduleView> _views({
    required bool isNarrow,
    required bool isLarge,
  }) =>
      widget.views ??
      [
        const RawScheduleView.day(),
        // At a large text size three days have no room for a word.
        isNarrow
            ? RawScheduleView.days(isLarge ? 2 : 3)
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
    final all = _stack.currentContext!.findRenderObject()! as RenderBox;
    setState(
      () => _more = (
        box.localToGlobal(Offset.zero, ancestor: all) & box.size,
        events,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = MacOs9Theme.of(context).colors;
    final grid = MacOs9Grid.of(context);
    final touched = MacOs9Theme.isTouched(context);
    final words = _wordsOf(context);
    final line = macOs9LineOf(context, words);
    final isLarge = macOs9TimesOf(context, words) > 1;
    final shared = RawWidgetsLocalizations.of(context);
    return MacOs9Paint(
      painter: (canvas) => macOs9ListFrame(canvas, c, ground: c.frame),
      child: macOs9Padding(
        context,
        LayoutBuilder(
          builder: (context, constraints) {
            final isNarrow = constraints.maxWidth < grid.size(560);
            final views = _views(isNarrow: isNarrow, isLarge: isLarge);
            final view = _view(views);
            // What a day of a month opens.
            final day =
                views
                    .where((v) => v == const RawScheduleView.day())
                    .firstOrNull ??
                views
                    .where((v) => v.kind == RawScheduleViewKind.resources)
                    .firstOrNull;
            final isList =
                view.kind == RawScheduleViewKind.month ||
                view.kind == RawScheduleViewKind.agenda;
            return Stack(
              key: _stack,
              fit: StackFit.passthrough,
              children: [
                // Rows that end above the foot go on as an empty list.
                if (isList) Positioned.fill(child: ColoredBox(color: c.list)),
                RawSchedule<T>(
                  controller: _controller,
                  view: view,
                  events: widget.events,
                  slotOf: widget.slotOf,
                  labelOf: widget.labelOf,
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
                  onMorePressed: _list,
                  onDaysChanged: widget.onDaysChanged,
                  workingHours: widget.workingHours,
                  zone: widget.zone,
                  zonesBeside: widget.zonesBeside,
                  firstWeekday: widget.firstWeekday,
                  // The letters are larger in the theme, not by a scale.
                  sizes: RawScheduleSizes(
                    hour: grid.size(
                      touched ? math.max(60, 3 * line + 8) : 3 * line + 5,
                    ),
                    event: grid.size(line + (touched ? 8 : 5)),
                    target: touched
                        ? RawTapTargets.of(context).sizeOn().height
                        : 0,
                    eventWidth: grid.size(math.max(44, 3 * line)),
                    column: grid.size(math.max(120, 9 * line)),
                    monthDay: grid.size(7 * line),
                    monthHead: grid.size(line + 5),
                    hoursPadding: EdgeInsetsDirectional.only(
                      start: grid.size(3),
                      end: grid.size(4),
                    ),
                    scrollBar: macOs9ScrollBarRoom(context),
                  ),
                  hourStyle: words.copyWith(color: c.text),
                  headerBuilder: (context, header) => _Header(
                    header: header,
                    controller: _controller,
                    views: views,
                    view: view,
                    onViewChanged: _choose,
                  ),
                  dayHeadBuilder: (context, day) => _DayHead(day),
                  monthDayBuilder: (context, day) => _MonthDay(day),
                  listHeadBuilder: (context, day) => _ListHead(day),
                  backgroundBuilder: (context, background) =>
                      _Background(background),
                  nowBuilder: (context) => const _Now(),
                  freeBuilder: (context, free) => _Free(free),
                  moreBuilder: (context, more) => _More(more),
                  eventBuilder:
                      widget.eventBuilder ??
                      (context, event) => MacOs9ScheduleEvent(event),
                ),
                if (_more case (final at, final events)?)
                  Positioned.fromRect(
                    rect: at,
                    child: MacOs9OpenMenu(
                      key: ValueKey(at),
                      semanticLabel: shared.moreCountLabel(events.length),
                      entries: [
                        for (final event in events)
                          MacOs9MenuEntry(
                            label: event.label,
                            detail: event.timeLabel,
                            onPressed: () =>
                                widget.onEventPressed?.call(event.data),
                          ),
                      ],
                      onClosed: () {
                        if (mounted) setState(() => _more = null);
                      },
                    ),
                  ),
              ],
            );
          },
        ),
        start: 2,
        top: 2,
        end: 2,
        bottom: 2,
      ),
    );
  }
}

/// An event of a [MacOs9Schedule]: a card at its hours, a line over a day, a row of
/// a list, or a mark in a narrow month.
///
/// ```dart
/// MacOs9Schedule(
///   events: visits,
///   slotOf: slotOf,
///   labelOf: labelOf,
///   eventBuilder: (context, event) =>
///       MacOs9ScheduleEvent(event, tone: MacOs9Tone.positive),
/// )
/// ```
///
/// {@category Dates & times}
class MacOs9ScheduleEvent extends StatelessWidget {
  /// Draws [event].
  const MacOs9ScheduleEvent(
    this.event, {
    super.key,
    this.tone = MacOs9Tone.info,
    this.color,
  });

  /// What the schedule gives its `eventBuilder`.
  final RawScheduleEventDetails<Object?> event;

  /// What it means, which gives it its colour.
  final MacOs9Tone tone;

  /// A colour of your own, such as that of a project, in place of that of [tone].
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = MacOs9Theme.of(context).colors;
    final own = color;
    final (tint, bar) = own == null
        ? macOs9ToneColors(c, tone)
        : (Color.lerp(c.isDark ? c.face : c.field, own, .2)!, own);
    final drawn = switch (event.form) {
      RawScheduleEventForm.mark => macOs9Padding(
        context,
        MacOs9Paint(
          size: (5, 5),
          painter: (canvas) => canvas.rect(0, 0, 5, 5, bar),
        ),
        start: 1,
        end: 1,
      ),
      RawScheduleEventForm.row => _row(context, c, bar),
      RawScheduleEventForm.line => _line(context, c, bar, tint),
      RawScheduleEventForm.block => _block(context, c, bar, tint),
    };
    if (event.handles.isEmpty) return drawn;
    return Stack(
      fit: StackFit.expand,
      clipBehavior: Clip.none,
      children: [
        drawn,
        for (final edge in event.handles) _handle(context, c, edge),
      ],
    );
  }

  // A square on an edge that a finger can drag, half of it over the edge.
  Widget _handle(BuildContext context, MacOs9Colors c, RawDragEdge edge) {
    final grid = MacOs9Grid.of(context);
    final isStart = edge == RawDragEdge.start;
    final square = MacOs9Paint(
      size: (9, 9),
      painter: (canvas) => canvas
        ..rect(0, 0, 9, 9, c.field)
        ..rect(1, 1, 7, 7, c.fieldText),
    );
    return event.form == RawScheduleEventForm.line
        ? PositionedDirectional(
            start: isStart ? grid.size(-4) : null,
            end: isStart ? null : grid.size(-4),
            top: 0,
            bottom: grid.size(1),
            child: MacOs9Align(child: square),
          )
        // At opposite corners, so that both are seen on a short event.
        : PositionedDirectional(
            start: isStart ? null : grid.size(12),
            end: isStart ? grid.size(12) : null,
            top: isStart ? grid.size(-4) : null,
            bottom: isStart ? null : grid.size(-3),
            child: square,
          );
  }

  // A card in its tint with a black frame, and its colour at the start. What is in
  // the hand has a shadow, and only its frame stays where it was.
  void _card(
    MacOs9Canvas canvas,
    MacOs9Colors c,
    Color bar,
    Color tint, {
    required int w,
    required int h,
  }) {
    final states = event.states;
    if (states.contains(WidgetState.dragged)) {
      canvas.outline(0, 0, w, h, c.secondaryText);
      return;
    }
    if (event.isPreview) canvas.rect(2, 2, w, h, const Color(0x59000000));
    canvas
      ..rect(
        0,
        0,
        w,
        h,
        states.contains(WidgetState.pressed)
            ? Color.lerp(tint, bar, .3)!
            : tint,
      )
      ..rect(1, 1, 4, h - 2, bar)
      ..outline(0, 0, w, h, c.shades[c.isDark ? 2 : 0]);
    if (states.contains(WidgetState.focused)) {
      macOs9FocusLines(canvas, 2, 2, w - 4, h - 4, c.focus);
    }
  }

  Widget _block(BuildContext context, MacOs9Colors c, Color bar, Color tint) {
    final grid = MacOs9Grid.of(context);
    final words = _wordsOf(context);
    final name = words.copyWith(fontWeight: FontWeight.w700);
    final line = macOs9LineOf(context, words);
    final height = ((event.height ?? 0) / grid.size(1)).round() - 1;
    // A short event has less room above its one line.
    final above = ((height - line) ~/ 2).clamp(0, 3);
    final lines = math.max(1, (height - 2 * above) ~/ line);
    final ghost = event.states.contains(WidgetState.dragged);
    final ink = ghost ? c.secondaryText : c.fieldText;
    Widget label(String text, TextStyle style, Color color, {int most = 1}) =>
        macOs9Label(Text(text), style: style, color: color, maxLines: most);
    return MacOs9Paint(
      // A gap to the next event.
      painter: (canvas) => _card(
        canvas,
        c,
        bar,
        tint,
        w: canvas.width - 2,
        h: canvas.height - 1,
      ),
      child: macOs9Padding(
        context,
        // The name stays to the last as the hours scroll on.
        RawScheduleText(
          extent: grid.size(above + line),
          child: macOs9Padding(
            context,
            LayoutBuilder(
              builder: (context, box) {
                final room = grid.round(box.maxWidth);
                // Too narrow for a letter, it is only its colour.
                if (room < line) return const SizedBox.shrink();
                final times = [event.timeLabel, event.startLabel];
                if (lines == 1) {
                  return _oneLine(context, room, name, ink, times, c);
                }
                final when = times
                    .where(
                      (text) => macOs9WidthOf(context, text, words) <= room,
                    )
                    .firstOrNull;
                // A word that has no room in a line would break.
                final wraps = event.label
                    .split(' ')
                    .every(
                      (word) => macOs9WidthOf(context, word, name) <= room,
                    );
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    label(
                      event.label,
                      name,
                      ink,
                      most: wraps ? math.min(3, lines - 1) : 1,
                    ),
                    if (when != null) label(when, words, c.secondaryText),
                  ],
                );
              },
            ),
            top: above,
          ),
        ),
        start: 10,
        end: 4,
        bottom: 2,
      ),
    );
  }

  // The label, and after it the first of [times] that has room.
  Widget _oneLine(
    BuildContext context,
    int room,
    TextStyle name,
    Color ink,
    List<String> times,
    MacOs9Colors c,
  ) {
    final words = _wordsOf(context);
    final left = room - macOs9WidthOf(context, event.label, name);
    final when = times
        .where((text) => macOs9WidthOf(context, text, words) + 6 <= left)
        .firstOrNull;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: macOs9Label(Text(event.label), style: name, color: ink),
        ),
        if (when != null)
          macOs9Padding(
            context,
            macOs9Label(Text(when), style: words, color: c.secondaryText),
            start: 6,
          ),
      ],
    );
  }

  Widget _line(BuildContext context, MacOs9Colors c, Color bar, Color tint) {
    final grid = MacOs9Grid.of(context);
    final slot = event.slot;
    final last = slot.end.subtract(const Duration(microseconds: 1));
    // One of several days is a bar over them.
    final isFilled =
        slot.isAllDay ||
        event.startsBefore ||
        event.endsAfter ||
        last.isAfter(slot.start) && _dayOf(slot.start) != _dayOf(last);
    final isCard = isFilled || event.isPreview;
    final focused =
        event.states.contains(WidgetState.focused) ||
        event.states.contains(WidgetState.pressed);
    final words = _wordsOf(context);
    return MacOs9Paint(
      painter: (canvas) {
        final w = canvas.width, h = canvas.height - 1;
        if (isCard) {
          // Over the edge where it goes on.
          final before = event.startsBefore ? 1 : -2;
          final after = event.endsAfter ? 1 : -2;
          final isLeft = canvas.textDirection == TextDirection.ltr;
          final shift = isLeft ? -before : before;
          canvas.canvas
            ..save()
            ..clipRect(canvas.origin & Size(grid.size(w), grid.size(h + 4)))
            ..translate(grid.size(shift), 0);
          _card(canvas, c, bar, tint, w: w + before + after, h: h);
          canvas.canvas.restore();
          return;
        }
        canvas.rect(3, (h - 5) ~/ 2, 5, 5, bar);
        if (focused) macOs9FocusLines(canvas, 2, 2, w - 4, h - 4, c.focus);
      },
      child: macOs9Padding(
        context,
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: LayoutBuilder(
            builder: (context, box) => _oneLine(
              context,
              grid.round(box.maxWidth),
              isFilled ? words.copyWith(fontWeight: FontWeight.w700) : words,
              c.fieldText,
              [if (!isFilled) event.startLabel],
              c,
            ),
          ),
        ),
        start: 11,
        end: 3,
        bottom: 1,
      ),
    );
  }

  Widget _row(BuildContext context, MacOs9Colors c, Color bar) {
    final grid = MacOs9Grid.of(context);
    final theme = MacOs9Theme.of(context);
    final body = theme.textTheme.body, words = theme.textTheme.caption;
    final touched = MacOs9Theme.isTouched(context);
    final pressed = event.states.contains(WidgetState.pressed);
    final focused = event.states.contains(WidgetState.focused);
    final room = touched ? 6 : 3;
    return MacOs9Paint(
      painter: (canvas) {
        final w = canvas.width, h = canvas.height;
        canvas
          ..rect(0, 0, w, h, pressed ? c.highlight : c.list)
          ..rect(0, h - 1, w, 1, c.shades[c.isDark ? 10 : 15])
          ..rect(5, 3, 5, h - 7, bar);
        if (focused && !pressed) {
          macOs9FocusLines(canvas, 2, 2, w - 4, h - 5, c.focus);
        }
      },
      child: macOs9Padding(
        context,
        ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: grid.size(
              math.max(0, macOs9RowHeight(context, 0) - 2 * room - 1),
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              macOs9Label(
                Text(event.label),
                style: body,
                color: pressed ? c.onPressed : c.fieldText,
                maxLines: null,
              ),
              macOs9Label(
                Text(event.timeLabel),
                style: words,
                color: pressed ? c.onPressed : c.secondaryText,
                maxLines: null,
              ),
            ],
          ),
        ),
        start: 16,
        top: room,
        end: 6,
        bottom: room + 1,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('event', event.label))
      ..add(
        EnumProperty<MacOs9Tone>('tone', tone, defaultValue: MacOs9Tone.info),
      )
      ..add(ColorProperty('color', color, defaultValue: null));
  }
}

DateTime _dayOf(DateTime time) => DateTime(time.year, time.month, time.day);

// A free time with the focus, or a new event that is drawn there: its time, as
// nobody has named it yet.
class _Free extends StatelessWidget {
  const _Free(this.free);

  final RawScheduleFreeDetails free;

  @override
  Widget build(BuildContext context) {
    final c = MacOs9Theme.of(context).colors;
    if (!free.isDrawn) {
      final focused = free.states.contains(WidgetState.focused);
      return MacOs9Paint(
        painter: (canvas) {
          if (!focused) return;
          final w = canvas.width, h = canvas.height;
          macOs9FocusLines(canvas, 3, 2, w - 5, h - 4, c.focus);
        },
        child: const SizedBox.expand(),
      );
    }
    final words = _wordsOf(context);
    return MacOs9Paint(
      painter: (canvas) =>
          canvas.rect(0, 0, canvas.width, canvas.height, c.highlight),
      child: macOs9Padding(
        context,
        ClipRect(
          child: OverflowBox(
            alignment: AlignmentDirectional.topStart,
            minHeight: 0,
            maxHeight: double.infinity,
            child: macOs9Label(
              Text(free.timeLabel),
              style: words,
              color: c.onPressed,
              maxLines: math.max(
                1,
                MacOs9Grid.of(context).round(free.height) ~/
                    macOs9LineOf(context, words),
              ),
            ),
          ),
        ),
        start: 5,
        top: 2,
        end: 3,
      ),
    );
  }
}

// The buttons, and under them the title between what turns the days, as in a
// [MacOs9Calendar].
class _Header extends StatelessWidget {
  const _Header({
    required this.header,
    required this.controller,
    required this.views,
    required this.view,
    required this.onViewChanged,
  });

  final RawScheduleHeaderDetails header;
  final RawScheduleController controller;
  final List<RawScheduleView> views;
  final RawScheduleView view;
  final ValueChanged<RawScheduleView> onViewChanged;

  @override
  Widget build(BuildContext context) {
    final theme = MacOs9Theme.of(context);
    final c = theme.colors;
    final grid = MacOs9Grid.of(context);
    final shared = RawWidgetsLocalizations.of(context);
    final touched = MacOs9Theme.isTouched(context);
    final isMonth = view.kind == RawScheduleViewKind.month && !header.isFolded;
    // The room for the sign that says that events are loaded, on both sides so that
    // the title doesn't move.
    const mark = 20;
    final segments = [
      for (final view in views)
        MacOs9Segment(value: view, label: view.labelOf(context)),
    ];
    final today = MacOs9Button(
      // It stays where it is while today is in sight, so that the focus does too.
      onPressed: controller.showToday,
      child: Text(shared.currentDateLabel),
    );
    final needed = segments.fold(
      0,
      (sum, segment) => sum + macOs9SegmentWidth(context, segment.label),
    );
    Widget choice(int room) => needed <= room && views.contains(view)
        ? MacOs9SegmentedControl<RawScheduleView>(
            segments: segments,
            value: view,
            onChanged: onViewChanged,
            semanticLabel: shared.scheduleViewLabel,
          )
        : MacOs9Select<RawScheduleView>(
            items: [
              // The app can show a view that isn't to be chosen.
              if (!views.contains(view))
                MacOs9SelectItem(value: view, label: view.labelOf(context)),
              for (final segment in segments)
                MacOs9SelectItem(value: segment.value, label: segment.label),
            ],
            value: view,
            onChanged: onViewChanged,
            semanticLabel: shared.scheduleViewLabel,
          );
    return MacOs9Paint(
      painter: (canvas) =>
          canvas.rect(0, 0, canvas.width, canvas.height, c.frame),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          macOs9Padding(
            context,
            Row(
              children: [
                today,
                SizedBox(width: grid.size(8)),
                if (views.length > 1)
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, box) => Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: choice(grid.round(box.maxWidth)),
                      ),
                    ),
                  ),
              ],
            ),
            start: 4,
            top: 4,
            end: 4,
            bottom: 4,
          ),
          MacOs9Paint(
            painter: (canvas) {
              final w = canvas.width, h = canvas.height;
              canvas
                ..rect(0, 0, w, 1, c.shades[c.isDark ? 10 : 15])
                ..rect(0, h - 1, w, 1, c.shades[c.isDark ? 2 : 0]);
            },
            child: macOs9Padding(
              context,
              Row(
                children: [
                  MacOs9IconButton(
                    icon: const MacOs9Icon(MacOs9Icons.previous),
                    semanticLabel: isMonth
                        ? shared.previousMonthTooltip
                        : shared.previousPageTooltip,
                    onPressed: header.previous,
                  ),
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(width: grid.size(mark)),
                        Flexible(
                          child: LayoutBuilder(
                            builder: (context, box) => Semantics(
                              header: true,
                              child: macOs9Label(
                                Text(header.title),
                                style: macOs9Fitting(context, header.title, [
                                  theme.textTheme.body,
                                  macOs9SmallTitle(context),
                                ], grid.round(box.maxWidth)),
                                color: c.text,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(
                          width: grid.size(mark),
                          child: !header.isLoading
                              ? null
                              : macOs9Padding(
                                  context,
                                  const MacOs9WorkMark(
                                    state: RawWorkState.working,
                                  ),
                                  start: 4,
                                ),
                        ),
                      ],
                    ),
                  ),
                  MacOs9IconButton(
                    icon: const MacOs9Icon(MacOs9Icons.next),
                    semanticLabel: isMonth
                        ? shared.nextMonthTooltip
                        : shared.nextPageTooltip,
                    onPressed: header.next,
                  ),
                ],
              ),
              start: 3,
              top: touched ? 5 : 3,
              end: 3,
              bottom: touched ? 5 : 4,
            ),
          ),
        ],
      ),
    );
  }
}

// The number of a day, with a ring round today and the day whose events are listed
// in the colour of what is chosen.
class _DayNumber extends StatelessWidget {
  const _DayNumber(
    this.number, {
    this.isToday = false,
    this.isChosen = false,
    this.isQuiet = false,
  });

  final String number;
  final bool isToday, isChosen, isQuiet;

  @override
  Widget build(BuildContext context) {
    final c = MacOs9Theme.of(context).colors;
    final ink = isChosen
        ? c.onPressed
        : isQuiet
        ? c.disabledText
        : c.fieldText;
    return MacOs9Paint(
      painter: (canvas) {
        final w = canvas.width, h = canvas.height;
        if (isChosen) canvas.rect(0, 0, w, h, c.highlight);
        if (isToday) {
          canvas.outline(
            0,
            0,
            w,
            h,
            isChosen
                ? c.onPressed
                : c.isDark
                ? c.accent.light
                : c.accent.deep,
          );
        }
      },
      child: macOs9Padding(
        context,
        macOs9Label(
          Text(number),
          style: _wordsOf(context)
              .copyWith(fontWeight: isToday ? FontWeight.w700 : null),
          color: ink,
        ),
        start: 3,
        top: 1,
        end: 3,
        bottom: 1,
      ),
    );
  }
}

// Over the hours of a day: its weekday and its number, or a person's name, on a
// raised heading.
class _DayHead extends StatelessWidget {
  const _DayHead(this.day);

  final RawScheduleDayDetails day;

  @override
  Widget build(BuildContext context) {
    final c = MacOs9Theme.of(context).colors;
    final words = _wordsOf(context)
        .copyWith(fontWeight: day.isToday ? FontWeight.w700 : null);
    final line = macOs9LineOf(context, words);
    final pressed = day.states.contains(WidgetState.pressed);
    Widget label(String text) =>
        macOs9Label(Text(text), style: words, color: c.text);
    return MacOs9Paint(
      painter: (canvas) {
        macOs9HeadPiece(canvas, c, dark: pressed);
        if (day.states.contains(WidgetState.focused)) {
          final w = canvas.width, h = canvas.height;
          macOs9FocusLines(canvas, 2, 2, w - 4, h - 5, c.focus);
        }
      },
      child: macOs9Padding(
        context,
        switch (day.numberLabel) {
          null => Center(heightFactor: 1, child: label(day.label)),
          final number => LayoutBuilder(
            builder: (context, box) {
              final both =
                  macOs9WidthOf(context, '${day.label} $number', words) + 4;
              return Flex(
                // The number is under the weekday where a day is narrow.
                direction: MacOs9Grid.of(context).round(box.maxWidth) < both
                    ? Axis.vertical
                    : Axis.horizontal,
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: MacOs9Grid.of(context).size(math.max(3, line ~/ 4)),
                children: [
                  Flexible(child: label(day.label)),
                  label(number),
                ],
              );
            },
          ),
        },
        start: 3,
        top: 3,
        end: 3,
        bottom: 5,
      ),
    );
  }
}

class _MonthDay extends StatelessWidget {
  const _MonthDay(this.day);

  final RawScheduleDayDetails day;

  @override
  Widget build(BuildContext context) {
    final c = MacOs9Theme.of(context).colors;
    final grid = MacOs9Grid.of(context);
    final words = _wordsOf(context);
    final number = _DayNumber(
      day.numberLabel!,
      isToday: day.isToday,
      isChosen: day.isChosen,
      isQuiet: !day.isInMonth,
    );
    final focused = day.states.contains(WidgetState.focused);
    return LayoutBuilder(
      builder: (context, box) {
        // In a narrow month the events of a day are marks.
        final isNarrow =
            box.maxWidth < grid.size(7 * macOs9LineOf(context, words));
        return MacOs9Paint(
          painter: (canvas) {
            final w = canvas.width, h = canvas.height;
            canvas
              ..rect(0, 0, w, h, day.isInMonth ? c.paper : c.rest)
              ..rect(0, h - 1, w, 1, c.hourLine)
              ..rect(w - 1, 0, 1, h, c.hourLine);
            if (focused) {
              macOs9FocusLines(canvas, 2, 2, w - 5, h - 5, c.focus);
            }
          },
          child: isNarrow
              ? Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    number,
                    SizedBox(height: grid.size(3)),
                    SizedBox(
                      height: grid.size(5),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: day.marks,
                      ),
                    ),
                  ],
                )
              : macOs9Padding(
                  context,
                  Align(alignment: AlignmentDirectional.topEnd, child: number),
                  top: 1,
                  end: 2,
                ),
        );
      },
    );
  }
}

class _ListHead extends StatelessWidget {
  const _ListHead(this.day);

  final RawScheduleDayDetails day;

  @override
  Widget build(BuildContext context) {
    final theme = MacOs9Theme.of(context);
    final c = theme.colors;
    final words = RawWidgetsLocalizations.of(context);
    final touched = MacOs9Theme.isTouched(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MacOs9Paint(
          painter: (canvas) => macOs9HeadPiece(canvas, c),
          child: macOs9Padding(
            context,
            macOs9Label(
              Text(
                [
                  day.label,
                  if (day.isToday) words.currentDateLabel,
                ].join(' - '),
              ),
              style: theme.textTheme.caption.copyWith(
                fontWeight: FontWeight.w700,
              ),
              color: c.text,
              maxLines: null,
            ),
            start: 5,
            top: touched ? 5 : 3,
            end: 5,
            bottom: touched ? 6 : 4,
          ),
        ),
        if (day.eventCount == 0)
          MacOs9Paint(
            painter: (canvas) =>
                canvas.rect(0, 0, canvas.width, canvas.height, c.list),
            child: macOs9Padding(
              context,
              macOs9Label(
                Text(words.eventCountLabel(0)),
                style: theme.textTheme.body,
                color: c.secondaryText,
                maxLines: null,
              ),
              start: 16,
              top: touched ? 11 : 4,
              end: 6,
              bottom: touched ? 12 : 5,
            ),
          ),
      ],
    );
  }
}

class _More extends StatelessWidget {
  const _More(this.more);

  final RawScheduleMoreDetails more;

  @override
  Widget build(BuildContext context) {
    final c = MacOs9Theme.of(context).colors;
    final grid = MacOs9Grid.of(context);
    final words = _wordsOf(context);
    final isBlock = more.form == RawScheduleEventForm.block;
    final states = macOs9Shown(context, more.states);
    final pressed = states.contains(WidgetState.pressed);
    final label = LayoutBuilder(
      builder: (context, box) {
        // "+12" where the words have no room.
        final isShort =
            more.count > 0 &&
            grid.round(box.maxWidth) <
                macOs9WidthOf(context, more.label, words);
        return macOs9Label(
          Text(
            isShort
                ? '+${RawWidgetsLocalizations.of(context).formatDecimal(more.count)}'
                : more.label,
          ),
          style: words,
          color: isBlock && pressed ? c.onPressed : c.text,
        );
      },
    );
    if (!isBlock) {
      return MacOs9Paint(
        painter: (canvas) {
          final w = canvas.width, h = canvas.height - 1;
          if (pressed) canvas.rect(0, 0, w, h, c.selection);
          if (states.contains(WidgetState.focused)) {
            macOs9FocusLines(canvas, 2, 2, w - 4, h - 4, c.focus);
          }
        },
        child: macOs9Padding(
          context,
          Align(alignment: AlignmentDirectional.centerStart, child: label),
          start: 4,
          end: 2,
          bottom: 1,
        ),
      );
    }
    // A gap to the next event.
    return macOs9Padding(
      context,
      MacOs9Paint(
        painter: (canvas) => macOs9BevelFace(canvas, c, pressed: pressed),
        foregroundPainter: (canvas) {
          if (!states.contains(WidgetState.focused)) return;
          final w = canvas.width, h = canvas.height;
          macOs9FocusLines(canvas, 2, 2, w - 4, h - 4, c.focus);
        },
        child: macOs9Padding(context, Align(child: label), start: 2, end: 2),
      ),
      end: 2,
      bottom: 1,
    );
  }
}

// The line of now, with a wedge at its start.
class _Now extends StatelessWidget {
  const _Now();

  @override
  Widget build(BuildContext context) {
    final color = MacOs9Theme.of(context).colors.error;
    return MacOs9Paint(
      painter: (canvas) {
        canvas.rect(0, 3, canvas.width, 1, color);
        for (var x = 0; x < 4; x++) {
          canvas.rect(x, x, 1, 7 - 2 * x, color);
        }
      },
      child: SizedBox(
        height: MacOs9Grid.of(context).size(7),
        width: double.infinity,
      ),
    );
  }
}

// The lines of the hours and of the days, and the hours in which nobody works.
class _Background extends StatelessWidget {
  const _Background(this.background);

  final RawScheduleBackgroundDetails background;

  @override
  Widget build(BuildContext context) {
    final c = MacOs9Theme.of(context).colors;
    final grid = MacOs9Grid.of(context);
    final hour = background.hourHeight / grid.size(1);
    return MacOs9Paint(
      painter: (canvas) {
        final w = canvas.width, h = canvas.height;
        canvas.rect(0, 0, w, h, c.paper);
        for (final (:top, :bottom) in [
          ...background.rest,
          ?background.leftOut,
        ]) {
          final from = (top / grid.size(1)).round();
          canvas.rect(
            0,
            from,
            w,
            (bottom / grid.size(1)).round() - from,
            c.rest,
          );
        }
        for (var half = 0; half < 48; half++) {
          final y = (half * hour / 2).round();
          canvas.rect(0, y, w, 1, half.isEven ? c.hourLine : c.halfLine);
        }
        canvas.rect(0, 0, 1, h, c.line);
      },
      child: const SizedBox.expand(),
    );
  }
}
