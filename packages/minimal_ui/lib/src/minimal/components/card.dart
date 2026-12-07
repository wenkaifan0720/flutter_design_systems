import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../chrome_metrics.dart';
import '../component_themes.dart';
import '../helpers/face.dart';
import '../helpers/kit_paint.dart';
import '../helpers/styled.dart';
import '../knobs.dart';
import '../theme.dart';
import 'pressable.dart';

/// The container for grouped content: the surface inside a 1 px hairline on
/// the theme's card radius, and never a shadow — Minimal separates what
/// sits on the page with rules, not elevation.
///
/// [treatment] sets it off the page, the theme's
/// [MinimalThemeData.cardTreatment] unless given: [MinimalCardTreatment.flat]
/// is the quiet panel, the same hairline around the [MinimalThemeData.muted]
/// fill, for a strip of figures or an aside that should read as a well
/// rather than a sheet of paper; `raised` lifts it on the small shadow,
/// `tinted` and `inset` fill it. `selected: true`
/// draws the hairline in the text colour, [MinimalThemeData.foreground], on the same
/// surface, no tint (the picked plan, the current workspace). With [onPressed]
/// the whole card is one
/// control with the system's pressed overlay and focus ring.
///
/// Rows, row groups and gutter sections inside a card read it
/// ([MinimalCard.rowInsetOf]) and stand their text at [inset] from the card's
/// edge whatever the card's own padding: in a padless card they pad
/// themselves, in a padded one they take no side padding of their own.
/// Never a wrapper around a page's main list; a short settings-style group
/// of rows stands in a card through `MinimalListSection(inset: true)`.
///
/// [style] dresses one card, `components.card` every one, resolved with
/// [WidgetState.selected] when chosen: fill, edge or side, overlay, shape
/// (else `shapes.medium`) and padding (under [padding]). `t.borderWidth`
/// is its border.
///
/// ```dart
/// MinimalCard(child: summary)
/// ```
class MinimalCard extends StatelessWidget {
  /// A card around [child].
  const MinimalCard({
    super.key,
    required this.child,
    this.padding,
    this.onPressed,
    this.treatment,
    this.selected,
    this.semanticLabel,
    this.style,
    this.focusNode,
    this.autofocus = false,
  });

  /// A card's own padding, and the side inset of the rows standing in it:
  /// the sheet card's measure, so a card and a sheet read as one family.
  static const double inset = MinimalChromeMetrics.sheetPad;

  /// Its content.
  final Widget child;

  /// The space inside the border; null takes the style's, else [inset] all
  /// round.
  final EdgeInsetsGeometry? padding;

  /// This card's style, over `components.card`.
  /// It reads `fill`, `edge`, `side`, `shape`, `borderRadius`, `corners`,
  /// `padding`, `depth`, `shadows` and `tapTargetSize`.
  final MinimalStyle? style;

  /// Makes the whole card one control. Null is a static card.
  final VoidCallback? onPressed;

  /// How this card sets itself off the page; null takes the theme's
  /// [MinimalThemeData.cardTreatment].
  final MinimalCardTreatment? treatment;

  /// Whether this card is the chosen option of a set: true draws its
  /// hairline in the text colour and announces selected, false announces
  /// an unselected option, null (the default) is a card that is not one of
  /// a set.
  final bool? selected;

  /// What a screen reader announces for a tappable card whose content says
  /// nothing in words.
  final String? semanticLabel;

  /// Whether [context] stands inside a [MinimalCard].
  static bool contains(BuildContext context) => _scope(context) != null;

  /// The side padding a row standing in the card around [context] takes so
  /// its text sits at [inset] from the card's edge: [inset] in a padless
  /// card, nothing in a card already padded by [inset]. Null outside a
  /// card.
  static EdgeInsets? rowInsetOf(BuildContext context) {
    final padding = _scope(context)?.padding;
    if (padding == null) return null;
    return EdgeInsets.only(
      left: math.max(0, inset - padding.left),
      right: math.max(0, inset - padding.right),
    );
  }

  /// The fill of the card around [context] — what a ring or a cut-out
  /// standing in the card paints to read as the card's own background. Null
  /// outside a card.
  static Color? backgroundOf(BuildContext context) => _scope(context)?.fill;

