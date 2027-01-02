/// Cards ([FrostedCard], [FrostedCardHeader]), rows ([FrostedListTile],
/// [FrostedRowEnd], [FrostedRowGroup], [FrostedMonthDivider]), labels with
/// values ([FrostedDescriptionList], [FrostedKeyValue]), and notes
/// ([FrostedSuggestion], [FrostedNote], [FrostedNoteHero], [FrostedNudge],
/// [FrostedBanner]).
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

/// The kinds of card. For Frosted's own components; [FrostedCard] has a
/// constructor for each kind that an app needs.
enum FrostedCardVariant {
  /// Plain glass.
  plain,

  /// With a line in several colours along the top.
  rim,

  /// With that line and a hue that comes from the top corner.
  record,

  /// With that line and a hue that comes from the top, and its content in the
  /// middle.
  hero,

  /// With a hue that comes from the top corner at the end.
  account,

  /// In a pale hue with a border in it.
  insight,

  /// Very pale, for something that doesn't exist yet.
  ghost,

  /// Plain glass, with padding for rows.
  list,
}

/// A card of glass. [FrostedCard.rim] has a line in several colours at the top,
/// [FrostedCard.record] and [FrostedCard.hero] also a pale [hue], and
/// [FrostedCard.ghost] is for something that doesn't exist yet.
///
/// With [onPressed] the whole card is a link, which a screen reader reads as
/// [semanticLabel].
///
/// ```dart
/// FrostedCard(child: Text('On pace'))
/// ```
///
/// ```dart
/// FrostedCard.record(hue: t.hues.cyan, child: body)
/// ```
class FrostedCard extends StatelessWidget {
  /// A plain card.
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

  /// A card with a line in several colours at the top.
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

  /// A card with that line and a pale [hue] from the top corner, for the top of
  /// a page.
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

  /// A card with that line and a pale [hue] from the top, with its content in
  /// the middle.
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

  /// A very pale card for something that doesn't exist yet.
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

  /// The content.
  final Widget child;

  /// The colour of [FrostedCard.record] and [FrostedCard.hero].
  final FrostedHue? hue;

  /// The padding; null uses the default.
  final EdgeInsetsGeometry? padding;

  /// Called when it is pressed; null for a card without an action.
  final VoidCallback? onPressed;

  /// {@macro frosted.focusNode}
  final FocusNode? focusNode;

  /// {@macro frosted.autofocus}
  final bool autofocus;

  /// Its name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [FrostedComponentThemes.card], also in the states
  /// `hovered`, `focused` and `pressed` when it is a link. [padding] comes
  /// before its `padding`.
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
  /// Doesn't use `iconColor` and `iconSize`. Also uses `overlayColor`.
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

/// A card of any [FrostedCardVariant], for Frosted's own components. For a page
/// use [FrostedCard].
class FrostedVariantCard extends StatelessWidget {
  /// A card of a [variant] with [child].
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

  /// The content.
  final Widget child;

  /// The kind of card.
  final FrostedCardVariant variant;

  /// The colour of the kinds that have one.
  final FrostedHue? hue;

  /// The padding; null uses the default.
  final EdgeInsetsGeometry? padding;

  /// Called when it is pressed; null for a card without an action.
  final VoidCallback? onPressed;

  /// {@macro frosted.focusNode}
  final FocusNode? focusNode;

  /// {@macro frosted.autofocus}
  final bool autofocus;

