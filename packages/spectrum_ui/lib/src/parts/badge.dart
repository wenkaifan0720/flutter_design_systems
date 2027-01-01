import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/palette.dart';
import '../theme/scale.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'tone.dart';

/// How a [SpectrumBadge] shows its colour.
///
/// {@category Feedback}
enum SpectrumBadgeFill {
  /// Filled with the colour.
  bold,

  /// On a pale background of the colour.
  subtle,

  /// With a border in the colour.
  outline,
}

/// A small label in a colour, for a status ([tone]) or a category ([hue]).
///
/// ```dart
/// const SpectrumBadge(
///   tone: SpectrumTone.positive,
///   child: Text('Approved'),
/// )
/// ```
///
/// {@category Feedback}
class SpectrumBadge extends StatelessWidget {
  /// A badge with [child].
  const SpectrumBadge({
    super.key,
    required this.child,
    this.icon,
    this.tone = SpectrumTone.neutral,
    this.hue,
    this.fillStyle = SpectrumBadgeFill.bold,
    this.size = SpectrumSize.s,
    this.style,
  });

  /// The label.
  final Widget child;

  /// An icon before the label.
  final Widget? icon;

  /// The status, which sets the colour.
  final SpectrumTone tone;

  /// A colour for a category, instead of [tone].
  final SpectrumHue? hue;

  /// How it shows its colour.
  final SpectrumBadgeFill fillStyle;

  /// The size.
  final SpectrumSize size;

