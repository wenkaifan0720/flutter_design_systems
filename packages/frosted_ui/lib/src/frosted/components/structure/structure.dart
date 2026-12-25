/// Frosted's structure: the frosted glass tile every surface stands on
/// ([FrostedCard] in its surfaces, headed by a [FrostedCardHeader]), a section's
/// head on the canvas ([FrostedSectionHeader]), the list row and what it holds
/// ([FrostedListTile], [FrostedRowEnd], [FrostedNote]), the groups and month
/// dividers that hold rows ([FrostedRowGroup], [FrostedMonthDivider]), a
/// record's facts ([FrostedDescriptionList], [FrostedKeyValue]), a sheet's
/// [FrostedSuggestion], what is new ([FrostedNoteHero]), the warm
/// [FrostedNudge] and the cold [FrostedBanner], each at the look's own values.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../glyphs.dart';

import '../../chrome_metrics.dart';
import '../../localizations.dart';
import '../../parts/css_gradient.dart';
import '../../parts/css_shadow.dart';
import '../../parts/dim.dart';
import '../../parts/ellipse.dart';
import '../../parts/face.dart';
import '../../parts/flush_end.dart';
import '../../parts/row_height.dart';
import '../../parts/row_line.dart';
import '../../parts/styled.dart';
import '../../theme.dart';
import '../pressable/pressable.dart';
import 'list_section.dart';
import '../../parts/words.dart';

// --- metrics the stylesheet sets that chrome_metrics.dart has no name for --

// metric: .timeline .row + .row::before { left: 19.5px; top: -6px; height:
// 12px; width: 1px; background: rgba(21,21,45,.18) } the spine between two
// date blocks, down the blocks' centre line.
const double _timelineStart = 19.5;
const double _timelineTop = -6;
const double _timelineHeight = 12;
const double _timelineInk = 0.18;

// metric: .visits i { width: 10px; height: 10px } one visit's dot.

// metric: .link { gap: 2px } between a link's words and its glyph.
const double _linkGap = 2;

// metric: the stylesheet's fills that are alphas of white or of the ink, not
// roles: .rows--mark .row.this (white .7), .goal-card--ghost (white .45 over
// ink .08), .suggest (white .7), .browse-c (white .5), .ticket (white .58 in
// a white .85 ring; its chip white .7), .banner (white .86), .nudge (warn .13
// in warn .26; --ok in moneyIn .2) and .rec-hero's tint when no hue is given
// (ink .04).
const double _markFill = 0.7;
const double _ghostFill = 0.45;
const double _ghostRing = 0.08;
const double _suggestFill = 0.7;
const double _bannerFill = 0.86;
const double _nudgeFill = 0.13;
const double _nudgeRing = 0.26;
const double _nudgeOkRing = 0.2;
const double _recordTint = 0.04;

// --- the faces -------------------------------------------------------------

/// How a card is drawn (kept back from the barrel: [FrostedCard] names its
/// surfaces by constructor, and the parts that hold a surface of their own draw it
/// with [FrostedVariantCard]): [plain] the glass with its light along the top;
/// [rim] the spectrum rim 1px along the top instead; [record] the rim over a
/// tint of the hue from the top start corner; [hero] the rim over a tint from
/// the top centre, its content centred; [account] the glass washed from the top
/// end corner; [insight] the hue's tint down the glass in its own edge; [ghost]
/// the faint white of something not yet real; [list] the glass with the rows'
/// space top and bottom.
enum FrostedCardVariant {
  /// The glass with its light along the top.
  plain,

  /// The spectrum rim, 1 along the top, in place of the light.
  rim,

  /// The rim over the hue's tint from the top start corner.
  record,

  /// The rim over the hue's tint from the top centre, the content centred.
  hero,

  /// The glass washed with the hue from the top end corner.
  account,

  /// The hue's tint down the glass, in the hue's own edge.
  insight,

  /// The faint white of something not yet real.
  ghost,

  /// The glass with space for rows at its top and foot.
  list,
}

/// The frosted glass tile every Frosted surface stands on: the translucent
/// glass over the canvas (no blur: the frost is the chrome's), its corners at the page's tile radius, its [padding] the page's
/// inset, its light along the top, the hairline edge round it and the lift
/// under it. Its surfaces are its constructors: the plain tile, [FrostedCard.rim]
/// (the spectrum rim along the top), [FrostedCard.record] and
/// [FrostedCard.hero] (the rim over a tint of [hue]) and [FrostedCard.ghost]
/// (the faint outline of something not yet real). With [onPressed] the whole tile is one link,
/// [semanticLabel] its spoken name (without a tap, [semanticLabel] names the group).
///
/// ```dart
/// FrostedCard(child: Text('On pace'))
/// ```
///
/// ```dart
/// FrostedCard.record(hue: t.hues.cyan, child: body)
/// ```
class FrostedCard extends StatelessWidget {
  /// The glass with its light along the top.
  const FrostedCard({
    required this.child,
    this.padding,
    this.onPressed,
    this.semanticLabel,
    this.style,
    this.focusNode,
    this.autofocus = false,
    super.key,
  }) : hue = null,
       _face = FrostedCardVariant.plain;

  /// The spectrum rim, 1 along the top, in place of the light.
  const FrostedCard.rim({
    required this.child,
    this.padding,
    this.onPressed,
    this.semanticLabel,
    this.style,
    this.focusNode,
    this.autofocus = false,
    super.key,
  }) : hue = null,
       _face = FrostedCardVariant.rim;

  /// The rim over a tint of [hue] from the top start corner: a record's or a
  /// category's head tile.
  const FrostedCard.record({
    required this.child,
    this.hue,
    this.padding,
    this.onPressed,
    this.semanticLabel,
    this.style,
    this.focusNode,
    this.autofocus = false,
    super.key,
  }) : _face = FrostedCardVariant.record;

  /// The rim over a tint of [hue] from the top centre, the content centred.
  const FrostedCard.hero({
    required this.child,
    this.hue,
    this.padding,
    this.onPressed,
    this.semanticLabel,
    this.style,
    this.focusNode,
    this.autofocus = false,
    super.key,
  }) : _face = FrostedCardVariant.hero;

  /// The faint white of something not yet real.
  const FrostedCard.ghost({
    required this.child,
    this.padding,
    this.onPressed,
    this.semanticLabel,
    this.style,
    this.focusNode,
    this.autofocus = false,
    super.key,
  }) : hue = null,
       _face = FrostedCardVariant.ghost;

  final FrostedCardVariant _face;

  /// What stands on the tile.
  final Widget child;

  /// The hue the record and hero surfaces are washed in.
  final FrostedHue? hue;

  /// The space inside the surface; null for the surface's own.
  final EdgeInsetsGeometry? padding;

  /// Opens what the tile stands for; null for a tile that is not a link.
  final VoidCallback? onPressed;

  /// {@macro frosted.focusNode}
  final FocusNode? focusNode;

  /// {@macro frosted.autofocus}
  final bool autofocus;

  /// The spoken name of the tile.
  final String? semanticLabel;

  /// This card's own style, over `FrostedThemeData.components.card`: its
  /// fill, the text's colour and style, the edge's colour or a whole side
  /// (drawn inside the surface in place of the hairline ring outside it), an
  /// overlay, its shape ([FrostedCorners.medium] by default), its
  /// padding (under [padding]) and its least size, each per state (hovered,
  /// focused and pressed when it is a link).
  ///
  /// ```dart
  /// FrostedCard(
  ///   style: const FrostedStyle(
  ///     padding: WidgetStatePropertyAll(EdgeInsets.all(24)),
  ///   ),
  ///   child: Text('On pace'),
  /// )
  /// ```
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `depth` and `shadows`.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedVariantCard(
    focusNode: focusNode,
    autofocus: autofocus,
    variant: _face,
    hue: hue,
    padding: padding,
    onPressed: onPressed,
    semanticLabel: semanticLabel,
    style: style,
    child: child,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<FrostedCardVariant>('face', _face))
      ..add(DiagnosticsProperty<FrostedHue>('hue', hue, defaultValue: null))
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'padding',
          padding,
          defaultValue: null,
        ),
      )
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
      );
  }
}

/// A card in any of [FrostedCardVariant]'s surfaces: [FrostedCard]'s drawing,
/// kept back from the barrel for the parts that hold a surface of their own (a
/// list section's rows, an account, a goal, an insight). Plumbing of the
/// components; pages use [FrostedCard].
class FrostedVariantCard extends StatelessWidget {
  /// A tile of glass holding [child], drawn as [variant].
  const FrostedVariantCard({
    required this.child,
    required this.variant,
    this.hue,
    this.padding,
    this.onPressed,
    this.semanticLabel,
    this.style,
    this.focusNode,
    this.autofocus = false,
    super.key,
  });

  /// What stands on the tile.
  final Widget child;

  /// Which surface the tile wears.
  final FrostedCardVariant variant;

