import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawButton, RawSwipeActionsSemantics;

import 'card_shape.dart';
import 'concentric.dart';
import 'faint.dart';
import 'glass.dart';
import 'ground.dart';
import 'hover.dart';
import 'ring.dart';
import 'run.dart';
import 'sizes.dart';
import 'tones.dart';

// The colour of a list's card, which a card shares.
const _fill = Tones(
  Color(0xFFFFFFFF),
  Color(0xFF1C1C1E),
  Color(0xFFFFFFFF),
  Color(0xFF242426),
);

/// Content on a plain card: the colour of a list's card, corners of 26 points that ease into its sides, and a soft shadow under it.
///
/// No glass: a card holds what is read. One with [onPressed] opens something, as a card of a place opens the place: a faint wash of the
/// ink comes under a pointer on a desktop and a deeper one while it is pressed, Enter and Space press it, and the keyboard's ring goes round it. A
/// screen reader hears its words as one button, or [semanticLabel] in their place. Its [child] is clipped to its corners, so a photograph
/// can reach its edge.
///
/// ```dart
/// GlassCard(
///   onPressed: () => openTrail(trail),
///   child: Row(
///     spacing: 14,
///     children: [
///       ClipRRect(borderRadius: BorderRadius.circular(14), child: Image.asset('ridge.jpg', width: 64, height: 64, fit: BoxFit.cover)),
///       const Expanded(child: Text('Ridge path')),
///     ],
///   ),
/// )
/// ```
class GlassCard extends StatefulWidget {
  /// Creates a card around [child].
  const GlassCard({
    super.key,
    required this.child,
    this.onPressed,
    this.enabled = true,
    this.padding,
    this.shape,
    this.shadow = true,
    this.semanticLabel,
    this.brightness,
    this.focusNode,
    this.autofocus = false,
  });

  /// What it holds.
  final Widget child;

  /// Called after a tap, Enter or Space; the card is a button when it is set, and only a surface when it is null.
  final VoidCallback? onPressed;

  /// Whether it can be used: its content at half its strength when not, and it takes no press.
  final bool enabled;

  /// The room between its edge and [child]; 16 all round when null, and 12 with a Mac's sizes ([GlassSizes]).
  final EdgeInsetsGeometry? padding;

  /// Its outline; corners of 26 points when null, and of 12 with a Mac's sizes ([GlassSizes]).
  final GlassShape? shape;

  /// Whether the soft shadow lies under it. Without it the card looks as a [GlassListSection]'s does, to stand among them.
  final bool shadow;

  /// What a screen reader says for a card that presses, in place of its words.
  final String? semanticLabel;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// {@macro design.autofocus}
  final bool autofocus;

  @override
  State<GlassCard> createState() => _GlassCardState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'))
      ..add(FlagProperty('shadow', value: shadow, ifFalse: 'no shadow'))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

class _GlassCardState extends State<GlassCard>
    with TickerProviderStateMixin, Hovers {
  Set<WidgetState> _states = const {};

  void _changed(Set<WidgetState> states) {
    follow(states);
    if (!setEquals(states, _states)) setState(() => _states = {...states});
  }

  Widget _face(BuildContext context) {
    final own = GlassShape.rounded(Sizes.of(context).corner);
    return placed(
      widget.shape ?? own,
      without: own,
      builder: (shape) => _drawn(context, CardShape(shape)),
    );
  }

  Widget _drawn(BuildContext context, CardShape shape) {
    final calm = Moves.of(context) == Moves.none,
        presses = widget.onPressed != null,
        desk = GlassSizes.isDesktopOf(context);
    final own =
            (widget.brightness ?? MediaQuery.platformBrightnessOf(context)) ==
            Brightness.dark,
        more = GlassScope.highContrastOf(context);
    final content = ShapeCut(
      shape: shape,
      child: ShapeHolder(
        shape: shape,
        child: Padding(
          padding: widget.padding ?? EdgeInsets.all(desk ? 12 : 16),
          child: Ground(
            color:
                macCard(context, own ? 1 : 0) ??
                _fill.at(own ? 1 : 0, more ? 1 : 0),
            child: Faint(off: !widget.enabled, child: widget.child),
          ),
        ),
      ),
    );
    return TonesChange(
      brightness: widget.brightness,
      builder: (context, dark, strong) {
        final surface = _Surface(
          shape,
          macCard(context, dark) ?? _fill.at(dark, strong),
          widget.shadow,
        );
        if (!presses) return CustomPaint(painter: surface, child: content);
        final ink = pageInk(context).at(dark, strong);
        return Ring(
          shown: _states.contains(WidgetState.focused),
          shape: shape,
          child: Eased(
            to: _states.contains(WidgetState.pressed) ? 1 : 0,
            seconds: calm ? 0 : .1,
            curve: Curves.easeOut,
            builder: (context, press, child) => AnimatedBuilder(
              animation: hover,
              // A wash of the ink over all it holds: .04 under a pointer, .06 more while pressed.
              builder: (context, child) => CustomPaint(
                painter: surface,
                foregroundPainter: _Wash(
                  shape,
                  ink.withValues(alpha: .04 * hover.value + .06 * press),
                ),
                child: child,
              ),
              child: child,
            ),
            child: content,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final press = widget.onPressed;
    if (press == null) {
      return Semantics(
        container: true,
        child: RawSwipeActionsSemantics(child: _face(context)),
      );
    }
    return RawButton(
      onPressed: widget.enabled ? press : null,
      semanticLabel: widget.semanticLabel,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      onStatesChanged: _changed,
      // Named, its words are not read beside the name.
      excludeSemantics: widget.semanticLabel != null,
      builder: (context, states, _) => _face(context),
    );
  }
}

// The card and, unless it goes without, the soft shadow under it.
class _Surface extends CustomPainter {
  const _Surface(this.shape, this.fill, this.shadow);
  final CardShape shape;
  final Color fill;
  final bool shadow;

  // A soft shadow of our own design: 13 % black, 6 down, blurred by 18.
  static const _shadow = Color(0x22000000), _drop = Offset(0, 6), _blur = 18.0;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size, outline = shape.path(rect);
    if (shadow) {
      // Of a rounded box, for whose blur the renderer has a shader of its own: that of another outline takes it passes in every frame. In a blur
      // no one tells the corners apart.
      canvas.drawRRect(
        shape.cornersOn(size).toRRect(rect.shift(_drop)).scaleRadii(),
        Paint()
          ..color = _shadow
          ..maskFilter = MaskFilter.blur(
            BlurStyle.normal,
            Shadow.convertRadiusToSigma(_blur),
          ),
      );
    }
    canvas.drawPath(outline, Paint()..color = fill);
  }

  @override
  bool shouldRepaint(_Surface old) =>
      old.shape != shape || old.fill != fill || old.shadow != shadow;
}

class _Wash extends CustomPainter {
  const _Wash(this.shape, this.color);
  final CardShape shape;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (color.a > 0) {
      canvas.drawPath(shape.path(Offset.zero & size), Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(_Wash old) => old.shape != shape || old.color != color;
}