  /// Its style, over [SpectrumThemeData.badgeStyle].
  final SpectrumStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = SpectrumPart(
      context,
      [style, SpectrumTheme.of(context).badgeStyle],
      const {},
      size: size,
    );
    final c = part.colors;
    final own = hue;
    final bold = fillStyle == SpectrumBadgeFill.bold;
    final ink = part.ink(
      !bold
          ? c.gray[1000]
          : own == null
          ? tone.onFill
          : spectrumBlackOn(own)
          ? const Color(0xFF000000)
          : const Color(0xFFFFFFFF),
    );
    final sign = icon;
    final room = part.edge + 2;
    return part.surface(
      SpectrumFace(
        fill: switch (fillStyle) {
          SpectrumBadgeFill.bold => own == null ? tone.fill(c) : c.fillOf(own),
          SpectrumBadgeFill.subtle =>
            own == null ? tone.subtle(c) : c.subtle(c.palette[own]),
          SpectrumBadgeFill.outline => c.layer2,
        },
        line: fillStyle == SpectrumBadgeFill.outline
            ? own == null
                  ? tone.mark(c)
                  : c.markOf(own)
            : null,
        lineWidth: 2,
        radius: part.radius,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: part.look.minimumSize?.height ?? part.heightOf(context),
          minWidth: part.look.minimumSize?.width ?? part.height,
        ),
        child: Padding(
          padding: part.padding(
            EdgeInsetsDirectional.only(
              start: sign == null ? room : room - part.iconInset,
              end: room,
            ),
          ),
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: SpectrumWords(
              style: part.text(part.words, ink),
              icon: part.iconInk(ink),
              iconSize: part.look.iconSize ?? part.line,
              child: sign == null
                  ? child
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: part.gap,
                      children: [
                        sign,
                        Flexible(child: child),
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
      ..add(EnumProperty<SpectrumTone>('tone', tone, defaultValue: null))
      ..add(EnumProperty<SpectrumHue>('hue', hue, defaultValue: null))
      ..add(EnumProperty<SpectrumSize>('size', size, defaultValue: null))
      ..add(
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}

/// A small number on the corner of an icon, such as how many messages are new,
/// or only a dot.
///
/// A number above 99 is shown as "99+". There is no badge when the number is 0.
///
/// ```dart
/// SpectrumActionButton.icon(
///   onPressed: openNews,
///   semanticLabel: 'News, 3 new',
///   icon: const SpectrumNotificationBadge(
///     count: 3,
///     child: SpectrumIcon(SpectrumIcons.bell),
///   ),
/// )
/// ```
///
/// {@category Feedback}
class SpectrumNotificationBadge extends StatelessWidget {
  /// A badge with [count], or a dot.
  const SpectrumNotificationBadge({
    super.key,
    this.count,
    this.child,
    this.size = SpectrumSize.m,
    this.semanticLabel,
    this.style,
  });

  /// The number; null shows a dot.
  final int? count;

  /// The widget below the badge; null shows only the badge.
  final Widget? child;

  /// The size of the button that it belongs to.
  final SpectrumSize size;

  /// The name for a screen reader; the number when null.
  final String? semanticLabel;

  /// Its style, over [SpectrumThemeData.badgeStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor` and `textStyle`.
  final SpectrumStyle? style;

  @override
  Widget build(BuildContext context) {
    final host = child;
    final many = count;
    if (many != null && many <= 0) return host ?? const SizedBox();
    final part = SpectrumPart(
      context,
      [style, SpectrumTheme.of(context).badgeStyle],
      const {},
      size: size,
    );
    final words = many == null
        ? null
        : many > 99
        ? '99+'
        : RawWidgetsLocalizations.of(context).formatDecimal(many);
    // It grows with the text, but not on an icon that doesn't.
    final scaler =
        host == null || (IconTheme.of(context).applyTextScaling ?? false)
        ? MediaQuery.textScalerOf(context)
        : TextScaler.noScaling;
    final height = scaler.scale(
      part.px(switch (size) {
        SpectrumSize.l => 16,
        SpectrumSize.xl => 18,
        _ => 12,
      }),
    );
    final type = switch (size) {
      SpectrumSize.l => part.type.ui.s,
      SpectrumSize.xl => part.type.ui.m,
      _ => part.type.ui.xs,
    };
    final badge = Semantics(
      label: semanticLabel ?? words,
      excludeSemantics: true,
      child: SpectrumSurface(
        face: SpectrumFace(
          fill:
              part.look.backgroundColor ?? part.colors.fill(part.colors.accent),
          radius: double.infinity,
        ),
        child: words == null
            ? SizedBox.square(dimension: part.px(8))
            : ConstrainedBox(
                constraints: BoxConstraints(
                  minWidth: height,
                  minHeight: height,
                  maxHeight: height,
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: words.length == 1 ? 0 : height * 3 / 8,
                  ),
                  child: Center(
                    widthFactor: 1,
                    child: Text(
                      words,
                      maxLines: 1,
                      textScaler: scaler,
                      style: part
                          .text(type, part.ink(const Color(0xFFFFFFFF)))
                          .copyWith(height: 1),
                    ),
                  ),
                ),
              ),
      ),
    );
    if (host == null) return badge;
    return _OnCorner(
      direction: part.direction,
      // The badge's start is this far before the end of the icon, its top this
      // far over it.
      inset: words == null ? part.px(6) : scaler.scale(part.px(7)),
      rise: words == null ? part.px(2) : scaler.scale(part.px(4)),
      badge: badge,
      child: host,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('count', count, defaultValue: null))
      ..add(EnumProperty<SpectrumSize>('size', size, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}

enum _Slot { child, badge }

// The badge over the child's upper corner at its reading end; a longer count
// grows outwards.
class _OnCorner extends SlottedMultiChildRenderObjectWidget<_Slot, RenderBox> {
  const _OnCorner({
    required this.direction,
    required this.inset,
    required this.rise,
    required this.child,
    required this.badge,
  });

  final TextDirection direction;
  final double inset, rise;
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
      _RenderOnCorner(direction, inset, rise);

  @override
  void updateRenderObject(BuildContext context, _RenderOnCorner renderObject) =>
      renderObject.set(direction, inset, rise);
}

class _RenderOnCorner extends RenderBox
    with SlottedContainerRenderObjectMixin<_Slot, RenderBox> {
  _RenderOnCorner(this._direction, this._inset, this._rise);

  TextDirection _direction;
  double _inset, _rise;

  void set(TextDirection direction, double inset, double rise) {
    if (direction == _direction && inset == _inset && rise == _rise) return;
    _direction = direction;
    _inset = inset;
    _rise = rise;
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
    final start = size.width - _inset;
    (_badge.parentData! as BoxParentData).offset = Offset(
      _direction == TextDirection.ltr
          ? start
          : size.width - start - badge.width,
      -_rise,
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