  /// The hue the record, hero, account and insight surfaces are washed in.
  final FrostedHue? hue;

  /// The space inside the surface; null for the surface's own.
  final EdgeInsetsGeometry? padding;

  /// Opens what the tile stands for; null for a tile that is not a link.
  final VoidCallback? onPressed;

  /// {@macro frosted.focusNode}
  final FocusNode? focusNode;

  /// {@macro frosted.autofocus}
  final bool autofocus;

  /// The spoken name of the tile.
  final String? semanticLabel;

  /// The card's own style, over `FrostedThemeData.components.card`.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `depth` and `shadows`.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.frostedTheme;
    final wide = FrostedBreakpoints.isWide(context);
    final hue = this.hue;
    final pad = FrostedBreakpoints.pad(context);
    final layers = FrostedStyleLayers(
      style,
      t.components.card,
      const <WidgetState>{},
      t,
    );
    // FrostedCorners.medium is a card's corner on a phone; the
    // desktop rounds it 2 further, as the look does (18 and 20 in opal).
    const knob = FrostedCorners.medium;
    final own = variant == FrostedCardVariant.ghost
        ? t.corner(RawCorner.medium, FrostedChromeMetrics.ghostRadius)
        : t.corner(
            RawCorner.large,
            wide ? FrostedCorners.r20 : FrostedCorners.r18,
          );
    OutlinedBorder? cutOf(FrostedStyleLayers s) =>
        s.given(knob, own: own) ??
        (variant == FrostedCardVariant.ghost || knob is RoundedRectangleBorder
            ? null
            : knob);
    double radiusOf(OutlinedBorder? cut) => cut != null
        ? FrostedStyleLayers.radiusOf(
            cut,
            0,
            t.corner(RawCorner.large, FrostedCorners.r18),
          )
        : own;
    final lookInset = switch (variant) {
      FrostedCardVariant.ghost => const EdgeInsets.all(
        FrostedChromeMetrics.ghostInset,
      ),
      // .list-tile { padding-top: 8px; padding-bottom: 8px }
      FrostedCardVariant.list => EdgeInsets.symmetric(
        horizontal: pad,
        vertical: FrostedChromeMetrics.listInset,
      ),
      // .txn-hero { padding-top: 28px; padding-bottom: 24px }
      FrostedCardVariant.hero => EdgeInsets.fromLTRB(
        pad,
        FrostedChromeMetrics.transactionTop,
        pad,
        FrostedChromeMetrics.transactionBottom,
      ),
      // .acct { padding: 14px } and 18px 20px on the desktop.
      FrostedCardVariant.account =>
        wide
            ? FrostedChromeMetrics.accountInsetWide
            : const EdgeInsets.all(FrostedChromeMetrics.accountInset),
      _ => wide ? FrostedInsets.tileWide : FrostedInsets.tile,
    };
    Widget draw(Set<WidgetState> states) {
      final s = layers.at(states);
      final cut = cutOf(s);
      final radius = BorderRadius.circular(radiusOf(cut));
      final side = s.side;
      // --edge: 0 0 0 1px, a ring just outside the glass.
      final edge = frostedShadow(
        color: s.edge ?? t.glass.edge,
        spread: FrostedStrokes.regular,
      );
      final tint =
          hue?.tintSolid ??
          t.colorScheme.textPrimary.withValues(alpha: _recordTint);
      final (
        Color fill,
        List<Gradient> gradients,
        Color? sheen,
        Color? ring,
        List<BoxShadow> shadows,
        bool rim,
      ) = switch (variant) {
        // .tile { background: var(--glass); box-shadow: var(--rim), var(--edge),
        // var(--lift) }
        FrostedCardVariant.plain || FrostedCardVariant.list => (
          t.glass.fill,
          const <Gradient>[],
          t.glass.rim,
          null,
          <BoxShadow>[edge, ...t.shadows.tile],
          false,
        ),
        // .glass-tile { background: <spectrum> top / 100% 1px, var(--glass);
        // box-shadow: var(--edge), var(--lift) }
        FrostedCardVariant.rim => (
          t.glass.fill,
          const <Gradient>[],
          null,
          null,
          <BoxShadow>[edge, ...t.shadows.tile],
          true,
        ),
        // .rec-hero { background: <rim>, radial-gradient(90% 60% at 0% 0%,
        // var(--t2) 0%, transparent 70%), var(--glass) }
        FrostedCardVariant.record => (
          t.glass.fill,
          <Gradient>[_radial(tint, rx: 0.9, ry: 0.6, cx: 0, cy: 0, to: 0.7)],
          null,
          null,
          <BoxShadow>[edge, ...t.shadows.tile],
          true,
        ),
        // .txn-hero { background: <rim>, radial-gradient(70% 55% at 50% 0%,
        // var(--t2) 0%, transparent 100%), var(--glass) }
        FrostedCardVariant.hero => (
          t.glass.fill,
          <Gradient>[_radial(tint, rx: 0.7, ry: 0.55, cx: 0.5, cy: 0, to: 1)],
          null,
          null,
          <BoxShadow>[edge, ...t.shadows.tile],
          true,
        ),
        // .acct { background: radial-gradient(100% 80% at 100% 0%, var(--t) 0%,
        // transparent 70%), var(--glass) }
        FrostedCardVariant.account => (
          t.glass.fill,
          <Gradient>[
            if (hue != null)
              _radial(hue.tint, rx: 1, ry: 0.8, cx: 1, cy: 0, to: 0.7),
          ],
          t.glass.rim,
          null,
          <BoxShadow>[edge, ...t.shadows.tile],
          false,
        ),
        // .insight { background: linear-gradient(160deg, var(--t2) 0%, var(--t)
        // 45%, transparent 100%), var(--glass); box-shadow: inset 0 0 0 1px
        // var(--e), var(--lift) }
        FrostedCardVariant.insight => (
          t.glass.fill,
          <Gradient>[_insightWash(hue ?? t.hues.iris)],
          null,
          (hue ?? t.hues.iris).edge,
          t.shadows.tile,
          false,
        ),
        // .goal-card--ghost { background: rgba(255,255,255,.45); box-shadow:
        // inset 0 0 0 1px rgba(21,21,45,.08) }
        FrostedCardVariant.ghost => (
          t.glass.plane.withValues(alpha: _ghostFill),
          const <Gradient>[],
          null,
          t.colorScheme.textPrimary.withValues(alpha: _ghostRing),
          const <BoxShadow>[],
          false,
        ),
      };
      // The card's content shares its keylines: ui_core_test's keyline check
      // reads this region against the card's face.
      Widget inside = Padding(
        padding: padding ?? s.padding ?? lookInset,
        child: variant == FrostedCardVariant.hero
            ? Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  DefaultTextStyle.merge(
                    textAlign: TextAlign.center,
                    child: child,
                  ),
                ],
              )
            : child,
      );
      if (rim) {
        // The rim lies over the content, which keeps the tile's width: a
        // loose Stack would let a centred hero shrink to its words and stand
        // them at the start (`.txn-hero`'s content is centred on the tile).
        inside = Stack(
          fit: StackFit.passthrough,
          children: [
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: FrostedChromeMetrics.heroRim,
              child: DecoratedBox(
                decoration: BoxDecoration(gradient: t.glass.spectrumRim),
              ),
            ),
            inside,
          ],
        );
      }
      if (s.foreground != null || s.textStyle != null) {
        inside = DefaultTextStyle.merge(
          style: s.resolveTextStyle(const TextStyle()),
          child: inside,
        );
      }
      return s.sized(
        // A card is the thinnest glass: the backdrop shows through it. The
        // ghost is the one card of paint, an outline waiting to be filled.
        FrostedGlass(
          material: variant == FrostedCardVariant.ghost
              ? FrostedMaterial.paint
              : FrostedMaterial.sheer,
          radius: radius,
          shape: cut,
          color: s.fill ?? (variant == FrostedCardVariant.ghost ? fill : null),
          gradients: gradients,
          overlayColor: s.overlay,
          edge: side?.color,
          edges: side == null
              ? const EdgeInsets.all(FrostedChromeMetrics.outline)
              : EdgeInsets.all(side.width),
          sheen: sheen,
          ring: ring,
          shadows: s.lift(
            (side == null
                ? shadows
                : [
                    for (final shadow in shadows)
                      if (!identical(shadow, edge)) shadow,
                  ]),
          ),
          clipChild: rim,
          child: inside,
        ),
      );
    }

    final onPressed = this.onPressed;
    final label = semanticLabel;
    if (onPressed != null) {
      final cut = cutOf(layers);
      // One link saying the tile's words, or [label] alone when given.
      return MergeSemantics(
        child: FrostedPressable(
          focusNode: focusNode,
          autofocus: autofocus,
          onPressed: onPressed,
          role: FrostedPressRole.link,
          semanticLabel: label,
          radius: radiusOf(cut),
          shape: cut,
          builder: (context, states, _) => draw(states),
        ),
      );
    }
    Widget tile = draw(const <WidgetState>{});
    if (label != null) {
      tile = Semantics(container: true, label: label, child: tile);
    }
    return tile;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<FrostedCardVariant>('variant', variant))
      ..add(DiagnosticsProperty<FrostedHue>('hue', hue, defaultValue: null))
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'padding',
          padding,
          defaultValue: null,
        ),
      )
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
      );
  }
}

