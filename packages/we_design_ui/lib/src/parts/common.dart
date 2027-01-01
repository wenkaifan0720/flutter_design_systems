import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/colors.dart';
import '../theme/device.dart';
import '../theme/shape.dart';
import '../theme/style.dart';
import '../theme/text_theme.dart';
import '../theme/theme.dart';

// What every part shares. Not exported.

/// The curve of most changes.
const Curve weEase = Curves.ease;

/// 300 ms, for a sheet or a toast.
const Duration weSlow = Duration(milliseconds: 300);

/// 200 ms, for a page or something small.
const Duration weQuick = Duration(milliseconds: 200);

/// The space at both sides of a row and of a page.
const double weSide = 16;

/// The thickness of a line.
const double weLine = 0.5;

/// The opacity of a disabled check mark or slider.
const double weOffShare = 0.3;

/// Reads the theme, the style and the states for one component.
class WePart {
  /// Reads [layers] in [states]; the first style wins.
  WePart(BuildContext context, List<WeStyle?> layers, this.states)
    : theme = WeTheme.of(context),
      look = RawStyleOf(layers, states),
      direction = Directionality.of(context);

  /// The current states.
  final Set<WidgetState> states;

  /// The theme.
  final WeThemeData theme;

  /// The style for the current states.
  final RawStyleOf look;

  /// The reading direction.
  final TextDirection direction;

  /// The colours.
  WeColors get colors => theme.colors;

  /// The text styles.
  WeTextTheme get type => theme.textTheme;

  /// The corners of the theme.
  WeCorners get corners => theme.corners;

  /// Whether the pointer is over it.
  bool get isHovered => states.contains(WidgetState.hovered);

  /// Whether it is pressed.
  bool get isPressed => states.contains(WidgetState.pressed);

  /// Whether the pointer is over it or it is pressed, unless it is disabled.
  bool get isOver => !isDisabled && (isHovered || isPressed);

  /// Whether it has the keyboard's focus.
  bool get isFocused => states.contains(WidgetState.focused);

  /// Whether it is disabled.
  bool get isDisabled => states.contains(WidgetState.disabled);

  /// Whether it has an error.
  bool get isError => states.contains(WidgetState.error);

  /// Whether it has the sizes for a computer.
  bool get isDesktop => theme.device == WeDevice.desktop;

  /// The height of a button.
  double get height => isDesktop ? 40 : 48;

  /// The height of a small button, a chip and a segmented button.
  double get smallHeight => isDesktop ? 28 : 32;

  /// The height of a row with one line and of a field.
  double get rowHeight => isDesktop ? 44 : 56;

  /// The height of a row of a menu.
  double get menuHeight => isDesktop ? 36 : 48;

  /// The height of the head of a table.
  double get headHeight => isDesktop ? 36 : 44;

  /// The space above and below the words of a field.
  double get fieldRoom => isDesktop ? 12 : 16;

  /// The space above and below what is in a row.
  double get rowRoom => isDesktop ? 8 : 12;

  /// The space above and below the words of a small button or a chip.
  double get smallRoom => isDesktop ? 5 : 6;

  /// The size of an icon in a row.
  double get iconSize => isDesktop ? 20 : 24;

  /// The colour over it under the pointer or while it is pressed; otherwise
  /// null.
  Color? get veil => isDisabled
      ? null
      : isPressed
      ? colors.line
      : isHovered
      ? colors.hover
      : null;

  /// The same for a filled button.
  Color? get mask => isDisabled
      ? null
      : isPressed
      ? colors.mask
      : isHovered
      ? colors.hover
      : null;

  /// [color] with [veil] over it.
  Color over(Color color) => switch (veil) {
    final veil? => Color.alphaBlend(veil, color),
    _ => color,
  };

  /// [own] with only the `side` and the `shadows` of the style.
  WeFace rimmed(WeFace own) =>
      own.copyWith(rim: look.side, shadows: look.shadows);

  /// [own] with the values of the style. With [rim] also its `side` and
  /// `shadows`.
  WeFace face(WeFace own, {bool rim = true}) {
    final face = own.copyWith(
      fill: look.backgroundColor,
      line: look.sideColor,
      corners: look.borderRadius?.resolve(direction),
      focus: isFocused && !isDisabled ? true : null,
    );
    return rim ? rimmed(face) : face;
  }

  /// The colour of the text: the one of the style, or [own], or a pale one when
  /// it is disabled.
  Color ink(Color own) =>
      look.foregroundColor ?? (isDisabled ? colors.inkOff : own);

  /// The colour of an icon: the one of the style, or [own], or a pale one when
  /// it is disabled.
  Color iconInk(Color own) =>
      look.iconColor ??
      look.foregroundColor ??
      (isDisabled ? colors.inkOff : own);

  /// The text style: [own] with the one of the style over it, in [ink].
  TextStyle text(TextStyle own, Color ink) =>
      own.merge(look.textStyle).copyWith(color: ink);

  /// The padding: the one of the style, or [own].
  EdgeInsets padding(EdgeInsetsGeometry own) =>
      look.padding(direction) ?? own.resolve(direction);

  /// The mouse cursor of the style; null for the default one.
  static MouseCursor? cursor(List<WeStyle?> layers, {bool enabled = true}) =>
      RawStyleOf(layers, {if (!enabled) WidgetState.disabled}).mouseCursor;

  /// A box that looks like [own] with the values of the style over it. [rim] is
  /// as in [face].
  Widget surface(
    WeFace own, {
    Duration duration = Duration.zero,
    bool rim = true,
    Widget? child,
  }) => WeSurface(
    face: face(own, rim: rim),
    duration: duration,
    child: child,
  );
}

