import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show Material, MaterialType;
import 'package:ui_core/ui_core.dart';

import '../chrome_metrics.dart';
import '../icons.dart';
import '../parts/corners.dart';
import '../parts/field_text.dart';
import '../parts/measure.dart';
import '../parts/relief.dart';
import '../parts/route_motion.dart';
import '../parts/words.dart';
import '../styled.dart';
import '../theme.dart';
import 'button/button.dart';
import 'host.dart';
import 'icon/icon.dart';

/// A sheet's head (Fluent's `DrawerHeaderTitle` and `DialogTitle`): its
/// [title] in subtitle1 and, at its end, the dismiss button ([close]; none
/// for a dialog that closes by its own Cancel), or at its start the way
/// back ([leading]), 8 between, at least 48 tall.
///
/// ```dart
/// Fluent2SheetHead(title: Text('Share'), close: Fluent2IconButton(Fluent2Icon(Fluent2Icons.dismiss), semanticLabel: 'Close', onPressed: close))
/// ```
class Fluent2SheetHead extends StatelessWidget {
  /// A sheet's head showing [title].
  const Fluent2SheetHead({
    required this.title,
    this.close,
    this.leading,
    this.actions = const [],
    this.style,
    super.key,
  });

  /// The sheet's title, in subtitle1; an empty `Text` shows none.
  final Widget title;

  /// The way back at the head's start; null shows none.
  final Widget? leading;

  /// The dismiss button at the head's end; null shows none.
  final Widget? close;

  /// Further commands before [close].
  final List<Widget> actions;

  /// How it looks, round the whole part: a plate, border, outline, padding and
  /// least size, and the text colour of the text and icons it leaves unstyled
  /// ([Fluent2Styled]). The parts inside read
  /// [Fluent2ComponentThemes.bottomSheet].
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize` and `tapTargetSize`.
  final Fluent2Style? style;

  @override
  Widget build(BuildContext context) =>
      Fluent2Styled(layers: [style], child: _buildPart(context));

  Widget _buildPart(BuildContext context) {
    final t = context.fluent2Theme;
    return ConstrainedBox(
      constraints: const BoxConstraints(
        minHeight: Fluent2ChromeMetrics.sheetHead,
      ),
      child: Row(
        spacing: t.spacing.s,
        children: [
          ?leading,
          Expanded(
            child: fluent2PlainText(title) == ''
                ? const SizedBox.shrink()
                : Semantics(
                    header: true,
                    child: fluent2Text(title, style: t.subtitle1),
                  ),
          ),
          ...actions,
          ?close,
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
    );
    properties.add(fluent2WidgetProperty('title', title));
  }
}

/// The handle over a phone's bottom sheet: 36 by 4, round, in the
/// accessible stroke, 8 under the sheet's top. Plumbing of the sheets.
class Fluent2SheetHandle extends StatelessWidget {
  /// A bottom sheet's handle.
  const Fluent2SheetHandle({this.style, super.key});

  /// How it looks, round the whole part: a plate, border, outline, padding and
  /// least size, and the text colour of the text and icons it leaves unstyled
  /// ([Fluent2Styled]). The parts inside read
  /// [Fluent2ComponentThemes.bottomSheet].
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize` and `tapTargetSize`.
  final Fluent2Style? style;

  @override
  Widget build(BuildContext context) =>
      Fluent2Styled(layers: [style], child: _buildPart(context));