/// CSS's radial gradient (`radial-gradient(<rx> <ry> at <cx> <cy>, …)`),
/// the colour fading out to [to] of an ellipse [rx] of the box's
/// width across and [ry] of its height down, round the point [cx], [cy].
RadialGradient _radial(
  Color color, {
  required double rx,
  required double ry,
  required double cx,
  required double cy,
  required double to,
}) {
  final ellipse = FrostedEllipse(rx: rx, ry: ry, cx: cx, cy: cy);
  return RadialGradient(
    center: ellipse.center,
    radius: 1,
    colors: [color, color.withValues(alpha: 0)],
    stops: [0, to],
    transform: ellipse,
  );
}

/// `.insight`'s tint: `linear-gradient(160deg, var(--t2) 0%, var(--t) 45%,
/// rgba(255,255,255,0) 100%)`, mixed as CSS mixes it.
LinearGradient _insightWash(FrostedHue hue) {
  final mixed = frostedCssStops(
    [hue.tintSolid, hue.tint, hue.tint.withValues(alpha: 0)],
    stops: const [0, 0.45, 1],
  );
  return LinearGradient(
    colors: mixed.colors,
    stops: mixed.stops,
    transform: const FrostedCssAngle(160),
  );
}

/// [child] under a hairline, as notes and the desktop grid's later rows
/// stand, growing by it (a line with a least height takes the hairline
/// inside it: [_Ruled]).
class _Lined extends StatelessWidget {
  const _Lined({required this.child});

  final Widget child;

  // A rule over the row, not a box round it: the row stands in its glass as
  // no shape of its own (a box with a top border reads as a face nested in
  // the glass, inset unevenly).
  @override
  Widget build(BuildContext context) => Stack(
    children: [
      PositionedDirectional(
        top: 0,
        start: 0,
        end: 0,
        height: FrostedChromeMetrics.outline,
        child: ColoredBox(color: context.frostedTheme.colorScheme.border),
      ),
      // The line takes its own row of pixels, as CSS's border does.
      Padding(
        padding: const EdgeInsets.only(top: FrostedChromeMetrics.outline),
        child: child,
      ),
    ],
  );
}

/// A tile's head: its title in the display style with an [trailing] at the far
/// end (a caption, a small button, a segmented control), 12 under it.
///
/// ```dart
/// FrostedCardHeader(Text('Transactions'), trailing: Text('32 in October', style: t.textTheme.bodySmall))
/// ```
class FrostedCardHeader extends StatelessWidget {
  /// A tile's head titled [title], with [trailing] at the far end.
  const FrostedCardHeader(this.title, {this.trailing, this.style, super.key});

  /// The head's words.
  final Widget title;

  /// What stands at the head's end.
  final Widget? trailing;

  /// This part's style, over the theme's `components.sectionHeader`: a plate
  /// round the part, its text and glyphs ([FrostedStyled]).
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth` and `shadows`.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled(
    layers: [style, FrostedTheme.of(context).components.sectionHeader],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.frostedTheme;
    final trailing = this.trailing;
    // .tile-h { align-items: center; justify-content: space-between; gap:
    // 12px; margin-bottom: 12px; min-height: 24px }
    return Padding(
      padding: const EdgeInsetsDirectional.only(
        bottom: FrostedChromeMetrics.tileHeadGap,
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: FrostedChromeMetrics.tileHead,
        ),
        child: Row(
          spacing: FrostedChromeMetrics.tileHeadRowGap,
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: frostedText(context, title, t.textTheme.titleLarge),
              ),
            ),
            ?trailing,
          ],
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
    properties.add(DiagnosticsProperty<Widget>('title', title));
  }
}

/// A section's head on the canvas: its title in the display style with an
/// [aside] (a count, a sum) or an [trailing] at the far end on the same
/// baseline; from 1024 wide it draws none, the tiles carrying their own
/// heads.
///
/// ```dart
/// FrostedSectionHeader(Text('Accounts'), aside: Text('5 accounts'))
/// ```
class FrostedSectionHeader extends StatelessWidget {
  /// A section's head titled [title], with an [aside] or an [trailing].
  const FrostedSectionHeader(
    this.title, {
    this.aside,
    this.trailing,
    this.style,
    super.key,
  });

  /// The head's words.
  final Widget title;

  /// The text at the head's end.
  final Widget? aside;

  /// What stands at the head's end after the aside.
  final Widget? trailing;

  /// This part's style, over the theme's `components.sectionHeader`: a plate
  /// round the part, its text and glyphs ([FrostedStyled]).
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth` and `shadows`.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled(
    layers: [style, FrostedTheme.of(context).components.sectionHeader],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    if (FrostedBreakpoints.isWide(context)) return const SizedBox.shrink();
    final t = context.frostedTheme;
    final aside = this.aside;
    final trailing = this.trailing;
    // .sec-h { align-items: baseline; justify-content: space-between;
    // padding: 10px 2px 0 }
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        FrostedChromeMetrics.sectionHeadInset,
        FrostedChromeMetrics.sectionHeadTop,
        FrostedChromeMetrics.sectionHeadInset,
        0,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        spacing: FrostedSpacing.s12,
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: frostedText(context, title, t.textTheme.titleLarge),
            ),
          ),
          if (aside != null)
            frostedText(context, aside, t.textTheme.bodyMedium),
          ?trailing,
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(DiagnosticsProperty<Widget>('title', title))
      ..add(DiagnosticsProperty<Widget>('aside', aside, defaultValue: null));
  }
}

// --- rows ------------------------------------------------------------------

/// One row of a list: its [leading] (a mark, a date block), its [title] over
/// its [meta] taking the space, a [mid] column the desktop adds, and its
/// [trailing] (an amount, a chevron, a [FrostedRowEnd]); 52 tall at least. With
/// [onPressed] the row is one link that says its title, its meta line and
/// its trailing words. [selected] marks the row the page is about among its neighbours.
///
/// ```dart
/// FrostedListTile(leading: FrostedMonogram('Blue Fern Café', hue: t.hues.coral), title: Text('Blue Fern Café'), meta: Text('Dining out · 8:12 AM'), trailing: const FrostedAmount(-6.75), onPressed: open)
/// ```
class FrostedListTile extends StatelessWidget {
  /// A row titled [title].
  const FrostedListTile({
    required this.title,
    this.leading,
    this.meta,
    this.trailing,
    this.mid,
    this.action,
    this.onPressed,
    this.opensInPlace = false,
    this.enabled = true,
    this.selected = false,
    this.titleLines = 2,
    this.style,
    this.focusNode,
    this.autofocus = false,
    super.key,
  });

  /// What stands before the text (a mark, an avatar).
  final Widget? leading;

  /// The row's words.
  final Widget title;

  /// A quiet line under the title.
  final Widget? meta;

  /// What stands at the row's end (a value, a chevron).
  final Widget? trailing;

  /// A column between the text and the end (the desktop's account).
  final Widget? mid;

  /// A control after the row's end (a row's menu button): it stands on the
  /// chosen row's plate, but is its own target and its own node, apart from
  /// the row's press and the text reads with it.
  ///
  /// ```dart
  /// FrostedListTile(
  ///   title: Text('Write the brief'),
  ///   selected: true,
  ///   onPressed: open,
  ///   action: FrostedIconButton(Icon(FrostedGlyphs.more), semanticLabel: 'Actions', onPressed: menu),
  /// )
  /// ```
  final Widget? action;

  /// What a press does; null leaves the row still.
  final VoidCallback? onPressed;

  /// Whether [onPressed] opens something on this page (a dialog, a sheet, a
  /// viewer) rather than going somewhere: a screen reader then hears the row
  /// as a button, not a link. It looks and presses the same.
  final bool opensInPlace;

  /// {@macro frosted.focusNode}
  final FocusNode? focusNode;

  /// {@macro frosted.autofocus}
  final bool autofocus;

  /// Whether the row answers: false paints it disabled, at the same size.
  final bool enabled;

  /// Whether this is the row the page stands on.
  final bool selected;

  /// How many lines the title may take before it ellipsizes.
  final int titleLines;

