import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../../chrome_metrics.dart';
import '../../parts/cut.dart';
import '../../parts/dim.dart';
import '../../parts/face.dart';
import '../../parts/styled.dart';
import '../../theme.dart';
import '../pressable/pressable.dart';

/// How large a [FrostedIconButton] stands, a step of the theme's
/// [FrostedControlHeights] at its density: [regular] is the medium disc of a
/// top bar (back, the bell, its glyph 18), [small] the small one of a sheet's
/// head (close, its glyph 16), a search's clear and a month's steps, [large]
/// the large one. [diameter] is the step at standard density in the look's
/// own scale.
enum FrostedIconButtonSize {
  /// The medium disc of a top bar (44 at standard density), its glyph 18.
  regular(44, FrostedChromeMetrics.roundGlyph),

  /// The small disc of a sheet's head (32 at standard density), its glyph 16.
  small(
    FrostedChromeMetrics.roundButtonSmall,
    FrostedChromeMetrics.roundGlyphSmall,
  ),

  /// The large disc (48 at standard density).
  large(FrostedChromeMetrics.stepper, FrostedChromeMetrics.roundGlyph);

  const FrostedIconButtonSize(this.diameter, this.glyph);

  /// How wide the disc is at standard density in the look's own scale; the
  /// disc stands at the theme's step ([FrostedControlHeights]) at its density.
  final double diameter;

  /// The glyph's size.
  final double glyph;

  /// The disc's diameter at [context]: this step of the theme's
  /// [FrostedControlHeights] at its density.
  double of(BuildContext context) {
    final t = FrostedTheme.of(context);
    final steps = t.controlHeights.atDensity(t.density);
    return switch (this) {
      regular => steps.medium,
      small => steps.small,
      large => steps.large,
    };
  }
}

/// A round button of the brighter glass wearing one glyph in the text colour, its rim
/// of light along the top and its hairline edge: back, close, the bell. A
/// screen reader hears it as a button named [semanticLabel]; a null [onPressed] draws
/// it at the disabled share and inert. A toggle (bold, a favourite) says
/// whether it is on through [selected]: on, the disc stays glass, a little
/// clearer, with a dot printed under its glyph; null is a plain act. It lays
/// out at its disc and takes taps over the platform's touch target round it.
///
/// ```dart
/// FrostedIconButton(Icon(FrostedGlyphs.chevronLeft), semanticLabel: 'Back to Home', onPressed: () => Navigator.of(context).maybePop())
/// ```
class FrostedIconButton extends StatelessWidget {
  /// Creates a [FrostedIconButton].
  const FrostedIconButton(
    this.icon, {
    required this.semanticLabel,
    this.onPressed,
    this.selected,
    this.size = FrostedIconButtonSize.regular,
    this.badge = false,
    this.style,
    this.focusNode,
    this.autofocus = false,
    super.key,
  });

  /// The glyph, from the Lucide set the system draws with.
  final Widget icon;

  /// What a screen reader says.
  final String semanticLabel;

  /// What a press does; null draws the button inert.
  final VoidCallback? onPressed;

  /// {@macro frosted.focusNode}
  final FocusNode? focusNode;

  /// {@macro frosted.autofocus}
  final bool autofocus;

  /// Whether a toggle is on; null for a plain act.
  final bool? selected;

  /// How large the disc stands.
  final FrostedIconButtonSize size;

  /// Whether the dot of something unread stands at its top right (the bell
  /// with unread notifications).
  final bool badge;

  /// This icon button's own style, over
  /// `FrostedThemeData.components.iconButton`: its fill, foreground (the
  /// glyph), edge colour or a whole side (drawn inside the disc in place of
  /// the hairline ring outside it), overlay, shape, minimum size and icon
  /// size, each per state (selected while [selected] is true).
  ///
  /// ```dart
  /// FrostedIconButton(
  ///   Icon(FrostedGlyphs.bell),
  ///   semanticLabel: 'Notifications',
  ///   onPressed: open,
  ///   style: const FrostedStyle(
  ///     shape: WidgetStatePropertyAll(
  ///       RoundedRectangleBorder(
  ///         borderRadius: BorderRadius.all(Radius.circular(12)),
  ///       ),
  ///     ),
  ///   ),
  /// )
  /// ```
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `iconSize`, `depth` and `shadows`.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.frostedTheme;
    final layers = FrostedStyleLayers(
      style,
      t.components.iconButton,
      const <WidgetState>{},
      t,
    );
    final d =
        (layers.sizeConstraints?.constrain(Size.square(size.of(context))) ??
                Size.square(size.of(context)))
            .shortestSide;
    final cut = layers.cut(FrostedCorners.full);
    return FrostedPressable(
      focusNode: focusNode,
      autofocus: autofocus,
      onPressed: onPressed,
      semanticLabel: semanticLabel,
      // A toggle button: a button, selected while on, as Flutter's
      // `IconButton(isSelected:)` says it.
      selected: selected,
      radius: FrostedStyleLayers.radiusOf(cut, d, d / 2),
      shape: cut,
      builder: (context, states, _) => frostedIconButtonSurface(
        context,
        icon,
        states: states,
        enabled: onPressed != null,
        size: size,
        selected: selected,
        badge: badge,
        style: style,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('icon', icon))
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(DiagnosticsProperty<bool>('selected', selected, defaultValue: null))
      ..add(
        EnumProperty<FrostedIconButtonSize>(
          'size',
          size,
          defaultValue: FrostedIconButtonSize.regular,
        ),
      )
      ..add(FlagProperty('badge', value: badge, ifTrue: 'badge'))
      ..add(
        DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
      );
  }
}