  /// Its name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [FrostedComponentThemes.card].
  ///
  /// Doesn't use `iconColor` and `iconSize`. Also uses `overlayColor`.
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

/// An oval patch of [color] round the point [cx], [cy], that fades out at [to],
/// with [rx] and [ry] as shares of the box.
RadialGradient _radial(
  Color color, {
  required double rx,
  required double ry,
  required double cx,
  required double cy,
  required double to,
}) {
  final ellipse = FrostedEllipse(rx: rx, ry: ry, cx: cx, cy: cy);
  return RawRadialGradient(
    center: ellipse.center,
    radius: 1,
    colors: [color, color.withValues(alpha: 0)],
    stops: [0, to],
    transform: ellipse,
  );
}

/// The gradient of [FrostedCardVariant.insight].
LinearGradient _insightWash(FrostedHue hue) {
  final mixed = frostedCssStops(
    [hue.tintSolid, hue.tint, hue.tint.withValues(alpha: 0)],
    stops: const [0, 0.45, 1],
  );
  return RawLinearGradient(
    colors: mixed.colors,
    stops: mixed.stops,
    transform: const FrostedCssAngle(160),
  );
}

/// Draws a thin line above [child].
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

/// The header of a card: a [title], and at the end [trailing], such as a text
/// or a small button.
///
/// ```dart
/// FrostedCardHeader(Text('Transactions'), trailing: Text('32 in October', style: t.textTheme.bodySmall))
/// ```
class FrostedCardHeader extends StatelessWidget {
  /// A header with a [title].
  const FrostedCardHeader(this.title, {this.trailing, this.style, super.key});

  /// The title.
  final Widget title;

  /// What is at the end.
  final Widget? trailing;