  /// This row's own style, over `FrostedThemeData.components.listTile`: the
  /// chosen row's mark (fill and its ring, edge; its shape), the title's
  /// colour and style, and the row's padding, each per state (selected
  /// while [selected]).
  ///
  /// ```dart
  /// FrostedListTile(
  ///   title: Text('Notifications'),
  ///   style: const FrostedStyle(
  ///     padding: WidgetStatePropertyAll(EdgeInsets.symmetric(vertical: 10)),
  ///   ),
  /// )
  /// ```
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `depth` and `shadows`.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.frostedTheme;
    final leading = this.leading;
    final meta = this.meta;
    final s = FrostedStyleLayers(style, t.components.listTile, {
      if (selected) WidgetState.selected,
      if (!enabled) WidgetState.disabled,
    }, t);
    // The chosen row's plate: a shape on the row's own style, else the
    // outline the section it stands in gives its rows (concentric with the
    // section's own), else the look's.
    final plate =
        s.given(
          FrostedCorners.small,
          own: t.corner(RawCorner.medium, FrostedChromeMetrics.rowMarkRadius),
        ) ??
        FrostedNested.of(context);
    // .row { align-items: center; gap: 12px; min-height: 52px; padding: 6px 0 }
    // With the [room] at its end that the action stands on.
    Widget rowWith(Widget? room) => ConstrainedBox(
      // At the theme's density, as Material's list tile; a style's size
      // in its place.
      constraints: s.constraintsOr(
        frostedRowHeight(context, FrostedChromeMetrics.row),
      ),
      child: Padding(
        padding:
            s.padding ??
            const EdgeInsets.symmetric(vertical: FrostedChromeMetrics.rowInset),
        child: FrostedRowContent(
          child: Row(
            spacing: FrostedChromeMetrics.rowGap,
            children: [
              ?leading,
              Expanded(
                child: _withEnd(
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: FrostedChromeMetrics.rowLineGap,
                    children: [
                      // .row-t { font: 500 16px/1.25 }
                      frostedText(
                        context,
                        title,
                        s.resolveTextStyle(t.textTheme.titleMedium),
                        maxLines: titleLines,
                        overflow: TextOverflow.ellipsis,
                        cap: true,
                      ),
                      // .row-s { font: 400 14px/1.3; color: var(--ink-2);
                      // white-space: nowrap; text-overflow: ellipsis }
                      if (meta != null)
                        frostedText(
                          context,
                          meta,
                          t.textTheme.bodyMedium.line(18.2),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                    ],
                  ),
                ),
              ),
              ?room,
            ],
          ),
        ),
      ),
    );
    final action = this.action;
    if (action == null) {
      return _pressable(t, s, plate, _marked(t, s, plate, rowWith(null)));
    }
    // The control stands on the pressed row, which is lit under it, on the
    // one plate under both: never inside the row's merged node.
    return FrostedDim(
      off: !enabled,
      child: _marked(
        t,
        s,
        plate,
        RawListRow(
          control: action,
          builder: (context, room) => _pressable(
            t,
            s,
            plate,
            // The control may stand over the row's padding.
            rowWith(SizedBox(height: 0, child: room)),
            dim: false,
          ),
        ),
      ),
    );
  }

  /// [words] and, at the line's end, the [mid] column and the [trailing]
  /// part, held to two thirds of the line so the title keeps a third.
  Widget _withEnd(Widget words) {
    final mid = this.mid, trailing = this.trailing;
    final Widget? end = switch ((mid, trailing)) {
      (null, null) => null,
      (final m?, null) => m,
      (null, final e?) => e,
      (final m?, final e?) => Row(
        mainAxisSize: MainAxisSize.min,
        spacing: FrostedChromeMetrics.rowGap,
        children: [
          Flexible(child: m),
          e,
        ],
      ),
    };
    if (end == null) return words;
    return FrostedRowLine(
      title: words,
      end: end,
      gap: FrostedChromeMetrics.rowGap,
    );
  }

  /// [row] over the chosen row's plate, while [selected].
  Widget _marked(
    FrostedThemeData t,
    FrostedStyleLayers s,
    OutlinedBorder? plate,
    Widget row,
  ) {
    if (!selected) return row;
    final plateCorner = t.corner(
      RawCorner.medium,
      FrostedChromeMetrics.rowMarkRadius,
    );
    // .rows--mark .row.this { margin: 0 -10px; padding: 0 10px;
    // border-radius: 12px; background: rgba(255,255,255,.7); box-shadow:
    // inset 0 0 0 1px var(--line) }
    return Stack(
      clipBehavior: Clip.none,
      children: [
        PositionedDirectional(
          start: -FrostedChromeMetrics.rowMarkBleed,
          end: -FrostedChromeMetrics.rowMarkBleed,
          top: 0,
          bottom: 0,
          child: FrostedGlass(
            material: FrostedMaterial.paint,
            radius: BorderRadius.circular(
              FrostedStyleLayers.radiusOf(plate, 0, plateCorner),
            ),
            shape: plate,
            color: s.fill ?? t.glass.plane.withValues(alpha: _markFill),
            overlayColor: s.overlay,
            ring: s.side != null
                ? null
                : s.edge ?? frostedLitEdge(t, t.colorScheme.border),
            edge: s.side?.color,
            edges: s.side == null
                ? const EdgeInsets.all(FrostedChromeMetrics.outline)
                : EdgeInsets.all(s.side!.width),
            shadows: s.lift(const <BoxShadow>[]),
          ),
        ),
        row,
      ],
    );
  }

  /// [row] as one node, pressed as one (dimmed when disabled, unless
  /// [dim] is false because the caller dims it with its action).
  Widget _pressable(
    FrostedThemeData t,
    FrostedStyleLayers s,
    OutlinedBorder? plate,
    Widget row, {
    bool dim = true,
  }) {
    if (dim) row = FrostedDim(off: !enabled, child: row);
    final onPressed = this.onPressed;
    final plateCorner = t.corner(
      RawCorner.medium,
      FrostedChromeMetrics.rowMarkRadius,
    );
    return MergeSemantics(
      child: onPressed == null && enabled
          ? row
          : FrostedPressable(
              focusNode: focusNode,
              autofocus: autofocus,
              onPressed: enabled ? onPressed : null,
              role: opensInPlace
                  ? FrostedPressRole.button
                  : FrostedPressRole.link,
              // The ring traces the chosen row's plate, which bleeds past
              // the row on both sides, chosen or not.
              radius: FrostedStyleLayers.radiusOf(plate, 0, plateCorner),
              shape: plate,
              ringInsets: const EdgeInsets.symmetric(
                horizontal: -FrostedChromeMetrics.rowMarkBleed,
              ),
              ringInside: true,
              child: row,
            ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('title', title))
      ..add(DiagnosticsProperty<Widget>('meta', meta, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('action', action, defaultValue: null))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(
        FlagProperty(
          'opensInPlace',
          value: opensInPlace,
          ifTrue: 'opens in place',
        ),
      )
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'enabled: false'))
      ..add(FlagProperty('selected', value: selected, ifTrue: 'selected'))
      ..add(IntProperty('titleLines', titleLines, defaultValue: 2))
      ..add(
        DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
      );
  }
}

/// A row's end: the [amount] over a 12 point [note] (Pending with its
/// clock, a due date), the note in [noteTone]'s text colour when it has one.
///
/// ```dart
/// FrostedRowEnd(amount: const FrostedAmount(-6.75), note: Text('Pending'), noteIcon: Icon(FrostedGlyphs.clock))
/// ```
class FrostedRowEnd extends StatelessWidget {
  /// A row's end showing [amount], with a [note] under it.
  const FrostedRowEnd({
    required this.amount,
    this.note,
    this.noteIcon,
    this.noteTone,
    this.style,
    super.key,
  });

  /// The figure.
  final Widget amount;

  /// A quiet line under the figure.
  final Widget? note;

  /// A glyph before the note.
  final Widget? noteIcon;

  /// The note's tone; null for the quiet text colour.
  final FrostedTone? noteTone;

  /// This part's style, over the theme's `components.row`: a plate
  /// round the part, its text and glyphs ([FrostedStyled]).
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth` and `shadows`.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled(
    layers: [style, FrostedTheme.of(context).components.row],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.frostedTheme;
    final note = this.note;
    final noteIcon = this.noteIcon;
    final tone = noteTone;
    final ink = tone == null
        ? t.colorScheme.textTertiary
        : t.toneTextColor(tone);
    // .row-end { flex-direction: column; align-items: flex-end; gap: 3px }
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      spacing: FrostedChromeMetrics.rowEndGap,
      children: [
        amount,
        // .row-pend { gap: 3px; font: 500 12px/1; color: var(--ink-3) }
        if (note != null)
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: FrostedChromeMetrics.rowPendingGap,
            children: [
              if (noteIcon != null)
                IconTheme.merge(
                  data: IconThemeData(
                    size: FrostedChromeMetrics.rowPendingGlyph,
                    color: ink,
                  ),
                  child: noteIcon,
                ),
              Flexible(
                child: frostedText(
                  context,
                  note,
                  t.textTheme.labelSmall.c(ink),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  softWrap: false,
                ),
              ),
            ],
          ),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(DiagnosticsProperty<Widget>('note', note, defaultValue: null))
      ..add(
        DiagnosticsProperty<Widget>('noteIcon', noteIcon, defaultValue: null),
      )
      ..add(
        EnumProperty<FrostedTone>('noteTone', noteTone, defaultValue: null),
      );
  }
}

/// A column of rows: [FrostedListTile]s under their day heads and
/// [FrostedMonthDivider]s. [timeline] draws the spine between two rows'
/// date blocks (the bills); [hairlines] rules a line between each pair
/// (the earlier notes).
///
/// ```dart
/// FrostedRowGroup(children: [row, row])
/// ```
class FrostedRowGroup extends StatelessWidget {
  /// Rows standing as one group.
  const FrostedRowGroup({
    required this.children,
    this.timeline = false,
    this.hairlines = false,
    this.style,
    super.key,
  });

