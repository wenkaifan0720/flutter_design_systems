import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'schedule_view.dart';

/// Keeps the text of an event in sight while the hours of a `RawSchedule` scroll
/// on under it.
///
/// Put it round what is written in an event among the hours, and let it fill the
/// event. An event that began above what is in sight then has its name at the
/// top, for as long as any of it is there. Elsewhere it does nothing.
///
/// ```dart
/// RawScheduleText(
///   extent: 16,
///   child: Text('Review', style: TextStyle(fontSize: 12, height: 16 / 12)),
/// )
/// ```
///
/// {@category Forms & fields}
class RawScheduleText extends SingleChildRenderObjectWidget {
  /// Keeps [child] in sight.
  const RawScheduleText({super.key, this.extent, required Widget super.child});

  /// How high the part of [child] is that stays to the last, such as its first
  /// line. Null: all of it.
  final double? extent;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderScheduleText(
    extent,
    Scrollable.maybeOf(context, axis: Axis.vertical)?.position,
  );

  @override
  void updateRenderObject(
    BuildContext context,
    covariant RenderObject renderObject,
  ) => (renderObject as _RenderScheduleText)
    ..extent = extent
    ..position = Scrollable.maybeOf(context, axis: Axis.vertical)?.position;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DoubleProperty('extent', extent, defaultValue: null));
  }
}

class _RenderScheduleText extends RenderShiftedBox {
  _RenderScheduleText(this._extent, this._position) : super(null);

  double? _extent;
  set extent(double? value) {
    if (value == _extent) return;
    _extent = value;
    markNeedsPaint();
  }

  ScrollPosition? _position;
  set position(ScrollPosition? value) {
    if (value == _position) return;
    if (attached) {
      _position?.removeListener(_moved);
      value?.addListener(_moved);
    }
    _position = value;
    markNeedsPaint();
  }

  double _shift = 0;
  final LayerHandle<ClipRectLayer> _clip = LayerHandle<ClipRectLayer>();

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _position?.addListener(_moved);
  }

  @override
  void detach() {
    _position?.removeListener(_moved);
    super.detach();
  }

  @override
  void dispose() {
    _clip.layer = null;
    super.dispose();
  }

  void _moved() {
    if (hasSize && _measure() != _shift) markNeedsPaint();
  }

  // How far its top is above what is in sight.
  double _measure() {
    final box = _position?.context.storageContext.findRenderObject();
    final child = this.child;
    if (box is! RenderBox || !box.hasSize || child == null || !child.hasSize) {
      return 0;
    }
    final above = -localToGlobal(Offset.zero, ancestor: box).dy;
    final most =
        size.height - math.min(_extent ?? double.infinity, child.size.height);
    return above <= 0 || most <= 0 ? 0 : math.min(above, most);
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) => constraints.constrain(
    child?.getDryLayout(
          constraints.copyWith(minHeight: 0, maxHeight: double.infinity),
        ) ??
        Size.zero,
  );

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    child.layout(
      constraints.copyWith(minHeight: 0, maxHeight: double.infinity),
      parentUsesSize: true,
    );
    size = constraints.constrain(child.size);
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final child = this.child;
    if (child == null) return;
    _shift = _measure();
    (child.parentData! as BoxParentData).offset = Offset(0, _shift);
    if (_shift + child.size.height <= size.height) {
      _clip.layer = null;
      super.paint(context, offset);
      return;
    }
    _clip.layer = context.pushClipRect(
      needsCompositing,
      offset,
      Offset.zero & size,
      super.paint,
      oldLayer: _clip.layer,
    );
  }
}

/// The name of an event of a `RawSchedule` and its time, as much of them as has
/// room.
///
/// Put it into the event's box, beside its mark, and let it fill the box. Among
/// the hours the name has up to three lines with the time under it, and a short
/// event has both in one line. In a line of whole days or of a month it is one
/// line, with the time of an event that has one. A time without room is left out
/// and not cut off. The name stays in sight while the hours scroll on.
///
/// ```dart
/// RawSchedule(
///   events: [DateTime(2027, 1, 5, 9)],
///   slotOf: (start) =>
///       RawScheduleSlot(start, start.add(const Duration(hours: 1))),
///   labelOf: (start) => 'Review',
///   eventBuilder: (context, event) => RawScheduleEventText(
///     event,
///     style: const TextStyle(fontSize: 12, height: 16 / 12),
///     timeStyle: const TextStyle(fontSize: 12, height: 16 / 12),
///   ),
/// )
/// ```
///
/// {@category Forms & fields}
class RawScheduleEventText extends StatelessWidget {
  /// The words of [event].
  const RawScheduleEventText(
    this.event, {
    super.key,
    required this.style,
    required this.timeStyle,
    this.padding = 4,
  });

  /// What the schedule gives its event builder.
  final RawScheduleEventDetails<Object?> event;

  /// The style of the name, with its `fontSize` and `height`.
  final TextStyle style;

  /// The style of the time.
  final TextStyle timeStyle;

  /// The room above and below the words. An event that is too short for it has
  /// less.
  final double padding;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final letter = MediaQuery.textScalerOf(context).scale(
        style.fontSize ?? DefaultTextStyle.of(context).style.fontSize ?? 14,
      );
      // Too narrow for a letter, the event is only its colour.
      if (box.maxWidth < letter) return const SizedBox.shrink();
      if (event.form != RawScheduleEventForm.block) {
        return _inOneLine(context, box.maxWidth, [
          if (!event.isBar) event.startLabel,
        ]);
      }
      final line = letter * (style.height ?? 1.25);
      final room = ((box.maxHeight - line) / 2).clamp(0.0, padding);
      final lines = math.max(1, (box.maxHeight - 2 * room) ~/ line);
      return RawScheduleText(
        extent: room + line,
        child: Padding(
          padding: EdgeInsets.only(top: room),
          child: _inLines(context, box.maxWidth, lines),
        ),
      );
    },
  );

  Widget _inLines(BuildContext context, double width, int lines) {
    final times = [event.timeLabel, event.startLabel];
    if (lines == 1) return _inOneLine(context, width, times);
    final time = times
        .where((text) => _measure(context, text, timeStyle).width <= width)
        .firstOrNull;
    // A word without room in a line would break.
    final wraps = _measure(context, event.label, style).word <= width;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          event.label,
          style: style,
          maxLines: wraps ? math.min(3, lines - 1) : 1,
          overflow: TextOverflow.ellipsis,
        ),
        if (time != null) Text(time, style: timeStyle),
      ],
    );
  }

  // The name, and after it the first of [times] that has room.
  Widget _inOneLine(BuildContext context, double width, List<String> times) {
    final left = width - _measure(context, event.label, style).width;
    final time = times
        .map((text) => '  $text')
        .where((text) => _measure(context, text, timeStyle).width <= left)
        .firstOrNull;
    return Text.rich(
      TextSpan(
        text: event.label,
        style: style,
        children: [if (time != null) TextSpan(text: time, style: timeStyle)],
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }

  // How wide [text] is in one line, and its longest word.
  static ({double width, double word}) _measure(
    BuildContext context,
    String text,
    TextStyle style,
  ) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: DefaultTextStyle.of(context).style.merge(style),
      ),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    final measured = (width: painter.width, word: painter.minIntrinsicWidth);
    painter.dispose();
    return measured;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('event', event.label))
      ..add(DiagnosticsProperty<TextStyle>('style', style))
      ..add(DiagnosticsProperty<TextStyle>('timeStyle', timeStyle))
      ..add(DoubleProperty('padding', padding, defaultValue: 4));
  }
}
