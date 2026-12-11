/// Studio's two containers: [StudioPanel], a module of brushed metal set in
/// the chassis (chrome), and [StudioDisplay], a recessed pane of glass that
/// content is read on.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'surface.dart';
import 'theme.dart';

/// A surface for controls.
/// A panel: a module of brushed anodised metal, flush with the chassis, its
/// top edge catching the light. Controls and legends stand on it; what
/// people read goes on a [StudioDisplay] set into it.
///
/// Reads [style]'s `fill`, `foreground` and `padding`, then
/// [StudioComponentThemes.panel].
///
/// ```dart
/// StudioPanel(child: Row(children: [StudioButton(Text('Mark'), onPressed: mark)]))
/// ```
class StudioPanel extends StatelessWidget {
  /// A panel round [child].
  const StudioPanel({super.key, required this.child, this.padding, this.style});

  /// What stands on it.
  final Widget child;

  /// Round [child]; 16 on every side when null.
  final EdgeInsetsGeometry? padding;

  /// Its style, over [StudioComponentThemes.panel].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `textStyle`, `depth` and `shadows`.
  final StudioStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final layered = RawStyleOf([style, theme.components.panel], const {});
    final cheeks = theme.panel.cheeks;
    final cheekWidth = cheeks == null ? 0.0 : theme.panel.cheekWidth;
    final panel = StudioSurface(
      decoration: layered.on(
        theme.colors.panelDecoration.copyWith(
          radius: StudioTheme.of(context).radiusPanel,
        ),
      ),
      child: Padding(
        padding: cheekWidth == 0
            ? (padding ??
                  layered.padding(Directionality.of(context)) ??
                  const EdgeInsets.all(StudioSpacing.regular))
            : (padding ??
                      layered.padding(Directionality.of(context)) ??
                      const EdgeInsets.all(StudioSpacing.regular))
                  .add(EdgeInsets.symmetric(horizontal: cheekWidth)),
        child: DefaultTextStyle.merge(
          style: layered.text(
            TextStyle(color: layered.foregroundColor ?? theme.colors.legend),
          ),
          child: StudioGroundScope(ground: StudioGround.plate, child: child),
        ),
      ),
    );
    if (cheeks == null) return panel;
    // Wood cheeks at the two ends, over the metal, inside its outline.
    return CustomPaint(
      foregroundPainter: _Cheeks(
        wood: cheeks,
        width: cheekWidth,
        radius: theme.radiusPanel,
        shadow: theme.colors.shadow,
      ),
      child: panel,
    );
  }
}

class _Cheeks extends CustomPainter {
  _Cheeks({
    required this.wood,
    required this.width,
    required this.radius,
    required this.shadow,
  });

  final Color wood;
  final double width;
  final double radius;
  final Color shadow;

  @override
  void paint(Canvas canvas, Size size) {
    final outline = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    canvas.save();
    canvas.clipRRect(outline);
    for (final left in [true, false]) {
      final rect = left
          ? Rect.fromLTWH(0, 0, width, size.height)
          : Rect.fromLTWH(size.width - width, 0, width, size.height);
      canvas.drawRect(
        rect,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [
              Color.lerp(wood, const Color(0xFFFFFFFF), left ? 0.08 : 0)!,
              wood,
              Color.lerp(wood, const Color(0xFF000000), left ? 0 : 0.12)!,
            ],
          ).createShader(rect),
      );
      // The grain: fine darker lines along the wood, waving gently.
      final grain = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8
        ..color = Color.lerp(
          wood,
          const Color(0xFF000000),
          0.35,
        )!.withValues(alpha: 0.5);
      for (var k = 1; k < 5; k++) {
        final x = rect.left + rect.width * k / 5;
        final path = Path()..moveTo(x, 0);
        for (var y = 0.0; y <= size.height; y += 6) {
          path.lineTo(x + 1.2 * math.sin(y / (9 + k * 3) + k), y);
        }
        canvas.drawPath(path, grain);
      }
      // The seam where the wood meets the metal.
      final seam = left ? rect.right : rect.left;
      canvas.drawLine(
        Offset(seam, 0),
        Offset(seam, size.height),
        Paint()
          ..strokeWidth = 1
          ..color = shadow.withValues(alpha: 0.45),
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Cheeks old) =>
      old.wood != wood ||
      old.width != width ||
      old.radius != radius ||
      old.shadow != shadow;
}

/// A card for content.
/// A display: a pane of glass set into the metal, shadow falling inside it
/// from its top edge. Content is read on it: an episode, a list, notes. Pale
/// in light mode and dark in dark mode; [readout] makes it a readout window's glass,
/// lit in the indicator's hue from behind in light mode and dark in dark mode.
///
/// With [onTap] it is pressable as a whole (a card): held, or with the
/// keyboard on it, the pane glows from inside its recess.
///
/// Reads [style]'s `fill`, `foreground`, `edge` (the edge) and `padding`,
/// then [StudioComponentThemes.display].
///
/// ```dart
/// StudioDisplay(child: Text(episode.notes))
/// ```
class StudioDisplay extends StatelessWidget {
  /// A pane round [child].
  const StudioDisplay({
    super.key,
    required this.child,
    this.padding,
    this.onTap,
    this.readout = false,
    this.semanticLabel,
    this.style,
  });