  /// The rows, in order.
  final List<Widget> children;

  /// Whether a line runs down the rows' marks.
  final bool timeline;

  /// Whether a hairline stands between two rows.
  final bool hairlines;

  static bool _isRow(Widget w) => w is FrostedListTile;

  /// This part's style, over the theme's `components.listSection` (not
  /// in a [FrostedListSection], whose tile takes that): a plate round the
  /// part, its text and glyphs ([FrostedStyled]).
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth` and `shadows`.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled(
    layers: [
      style,
      // A section's tile takes the theme's style; its rows take none again.
      if (context.findAncestorWidgetOfExactType<FrostedListSection>() == null)
        FrostedTheme.of(context).components.listSection,
    ],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.frostedTheme;
    final rows = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      var child = children[i];
      if (hairlines && i > 0) child = _Lined(child: child);
      if (timeline && i > 0 && _isRow(children[i - 1]) && _isRow(child)) {
        child = Stack(
          clipBehavior: Clip.none,
          children: [
            child,
            PositionedDirectional(
              start: _timelineStart,
              top: _timelineTop,
              child: SizedBox(
                width: FrostedChromeMetrics.outline,
                height: _timelineHeight,
                child: ColoredBox(
                  color: t.colorScheme.textPrimary.withValues(
                    alpha: _timelineInk,
                  ),
                ),
              ),
            ),
          ],
        );
      }
      rows.add(child);
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: rows,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(FlagProperty('timeline', value: timeline, ifTrue: 'timeline'))
      ..add(FlagProperty('hairlines', value: hairlines, ifTrue: 'hairlines'));
  }
}

/// A month's divider in a long list: its name small and bold under a
/// hairline, 10 of space above.
///
/// ```dart
/// FrostedMonthDivider(Text('September 2026'))
/// ```
class FrostedMonthDivider extends StatelessWidget {
  /// A divider naming the month [label].
  const FrostedMonthDivider(this.label, {this.style, super.key});

  /// The month's name.
  final Widget label;

  /// This part's style, over the theme's `components.sectionHeader`: a plate
  /// round the part, its text and glyphs ([FrostedStyled]).
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth` and `shadows`.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled(
    layers: [style, FrostedTheme.of(context).components.sectionHeader],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.frostedTheme;
    // .month-div { font: 600 12px/1; color: var(--ink-2); margin-top: 10px;
    // padding: 16px 0 0; border-top: 1px solid var(--line) }
    return Padding(
      padding: const EdgeInsets.only(top: FrostedChromeMetrics.monthDividerTop),
      child: _Lined(
        child: Padding(
          padding: const EdgeInsets.only(
            top: FrostedChromeMetrics.monthDividerBottom,
          ),
          child: Semantics(
            header: true,
            child: frostedText(
              context,
              label,
              t.textTheme.labelSmall.semibold.c(t.colorScheme.textSecondary),
            ),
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
    properties.add(DiagnosticsProperty<Widget>('label', label));
  }
}

// --- facts -----------------------------------------------------------------

/// One fact of a [FrostedDescriptionList]: its [label] in the quiet text colour at the
/// start, its [value] (or a [valueWidget], an amount or a hue dot with its
/// name) at the end with a [subtitle] under it, an [trailing] (a small act) after,
/// and a chevron when the fact [onPressed] opens something, the whole row then
/// one link. A value too wide to stand beside the label (an e-mail address on a
/// phone, large text) stands under it, whole.
///
/// ```dart
/// FrostedKeyValue(label: Text('Held in'), value: Text('Savings ·· 9015'), onPressed: openSavings)
/// ```
class FrostedKeyValue extends StatelessWidget {
  /// One fact: its [label] and [value].
  const FrostedKeyValue({
    required this.label,
    this.value,
    this.valueWidget,
    this.subtitle,
    this.onPressed,
    this.trailing,
    this.focusNode,
    this.autofocus = false,
    this.style,
    super.key,
  }) : assert(value != null || valueWidget != null, 'a value or a valueWidget');

  /// What the fact is.
  final Widget label;

  /// The fact itself: at the end, or under the label where it has no room
  /// beside it.
  final Widget? value;

  /// Draws the value in place of [value]'s words: at the end, or under the
  /// label where it has no room beside it. One that fills the width it is given
  /// takes the whole line, under the label.
  final Widget? valueWidget;

  /// A quiet line under the value.
  final Widget? subtitle;

  /// What a press does; null leaves the fact still.
  final VoidCallback? onPressed;

  /// {@macro frosted.focusNode}
  final FocusNode? focusNode;

  /// {@macro frosted.autofocus}
  final bool autofocus;

  /// What stands after the value.
  final Widget? trailing;

