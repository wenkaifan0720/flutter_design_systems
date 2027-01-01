import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../surface/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// The status of a [SpectrumTimelineEntry].
///
/// {@category Containers}
enum SpectrumTimelineStatus {
  /// It is done, with a check mark.
  done,

  /// It is happening now, in the accent colour.
  current,

  /// It is still to come, with an empty circle.
  upcoming,

  /// It went wrong, in red.
  error,
}

/// An event in a [SpectrumTimeline].
///
/// {@category Containers}
@immutable
class SpectrumTimelineEntry {
  /// An event with [title].
  const SpectrumTimelineEntry({
    required this.title,
    this.time,
    this.details,
    this.status = SpectrumTimelineStatus.done,
    this.mark,
    this.semanticStatus,
  });

  /// The title.
  final Widget title;

  /// The time or the date.
  final Widget? time;

  /// A text below the time.
  final Widget? details;

  /// The status, which sets the mark.
  final SpectrumTimelineStatus status;

  /// Shown instead of the mark of its [status], such as a [SpectrumWorkMark].
  final Widget? mark;

  /// The status for a screen reader. When null, it is said in the app's
  /// language, unless the event is done or has its own [mark]; an empty text
  /// says nothing.
  final String? semanticStatus;
}

/// A list of events in the order of time, such as the history of an order.
///
/// ```dart
/// const SpectrumTimeline(
///   entries: [
///     SpectrumTimelineEntry(title: Text('Packed'), time: Text('09:10')),
///     SpectrumTimelineEntry(
///       title: Text('On its way'),
///       time: Text('11:42'),
///       status: SpectrumTimelineStatus.current,
///     ),
///     SpectrumTimelineEntry(
///       title: Text('Delivered'),
///       status: SpectrumTimelineStatus.upcoming,
///     ),
///   ],
/// )
/// ```
///
/// {@category Containers}
class SpectrumTimeline extends StatelessWidget {
  /// A list of [entries].
  const SpectrumTimeline({super.key, required this.entries, this.style});

  /// The events, from top to bottom.
  final List<SpectrumTimelineEntry> entries;

  /// Its style, over [SpectrumThemeData.timelineStyle].
  ///
  /// Uses only `foregroundColor` and `textStyle`, for the titles, and
  /// `backgroundColor`, `sideColor`, `side`, `borderRadius` and `shadows`, for
  /// the marks.
  final SpectrumStyle? style;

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
    SpectrumTimelineEntry entry, {
    required bool isLast,
  }) {
    final status = entry.status;
    final part = SpectrumPart(
      context,
      [style, SpectrumTheme.of(context).timelineStyle],
      {
        if (status == SpectrumTimelineStatus.current) WidgetState.selected,
        if (status == SpectrumTimelineStatus.error) WidgetState.error,
      },
    );
    final c = part.colors;
    final type = part.type;
    final title = part.text(
      type.title.s,
      part.ink(status == SpectrumTimelineStatus.upcoming ? c.subdued : c.body),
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
          SpectrumTimelineStatus.done => null,
          SpectrumTimelineStatus.current => words.workStateLabel(
            RawWorkState.working,
          ),
          SpectrumTimelineStatus.upcoming => words.workStateLabel(
            RawWorkState.waiting,
          ),
          SpectrumTimelineStatus.error => words.workStateLabel(
            RawWorkState.failed,
          ),
        };
    return RawValueSemantics(
      value: said == '' ? null : said,
      child: _EntryLayout(
        rule: isLast ? null : c.gray[200],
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
                  style: type.ui.s.copyWith(
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                  child: time,
                ),
              if (details != null)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: DefaultTextStyle(
                    style: type.body.s.copyWith(color: c.subdued),
                    child: details,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _mark(SpectrumPart part, SpectrumTimelineStatus status, double size) {
    final c = part.colors;
    final face = SpectrumFace(
      fill: c.fill(c.positive),
      radius: double.infinity,
    );
    const white = Color(0xFFFFFFFF);
    final (shown, child) = switch (status) {
      SpectrumTimelineStatus.done => (
        face,
        SpectrumIcon(
          SpectrumIcons.checkmark,
          size: size * 0.6,
          color: white,
          applyTextScaling: false,
        ),
      ),
      SpectrumTimelineStatus.current => (
        face.copyWith(fill: c.fill(c.accent)),
        _Dot(color: white, size: size * 0.35),
      ),
      SpectrumTimelineStatus.upcoming => (
        face.copyWith(
          fill: c.gray[100].withValues(alpha: 0),
          line: c.gray[500],
          lineWidth: 2,
        ),
        null,
      ),
      SpectrumTimelineStatus.error => (
        face.copyWith(fill: c.fill(c.negative)),
        SpectrumIcon(
          SpectrumIcons.close,
          size: size * 0.55,
          color: white,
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
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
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
