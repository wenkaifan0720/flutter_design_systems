/// How Gloss paints a key with words (a gel or a pearl key) from its
/// states: for [GlossButton] and for a part whose own pressable holds a key
/// (a dialog's actions).
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'corners.dart';
import '../surface.dart';
import '../theme.dart';

/// A key's kind: pearl, jade gel, or letterpressed words.
enum GlossKeyKind {
  /// A pearl key.
  pearl,

  /// The jade gel key.
  gel,

  /// Words alone.
  text,
}

/// The part theme over a key of [kind] in [theme].
GlossStyle? glossKeyTheme(GlossThemeData theme, GlossKeyKind kind) =>
    switch (kind) {
      GlossKeyKind.pearl => theme.buttonStyle,
      GlossKeyKind.gel => theme.filledButtonStyle,
      GlossKeyKind.text => theme.textButtonStyle,
    };

/// The surface of a key of [kind] in [states]: gel (ruby when [destructive])
/// or pearl, [style] over its part theme.
///
/// [style] reads only `fill`, `foreground`, `edge` and `side`.
GlossSurfaceDecoration glossKeyDecoration(
  GlossThemeData theme,
  Set<WidgetState> states, {
  required GlossKeyKind kind,
  bool destructive = false,
  GlossStyle? style,
  GlossStyle? partStyle,
}) {
  final c = theme.colors;
  final layered = RawStyleOf([
    style,
    partStyle ?? glossKeyTheme(theme, kind),
  ], states);
  final disabled = states.contains(WidgetState.disabled);
  final pressed = states.contains(WidgetState.pressed);
  final focus = glossGlazeOf(c, states);
  if (disabled) {
    // Clouded, not lit: a gel key off keeps a faint cast of its gel, so
    // it still reads as the screen's action and apart from a pearl key.
    final rest = GlossSurfaceDecoration.pearl(c);
    final clouded = kind == GlossKeyKind.gel
        ? GlossSurfaceDecoration.lerp(
            rest,
            destructive
                ? GlossSurfaceDecoration.ruby(c)
                : GlossSurfaceDecoration.gel(c),
            0.2,
          )
        : rest;
    // By night a key off sinks halfway to the page, so it reads as off
    // beside a lit pearl and its clouded words still read on it.
    final night = c.brightness == Brightness.dark;
    Color dim(Color v) => night ? Color.lerp(v, c.page, 0.5)! : v;
    return clouded.copyWith(
      top: dim(clouded.top),
      middle: dim(clouded.middle),
      bottom: dim(clouded.bottom),
      foreground: layered.foregroundColor ?? c.textDisabled,
      edge: rest.edge,
      lens: night ? 0 : 0.25,
      lift: 0.3,
      glow: const Color(0x00000000),
    );
  }
  var face = switch (kind) {
    GlossKeyKind.gel =>
      destructive
          ? GlossSurfaceDecoration.ruby(c)
          : GlossSurfaceDecoration.gel(c),
    _ => _pearlKey(c, destructive: destructive),
  };
  final fill = layered.backgroundColor;
  if (fill != null) face = face.glazed(fill);
  final edge = layered.sideColor ?? layered.side?.color;
  return face.copyWith(
    foreground: layered.foregroundColor,
    edge: edge,
    travel: pressed ? 1 : 0,
    focus: focus,
  );
}

// A pearl key's face: its words ink, or ruby words on a key that destroys.
// Where ruby words can't read on the pearl (by night, on the moonlit
// pearl, where no rose both reads and stays rose) the pearl is smoked:
// its tones most of the way to the page's, so rose words read on it and it
// stays plainly a pearl beside the ruby gel, raised and lit from above as
// every pearl, with a pearl's lustre and not the gel's lens.
GlossSurfaceDecoration _pearlKey(GlossColors c, {required bool destructive}) {
  final pearl = GlossSurfaceDecoration.pearl(c);
  if (!destructive) return pearl.copyWith(foreground: c.text);
  if (c.brightness == Brightness.light) {
    return pearl.copyWith(foreground: c.danger);
  }
  Color smoked(Color tone) => Color.lerp(tone, c.page, 0.45)!;
  final top = smoked(pearl.top), middle = smoked(pearl.middle);
  return pearl.copyWith(
    top: top,
    middle: middle,
    bottom: smoked(pearl.bottom),
    foreground: c.danger == const GlossColors.dark().danger
        ? const Color(0xffff999c)
        : c.danger,
  );
}