  /// What is read on it.
  final Widget child;

  /// Round [child]; 16 all round when null. A pane of rows passes its own
  /// (the rows bring their padding).
  final EdgeInsetsGeometry? padding;

  /// What a press does, when it is a card.
  final VoidCallback? onTap;

  /// Whether it is a readout window's glass: lit from behind in light mode, dark in
  /// dark mode.
  final bool readout;

  /// What a screen reader calls it when it is pressable.
  final String? semanticLabel;

  /// Its style, over [StudioComponentThemes.display].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `alignment`, `textStyle`,
  /// `mouseCursor`, `depth`, `shadows`, `motion`, `backgroundBuilder` and
  /// `foregroundBuilder`.
  final StudioStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    StudioDecoration faceIn(Set<WidgetState> states) {
      final layered = RawStyleOf([style, theme.components.display], states);
      final base = readout
          ? c.readoutDecoration.copyWith(
              radius: theme.radiusDisplay,
              foreground: c.onReadout,
            )
          : c.displayDecoration.copyWith(
              radius: StudioTheme.of(context).radiusDisplay,
            );
      final pressed = states.contains(WidgetState.pressed);
      final hovered = states.contains(WidgetState.hovered);
      final focused = states.contains(WidgetState.focused);
      return layered
          .on(base)
          .copyWith(
            // Held or with the keyboard on it the pane glows from inside
            // its recess; under a pointer, faintly.
            recessGlow: c.indicator.withValues(
              alpha: pressed
                  ? 0.8
                  : hovered
                  ? 0.3
                  : 0,
            ),
            // And the keyboard's light shows in the seam round it.
            focus: c.focusRing.withValues(alpha: focused ? 1 : 0),
          );
    }

    Widget content(Set<WidgetState> states) {
      final layered = RawStyleOf([style, theme.components.display], states);
      final face = faceIn(states);
      final body = Padding(
        padding:
            padding ??
            layered.padding(Directionality.of(context)) ??
            const EdgeInsets.all(StudioSpacing.regular),
        child: DefaultTextStyle.merge(
          style: layered.text(TextStyle(color: face.foreground)),
          child: StudioGroundScope(ground: StudioGround.glass, child: child),
        ),
      );
      return onTap == null
          ? StudioSurface(decoration: face, child: body)
          : AnimatedStudioSurface(
              style: layered,
              states: states,
              decoration: face,
              motion: StudioTheme.of(context).motion.lamp,
              child: body,
            );
    }

    if (onTap == null) return content(const {});
    return RawButton(
      onPressed: onTap,
      semanticLabel: semanticLabel,
      // Named, it is read by its name alone, not its name and then its words.
      excludeSemantics: semanticLabel != null,
      builder: (context, states, _) => content(states),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('readout', value: readout, ifTrue: 'readout'))
      ..add(
        FlagProperty('pressable', value: onTap != null, ifTrue: 'pressable'),
      );
  }
}