  /// This part's style, over the theme's `components.keyValue`: a plate
  /// round the part, its text and glyphs ([FrostedStyled]).
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth` and `shadows`.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled(
    layers: [style, FrostedTheme.of(context).components.keyValue],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) =>
      _KeyValueLine(row: this, grid: false, ruled: _Ruled.of(context));

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(DiagnosticsProperty<Widget>('label', label))
      ..add(DiagnosticsProperty<Widget>('value', value, defaultValue: null))
      ..add(
        DiagnosticsProperty<Widget>('subtitle', subtitle, defaultValue: null),
      )
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'));
  }
}

/// Marks the [FrostedKeyValue] under it as one after another: drawn under
/// a hairline inside its 52, so the line takes none of the row's height.
class _Ruled extends InheritedWidget {
  const _Ruled({required super.child});

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Ruled>() != null;

  @override
  bool updateShouldNotify(_Ruled oldWidget) => false;
}

/// A [FrostedKeyValue] drawn as a line (label | value) or as a cell of the
/// desktop's grid (label over value); [ruled] draws the line's hairline.
class _KeyValueLine extends StatelessWidget {
  const _KeyValueLine({
    required this.row,
    required this.grid,
    this.ruled = false,
  });

  final FrostedKeyValue row;
  final bool grid;
  final bool ruled;

  @override
  Widget build(BuildContext context) {
    final t = context.frostedTheme;
    final sub = row.subtitle;
    final end = row.trailing;
    final onTap = row.onPressed;
    final valueWidget = row.valueWidget;
    // .kv-v { font: 500 16px/1.3; text-align: right; white-space: nowrap }
    // .kv--grid .kv-v { text-align: left; white-space: normal }
    final value =
        valueWidget ??
        frostedText(context, row.value!, t.textTheme.titleMedium.line(20.8));
    // .kv-sub { font: 400 12px/1.3; color: var(--ink-3) }
    Widget? note(TextAlign align) => sub == null
        ? null
        : frostedText(
            context,
            sub,
            t.textTheme.bodySmall.c(t.colorScheme.textTertiary).line(15.6),
            textAlign: align,
          );
    final chevron = FrostedGlyph(
      RawGlyph.chevronEnd,
      size: FrostedChromeMetrics.keyValueGlyph,
      color: t.colorScheme.textTertiary,
    );
    Widget body;
    if (grid) {
      // .kv--grid .kv-r { flex-direction: column; align-items: flex-start;
      // gap: 4px; min-height: 0; padding: 12px 0 } .kv--grid .kv-k { font:
      // 500 12px; color: var(--ink-3) } a.kv-r .i-chevron-right { position:
      // absolute; right: 0; top: 35px }
      body = Stack(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(
              vertical: FrostedChromeMetrics.keyValueGridInset,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: FrostedChromeMetrics.keyValueGridLineGap,
              children: [
                frostedText(context, row.label, t.textTheme.labelMedium),
                Row(
                  spacing: FrostedChromeMetrics.keyValuePartsGap,
                  children: [
                    Flexible(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: FrostedChromeMetrics.keyValueLineGap,
                        children: [value, ?note(TextAlign.start)],
                      ),
                    ),
                    ?end,
                  ],
                ),
              ],
            ),
          ),
          if (onTap != null)
            PositionedDirectional(
              end: 0,
              top: FrostedChromeMetrics.keyValueGridChevronTop,
              child: chevron,
            ),
        ],
      );
    } else {
      // .kv-r { align-items: center; gap: 12px; min-height: 52px; padding:
      // 8px 0 } .kv-k { flex: none; font: 400 14px/1.3; color: var(--ink-2) }
      // .kv-v { flex: 1; justify-content: flex-end; gap: 8px } .kv-r + .kv-r
      // { border-top: 1px solid var(--line) }: border-box, so the hairline
      // lies inside the 52 and a ruled line stands as tall as the first.
      final label = frostedText(
        context,
        row.label,
        t.textTheme.bodyMedium.line(18.2),
      );
      body = ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: FrostedChromeMetrics.keyValue,
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(
            vertical: FrostedChromeMetrics.keyValueInset,
          ),
          decoration: ruled
              ? BoxDecoration(
                  border: Border(top: BorderSide(color: t.colorScheme.border)),
                )
              : null,
          child: Row(
            spacing: FrostedChromeMetrics.keyValueGap,
            children: [
              Expanded(
                child: Row(
                  spacing: FrostedChromeMetrics.keyValuePartsGap,
                  children: [
                    Expanded(
                      child: RawBesideOrUnder(
                        spacing: FrostedChromeMetrics.keyValueGap,
                        underSpacing: FrostedChromeMetrics.keyValueGridLineGap,
                        endMayFill: valueWidget != null,
                        end: valueWidget == null
                            ? _ValueOverNote(
                                children: [value, ?note(TextAlign.start)],
                              )
                            : Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                spacing: FrostedChromeMetrics.keyValueLineGap,
                                children: [value, ?note(TextAlign.end)],
                              ),
                        child: label,
                      ),
                    ),
                    ?end,
                  ],
                ),
              ),
              // a.kv-r: the chevron is the line's own part, 12 after the
              // value (`.kv-r { gap: 12px }`), not one of the value's 8.
              if (onTap != null) chevron,
            ],
          ),
        ),
      );
    }
    return MergeSemantics(
      child: onTap == null
          ? body
          : FrostedPressable(
              focusNode: row.focusNode,
              autofocus: row.autofocus,
              onPressed: onTap,
              role: FrostedPressRole.link,
              child: body,
            ),
    );
  }
}

/// A fact's value over its note, as the end of a [RawBesideOrUnder]: beside the
/// label, where it is measured with no limit to its width, both lines end at
/// the row's end; under the label they start where it does.
class _ValueOverNote extends Column {
  const _ValueOverNote({required super.children})
    : super(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: FrostedChromeMetrics.keyValueLineGap,
      );

  @override
  RenderFlex createRenderObject(BuildContext context) => _RenderValueOverNote(
    direction: direction,
    mainAxisSize: mainAxisSize,
    crossAxisAlignment: crossAxisAlignment,
    textDirection: getEffectiveTextDirection(context),
    spacing: spacing,
  );
}

class _RenderValueOverNote extends RenderFlex {
  _RenderValueOverNote({
    super.direction,
    super.mainAxisSize,
    super.crossAxisAlignment,
    super.textDirection,
    super.spacing,
  });

  @override
  void performLayout() {
    super.performLayout();
    if (constraints.hasBoundedWidth) return;
    for (final line in getChildrenAsList()) {
      final at = line.parentData! as FlexParentData;
      at.offset = Offset(
        textDirection == TextDirection.rtl ? 0 : size.width - line.size.width,
        at.offset.dy,
      );
    }
  }
}

/// A record's facts, one [FrostedKeyValue] a line with a hairline between
/// each pair; [grid] lays them three across on the desktop, each label over
/// its value, the rows after the first ruled (a goal's, the profile's).
///
/// ```dart
/// FrostedDescriptionList(children: [FrostedKeyValue(label: Text('Status'), value: Text('Pending')), FrostedKeyValue(label: Text('Card'), value: Text('Harbor Card ·· 7730'))])
/// ```
class FrostedDescriptionList extends StatelessWidget {
  /// A list of facts.
  const FrostedDescriptionList({
    required this.children,
    this.grid = false,
    this.style,
    super.key,
  });

  /// The facts, in order.
  final List<FrostedKeyValue> children;

  /// Whether the desktop lays the facts out three across.
  final bool grid;

  /// This part's style, over the theme's `components.keyValue`: a plate
  /// round the part, its text and glyphs ([FrostedStyled]).
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth` and `shadows`.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled(
    layers: [style, FrostedTheme.of(context).components.keyValue],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    if (!(grid && FrostedBreakpoints.isWide(context))) {
      // .kv-r + .kv-r { border-top: 1px solid var(--line) }: each line after
      // the first draws the hairline inside its own 52.
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < children.length; i++)
            i == 0 ? children[i] : _Ruled(child: children[i]),
        ],
      );
    }
    // .kv--grid { grid-template-columns: repeat(3, minmax(0, 1fr));
    // column-gap: 16px } .kv--grid .kv-r:nth-child(n + 4) { border-top }:
    // every fact as tall as its row (the grid's `align-items: stretch`), so
    // a linked one's press reaches the row's floor beside a two-line fact.
    const n = FrostedChromeMetrics.keyValueGridColumns;
    final rows = <Widget>[];
    for (var i = 0; i < children.length; i += n) {
      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: FrostedChromeMetrics.keyValueGridGap,
            children: [
              for (var j = i; j < i + n; j++)
                Expanded(
                  child: j >= children.length
                      ? const SizedBox.shrink()
                      : i == 0
                      ? _KeyValueLine(row: children[j], grid: true)
                      : _Lined(
                          child: _KeyValueLine(row: children[j], grid: true),
                        ),
                ),
            ],
          ),
        ),
      );
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: rows,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(IterableProperty<FrostedKeyValue>('children', children))
      ..add(FlagProperty('grid', value: grid, ifTrue: 'grid'));
  }
}

// --- a record's head -------------------------------------------------------

// --- cards and alerts ------------------------------------------------------

/// A sheet's suggestion: a white mark with the [icon] in the hue's text colour,
/// the [title] bold in that text colour over its [subtitle], on a card washed in [hue]
/// from its top start corner; an [trailing] act after them (Use), or the whole
/// a button when it [onPressed] takes the suggestion.
///
/// ```dart
/// FrostedSuggestion(icon: Icon(FrostedGlyphs.sparkles), title: Text(r'Suggested $275'), subtitle: Text('Your September and October average'), hue: t.hues.coral)
/// ```
class FrostedSuggestion extends StatelessWidget {
  /// A suggestion titled [title] over [subtitle].
  const FrostedSuggestion({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.hue,
    this.trailing,
    this.onPressed,
    this.focusNode,
    this.autofocus = false,
    this.style,
    super.key,
  });

  /// The glyph in the hue's round mark.
  final Widget icon;

  /// The suggestion's words.
  final Widget title;

  /// The quiet line under them.
  final Widget subtitle;

  /// The mark's hue.
  final FrostedHue hue;

  /// What stands at the end (an act).
  final Widget? trailing;

  /// What a press does; null leaves the row still.
  final VoidCallback? onPressed;

  /// {@macro frosted.focusNode}
  final FocusNode? focusNode;

  /// {@macro frosted.autofocus}
  final bool autofocus;

