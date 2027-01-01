/// Dialogs, sheets and toasts, with the functions that show them.
library;

import 'dart:math' as math;

import 'package:flutter/physics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'parts/corners.dart';
import 'parts/curved.dart';
import 'route_theme.dart';
import 'surface.dart';
import 'theme.dart';
import 'lettering.dart';
import 'glyphs.dart';
import 'parts/field_room.dart';
import 'pointer_light.dart';

/// The movement of a spring as a [Curve], which reaches 1 when the spring is
/// almost still.
class StudioSpringCurve extends Curve {
  /// A spring with [stiffness].
  const StudioSpringCurve(this.stiffness);

  /// How stiff the spring is; a stiffer one is faster.
  final double stiffness;

  /// How long the spring takes to come almost to a stop.
  Duration get settle {
    final omega = math.sqrt(stiffness);
    // (1 + ωt)e^(-ωt) = 0.001 at ωt ≈ 9.23.
    return Duration(microseconds: (9.23 / omega * 1e6).round());
  }

  @override
  double transformInternal(double t) {
    final omega = math.sqrt(stiffness);
    final sim = SpringSimulation(
      SpringDescription(mass: 1, stiffness: stiffness, damping: 2 * omega),
      0,
      1,
      0,
    );
    final s = settle.inMicroseconds / 1e6;
    return t >= 1 ? 1 : sim.x(t * s).clamp(0.0, 1.0);
  }
}

