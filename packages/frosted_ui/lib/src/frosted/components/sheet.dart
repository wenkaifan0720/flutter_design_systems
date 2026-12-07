import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart'
    show Material, MaterialLocalizations, MaterialType;
import 'package:ui_core/ui_core.dart';

import '../chrome_metrics.dart';
import '../glyphs.dart';
import '../parts/act_row.dart';
import '../parts/face.dart';
import '../parts/field_text.dart';
import '../parts/grabber.dart';
import '../parts/soft_routes.dart';
import '../parts/styled.dart';
import '../parts/words.dart';
import '../theme.dart';
import 'glass.dart';
import 'host.dart';
import 'icon-button/round_button.dart';
import 'menu/menu.dart';

export 'package:ui_core/ui_core.dart' show RawSheetEdge;

/// A sheet's head: its [title] in the sheet's type (the h1 set on a line of 24)
/// and, at its end, the small round close ([close]; none for a dialog that
/// closes by its own Cancel), or at its start the way back ([leading], a sheet
/// that closes back), 12 between, at least 40 tall. The page sheet's top bar
/// draws it, and [FrostedSheetShell] heads its card with it.
///
/// ```dart
/// FrostedSheetHead(title: Text('Category'), close: FrostedIconButton(Icon(FrostedGlyphs.close), semanticLabel: RawWidgetsLocalizations.of(context).closeButtonLabel, size: FrostedIconButtonSize.small, onPressed: close))
/// ```
class FrostedSheetHead extends StatelessWidget {
  /// Creates a [FrostedSheetHead].
  const FrostedSheetHead({
    required this.title,
    this.close,
    this.leading,
    this.actions = const [],
    this.style,
    super.key,
  });

  /// The sheet's name.
  final Widget title;

  /// The way back before the title; null draws none.
  final Widget? leading;

  /// The close at the head's end; null draws none.
  final Widget? close;

  /// Controls before the close.
  final List<Widget> actions;

  /// This head's own style: a plate under the head, its edge or side, shape, padding and least size, and the title's and glyphs' colour and style ([FrostedStyled]), each per state.
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth` and `shadows`.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.frostedTheme;
    final head = ConstrainedBox(
      constraints: const BoxConstraints(
        minHeight: FrostedChromeMetrics.sheetHead,
      ),
      child: Row(
        spacing: FrostedChromeMetrics.sheetHeadGap,
        children: [
          ?leading,
          Expanded(
            child: Semantics(
              header: true,
              child: frostedText(
                context,
                title,
                t.textTheme.headlineSmall.line(24),
                cap: true,
              ),
            ),
          ),
          ...actions,
          ?close,
        ],
      ),
    );
    return FrostedStyled(layers: [style], child: head);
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

/// A modal sheet's card, drawn in place: on a phone it rises off the bottom
/// edge, its top corners at 22 and no edge along its foot, the grabber over the
/// head; on a tablet or the desktop (from [FrostedBreakpoints.medium]) it
/// stands centred, 440 wide, every corner at 20 and no grabber. Its surface is
/// Frosted's: white shading to the palest lilac at its foot, a rim of light
/// along its top, its hairline edge and a soft shadow rising over the scrim.
/// The head ([FrostedSheetHead]: the [title] and the close), then the body's
/// [children] 12 under it (a run of [FrostedOption]s with a hairline between
/// each two, as Frosted's group of choices), then the [foot] 16 under that: one
/// button takes the whole width, two share it. The card scrolls once its parts
/// outgrow 88% of the screen (the window less 64 on a tablet or the desktop).
/// For a sheet composed in place; [FrostedSheet.show] presents this same
/// widget, so the two never drift apart.
///
/// ```dart
/// FrostedSheetShell(title: Text('Add money'), foot: [FrostedButton(onPressed: add, child: Text('Add \$250'))], children: [amount, chips, from])
/// ```
class FrostedSheetShell extends StatelessWidget {
  /// Creates a [FrostedSheetShell].
  const FrostedSheetShell({
    required this.title,
    required this.children,
    this.foot = const [],
    this.close = true,
    this.onClose,
    this.closeKey,
    this.safe = false,
    this.style,
    super.key,
  });