/// An icon button's disc as [FrostedIconButton] draws it in [states], with
/// no press of its own: for a part whose behaviour presses it (a number
/// field's steps). A [diameter] draws the disc at that size instead of
/// [size]'s, the glyph keeping [size]'s. Kept back from the package's barrel.
///
/// [style] reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
/// `borderRadius`, `corners`, `minimumSize`, `maximumSize`, `fixedSize`,
/// `iconSize`, `depth` and `shadows`.
Widget frostedIconButtonSurface(
  BuildContext context,
  Widget icon, {
  required Set<WidgetState> states,
  required bool enabled,
  FrostedIconButtonSize size = FrostedIconButtonSize.regular,
  double? diameter,
  bool? selected,
  bool badge = false,
  FrostedStyle? style,
}) {
  final t = context.frostedTheme;
  final layers = FrostedStyleLayers(
    style,
    t.components.iconButton,
    const <WidgetState>{},
    t,
  );
  // The disc at the style's size, else the size's own (or the row's).
  final look = Size.square(diameter ?? size.of(context));
  final box = layers.sizeConstraints?.constrain(look) ?? look;
  final d = box.shortestSide;
  final s = layers.at(states);
  final on = selected ?? false;
  final cut = s.cut(FrostedCorners.full);
  final fill = s.fill;
  final side = s.side;
  final (edge, edges) = side == null
      ? (null, EdgeInsets.zero)
      : s.edgeOf(null, FrostedStrokes.regular);
  Widget disc = SizedBox.fromSize(
    size: box,
    // A disc of glass; on, it stays glass, a little clearer, with a dot
    // printed under its glyph, never a fill of ink.
    child: FrostedGlass(
      material: FrostedMaterial.pane,
      radius: BorderRadius.circular(d / 2),
      shape: cut,
      color: fill,
      overlayColor: s.overlay ?? (on ? t.glass.tint : null),
      edge: edge,
      edges: edges,
      sheen: t.glass.rim,
      // The disc is its box: its edge a ring inside it, never one
      // outside that stands it a pixel wider than the buttons beside it.
      ring: side == null ? (s.edge ?? t.glass.edge) : null,
      shadows: s.lift(const <BoxShadow>[]),
      child: Stack(
        alignment: Alignment.center,
        children: [
          _cutForDot(
            badge,
            Directionality.of(context) == TextDirection.rtl,
            d,
            s.iconSize ?? size.glyph,
            IconTheme.merge(
              data: IconThemeData(
                size: s.iconSize ?? size.glyph,
                color: s.foreground ?? t.colorScheme.textPrimary,
              ),
              child: icon,
            ),
          ),
          // On: a 5 dot in the glyph's ink, centred in the room under it.
          Positioned(
            bottom: ((d - (s.iconSize ?? size.glyph)) / 2 - 5) / 2,
            child: FrostedFade(
              opacity: on ? 1 : 0,
              child: SizedBox.square(
                dimension: 5,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: s.foreground ?? t.colorScheme.textPrimary,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
  disc = s.sized(disc);
  if (badge) {
    disc = Stack(
      clipBehavior: Clip.none,
      children: [
        disc,
        const PositionedDirectional(
          top: FrostedChromeMetrics.bellDotTop,
          end: FrostedChromeMetrics.bellDotRight,
          child: FrostedBadgeDot(),
        ),
      ],
    );
  }
  disc = FrostedDim(off: !enabled, child: disc);
  return disc;
}

/// The glyph of a round [diameter] across, its [glyph] box centred, cut clear
/// of the bell's dot (top 9, 10 in from the end: the right, or the left when
/// [rtl]) by the dot's ring when [badge].
Widget _cutForDot(
  bool badge,
  bool rtl,
  double diameter,
  double glyph,
  Widget icon,
) {
  if (!badge) return icon;
  const r = FrostedChromeMetrics.bellDot / 2;
  final inset = (diameter - glyph) / 2;
  // The dot's centre in the glyph's box.
  final fromLeft = diameter - FrostedChromeMetrics.bellDotRight - r - inset;
  final centre = Offset(
    rtl ? glyph - fromLeft : fromLeft,
    FrostedChromeMetrics.bellDotTop + r - inset,
  );
  return ClipPath(
    clipper: FrostedCutClipper(
      (_) => Path()
        ..addOval(
          Rect.fromCircle(
            center: centre,
            radius: r + FrostedChromeMetrics.bellDotRing,
          ),
        ),
      centre,
    ),
    child: icon,
  );
}

/// The dot of something unread: 7 across in the coral; the bell's unread mark.
/// Whatever it stands over is cut clear of it by 2 (a gap is cut, never
/// painted), as the bell's glyph is.
///
/// ```dart
/// FrostedBadgeDot()
/// ```
class FrostedBadgeDot extends StatelessWidget {
  /// Creates a [FrostedBadgeDot].
  const FrostedBadgeDot({this.style, super.key});

  /// This part's style, over the theme's `components.mark`: a plate
  /// round the part, its text and glyphs ([FrostedStyled]).
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth` and `shadows`.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled(
    layers: [style, FrostedTheme.of(context).components.mark],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.frostedTheme;
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: FrostedChromeMetrics.bellDot,
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: t.colorScheme.unreadDot,
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
  }
}