/// Shows a [StudioDialog] over the page and completes with the value it is
/// closed with.
///
/// Escape and going back always close it. A press outside closes a dialog, but
/// not an alert ([isAlert]), unless [barrierDismissible] says otherwise.
///
/// ```dart
/// showStudioDialog<bool>(context: context, builder: (context) => StudioDialog(title: Text('Discard this take?'), actions: [StudioButton(Text('Keep'), onPressed: () => Navigator.pop(context, false))]))
/// ```
Future<T?> showStudioDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool? barrierDismissible,
  bool isAlert = false,
}) {
  final theme = StudioTheme.of(context);
  final dressed = studioRouteTheme(context);
  return Navigator.of(context, rootNavigator: true).push<T>(
    RawModalDialogRoute<T>(
      motion: RawMotion.spring(
        dampingRatio: StudioTheme.of(context).motion.overlay.dampingRatio,
        stiffness: StudioTheme.of(context).motion.overlay.stiffness,
      ),
      isAlert: isAlert,
      barrierDismissible: barrierDismissible,
      barrierColor: theme.colors.scrim,
      builder: (context, details) => dressed(
        RawAboveKeyboard(
          child: SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(StudioSpacing.large),
                child: _Rise(
                  animation: details.animation,
                  child: Builder(builder: builder),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

// The module rising on the route's spring: from 96% of its size, solid
// within the first third of its rise. (Under Reduce Motion the spring
// stands at 1 and the route fades it.)
class _Rise extends StatelessWidget {
  const _Rise({required this.animation, required this.child});

  final Animation<double> animation;
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: animation,
    child: child,
    builder: (context, child) {
      final t = animation.value;
      return Opacity(
        opacity: (t / 0.35).clamp(0.0, 1.0),
        child: Transform.scale(scale: 0.96 + 0.04 * t, child: child),
      );
    },
  );
}

/// A dialog with a [title], [content] and buttons. Show it with
/// [showStudioDialog].
///
/// The buttons stand side by side, or in a column when they don't fit. A long
/// [content] scrolls between the title and the buttons.
///
/// ```dart
/// StudioDialog(title: Text('Discard this take?'), content: const Text('The 4 minutes you recorded will be gone.'), actions: [StudioButton(Text('Keep'), onPressed: keep), StudioButton.lit(Text('Discard'), isDestructiveAction: true, onPressed: discard)])
/// ```
class StudioDialog extends StatelessWidget {
  /// A dialog with [title].
  const StudioDialog({
    super.key,
    required this.title,
    this.content,
    this.actions = const [],
    this.style,
  });

  /// The title.
  final Widget title;

  /// The content below the title.
  final Widget? content;

  /// The buttons, the main one last.
  final List<Widget> actions;

  /// Its style, over [StudioComponentThemes.dialog].
  ///
  /// Doesn't use `alignment`, `iconSize`, `mouseCursor`, `backgroundBuilder`
  /// and `foregroundBuilder`.
  final StudioStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.components.dialog], const {});
    final outer = studioOuterCorners(
      theme,
      layered,
      theme.radiusPanel,
      Directionality.of(context),
    );
    final screen = MediaQuery.sizeOf(context);
    final narrow = screen.width < StudioMetrics.tablet;
    final night = c.brightness == Brightness.dark;
    // Never taller than the window: a long [content] scrolls between the
    // title and the keys, which stay in view. A style's sizes are the
    // panel's, within the window.
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: math.max(0, screen.height - 2 * StudioSpacing.large),
      ),
      child: ConstrainedBox(
        constraints: layered.within(const BoxConstraints(maxWidth: 440)),
        child: Semantics(
          scopesRoute: true,
          namesRoute: true,
          explicitChildNodes: true,
          label: studioPlainText(title),
          child: DecoratedBox(
            decoration: studioShadowed(
              radii: outer,
              own: BorderRadius.circular(theme.radiusPanel),
              shadows: [
                BoxShadow(
                  color: c.shadow.withValues(alpha: night ? 0.6 : 0.28),
                  blurRadius: 32,
                  offset: const Offset(0, 14),
                ),
              ],
            ),
            child: StudioSurface(
              decoration: layered.on(
                c.panelDecoration.copyWith(radius: theme.radiusPanel),
              ),
              child: StudioGroundScope(
                ground: StudioGround.plate,
                child: RawScrollingBody(
                  padding:
                      layered.padding(Directionality.of(context)) ??
                      const EdgeInsets.all(StudioSpacing.large),
                  minChildHeight: studioFieldRoom(context),
                  top: Padding(
                    padding: EdgeInsets.only(
                      bottom: content == null ? 0 : StudioSpacing.small,
                    ),
                    child: ExcludeSemantics(
                      child: StudioSlotText(
                        title,
                        style: layered.text(
                          theme.textTheme.title.copyWith(
                            fontSize: 20,
                            height: 26 / 20,
                            color: layered.foregroundColor ?? c.legend,
                          ),
                        ),
                      ),
                    ),
                  ),
                  bottom: actions.isEmpty
                      ? null
                      : Padding(
                          padding: const EdgeInsets.only(
                            top: StudioSpacing.large,
                          ),
                          child: RawActionBar(
                            expanded: narrow,
                            spacing: StudioSpacing.medium,
                            overflowSpacing: StudioSpacing.small,
                            children: [
                              // At the trailing edge each key is at least a
                              // key's width.
                              for (final action in actions)
                                ConstrainedBox(
                                  constraints: BoxConstraints(
                                    minWidth: narrow ? 0 : _leastActionWidth,
                                  ),
                                  child: action,
                                ),
                            ],
                          ),
                        ),
                  child: DefaultTextStyle(
                    style: theme.textTheme.body.copyWith(
                      color: c.legendMuted,
                      fontSize: 15,
                      height: 22 / 15,
                    ),
                    child: content ?? const SizedBox.shrink(),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('title', title, defaultValue: null))
      ..add(
        DiagnosticsProperty<StudioStyle>('style', style, defaultValue: null),
      );
  }
}

const double _leastActionWidth = 112;

/// Shows a [StudioSheet] at the bottom of the screen and completes with the
/// value it is closed with. In a window that is at least [dialogFrom] wide it
/// stands in the middle, as a dialog; null keeps it at the bottom.
///
/// Dragging it down, Escape and going back close it, and a press outside does
/// when [barrierDismissible] is true.
///
/// [style] doesn't use `alignment`, `mouseCursor`, `backgroundBuilder` and
/// `foregroundBuilder`.
///
/// ```dart
/// showStudioBottomSheet<void>(context: context, title: 'Export', builder: (context) => const Text('MP3, 128 kbps'))
/// ```
Future<T?> showStudioBottomSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  String? title,
  bool barrierDismissible = true,
  StudioStyle? style,
  double? dialogFrom = 600,
}) {
  final theme = StudioTheme.of(context);
  final dressed = studioRouteTheme(context);
  return Navigator.of(context, rootNavigator: true).push<T>(
    RawBottomSheetRoute<T>(
      // Clear of a phone's status bar, and over its navigation bar.
      useSafeArea: true,
      coversNavigationBar: true,
      dialogFrom: dialogFrom,
      motion: RawMotion.spring(
        dampingRatio: _drawerSpring(context).dampingRatio,
        stiffness: _drawerSpring(context).stiffness,
      ),
      barrierColor: theme.colors.scrim,
      barrierDismissible: barrierDismissible,
      semanticLabel: title,
      builder: (context, details) => dressed(
        _AtTheFoot(
          onTap: barrierDismissible ? details.close : null,
          child: StudioSheet(
            title: switch (title) {
              final v? => Text(v),
              _ => null,
            },
            style: style,
            child: Builder(builder: builder),
          ),
        ),
      ),
    ),
  );
}

// A drawer's runners: a little softer than a dialog's rise.
RawSpringMotion _drawerSpring(BuildContext context) {
  final overlay = StudioTheme.of(context).motion.overlay;
  return RawSpringMotion(
    dampingRatio: overlay.dampingRatio,
    stiffness: overlay.stiffness * 0.8,
  );
}

// A sheet at the foot's middle of a panel the screen's width (ui_core's
// sheet spans the screen): a tap beside it is a tap on the scrim ([onTap],
// null when the scrim does not close).
class _AtTheFoot extends StatelessWidget {
  const _AtTheFoot({required this.child, this.onTap, this.fill = false});

  final Widget child;
  final VoidCallback? onTap;

  // Whether the sheet stands the panel's whole height (a page) rather than
  // its own.
  final bool fill;

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.translucent,
    excludeFromSemantics: true,
    onTap: onTap,
    child: Align(
      alignment: Alignment.bottomCenter,
      heightFactor: fill ? null : 1,
      // The sheet keeps its own taps.
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTap: onTap == null ? null : () {},
        child: child,
      ),
    ),
  );
}

/// A page for the app's router that opens as a sheet, as from `pageBuilder` of
/// go_router. It is as high as its content with [drawer], otherwise 90% of the
/// screen. In a window that is at least [dialogFrom] wide it stands in the
/// middle, as a dialog. With [fullScreen] it covers the whole screen.
///
/// ```dart
/// StudioSheetPage<void>(key: state.pageKey, drawer: true, child: const ExportPage())
/// ```
class StudioSheetPage<T> extends Page<T> {
  /// A sheet with [child].
  const StudioSheetPage({
    required this.child,
    this.drawer = false,
    this.fullScreen = false,
    this.dialogFrom = 600,
    super.key,
    super.name,
    super.arguments,
    super.restorationId,
  });

  /// The content, usually a `StudioScreen`.
  final Widget child;

  /// Whether it is as high as its content, and not 90% of the screen.
  final bool drawer;

  /// Whether it covers the whole screen.
  final bool fullScreen;

  /// The width of the window from which it stands in the middle; null keeps it
  /// at the bottom.
  final double? dialogFrom;

  @override
  Route<T> createRoute(BuildContext context) {
    final theme = StudioTheme.of(context);
    final spring = StudioSpringCurve(_drawerSpring(context).stiffness);
    // The page as it stands now: a router that updates the page in place
    // hands the route the new one.
    Widget current(BuildContext context) {
      final page = ModalRoute.of(context)?.settings;
      return page is StudioSheetPage ? page.child : child;
    }

    final dressed = studioRouteTheme(context, rootNavigator: false);
    Widget scoped(Widget child) => dressed(
      RawRoutePresentationScope(
        presentation: RawRoutePresentation.sheet,
        child: child,
      ),
    );
    Widget rise(
      BuildContext context,
      Animation<double> animation,
      Animation<double> _,
      Widget child,
    ) {
      final reduce = rawReduceMotionOf(context);
      if (reduce) return FadeTransition(opacity: animation, child: child);
      return SlideTransition(
        position: Tween<Offset>(begin: const Offset(0, 1), end: Offset.zero)
            .animate(
              studioCurved(animation, spring, reverseCurve: Curves.easeInCubic),
            ),
        child: child,
      );
    }

    if (fullScreen) {
      return _WholePageRoute<T>(
        settings: this,
        motionDuration: spring.settle,
        pageBuilder: (context, _, _) => Semantics(
          scopesRoute: true,
          explicitChildNodes: true,
          child: scoped(
            Builder(
              builder: (context) => StudioSurface(
                decoration: StudioTheme.of(context).colors.panelDecoration
                    .copyWith(radius: 0),
                child: current(context),
              ),
            ),
          ),
        ),
        transitionsBuilder: rise,
      );
    }
    return RawBottomSheetRoute<T>(
      // Over the navigation bar, as on every phone.
      coversNavigationBar: true,
      motion: RawMotion.spring(
        dampingRatio: _drawerSpring(context).dampingRatio,
        stiffness: _drawerSpring(context).stiffness,
      ),
      settings: this,
      // A drawer rests at its content's height; a sheet at nine tenths of
      // the screen.
      snapSizes: drawer ? null : const [0.9],
      // Clear of a phone's status bar, however tall its content.
      useSafeArea: drawer,
      dialogFrom: dialogFrom,
      barrierColor: theme.colors.scrim,
      builder: (context, details) => scoped(
        _AtTheFoot(
          onTap: details.close,
          fill: !drawer,
          child: StudioSheet(
            style: const StudioStyle(
              padding: WidgetStatePropertyAll(
                EdgeInsets.only(top: StudioSpacing.small),
              ),
            ),
            child: drawer
                ? Builder(builder: current)
                : SizedBox.expand(child: Builder(builder: current)),
          ),
        ),
      ),
    );
  }
}

// A [StudioSheetPage] that is raised as a whole page.
class _WholePageRoute<T> extends PageRouteBuilder<T> with RawPageRouteTimes<T> {
  _WholePageRoute({
    required this.motionDuration,
    required super.pageBuilder,
    required super.transitionsBuilder,
    super.settings,
  }) : super(fullscreenDialog: true);

  @override
  final Duration motionDuration;

  @override
  Duration get reverseMotionDuration => const Duration(milliseconds: 240);
}

/// A sheet, with a handle on a phone and an optional title with a button to
/// close it. Show it with [showStudioBottomSheet]. It is as wide as a phone,
/// and 560 wide in a larger window.
///
/// ```dart
/// StudioSheet(title: Text('Export'), child: const Text('MP3, 128 kbps'))
/// ```
class StudioSheet extends StatelessWidget {
  /// A sheet with [child].
  const StudioSheet({super.key, required this.child, this.title, this.style});

  /// The content.
  final Widget child;

  /// The title. With it the sheet has a button to close it.
  final Widget? title;

  /// Its style, over [StudioComponentThemes.bottomSheet].
  ///
  /// Doesn't use `alignment`, `mouseCursor`, `backgroundBuilder` and
  /// `foregroundBuilder`.
  final StudioStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.components.bottomSheet], const {});
    final words = RawWidgetsLocalizations.of(context);
    final size = MediaQuery.sizeOf(context);
    final night = c.brightness == Brightness.dark;
    final side = size.width < StudioMetrics.tablet
        ? StudioSpacing.pageMargin(size.width)
        : StudioSpacing.regular;
    final dialog = RawBottomSheetRoute.isDialogOf(context);
    final corner = Radius.circular(theme.radiusPanel);
    final own = BorderRadius.vertical(
      top: corner,
      bottom: dialog ? corner : Radius.zero,
    );
    // A sheet rises from the screen's edge: an app's corners take its top
    // ones, and its foot stays square on the edge. A dialog has them all.
    final outer = studioOuterCorners(
      theme,
      layered,
      theme.radiusPanel,
      Directionality.of(context),
    );
    final corners = outer == null || dialog
        ? outer
        : BorderRadiusDirectional.only(
            topStart: outer.topStart,
            topEnd: outer.topEnd,
          );
    // On a phone what it holds starts on the page's margin, as the page's
    // own does; wider, the framed panel's own inset.
    final pad =
        layered.padding(Directionality.of(context)) ??
        EdgeInsets.fromLTRB(
          side,
          StudioSpacing.small,
          side,
          StudioSpacing.regular,
        );
    return ConstrainedBox(
      constraints: layered.within(
        BoxConstraints(
          maxWidth: size.width < StudioMetrics.tablet ? size.width : 560,
          maxHeight: size.height * 0.9,
        ),
      ),
      child: Semantics(
        scopesRoute: true,
        namesRoute: true,
        explicitChildNodes: true,
        label: studioPlainText(title),
        child: DecoratedBox(
          decoration: studioShadowed(
            radii: corners,
            own: own,
            shadows: [
              BoxShadow(
                color: c.shadow.withValues(alpha: night ? 0.55 : 0.22),
                blurRadius: 24,
              ),
            ],
          ),
          child: StudioSheetSurface(
            decoration: layered
                .on(c.panelDecoration.copyWith(radius: 0))
                .copyWith(borderRadius: corners),
            radius: theme.radiusPanel,
            standing: !dialog,
            clipper: corners == null
                ? null
                : StudioCornerClipper(corners, Directionality.of(context)),
            child: StudioGroundScope(
              ground: StudioGround.plate,
              child: SafeArea(
                top: false,
                child: Stack(
                  children: [
                    RawScrollingBody(
                      padding: pad,
                      childMayScroll: true,
                      minChildHeight: studioFieldRoom(context),
                      top: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // The finger slot's room (the slot itself is the
                          // handle over the top, below).
                          if (!dialog) const SizedBox(height: _slotHeight),
                          if (title != null)
                            Padding(
                              padding: const EdgeInsets.only(
                                top: StudioSpacing.small,
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Semantics(
                                      header: true,
                                      child: StudioSlotText(
                                        title!,
                                        style: layered.text(
                                          theme.textTheme.title.copyWith(
                                            fontSize: 18,
                                            height: 24 / 18,
                                            color:
                                                layered.foregroundColor ??
                                                c.legend,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  _CloseKey(
                                    label: words.closeButtonLabel,
                                    iconSize: layered.iconSize,
                                    onPressed: () =>
                                        Navigator.maybePop(context),
                                  ),
                                ],
                              ),
                            )
                          else
                            const SizedBox(height: StudioSpacing.regular),
                          const SizedBox(height: StudioSpacing.small),
                        ],
                      ),
                      child: child,
                    ),
                    // The finger slot, where a hand pulls the drawer: ui_core's
                    // drag handle (a press or Down closes a sheet of one size),
                    // its target the tap floor over the sheet's top, never
                    // narrower than the slot.
                    PositionedDirectional(
                      top: 0,
                      start: 0,
                      end: 0,
                      child: Center(
                        child: RawBottomSheetDragHandle(
                          builder: (context, states) => SizedBox.square(
                            dimension: math.max(
                              RawTapTargets.of(context).sizeOn().shortestSide,
                              _slotWidth,
                            ),
                            child: Align(
                              alignment: Alignment.topCenter,
                              child: Padding(
                                padding: EdgeInsets.only(top: pad.top),
                                child: SizedBox(
                                  width: _slotWidth,
                                  height: _slotHeight,
                                  child: AnimatedStudioSurface(
                                    motion: StudioTheme.of(context).motion.lamp,
                                    decoration: c.recessDecoration.copyWith(
                                      radius: _slotHeight / 2,
                                      focus: studioEdgeLight(c, states),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('title', title, defaultValue: null))
      ..add(
        DiagnosticsProperty<StudioStyle>('style', style, defaultValue: null),
      );
  }
}

// The finger slot's height.
const double _slotHeight = 6;

// The finger slot's length.
const double _slotWidth = 40;

class _CloseKey extends StatelessWidget {
  const _CloseKey({
    required this.label,
    required this.onPressed,
    this.iconSize,
  });

  final String label;
  final VoidCallback onPressed;
  // The glyph's size, the sheet style's `iconSize`, else the look's.
  final double? iconSize;

  @override
  Widget build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    return RawButton(
      onPressed: onPressed,
      semanticLabel: label,
      builder: (context, states, _) => SizedBox.square(
        dimension: theme.controlHeight,
        child: AnimatedStudioSurface(
          decoration: c.keyDecoration.copyWith(
            radius: StudioTheme.of(context).radiusKey,
            travel: states.contains(WidgetState.pressed) ? 1 : 0,
            focus: studioEdgeLight(c, states),
          ),
          child: StudioGlyph(
            RawGlyph.close,
            size: iconSize ?? StudioIconSizes.regular,
            color: c.onKey,
          ),
        ),
      ),
    );
  }
}

/// Shows toasts over [child]: short messages at the bottom of the screen. Put
/// it in `WidgetsApp.builder`, above the navigator, and call [showStudioToast].
///
/// ```dart
/// StudioToaster(child: app)
/// ```
class StudioToaster extends StatelessWidget {
  /// Toasts over [child].
  const StudioToaster({super.key, required this.child, this.style});

  /// The app.
  final Widget child;

  /// The style of the toasts, over [StudioComponentThemes.toast].
  ///
  /// Doesn't use `alignment`, `iconSize`, `mouseCursor`, `backgroundBuilder`
  /// and `foregroundBuilder`.
  final StudioStyle? style;

  @override
  Widget build(BuildContext context) => RawToaster(
    motion: RawMotion.spring(
      dampingRatio: StudioTheme.of(context).motion.overlay.dampingRatio,
      stiffness: StudioTheme.of(context).motion.overlay.stiffness,
    ),
    constraints: RawStyleOf([
      style,
      StudioTheme.of(context).components.toast,
    ], const {}).within(const BoxConstraints(maxWidth: 480)),
    gap: StudioSpacing.small,
    toastBuilder: (context, details) => _Toast(details, style),
    child: child,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<StudioStyle>('style', style, defaultValue: null),
    );
  }
}

class _Toast extends StatelessWidget {
  const _Toast(this.details, this.style);

  final RawToastDetails details;
  final StudioStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    final t = details.toast;
    final layered = RawStyleOf([style, theme.components.toast], const {});
    final outer = studioOuterCorners(
      theme,
      layered,
      theme.radiusDisplay,
      Directionality.of(context),
    );
    final ink = layered.foregroundColor ?? c.onReadout;
    final words = RawWidgetsLocalizations.of(context);
    final opacity = details.animation.drive(
      Animatable<double>.fromCallback((v) => v.clamp(0.0, 1.0)),
    );
    return FadeTransition(
      opacity: opacity,
      child: Semantics(
        liveRegion: true,
        container: true,
        child: DecoratedBox(
          decoration: studioShadowed(
            radii: outer,
            own: BorderRadius.circular(theme.radiusDisplay),
            shadows: [
              BoxShadow(
                color: c.shadow.withValues(alpha: 0.35),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: StudioSurface(
            decoration: layered.on(
              c.readoutDecoration.copyWith(
                radius: theme.radiusDisplay,
                depth: StudioDepth.level,
                focus: details.focused ? c.focusRing : null,
              ),
            ),
            child: Padding(
              padding:
                  layered.padding(Directionality.of(context)) ??
                  const EdgeInsetsDirectional.only(
                    start: StudioSpacing.regular,
                    end: StudioSpacing.tight,
                    top: StudioSpacing.tight,
                    bottom: StudioSpacing.tight,
                  ),
              child: Row(
                children: [
                  const StudioLamp(on: true),
                  const SizedBox(width: StudioSpacing.medium),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: StudioSpacing.small,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (t.title != null)
                            Text(
                              t.title!,
                              style: theme.textTheme.label.copyWith(
                                color: ink,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          Text(
                            t.message,
                            style: layered.text(
                              theme.textTheme.body.copyWith(
                                color: ink,
                                fontSize: 15,
                                height: 20 / 15,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (t.actionLabel != null && details.runAction != null)
                    _ToastKey(
                      label: t.actionLabel!,
                      onPressed: details.runAction!,
                      child: Text(
                        t.actionLabel!,
                        style: theme.textTheme.label.copyWith(
                          color: c.readoutLit,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  _ToastKey(
                    label: words.closeButtonLabel,
                    onPressed: details.dismiss,
                    square: true,
                    child: StudioGlyph(
                      RawGlyph.close,
                      size: StudioIconSizes.medium,
                      color: ink,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ToastKey extends StatelessWidget {
  const _ToastKey({
    required this.label,
    required this.onPressed,
    required this.child,
    this.square = false,
  });

  final String label;
  final VoidCallback onPressed;
  final Widget child;
  final bool square;

  // The key's face: as tall as a key on the bar, over the tap floor.
  static const double _keySide = StudioMetrics.controlHeight;

  @override
  Widget build(BuildContext context) {
    final c = StudioTheme.of(context).colors;
    return RawButton(
      onPressed: onPressed,
      semanticLabel: label,
      excludeSemantics: true,
      builder: (context, states, _) => ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: _keySide,
          minHeight: _keySide,
          maxWidth: square ? _keySide : double.infinity,
        ),
        child: AnimatedStudioSurface(
          decoration: StudioDecoration(
            fill: c.readoutLow,
            fillLow: c.readoutLow,
            depth: StudioDepth.sunk,
            radius:
                StudioTheme.of(context).radiusDisplay -
                StudioMetrics.recessInset,
            presence:
                states.contains(WidgetState.pressed) ||
                    states.contains(WidgetState.hovered)
                ? 1
                : 0,
            focus: studioEdgeLight(c, states),
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: square ? 0 : StudioSpacing.medium,
            ),
            child: Center(widthFactor: 1, child: child),
          ),
        ),
      ),
    );
  }
}

/// Shows [message] in a toast at the bottom, with an optional button, as
/// "Undo". It needs a [StudioToaster] above it.
///
/// It goes away after [duration], but not before 4 seconds, or 10 with a
/// button. Null keeps it until the user closes it.
///
/// ```dart
/// showStudioToast(context, 'Marker added at 12:04', actionLabel: 'Undo', onAction: () {})
/// ```
RawToastController showStudioToast(
  BuildContext context,
  String message, {
  String? title,
  String? actionLabel,
  VoidCallback? onAction,
  Duration? duration = const Duration(seconds: 4),
}) {
  final least = actionLabel != null && onAction != null
      ? const Duration(seconds: 10)
      : const Duration(seconds: 4);
  return RawToaster.of(context).show(
    RawToast(
      message: message,
      title: title,
      actionLabel: actionLabel,
      onAction: onAction,
      duration: duration == null || duration >= least ? duration : least,
    ),
  );
}
