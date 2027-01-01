/// A picker and a field for a date and a time together.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'calendar.dart';
import 'date_field.dart';
import 'form_field.dart' show RawInputDecorator;
import 'internal/joined_segments.dart';

/// What a [RawDateTimePicker]'s builder gets to lay out.
///
/// {@category Forms & fields}
@immutable
class RawDateTimePickerDetails {
  /// Made by the picker.
  const RawDateTimePickerDetails({
    required this.calendar,
    required this.time,
    required this.onTimeChanged,
    required this.value,
    required this.commit,
    required this.cancel,
  });

  /// The controller of the calendar. Give it to a [RawCalendarDatePicker].
  final RawCalendarController calendar;

  /// The time so far; null for none. Give it to a [RawTimeField].
  final RawTimeOfDay? time;

  /// Give it to the [RawTimeField] as its `onChanged`.
  final ValueChanged<RawTimeOfDay?> onTimeChanged;

  /// The date and time so far; null until both are there.
  final DateTime? value;

  /// Calls [RawDateTimePicker.onCommit] with the [value]; null until it is
  /// complete. Give it to the confirm button, and to the [RawTimeField] as its
  /// `onEditingComplete`.
  final VoidCallback? commit;

  /// Calls [RawDateTimePicker.onCancel]. Give it to the cancel button.
  final VoidCallback cancel;

  /// Whether the [value] is complete.
  bool get canCommit => commit != null;
}

/// Lays out the calendar, the time field and the buttons.
///
/// {@category Forms & fields}
typedef RawDateTimePickerBuilder = Widget Function(
  BuildContext context,
  RawDateTimePickerDetails details,
);

/// Lets the user select a date and a time together, in a popover for example.
///
/// Your app hears nothing until the user confirms, when [onCommit] gets the
/// date with its time. Escape calls [onCancel]; without one it closes the
/// popover. Close the popover yourself in [onCommit] and [onCancel].
///
/// ```dart
/// RawDateTimePicker(
///   initialValue: DateTime(2026, 12, 10, 9, 30),
///   firstDate: DateTime(2026),
///   lastDate: DateTime(2030),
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
  /// A picker that starts with [initialValue].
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

  /// The date and time it starts with; null starts with no date and with
  /// [initialTime].
  final DateTime? initialValue;

  /// The time it starts with when there is no [initialValue]; null for none.
  final RawTimeOfDay? initialTime;

  /// The first day that can be selected.
  final DateTime firstDate;

  /// The last day that can be selected.
  final DateTime lastDate;

  /// Today; null uses the device's date.
  final DateTime? currentDate;

  /// Which days can be selected, within the limits; null allows all.
  final bool Function(DateTime day)? selectable;

  /// Called with the date and time when the user confirms.
  final ValueChanged<DateTime> onCommit;

  /// Called when the user cancels, also with Escape.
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
        policy: ReadingOrderTraversalPolicy(
          requestFocusCallback: FocusTraversalGroup.maybeOf(context)
              ?.requestFocusCallback,
        ),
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

/// A field for a date and a time that the user types: a [RawDateField] and a
/// [RawTimeField] in one.
///
/// [onChanged] gets the value when both are complete, and null when a segment
/// is cleared. When they don't fit side by side, the time goes below the date.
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
  /// A field with [value].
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
    this.currentDate,
    this.showSeconds = false,
    this.alwaysUse24HourFormat,
    this.semanticLabel,
    this.autofocus = false,
    this.onEditingComplete,
    this.mouseCursor,
    this.runSpacing = 0,
  });

  /// The date and time; null for an empty field.
  final DateTime? value;

  /// Called with the date and time when both are complete, and with null when a
  /// segment is cleared.
  ///
  /// {@macro design.nullDisables}
  final ValueChanged<DateTime?>? onChanged;

  /// Builds a segment of the date or the time.
  final RawDateSegmentBuilder segmentBuilder;

  /// Builds the text between segments; null uses a plain [Text].
  final RawDateLiteralBuilder? literalBuilder;

  /// Builds what stands between the date and the time; null uses a space.
  final WidgetBuilder? separatorBuilder;

  /// Builds the box round the date and the time; null draws none.
  final RawDateFieldFrameBuilder? frameBuilder;

  /// The first date that is right; null for no limit.
  final DateTime? firstDate;

  /// The last date that is right; null for no limit.
  final DateTime? lastDate;

  /// Today; null uses [DateTime.now]. See [RawDateField.currentDate].
  final DateTime? currentDate;

  /// Whether it has seconds.
  final bool showSeconds;

  /// Whether to use a 24-hour clock. Null does when the platform's setting or
  /// the user's language says so.
  final bool? alwaysUse24HourFormat;

  /// The name for a screen reader, such as "Starts".
  final String? semanticLabel;

  /// Whether the first segment takes the focus when the field first appears.
  final bool autofocus;

  /// Called on Enter, or on Done of a phone's keyboard.
  final VoidCallback? onEditingComplete;

  /// The mouse cursor, as in a [RawDateField].
  final MouseCursor? mouseCursor;

  /// The space between the date and the time when the time stands below.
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
        DiagnosticsProperty<DateTime>(
          'currentDate',
          currentDate,
          defaultValue: null,
        ),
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
  // Typing goes on from the day's last segment to the time's first.
  final List<SegmentedField?> _joined = [null, null];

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

  // A press on the frame, beside the day and the time: to the one with an empty
  // segment, else to the nearer, on its own line first.
  void _pressBeside(Offset position) {
    double off(double at, double from, double to) =>
        (at - at.clamp(from, to)).abs();
    (double, double) away(SegmentedField field) {
      final Rect(:left, :top, :right, :bottom) = field.place;
      return (off(position.dy, top, bottom), off(position.dx, left, right));
    }

    final [day!, time!] = _joined;
    final SegmentedField field;
    if (day.isIncomplete) {
      field = day;
    } else if (time.isIncomplete) {
      field = time;
    } else {
      final (dayLine, dayGap) = away(day);
      final (timeLine, timeGap) = away(time);
      final isTime = dayLine == timeLine
          ? timeGap < dayGap
          : timeLine < dayLine;
      field = isTime ? time : day;
    }
    field.pressBeside(position);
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
                currentDate: widget.currentDate,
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
          // As over a RawDateField's frame: a click anywhere on it types.
          cursor: switch (widget.mouseCursor) {
            null => enabled ? SystemMouseCursors.text : MouseCursor.defer,
            final cursor => WidgetStateProperty.resolveAs(cursor, states),
          },
          onEnter: (_) => setState(() => _hovered = true),
          onExit: (_) => setState(() => _hovered = false),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTapUp: enabled
                ? (press) => _pressBeside(press.globalPosition)
                : null,
            child: FocusTraversalGroup(
              policy: ReadingOrderTraversalPolicy(
                requestFocusCallback: FocusTraversalGroup.maybeOf(context)
                    ?.requestFocusCallback,
              ),
              child: JoinedSegments(
                fields: _joined,
                child:
                    widget.frameBuilder?.call(context, states, parts) ?? parts,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
