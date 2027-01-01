import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../light/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// The state of an [AuroraTimelineEntry].
///
/// {@category Containers}
enum AuroraTimelineStatus {
  /// It is done.
  done,

  /// It is going on now.
  current,

  /// It hasn't started yet.
  upcoming,

  /// It has failed.
  error,
}

/// An event of an [AuroraTimeline].
///
/// {@category Containers}
@immutable
class AuroraTimelineEntry {
  /// An event with [title].
  const AuroraTimelineEntry({
    required this.title,
    this.time,
    this.details,
    this.status = AuroraTimelineStatus.done,
    this.mark,
    this.semanticStatus,
  });

  /// What happened.
  final Widget title;

  /// When it happened.
  final Widget? time;

  /// More text below the title.
  final Widget? details;

  /// Its state.
  final AuroraTimelineStatus status;

  /// A mark in place of that of the [status], such as an `AuroraWorkMark`.
  final Widget? mark;

  /// The state for a screen reader. Null reads the [status], except when it is done or there is a [mark]; an empty text
  /// reads nothing.
  final String? semanticStatus;
}

/// Events below each other along a line, such as the history of an order.
///
/// ```dart
/// const AuroraTimeline(
///   entries: [
///     AuroraTimelineEntry(title: Text('Packed'), time: Text('09:10')),
///     AuroraTimelineEntry(
///       title: Text('On its way'),
///       time: Text('11:42'),
///       status: AuroraTimelineStatus.current,
///     ),
///     AuroraTimelineEntry(
///       title: Text('Delivered'),
///       status: AuroraTimelineStatus.upcoming,
///     ),
///   ],
/// )
/// ```
///
/// {@category Containers}
class AuroraTimeline extends StatelessWidget {
  /// A timeline with [entries].
  const AuroraTimeline({super.key, required this.entries, this.style});

  /// The events, from the top.
  final List<AuroraTimelineEntry> entries;