  /// The head's title.
  final Widget title;

  /// The body's parts, in order.
  final List<Widget> children;

  /// The acts at the card's foot: one takes the whole width, two share it.
  final List<Widget> foot;

  /// Whether the head carries the close (a dialog that closes by its own
  /// Cancel leaves it out).
  final bool close;

  /// What the close does; null dismisses the sheet's route.
  final VoidCallback? onClose;

  /// A key for the close button, where a tap lands.
  final Key? closeKey;

  /// Apply the bottom safe-area inset inside the card (a phone's sheet).
  final bool safe;

  /// Whether [context] stands on a sheet's card.
  static bool around(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_OnCard>() != null;

  /// The space inside a card: 8 above, 16 at the sides and 24 under on a
  /// phone; 20 above, 24 at the sides and under on a tablet or the
  /// desktop.
  static EdgeInsets padding(BuildContext context) =>
      !FrostedBreakpoints.isCompact(context)
      ? const EdgeInsets.fromLTRB(
          FrostedChromeMetrics.sheetWideSide,
          FrostedChromeMetrics.sheetWideTop,
          FrostedChromeMetrics.sheetWideSide,
          FrostedChromeMetrics.sheetWideBottom,
        )
      : const EdgeInsets.fromLTRB(
          FrostedChromeMetrics.sheetSide,
          FrostedChromeMetrics.sheetTop,
          FrostedChromeMetrics.sheetSide,
          FrostedChromeMetrics.sheetBottom,
        );

  /// The foot's acts in a row: each takes an even share
  /// of the width, the gap of the width apart; when one doesn't fit its share
  /// they stack, the confirming one (the last) on top.
  static Widget footOf(List<Widget> acts) => FrostedActBar(acts);

  /// The body's parts in order, a hairline between two consecutive
  /// [FrostedOption]s: drawn on the later one's top inside its own 52, so
  /// options stand 52 apart.
  static Iterable<Widget> _grouped(List<Widget> parts) sync* {
    for (final (i, part) in parts.indexed) {
      yield i > 0 && part is FrostedOption && parts[i - 1] is FrostedOption
          ? _Ruled(child: part)
          : part;
    }
  }

  /// This sheet's own style, over `FrostedThemeData.components.sheet`: the card's fill, its edge and its shape, each per state.
  ///
  /// Reads only `fill`, `edge`, `side`, `shape`, `borderRadius`, `corners`,
  /// `padding`, `minimumSize`, `maximumSize`, `fixedSize`, `textStyle`,
  /// `iconSize`, `depth` and `shadows`.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.frostedTheme;
    final wide = !FrostedBreakpoints.isCompact(context);
    final inset = safe && !wide ? MediaQuery.paddingOf(context).bottom : 0.0;
    final s = FrostedStyleLayers(
      style,
      t.components.sheet,
      const <WidgetState>{},
      t,
    );
    final pad = s.paddingIn(Directionality.of(context)) ?? padding(context);
    return FrostedSheetCard(
      style: style,
      child: SingleChildScrollView(
        padding: pad.copyWith(bottom: pad.bottom + inset),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!wide) const FrostedGrabber(),
            FrostedSheetHead(
              title: frostedText(
                context,
                title,
                s.textStyle ?? const TextStyle(),
              ),
              close: close
                  ? FrostedIconButton(
                      const FrostedGlyph(RawGlyph.close),
                      key: closeKey,
                      style: s.iconSize == null
                          ? null
                          : FrostedStyle.from(iconSize: s.iconSize),
                      semanticLabel: RawWidgetsLocalizations.of(context)
                          .closeButtonLabel,
                      size: FrostedIconButtonSize.small,
                      onPressed:
                          onClose ?? () => Navigator.of(context).maybePop(),
                    )
                  : null,
            ),
            const SizedBox(height: FrostedChromeMetrics.sheetBodyGap),
            ..._grouped(children),
            // The source's acts stand in its form's body (`.sheet-b--form
            // { gap: 16px }`), 16 under the last part, not the sheet's 12.
            if (foot.isNotEmpty) ...[
              const SizedBox(height: FrostedChromeMetrics.sheetFormFootGap),
              footOf(foot),
            ],
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
      )
      ..add(DiagnosticsProperty<Widget>('title', title))
      ..add(FlagProperty('close', value: close, ifFalse: 'close: false'))
      ..add(ObjectFlagProperty<VoidCallback>.has('onClose', onClose))
      ..add(DiagnosticsProperty<Key>('closeKey', closeKey, defaultValue: null))
      ..add(FlagProperty('safe', value: safe, ifTrue: 'safe'));
  }
}

/// The card a sheet stands on: the sheet's surface (on a phone open at its foot,
/// on a tablet or the desktop a whole dialog with its own shadow), its content
/// clipped to its corners and marked as on a card ([FrostedSheetShell.around]).
/// Plumbing of the sheets; a page never places one.
///
/// ```dart
/// FrostedSheetCard(child: FrostedSheetShell(title: Text('Category'), children: options))
/// ```
class FrostedSheetCard extends StatelessWidget {
  /// Creates a [FrostedSheetCard].
  const FrostedSheetCard({required this.child, this.style, super.key});

