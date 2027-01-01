import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// The status of a step.
///
/// {@category Navigation}
enum AntStepStatus {
  /// Not started yet.
  wait,

  /// In progress.
  process,

  /// Done.
  finish,

  /// Failed.
  error,
}

/// A step of an [AntSteps].
///
/// {@category Navigation}
@immutable
class AntStep {
  /// A step with [title].
  const AntStep({
    required this.title,
    this.description,
    this.icon,
    this.status,
  });

  /// The title.
  final String title;

  /// A text below the title.
  final String? description;

  /// The icon, instead of the number.
  final Widget? icon;

  /// The status. When null, the steps before the current one are done and those
  /// after it haven't started.
  final AntStepStatus? status;
}

/// The steps of a longer task, and which of them are done.
///
/// Without space for a row, they are one below the other.
///
/// ```dart
/// const AntSteps(
///   current: 1,
///   steps: [
///     AntStep(title: 'Account', description: 'Your name'),
///     AntStep(title: 'Studio', description: 'Its people'),
///     AntStep(title: 'Plan', description: 'What it costs'),
///   ],
/// )
/// ```
///
/// {@category Navigation}
class AntSteps extends StatelessWidget {
  /// A list of [steps].
  const AntSteps({
    super.key,
    required this.steps,
    required this.current,
    this.onChanged,
    this.direction = Axis.horizontal,
    this.titleBelow = false,
    this.small = false,
    this.style,
  });

  /// The steps, in order.
  final List<AntStep> steps;

  /// The index of the current step, from 0; the number of steps when all are
  /// done.
  final int current;

  /// Called with the index of a pressed step, other than the current one; null
  /// means they can't be pressed.
  final ValueChanged<int>? onChanged;

  /// Whether they are in a row or one below the other.
  final Axis direction;

  /// Whether the titles are below the numbers instead of beside them. In a row
  /// on a phone they always are.
  final bool titleBelow;

  /// Whether it is smaller; only on a desktop.
  final bool small;

  /// Its style, over [AntThemeData.stepsStyle].
  ///
  /// Uses only `foregroundColor` and `textStyle`, those of the titles, and
  /// `sideColor`, the colour of the lines.
  final AntStyle? style;

  AntStepStatus _statusOf(int i) =>
      steps[i].status ??
      (i < current
          ? AntStepStatus.finish
          : i == current
          ? AntStepStatus.process
          : AntStepStatus.wait);

