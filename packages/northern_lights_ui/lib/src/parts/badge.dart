import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../light/face.dart';
import '../light/surface.dart';
import '../theme/colors.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A number or a dot, alone or at the corner of [child].
///
/// ```dart
/// AuroraBadge(
///   label: '3',
///   semanticLabel: '3 unread messages',
///   child: AuroraIconButton(
///     icon: const AuroraIcon(AuroraIcons.bell),
///     semanticLabel: 'Messages',
///     onPressed: openMessages,
///   ),
/// )
/// ```
///
/// {@category Containers}
class AuroraBadge extends StatelessWidget {
  /// A badge that says [label], or a dot without one.
  const AuroraBadge({
    super.key,
    this.label,
    this.child,
    this.tone = AuroraTone.neutral,
    this.active = false,
    this.semanticLabel,
    this.style,
  }) : assert(!active || tone == AuroraTone.neutral, 'a tone is not lit');

  /// The number, as text; null shows a dot.
  final String? label;

  /// What it is at the corner of; null shows the badge alone.
  final Widget? child;

  /// What it means; it decides the colour.
  final AuroraTone tone;

  /// Whether it is lit, for something new or something that is running. Light only one at a time.
  final bool active;

  /// The name for a screen reader; null reads the [label]. A dot needs one to be read.
  final String? semanticLabel;

  /// Its style, over [AuroraThemeData.badgeStyle]: the light, the background, the text and the space inside.
  final AuroraStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = AuroraPart(context, [
      style,
      AuroraTheme.of(context).badgeStyle,
    ], const {});
    final words = label;
    final text = part.text(
      part.theme.textTheme.caption.copyWith(
        fontVariations: const [FontVariation.weight(600)],
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
      part.ink(_ink(part)),
    );
    final padding = part.padding(
      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
    );
    // Round for one figure, in large text too.
    final high = math.max<double>(
      20,
      MediaQuery.textScalerOf(context).scale(text.fontSize!) * text.height! +
          padding.vertical,
    );
    final badge = Semantics(
      label: semanticLabel ?? words,
      excludeSemantics: true,
      child: AuroraSurface(
        effects: part.effects,
        face: part.face(_face(part, radius: high / 2)),
        child: words == null
            ? const SizedBox.square(dimension: 9)
            : ConstrainedBox(
                constraints: BoxConstraints(minWidth: high, minHeight: high),
                child: Padding(
                  padding: padding,
                  child: Center(
                    widthFactor: 1,
                    heightFactor: 1,
                    child: Text(words, maxLines: 1, style: text),
                  ),
                ),
              ),
      ),
    );
    final host = child;
    if (host == null) return badge;
    return _OnCorner(
      direction: part.direction,
      isDot: words == null,
      badge: badge,
      child: host,
    );
  }

  AuroraFace _face(AuroraPart part, {required double radius}) {
    final c = part.colors;
    final face = AuroraFace(fill: c.ink, hairline: 0, radius: radius, reach: 0);
    if (active && !part.isPlain) {
      return face.copyWith(
        fill: c.lit,
        hairline: 0.16,
        flare: const AuroraFlare(width: 0.95, height: 14),
      );
    }
    return switch (tone) {
      // Without light a line round it tells it from the others.
      AuroraTone.neutral when active => face.copyWith(
        fill: c.raised,
        edge: c.ink,
      ),
      AuroraTone.neutral => face,
      // A dot has no words to take the colour.
      _ when label == null => face.copyWith(fill: tone.of(c)),
      AuroraTone.danger => face.copyWith(fill: c.raised, edge: c.danger),
      _ => face.copyWith(fill: c.raised, hairline: 0.16),
    };
  }

  Color _ink(AuroraPart part) {
    final c = part.colors;
    if (tone != AuroraTone.neutral) return tone.of(c);
    return active ? c.ink : c.onInk;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('label', label, defaultValue: null))
      ..add(EnumProperty<AuroraTone>('tone', tone))
      ..add(FlagProperty('active', value: active, ifTrue: 'active'))
      ..add(
        DiagnosticsProperty<AuroraStyle>('style', style, defaultValue: null),
      );
  }
}

enum _Slot { child, badge }

// The badge's middle a little inside the child's upper corner, at its reading
// end; a longer count grows outwards.
class _OnCorner extends SlottedMultiChildRenderObjectWidget<_Slot, RenderBox> {
  const _OnCorner({
    required this.direction,
    required this.isDot,
    required this.child,
    required this.badge,
  });

  final TextDirection direction;
  final bool isDot;
  final Widget child, badge;

  @override
  Iterable<_Slot> get slots => _Slot.values;

  @override
  Widget childForSlot(_Slot slot) => switch (slot) {
    _Slot.child => child,
    _Slot.badge => badge,
  };

  @override
  _RenderOnCorner createRenderObject(BuildContext context) =>
      _RenderOnCorner(direction, isDot: isDot);

  @override
  void updateRenderObject(BuildContext context, _RenderOnCorner renderObject) =>
      renderObject.set(direction, isDot: isDot);
}

class _RenderOnCorner extends RenderBox
    with SlottedContainerRenderObjectMixin<_Slot, RenderBox> {
  _RenderOnCorner(this._direction, {required this._isDot});

  TextDirection _direction;
  bool _isDot;

  void set(TextDirection direction, {required bool isDot}) {
    if (direction == _direction && isDot == _isDot) return;
    _direction = direction;
    _isDot = isDot;
    markNeedsLayout();
  }

  RenderBox get _child => childForSlot(_Slot.child)!;
  RenderBox get _badge => childForSlot(_Slot.badge)!;

  @override
  Iterable<RenderBox> get children => [
    ?childForSlot(_Slot.child),
    ?childForSlot(_Slot.badge),
  ];

  @override
  double computeMinIntrinsicWidth(double height) =>
      _child.getMinIntrinsicWidth(height);

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _child.getMaxIntrinsicWidth(height);

  @override
  double computeMinIntrinsicHeight(double width) =>
      _child.getMinIntrinsicHeight(width);

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _child.getMaxIntrinsicHeight(width);

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _child.getDryLayout(constraints);

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) =>
      _child.getDistanceToActualBaseline(baseline);

  @override
  void performLayout() {
    _child.layout(constraints, parentUsesSize: true);
    size = _child.size;
    _badge.layout(const BoxConstraints(), parentUsesSize: true);
    final badge = _badge.size;
    final inset = _isDot ? 5.0 : 3.0;
    // A round badge has its middle there; the rest of a long one goes out.
    final start = size.width - inset - badge.height / 2;
    (_badge.parentData! as BoxParentData).offset = Offset(
      _direction == TextDirection.ltr
          ? start
          : size.width - start - badge.width,
      inset - badge.height / 2,
    );
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    context
      ..paintChild(_child, offset)
      ..paintChild(
        _badge,
        offset + (_badge.parentData! as BoxParentData).offset,
      );
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      _child.hitTest(result, position: position);

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) {
    final at = (child.parentData! as BoxParentData).offset;
    transform.translateByDouble(at.dx, at.dy, 0, 1);
  }
}