  /// Its style, over [FrostedComponentThemes.sectionHeader], for the surface
  /// round it, its text and its icons.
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
    final header = Padding(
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
    // For the contents of a page.
    final name = frostedPlainText(title);
    return name == null
        ? header
        : RawContentsHeading(
            label: name,
            includeSemantics: false,
            child: header,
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

/// The title of a section on the page, with a text ([aside]) or a button
/// ([trailing]) at the end. In a window from 1024 wide it isn't shown, because
/// the cards there have headers of their own.
///
/// ```dart
/// FrostedSectionHeader(Text('Accounts'), aside: Text('5 accounts'))
/// ```
class FrostedSectionHeader extends StatelessWidget {
  /// A title for a section.
  const FrostedSectionHeader(
    this.title, {
    this.aside,
    this.trailing,
    this.style,
    super.key,
  });

  /// The title.
  final Widget title;

  /// The text at the end.
  final Widget? aside;

  /// What is at the end, after [aside].
  final Widget? trailing;

  /// Its style, over [FrostedComponentThemes.sectionHeader], for the surface
  /// round it, its text and its icons.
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
    final header = Padding(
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
    // For the contents of a page.
    final name = frostedPlainText(title);
    return name == null
        ? header
        : RawContentsHeading(
            label: name,
            includeSemantics: false,
            child: header,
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

/// A row of a list: a [leading] mark, a [title] with a [meta] line below it,
/// and what is at the end ([trailing]). With [onPressed] it is a link, and
/// [selected] marks the current row. A screen reader reads it as one.
///
/// ```dart
/// FrostedListTile(leading: FrostedMonogram('Blue Fern Café', hue: t.hues.coral), title: Text('Blue Fern Café'), meta: Text('Dining out · 8:12 AM'), trailing: const FrostedAmount(-6.75), onPressed: open)
/// ```
class FrostedListTile extends StatelessWidget {
  /// A row with a [title].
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

  /// What is before the title, such as an avatar.
  final Widget? leading;

  /// The title.
  final Widget title;

  /// The text below the title.
  final Widget? meta;

  /// What is at the end, such as a value.
  final Widget? trailing;

  /// A column between the title and the end, as on a desktop.
  final Widget? mid;

  /// A control after the end of the row, such as a menu button, which is
  /// pressed and read by a screen reader on its own.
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

  /// Called when it is pressed; null for no action.
  final VoidCallback? onPressed;

  /// Whether [onPressed] opens something on the same page, as a dialog. A
  /// screen reader reads a button then, instead of a link.
  final bool opensInPlace;

  /// {@macro frosted.focusNode}
  final FocusNode? focusNode;

  /// {@macro frosted.autofocus}
  final bool autofocus;

  /// Whether it can be used.
  final bool enabled;

  /// Whether it is the current row.
  final bool selected;

  /// How many lines the title can have, before it is cut off.
  final int titleLines;

  /// Its style, over [FrostedComponentThemes.listTile], also in the state
  /// `selected`. The colours and the shape are those of the selected row's
  /// background.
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
  /// Doesn't use `iconColor` and `iconSize`. Also uses `overlayColor`.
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
      return _pressable(
        t,
        s,
        plate,
        _marked(context, t, s, plate, rowWith(null)),
      );
    }
    // The control stands on the pressed row, which is lit under it, on the
    // one plate under both: never inside the row's merged node.
    return FrostedDim(
      off: !enabled,
      child: _marked(
        context,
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

  /// The [words] with the [mid] column and [trailing], which get at most two
  /// thirds of the width.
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

  /// The [row] on the background of the selected one.
  Widget _marked(
    BuildContext context,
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
    // A card is as white in light mode, so there it is two coats darker.
    final onCard = s.fill == null && !t.isDark && FrostedOnGlass.of(context);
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
            color: onCard
                ? t.glass.tint
                : s.fill ?? t.glass.plane.withValues(alpha: _markFill),
            overlayColor: s.overlay ?? (onCard ? t.glass.tint : null),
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

  /// The [row] as one control. With [dim] false it isn't made pale here when it
  /// is disabled.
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

/// The end of a row: an [amount] above a small [note], as "Pending", perhaps in
/// the colour of [noteTone].
///
/// ```dart
/// FrostedRowEnd(amount: const FrostedAmount(-6.75), note: Text('Pending'), noteIcon: Icon(FrostedGlyphs.clock))
/// ```
class FrostedRowEnd extends StatelessWidget {
  /// The end of a row with an [amount].
  const FrostedRowEnd({
    required this.amount,
    this.note,
    this.noteIcon,
    this.noteTone,
    this.style,
    super.key,
  });

  /// The amount.
  final Widget amount;

  /// The text below the amount.
  final Widget? note;

  /// The icon before the note.
  final Widget? noteIcon;

  /// What the note means, which gives its colour; null is grey.
  final FrostedTone? noteTone;

  /// Its style, over [FrostedComponentThemes.row], for the surface round it,
  /// its text and its icons.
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

/// Rows in a column, with [hairlines] between them, or with a [timeline] that
/// connects their dates.
///
/// ```dart
/// FrostedRowGroup(children: [row, row])
/// ```
class FrostedRowGroup extends StatelessWidget {
  /// A group of rows.
  const FrostedRowGroup({
    required this.children,
    this.timeline = false,
    this.hairlines = false,
    this.style,
    super.key,
  });

  /// The rows.
  final List<Widget> children;

  /// Whether a line connects the dates of the rows.
  final bool timeline;

  /// Whether there are thin lines between the rows.
  final bool hairlines;

  static bool _isRow(Widget w) => w is FrostedListTile;

  /// Its style, over [FrostedComponentThemes.listSection], for the surface
  /// round it, its text and its icons. In a [FrostedListSection] it uses only
  /// its own.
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

/// The name of a month in a long list, below a thin line.
///
/// ```dart
/// FrostedMonthDivider(Text('September 2026'))
/// ```
class FrostedMonthDivider extends StatelessWidget {
  /// A month with its [label].
  const FrostedMonthDivider(this.label, {this.style, super.key});

  /// The name of the month.
  final Widget label;

  /// Its style, over [FrostedComponentThemes.sectionHeader], for the surface
  /// round it, its text and its icons.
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

/// A [label] with its [value] in a [FrostedDescriptionList], and perhaps a
/// [subtitle] below the value. With [onPressed] the row is a link with an
/// arrow. A value that doesn't fit beside the label is below it.
///
/// ```dart
/// FrostedKeyValue(label: Text('Held in'), value: Text('Savings ·· 9015'), onPressed: openSavings)
/// ```
class FrostedKeyValue extends StatelessWidget {
  /// A [label] with a [value].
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

  /// The label.
  final Widget label;

  /// The value, at the end or below the label.
  final Widget? value;

  /// A widget instead of [value]. One that takes the whole width is below the
  /// label.
  final Widget? valueWidget;

  /// The text below the value.
  final Widget? subtitle;

  /// Called when it is pressed; null for no action.
  final VoidCallback? onPressed;

  /// {@macro frosted.focusNode}
  final FocusNode? focusNode;

  /// {@macro frosted.autofocus}
  final bool autofocus;

  /// What is after the value.
  final Widget? trailing;

  /// Its style, over [FrostedComponentThemes.keyValue], for the surface round
  /// it, its text and its icons.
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

/// Marks a row that follows another, so that it draws the thin line at its top.
class _Ruled extends InheritedWidget {
  const _Ruled({required super.child});

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Ruled>() != null;

  @override
  bool updateShouldNotify(_Ruled oldWidget) => false;
}

/// A [FrostedKeyValue] as a row, or in a grid as a cell with the label above
/// the value.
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

/// A value with the text below it: both end at the end of the row beside a
/// label, and both start at the start below it.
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

/// A list of labels with their values, with thin lines between them. With
/// [grid] there are three side by side on a desktop.
///
/// ```dart
/// FrostedDescriptionList(children: [FrostedKeyValue(label: Text('Status'), value: Text('Pending')), FrostedKeyValue(label: Text('Card'), value: Text('Harbor Card ·· 7730'))])
/// ```
class FrostedDescriptionList extends StatelessWidget {
  /// A list of labels with their values.
  const FrostedDescriptionList({
    required this.children,
    this.grid = false,
    this.style,
    super.key,
  });

  /// The rows.
  final List<FrostedKeyValue> children;

  /// Whether there are three side by side on a desktop.
  final bool grid;

  /// Its style, over [FrostedComponentThemes.keyValue], for the surface round
  /// it, its text and its icons.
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

/// A suggestion on a card in a pale [hue]: an [icon], a [title] with a
/// [subtitle], and perhaps a button at the end. With [onPressed] the whole card
/// is a button.
///
/// ```dart
/// FrostedSuggestion(icon: Icon(FrostedGlyphs.sparkles), title: Text(r'Suggested $275'), subtitle: Text('Your September and October average'), hue: t.hues.coral)
/// ```
class FrostedSuggestion extends StatelessWidget {
  /// A suggestion with a [title].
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

  /// The icon.
  final Widget icon;

  /// The title.
  final Widget title;

  /// The text below the title.
  final Widget subtitle;

  /// The colour.
  final FrostedHue hue;

  /// What is at the end, such as a button.
  final Widget? trailing;

  /// Called when it is pressed; null for no action.
  final VoidCallback? onPressed;

  /// {@macro frosted.focusNode}
  final FocusNode? focusNode;

  /// {@macro frosted.autofocus}
  final bool autofocus;

  /// Its style, over [FrostedComponentThemes.note], for its surface, its size,
  /// its text and its icons.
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

/// The dot for something unread.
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

/// A notification in a list: a [lead] mark, a [title], a text ([body]), and the
/// time ([when]). With [unread] it has a dot, and with [onPressed] it is a
/// link.
///
/// ```dart
/// FrostedNote(lead: FrostedMonogram('Northwind Studio'), title: Text('Invoice paid'), body: Text('Northwind Studio paid invoice 1042.'), when: Text('Fri, Oct 23 · 6:31 AM'), onPressed: open)
/// ```
class FrostedNote extends StatelessWidget {
  /// A notification with a [title].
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

  /// The mark at the start.
  final Widget lead;

  /// The title.
  final Widget title;

  /// The text.
  final Widget body;

  /// When it came.
  final Widget? when;

  /// Whether it is unread, which adds a dot and makes the title bolder.
  final bool unread;

  /// Called when it is pressed; null for no action.
  final VoidCallback? onPressed;

  /// {@macro frosted.focusNode}
  final FocusNode? focusNode;

  /// {@macro frosted.autofocus}
  final bool autofocus;

  /// Its style, over [FrostedComponentThemes.note], for the surface round it,
  /// its text and its icons.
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

/// The newest notification on a card of its own, with a large [mark], a
/// [title], a text ([body]), the time ([when]), and an [action]. With
/// [onPressed] the whole card is a link.
///
/// ```dart
/// FrostedNoteHero(mark: const FrostedIconMark(Icon(FrostedGlyphs.receipt), size: FrostedMarkSize.large), when: Text('New · Today · 9:00 AM'), title: Text('Rent is due in 4 days'), body: Text(r'$1,150.00 to Linden Court Apartments on Nov 1.'), action: Text('See your bills'), onPressed: openBills)
/// ```
class FrostedNoteHero extends StatelessWidget {
  /// A notification with a [title].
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

  /// The large mark.
  final Widget mark;

  /// When it came.
  final Widget when;

  /// The title.
  final Widget title;

  /// The text.
  final Widget body;

  /// The label of the link at the bottom.
  final Widget? action;

  /// Called when it is pressed; null for no action.
  final VoidCallback? onPressed;

  /// {@macro frosted.focusNode}
  final FocusNode? focusNode;

  /// {@macro frosted.autofocus}
  final bool autofocus;

  /// The colour behind it.
  final FrostedHue? hue;

  /// Whether it is unread.
  final bool unread;

  /// Its name for a screen reader.
  final String? label;

  /// Its style, over [FrostedComponentThemes.note], for its surface, its size,
  /// its text and its icons.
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

/// A hint in a line, with an [icon], a [text] and perhaps a button as [action].
/// It is orange, or green with [ok] for good news.
///
/// ```dart
/// FrostedNudge(Text(r'Add $110 to stay on track.'), action: FrostedButton(size: FrostedButtonSize.small, onPressed: add, child: Text(r'Add $110')))
/// ```
///
/// ```dart
/// FrostedNudge(Text(r'On track for next October at $100 a month.'), ok: true)
/// ```
class FrostedNudge extends StatelessWidget {
  /// A hint with a [text].
  const FrostedNudge(
    this.text, {
    this.icon,
    this.ok = false,
    this.action,
    this.style,
    super.key,
  });

  /// The text.
  final Widget text;

  /// The icon; null uses a clock, or a check mark with [ok].
  final Widget? icon;

  /// Whether it is good news, which makes it green.
  final bool ok;

  /// The button at the end.
  final Widget? action;

  /// Its style, over [FrostedComponentThemes.note], for its surface, its size,
  /// its text and its icons.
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

/// A notice that stays on the page, in a cold blue: an [icon], a [title] and a
/// text ([body]), as for a frozen card.
///
/// ```dart
/// FrostedBanner(icon: Icon(FrostedGlyphs.snowflake), title: Text('Your card is frozen'), body: Text('New purchases and cash withdrawals are declined.'))
/// ```
class FrostedBanner extends StatelessWidget {
  /// A notice with a [title].
  const FrostedBanner({
    required this.icon,
    required this.title,
    required this.body,
    this.padding,
    this.style,
    super.key,
  });

  /// The icon.
  final Widget icon;

  /// The title.
  final Widget title;

  /// The text.
  final Widget body;

  /// The padding; null uses 14 above and below and 16 at the sides.
  final EdgeInsetsGeometry? padding;

  /// Its style, over [FrostedComponentThemes.banner], for its surface, its
  /// size, its text and its icons.
  ///
  /// Also uses `overlayColor`.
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
        RawLinearGradient(
          colors: [t.colorScheme.coldTint, t.colorScheme.coldTint],
        ),
      ],
      // Its tone is its tint, its mark and its head's ink; its edge is the lit
      // hairline in light mode (never a dark line on glass) and the cold edge
      // in dark mode.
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