  /// Its style, over [AuroraThemeData.timelineStyle]: the light and the background of the current mark, and the text of
  /// the titles.
  final AuroraStyle? style;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (i, entry) in entries.indexed)
        MergeSemantics(
          child: _entry(context, entry, isLast: i == entries.length - 1),
        ),
    ],
  );

  Widget _entry(
    BuildContext context,
    AuroraTimelineEntry entry, {
    required bool isLast,
  }) {
    final status = entry.status;
    final part = AuroraPart(
      context,
      [style, AuroraTheme.of(context).timelineStyle],
      {
        if (status == AuroraTimelineStatus.current) WidgetState.selected,
        if (status == AuroraTimelineStatus.error) WidgetState.error,
      },
    );
    final c = part.colors;
    final type = part.theme.textTheme;
    final title = part.text(
      type.bodyStrong,
      part.ink(status == AuroraTimelineStatus.upcoming ? c.inkMuted : c.ink),
    );
    final line =
        MediaQuery.textScalerOf(context).scale(title.fontSize!) * title.height!;
    final time = entry.time;
    final details = entry.details;
    final words = RawWidgetsLocalizations.of(context);
    final said =
        entry.semanticStatus ??
        switch (status) {
          _ when entry.mark != null => null,
          AuroraTimelineStatus.done => null,
          AuroraTimelineStatus.current => words.workStateLabel(
            RawWorkState.working,
          ),
          AuroraTimelineStatus.upcoming => words.workStateLabel(
            RawWorkState.waiting,
          ),
          AuroraTimelineStatus.error => words.workStateLabel(
            RawWorkState.failed,
          ),
        };
    return RawValueSemantics(
      value: said == '' ? null : said,
      child: _EntryLayout(
        rule: isLast ? null : c.rule,
        line: line,
        direction: part.direction,
        mark:
            entry.mark ??
            _mark(part, status, MediaQuery.textScalerOf(context).scale(20)),
        words: Padding(
          padding: EdgeInsets.only(bottom: isLast ? 0 : 22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DefaultTextStyle(style: title, child: entry.title),
              if (time != null)
                DefaultTextStyle(
                  style: type.secondary.copyWith(
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                  child: time,
                ),
              if (details != null)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: DefaultTextStyle(
                    style: type.body.copyWith(color: c.inkMuted),
                    child: details,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _mark(AuroraPart part, AuroraTimelineStatus status, double size) {
    final c = part.colors;
    final face = AuroraFace(
      fill: c.raised,
      hairline: 0.09,
      radius: size / 2,
      reach: 0,
    );
    final (shown, child) = switch (status) {
      AuroraTimelineStatus.done => (
        face,
        AuroraIcon(
          AuroraIcons.check,
          size: size * 0.6,
          weight: 2.2,
          color: c.inkMuted,
          applyTextScaling: false,
        ),
      ),
      AuroraTimelineStatus.current when part.isPlain => (
        face.copyWith(fill: c.ink, hairline: 0),
        _Dot(color: c.onInk, size: size * 0.35),
      ),
      AuroraTimelineStatus.current => (
        face.copyWith(
          fill: c.lit,
          hairline: 0.16,
          flare: AuroraFlare(width: 0.95, height: size * 0.75),
        ),
        _Dot(color: c.ink, size: size * 0.35),
      ),
      AuroraTimelineStatus.upcoming => (
        face.copyWith(fill: c.well, hairline: 0.16),
        null,
      ),
      AuroraTimelineStatus.error => (
        face.copyWith(edge: c.danger),
        AuroraIcon(
          AuroraIcons.close,
          size: size * 0.55,
          weight: 2.2,
          color: c.danger,
          applyTextScaling: false,
        ),
      ),
    };
    return part.surface(
      shown,
      child: SizedBox.square(
        dimension: size,
        child: Center(child: child),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('entries', entries.length))
      ..add(
        DiagnosticsProperty<AuroraStyle>('style', style, defaultValue: null),
      );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.color, required this.size});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    child: SizedBox.square(dimension: size),
  );
}

enum _Place { mark, words }

// A mark, the words beside it, and the line from under the mark to the next.
class _EntryLayout
    extends SlottedMultiChildRenderObjectWidget<_Place, RenderBox> {
  const _EntryLayout({
    required this.rule,
    required this.line,
    required this.direction,
    required this.mark,
    required this.words,
  });

  final Color? rule;
  // How high the first line of the words is.
  final double line;
  final TextDirection direction;
  final Widget mark, words;

  @override
  Iterable<_Place> get slots => _Place.values;

  @override
  Widget childForSlot(_Place slot) => switch (slot) {
    _Place.mark => mark,
    _Place.words => words,
  };

  @override
  _RenderEntry createRenderObject(BuildContext context) =>
      _RenderEntry(rule, line, direction);

  @override
  void updateRenderObject(BuildContext context, _RenderEntry entry) => entry
    ..rule = rule
    ..line = line
    ..direction = direction;
}

class _RenderEntry extends RenderBox
    with SlottedContainerRenderObjectMixin<_Place, RenderBox> {
  _RenderEntry(this._rule, this._line, this._direction);

  static const double _gap = 14, _air = 4;

  Color? _rule;
  set rule(Color? value) {
    if (value == _rule) return;
    _rule = value;
    markNeedsPaint();
  }

  double _line;
  set line(double value) {
    if (value == _line) return;
    _line = value;
    markNeedsLayout();
  }

  TextDirection _direction;
  set direction(TextDirection value) {
    if (value == _direction) return;
    _direction = value;
    markNeedsLayout();
  }

  RenderBox get _mark => childForSlot(_Place.mark)!;
  RenderBox get _words => childForSlot(_Place.words)!;

  @override
  Iterable<RenderBox> get children => [
    ?childForSlot(_Place.mark),
    ?childForSlot(_Place.words),
  ];

  // The mark and the first line of the words stand on one middle.
  ({Size size, Offset mark, Offset words}) _place(
    BoxConstraints constraints,
    ChildLayouter layout,
  ) {
    final wide = constraints.maxWidth;
    final mark = layout(_mark, BoxConstraints(maxWidth: wide));
    final room = math.max(0.0, wide - mark.width - _gap);
    final words = layout(
      _words,
      room.isFinite
          ? BoxConstraints.tightFor(width: room)
          : const BoxConstraints(),
    );
    final markTop = math.max(0.0, (_line - mark.height) / 2);
    final wordsTop = math.max(0.0, (mark.height - _line) / 2);
    final size = constraints.constrain(
      Size(
        mark.width + _gap + words.width,
        math.max(markTop + mark.height, wordsTop + words.height),
      ),
    );
    final rtl = _direction == TextDirection.rtl;
    return (
      size: size,
      mark: Offset(rtl ? size.width - mark.width : 0, markTop),
      words: Offset(
        rtl ? size.width - mark.width - _gap - words.width : mark.width + _gap,
        wordsTop,
      ),
    );
  }

  static Offset _at(RenderBox child) =>
      (child.parentData! as BoxParentData).offset;

  @override
  void performLayout() {
    final placed = _place(constraints, ChildLayoutHelper.layoutChild);
    size = placed.size;
    (_mark.parentData! as BoxParentData).offset = placed.mark;
    (_words.parentData! as BoxParentData).offset = placed.words;
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _place(constraints, ChildLayoutHelper.dryLayoutChild).size;

  @override
  double computeMinIntrinsicWidth(double height) =>
      _mark.getMinIntrinsicWidth(double.infinity) +
      _gap +
      _words.getMinIntrinsicWidth(double.infinity);

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _mark.getMaxIntrinsicWidth(double.infinity) +
      _gap +
      _words.getMaxIntrinsicWidth(double.infinity);

  double _high(double width) =>
      getDryLayout(BoxConstraints(maxWidth: width)).height;

  @override
  double computeMinIntrinsicHeight(double width) => _high(width);

  @override
  double computeMaxIntrinsicHeight(double width) => _high(width);

  @override
  void paint(PaintingContext context, Offset offset) {
    final mark = _at(_mark);
    if (_rule case final color?) {
      final x = mark.dx + _mark.size.width / 2;
      final from = mark.dy + _mark.size.height + _air;
      final to = size.height + mark.dy - _air;
      if (to > from) {
        context.canvas.drawRect(
          Rect.fromLTRB(x - 0.5, from, x + 0.5, to).shift(offset),
          Paint()..color = color,
        );
      }
    }
    context
      ..paintChild(_mark, offset + mark)
      ..paintChild(_words, offset + _at(_words));
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    for (final child in [_words, _mark]) {
      if (result.addWithPaintOffset(
        offset: _at(child),
        position: position,
        hitTest: (result, at) => child.hitTest(result, position: at),
      )) {
        return true;
      }
    }
    return false;
  }
}