/// A pearl or gel key of [kind] reading [label] (after [icon]), painted in
/// [states]; the pressable round it is the caller's.
///
/// [style] reads only `fill`, `foreground`, `iconColor`, `edge`, `side`,
/// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
/// `fixedSize`, `alignment`, `textStyle`, `iconSize`, `depth`, `shadows`,
/// `tapTargetSize` and `motion`.
Widget glossKeyPaint(
  BuildContext context,
  Set<WidgetState> states, {
  required GlossKeyKind kind,
  required Widget label,
  Widget? icon,
  bool destructive = false,
  GlossStyle? style,
  GlossStyle? partStyle,
}) {
  final theme = GlossTheme.of(context);
  final layered = RawStyleOf([
    style,
    partStyle ?? glossKeyTheme(theme, kind),
  ], states);
  final face = glossKeyDecoration(
    theme,
    states,
    kind: kind,
    destructive: destructive,
    style: style,
    partStyle: partStyle,
  );
  final padding =
      layered.padding(Directionality.of(context)) ??
      EdgeInsets.symmetric(horizontal: 22 + theme.density.paddingDelta);

  // At large text sizes a key's words take a second line and the key
  // grows round them, rather than losing their end.
  final large = MediaQuery.textScalerOf(context).scale(10) >= 15;
  final gel =
      kind == GlossKeyKind.gel && !states.contains(WidgetState.disabled);
  // The words take the face's own colour as it moves (white on gel),
  // read from the surface they stand on.
  final words = Builder(
    builder: (context) => DefaultTextStyle.merge(
      style: theme.textTheme.label
          .copyWith(
            color: DefaultTextStyle.of(context).style.color,
            shadows: gel
                ? [
                    Shadow(
                      color: face.edge.withValues(alpha: 0.45),
                      offset: const Offset(0, -1),
                    ),
                  ]
                : null,
          )
          .merge(layered.textStyle),
      maxLines: large ? 2 : 1,
      textAlign: TextAlign.center,
      // Two lines are as wide as the longer, so the glyph stays
      // beside the words, not at the key's far end.
      textWidthBasis: TextWidthBasis.longestLine,
      overflow: TextOverflow.ellipsis,
      child: RawLabel(capHeightFactor: theme.typeface.capHeight, child: label),
    ),
  );
  return RawTapTargetPadding(
    minSize: glossHitSize(context, layered),
    child: ConstrainedBox(
      constraints: glossConstraints(
        layered,
        minimum: Size(0, glossGrownHeight(context, theme.controlHeight)),
      ),
      child: AnimatedGlossSurface(
        motion: layered.motion,
        // An app's corners for the key (its style's `corners`, or a `shape`
        // as given), else the pill. Off the page (on a card, a sheet, in a
        // well) it is a dome in its host's glaze, casting no shadow.
        decoration: glossSeated(
          context,
          face.copyWith(
            shape: glossMould(layered, theme),
            side:
                layered.side ??
                (glossShapeStyle(layered).shape?.side == BorderSide.none
                    ? null
                    : glossShapeStyle(layered).shape?.side),
            depth: layered.depth,
            shadows: layered.shadows,
            corners: glossCornersOf(
              theme,
              layered,
              RawCorner.full,
              Directionality.of(context),
            ),
          ),
        ),
        child: Padding(
          padding: large
              ? padding +
                    const EdgeInsets.symmetric(vertical: GlossSpacing.small)
              : padding,
          // As tall as its words need (with the floor above): left
          // open, it would stretch to fill a bar's whole height.
          child: Align(
            alignment: layered.alignment ?? Alignment.center,
            widthFactor: 1,
            heightFactor: 1,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  IconTheme.merge(
                    data: IconThemeData(
                      size: layered.iconSize ?? 20,
                      color: layered.iconColor,
                    ),
                    child: icon,
                  ),
                  const SizedBox(width: GlossSpacing.small),
                ],
                Flexible(child: words),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
