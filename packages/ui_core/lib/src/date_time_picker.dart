/// A day and a time picked together: the popup's content (a calendar and a
/// time field, one commit) and the typed field.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'anchored_overlay.dart' show RawPopover;
import 'calendar.dart';
import 'date_field.dart';
import 'form_field.dart' show RawInputDecorator;

/// A [RawDateTimePicker] as its builder lays it out.
///
/// {@category Forms & fields}
@immutable
class RawDateTimePickerDetails {
  /// A picker's details; the picker makes them.
  const RawDateTimePickerDetails({
    required this.calendar,
    required this.time,
    required this.onTimeChanged,
    required this.value,
    required this.commit,
    required this.cancel,
  });

  /// The calendar's model, single mode: give it to a
  /// [RawCalendarDatePicker]. Its selected day is the draft's day.
  final RawCalendarController calendar;

  /// The draft's time; null until one is typed (or
  /// [RawDateTimePicker.initialTime] gave one).
  final RawTimeOfDay? time;

  /// Give it to a [RawTimeField]'s `onChanged`.
  final ValueChanged<RawTimeOfDay?> onTimeChanged;

  /// The draft: the selected day at [time]; null until both are picked.
  final DateTime? value;

  /// Commits the draft ([RawDateTimePicker.onCommit]); null while it is
  /// not complete. Give it to the commit button and to the time field's
  /// `onEditingComplete`.
  final VoidCallback? commit;

  /// Drops the draft ([RawDateTimePicker.onCancel]). Give it to the cancel
  /// button.
  final VoidCallback cancel;

  /// Whether the draft is complete.
  bool get canCommit => commit != null;
}

/// Lays out a [RawDateTimePicker]: the calendar, the time field, the
/// buttons.
///
/// {@category Forms & fields}
typedef RawDateTimePickerBuilder = Widget Function(
  BuildContext context,
  RawDateTimePickerDetails details,
);

/// A day and a time in one surface, committed once: the content of a
/// date-time field's popup ([RawPopover]).
///
/// It holds a draft. Picking a day (a [RawCalendarDatePicker] over
/// [RawDateTimePickerDetails.calendar]) and typing a time (a [RawTimeField]
/// on [RawDateTimePickerDetails.time]) change only the draft;
/// [RawDateTimePickerDetails.commit] sends it to [onCommit] as one
/// [DateTime], [RawDateTimePickerDetails.cancel] or Escape drops it.
///
/// ## Keyboard
///
/// The calendar's grid is one Tab stop (the arrows move the day, Enter
/// picks it), the time field's segments follow, then the buttons: Tab goes
/// through them in the order [builder] lays them out. Enter in the time
/// field commits when given [RawDateTimePickerDetails.commit] as its
/// `onEditingComplete`. Escape calls [onCancel]; without one it goes on to
/// the popup, which closes.
///
/// Material has no date-time picker; this follows MUI X's
/// `DesktopDateTimePicker` and Ant Design's `showTime`: one surface, one
/// value, one OK.
///
/// ```dart
/// RawDateTimePicker(
///   initialValue: DateTime(2026, 12, 10, 9, 30),
///   firstDate: DateTime(2026),
///   lastDate: DateTime(2027),
///   onCommit: (when) {},
///   builder: (context, picker) => Column(
///     mainAxisSize: MainAxisSize.min,
///     children: [
///       RawCalendarDatePicker(
///         controller: picker.calendar,
///         dayBuilder: (context, day, states) => Text('${day.date.day}'),
///       ),
///       RawTimeField(
///         value: picker.time,
///         onChanged: picker.onTimeChanged,
///         onEditingComplete: picker.commit,
///         segmentBuilder: (context, segment) => Text(segment.text),
///       ),
///     ],
///   ),
/// )
/// ```
///
/// {@category Forms & fields}
class RawDateTimePicker extends StatefulWidget {
  /// A picker opening on [initialValue].
  const RawDateTimePicker({
    super.key,
    required this.firstDate,
    required this.lastDate,
    required this.onCommit,
    required this.builder,
    this.initialValue,
    this.initialTime,
    this.currentDate,
    this.selectable,
    this.onCancel,
  });