  /// This part's style, over the theme's `components.note`: its own surface's
  /// fill, edge or side, outline, shadows, depth and space
  /// ([FrostedStyled.isSurface]), its size, and its text and glyphs.
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth` and `shadows`.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled.surface(
    layers: [style, FrostedTheme.of(context).components.note],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.frostedTheme;
    final trailing = this.trailing;
    final onPressed = this.onPressed;
    // .suggest { gap: 12px; padding: 12px; border-radius: 14px; background:
    // radial-gradient(100% 120% at 0% 0%, var(--t2) 0%, transparent 80%),
    // rgba(255,255,255,.7); box-shadow: inset 0 0 0 1px var(--e) }
    // .suggest-i { 36px; border-radius: 11px; background: #fff; color:
    // var(--k); box-shadow: inset 0 0 0 1px var(--e) } .suggest-i .i { 18px }
    // .suggest .row-t { color: var(--k); font-weight: 600 }
    final face = FrostedGlass(
      material: FrostedMaterial.paint,
      radius: BorderRadius.circular(
        t.corner(RawCorner.medium, FrostedChromeMetrics.suggestRadius),
      ),
      color: t.glass.plane.withValues(alpha: _suggestFill),
      gradients: [
        _radial(hue.tintSolid, rx: 1, ry: 1.2, cx: 0, cy: 0, to: 0.8),
      ],
      ring: hue.edge,
      child: Padding(
        padding: const EdgeInsets.all(FrostedChromeMetrics.suggestInset),
        child: Row(
          spacing: FrostedChromeMetrics.suggestGap,
          children: [
            FrostedGlass(
              material: FrostedMaterial.paint,
              radius: BorderRadius.circular(
                t.corner(
                  RawCorner.small,
                  FrostedChromeMetrics.suggestMarkRadius,
                ),
              ),
              color: t.glass.plane,
              ring: hue.edge,
              child: SizedBox(
                width: FrostedChromeMetrics.suggestMark,
                height: FrostedChromeMetrics.suggestMark,
                child: IconTheme.merge(
                  data: IconThemeData(
                    size: FrostedChromeMetrics.suggestMarkGlyph,
                    color: hue.foreground,
                  ),
                  child: icon,
                ),
              ),
            ),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: FrostedChromeMetrics.rowLineGap,
                children: [
                  frostedText(
                    context,
                    title,
                    t.textTheme.titleMedium.semibold.c(hue.foreground),
                  ),
                  frostedText(
                    context,
                    subtitle,
                    t.textTheme.bodyMedium.line(18.2),
                  ),
                ],
              ),
            ),
            ?trailing,
          ],
        ),
      ),
    );
    if (onPressed == null) return face;
    return MergeSemantics(
      child: FrostedPressable(
        focusNode: focusNode,
        autofocus: autofocus,
        onPressed: onPressed,
        radius: t.corner(RawCorner.medium, FrostedChromeMetrics.suggestRadius),
        child: face,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(DiagnosticsProperty<Widget>('icon', icon))
      ..add(DiagnosticsProperty<Widget>('title', title))
      ..add(DiagnosticsProperty<Widget>('subtitle', subtitle))
      ..add(DiagnosticsProperty<FrostedHue>('hue', hue))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'));
  }
}

/// The 8 point unread dot, the coral alone on the row's glass.
class _UnreadDot extends StatelessWidget {
  const _UnreadDot();

  @override
  Widget build(BuildContext context) {
    final t = context.frostedTheme;
    return Semantics(
      label: FrostedLocalizations.of(context).unread,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: t.colorScheme.unreadDot,
        ),
        child: const SizedBox(
          width: FrostedChromeMetrics.unreadDot,
          height: FrostedChromeMetrics.unreadDot,
        ),
      ),
    );
  }
}

/// A notification in the list: its [lead] at the top start, its [title]
/// over its [body] (which wraps) and the caption saying [when], the unread
/// dot and the chevron centred at its end; 12 of space above and below, a
/// hairline between two in a [FrostedRowGroup] with `hairlines`. The whole
/// is one link when it [onPressed] opens what it is about.
///
/// ```dart
/// FrostedNote(lead: FrostedMonogram('Northwind Studio'), title: Text('Invoice paid'), body: Text('Northwind Studio paid invoice 1042.'), when: Text('Fri, Oct 23 · 6:31 AM'), onPressed: open)
/// ```
class FrostedNote extends StatelessWidget {
  /// A note: its [lead], [title] over [body], and [when].
  const FrostedNote({
    required this.lead,
    required this.title,
    required this.body,
    this.when,
    this.unread = false,
    this.onPressed,
    this.focusNode,
    this.autofocus = false,
    this.style,
    super.key,
  });

  /// The mark at the note's start.
  final Widget lead;

  /// The note's head.
  final Widget title;

  /// The note's words.
  final Widget body;

  /// When it came, at the far end.
  final Widget? when;

  /// Whether it is new (a dot, its title heavier).
  final bool unread;

  /// What a press does; null leaves the note still.
  final VoidCallback? onPressed;

  /// {@macro frosted.focusNode}
  final FocusNode? focusNode;

  /// {@macro frosted.autofocus}
  final bool autofocus;

  /// This part's style, over the theme's `components.note`: a plate
  /// round the part, its text and glyphs ([FrostedStyled]).
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth` and `shadows`.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled(
    layers: [style, FrostedTheme.of(context).components.note],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.frostedTheme;
    final when = this.when;
    final onPressed = this.onPressed;
    // .note-r { align-items: flex-start; padding: 12px 0; gap: 12px }
    // .note-r .note-b { white-space: normal } .note-r .cap { margin-top: 4px }
    // .note-r > .i { 16px; color: var(--ink-3); align-self: center }
    final row = Padding(
      padding: const EdgeInsets.symmetric(
        vertical: FrostedChromeMetrics.noteInset,
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: FrostedChromeMetrics.noteGap,
          children: [
            Align(
              alignment: AlignmentDirectional.topCenter,
              widthFactor: 1,
              child: lead,
            ),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: FrostedChromeMetrics.rowLineGap,
                children: [
                  frostedText(context, title, t.textTheme.titleMedium),
                  frostedText(context, body, t.textTheme.bodyMedium.line(18.2)),
                  // .note-r .cap { margin-top: 4px } on top of the
                  // words' own 1 (`.row-main { gap: 1px }`), on .cap's
                  // 15.6 line (12px/1.3).
                  if (when != null)
                    Padding(
                      padding: const EdgeInsets.only(
                        top: FrostedChromeMetrics.noteWhenGap,
                      ),
                      child: frostedText(
                        context,
                        when,
                        t.textTheme.labelMedium.line(15.6),
                      ),
                    ),
                ],
              ),
            ),
            if (unread) const Center(widthFactor: 1, child: _UnreadDot()),
            if (onPressed != null)
              Center(
                widthFactor: 1,
                child: FrostedGlyph(
                  RawGlyph.chevronEnd,
                  size: FrostedChromeMetrics.noteGlyph,
                  color: t.colorScheme.textTertiary,
                ),
              ),
          ],
        ),
      ),
    );
    return MergeSemantics(
      child: onPressed == null
          ? row
          : FrostedPressable(
              focusNode: focusNode,
              autofocus: autofocus,
              onPressed: onPressed,
              role: FrostedPressRole.link,
              child: row,
            ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(DiagnosticsProperty<Widget>('title', title))
      ..add(DiagnosticsProperty<Widget>('body', body))
      ..add(DiagnosticsProperty<Widget>('when', when, defaultValue: null))
      ..add(FlagProperty('unread', value: unread, ifTrue: 'unread'))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'));
  }
}

/// What is new, in its own tile: the unread dot and the caption saying
/// [when] (New · Today · 9:00 AM), the large [mark] beside the [title] in
/// the display style over the [body], and the [action] as a link line at
/// the foot; the tile rimmed and washed in [hue] from its top start
/// corner, the whole a link when it [onPressed] opens what it is about.
///
/// ```dart
/// FrostedNoteHero(mark: const FrostedIconMark(Icon(FrostedGlyphs.receipt), size: FrostedMarkSize.large), when: Text('New · Today · 9:00 AM'), title: Text('Rent is due in 4 days'), body: Text(r'$1,150.00 to Linden Court Apartments on Nov 1.'), action: Text('See your bills'), onPressed: openBills)
/// ```
class FrostedNoteHero extends StatelessWidget {
  /// A note opened in full: its [mark], [title], [body] and [when].
  const FrostedNoteHero({
    required this.mark,
    required this.when,
    required this.title,
    required this.body,
    this.action,
    this.onPressed,
    this.hue,
    this.unread = true,
    this.label,
    this.focusNode,
    this.autofocus = false,
    this.style,
    super.key,
  });

  /// The mark over the title.
  final Widget mark;

  /// When it came.
  final Widget when;

  /// The note's head.
  final Widget title;

  /// The note's words.
  final Widget body;

  /// The link line at the foot.
  final Widget? action;

  /// What a press does; null leaves it still.
  final VoidCallback? onPressed;

  /// {@macro frosted.focusNode}
  final FocusNode? focusNode;

  /// {@macro frosted.autofocus}
  final bool autofocus;

  /// The hue it is washed with.
  final FrostedHue? hue;

  /// Whether it is new.
  final bool unread;

  /// What a screen reader calls it.
  final String? label;

