// Two fields typed as one: a day and its time (RawDateTimeField), or the two
// times of a range (RawTimeRangeField). Typing goes on from the last segment of
// the one to the first of the other.
import 'package:flutter/widgets.dart';

import '../date_field.dart' show RawDateFieldFrameBuilder;
import '../form_field.dart' show RawInputDecorator;

/// A field typed in segments, as the field beside it sees it.
abstract interface class SegmentedField {
  /// Goes on typing in the first segment. [gap] is the text typed between the
  /// two fields.
  void typeFrom(String gap);

  /// Types [text] from the first segment on if all of it fits, and returns
  /// whether it does. With [dry] it only checks.
  bool insertFrom(String gap, String text, {bool dry = false});

  /// Moves the focus back to the last segment of this field.
  void typeBack();

  /// Its place on the screen.
  Rect get place;

  /// Whether a segment is empty.
  bool get isIncomplete;

  /// Takes a press at [position] on the screen, beside the segments: the focus
  /// goes to the first empty one, or else to the nearest.
  void pressBeside(Offset position);
}

/// Tells the field in [child] which one of two it is.
class JoinedSegments extends InheritedWidget {
  /// The field in [child] is that at [place] of [fields].
  const JoinedSegments({
    super.key,
    required this.fields,
    required this.place,
    required this.between,
    required super.child,
  });

  /// The two fields. Each adds itself.
  final List<SegmentedField?> fields;

  /// 0 for the first field, 1 for the second.
  final int place;

  /// The signs that people type between the two.
  final String between;

  /// What is round [context]; null without any.
  static JoinedSegments? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<JoinedSegments>();

  @override
  bool updateShouldNotify(JoinedSegments oldWidget) =>
      !identical(oldWidget.fields, fields) ||
      oldWidget.place != place ||
      oldWidget.between != between;
}

/// The box round two joined fields, which is one place to press, hover and focus.
class JoinedFrame extends StatefulWidget {
  /// A box round [fields], which [child] lays out.
  const JoinedFrame({
    super.key,
    required this.fields,
    required this.enabled,
    required this.hasError,
    required this.semanticLabel,
    this.semanticHint,
    required this.mouseCursor,
    required this.frameBuilder,
    required this.child,
  });

  /// The two fields, as in [JoinedSegments.fields].
  final List<SegmentedField?> fields;

  /// Whether they take input.
  final bool enabled;

  /// Whether what they hold is wrong.
  final bool hasError;

  /// The name of both for a screen reader.
  final String? semanticLabel;

  /// What a screen reader adds to it.
  final String? semanticHint;

  /// The mouse cursor; null uses the text cursor.
  final MouseCursor? mouseCursor;

  /// Draws the box; null draws none.
  final RawDateFieldFrameBuilder? frameBuilder;

  /// The fields, laid out.
  final Widget child;

  @override
  State<JoinedFrame> createState() => _JoinedFrameState();
}

class _JoinedFrameState extends State<JoinedFrame> {
  bool _focused = false;
  bool _hovered = false;

  // A press beside the two fields: to the one with an empty segment, else to the
  // nearer, on its own line first.
  void _pressBeside(Offset position) {
    double off(double at, double from, double to) =>
        (at - at.clamp(from, to)).abs();
    (double, double) away(SegmentedField field) {
      final Rect(:left, :top, :right, :bottom) = field.place;
      return (off(position.dy, top, bottom), off(position.dx, left, right));
    }

    final [first!, second!] = widget.fields;
    final SegmentedField field;
    if (first.isIncomplete) {
      field = first;
    } else if (second.isIncomplete) {
      field = second;
    } else {
      final (firstLine, firstGap) = away(first);
      final (secondLine, secondGap) = away(second);
      final isSecond = firstLine == secondLine
          ? secondGap < firstGap
          : secondLine < firstLine;
      field = isSecond ? second : first;
    }
    field.pressBeside(position);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.enabled;
    final states = <WidgetState>{
      if (!enabled) WidgetState.disabled,
      if (enabled && _focused) WidgetState.focused,
      if (enabled && _hovered) WidgetState.hovered,
      if (widget.hasError || RawInputDecorator.isErrorOf(context))
        WidgetState.error,
    };
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: widget.semanticLabel,
      hint: widget.semanticHint,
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
              child:
                  widget.frameBuilder?.call(context, states, widget.child) ??
                  widget.child,
            ),
          ),
        ),
      ),
    );
  }
}