  @override
  Widget build(BuildContext context) {
    final part = AntPart(context, [
      style,
      AntTheme.of(context).stepsStyle,
    ], const {});
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: direction == Axis.vertical
          ? _down(part)
          : LayoutBuilder(
              builder: (context, room) => !_fits(part, room.maxWidth)
                  ? _down(part)
                  : part.isMobile || titleBelow
                  ? _under(part)
                  : _beside(part),
            ),
    );
  }

  // Whether the names have room beside one another.
  bool _fits(AntPart part, double width) {
    final scale = MediaQuery.textScalerOf(part.context).scale(14) / 14;
    return part.isMobile || titleBelow
        ? width / steps.length >= 72 * scale
        : width >= 532 * math.max(1, scale) * math.max(1, steps.length / 4);
  }

  ({Color ink, Color note, Color rail}) _tones(AntPart part, int i) {
    final c = part.colors;
    final phone = part.isMobile;
    final after = i + 1 < steps.length ? _statusOf(i + 1) : null;
    final rail = after == AntStepStatus.error && !phone
        ? c.error.base
        : _statusOf(i) == AntStepStatus.finish
        ? c.primary.base
        : phone
        ? c.border
        : c.textQuaternary;
    return switch (_statusOf(i)) {
      AntStepStatus.wait => (
        ink: c.textTertiary,
        note: c.textTertiary,
        rail: rail,
      ),
      AntStepStatus.process => (
        ink: phone ? c.primary.base : c.text,
        note: phone ? c.textTertiary : c.text,
        rail: rail,
      ),
      AntStepStatus.finish => (ink: c.text, note: c.textTertiary, rail: rail),
      AntStepStatus.error => (
        ink: c.error.base,
        note: phone ? c.textTertiary : c.error.base,
        rail: rail,
      ),
    };
  }

  // A step says its name, what it is about and how far it has come; it can be
  // pressed where the app wants to hear of it.
  Widget _step(AntPart part, int i, Widget child) {
    final words = RawWidgetsLocalizations.of(part.context);
    final step = steps[i];
    final status = _statusOf(i);
    final state = switch (status) {
      AntStepStatus.finish => words.doneButtonLabel,
      AntStepStatus.error => words.workStateLabel(RawWorkState.failed),
      _ => null,
    };
    final label = [step.title, ?step.description].join('\n');
    final change = onChanged;
    final place = words.positionLabel(i + 1, steps.length);
    if (change == null) {
      return RawValueSemantics(
        container: true,
        label: label,
        value: state,
        hint: place,
        selected: i == current,
        excludeSemantics: true,
        child: child,
      );
    }
    return RawButton(
      onPressed: i == current ? () {} : () => change(i),
      semanticLabel: label,
      semanticValue: [?state, place].join(', '),
      semanticSelected: i == current,
      mouseCursor: i == current ? MouseCursor.defer : SystemMouseCursors.click,
      builder: (context, states, _) => AntSurface(
        face: AntFace(
          radius: part.corners.sm,
          focus: states.contains(WidgetState.focused),
          focusGap: 1,
        ),
        child: ExcludeSemantics(child: child),
      ),
    );
  }

  double _side(AntPart part) => part.isMobile
      ? 8
      : (small ? part.still.controlHeightSmall : part.still.controlHeight);

  Widget _mark(AntPart part, int i) {
    final c = part.colors;
    final side = _side(part);
    final status = _statusOf(i);
    final own = steps[i].icon;
    if (part.isMobile) {
      final tone = switch (status) {
        AntStepStatus.wait => c.border,
        AntStepStatus.error => c.error.base,
        _ => c.primary.base,
      };
      return own != null
          ? IconTheme.merge(
              data: IconThemeData(color: tone, size: 18),
              child: own,
            )
          : AntSurface(
              face: AntFace(fill: tone, radius: double.infinity),
              child: SizedBox.square(dimension: side),
            );
    }
    final (Color fill, Color ink) = switch (status) {
      AntStepStatus.wait => (c.fillTertiary, c.textSecondary),
      AntStepStatus.process => (c.primary.base, c.onSolid),
      AntStepStatus.finish => (c.primary.bg, c.primary.base),
      AntStepStatus.error => (c.error.base, c.onSolid),
    };
    final Widget sign;
    if (own != null) {
      sign = own;
    } else if (status == AntStepStatus.finish) {
      sign = const AntIcon(AntIcons.checkOutlined);
    } else if (status == AntStepStatus.error) {
      sign = const AntIcon(AntIcons.closeOutlined);
    } else {
      sign = Text(
        RawWidgetsLocalizations.of(part.context).formatDecimal(i + 1),
        textScaler: TextScaler.noScaling,
      );
    }
    final bare = own != null;
    final tone = bare
        ? switch (status) {
            AntStepStatus.wait => c.textTertiary,
            AntStepStatus.error => c.error.base,
            _ => c.primary.base,
          }
        : ink;
    return AntSurface(
      face: AntFace(
        fill: bare ? fill.withValues(alpha: 0) : fill,
        radius: double.infinity,
      ),
      duration: antSlow,
      child: SizedBox.square(
        dimension: side,
        child: Center(
          child: AntWords(
            style: part.type.base.copyWith(height: 1, color: tone),
            iconSize: bare ? 24 : 14,
            duration: antSlow,
            maxLines: 1,
            child: sign,
          ),
        ),
      ),
    );
  }

  TextStyle _titleStyle(AntPart part, Color ink) => part.text(
    part.isMobile
        ? part.type.small.copyWith(
            height: direction == Axis.vertical ? 1.5 : antOwnLine,
          )
        : small
        ? part.type.base
        : part.type.large,
    part.ink(ink),
  );

  TextStyle _noteStyle(AntPart part, Color ink) =>
      (part.isMobile
              ? part.type.small.copyWith(fontSize: 12, height: antOwnLine)
              : part.type.base)
          .copyWith(color: ink);

  Widget _rail(AntPart part, Color color) {
    final tone = part.look.sideColor ?? color;
    return AnimatedContainer(
      duration: rawReduceMotionOf(part.context) ? Duration.zero : antSlow,
      color: tone,
    );
  }

  Widget _beside(AntPart part) {
    final m = part.metrics;
    final gap = small ? m.xs : m.base;
    final side = _side(part);
    return _Grow(
      gap: small ? m.sm : m.base,
      direction: part.direction,
      children: [
        for (final (i, step) in steps.indexed)
          _step(part, i, () {
            final tones = _tones(part, i);
            final title = _titleStyle(part, tones.ink);
            final isLast = i == steps.length - 1;
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _mark(part, i),
                SizedBox(width: m.xs),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ConstrainedBox(
                        constraints: BoxConstraints(minHeight: side),
                        child: Row(
                          children: [
                            Flexible(
                              flex: isLast ? 1 : 0,
                              child: Text(step.title, style: title),
                            ),
                            if (!isLast) ...[
                              SizedBox(width: gap),
                              Expanded(
                                child: SizedBox(
                                  height: 1,
                                  child: _rail(part, tones.rail),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      if (step.description case final about?)
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 140),
                          child: Text(
                            about,
                            style: _noteStyle(part, tones.note),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            );
          }()),
      ],
    );
  }

  Widget _under(AntPart part) {
    final phone = part.isMobile;
    final side = phone ? 24.0 : _side(part);
    final space = phone ? 0.0 : _side(part) / 2 + 4;
    Widget half(int? i, {required bool atEnd}) => Expanded(
      child: i == null
          ? const SizedBox.shrink()
          : Padding(
              padding: EdgeInsetsDirectional.only(
                start: atEnd ? space : 0,
                end: atEnd ? 0 : space,
              ),
              child: SizedBox(
                height: 1,
                child: _rail(part, _tones(part, i).rail),
              ),
            ),
    );
    return Padding(
      padding: EdgeInsets.symmetric(vertical: phone ? 8 : 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (i, step) in steps.indexed)
            Expanded(
              child: _step(part, i, () {
                final tones = _tones(part, i);
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      height: side,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Row(
                            children: [
                              half(i == 0 ? null : i - 1, atEnd: false),
                              half(
                                i == steps.length - 1 ? null : i,
                                atEnd: true,
                              ),
                            ],
                          ),
                          _mark(part, i),
                        ],
                      ),
                    ),
                    SizedBox(height: phone ? 2 : part.metrics.sm),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: phone ? 8 : 4),
                      child: Text(
                        step.title,
                        textAlign: TextAlign.center,
                        style: _titleStyle(part, tones.ink),
                      ),
                    ),
                    if (step.description case final about?)
                      Padding(
                        padding: EdgeInsets.fromLTRB(
                          phone ? 8 : 4,
                          phone ? 4 : 0,
                          phone ? 8 : 4,
                          0,
                        ),
                        child: Text(
                          about,
                          textAlign: TextAlign.center,
                          style: _noteStyle(part, tones.note),
                        ),
                      ),
                  ],
                );
              }()),
            ),
        ],
      ),
    );
  }

  Widget _down(AntPart part) {
    final phone = part.isMobile;
    final side = phone ? 24.0 : _side(part);
    final m = part.metrics;
    return Padding(
      padding: phone
          ? const EdgeInsets.symmetric(horizontal: 16, vertical: 8)
          : EdgeInsets.zero,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, step) in steps.indexed)
            _step(part, i, () {
              final tones = _tones(part, i);
              final title = _titleStyle(part, tones.ink);
              final isLast = i == steps.length - 1;
              final line =
                  MediaQuery.textScalerOf(part.context).scale(title.fontSize!) *
                  title.height!;
              final head = phone ? line : math.max(side, line);
              return AntRailed(
                side: side,
                gap: phone ? 0 : m.base,
                line: head,
                // Under the disc and over the next one, or from dot to dot.
                railGap: phone ? -4 : 6,
                rail: isLast ? null : _rail(part, tones.rail),
                direction: part.direction,
                mark: _mark(part, i),
                child: Padding(
                  padding: EdgeInsets.only(
                    bottom: isLast ? 0 : (phone ? 24 : m.sm),
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: phone || isLast ? 0 : side * 1.5 - m.sm,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ConstrainedBox(
                          constraints: BoxConstraints(minHeight: head),
                          child: Align(
                            alignment: AlignmentDirectional.centerStart,
                            heightFactor: 1,
                            child: Text(step.title, style: title),
                          ),
                        ),
                        if (step.description case final about?)
                          Padding(
                            padding: EdgeInsets.only(top: phone ? 4 : 0),
                            child: Text(
                              about,
                              style: _noteStyle(part, tones.note),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              );
            }()),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('steps', steps.length))
      ..add(IntProperty('current', current))
      ..add(EnumProperty<Axis>('direction', direction))
      ..add(FlagProperty('small', value: small, ifTrue: 'small'))
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}

// As wide as each asks for, and what is left goes in equal shares to all but
// the last: so the lines between them are as long as one another.
class _Grow extends MultiChildRenderObjectWidget {
  const _Grow({
    required this.gap,
    required this.direction,
    required super.children,
  });

  final double gap;
  final TextDirection direction;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderGrow(gap, direction);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderGrow).aim(gap, direction);
}

class _GrowData extends ContainerBoxParentData<RenderBox> {}

class _RenderGrow extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _GrowData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _GrowData> {
  _RenderGrow(this._gap, this._direction);

  double _gap;
  TextDirection _direction;

  void aim(double gap, TextDirection direction) {
    if (gap == _gap && direction == _direction) return;
    _gap = gap;
    _direction = direction;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _GrowData) child.parentData = _GrowData();
  }

  List<double> _widths(double room) {
    final asked = [
      for (final child in getChildrenAsList())
        child.getMaxIntrinsicWidth(double.infinity).ceilToDouble(),
    ];
    final free =
        room -
        asked.fold(0.0, (sum, width) => sum + width) -
        _gap * (asked.length - 1);
    if (!room.isFinite) return asked;
    if (free >= 0) {
      final share = asked.length < 2 ? 0.0 : free / (asked.length - 1);
      return [
        for (final (i, width) in asked.indexed)
          i == asked.length - 1 && asked.length > 1 ? width : width + share,
      ];
    }
    final even = (room - _gap * (asked.length - 1)) / asked.length;
    return [for (final _ in asked) math.max(0, even)];
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      computeMaxIntrinsicWidth(height);

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _widths(double.infinity).fold(0.0, (sum, width) => sum + width) +
      _gap * math.max(0, childCount - 1);

  @override
  double computeMinIntrinsicHeight(double width) =>
      computeMaxIntrinsicHeight(width);

  @override
  double computeMaxIntrinsicHeight(double width) {
    var high = 0.0;
    for (final (i, child) in getChildrenAsList().indexed) {
      high = math.max(high, child.getMaxIntrinsicHeight(_widths(width)[i]));
    }
    return high;
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final widths = _widths(constraints.maxWidth);
    var high = 0.0;
    for (final (i, child) in getChildrenAsList().indexed) {
      high = math.max(
        high,
        child.getDryLayout(BoxConstraints.tightFor(width: widths[i])).height,
      );
    }
    return constraints.constrain(
      Size(
        widths.fold(0.0, (sum, width) => sum + width) +
            _gap * math.max(0, childCount - 1),
        high,
      ),
    );
  }

  @override
  void performLayout() {
    final widths = _widths(constraints.maxWidth);
    final children = getChildrenAsList();
    var high = 0.0;
    for (final (i, child) in children.indexed) {
      child.layout(
        BoxConstraints.tightFor(width: widths[i]),
        parentUsesSize: true,
      );
      high = math.max(high, child.size.height);
    }
    final wide =
        widths.fold(0.0, (sum, width) => sum + width) +
        _gap * math.max(0, childCount - 1);
    size = constraints.constrain(Size(wide, high));
    var at = 0.0;
    for (final child in children) {
      final x = _direction == TextDirection.ltr
          ? at
          : size.width - at - child.size.width;
      (child.parentData! as _GrowData).offset = Offset(x, 0);
      at += child.size.width + _gap;
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);
}

/// The children of an [AntRailed].
enum AntRailSlot {
  /// The mark.
  mark,

  /// The content.
  words,

  /// The line below the mark.
  rail,
}

/// A mark beside [child], with a line from it down to the next one.
class AntRailed
    extends SlottedMultiChildRenderObjectWidget<AntRailSlot, RenderBox> {
  /// [mark] beside [child].
  const AntRailed({
    super.key,
    required this.side,
    required this.gap,
    required this.line,
    required this.railGap,
    this.railWidth = 1,
    required this.direction,
    required this.mark,
    required this.rail,
    required this.child,
  });

  /// The width of the marks.
  final double side;

  /// The space between the mark and [child].
  final double gap;

  /// The height of the first line of [child], which the mark is centred on.
  final double line;

  /// The space between a mark and the line.
  final double railGap;

  /// The thickness of the line.
  final double railWidth;

  /// The reading direction.
  final TextDirection direction;

  /// The mark.
  final Widget mark;

  /// The line; null for none.
  final Widget? rail;

  /// The content.
  final Widget child;

  @override
  Iterable<AntRailSlot> get slots => AntRailSlot.values;

  @override
  Widget? childForSlot(AntRailSlot slot) => switch (slot) {
    AntRailSlot.mark => mark,
    AntRailSlot.words => child,
    AntRailSlot.rail => rail,
  };

  @override
  SlottedContainerRenderObjectMixin<AntRailSlot, RenderBox> createRenderObject(
    BuildContext context,
  ) => _RenderRailed()..of(this);

  @override
  void updateRenderObject(
    BuildContext context,
    covariant SlottedContainerRenderObjectMixin<AntRailSlot, RenderBox>
    renderObject,
  ) => (renderObject as _RenderRailed)
    ..of(this)
    ..markNeedsLayout();
}

class _RenderRailed extends RenderBox
    with SlottedContainerRenderObjectMixin<AntRailSlot, RenderBox> {
  double side = 0, gap = 0, line = 0, railGap = 0, railWidth = 1;
  TextDirection direction = TextDirection.ltr;

  void of(AntRailed widget) {
    side = widget.side;
    gap = widget.gap;
    line = widget.line;
    railGap = widget.railGap;
    railWidth = widget.railWidth;
    direction = widget.direction;
  }

  RenderBox get _words => childForSlot(AntRailSlot.words)!;

  double get _start => side + gap;

  @override
  Iterable<RenderBox> get children => [
    ?childForSlot(AntRailSlot.rail),
    ?childForSlot(AntRailSlot.mark),
    ?childForSlot(AntRailSlot.words),
  ];

  @override
  double computeMinIntrinsicWidth(double height) =>
      _start + _words.getMinIntrinsicWidth(height);

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _start + _words.getMaxIntrinsicWidth(height);

  @override
  double computeMinIntrinsicHeight(double width) =>
      _words.getMinIntrinsicHeight(math.max(0, width - _start));

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _words.getMaxIntrinsicHeight(math.max(0, width - _start));

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final size = _words.getDryLayout(_inside(constraints));
    return constraints.constrain(Size(size.width + _start, size.height));
  }

  BoxConstraints _inside(BoxConstraints room) => BoxConstraints(
    minWidth: math.max(0, room.minWidth - _start),
    maxWidth: math.max(0, room.maxWidth - _start),
  );

  @override
  void performLayout() {
    final words = _words..layout(_inside(constraints), parentUsesSize: true);
    size = constraints.constrain(
      Size(words.size.width + _start, words.size.height),
    );
    void put(RenderBox child, Offset at) {
      final x = direction == TextDirection.ltr
          ? at.dx
          : size.width - at.dx - child.size.width;
      (child.parentData! as BoxParentData).offset = Offset(x, at.dy);
    }

    put(words, Offset(_start, 0));
    final mark = childForSlot(AntRailSlot.mark)!
      ..layout(const BoxConstraints(), parentUsesSize: true);
    final top = (line - mark.size.height) / 2;
    put(mark, Offset((side - mark.size.width) / 2, top));
    final from = top + mark.size.height + railGap;
    // To the next one's mark, which stands as this one does.
    final to = size.height + top - railGap;
    final rail = childForSlot(AntRailSlot.rail);
    if (rail != null) {
      rail.layout(
        BoxConstraints.tight(Size(railWidth, math.max(0, to - from))),
        parentUsesSize: true,
      );
      put(rail, Offset((side - railWidth) / 2, from));
    }
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    for (final child in children) {
      context.paintChild(
        child,
        (child.parentData! as BoxParentData).offset + offset,
      );
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    for (final child in children.toList().reversed) {
      final at = (child.parentData! as BoxParentData).offset;
      if (result.addWithPaintOffset(
        offset: at,
        position: position,
        hitTest: (result, position) =>
            child.hitTest(result, position: position),
      )) {
        return true;
      }
    }
    return false;
  }
}