  /// This part's style, over the theme's `components.note`: its own surface's
  /// fill, edge or side, outline, shadows, depth and space
  /// ([FrostedStyled.isSurface]), its size, and its text and glyphs.
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth` and `shadows`.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled.surface(
    layers: [style, FrostedTheme.of(context).components.note],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.frostedTheme;
    final action = this.action;
    // .note-new { gap: 14px } .note-new-h { gap: 8px } .note-new-m {
    // align-items: flex-start; gap: 14px } .note-new-m .row-main { gap: 6px }
    // .note-new-t { font: 500 28px/1.1; letter-spacing: -.025em } .link {
    // gap: 2px; font: 500 14px/1; color: var(--ink-2) } .link .i { 16px }
    return FrostedCard.record(
      focusNode: focusNode,
      autofocus: autofocus,
      hue: hue,
      onPressed: onPressed,
      semanticLabel: label,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: FrostedChromeMetrics.noteNewGap,
        children: [
          Row(
            spacing: FrostedChromeMetrics.noteNewHeadGap,
            children: [
              if (unread) const _UnreadDot(),
              Expanded(
                child: frostedText(context, when, t.textTheme.labelMedium),
              ),
            ],
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: FrostedChromeMetrics.noteNewGap,
            children: [
              mark,
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: FrostedChromeMetrics.noteNewLineGap,
                  children: [
                    Semantics(
                      header: true,
                      child: frostedText(
                        context,
                        title,
                        t.textTheme.headlineMedium,
                      ),
                    ),
                    frostedText(context, body, t.textTheme.bodyMedium),
                  ],
                ),
              ),
            ],
          ),
          if (action != null)
            Row(
              mainAxisSize: MainAxisSize.min,
              spacing: _linkGap,
              children: [
                Flexible(child: frostedText(context, action, t.textTheme.link)),
                FrostedGlyph(
                  RawGlyph.chevronEnd,
                  size: FrostedIconSize.i16,
                  color: t.colorScheme.textTertiary,
                ),
              ],
            ),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(DiagnosticsProperty<Widget>('when', when))
      ..add(DiagnosticsProperty<Widget>('title', title))
      ..add(DiagnosticsProperty<Widget>('body', body))
      ..add(DiagnosticsProperty<Widget>('action', action, defaultValue: null))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(DiagnosticsProperty<FrostedHue>('hue', hue, defaultValue: null))
      ..add(FlagProperty('unread', value: unread, ifFalse: 'unread: false'))
      ..add(StringProperty('label', label, defaultValue: null));
  }
}

/// A line that nudges: a white round mark with the [icon] in the warm text colour
/// before the [text], the line washed warm in its own ring; [ok] says all
/// is well in the green of money in instead. An [action] (a small button)
/// stands at the end.
///
/// ```dart
/// FrostedNudge(Text(r'Add $110 to stay on track.'), action: FrostedButton(size: FrostedButtonSize.small, onPressed: add, child: Text(r'Add $110')))
/// ```
///
/// ```dart
/// FrostedNudge(Text(r'On track for next October at $100 a month.'), ok: true)
/// ```
class FrostedNudge extends StatelessWidget {
  /// A nudge saying [text].
  const FrostedNudge(
    this.text, {
    this.icon,
    this.ok = false,
    this.action,
    this.style,
    super.key,
  });

  /// The nudge's words.
  final Widget text;

  /// The mark's glyph; null for the clock Frosted sets on its warning, or the
  /// check when [ok].
  final Widget? icon;

  /// Whether it is good news (the calm text colour, not the warm one).
  final bool ok;

  /// An act at its end.
  final Widget? action;

  /// This part's style, over the theme's `components.note`: its own surface's
  /// fill, edge or side, outline, shadows, depth and space
  /// ([FrostedStyled.isSurface]), its size, and its text and glyphs.
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth` and `shadows`.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled.surface(
    layers: [style, FrostedTheme.of(context).components.note],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.frostedTheme;
    final action = this.action;
    final ink = ok ? t.colorScheme.moneyIn : t.colorScheme.warning;
    // .nudge { gap: 12px; padding: 10px 10px 10px 12px; border-radius: 14px;
    // background: rgba(236,170,80,.13); box-shadow: inset 0 0 0 1px
    // rgba(236,170,80,.26) } .nudge--ok { background: var(--in-t); box-shadow:
    // inset 0 0 0 1px rgba(64,168,116,.2) } .nudge-i { 28px round; #fff;
    // color: var(--warn) } .nudge-i .i { 16px } .nudge .sub { color: var(--ink) }
    const inset = FrostedChromeMetrics.nudgeInset;
    return FrostedGlass(
      material: FrostedMaterial.paint,
      radius: BorderRadius.circular(
        t.corner(RawCorner.medium, FrostedChromeMetrics.nudgeRadius),
      ),
      color: ok
          ? t.colorScheme.moneyInTint
          : t.colorScheme.warning.withValues(alpha: _nudgeFill),
      ring: ok
          ? t.colorScheme.moneyIn.withValues(alpha: _nudgeOkRing)
          : t.colorScheme.warning.withValues(alpha: _nudgeRing),
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(
          inset.left,
          inset.top,
          inset.right,
          inset.bottom,
        ),
        child: Row(
          spacing: FrostedChromeMetrics.nudgeGap,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: t.glass.plane,
              ),
              child: SizedBox(
                width: FrostedChromeMetrics.nudgeMark,
                height: FrostedChromeMetrics.nudgeMark,
                // The mark stands on its own white disc: the glass's ink
                // where the page's takes the backdrop's (FrostedPageForeground).
                child: FrostedPageForegroundScope.onFill(
                  context,
                  IconTheme.merge(
                    data: IconThemeData(
                      size: FrostedChromeMetrics.nudgeMarkGlyph,
                      color: ink,
                    ),
                    child:
                        icon ??
                        FrostedGlyph(ok ? RawGlyph.check : RawGlyph.clock),
                  ),
                ),
              ),
            ),
            Expanded(
              child: frostedText(
                context,
                text,
                t.textTheme.bodyMedium.c(t.colorScheme.textPrimary),
              ),
            ),
            ?action,
          ],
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
    properties
      ..add(DiagnosticsProperty<Widget>('text', text))
      ..add(DiagnosticsProperty<Widget>('icon', icon, defaultValue: null))
      ..add(FlagProperty('ok', value: ok, ifTrue: 'ok'));
  }
}

/// A standing notice in the cold text colour: a white round mark with the [icon]
/// before the [title] bold and the [body] wrapping under it, the whole
/// washed in the cold tint on white in the cold edge with the tile's lift
/// (a frozen card's).
///
/// ```dart
/// FrostedBanner(icon: Icon(FrostedGlyphs.snowflake), title: Text('Your card is frozen'), body: Text('New purchases and cash withdrawals are declined.'))
/// ```
class FrostedBanner extends StatelessWidget {
  /// A banner titled [title] over [body].
  const FrostedBanner({
    required this.icon,
    required this.title,
    required this.body,
    this.padding,
    this.style,
    super.key,
  });

  /// The glyph at its start.
  final Widget icon;

  /// The banner's head.
  final Widget title;

  /// The banner's words.
  final Widget body;

  /// The inset round the mark and the text; 14 16 when null. A page that sets
  /// its own (14 20 for a banner across a desktop page) hands it here.
  final EdgeInsetsGeometry? padding;

  /// This part's style, over the theme's `components.banner`: its own surface's
  /// fill, edge or side, outline, shadows, depth and space
  /// ([FrostedStyled.isSurface]), its size, and its text and glyphs.
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `textStyle`, `iconSize`, `depth` and
  /// `shadows`.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled.surface(
    layers: [style, FrostedTheme.of(context).components.banner],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.frostedTheme;
    // .banner { align-items: flex-start; gap: 12px; padding: 14px 16px;
    // border-radius: var(--r-tile); background: linear-gradient(var(--cold-t),
    // var(--cold-t)), rgba(255,255,255,.86); box-shadow: inset 0 0 0 1px
    // var(--cold-e), var(--lift) } .banner-i { 36px round; #fff; color:
    // var(--cold) } .banner-i .i { 18px } .banner .row-t { font-weight: 600;
    // color: var(--cold) } .banner-s { white-space: normal; color: var(--ink) }
    return FrostedGlass(
      material: FrostedMaterial.paint,
      radius: BorderRadius.circular(FrostedBreakpoints.tileRadius(context)),
      color: t.glass.plane.withValues(alpha: _bannerFill),
      gradients: [
        LinearGradient(
          colors: [t.colorScheme.coldTint, t.colorScheme.coldTint],
        ),
      ],
      // Its tone is its tint, its mark and its head's ink; its edge is the
      // lit hairline by day (never a dark line on glass) and the cold edge by
      // night.
      ring: frostedLitEdge(t, t.colorScheme.coldEdge),
      shadows: t.shadows.tile,
      padding:
          padding?.resolve(Directionality.of(context)) ??
          FrostedChromeMetrics.bannerInset,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: FrostedChromeMetrics.bannerGap,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: t.glass.plane,
            ),
            child: SizedBox(
              width: FrostedChromeMetrics.bannerMark,
              height: FrostedChromeMetrics.bannerMark,
              child: IconTheme.merge(
                data: IconThemeData(
                  size: FrostedChromeMetrics.bannerMarkGlyph,
                  color: t.colorScheme.cold,
                ),
                child: icon,
              ),
            ),
          ),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: FrostedChromeMetrics.rowLineGap,
              children: [
                frostedText(
                  context,
                  title,
                  t.textTheme.titleMedium.semibold.c(t.colorScheme.cold),
                ),
                frostedText(
                  context,
                  body,
                  t.textTheme.bodyMedium
                      .c(t.colorScheme.textPrimary)
                      .line(18.2),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(DiagnosticsProperty<Widget>('icon', icon))
      ..add(DiagnosticsProperty<Widget>('title', title))
      ..add(DiagnosticsProperty<Widget>('body', body))
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'padding',
          padding,
          defaultValue: null,
        ),
      );
  }
}