/// The background of the selected tab.
Color weActive(WeColors colors) =>
    colors.isDark ? const Color(0xFF373737) : const Color(0xFFECECEC);

/// A thin line between two things.
class WeHairline extends StatelessWidget {
  /// A line in [color].
  const WeHairline({
    super.key,
    this.color,
    this.direction = Axis.horizontal,
    this.inset = EdgeInsetsDirectional.zero,
  });

  /// The colour; [WeColors.line] when null.
  final Color? color;

  /// Whether the line is horizontal or vertical.
  final Axis direction;

  /// The space before and after the line.
  final EdgeInsetsGeometry inset;

  @override
  Widget build(BuildContext context) => Padding(
    padding: inset,
    // As long as its place, and nothing where that has no end.
    child: LimitedBox(
      maxWidth: direction == Axis.horizontal ? 0 : double.infinity,
      maxHeight: direction == Axis.vertical ? 0 : double.infinity,
      child: ColoredBox(
        color: color ?? WeTheme.of(context).colors.line,
        child: ConstrainedBox(
          constraints: BoxConstraints.expand(
            width: direction == Axis.vertical ? weLine : null,
            height: direction == Axis.horizontal ? weLine : null,
          ),
        ),
      ),
    ),
  );
}

/// [child] with text in [style], and icons in [icon] or the colour of the text.
Widget weWords(
  Widget child, {
  required TextStyle style,
  Color? icon,
  double? iconSize,
  int? maxLines,
  TextAlign? textAlign,
}) => IconTheme.merge(
  data: IconThemeData(color: icon ?? style.color, size: iconSize),
  child: DefaultTextStyle(
    style: style,
    maxLines: maxLines,
    textAlign: textAlign,
    overflow: maxLines == null ? TextOverflow.clip : TextOverflow.ellipsis,
    child: child,
  ),
);

/// Gives a component the least area that can be pressed.
class WePressable extends StatelessWidget {
  /// Gives [child] an area that is large enough to press.
  const WePressable({
    super.key,
    this.minSize,
    this.alignment = AlignmentDirectional.center,
    required this.child,
  });

  /// The least size of the area; the app's when null.
  final Size? minSize;

  /// Where [child] is in a larger area.
  final AlignmentGeometry alignment;

  /// The component.
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      RawTapTargetPadding(minSize: minSize, alignment: alignment, child: child);
}

/// Makes the area taller in which a low component can be pressed. A press above
/// or below it counts as one on its edge.
class WeReach extends SingleChildRenderObjectWidget {
  /// Makes [child] easier to press.
  const WeReach({super.key, required Widget super.child});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderReach(RawTapTargets.of(context).sizeOn().height);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderReach).least = RawTapTargets.of(context)
          .sizeOn()
          .height;
}

class _RenderReach extends RenderShiftedBox {
  _RenderReach(this._least) : super(null);

  double _least;
  set least(double value) {
    if (value == _least) return;
    _least = value;
    markNeedsLayout();
  }

  Size _round(Size part, BoxConstraints constraints) =>
      constraints.constrain(Size(part.width, math.max(part.height, _least)));

  @override
  double computeMinIntrinsicHeight(double width) =>
      math.max(_least, super.computeMinIntrinsicHeight(width));

  @override
  double computeMaxIntrinsicHeight(double width) =>
      math.max(_least, super.computeMaxIntrinsicHeight(width));

  @override
  Size computeDryLayout(BoxConstraints constraints) => _round(
    child!.getDryLayout(constraints.copyWith(minHeight: 0)),
    constraints,
  );

  @override
  void performLayout() {
    final part = child!
      ..layout(constraints.copyWith(minHeight: 0), parentUsesSize: true);
    size = _round(part.size, constraints);
    (part.parentData! as BoxParentData).offset = Offset(
      0,
      (size.height - part.size.height) / 2,
    );
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    final part = child!;
    final over = (part.parentData! as BoxParentData).offset.dy;
    final place = Offset(
      position.dx,
      (position.dy - over).clamp(0, math.max(0, part.size.height - 0.1)),
    );
    return result.addWithRawTransform(
      transform: MatrixUtils.forceToPoint(place),
      position: place,
      hitTest: (result, _) => part.hitTest(result, position: place),
    );
  }
}

/// The least height of the content of a dialog or a sheet, so that a field in
/// it stays visible.
double weFieldRoom(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(40) + 40;

/// [layers] as one style for something inside the component, without
/// background, border, corners, shadows, padding and `minimumSize`.
WeStyle weInnerStyle(List<WeStyle?> layers) =>
    weItemStyle(RawStyle.layered(layers))!;

/// [style] for the rows or items of a component, without background, border,
/// corners, shadows, padding and `minimumSize`.
WeStyle? weItemStyle(WeStyle? style) => style?.copyWith(
  backgroundColor: const WidgetStatePropertyAll(null),
  sideColor: const WidgetStatePropertyAll(null),
  borderRadius: const WidgetStatePropertyAll(null),
  padding: const WidgetStatePropertyAll(null),
  minimumSize: const WidgetStatePropertyAll(null),
  side: const WidgetStatePropertyAll(null),
  shadows: const WidgetStatePropertyAll(null),
);

/// [style], from a theme, without `side` and `shadows`, for a button without a
/// box.
WeStyle? weBoxlessStyle(WeStyle? style) => style?.copyWith(
  side: const WidgetStatePropertyAll(null),
  shadows: const WidgetStatePropertyAll(null),
);

/// The height of a field with one line.
double weFieldHeight(BuildContext context, WePart part) {
  final words = part.theme.textTheme.body;
  return math.max(
    part.rowHeight,
    MediaQuery.textScalerOf(context).scale(words.fontSize!) * words.height! +
        part.fieldRoom * 2,
  );
}