  /// The value it opens on; null: no day, and [initialTime].
  final DateTime? initialValue;

  /// The time a fresh draft starts with when [initialValue] is null
  /// (09:00, say); null: none until typed.
  final RawTimeOfDay? initialTime;

  /// The earliest day it offers.
  final DateTime firstDate;

  /// The latest day it offers.
  final DateTime lastDate;

  /// Today; null: the clock's.
  final DateTime? currentDate;

  /// Which days can be picked; null: every day from [firstDate] to
  /// [lastDate].
  final bool Function(DateTime day)? selectable;

  /// Called with the draft when it is committed.
  final ValueChanged<DateTime> onCommit;

  /// Called when the draft is dropped: the cancel button, Escape.
  final VoidCallback? onCancel;

  /// Lays out the calendar, the time field and the buttons.
  final RawDateTimePickerBuilder builder;

  @override
  State<RawDateTimePicker> createState() => _RawDateTimePickerState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<DateTime>(
          'initialValue',
          initialValue,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<RawTimeOfDay>(
          'initialTime',
          initialTime,
          defaultValue: null,
        ),
      )
      ..add(DiagnosticsProperty<DateTime>('firstDate', firstDate))
      ..add(DiagnosticsProperty<DateTime>('lastDate', lastDate))
      ..add(
        DiagnosticsProperty<DateTime>(
          'currentDate',
          currentDate,
          defaultValue: null,
        ),
      )
      ..add(
        ObjectFlagProperty<bool Function(DateTime)>.has(
          'selectable',
          selectable,
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<DateTime>>.has('onCommit', onCommit),
      )
      ..add(ObjectFlagProperty<VoidCallback>.has('onCancel', onCancel))
      ..add(
        ObjectFlagProperty<RawDateTimePickerBuilder>.has('builder', builder),
      );
  }
}

class _RawDateTimePickerState extends State<RawDateTimePicker> {
  late final RawCalendarController _calendar = RawCalendarController(
    firstDate: widget.firstDate,
    lastDate: widget.lastDate,
    selectedDate: widget.initialValue,
    currentDate: widget.currentDate,
    selectable: widget.selectable,
  )..addListener(_changed);
  late RawTimeOfDay? _time = widget.initialValue == null
      ? widget.initialTime
      : RawTimeOfDay.fromDateTime(widget.initialValue!);

  @override
  void dispose() {
    _calendar.dispose();
    super.dispose();
  }

  void _changed() => setState(() {});

  DateTime? get _draft {
    final day = _calendar.selectedDate;
    final time = _time;
    if (day == null || time == null) return null;
    return DateTime(
      day.year,
      day.month,
      day.day,
      time.hour,
      time.minute,
      time.second,
    );
  }

  void _cancel() => widget.onCancel?.call();

  KeyEventResult _key(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent ||
        event.logicalKey != LogicalKeyboardKey.escape ||
        widget.onCancel == null) {
      return KeyEventResult.ignored;
    }
    if (event is KeyDownEvent) _cancel();
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final draft = _draft;
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      onKeyEvent: _key,
      child: FocusTraversalGroup(
        child: widget.builder(
          context,
          RawDateTimePickerDetails(
            calendar: _calendar,
            time: _time,
            onTimeChanged: (time) => setState(() => _time = time),
            value: draft,
            commit: draft == null ? null : () => widget.onCommit(draft),
            cancel: _cancel,
          ),
        ),
      ),
    );
  }
}

