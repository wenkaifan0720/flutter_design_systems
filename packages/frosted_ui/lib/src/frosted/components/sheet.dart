import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../chrome_metrics.dart';
import '../glyphs.dart';
import '../parts/act_row.dart';
import '../parts/face.dart';
import '../parts/field_room.dart';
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

/// The header of a sheet: the [title], a back button before it ([leading]), and
/// at the end the [actions] and the [close] button. [FrostedSheetShell] and the
/// bar of a page in a sheet use it.
///
/// ```dart
/// FrostedSheetHead(title: Text('Category'), close: FrostedIconButton(Icon(FrostedGlyphs.close), semanticLabel: RawWidgetsLocalizations.of(context).closeButtonLabel, size: FrostedIconButtonSize.small, onPressed: close))
/// ```
class FrostedSheetHead extends StatelessWidget {
  /// A header with a [title].
  const FrostedSheetHead({
    required this.title,
    this.close,
    this.leading,
    this.actions = const [],
    this.style,
    super.key,
  });

  /// The title.
  final Widget title;

  /// The back button before the title.
  final Widget? leading;

  /// The close button at the end.
  final Widget? close;

  /// The buttons before the close button.
  final List<Widget> actions;

  /// Its style, for the surface round it, its text and its icons.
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

/// A sheet as a widget, which [FrostedSheet.show] shows over the page: a header
/// with the [title] and a close button, the [children] in a column, and the
/// buttons of [foot] at the bottom.
///
/// On a phone it is at the bottom of the window with a handle, and from
/// [FrostedBreakpoints.medium] on it is a dialog in the middle. Several
/// [FrostedOption]s below each other have a thin line between them. A sheet
/// higher than most of the window scrolls.
///
/// ```dart
/// FrostedSheetShell(title: Text('Add money'), foot: [FrostedButton(onPressed: add, child: Text('Add \$250'))], children: [amount, chips, from])
/// ```
class FrostedSheetShell extends StatelessWidget {
  /// A sheet with a [title] and [children].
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

  /// The title.
  final Widget title;

  /// The content, in a column.
  final List<Widget> children;

  /// The buttons at the bottom: one is as wide as the sheet, and two share the
  /// width.
  final List<Widget> foot;

  /// Whether it has a close button. Leave it out when a button at the bottom is
  /// Cancel.
  final bool close;

  /// Called by the close button; null closes the sheet.
  final VoidCallback? onClose;

  /// The key of the close button.
  final Key? closeKey;

  /// Whether it adds the safe area at the bottom, as on a phone.
  final bool safe;