  Widget _buildPart(BuildContext context) {
    final t = context.fluent2Theme;
    return Padding(
      padding: EdgeInsets.only(bottom: t.spacing.xs),
      child: Center(
        child: Container(
          width: Fluent2ChromeMetrics.handleWidth,
          height: Fluent2ChromeMetrics.handleHeight,
          decoration: BoxDecoration(
            color: t.colors.neutralStroke1,
            borderRadius: BorderRadius.circular(
              Fluent2ChromeMetrics.handleHeight / 2,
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
      DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
    );
  }
}

/// A modal sheet's card, drawn in place: on a phone Fluent 2's bottom
/// sheet (the surface rising off the bottom edge, its top corners 8, the
/// handle over the head, in `shadow28`); at desktop width Fluent's dialog
/// surface (centred, at most 600 wide, its corners 8, 24 round its parts,
/// in `shadow64`). The head ([Fluent2SheetHead]: the [title] and the
/// dismiss button), the body's [children] 8 under it, then the [foot] 16
/// under that: the acts at the end, the primary last (on a phone they
/// share the width). The card scrolls once its parts outgrow it. For a
/// sheet composed in place; [Fluent2Sheet.show] presents this same widget.
///
/// ```dart
/// Fluent2SheetShell(title: 'Share file', foot: [Fluent2Button(onPressed: close, child: Text('Cancel')), Fluent2Button(appearance: Fluent2ButtonAppearance.primary, onPressed: share, child: Text('Share'))], children: [people, message])
/// ```
class Fluent2SheetShell extends StatelessWidget {
  /// A sheet titled [title] over [children], its acts in [foot].
  const Fluent2SheetShell({
    required this.title,
    required this.children,
    this.foot = const [],
    this.close = true,
    this.onClose,
    this.closeKey,
    this.safe = false,
    super.key,
  });

  /// The sheet's title, in its head.
  final String title;

  /// The body's parts, in order.
  final List<Widget> children;

  /// The acts at the card's foot, the primary last.
  final List<Widget> foot;

  /// Whether the head carries the dismiss button.
  final bool close;

  /// What the dismiss does; null pops the sheet's route.
  final VoidCallback? onClose;

  /// The dismiss button's key, for tests and tours.
  final Key? closeKey;

  /// Apply the bottom safe-area inset inside the card (a phone's sheet).
  final bool safe;

  /// Whether [context] stands on a sheet's card.
  static bool around(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_OnCard>() != null;

  /// The space inside a card: 8 above, 16 at the sides and under on a
  /// phone; 24 round on the desktop.
  static EdgeInsets padding(BuildContext context) =>
      Fluent2Layout.isWide(context)
      ? const EdgeInsets.all(Fluent2ChromeMetrics.dialogPadding)
      : const EdgeInsets.fromLTRB(
          Fluent2ChromeMetrics.sheetSide,
          Fluent2ChromeMetrics.sheetTop,
          Fluent2ChromeMetrics.sheetSide,
          Fluent2ChromeMetrics.sheetBottom,
        );

  /// The foot's acts: on a phone each takes an even share of the width;
  /// from 600 they stand at their own widths at the end, 8 apart. When they
  /// don't fit (long words, large text) they stack, each as wide as the
  /// foot, the primary on top (RawActionBar).
  static Widget footOf(List<Widget> acts) => Builder(
    builder: (context) => Fluent2ActsFill(
      child: RawActionBar(
        expanded: !fluent2Roomy(context),
        spacing: Fluent2Spacing.s,
        overflowSpacing: Fluent2Spacing.s,
        children: acts,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final wide = Fluent2Layout.isWide(context);
    final inset = safe && !wide ? MediaQuery.paddingOf(context).bottom : 0.0;
    final pad = padding(context);
    return Fluent2SheetCard(
      child: SingleChildScrollView(
        padding: pad.copyWith(bottom: pad.bottom + inset),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!wide) const Fluent2SheetHandle(),
            Fluent2SheetHead(
              title: Text(title),
              close: close
                  ? Fluent2IconButton(
                      const Fluent2Icon(Fluent2Icons.dismiss),
                      key: closeKey,
                      semanticLabel: RawWidgetsLocalizations.of(context)
                          .closeButtonLabel,
                      onPressed:
                          onClose ?? () => Navigator.of(context).maybePop(),
                    )
                  : null,
            ),
            const SizedBox(height: Fluent2ChromeMetrics.sheetBodyGap),
            ...children,
            if (foot.isNotEmpty) ...[
              const SizedBox(height: Fluent2ChromeMetrics.dialogActionsGap),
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
      ..add(StringProperty('title', title))
      ..add(FlagProperty('close', value: close, ifFalse: 'close: false'))
      ..add(ObjectFlagProperty<VoidCallback?>.has('onClose', onClose))
      ..add(DiagnosticsProperty<Key>('closeKey', closeKey, defaultValue: null))
      ..add(FlagProperty('safe', value: safe, ifTrue: 'safe'));
  }
}

/// Where a [Fluent2SheetCard] stands.
enum _SheetPlace { bottom, dialog, side }

/// The card a sheet stands on: the surface with its corners (the top two
/// at 8 on a phone's bottom sheet, all four on the desktop's dialog, the
/// start two on a side drawer), its shadow, its content clipped and
/// marked as on a card ([Fluent2SheetShell.around]). The unnamed
/// constructor stands it as a phone's bottom sheet and a desktop's dialog;
/// [Fluent2SheetCard.bottom], [Fluent2SheetCard.dialog] and
/// [Fluent2SheetCard.side] pick one. Plumbing of the sheets; a page never
/// places one.
class Fluent2SheetCard extends StatelessWidget {
  /// A bottom sheet's card on a phone, a dialog's on the desktop.
  const Fluent2SheetCard({required this.child, this.style, super.key})
    : _place = null;

  /// A bottom sheet's card: its top corners rounded, shadow28.
  const Fluent2SheetCard.bottom({required this.child, this.style, super.key})
    : _place = _SheetPlace.bottom;

  /// A centred dialog's card: all four corners rounded, shadow64.
  const Fluent2SheetCard.dialog({required this.child, this.style, super.key})
    : _place = _SheetPlace.dialog;

  /// A side drawer's card at the reading end, square against the window.
  const Fluent2SheetCard.side({required this.child, this.style, super.key})
    : _place = _SheetPlace.side;

  /// What stands on the card.
  final Widget child;

  /// This sheet's own look, slot by slot, over its component theme
  /// ([Fluent2ThemeData.bottomSheetTheme] on a phone,
  /// [Fluent2ThemeData.dialogTheme] where it stands as a dialog): the
  /// slots its doc names.
  ///
  /// Reads only `fill`, `edge`, `side`, `shape`, `borderRadius`, `corners`,
  /// `depth` and `shadows`.
  final Fluent2Style? style;

  final _SheetPlace? _place;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    final at =
        _place ??
        (Fluent2Layout.isWide(context)
            ? _SheetPlace.dialog
            : _SheetPlace.bottom);
    // The theme's sheet or dialog style lends its corner to the sheet's free corners; the corners at
    // the window's edge stay square.
    final look = Fluent2StyleOf([
      style,
      at == _SheetPlace.dialog ? t.dialogTheme : t.bottomSheetTheme,
    ], const {});

    final r = Radius.circular(
      fluent2CornerOf(look.shape, 2 * t.radiusXLarge * 3, t.radiusXLarge),
    );
    // A style's corners, on the free ones alone: a bottom sheet's top, a
    // dialog's four, a side drawer's inner edge (its start).
    final held = look.partCorners(
      t,
      at == _SheetPlace.side ? RawCorner.none : RawCorner.large,
    );
    final pill = 2 * t.radiusXLarge * 3;
    final BorderRadiusGeometry radius = held != null
        ? switch (at) {
            _SheetPlace.bottom => fluent2CornerRadii(
              t,
              held,
              pill,
              bottomStart: false,
              bottomEnd: false,
            ),
            _SheetPlace.dialog => fluent2CornerRadii(t, held, pill),
            _SheetPlace.side => fluent2CornerRadii(
              t,
              held,
              pill,
              topEnd: false,
              bottomEnd: false,
            ),
          }
        : switch (at) {
            _SheetPlace.bottom => BorderRadius.vertical(top: r),
            _SheetPlace.dialog => BorderRadius.all(r),
            _SheetPlace.side => BorderRadius.zero,
          };
    final rim = look.side?.color ?? look.sideColor;
    return Material(
      type: MaterialType.transparency,
      // What an app puts here reads Fluent 2's typeface.
      textStyle: fluent2MaterialBodyStyle(context.fluent2Theme),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: look.backgroundColor ?? t.colors.neutralBackground1,
          borderRadius: radius,
          border: rim != null || (t.isDark && at == _SheetPlace.dialog)
              ? Border.all(
                  color: rim ?? t.colors.neutralStroke2,
                  width: look.side?.width ?? t.strokes.thin,
                )
              : null,
          boxShadow: fluent2Shadows(
            look,
            at == _SheetPlace.bottom ? t.shadows.shadow28 : t.shadows.shadow64,
          ),
        ),
        child: ClipRRect(
          borderRadius: radius,
          child: _OnCard(child: child),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
    );
  }
}

class _OnCard extends InheritedWidget {
  const _OnCard({required super.child});

  @override
  bool updateShouldNotify(_OnCard oldWidget) => false;
}

/// Present a sheet: [show] raises a transient one from a control (share,
/// move to, confirm) over the whole app; [pageRoute] is the route a
/// declared sheet PAGE rides ([Fluent2SheetPage]), whose bar becomes the
/// sheet's head with its dismiss.
///
/// On a phone both rise off the bottom edge as Fluent 2's bottom sheet
/// over the overlay; at desktop width [show] and a full sheet page stand
/// centred as Fluent's dialog, and a [Fluent2SheetPage.drawer] page slides
/// in at the window's end as Fluent's overlay drawer. A tap on the
/// overlay, the system back or the dismiss closes them.
///
/// The widget itself is the side panel: a [title] with its dismiss, the
/// [child] scrolling under it and the [actions] at its foot, on the card of
/// an end drawer. [showFluent2Sheet] raises one over the app.
///
/// ```dart
/// final picked = await Fluent2Sheet.show<String>(context, title: 'Move to', builder: (context) => folders);
/// ```
class Fluent2Sheet extends StatelessWidget {
  /// A side panel headed [title] holding [child].
  const Fluent2Sheet({
    this.style,
    super.key,
    required this.title,
    required this.child,
    this.actions = const [],
    this.onClose,
  });

  /// What the panel is.
  final Widget title;

  /// What it holds; it scrolls past the panel's height.
  final Widget child;

  /// The acts at its foot, the primary last.
  final List<Widget> actions;

  /// What the dismiss does; null pops the panel's route.
  final VoidCallback? onClose;

  /// How it looks, round the whole part: a plate, border, outline, padding and
  /// least size, and the text colour of the text and icons it leaves unstyled
  /// ([Fluent2Styled]). The parts inside read
  /// [Fluent2ComponentThemes.bottomSheet].
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize` and `tapTargetSize`.
  final Fluent2Style? style;

  @override
  Widget build(BuildContext context) =>
      Fluent2Styled(layers: [style], child: _buildPart(context));

  Widget _buildPart(BuildContext context) => Semantics(
    scopesRoute: true,
    namesRoute: true,
    explicitChildNodes: true,
    label: fluent2PlainText(title),
    child: Fluent2SheetCard.side(
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(Fluent2ChromeMetrics.dialogPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Fluent2SheetHead(
                title: title,
                close: Fluent2IconButton(
                  const Fluent2Icon(Fluent2Icons.dismiss),
                  semanticLabel: RawWidgetsLocalizations.of(context)
                      .closeButtonLabel,
                  onPressed: onClose ?? () => Navigator.of(context).maybePop(),
                ),
              ),
              const SizedBox(height: Fluent2ChromeMetrics.sheetBodyGap),
              Expanded(child: SingleChildScrollView(child: child)),
              if (actions.isNotEmpty) ...[
                const SizedBox(height: Fluent2ChromeMetrics.dialogActionsGap),
                Fluent2SheetShell.footOf(actions),
              ],
            ],
          ),
        ),
      ),
    ),
  );

  /// The rise and the fall as a timed style (Fluent's `durationGentle` in,
  /// `durationNormal` out, decelerating and accelerating), for a sheet raised
  /// on Flutter's own route: none when motion is off ([Fluent2Motion.on]).
  /// Fluent 2's own sheets move on ui_core's springs instead, settling in
  /// about as long ([Fluent2Motion.springGentle]).
  static AnimationStyle motionOf(BuildContext context) =>
      Fluent2Motion.on(context)
      ? AnimationStyle(
          duration: Fluent2Theme.of(context).motion.gentle,
          curve: Fluent2Theme.of(context).motion.decelerateMid,
          reverseDuration: Fluent2Theme.of(context).motion.normal,
          reverseCurve: Fluent2Theme.of(context).motion.accelerateMid,
        )
      : AnimationStyle.noAnimation;

  /// The tallest a sheet stands: 90% of a phone's screen, the window less
  /// 48 at each edge on the desktop.
  static double maxHeight(BuildContext context) {
    final screen = MediaQuery.sizeOf(context).height;
    return Fluent2Layout.isWide(context)
        ? screen - Fluent2ChromeMetrics.dialogMargin * 2
        : screen * Fluent2ChromeMetrics.sheetMaxFraction;
  }

  /// Raises a transient sheet over the whole app (the app's root
  /// navigator, [Fluent2Host.navigatorOf]): a [Fluent2SheetShell] headed by
  /// [title] (none where it is empty), holding [builder]'s parts and [foot]'s acts. Completes with
  /// the value the sheet pops with: null when it is dismissed.
  ///
  /// On a phone it is ui_core's bottom sheet (`RawBottomSheetRoute`): it
  /// rises on a spring, rides above the keyboard, follows a drag (its parts,
  /// scrolled to their top, hand the drag on) and closes when let go low or
  /// flung down. On a wide window it is ui_core's dialog route, centred and
  /// fading. Focus goes back to what raised it as it closes.
  static Future<T?> show<T>(
    BuildContext context, {
    required String title,
    required List<Widget> Function(BuildContext context) builder,
    List<Widget> Function(BuildContext context)? foot,
    bool close = true,
  }) {
    final t = context.fluent2Theme;
    final navigator = Fluent2Host.navigatorOf(context);
    final themes = InheritedTheme.capture(from: context, to: navigator.context);
    final most = maxHeight(context);
    Widget shell(BuildContext sheetContext) => RawRoutePresentationScope(
      presentation: RawRoutePresentation.sheet,
      child: Fluent2SheetShell(
        title: title,
        close: close,
        safe: true,
        foot: foot?.call(sheetContext) ?? const [],
        children: builder(sheetContext),
      ),
    );
    if (Fluent2Layout.isWide(context)) {
      return navigator.push(
        RawModalDialogRoute<T>(
          motion: const RawMotion.spring(
            dampingRatio: Fluent2Motion.springDamping,
            stiffness: Fluent2Motion.springGentle,
          ),
          barrierDismissible: true,
          barrierLabel: RawWidgetsLocalizations.of(context)
              .modalBarrierDismissLabel,
          barrierColor: t.overlay,
          // No title: ui_core's word for a dialog, in the app's language.
          semanticLabel: title.isEmpty ? null : title,
          builder: (sheetContext, details) => themes.wrap(
            fluent2Fade(
              details.animation,
              Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: Fluent2ChromeMetrics.dialogWidth,
                    maxHeight: most,
                  ),
                  child: shell(sheetContext),
                ),
              ),
            ),
          ),
        ),
      );
    }
    return navigator.push(
      RawBottomSheetRoute<T>(
        motion: const RawMotion.spring(
          dampingRatio: Fluent2Motion.springDamping,
          stiffness: Fluent2Motion.springGentle,
        ),
        barrierLabel: RawWidgetsLocalizations.of(context)
            .modalBarrierDismissLabel,
        barrierColor: t.overlay,
        // No title: ui_core's word for a sheet, in the app's language.
        semanticLabel: title.isEmpty ? null : title,
        // A tablet's sheet stands no wider than the desktop's dialog, as
        // showFluent2BottomSheet's, centred over the window's foot.
        builder: (sheetContext, details) => themes.wrap(
          fluent2BottomSheetPlace(
            maxHeight: most,
            child: PrimaryScrollController(
              controller: details.scrollController,
              child: shell(sheetContext),
            ),
          ),
        ),
      ),
    );
  }

  /// The modal route a declared sheet page rides: on a phone the bottom
  /// sheet at the tallest a sheet stands, or with [drawer] as tall as its
  /// content; on the desktop the centred dialog, or with [drawer] the
  /// overlay drawer at the window's end.
  static Route<T> pageRoute<T>({
    required BuildContext context,
    required WidgetBuilder builder,
    RouteSettings? settings,
    bool drawer = false,
  }) {
    final t = context.fluent2Theme;
    final most = maxHeight(context);
    Widget card(BuildContext sheetContext, _SheetPlace? place) =>
        RawRoutePresentationScope(
          presentation: RawRoutePresentation.sheet,
          child: _PageSheetCard(place: place, child: builder(sheetContext)),
        );
    if (Fluent2Layout.isWide(context)) {
      if (drawer) {
        return RawSideSheetRoute<T>(
          motion: const RawMotion.spring(
            dampingRatio: Fluent2Motion.springDamping,
            stiffness: Fluent2Motion.springGentle,
          ),
          settings: settings,
          width: Fluent2ChromeMetrics.drawerWidth,
          barrierLabel: RawWidgetsLocalizations.of(context)
              .modalBarrierDismissLabel,
          barrierColor: t.overlay,
          builder: (sheetContext, _) => card(sheetContext, _SheetPlace.side),
        );
      }
      return RawModalDialogRoute<T>(
        motion: const RawMotion.spring(
          dampingRatio: Fluent2Motion.springDamping,
          stiffness: Fluent2Motion.springGentle,
        ),
        settings: settings,
        barrierDismissible: true,
        barrierLabel: RawWidgetsLocalizations.of(context)
            .modalBarrierDismissLabel,
        barrierColor: t.overlay,
        builder: (sheetContext, details) => fluent2Fade(
          details.animation,
          Center(
            child: SizedBox(
              width: Fluent2ChromeMetrics.dialogWidth,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxHeight: most),
                child: card(sheetContext, _SheetPlace.dialog),
              ),
            ),
          ),
        ),
      );
    }
    // A page sheet stands at the tallest a sheet stands (a share of the room
    // over the keyboard); a drawer as tall as its content.
    return RawBottomSheetRoute<T>(
      motion: const RawMotion.spring(
        dampingRatio: Fluent2Motion.springDamping,
        stiffness: Fluent2Motion.springGentle,
      ),
      settings: settings,
      barrierColor: t.overlay,
      barrierLabel: RawWidgetsLocalizations.of(context)
          .modalBarrierDismissLabel,
      snapSizes: drawer ? null : const [Fluent2ChromeMetrics.sheetMaxFraction],
      builder: (sheetContext, details) => fluent2BottomSheetPlace(
        maxHeight: most,
        fill: !drawer,
        child: PrimaryScrollController(
          controller: details.scrollController,
          child: card(sheetContext, _SheetPlace.bottom),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
    );
    properties
      ..add(fluent2WidgetProperty('title', title))
      ..add(ObjectFlagProperty<VoidCallback?>.has('onClose', onClose));
  }
}

/// The card a sheet page stands on, the page told it has no status bar
/// above it.
class _PageSheetCard extends StatelessWidget {
  const _PageSheetCard({required this.child, this.place});

  final Widget child;
  final _SheetPlace? place;

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final inner = MediaQuery(
      data: mq.copyWith(
        padding: mq.padding.copyWith(top: 0),
        viewPadding: mq.viewPadding.copyWith(top: 0),
      ),
      child: child,
    );
    return switch (place) {
      null => Fluent2SheetCard(child: inner),
      _SheetPlace.bottom => Fluent2SheetCard.bottom(child: inner),
      _SheetPlace.dialog => Fluent2SheetCard.dialog(child: inner),
      _SheetPlace.side => Fluent2SheetCard.side(child: inner),
    };
  }
}