/// A day and a time typed in one field: a [RawDateField]'s segments, then a
/// [RawTimeField]'s, in one frame.
///
/// [value] is null while either part is empty; [onChanged] gets the
/// [DateTime] once every segment of both holds one, and null when one is
/// cleared. Each part keeps what was typed in it while the other is
/// empty. [firstDate] and [lastDate] bound the day as a [RawDateField]'s
/// do.
///
/// Where both parts do not fit the width the field is given (a narrow
/// screen, large text), the time moves under the day, [runSpacing] below
/// it, rather than overflow; a day wider than the width breaks after one of
/// its separators, as a [RawDateField] does.
///
/// [frameBuilder] frames both parts as one field: its states are focused
/// while a segment of either has the focus, hovered, disabled without
/// [onChanged], error inside a field in error ([RawInputDecorator.isErrorOf])
/// or with the day out of range. [separatorBuilder] paints what stands
/// between the day and the time (a space; a calendar glyph, a gap).
///
/// Each part takes its own keys; Tab goes from the day's last segment to the
/// time's first. A screen reader hears one node named [semanticLabel] and
/// then each part.
///
/// ```dart
/// RawDateTimeField(
///   value: DateTime(2026, 12, 10, 9, 30),
///   onChanged: (when) {},
///   segmentBuilder: (context, segment) => Text(segment.text),
/// )
/// ```
///
/// {@category Forms & fields}
class RawDateTimeField extends StatefulWidget {
  /// A field showing [value].
  const RawDateTimeField({
    super.key,
    required this.value,
    required this.onChanged,
    required this.segmentBuilder,
    this.literalBuilder,
    this.separatorBuilder,
    this.frameBuilder,
    this.firstDate,
    this.lastDate,
    this.showSeconds = false,
    this.alwaysUse24HourFormat,
    this.semanticLabel,
    this.autofocus = false,
    this.onEditingComplete,
    this.mouseCursor,
    this.runSpacing = 0,
  });

  /// The day and time shown; null: empty, or one part still empty.
  final DateTime? value;

  /// Called with the day and time once every segment holds one, and with
  /// null when a segment is cleared.
  ///
  /// {@macro design.nullDisables}
  final ValueChanged<DateTime?>? onChanged;

  /// Paints a segment of either part.
  final RawDateSegmentBuilder segmentBuilder;

  /// Paints the text between a part's segments; null: a [Text].
  final RawDateLiteralBuilder? literalBuilder;

  /// Paints what stands between the day and the time; null: a space.
  final WidgetBuilder? separatorBuilder;

  /// Frames both parts as one field; null: the parts alone.
  final RawDateFieldFrameBuilder? frameBuilder;

  /// The earliest day it takes without an error.
  final DateTime? firstDate;

  /// The latest day it takes without an error.
  final DateTime? lastDate;

  /// Whether the time has a seconds segment. Defaults to false.
  final bool showSeconds;

  /// Whether the clock runs 0–23 with no AM/PM; null: the platform's
  /// setting where it is on, else the locale's clock.
  final bool? alwaysUse24HourFormat;

  /// What a screen reader calls the field ("Starts").
  final String? semanticLabel;

  /// Whether the day's first segment takes focus when it first shows.
  final bool autofocus;

  /// Called on Enter in either part.
  final VoidCallback? onEditingComplete;

  /// The cursor over the field, as a [RawDateField]'s.
  final MouseCursor? mouseCursor;

  /// The room between the day and the time when the time has moved under
  /// it, as [Wrap.runSpacing]. Defaults to 0.
  final double runSpacing;

  @override
  State<RawDateTimeField> createState() => _RawDateTimeFieldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<DateTime>('value', value))
      ..add(
        ObjectFlagProperty<ValueChanged<DateTime?>>.has('onChanged', onChanged),
      )
      ..add(
        ObjectFlagProperty<RawDateSegmentBuilder>.has(
          'segmentBuilder',
          segmentBuilder,
        ),
      )
      ..add(
        ObjectFlagProperty<RawDateLiteralBuilder>.has(
          'literalBuilder',
          literalBuilder,
        ),
      )
      ..add(
        ObjectFlagProperty<WidgetBuilder>.has(
          'separatorBuilder',
          separatorBuilder,
        ),
      )
      ..add(
        ObjectFlagProperty<RawDateFieldFrameBuilder>.has(
          'frameBuilder',
          frameBuilder,
        ),
      )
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
      ..add(
        FlagProperty(
          'showSeconds',
          value: showSeconds,
          ifTrue: 'seconds',
          defaultValue: false,
        ),
      )
      ..add(
        FlagProperty(
          'alwaysUse24HourFormat',
          value: alwaysUse24HourFormat,
          ifTrue: '24-hour',
          ifFalse: 'locale clock',
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        FlagProperty(
          'autofocus',
          value: autofocus,
          ifTrue: 'autofocus',
          defaultValue: false,
        ),
      )
      ..add(
        ObjectFlagProperty<VoidCallback>.has(
          'onEditingComplete',
          onEditingComplete,
        ),
      )
      ..add(
        DiagnosticsProperty<MouseCursor>(
          'mouseCursor',
          mouseCursor,
          defaultValue: null,
        ),
      )
      ..add(DoubleProperty('runSpacing', runSpacing, defaultValue: 0));
  }
}