  /// Whether [context] is in a sheet.
  static bool around(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_OnCard>() != null;

  /// The padding of a sheet at [context].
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

  /// The [acts] in a row, all of the same width. When one doesn't fit they are
  /// below each other, with the last one at the top.
  static Widget footOf(List<Widget> acts) => FrostedActBar(acts);

  /// The [parts], with a thin line between two [FrostedOption]s. The line takes
  /// no space.
  static Iterable<Widget> _grouped(List<Widget> parts) sync* {
    for (final (i, part) in parts.indexed) {
      yield i > 0 && part is FrostedOption && parts[i - 1] is FrostedOption
          ? _Ruled(child: part)
          : part;
    }
  }

  /// Its style, over [FrostedComponentThemes.sheet].
  ///
  /// Doesn't use `foregroundColor` and `iconColor`.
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

/// The surface of a sheet, on a phone or as a dialog. For Frosted's own sheets.
///
/// ```dart
/// FrostedSheetCard(child: FrostedSheetShell(title: Text('Category'), children: options))
/// ```
class FrostedSheetCard extends StatelessWidget {
  /// The surface of a sheet, with [child].
  const FrostedSheetCard({required this.child, this.style, super.key});

  /// The sheet.
  final Widget child;

  /// Its style, over [FrostedComponentThemes.sheet].
  ///
  /// Doesn't use `foregroundColor`, `iconColor`, `padding`, `textStyle` and
  /// `iconSize`.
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
    final card = DefaultTextStyle(
      // What an app puts here reads Frosted's typeface.
      style: frostedMaterialBodyStyle(context.frostedTheme),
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
        // Raised on a phone it runs off the screen's bottom.
        extendBelow: !wide && ModalRoute.of(context) is RawBottomSheetRoute
            ? 48
            : 0,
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

/// Marks what is in a sheet, for [FrostedSheetShell.around].
class _OnCard extends InheritedWidget {
  const _OnCard({required super.child});

  @override
  bool updateShouldNotify(_OnCard oldWidget) => false;
}

/// A side sheet: a panel as high as the window at its [edge], with a header,
/// [children] that scroll, and buttons at the bottom ([foot]). [showSide] shows
/// one over the page.
///
/// [show] shows a sheet instead: at the bottom on a phone, and as a dialog in
/// the middle on a larger window. A press beside it, a drag, Escape or the back
/// button closes both. For a sheet that is a page of your router use
/// [FrostedSheetPage].
///
/// ```dart
/// final picked = await FrostedSheet.show<String>(context, title: 'Category', builder: (context) => [options]);
/// ```
///
/// ```dart
/// FrostedSheet.showSide<void>(context, title: 'Filters', builder: (context) => [FrostedSwitchRow(label: Text('Only unread'), value: unread, onChanged: setUnread)])
/// ```
class FrostedSheet extends StatelessWidget {
  /// A side sheet with a [title] and [children].
  const FrostedSheet({
    required this.title,
    required this.children,
    this.foot = const [],
    this.edge = RawSheetEdge.end,
    this.onClose,
    this.style,
    super.key,
  });

  /// The title.
  final Widget title;

  /// The content, in a column.
  final List<Widget> children;

  /// The buttons at the bottom: one is as wide as the sheet, and two share the
  /// width.
  final List<Widget> foot;

  /// The edge of the window: at the end, or at the start. From right to left
  /// the end is the left.
  final RawSheetEdge edge;

  /// Called by the close button; null closes the sheet.
  final VoidCallback? onClose;

  /// Shows a side sheet at [edge] over the whole app and completes with its
  /// result, or null when it is dismissed.
  ///
  /// [width] is how wide it is.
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
        barrierLabel: RawWidgetsLocalizations.of(context).scrimLabel,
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

  /// Its style, over [FrostedComponentThemes.sheet].
  ///
  /// Doesn't use `foregroundColor` and `iconColor`.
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
      DefaultTextStyle(
        // What an app puts here reads Frosted's typeface.
        style: frostedMaterialBodyStyle(context.frostedTheme),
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
              child: RawScrollingBody(
                minChildHeight: frostedFieldRoom(context),
                expand: true,
                top: Column(
                  mainAxisSize: MainAxisSize.min,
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
                  ],
                ),
                bottom: foot.isEmpty
                    ? null
                    : Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const SizedBox(
                            height: FrostedChromeMetrics.sheetFormFootGap,
                          ),
                          FrostedSheetShell.footOf(foot),
                        ],
                      ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: FrostedChromeMetrics.sheetBodyGap,
                  children: [...FrostedSheetShell._grouped(children)],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// The colour that covers the page behind a sheet, and how much the page is
  /// blurred: not at all while glass is opaque.
  static (Color, double) _below(BuildContext context) {
    final m = context.frostedTheme.materials;
    return (m.scrim, frostedOpaqueAt(context) ? 0.0 : m.soften);
  }

  /// The timing of the sheets that Frosted animates itself, such as the action
  /// sheet. Under Reduce Motion they open at once.
  static AnimationStyle motionOf(BuildContext context) =>
      FrostedMotion.of(context).moves
      ? const AnimationStyle(
          duration: FrostedChromeMetrics.sheetIn,
          curve: Curves.easeOutCubic,
          reverseDuration: FrostedChromeMetrics.sheetOut,
          reverseCurve: Curves.easeInCubic,
        )
      : AnimationStyle.noAnimation;

  /// The greatest height of a sheet at [context].
  static double maxHeight(BuildContext context) {
    final screen = MediaQuery.sizeOf(context).height;
    return !FrostedBreakpoints.isCompact(context)
        ? screen - FrostedChromeMetrics.sheetWideMargin
        : screen * FrostedChromeMetrics.sheetMaxFraction;
  }

  /// Shows a sheet over the whole app and completes with its result, or null
  /// when it is dismissed. [builder] makes its content.
  ///
  /// [foot] makes the buttons at its bottom. [close] is whether it has a close
  /// button.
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

  /// Shows the widget of [builder] over the whole app as a sheet: at the bottom
  /// on a phone, and in the middle on a larger window, clear of an on-screen
  /// keyboard. It completes with the result, or null when it is dismissed.
  /// [semanticLabel] is its name for a screen reader.
  static Future<T?> raise<T>(
    BuildContext context,
    WidgetBuilder builder, {
    String? semanticLabel,
  }) {
    final (scrim, soften) = _below(context);
    final navigator = FrostedHost.navigatorOf(context);
    final words = RawWidgetsLocalizations.of(context);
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
            RawAboveKeyboard(
              child: Builder(
                builder: (sheetContext) => Center(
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

  /// The route of a page in a sheet. The sheet is as high as it can be, or with
  /// [drawer] as high as its content. For a router use [FrostedSheetPage].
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
        barrierLabel: RawWidgetsLocalizations.of(context).scrimLabel,
        barrierColor: scrim,
        builder: (sheetContext) => RawAboveKeyboard(
          child: Builder(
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
          ),
        ),
      );
    }
    final gap = MediaQuery.sizeOf(context).height - most;
    return FrostedSoftBottomSheetRoute<T>(
      soften: soften,
      settings: settings,
      barrierLabel: RawWidgetsLocalizations.of(context).scrimLabel,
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

/// The sheet round a page, which tells the page that no status bar is above it.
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

/// Draws a thin line above an option that follows another, without taking
/// space.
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

/// A sheet for a short task: a [title], a [child], and the [actions] at the
/// bottom. Show it with [showFrostedBottomSheet].
///
/// On a phone it is at the bottom, and on a larger window a dialog in the
/// middle.
///
/// ```dart
/// showFrostedBottomSheet<void>(context, builder: (context) => FrostedBottomSheet(title: Text('Share'), actions: [FrostedButton(onPressed: copy, child: Text('Copy link'))], child: shareTargets))
/// ```
class FrostedBottomSheet extends StatelessWidget {
  /// A sheet with [child].
  const FrostedBottomSheet({
    required this.child,
    this.title,
    this.actions = const [],
    this.onClose,
    this.style,
    super.key,
  });

  /// The title; null shows only the close button.
  final Widget? title;

  /// The content.
  final Widget child;

  /// The buttons at the bottom: one is as wide as the sheet, and two share the
  /// width.
  final List<Widget> actions;

  /// Called by the close button; null closes the sheet.
  final VoidCallback? onClose;

  /// Its style, over [FrostedComponentThemes.sheet].
  ///
  /// Doesn't use `foregroundColor` and `iconColor`.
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

/// Shows the [FrostedBottomSheet] of [builder] over the whole app, as
/// `showModalBottomSheet` does, and completes with its result, or null when it
/// is dismissed.
///
/// A press beside it, a drag down, Escape or the back button closes it. Under
/// Reduce Motion it opens at once.
///
/// ```dart
/// final choice = await showFrostedBottomSheet<String>(context, builder: (context) => FrostedBottomSheet(title: Text('Sort by'), child: options));
/// ```
Future<T?> showFrostedBottomSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
}) => FrostedSheet.raise<T>(context, builder);

/// The panel of a sheet on a phone, at most as high as the space without [gap],
/// or exactly that with [fill].
class _SheetPanel extends StatelessWidget {
  const _SheetPanel({
    required this.gap,
    required this.child,
    this.fill = false,
  });

  /// How much of the window's height stays free above the highest sheet.
  final double gap;

  /// Whether the sheet is as high as it can be.
  final bool fill;

  /// The sheet.
  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, room) {
      final most = (room.maxHeight - gap).clamp(0.0, room.maxHeight);
      return DefaultTextStyle(
        // What an app puts here reads Frosted's typeface.
        style: frostedMaterialBodyStyle(context.frostedTheme),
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
