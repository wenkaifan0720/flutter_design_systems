/// What opens over a page: [ApplianceDialog], [ApplianceSheet],
/// [ApplianceSideSheet], [ApplianceActionSheet] and toasts, with the functions
/// that show them.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'finish.dart';
import 'material.dart';
import 'menus.dart';
import 'route_theme.dart';
import 'shared/corners.dart';
import 'shared/field_room.dart';
import 'shared/glyphs.dart';
import 'shared/slot.dart';
import 'shared/window.dart';
import 'theme.dart';

Color _none(Color c) => c.withValues(alpha: 0);

/// A dialog with a [title], a [content] and buttons. When the buttons don't fit
/// side by side they stand below each other, with the main one at the top. Show
/// it with [showApplianceDialog].
///
/// ```dart
/// ApplianceDialog(title: const Text('Remove this item?'), content: const Text('It goes back on the shelf.'), actions: [ApplianceButton(onPressed: () => Navigator.pop(context), child: const Text('Keep')), ApplianceButton.filled(isDestructiveAction: true, onPressed: () => Navigator.pop(context, true), child: const Text('Remove'))])
/// ```
class ApplianceDialog extends StatelessWidget {
  /// A dialog.
  const ApplianceDialog({
    super.key,
    this.icon,
    this.title,
    this.content,
    this.actions = const [],
    this.style,
  });

  /// An icon above the title.
  final Widget? icon;

  /// The title: a [Text] or any widget.
  final Widget? title;

  /// The text or widget below the title.
  final Widget? content;

  /// The buttons, the main one last.
  final List<Widget> actions;

  /// Its style, over [ApplianceThemeData.dialogStyle].
  ///
  /// Doesn't use `foregroundColor`. Also uses `iconColor` and `iconSize`.
  final ApplianceStyle? style;

  /// The largest width.
  static const double maxWidth = 420;

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.dialogStyle], const {});
    final narrow = MediaQuery.sizeOf(context).width < 600;
    return ConstrainedBox(
      constraints: layered.boxOf(const BoxConstraints(maxWidth: maxWidth)),
      // The route scopes it (a dialog, or an alert); its title names it,
      // else the word for a dialog.
      child: Semantics(
        container: true,
        explicitChildNodes: true,
        namesRoute: title == null ? true : null,
        label: title == null
            ? RawWidgetsLocalizations.of(context).dialogLabel
            : null,
        child: _Lid(
          fill: layered.backgroundColor,
          look: layered,
          child: RawScrollingBody(
            padding:
                layered.padding(Directionality.of(context)) ??
                const EdgeInsets.fromLTRB(
                  ApplianceSpacing.large,
                  ApplianceSpacing.large,
                  ApplianceSpacing.large,
                  ApplianceSpacing.regular + 4,
                ),
            minChildHeight: applianceFieldRoom(context),
            top: icon == null && title == null
                ? null
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (icon case final glyph?) ...[
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: IconTheme.merge(
                            data: IconThemeData(
                              size: layered.iconSize ?? 24,
                              color: layered.iconColor ?? c.text,
                            ),
                            child: glyph,
                          ),
                        ),
                        if (title != null || content != null)
                          const SizedBox(height: ApplianceSpacing.medium),
                      ],
                      if (title != null)
                        Semantics(
                          header: true,
                          namesRoute: true,
                          child: applianceSlot(
                            title!,
                            layered.text(
                              theme.textTheme.title.copyWith(fontSize: 20),
                            ),
                            (words, style) => Text(words, style: style),
                          ),
                        ),
                      if (title != null && content != null)
                        const SizedBox(height: ApplianceSpacing.small),
                    ],
                  ),
            bottom: actions.isEmpty
                ? null
                : Padding(
                    padding: const EdgeInsets.only(top: ApplianceSpacing.large),
                    child: RawActionBar(
                      spacing: ApplianceSpacing.small,
                      overflowSpacing: ApplianceSpacing.small,
                      // A phone spreads the keys over the dialog's width.
                      expanded: narrow,
                      children: actions,
                    ),
                  ),
            child: DefaultTextStyle.merge(
              style: theme.textTheme.body.copyWith(color: c.textMuted),
              child: content ?? const SizedBox.shrink(),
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
      ..add(DiagnosticsProperty<Widget>('icon', icon, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('title', title, defaultValue: null))
      ..add(IntProperty('actions', actions.length));
  }
}

/// A raised panel with a wide shadow, for dialogs and sheets.
class _Lid extends StatelessWidget {
  const _Lid({required this.child, this.fill, this.top = true, this.look});

  final Widget child;
  final Color? fill;
  final bool top;

  // The part's style: its corners shape the lid (a sheet's top ones alone where
  // its foot is square on the screen's edge), and its shade follows them.
  final RawStyleOf? look;

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    final night = c.brightness == Brightness.dark;
    final radius = top
        ? BorderRadius.circular(theme.radiusLid)
        : BorderRadius.vertical(top: Radius.circular(theme.radiusLid));
    final look = this.look;
    final outer = look == null
        ? null
        : applianceOuterCorners(
            theme,
            look,
            theme.radiusLid,
            Directionality.of(context),
          );
    final radii = outer == null || top
        ? outer
        : BorderRadiusDirectional.only(
            topStart: outer.topStart,
            topEnd: outer.topEnd,
          );
    final face = ApplianceSurfaceDecoration(
      top: fill ?? c.keyTop,
      bottom: fill ?? c.surface,
      lift: 1,
      radius: radius,
      borderRadius: radii,
      foreground: c.text,
    );
    return DecoratedBox(
      // A style's shadows are cast by the lid's face in place of its shade.
      decoration: applianceShadowed(
        radii: radii,
        own: radius,
        shadows: look?.shadows != null
            ? const []
            : [
                BoxShadow(
                  color: c.shade.withValues(alpha: night ? 0.5 : 0.18),
                  blurRadius: 32,
                  offset: const Offset(0, 12),
                ),
              ],
      ),
      child: ApplianceSurface(
        decoration: look?.borderOn(face) ?? face,
        // What the lid holds is moulded into it.
        child: ApplianceGroundScope(
          ground: ApplianceGround.panel,
          child: child,
        ),
      ),
    );
  }
}