class _RawDateTimeFieldState extends State<RawDateTimeField> {
  late DateTime? _day = _dayOf(widget.value);
  late RawTimeOfDay? _time = _timeOf(widget.value);
  // What was last sent, so the app's echo of it keeps the parts as typed.
  late DateTime? _sent = widget.value;
  bool _focused = false;
  bool _hovered = false;

  static DateTime? _dayOf(DateTime? v) =>
      v == null ? null : DateTime(v.year, v.month, v.day);

  static RawTimeOfDay? _timeOf(DateTime? v) =>
      v == null ? null : RawTimeOfDay.fromDateTime(v);

  @override
  void didUpdateWidget(RawDateTimeField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value == _sent) return;
    _sent = widget.value;
    _day = _dayOf(widget.value);
    _time = _timeOf(widget.value);
  }

  void _send() {
    final day = _day;
    final time = _time;
    final next = day == null || time == null
        ? null
        : DateTime(
            day.year,
            day.month,
            day.day,
            time.hour,
            time.minute,
            time.second,
          );
    if (next == _sent) return;
    _sent = next;
    widget.onChanged?.call(next);
  }

  bool get _outOfRange {
    final day = _day;
    if (day == null) return false;
    final first = widget.firstDate;
    final last = widget.lastDate;
    return (first != null && day.isBefore(_dayOf(first)!)) ||
        (last != null && day.isAfter(_dayOf(last)!));
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onChanged != null;
    final states = <WidgetState>{
      if (!enabled) WidgetState.disabled,
      if (enabled && _focused) WidgetState.focused,
      if (enabled && _hovered) WidgetState.hovered,
      if (_outOfRange || RawInputDecorator.isErrorOf(context))
        WidgetState.error,
    };
    // The time moves under the day where both do not fit; the separator
    // stays with the day. A day wider than the line breaks after one of its
    // separators ("4 /", "3 /", "2026"): it takes what the line leaves.
    final parts = Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      runSpacing: widget.runSpacing,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: RawDateField(
                value: _day,
                onChanged: enabled
                    ? (day) {
                        setState(() => _day = day);
                        _send();
                      }
                    : null,
                segmentBuilder: widget.segmentBuilder,
                literalBuilder: widget.literalBuilder,
                firstDate: widget.firstDate,
                lastDate: widget.lastDate,
                autofocus: widget.autofocus,
                onEditingComplete: widget.onEditingComplete,
                mouseCursor: widget.mouseCursor,
              ),
            ),
            widget.separatorBuilder?.call(context) ?? const Text(' '),
          ],
        ),
        RawTimeField(
          value: _time,
          onChanged: enabled
              ? (time) {
                  setState(() => _time = time);
                  _send();
                }
              : null,
          segmentBuilder: widget.segmentBuilder,
          literalBuilder: widget.literalBuilder,
          showSeconds: widget.showSeconds,
          alwaysUse24HourFormat: widget.alwaysUse24HourFormat,
          onEditingComplete: widget.onEditingComplete,
          mouseCursor: widget.mouseCursor,
        ),
      ],
    );
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: widget.semanticLabel,
      child: Focus(
        canRequestFocus: false,
        skipTraversal: true,
        includeSemantics: false,
        onFocusChange: (focused) => setState(() => _focused = focused),
        child: MouseRegion(
          onEnter: (_) => setState(() => _hovered = true),
          onExit: (_) => setState(() => _hovered = false),
          child: FocusTraversalGroup(
            child: widget.frameBuilder?.call(context, states, parts) ?? parts,
          ),
        ),
      ),
    );
  }
}
