import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme.dart';
import 'corners.dart';

/// Applies the layout and decoration of a part with a single outer body.
/// A part keeps its own layout when the app leaves the slots empty.
Widget glossPartBody(
  BuildContext context,
  RawStyleOf style,
  WidgetBuilder builder, {
  bool decorate = true,
  bool pad = true,
  bool size = true,
  bool typography = true,
  bool interactive = false,
}) {
  if (style.layers.every((s) => s == null || s.isEmpty)) {
    return builder(context);
  }
  final text = style.textStyle;
  final theme = GlossTheme.of(context);
  final type = theme.textTheme;
  Widget child;
  if (typography && text != null) {
    final textTheme = type.copyWith(
      display: type.display.merge(text),
      headline: type.headline.merge(text),
      title: type.title.merge(text),
      body: type.body.merge(text),
      label: type.label.merge(text),
      secondary: type.secondary.merge(text),
      caption: type.caption.merge(text),
    );
    child = GlossTheme(
      data: theme.copyWith(textTheme: textTheme),
      child: Builder(builder: builder),
    );
  } else {
    child = builder(context);
  }
  final direction = Directionality.of(context);
  if (typography) {
    if (style.textStyle != null || style.foregroundColor != null) {
      child = DefaultTextStyle.merge(
        style: TextStyle(color: style.foregroundColor).merge(style.textStyle),
        child: child,
      );
    }
    if (style.iconSize != null || style.iconColor != null) {
      child = IconTheme.merge(
        data: IconThemeData(size: style.iconSize, color: style.iconColor),
        child: child,
      );
    }
  }
  final padding = pad ? style.padding(direction) : null;
  if (padding != null) child = Padding(padding: padding, child: child);
  if (style.alignment != null) {
    child = Align(
      alignment: style.alignment!,
      widthFactor: 1,
      heightFactor: 1,
      child: child,
    );
  }
  if (decorate) {
    final selected = glossShapeStyle(style);
    final corners = glossCornersOf(
      GlossTheme.of(context),
      style,
      RawCorner.medium,
      TextDirection.ltr,
    );
    final shape =
        selected.shape ??
        RoundedRectangleBorder(
          borderRadius:
              selected.borderRadius ??
              (direction == TextDirection.ltr || corners == null
                  ? corners ?? BorderRadius.zero
                  : BorderRadius.only(
                      topLeft: corners.topRight,
                      topRight: corners.topLeft,
                      bottomLeft: corners.bottomRight,
                      bottomRight: corners.bottomLeft,
                    )),
        );
    final border =
        style.side ??
        (style.sideColor != null
            ? BorderSide(color: style.sideColor!)
            : shape.side);
    final shadows =
        style.shadows ??
        (style.depth == null || style.depth! <= 0
            ? null
            : [
                BoxShadow(
                  color: GlossTheme.of(context).colors.shadow
                      .withValues(alpha: .22),
                  blurRadius: style.depth! * 2,
                  offset: Offset(0, style.depth!),
                ),
              ]);
    if (selected.shape != null ||
        selected.corners != null ||
        selected.borderRadius != null ||
        border != BorderSide.none) {
      child = ClipPath(
        clipper: ShapeBorderClipper(shape: shape, textDirection: direction),
        child: child,
      );
    }
    if (style.backgroundColor != null || shadows != null) {
      child = DecoratedBox(
        decoration: ShapeDecoration(
          shape: shape.copyWith(side: BorderSide.none),
          color: style.backgroundColor,
          shadows: shadows,
        ),
        child: child,
      );
    }
    if (border != BorderSide.none) {
      child = DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: ShapeDecoration(shape: shape.copyWith(side: border)),
        child: child,
      );
    }
  }
  if (size &&
      (style.fixedSize != null ||
          style.minimumSize != null ||
          style.maximumSize != null)) {
    child = ConstrainedBox(constraints: glossConstraints(style), child: child);
  }
  if (style.mouseCursor != null) {
    child = MouseRegion(cursor: style.mouseCursor!, child: child);
  }
  if (interactive && (style.tapTargetSize != null || style.fixedSize != null)) {
    final target = glossHitSize(context, style);
    child = ConstrainedBox(
      constraints: BoxConstraints(
        minWidth: target.width,
        minHeight: target.height,
      ),
      child: Center(widthFactor: 1, heightFactor: 1, child: child),
    );
  }
  return child;
}