/// Shows a dialog in the middle of the screen, over a darker page. The focus
/// moves into it, and back when it closes.
///
/// Escape and Back close it. So does a press outside when [barrierDismissible]
/// is true; null means yes for a dialog and no with [isAlert]. A screen reader
/// reads it as a dialog, or as an alert with [isAlert].
///
/// ```dart
/// final remove = await showApplianceDialog<bool>(context: context, builder: (context) => const ApplianceDialog(title: Text('Remove this item?')));
/// ```
Future<T?> showApplianceDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool? barrierDismissible,
  bool isAlert = false,
}) {
  final theme = ApplianceTheme.of(context);
  final dressed = applianceRouteTheme(context);
  return Navigator.of(context, rootNavigator: true).push<T>(
    RawModalDialogRoute<T>(
      motion: RawMotion.spring(
        dampingRatio: applianceSpringOf(ApplianceTheme.of(context).motion.lid)
            .dampingRatio,
        stiffness: applianceSpringOf(ApplianceTheme.of(context).motion.lid)
            .stiffness,
      ),
      isAlert: isAlert,
      barrierDismissible: barrierDismissible,
      barrierColor: theme.colors.scrim,
      builder: (context, details) => dressed(
        RawAboveKeyboard(
          child: SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(ApplianceSpacing.large),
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

// A lid rising on the route's spring: up from 12 px below, from 96% of its
// size, solid within the first third of its rise. (Under Reduce Motion the
// spring stands at 1 and the route fades it.)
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
        opacity: (t / 0.3).clamp(0.0, 1.0),
        child: Transform.translate(
          offset: Offset(0, 12 * (1 - t)),
          child: Transform.scale(scale: 0.96 + 0.04 * t, child: child),
        ),
      );
    },
  );
}

// The sheet route's scroll controller, for an [ApplianceSheet]'s content:
// a drag up grows nothing (a sheet has one size) and a drag down with the
// content at its top takes the sheet down with it.
class _SheetScroll extends InheritedWidget {
  const _SheetScroll({required this.controller, required super.child});

  final ScrollController controller;

  static ScrollController? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_SheetScroll>()?.controller;

  @override
  bool updateShouldNotify(_SheetScroll oldWidget) =>
      controller != oldWidget.controller;
}

// A sheet at the foot's middle of a panel the screen's width: a tap beside
// it is a tap on the scrim ([onTap], null when the scrim does not close).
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

/// A sheet with a [title], a close button, a [child] and buttons in [footer].
/// On a phone it has the width of the screen and a handle at its top; in a
/// wider window it is 560 wide. Show it with [showApplianceSheet].
///
/// ```dart
/// ApplianceSheet(title: const Text('Filter'), onClose: () => Navigator.pop(context), child: const Text('In stock only'))
/// ```
class ApplianceSheet extends StatelessWidget {
  /// A sheet with [child].
  const ApplianceSheet({
    super.key,
    required this.child,
    this.title,
    this.onClose,
    this.footer = const [],
    this.style,
  });

  /// The content.
  final Widget child;

  /// The title: a [Text] or any widget.
  final Widget? title;

  /// Called by the close button; null shows no close button.
  final VoidCallback? onClose;

  /// The buttons at the bottom, the main one last.
  final List<Widget> footer;

  /// Its style, over [ApplianceThemeData.sheetStyle] and
  /// [ApplianceThemeData.dialogStyle].
  ///
  /// Doesn't use `foregroundColor`. Also uses `tapTargetSize`.
  final ApplianceStyle? style;

  /// The largest width.
  static const double maxWidth = 560;

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([
      style,
      theme.sheetStyle,
      theme.dialogStyle,
    ], const {});
    final media = MediaQuery.of(context);
    final words = RawWidgetsLocalizations.of(context);
    final dialog = RawBottomSheetRoute.isDialogOf(context);
    return ConstrainedBox(
      constraints: layered.boxOf(
        BoxConstraints(maxWidth: maxWidth, maxHeight: media.size.height * 0.9),
      ),
      // The route scopes and names it.
      child: Semantics(
        explicitChildNodes: true,
        child: _Lid(
          top: dialog,
          fill: layered.backgroundColor,
          look: layered,
          child: Padding(
            padding: EdgeInsets.only(bottom: media.padding.bottom),
            child: Stack(
              children: [
                RawScrollingBody(
                  controller: _SheetScroll.of(context),
                  minChildHeight: applianceFieldRoom(context),
                  top: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Room for the grip.
                      if (!dialog)
                        const SizedBox(height: ApplianceSpacing.small + 6),
                      Padding(
                        padding: EdgeInsetsDirectional.fromSTEB(
                          ApplianceSpacing.large,
                          dialog
                              ? ApplianceSpacing.regular
                              : ApplianceSpacing.small,
                          ApplianceSpacing.regular,
                          0,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: title == null
                                  ? const SizedBox()
                                  : Semantics(
                                      header: true,
                                      child: applianceSlot(
                                        title!,
                                        layered.text(
                                          theme.textTheme.title.copyWith(
                                            fontSize: 20,
                                          ),
                                        ),
                                        (words, style) =>
                                            Text(words, style: style),
                                      ),
                                    ),
                            ),
                            if (onClose != null)
                              ApplianceIconButton(
                                icon: ApplianceTheme.of(context).glyphs
                                    .build(context, RawGlyph.close),
                                semanticLabel: words.closeButtonLabel,
                                onPressed: onClose,
                                style: const RawStyle(
                                  minimumSize: WidgetStatePropertyAll(
                                    Size.square(40),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  bottom: footer.isNotEmpty
                      ? Padding(
                          padding: const EdgeInsets.fromLTRB(
                            ApplianceSpacing.large,
                            0,
                            ApplianceSpacing.large,
                            ApplianceSpacing.large,
                          ),
                          child: RawActionBar(
                            spacing: ApplianceSpacing.small,
                            overflowSpacing: ApplianceSpacing.small,
                            expanded: true,
                            children: footer,
                          ),
                        )
                      : null,
                  child: Padding(
                    padding:
                        layered.padding(Directionality.of(context)) ??
                        const EdgeInsets.fromLTRB(
                          ApplianceSpacing.large,
                          ApplianceSpacing.regular,
                          ApplianceSpacing.large,
                          ApplianceSpacing.large,
                        ),
                    child: child,
                  ),
                ),
                // The grip: a short moulded slot, ui_core's handle (a press
                // or Down closes the sheet; it has one size). Its target, the
                // touch floor (40, or the app's), stands over the title
                // row's middle.
                PositionedDirectional(
                  top: 0,
                  start: 0,
                  end: 0,
                  child: Center(
                    child: RawBottomSheetDragHandle(
                      builder: (context, states) => applianceTapTarget(
                        context,
                        layered,
                        alignment: AlignmentDirectional.topCenter,
                        child: SizedBox.fromSize(
                          size: RawTapTargets.of(context).touch,
                          child: Align(
                            alignment: Alignment.topCenter,
                            child: Padding(
                              padding: const EdgeInsets.only(
                                top: ApplianceSpacing.small,
                              ),
                              child: SizedBox(
                                width: 40,
                                height: 6,
                                child: ApplianceSurface(
                                  decoration:
                                      ApplianceSurfaceDecoration.well(
                                        c,
                                        fill: c.trough,
                                        radius: 3,
                                      ).copyWith(
                                        focus:
                                            states.contains(WidgetState.focused)
                                            ? c.focus
                                            : c.focus.withValues(alpha: 0),
                                      ),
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
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('title', title, defaultValue: null))
      ..add(IntProperty('footer', footer.length));
  }
}

/// Shows a sheet from the bottom of the screen, or in the middle of a window at
/// least [dialogFrom] wide; null keeps it at the bottom. The focus moves into
/// it, and back when it closes.
///
/// A pull down, Escape and Back close it, and a press outside does with
/// [barrierDismissible]. With Reduce Motion it fades in. [semanticLabel] is its
/// name for a screen reader.
///
/// ```dart
/// showApplianceSheet<void>(context: context, builder: (context) => ApplianceSheet(title: const Text('Filter'), onClose: () => Navigator.pop(context), child: const Text('In stock only')))
/// ```
Future<T?> showApplianceSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
  String? semanticLabel,
  double? dialogFrom = 600,
}) {
  final theme = ApplianceTheme.of(context);
  final dressed = applianceRouteTheme(context);
  return Navigator.of(context, rootNavigator: true).push<T>(
    RawBottomSheetRoute<T>(
      // Clear of a phone's status bar, and over its navigation bar.
      useSafeArea: true,
      coversNavigationBar: true,
      dialogFrom: dialogFrom,
      motion: RawMotion.spring(
        dampingRatio: applianceSpringOf(ApplianceTheme.of(context).motion.slide)
            .dampingRatio,
        stiffness: applianceSpringOf(ApplianceTheme.of(context).motion.slide)
            .stiffness,
      ),
      barrierColor: theme.colors.scrim,
      barrierDismissible: barrierDismissible,
      semanticLabel: semanticLabel,
      builder: (context, details) => dressed(
        _SheetScroll(
          controller: details.scrollController,
          child: _AtTheFoot(
            onTap: barrierDismissible ? details.close : null,
            child: Builder(builder: builder),
          ),
        ),
      ),
    ),
  );
}

/// Shows an [ApplianceSheet] with [title], a close button and the content of
/// [builder], as [showApplianceSheet] does.
///
/// ```dart
/// showApplianceBottomSheet<void>(context: context, title: const Text('Filter'), builder: (context) => const Text('In stock only'))
/// ```
Future<T?> showApplianceBottomSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  Widget? title,
  List<Widget> footer = const [],
  bool barrierDismissible = true,
  double? dialogFrom = 600,
}) => showApplianceSheet<T>(
  context: context,
  dialogFrom: dialogFrom,
  barrierDismissible: barrierDismissible,
  semanticLabel: applianceTextOf(title),
  builder: (context) => ApplianceSheet(
    title: title,
    footer: footer,
    onClose: () => Navigator.of(context).maybePop(),
    child: Builder(builder: builder),
  ),
);

/// Shows the toasts of [showApplianceToast] over [child], at the bottom of the
/// screen. [ApplianceApp] and [ApplianceHost] have one already.
///
/// ```dart
/// ApplianceToaster(child: app)
/// ```
class ApplianceToaster extends StatelessWidget {
  /// Toasts over [child].
  const ApplianceToaster({super.key, required this.child, this.style});

  /// The app.
  final Widget child;

  /// The style of all toasts, over [ApplianceThemeData.toastStyle].
  ///
  /// Also uses `tapTargetSize`.
  final ApplianceStyle? style;

  @override
  Widget build(BuildContext context) => RawToaster(
    motion: RawMotion.spring(
      dampingRatio: applianceSpringOf(ApplianceTheme.of(context).motion.lid)
          .dampingRatio,
      stiffness: applianceSpringOf(ApplianceTheme.of(context).motion.lid)
          .stiffness,
    ),
    constraints: RawStyleOf([
      style,
      ApplianceTheme.of(context).toastStyle,
    ], const {}).boxOf(const BoxConstraints(maxWidth: 440)),
    gap: ApplianceSpacing.small,
    toastBuilder: (context, details) => _Toast(details, style),
    child: child,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<ApplianceStyle>('style', style, defaultValue: null),
    );
  }
}

class _Toast extends StatelessWidget {
  const _Toast(this.details, this.style);

  final RawToastDetails details;
  final ApplianceStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    final t = details.toast;
    final layered = RawStyleOf([style, theme.toastStyle], const {});
    final glass = layered.backgroundColor ?? c.display;
    final legend = layered.foregroundColor ?? c.onDisplay;
    final words = RawWidgetsLocalizations.of(context);
    // The lamp and the action light in the signal: bright on dark mode's
    // glass, its words' deep ink on light mode's LCD.
    final lcd = glass.computeLuminance() > 0.4;
    final glow = lcd ? c.signal : c.signalTop;
    final action = lcd ? c.signalText : c.signalTop;
    final glassRadius = theme.radiusLid - ApplianceMetrics.windowInset;
    // A style's corners shape the toast's lid; its glass follows them,
    // concentric, a window's inset in.
    final outer = applianceOuterCorners(
      theme,
      layered,
      theme.radiusLid,
      Directionality.of(context),
    );
    const keyInset = ApplianceSpacing.tight;
    Widget key({
      required String label,
      required VoidCallback onPressed,
      required Widget Function(Color ink) child,
    }) => RawButton(
      onPressed: onPressed,
      semanticLabel: label,
      excludeSemantics: true,
      builder: (context, states, _) {
        final pressed = states.contains(WidgetState.pressed);
        return AnimatedApplianceSurface(
          decoration: ApplianceSurfaceDecoration(
            top: pressed ? legend.withValues(alpha: 0.12) : _none(legend),
            bottom: pressed ? legend.withValues(alpha: 0.12) : _none(legend),
            radius: BorderRadius.circular(glassRadius - keyInset),
            travel: pressed ? 0.6 : 0,
            foreground: legend,
            focus: states.contains(WidgetState.focused)
                ? c.focus
                : _none(c.focus),
          ),
          child: applianceTapTarget(
            context,
            layered,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: ApplianceSpacing.small,
                ),
                child: Center(widthFactor: 1, child: child(legend)),
              ),
            ),
          ),
        );
      },
    );
    final opacity = details.animation.drive(
      Animatable<double>.fromCallback((v) => v.clamp(0.0, 1.0)),
    );
    return FadeTransition(
      opacity: opacity,
      child: Semantics(
        liveRegion: true,
        container: true,
        child: _Lid(
          look: layered,
          child: Padding(
            padding:
                layered.padding(Directionality.of(context)) ??
                const EdgeInsets.all(ApplianceMetrics.windowInset),
            child: ApplianceSurface(
              decoration: applianceWindowDecoration(
                theme,
                ApplianceSurfaceDecoration.well(
                  c,
                  fill: glass,
                  radius: glassRadius,
                ).copyWith(
                  focus: details.focused ? c.focus : _none(c.focus),
                  borderRadius: outer == null
                      ? null
                      : applianceNestedCorners(
                          outer,
                          inset: ApplianceMetrics.windowInset,
                        ),
                ),
              ),
              child: applianceWindowFigures(
                theme,
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(
                    ApplianceSpacing.medium,
                    keyInset,
                    keyInset,
                    keyInset,
                  ),
                  child: IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Center(child: ApplianceLamp(lit: true, color: glow)),
                        const SizedBox(width: ApplianceSpacing.medium),
                        Expanded(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (t.title != null)
                                Text(
                                  t.title!,
                                  style: theme.textTheme.label.copyWith(
                                    color: legend,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              Text(
                                t.message,
                                style: layered.text(
                                  theme.textTheme.body.copyWith(color: legend),
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (t.actionLabel != null &&
                            details.runAction != null) ...[
                          const SizedBox(width: ApplianceSpacing.small),
                          key(
                            label: t.actionLabel!,
                            onPressed: details.runAction!,
                            // As large as the words it answers.
                            child: (ink) => Text(
                              t.actionLabel!,
                              style: theme.textTheme.label.copyWith(
                                color: action,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                        key(
                          label: words.closeButtonLabel,
                          onPressed: details.dismiss,
                          child: (ink) => applianceGlyph(
                            context,
                            RawGlyph.close,
                            size: 18,
                            color: ink,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Shows a toast with [message], and a button when [actionLabel] and [onAction]
/// are given, as "Undo".
///
/// It stays for [duration]: 4 seconds by default, or 10 with a button. With
/// [persist] it stays until the user closes it.
///
/// ```dart
/// showApplianceToast(context, 'Added to basket', actionLabel: 'Undo', onAction: () {})
/// ```
RawToastController showApplianceToast(
  BuildContext context,
  String message, {
  String? title,
  String? actionLabel,
  VoidCallback? onAction,
  Duration? duration,
  bool persist = false,
}) => RawToaster.of(context).show(
  RawToast(
    message: message,
    title: title,
    actionLabel: actionLabel,
    onAction: onAction,
    duration: persist
        ? null
        : duration ?? Duration(seconds: actionLabel == null ? 4 : 10),
  ),
);

/// A sheet at the side of the screen, with a [title], a close button, a [child]
/// and buttons in [footer]. Show it with [showApplianceSideSheet].
///
/// ```dart
/// ApplianceSideSheet(title: const Text('Filters'), onClose: () => Navigator.pop(context), child: const Text('In stock only'))
/// ```
class ApplianceSideSheet extends StatelessWidget {
  /// A side sheet with [child].
  const ApplianceSideSheet({
    super.key,
    required this.child,
    this.title,
    this.onClose,
    this.footer = const [],
    this.side = AxisDirection.right,
    this.style,
  });

  /// The content.
  final Widget child;

  /// The title: a [Text] or any widget.
  final Widget? title;

  /// Called by the close button; null shows no close button.
  final VoidCallback? onClose;

  /// The buttons at the bottom, the main one last.
  final List<Widget> footer;

  /// The side of the screen where it stands.
  final AxisDirection side;

  /// Its style, over [ApplianceThemeData.sheetStyle] and
  /// [ApplianceThemeData.dialogStyle].
  ///
  /// Doesn't use `foregroundColor`, `minimumSize`, `maximumSize` and
  /// `fixedSize`.
  final ApplianceStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([
      style,
      theme.sheetStyle,
      theme.dialogStyle,
    ], const {});
    final words = RawWidgetsLocalizations.of(context);
    final media = MediaQuery.of(context);
    final r = Radius.circular(theme.radiusLid);
    final radius = side == AxisDirection.left
        ? BorderRadius.horizontal(right: r)
        : BorderRadius.horizontal(left: r);
    // A style's corners shape the sheet's inner edge alone; the edge on the
    // screen's side stays square.
    final outer = applianceOuterCorners(
      theme,
      layered,
      theme.radiusLid,
      Directionality.of(context),
    )?.resolve(Directionality.of(context));
    final radii = outer == null
        ? null
        : side == AxisDirection.left
        ? BorderRadius.only(
            topRight: outer.topRight,
            bottomRight: outer.bottomRight,
          )
        : BorderRadius.only(
            topLeft: outer.topLeft,
            bottomLeft: outer.bottomLeft,
          );
    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: applianceTextOf(title),
      child: DecoratedBox(
        decoration: applianceShadowed(
          radii: radii,
          own: radius,
          shadows: layered.shadows != null
              ? const []
              : [
                  BoxShadow(
                    color: c.shade.withValues(
                      alpha: c.brightness == Brightness.dark ? 0.5 : 0.18,
                    ),
                    blurRadius: 32,
                  ),
                ],
        ),
        child: ApplianceSurface(
          // A style's rim and relief; its shadows cast by the face.
          decoration: layered.borderOn(
            ApplianceSurfaceDecoration(
              top: layered.backgroundColor ?? c.keyTop,
              bottom: layered.backgroundColor ?? c.surface,
              lift: 1,
              radius: radius,
              borderRadius: radii,
              foreground: c.text,
            ),
          ),
          child: Padding(
            padding: EdgeInsets.only(
              top: media.padding.top,
              bottom: media.padding.bottom,
            ),
            child: RawScrollingBody(
              minChildHeight: applianceFieldRoom(context),
              expand: true,
              top: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(
                  ApplianceSpacing.large,
                  ApplianceSpacing.regular,
                  ApplianceSpacing.regular,
                  0,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: title == null
                          ? const SizedBox()
                          : Semantics(
                              header: true,
                              child: applianceSlot(
                                title!,
                                layered.text(
                                  theme.textTheme.title.copyWith(fontSize: 20),
                                ),
                                (words, style) => Text(words, style: style),
                              ),
                            ),
                    ),
                    if (onClose != null)
                      ApplianceIconButton(
                        icon: ApplianceTheme.of(context).glyphs
                            .build(context, RawGlyph.close),
                        semanticLabel: words.closeButtonLabel,
                        onPressed: onClose,
                        style: const RawStyle(
                          minimumSize: WidgetStatePropertyAll(Size.square(40)),
                        ),
                      ),
                  ],
                ),
              ),
              bottom: footer.isEmpty
                  ? null
                  : Padding(
                      padding: const EdgeInsets.fromLTRB(
                        ApplianceSpacing.large,
                        0,
                        ApplianceSpacing.large,
                        ApplianceSpacing.large,
                      ),
                      child: RawActionBar(
                        spacing: ApplianceSpacing.small,
                        overflowSpacing: ApplianceSpacing.small,
                        expanded: true,
                        children: footer,
                      ),
                    ),
              child: Padding(
                padding:
                    layered.padding(Directionality.of(context)) ??
                    const EdgeInsets.all(ApplianceSpacing.large),
                child: child,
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
    properties.add(
      DiagnosticsProperty<Widget>('title', title, defaultValue: null),
    );
  }
}

/// Shows an [ApplianceSideSheet] with [title] and the content of [builder], at
/// the side that [edge] says. A press outside, Escape, Back, the close button
/// and a drag to the side close it.
///
/// ```dart
/// showApplianceSideSheet<void>(context: context, title: const Text('Filters'), builder: (context) => const Text('In stock only'))
/// ```
Future<T?> showApplianceSideSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  Widget? title,
  List<Widget> footer = const [],
  RawSheetEdge edge = RawSheetEdge.end,
  double width = 380,
}) {
  final theme = ApplianceTheme.of(context);
  final dressed = applianceRouteTheme(context);
  return Navigator.of(context, rootNavigator: true).push<T>(
    RawSideSheetRoute<T>(
      motion: RawMotion.spring(
        dampingRatio: applianceSpringOf(ApplianceTheme.of(context).motion.slide)
            .dampingRatio,
        stiffness: applianceSpringOf(ApplianceTheme.of(context).motion.slide)
            .stiffness,
      ),
      edge: edge,
      width: width,
      barrierColor: theme.colors.scrim,
      semanticLabel: applianceTextOf(title),
      builder: (context, sheet) => dressed(
        ApplianceSideSheet(
          title: title,
          footer: footer,
          side: sheet.side,
          onClose: sheet.close,
          child: Builder(builder: builder),
        ),
      ),
    ),
  );
}

/// An action of an [ApplianceActionSheet].
@immutable
class ApplianceSheetAction {
  /// An action with [label].
  const ApplianceSheetAction(
    this.label, {
    required this.onPressed,
    this.isDestructiveAction = false,
  });

  /// The label: a [Text] or any widget.
  final Widget label;

  /// Called when it is pressed; [showApplianceActionSheet] closes the sheet
  /// first.
  final VoidCallback onPressed;

  /// Whether the action destroys something; it is then in the danger colour.
  final bool isDestructiveAction;
}

/// A sheet with a few actions, and a button to cancel. Show it with
/// [showApplianceActionSheet].
///
/// ```dart
/// ApplianceActionSheet(title: const Text('Order 1042'), actions: [ApplianceSheetAction(const Text('Cancel the order'), isDestructiveAction: true, onPressed: () {})], onCancel: () => Navigator.pop(context))
/// ```
class ApplianceActionSheet extends StatelessWidget {
  /// A sheet with [actions].
  const ApplianceActionSheet({
    super.key,
    required this.actions,
    required this.onCancel,
    this.title,
    this.message,
    this.cancelLabel,
    this.style,
  });

  /// The actions, in order.
  final List<ApplianceSheetAction> actions;

  /// Called by the button to cancel.
  final VoidCallback onCancel;

  /// The title: a [Text] or any widget.
  final Widget? title;

  /// A text below the title.
  final Widget? message;

  /// The label of the button to cancel; null says "Cancel" in the user's
  /// language.
  final String? cancelLabel;

  /// Its style, over [ApplianceThemeData.sheetStyle] and
  /// [ApplianceThemeData.dialogStyle].
  ///
  /// Doesn't use `backgroundColor` and `foregroundColor`.
  final ApplianceStyle? style;

  @override
  Widget build(BuildContext context) {
    final look = RawStyleOf([
      style,
      ApplianceTheme.of(context).sheetStyle,
      ApplianceTheme.of(context).dialogStyle,
    ], const {});
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    final t = theme.textTheme;
    final media = MediaQuery.of(context);
    return ConstrainedBox(
      constraints: look.boxOf(
        const BoxConstraints(maxWidth: ApplianceSheet.maxWidth),
      ),
      // The route scopes and names it.
      child: Semantics(
        explicitChildNodes: true,
        child: _Lid(
          top: RawBottomSheetRoute.isDialogOf(context),
          look: look,
          child: RawScrollingBody(
            controller: _SheetScroll.of(context),
            // A choice at least.
            minChildHeight: applianceFieldRoom(context),
            // A style's padding, above the screen's foot.
            padding: switch (look.padding(Directionality.of(context))) {
              final p? => p.copyWith(bottom: p.bottom + media.padding.bottom),
              null => EdgeInsets.fromLTRB(
                ApplianceSpacing.regular,
                ApplianceSpacing.regular,
                ApplianceSpacing.regular,
                ApplianceSpacing.regular + media.padding.bottom,
              ),
            },
            top: title == null && message == null
                ? null
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (title != null)
                        Semantics(
                          header: true,
                          child: applianceSlot(
                            title!,
                            look.text(t.label).copyWith(color: c.textMuted),
                            (words, style) => Text(
                              words,
                              textAlign: TextAlign.center,
                              style: style,
                            ),
                          ),
                        ),
                      if (message != null)
                        Padding(
                          padding: const EdgeInsets.only(
                            top: ApplianceSpacing.tight,
                          ),
                          child: applianceSlot(
                            message!,
                            t.secondary.copyWith(color: c.textMuted),
                            (words, style) => Text(
                              words,
                              textAlign: TextAlign.center,
                              style: style,
                            ),
                          ),
                        ),
                      const SizedBox(height: ApplianceSpacing.small),
                    ],
                  ),
            bottom: Padding(
              padding: const EdgeInsets.only(top: ApplianceSpacing.regular),
              child: ApplianceButton(
                onPressed: onCancel,
                child: Text(
                  cancelLabel ??
                      RawWidgetsLocalizations.of(context).cancelButtonLabel,
                ),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final a in actions)
                  RawButton(
                    onPressed: a.onPressed,
                    semanticLabel: applianceTextOf(a.label),
                    excludeSemantics: applianceTextOf(a.label) != null,
                    builder: (context, states, _) => ApplianceMenuRow(
                      label: a.label,
                      states: states,
                      isDestructiveAction: a.isDestructiveAction,
                    ),
                  ),
              ],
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
      ..add(IntProperty('actions', actions.length));
  }
}

/// Shows an [ApplianceActionSheet] with [actions] from the bottom of the
/// screen, or in the middle of a window at least [dialogFrom] wide. An action
/// closes it and then runs.
///
/// ```dart
/// showApplianceActionSheet(context: context, title: const Text('Order 1042'), actions: [ApplianceSheetAction(const Text('Cancel the order'), isDestructiveAction: true, onPressed: () {})])
/// ```
Future<void> showApplianceActionSheet({
  required BuildContext context,
  required List<ApplianceSheetAction> actions,
  Widget? title,
  Widget? message,
  String? cancelLabel,
  double? dialogFrom = 600,
}) => showApplianceSheet<void>(
  context: context,
  dialogFrom: dialogFrom,
  semanticLabel: applianceTextOf(title),
  builder: (context) => ApplianceActionSheet(
    title: title,
    message: message,
    cancelLabel: cancelLabel,
    actions: [
      for (final a in actions)
        ApplianceSheetAction(
          a.label,
          isDestructiveAction: a.isDestructiveAction,
          onPressed: () {
            Navigator.of(context).pop();
            a.onPressed();
          },
        ),
    ],
    onCancel: () => Navigator.of(context).pop(),
  ),
);

/// The height of an [ApplianceSheetPage].
enum ApplianceSheetSize {
  /// Nine tenths of the screen.
  standard,

  /// A little over half of the screen.
  drawer,

  /// The whole screen.
  fullScreen,
}

/// A sheet as a page of a [Router] or a [Navigator], as high as [size] says. In
/// a wide window it is 560 wide and stands in the middle.
///
/// [ApplianceAppBar.autoLeading] shows a close button in it.
///
/// ```dart
/// Navigator(pages: const [ApplianceSheetPage<void>(key: ValueKey('filter'), size: ApplianceSheetSize.drawer, child: FilterPage())], onDidRemovePage: (page) {})
/// ```
class ApplianceSheetPage<T> extends Page<T> {
  /// A sheet with [child].
  const ApplianceSheetPage({
    required this.child,
    this.size = ApplianceSheetSize.standard,
    this.dialogFrom = 600,
    super.key,
    super.name,
  });

  /// The page in the sheet.
  final Widget child;

  /// The height.
  final ApplianceSheetSize size;

  /// The width of the window from which it stands in the middle; null keeps it
  /// at the bottom. Has no effect with [ApplianceSheetSize.fullScreen].
  final double? dialogFrom;

  @override
  Route<T> createRoute(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    final dressed = applianceRouteTheme(context, rootNavigator: false);
    return RawBottomSheetRoute<T>(
      // Clear of a phone's status bar, and over its navigation bar.
      useSafeArea: true,
      coversNavigationBar: true,
      dialogFrom: size == ApplianceSheetSize.fullScreen ? null : dialogFrom,
      motion: RawMotion.spring(
        dampingRatio: applianceSpringOf(ApplianceTheme.of(context).motion.slide)
            .dampingRatio,
        stiffness: applianceSpringOf(ApplianceTheme.of(context).motion.slide)
            .stiffness,
      ),
      settings: this,
      snapSizes: [
        switch (size) {
          ApplianceSheetSize.standard => 0.9,
          ApplianceSheetSize.drawer => 0.6,
          ApplianceSheetSize.fullScreen => 1,
        },
      ],
      barrierColor: theme.colors.scrim,
      builder: (sheetContext, details) {
        // Read as it builds: a page the router replaces, or a window that
        // grows, takes the sheet with it.
        final page = ModalRoute.of(sheetContext)?.settings;
        final current = page is ApplianceSheetPage ? page.child : child;
        final media = MediaQuery.of(sheetContext);
        final width = math.min(media.size.width, ApplianceSheet.maxWidth);
        return dressed(
          _AtTheFoot(
            onTap: details.close,
            fill: true,
            child: LayoutBuilder(
              builder: (context, room) => SizedBox(
                width: width,
                height: room.maxHeight,
                child: ClipRRect(
                  borderRadius: size == ApplianceSheetSize.fullScreen
                      ? BorderRadius.zero
                      : details.isDialog
                      ? BorderRadius.circular(
                          ApplianceTheme.of(context).radiusLid,
                        )
                      : BorderRadius.vertical(
                          top: Radius.circular(
                            ApplianceTheme.of(context).radiusLid,
                          ),
                        ),
                  child: MediaQuery(
                    data: media.copyWith(
                      size: Size(width, room.maxHeight),
                      padding: size == ApplianceSheetSize.fullScreen
                          ? media.padding
                          : media.padding.copyWith(top: 0),
                    ),
                    child: RawRoutePresentationScope(
                      presentation: RawRoutePresentation.sheet,
                      child: Semantics(
                        scopesRoute: true,
                        namesRoute: true,
                        explicitChildNodes: true,
                        child: current,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