  /// The fill of the card around [context]; the same as [backgroundOf].
  @Deprecated('Use backgroundOf. This was deprecated in minimal_ui 4.1.0.')
  static Color? groundOf(BuildContext context) => backgroundOf(context);

  static _MinimalCardScope? _scope(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_MinimalCardScope>();

  /// {@macro minimal.focusNode}
  final FocusNode? focusNode;

  /// {@macro minimal.autofocus}
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final chosen = selected ?? false;
    final layers = <MinimalStyle?>[style, t.components.card];
    final so = RawStyleOf(layers, minimalStates(selected: chosen));
    final shape = so.outline(t, RawCorner.medium);
    final padding =
        (this.padding ?? so.paddingIn(context))?.resolve(
          Directionality.maybeOf(context),
        ) ??
        const EdgeInsets.all(inset);
    final treatment = this.treatment ?? t.cardTreatment;
    final fill =
        so.backgroundColor ??
        switch (treatment) {
          MinimalCardTreatment.outlined ||
          MinimalCardTreatment.raised => t.card,
          MinimalCardTreatment.flat => t.muted,
          MinimalCardTreatment.tinted => t.primarySubtle,
          MinimalCardTreatment.inset => t.sunken,
        };
    // One keyline region: what stands in the card starts and ends on its
    // padding's lines (ui_core's keyline check reads it).
    final box = _box(padding, shape, fill, so, chosen, t, treatment);
    if (onPressed == null) {
      return selected == null
          ? box
          : Semantics(container: true, selected: selected, child: box);
    }
    return MinimalPressable(
      focusNode: focusNode,
      autofocus: autofocus,
      onPressed: onPressed,
      shape: shape,
      style: so.press,
      semanticLabel: semanticLabel,
      selected: selected,
      child: box,
    );
  }

  Widget _box(
    EdgeInsets padding,
    OutlinedBorder shape,
    Color fill,
    RawStyleOf so,
    bool chosen,
    MinimalThemeData t,
    MinimalCardTreatment treatment,
  ) {
    // A raised or tinted card draws no rim until it is chosen; the rim lerps
    // to ink as the card is chosen (Minimal's short fade).
    final rimless =
        treatment == MinimalCardTreatment.raised ||
        treatment == MinimalCardTreatment.tinted;
    final side = rimless && !chosen && so.side == null && so.sideColor == null
        ? BorderSide.none
        : so.borderSide(chosen ? t.foreground : t.border, t.borderWidth);
    return MinimalAnimatedBox(
      // The rim's width is kept clear inside, as a border under the content
      // would keep it.
      padding: padding + EdgeInsets.all(side.strokeInset),
      decoration: minimalFrame(
        shape,
        fill: fill,
        // A raised card's own lift, at a style's `depth` or as its
        // `shadows` give.
        shadows: so.lift(
          t,
          treatment == MinimalCardTreatment.raised ? t.shadowSm : null,
        ),
      ),
      // The rim is drawn over what stands inside: a row's opaque fill at a
      // corner would otherwise cover the inner half of the rim's arc, and
      // the corner read notched.
      foregroundDecoration: minimalFrame(shape, side: side),
      // The rows inside run to the hairline, so the card clips them to its
      // corners (a pressed row's wash, a selected row's tint).
      clipBehavior: Clip.antiAlias,
      builder: (context, _) => _MinimalCardScope(
        padding: padding,
        fill: fill,
        child: MinimalBackgroundFill(fill: fill, child: child),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'padding',
          padding,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      )
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(
        EnumProperty<MinimalCardTreatment>(
          'treatment',
          treatment,
          defaultValue: null,
        ),
      )
      ..add(DiagnosticsProperty<bool>('selected', selected, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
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

/// Marks the subtree of a [MinimalCard] for [MinimalCard.contains], with the
/// card's padding and fill.
class _MinimalCardScope extends InheritedWidget {
  const _MinimalCardScope({
    required this.padding,
    required this.fill,
    required super.child,
  });

  final EdgeInsets padding;
  final Color fill;

  @override
  bool updateShouldNotify(_MinimalCardScope oldWidget) =>
      padding != oldWidget.padding || fill != oldWidget.fill;
}