  /// The sheet.
  final Widget child;

  /// This card's own style, over `FrostedThemeData.components.sheet`: its fill, its edge and its shape, each per state.
  ///
  /// Reads only `fill`, `edge`, `side`, `shape`, `borderRadius`, `corners`,
  /// `minimumSize`, `maximumSize`, `fixedSize`, `depth` and `shadows`.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.frostedTheme;
    final wide = !FrostedBreakpoints.isCompact(context);
    // The theme's sheet style: a phone's sheet is open at its foot, so only
    // the dialog a sheet becomes on a tablet or the desktop takes its shape.
    final s = FrostedStyleLayers(
      style,
      t.components.sheet,
      const <WidgetState>{},
      t,
    );
    final (cut, corner) = wide
        ? s.surface(
            FrostedCorners.large,
            FrostedStyleLayers.stockLarge,
            t.corner(
              RawCorner.extraLarge,
              FrostedChromeMetrics.sheetWideRadius,
            ),
          )
        : (null, t.corner(RawCorner.extraLarge, FrostedCorners.r22));
    final radius = wide
        ? BorderRadius.circular(corner)
        : BorderRadius.vertical(top: Radius.circular(corner));
    final fill = s.fill;
    final (edge, edges) = s.side == null
        ? (null, EdgeInsets.zero)
        : s.edgeOf(null, FrostedStrokes.regular);
    final card = Material(
      // Text defaults for a sheet composed above any Material; paints
      // nothing.
      type: MaterialType.transparency,
      // What an app puts here reads Frosted's typeface.
      textStyle: frostedMaterialBodyStyle(context.frostedTheme),
      // `.sheet { box-shadow: var(--rim), 0 0 0 1px ..., 0 -18px 48px ... }`:
      // the edge is a ring round the face, taking no room of its own (a
      // face's edge stood the whole sheet 1 in from its sides and 1 under its
      // top: every part 1 right, 1 narrower and 1 low).
      child: FrostedGlass(
        material: FrostedMaterial.slab,
        radius: radius,
        shape: cut,
        color: fill,
        edge: edge,
        edges: edges,
        sheen: t.glass.rim,
        shadows: [
          ...(s.lift((wide ? t.shadows.dialog : t.shadows.sheet))),
          // A style's side is drawn in place of the ring.
          if (s.side == null)
            BoxShadow(
              color: s.edge ?? t.glass.sheetEdge,
              spreadRadius: FrostedStrokes.regular,
            ),
        ],
        clipChild: true,
        child: _OnCard(child: child),
      ),
    );
    final room = s.sizeConstraints;
    if (!wide) {
      return room == null
          ? card
          : ConstrainedBox(constraints: room, child: card);
    }
    // On the desktop a sheet is the dialog it becomes, at its width: one
    // composed in place on a wide page stands at that width at the column's
    // start, its foot's acts a sheet's, not a page's.
    return LayoutBuilder(
      builder: (context, box) =>
          box.maxWidth <= FrostedChromeMetrics.sheetWideWidth
          ? card
          : Align(
              alignment: AlignmentDirectional.topStart,
              heightFactor: 1,
              child: ConstrainedBox(
                constraints:
                    room ??
                    const BoxConstraints.tightFor(
                      width: FrostedChromeMetrics.sheetWideWidth,
                    ),
                child: card,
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

/// Marks a sheet's card ([FrostedSheetShell.around]).
class _OnCard extends InheritedWidget {
  const _OnCard({required super.child});

  @override
  bool updateShouldNotify(_OnCard oldWidget) => false;
}

/// A sheet, and the ways to present one. As a widget, the panel of a side
/// sheet (shadcn's Sheet): the full height at the screen's [edge], the
/// sheet's surface with its rim and drop, its inner corners on the sheet's
/// radius, the head ([FrostedSheetHead]: [title] and the close) over the
/// scrolling [children] and the [foot]'s acts. [showSide] raises one
/// (ui_core's [RawSideSheetRoute]: a scrim, a drag towards its edge, the
/// system back or Escape close it, focus returning to the control).
///
/// [show] raises a transient sheet from a control (a category, an amount, a
/// confirm) off the bottom edge on a phone and centred as a dialog on a
/// tablet or the desktop; [pageRoute] is the route a declared sheet PAGE rides,
/// created on the root navigator by the route code ([FrostedSheetPage]):
/// that page is a plain `FrostedScaffold`, whose bar becomes the sheet's
/// head with its close. A tap on the scrim, the system back or the close
/// dismisses them.
///
/// ```dart
/// final picked = await FrostedSheet.show<String>(context, title: 'Category', builder: (context) => [options]);
/// ```
///
/// ```dart
/// FrostedSheet.showSide<void>(context, title: 'Filters', builder: (context) => [FrostedSwitchRow(label: Text('Only unread'), value: unread, onChanged: setUnread)])
/// ```
class FrostedSheet extends StatelessWidget {
  /// A side sheet's panel at [edge], headed by [title].
  const FrostedSheet({
    required this.title,
    required this.children,
    this.foot = const [],
    this.edge = RawSheetEdge.end,
    this.onClose,
    this.style,
    super.key,
  });

  /// The head's title.
  final Widget title;

  /// The body's parts, in order, 12 apart.
  final List<Widget> children;

  /// The acts at the panel's foot: one takes the whole width, two share it.
  final List<Widget> foot;

  /// The screen edge the panel stands at, in reading terms: the end is the
  /// right in English and the left in Arabic. Its corners are rounded on
  /// the other side.
  final RawSheetEdge edge;

  /// What the close does; null pops the sheet's route.
  final VoidCallback? onClose;

  /// Raises a side sheet at [edge] over the whole app (the root navigator,
  /// [FrostedHost.navigatorOf]): a [FrostedSheet] headed by [title],
  /// holding [builder]'s parts and [foot]'s acts, [width] wide. Completes
  /// with the value the sheet pops with: null when it is dismissed.
  static Future<T?> showSide<T>(
    BuildContext context, {
    required String title,
    required List<Widget> Function(BuildContext context) builder,
    List<Widget> Function(BuildContext context)? foot,
    RawSheetEdge edge = RawSheetEdge.end,
    double width = FrostedChromeMetrics.sideSheetWidth,
  }) {
    final navigator = FrostedHost.navigatorOf(context);
    final themes = InheritedTheme.capture(from: context, to: navigator.context);
    final (scrim, soften) = _below(context);
    return navigator.push(
      FrostedSoftSideSheetRoute<T>(
        soften: soften,
        edge: edge,
        width: width,
        barrierColor: scrim,
        barrierLabel: MaterialLocalizations.of(context).scrimLabel,
        semanticLabel: title,
        builder: (sheetContext, sheet) => themes.wrap(
          RawRoutePresentationScope(
            presentation: RawRoutePresentation.sheet,
            child: FrostedSheet(
              title: Text(title),
              edge: edge,
              onClose: sheet.close,
              foot: foot?.call(sheetContext) ?? const [],
              children: builder(sheetContext),
            ),
          ),
        ),
      ),
    );
  }

  /// This sheet's own style, over `FrostedThemeData.components.sheet`: the panel's fill and its edge, each per state.
  ///
  /// Reads only `fill`, `edge`, `side`, `shape`, `borderRadius`, `corners`,
  /// `padding`, `minimumSize`, `maximumSize`, `fixedSize`, `textStyle`,
  /// `iconSize`, `depth` and `shadows`.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.frostedTheme;
    final s = FrostedStyleLayers(
      style,
      t.components.sheet,
      const <WidgetState>{},
      t,
    );
    final inner = Radius.circular(
      t.corner(RawCorner.extraLarge, FrostedCorners.r22),
    );
    final ltr = Directionality.of(context) == TextDirection.ltr;
    final atLeft = (edge == RawSheetEdge.start) == ltr;
    final radius = BorderRadius.horizontal(
      left: atLeft ? Radius.zero : inner,
      right: atLeft ? inner : Radius.zero,
    );
    final fill = s.fill;
    final safe = MediaQuery.paddingOf(context);
    final (sideColor, sideEdges) = s.side == null
        ? (null, EdgeInsets.zero)
        : s.edgeOf(null, FrostedStrokes.regular);
    // A style's room inside, the safe area kept clear on top of it.
    final room =
        s.paddingIn(Directionality.of(context)) ??
        const EdgeInsets.fromLTRB(
          FrostedChromeMetrics.sheetWideSide,
          FrostedChromeMetrics.sheetWideTop,
          FrostedChromeMetrics.sheetWideSide,
          FrostedChromeMetrics.sheetWideBottom,
        );
    return s.sized(
      Material(
        type: MaterialType.transparency,
        // What an app puts here reads Frosted's typeface.
        textStyle: frostedMaterialBodyStyle(context.frostedTheme),
        child: FrostedGlass(
          material: FrostedMaterial.slab,
          radius: radius,
          shape: s.given(FrostedCorners.large),
          color: fill,
          edge: sideColor,
          edges: sideEdges,
          sheen: t.glass.rim,
          shadows: [
            ...(s.lift(t.shadows.sheet)),
            if (s.side == null)
              BoxShadow(
                color: s.edge ?? t.glass.sheetEdge,
                spreadRadius: FrostedStrokes.regular,
              ),
          ],
          clipChild: true,
          child: _OnCard(
            child: Padding(
              padding: room.add(
                EdgeInsets.fromLTRB(
                  atLeft ? safe.left : 0,
                  safe.top,
                  atLeft ? 0 : safe.right,
                  safe.bottom,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  FrostedSheetHead(
                    title: s.textStyle == null
                        ? title
                        : DefaultTextStyle.merge(
                            style: s.textStyle,
                            child: title,
                          ),
                    close: FrostedIconButton(
                      const FrostedGlyph(RawGlyph.close),
                      semanticLabel: RawWidgetsLocalizations.of(context)
                          .closeButtonLabel,
                      size: FrostedIconButtonSize.small,
                      style: s.iconSize == null
                          ? null
                          : FrostedStyle.from(iconSize: s.iconSize),
                      onPressed:
                          onClose ?? () => Navigator.of(context).maybePop(),
                    ),
                  ),
                  const SizedBox(height: FrostedChromeMetrics.sheetBodyGap),
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: FrostedChromeMetrics.sheetBodyGap,
                        children: [...FrostedSheetShell._grouped(children)],
                      ),
                    ),
                  ),
                  if (foot.isNotEmpty) ...[
                    const SizedBox(
                      height: FrostedChromeMetrics.sheetFormFootGap,
                    ),
                    FrostedSheetShell.footOf(foot),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// What a sheet does to the page below it at [context]: the materials'
  /// scrim, and the blur the page softens by (none without transparency).
  static (Color, double) _below(BuildContext context) {
    final m = context.frostedTheme.materials;
    return (m.scrim, frostedOpaqueAt(context) ? 0.0 : m.soften);
  }

  /// The rise and the fall at [context] of the routes Frosted times itself
  /// (the action sheet's): none at all under Reduce Motion
  /// ([FrostedMotion.of]). The dialog and the sheets ride ui_core's springs
  /// ([frostedRouteStiffness]).
  static AnimationStyle motionOf(BuildContext context) =>
      FrostedMotion.of(context).moves
      ? const AnimationStyle(
          duration: FrostedChromeMetrics.sheetIn,
          curve: Curves.easeOutCubic,
          reverseDuration: FrostedChromeMetrics.sheetOut,
          reverseCurve: Curves.easeInCubic,
        )
      : AnimationStyle.noAnimation;

  /// The tallest a sheet stands on the screen: 88% of it on a phone, the
  /// window less 64 on a tablet or the desktop.
  static double maxHeight(BuildContext context) {
    final screen = MediaQuery.sizeOf(context).height;
    return !FrostedBreakpoints.isCompact(context)
        ? screen - FrostedChromeMetrics.sheetWideMargin
        : screen * FrostedChromeMetrics.sheetMaxFraction;
  }

  /// Raises a transient sheet over the whole app (the app's root navigator,
  /// [FrostedHost.navigatorOf]): an [FrostedSheetShell] headed by [title],
  /// holding [builder]'s parts and [foot]'s acts. Completes with the value
  /// the sheet pops with: null when it is dismissed (the close, a drag
  /// down, the scrim).
  static Future<T?> show<T>(
    BuildContext context, {
    required String title,
    required List<Widget> Function(BuildContext context) builder,
    List<Widget> Function(BuildContext context)? foot,
    bool close = true,
  }) {
    return raise<T>(
      context,
      (sheetContext) => FrostedSheetShell(
        title: Text(title),
        close: close,
        safe: true,
        foot: foot?.call(sheetContext) ?? const [],
        children: builder(sheetContext),
      ),
      semanticLabel: title.isEmpty ? null : title,
    );
  }

  /// Raises [builder]'s card over the whole app (the app's root navigator,
  /// [FrostedHost.navigatorOf]) as a sheet raises one: off the bottom edge
  /// over the scrim on a phone, centred as a dialog on a tablet or the desktop, the
  /// keyboard riding outside the card. Completes with the value the route
  /// pops with: null when dismissed. A screen reader calls it
  /// [semanticLabel] (null: a sheet, or a dialog on a tablet or the
  /// desktop). [FrostedSheet.show] and [showFrostedBottomSheet] raise
  /// through it.
  static Future<T?> raise<T>(
    BuildContext context,
    WidgetBuilder builder, {
    String? semanticLabel,
  }) {
    final (scrim, soften) = _below(context);
    final navigator = FrostedHost.navigatorOf(context);
    final words = MaterialLocalizations.of(context);
    // As showModalBottomSheet does: the caller's themes ride along.
    final themes = InheritedTheme.capture(from: context, to: navigator.context);
    final most = maxHeight(context);
    Widget shell(BuildContext sheetContext) => RawRoutePresentationScope(
      presentation: RawRoutePresentation.sheet,
      child: builder(sheetContext),
    );
    if (!FrostedBreakpoints.isCompact(context)) {
      return navigator.push(
        FrostedSoftDialogRoute<T>(
          soften: soften,
          barrierDismissible: true,
          barrierLabel: words.scrimLabel,
          barrierColor: scrim,
          semanticLabel: semanticLabel,
          builder: (sheetContext) => themes.wrap(
            Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: FrostedChromeMetrics.sheetWideWidth,
                  maxHeight: most,
                ),
                child: shell(sheetContext),
              ),
            ),
          ),
        ),
      );
    }
    // The room the route gives the panel is the screen less the keyboard; the
    // card stands at most [most] with the keyboard below it, as before.
    final gap = MediaQuery.sizeOf(context).height - most;
    return navigator.push(
      FrostedSoftBottomSheetRoute<T>(
        soften: soften,
        barrierLabel: words.scrimLabel,
        barrierColor: scrim,
        semanticLabel: semanticLabel,
        // The keyboard rides outside the card (the route lifts the panel over
        // it): the card keeps its geometry and simply sits higher.
        builder: (sheetContext, _) =>
            themes.wrap(_SheetPanel(gap: gap, child: shell(sheetContext))),
      ),
    );
  }

  /// The modal route a declared sheet page rides: the page stands on the
  /// sheet's card at the tallest a sheet stands, or with [drawer] as tall
  /// as its content (a short task that leaves the page it came from in
  /// view). On a tablet or the desktop it is the centred dialog.
  static Route<T> pageRoute<T>({
    required BuildContext context,
    required WidgetBuilder builder,
    RouteSettings? settings,
    bool drawer = false,
  }) {
    final (scrim, soften) = _below(context);
    // Measured on the presenting screen: the modal layer sits above the app's
    // own insets and would report none.
    final most = maxHeight(context);
    Widget card(BuildContext sheetContext) => RawRoutePresentationScope(
      presentation: RawRoutePresentation.sheet,
      child: _PageSheetCard(child: builder(sheetContext)),
    );
    if (!FrostedBreakpoints.isCompact(context)) {
      return FrostedSoftDialogRoute<T>(
        soften: soften,
        settings: settings,
        barrierDismissible: true,
        barrierLabel: MaterialLocalizations.of(context).scrimLabel,
        barrierColor: scrim,
        builder: (sheetContext) => Center(
          child: SizedBox(
            width: FrostedChromeMetrics.sheetWideWidth,
            height: drawer ? null : most,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxHeight: most),
              child: card(sheetContext),
            ),
          ),
        ),
      );
    }
    final gap = MediaQuery.sizeOf(context).height - most;
    return FrostedSoftBottomSheetRoute<T>(
      soften: soften,
      settings: settings,
      barrierLabel: MaterialLocalizations.of(context).scrimLabel,
      barrierColor: scrim,
      builder: (sheetContext, _) =>
          _SheetPanel(gap: gap, fill: !drawer, child: card(sheetContext)),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
      )
      ..add(DiagnosticsProperty<Widget>('title', title))
      ..add(
        EnumProperty<RawSheetEdge>(
          'edge',
          edge,
          defaultValue: RawSheetEdge.end,
        ),
      )
      ..add(ObjectFlagProperty<VoidCallback>.has('onClose', onClose));
  }
}

/// The card a sheet page stands on: the sheet's surface, and the page told it
/// has no status bar above it.
class _PageSheetCard extends StatelessWidget {
  const _PageSheetCard({required this.child});

  /// The page.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    return FrostedSheetCard(
      child: MediaQuery(
        data: mq.copyWith(
          padding: mq.padding.copyWith(top: 0),
          viewPadding: mq.viewPadding.copyWith(top: 0),
        ),
        child: child,
      ),
    );
  }
}

/// The hairline over an option after another (`.opt + .opt`): painted
/// over its top pixel, taking no space of its own.
class _Ruled extends StatelessWidget {
  const _Ruled({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    position: DecorationPosition.foreground,
    decoration: BoxDecoration(
      border: Border(
        top: BorderSide(
          color: context.frostedTheme.colorScheme.border,
          width: FrostedChromeMetrics.outline,
        ),
      ),
    ),
    child: child,
  );
}

/// A sheet over the page for a short task: the sheet's card (its head with
/// [title] and the close, then [child], then the [actions] at its foot: one
/// takes the whole width, two share it), rising off the bottom edge on a
/// phone and centred as a dialog on a tablet or the desktop. This is the card;
/// [showFrostedBottomSheet] raises it. [onClose] runs on the close; null
/// dismisses the sheet's route.
///
/// ```dart
/// showFrostedBottomSheet<void>(context, builder: (context) => FrostedBottomSheet(title: Text('Share'), actions: [FrostedButton(onPressed: copy, child: Text('Copy link'))], child: shareTargets))
/// ```
class FrostedBottomSheet extends StatelessWidget {
  /// A sheet holding [child].
  const FrostedBottomSheet({
    required this.child,
    this.title,
    this.actions = const [],
    this.onClose,
    this.style,
    super.key,
  });

  /// The head's title; null leaves the head the close alone.
  final Widget? title;

  /// What the sheet holds.
  final Widget child;

  /// The acts at its foot.
  final List<Widget> actions;

  /// What the close does; null dismisses the sheet's route.
  final VoidCallback? onClose;

  /// This sheet's own style, over `FrostedThemeData.components.sheet`: the card's fill, its edge and its shape, each per state.
  ///
  /// Reads only `fill`, `edge`, `side`, `shape`, `borderRadius`, `corners`,
  /// `padding`, `minimumSize`, `maximumSize`, `fixedSize`, `textStyle`,
  /// `iconSize`, `depth` and `shadows`.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedSheetShell(
    style: style,
    title: title ?? const SizedBox.shrink(),
    onClose: onClose,
    safe: true,
    foot: actions,
    children: [child],
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
      )
      ..add(DiagnosticsProperty<Widget>('title', title, defaultValue: null))
      ..add(ObjectFlagProperty<VoidCallback>.has('onClose', onClose));
  }
}

/// Raises [builder]'s [FrostedBottomSheet] over the whole app, as
/// `showModalBottomSheet` does: off the bottom edge over the scrim on a
/// phone, centred as a dialog on a tablet or the desktop; a tap on the scrim, the
/// system back, Escape or a drag down dismisses it, and focus returns to
/// what opened it. Completes with the value the sheet pops with: null when
/// dismissed. Rises on ui_core's sheet spring, carrying a drag's speed as
/// it lets go (the card cuts in under Reduce Motion).
///
/// ```dart
/// final choice = await showFrostedBottomSheet<String>(context, builder: (context) => FrostedBottomSheet(title: Text('Sort by'), child: options));
/// ```
Future<T?> showFrostedBottomSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
}) => FrostedSheet.raise<T>(context, builder);

/// A phone sheet's panel in the space ui_core's route gives it (the screen
/// less the keyboard): at most that space less [gap] (so the card stands at
/// most [FrostedSheet.maxHeight] with the keyboard below it), and all of it
/// when [fill]; on a transparent Material, as Material's sheet route gave it.
class _SheetPanel extends StatelessWidget {
  const _SheetPanel({
    required this.gap,
    required this.child,
    this.fill = false,
  });

  /// The screen's height above the tallest card.
  final double gap;

  /// Whether the card takes the whole height it may.
  final bool fill;

  /// The card.
  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, room) {
      final most = (room.maxHeight - gap).clamp(0.0, room.maxHeight);
      return Material(
        type: MaterialType.transparency,
        // What an app puts here reads Frosted's typeface.
        textStyle: frostedMaterialBodyStyle(context.frostedTheme),
        child: fill
            ? SizedBox(height: most, child: child)
            : ConstrainedBox(
                constraints: BoxConstraints(maxHeight: most),
                child: child,
              ),
      );
    },
  );
}
