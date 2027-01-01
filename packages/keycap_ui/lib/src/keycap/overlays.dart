/// Keycap's dialog, sheets and toasts.
library;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'cap.dart';
import 'parts/backlight.dart';
import 'parts/field_room.dart';
import 'parts/spring_value.dart';
import 'route_theme.dart';
import 'theme.dart';

/// A dialog with a [title], [content] and buttons, [actions]. Show it with [showKeycapDialog].
///
/// If it asks before something is destroyed, its last button is a `KeycapButton.accent` with `isDestructiveAction`.
///
/// ```dart
/// showKeycapDialog(context: context, builder: (context) => KeycapDialog(title: const Text('Delete note?'), actions: [KeycapButton(onPressed: keep, child: const Text('Keep')), KeycapButton.accent(isDestructiveAction: true, onPressed: delete, child: const Text('Delete'))]))
/// ```
class KeycapDialog extends StatelessWidget {
  /// A dialog with [title].
  const KeycapDialog({
    super.key,
    this.title,
    this.content,
    this.actions = const [],
    this.style,
  });

  /// The title, usually a [Text].
  final Widget? title;

  /// A text or other widgets below the title.
  final Widget? content;

  /// The buttons, the main one last. They are side by side, or below each other when they don't fit.
  final List<Widget> actions;

  /// The style; it overrides [KeycapThemeData.dialogStyle]. It is for the panel. Uses only `backgroundColor`,
  /// `padding`, `minimumSize`, `maximumSize`, `fixedSize` and `textStyle`.
  final KeycapStyle? style;

  /// The largest width of a dialog, unless its style sets one.
  static const double maxWidth = 440;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.dialogStyle], const {});
    final narrow = MediaQuery.widthOf(context) < 600;
    return ConstrainedBox(
      constraints: keycapConstraints(layered, maxWidth: maxWidth),
      child: Semantics(
        container: true,
        explicitChildNodes: true,
        namesRoute: title == null ? true : null,
        label: title == null
            ? RawWidgetsLocalizations.of(context).dialogLabel
            : null,
        child: KeycapPanel(
          color: layered.backgroundColor,
          child: RawScrollingBody(
            padding:
                layered.padding(Directionality.of(context)) ??
                const EdgeInsets.fromLTRB(
                  KeycapSpacing.large,
                  KeycapSpacing.large,
                  KeycapSpacing.large,
                  KeycapSpacing.regular + 4,
                ),
            minChildHeight: keycapFieldRoom(context),
            top: title == null
                ? null
                : Padding(
                    padding: EdgeInsets.only(
                      bottom: content == null ? 0 : KeycapSpacing.small,
                    ),
                    child: Semantics(
                      header: true,
                      namesRoute: true,
                      child: keycapText(
                        title!,
                        style: theme.textTheme.title
                            .copyWith(fontSize: 20, height: 26 / 20)
                            .merge(layered.textStyle),
                      ),
                    ),
                  ),
            bottom: actions.isEmpty
                ? null
                : Padding(
                    padding: const EdgeInsets.only(top: KeycapSpacing.large),
                    child: KeycapKeyLine(
                      keys: actions,
                      child: RawActionBar(
                        spacing: KeycapSpacing.small,
                        overflowSpacing: KeycapSpacing.small,
                        expanded: narrow,
                        children: actions,
                      ),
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
      ..add(DiagnosticsProperty<Widget>('title', title, defaultValue: null))
      ..add(IntProperty('actions', actions.length));
  }
}

/// Shows a dialog over the page, usually a [KeycapDialog], and completes with the value it is closed with. Escape
/// closes it. A press outside closes it too, but not an alert ([isAlert]), unless you set [barrierDismissible].
///
/// ```dart
/// showKeycapDialog<bool>(context: context, builder: (context) => const KeycapDialog(title: Text('Delete note?')))
/// ```
Future<T?> showKeycapDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool? barrierDismissible,
  bool isAlert = false,
}) {
  final theme = KeycapTheme.of(context);
  final dressed = keycapRouteTheme(context);
  return Navigator.of(context, rootNavigator: true).push<T>(
    RawModalDialogRoute<T>(
      motion: RawMotion.spring(
        dampingRatio: KeycapTheme.of(context).motion.panelSpring.dampingRatio,
        stiffness: KeycapTheme.of(context).motion.panelSpring.stiffness,
      ),
      isAlert: isAlert,
      barrierDismissible: barrierDismissible,
      barrierColor: theme.colors.scrim,
      builder: (context, details) => dressed(
        RawAboveKeyboard(
          child: SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(KeycapSpacing.large),
                child: _SetDown(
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

// A panel set down over the keys on the route's spring: down from 8 px
// above, from 102% of its size (it comes toward the eye, then settles),
// opaque within the first third. Under Reduce Motion the route fades it.
class _SetDown extends StatelessWidget {
  const _SetDown({required this.animation, required this.child});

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
          offset: Offset(0, -8 * (1 - t)),
          child: Transform.scale(scale: 1.02 - 0.02 * t, child: child),
        ),
      );
    },
  );
}

/// The corners of a sheet: only the upper ones at the bottom of the screen, and all of them in the middle of a wide
/// window.
BorderRadius keycapSheetRadius(BuildContext context) {
  final corner = Radius.circular(
    KeycapTheme.of(context).radius(RawCorner.medium),
  );
  return RawBottomSheetRoute.isDialogOf(context)
      ? BorderRadius.all(corner)
      : BorderRadius.vertical(top: corner);
}

/// The scroll controller of the sheet round [context], for content of your own that scrolls. A drag down from the top
/// of the content then moves the sheet. Null outside a sheet.
ScrollController? keycapSheetScroll(BuildContext context) =>
    _SheetScroll.of(context);

class _SheetScroll extends InheritedWidget {
  const _SheetScroll({required this.controller, required super.child});

  final ScrollController controller;

  static ScrollController? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_SheetScroll>()?.controller;

  @override
  bool updateShouldNotify(_SheetScroll old) => controller != old.controller;
}

class _AtTheFoot extends StatelessWidget {
  const _AtTheFoot({required this.child, this.onTap});

  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.translucent,
    excludeFromSemantics: true,
    onTap: onTap,
    child: Align(
      alignment: Alignment.bottomCenter,
      heightFactor: 1,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTap: onTap == null ? null : () {},
        child: child,
      ),
    ),
  );
}

/// A sheet with a [title], a close button, a [child] that scrolls and buttons at the bottom, [footer]. Show it with
/// [showKeycapSheet], or show one in a single call with [showKeycapBottomSheet].
///
/// ```dart
/// showKeycapSheet(context: context, builder: (context) => KeycapSheet(title: const Text('Move to folder'), child: folders))
/// ```
class KeycapSheet extends StatelessWidget {
  /// A sheet with [title] and [child].
  const KeycapSheet({
    super.key,
    required this.child,
    this.title,
    this.onClose,
    this.footer = const [],
    this.style,
  });

  /// The content. It scrolls when it is too long.
  final Widget child;

  /// The title, usually a [Text].
  final Widget? title;

  /// Called by the close button; null shows no close button.
  final VoidCallback? onClose;

  /// The buttons at the bottom, side by side.
  final List<Widget> footer;

  /// The style; it overrides [KeycapThemeData.dialogStyle]. Uses only `backgroundColor`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize` and `textStyle`.
  final KeycapStyle? style;

  /// The largest width of a sheet, unless its style sets one.
  static const double maxWidth = 560;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.dialogStyle], const {});
    final media = MediaQuery.of(context);
    final words = RawWidgetsLocalizations.of(context);
    return ConstrainedBox(
      constraints: keycapConstraints(
        layered,
        maxWidth: maxWidth,
        maxHeight: media.size.height * 0.9,
      ),
      child: Semantics(
        explicitChildNodes: true,
        child: KeycapPanel(
          color: layered.backgroundColor,
          radius: keycapSheetRadius(context),
          extendBelow:
              _SheetScroll.of(context) != null &&
                  !RawBottomSheetRoute.isDialogOf(context)
              ? 48
              : 0,
          child: Padding(
            padding: EdgeInsets.only(bottom: media.padding.bottom),
            child: Stack(
              children: [
                RawScrollingBody(
                  controller: _SheetScroll.of(context),
                  minChildHeight: keycapFieldRoom(context),
                  top: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (!RawBottomSheetRoute.isDialogOf(context))
                        const SizedBox(height: KeycapSpacing.regular),
                      Padding(
                        // The close key ends on the content's edge.
                        padding: EdgeInsetsDirectional.fromSTEB(
                          KeycapSpacing.large,
                          RawBottomSheetRoute.isDialogOf(context)
                              ? KeycapSpacing.regular
                              : KeycapSpacing.small,
                          KeycapSpacing.large,
                          0,
                        ),
                        // As high as the close key's finger floor, so the
                        // row never squeezes its target.
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: RawTapTargets.of(context).touch.height,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: title == null
                                    ? const SizedBox()
                                    : Semantics(
                                        header: true,
                                        child: keycapText(
                                          title!,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: theme.textTheme.title
                                              .copyWith(
                                                fontSize: 20,
                                                height: 26 / 20,
                                              )
                                              .merge(layered.textStyle),
                                        ),
                                      ),
                              ),
                              if (onClose != null)
                                KeycapIconButton(
                                  icon: keycapGlyph(context, RawGlyph.close),
                                  semanticLabel: words.closeButtonLabel,
                                  onPressed: onClose,
                                  // A finger's floor even in the sheet's head.
                                  style: RawStyle(
                                    minimumSize: WidgetStatePropertyAll(
                                      RawTapTargets.of(context).touch,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  bottom: footer.isNotEmpty
                      ? Padding(
                          padding: const EdgeInsets.fromLTRB(
                            KeycapSpacing.large,
                            0,
                            KeycapSpacing.large,
                            KeycapSpacing.large,
                          ),
                          // Sharing the foot while they fit, else stacked, the
                          // main key on top.
                          child: KeycapKeyLine(
                            keys: footer,
                            child: RawActionBar(
                              spacing: KeycapSpacing.small,
                              overflowSpacing: KeycapSpacing.small,
                              expanded: true,
                              children: footer,
                            ),
                          ),
                        )
                      : null,
                  child: Padding(
                    padding:
                        layered.padding(Directionality.of(context)) ??
                        const EdgeInsets.fromLTRB(
                          KeycapSpacing.large,
                          KeycapSpacing.regular,
                          KeycapSpacing.large,
                          KeycapSpacing.large,
                        ),
                    child: child,
                  ),
                ),
                // The grip: a short slot cut into the panel, ui_core's
                // handle. Its target, the look's floor, sits over its middle.
                PositionedDirectional(
                  top: 0,
                  start: 0,
                  end: 0,
                  child: Center(
                    child: RawBottomSheetDragHandle(
                      builder: (context, states) => RawTapTargetPadding(
                        alignment: AlignmentDirectional.topCenter,
                        child: SizedBox(
                          width: 48,
                          height: 24,
                          child: Align(
                            alignment: Alignment.topCenter,
                            child: Padding(
                              padding: const EdgeInsets.only(
                                top: KeycapSpacing.small,
                              ),
                              child: SizedBox(
                                width: 36,
                                height: 6,
                                child: KeycapWell(
                                  radius: BorderRadius.circular(3),
                                  backgroundColor: Color.lerp(
                                    c.panel,
                                    c.background,
                                    0.8,
                                  ),
                                  borderColor:
                                      states.contains(WidgetState.focused)
                                      ? keycapFocusLight(c)
                                      : null,
                                  clip: false,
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

/// Shows a sheet at the bottom of the screen, usually a [KeycapSheet], and completes with the value it is closed with.
/// A pull down, a press outside and Escape close it.
///
/// In a window of [dialogFrom] or wider it is in the middle, like a dialog; null keeps it at the bottom.
///
/// ```dart
/// showKeycapSheet(context: context, builder: (context) => KeycapSheet(title: const Text('Move'), child: list))
/// ```
Future<T?> showKeycapSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
  String? semanticLabel,
  double? dialogFrom = 600,
}) {
  final theme = KeycapTheme.of(context);
  final dressed = keycapRouteTheme(context);
  return Navigator.of(context, rootNavigator: true).push<T>(
    RawBottomSheetRoute<T>(
      // Clear of a phone's status bar, and over its navigation bar.
      useSafeArea: true,
      coversNavigationBar: true,
      dialogFrom: dialogFrom,
      motion: RawMotion.spring(
        dampingRatio: KeycapTheme.of(context).motion.sheetSpring.dampingRatio,
        stiffness: KeycapTheme.of(context).motion.sheetSpring.stiffness,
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

/// Shows a [KeycapSheet] with a [title], a close button, the content from [builder] and the buttons in [footer]. The
/// rest is as in [showKeycapSheet].
///
/// ```dart
/// showKeycapBottomSheet(context: context, title: const Text('Move to folder'), builder: (context) => folders)
/// ```
Future<T?> showKeycapBottomSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  Widget? title,
  String? semanticLabel,
  List<Widget> footer = const [],
  bool barrierDismissible = true,
  double? dialogFrom = 600,
}) => showKeycapSheet<T>(
  context: context,
  dialogFrom: dialogFrom,
  barrierDismissible: barrierDismissible,
  semanticLabel: semanticLabel ?? keycapTextOf(title),
  builder: (context) => KeycapSheet(
    title: title,
    footer: footer,
    onClose: () => Navigator.of(context).maybePop(),
    child: Builder(builder: builder),
  ),
);

/// Shows toasts over [child]: short messages at the bottom of the screen. Call [showKeycapToast] to show one. A
/// `KeycapHost` has a toaster already.
///
/// ```dart
/// KeycapToaster(child: app)
/// ```
class KeycapToaster extends StatelessWidget {
  /// Shows toasts over [child].
  const KeycapToaster({super.key, required this.child, this.style});

  /// The app.
  final Widget child;

  /// The style; it overrides [KeycapThemeData.toastStyle].
  ///
  /// Doesn't use `sideColor`, `overlayColor`, `depth` and `shadows`.
  final KeycapStyle? style;

  @override
  Widget build(BuildContext context) => RawToaster(
    motion: RawMotion.spring(
      dampingRatio: KeycapTheme.of(context).motion.panelSpring.dampingRatio,
      stiffness: KeycapTheme.of(context).motion.panelSpring.stiffness,
    ),
    constraints: keycapConstraints(
      RawStyleOf([style, KeycapTheme.of(context).toastStyle], const {}),
      maxWidth: 440,
    ),
    gap: KeycapSpacing.medium,
    toastBuilder: (context, details) => _Toast(details, style),
    child: child,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<KeycapStyle>('style', style, defaultValue: null),
    );
  }
}

class _Toast extends StatelessWidget {
  const _Toast(this.details, this.style);

  final RawToastDetails details;
  final KeycapStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final c = theme.colors;
    final t = details.toast;
    final shown = switch (t.data) {
      final _ToastWords words => words,
      _ => _ToastWords(
        message: Text(t.message),
        title: t.title == null ? null : Text(t.title!),
        action: t.actionLabel == null ? null : Text(t.actionLabel!),
      ),
    };
    final layered = RawStyleOf([style, theme.toastStyle], const {});
    final panel = layered.backgroundColor ?? c.toast;
    // The style's outline on the toast, its focus band and edge in it.
    final outline = keycapStyledOutline(theme, layered);
    final edge = layered.side;
    final ink = layered.foregroundColor ?? c.onToast;
    final words = RawWidgetsLocalizations.of(context);
    // The action in the accent's toast tone ([KeycapColors.toastAction]).
    final action = c.toastAction;
    Widget key({
      required String label,
      required VoidCallback onPressed,
      required Widget child,
    }) => RawButton(
      onPressed: onPressed,
      semanticLabel: label,
      excludeSemantics: true,
      builder: (context, states, _) => RawTapTargetPadding(
        child: KeycapSpringColor(
          color: states.contains(WidgetState.pressed)
              ? ink.withValues(alpha: 0.14)
              : ink.withValues(alpha: 0),
          darken: KeycapTheme.of(context).motion.press,
          lighten: KeycapTheme.of(context).motion.release,
          // The keyboard's focus: the action's floor lit along its front.
          builder: (context, wash, child) => DecoratedBox(
            decoration: KeycapLitFloor(
              color: wash,
              light: ink.withValues(
                alpha: states.contains(WidgetState.focused) ? 0.7 : 0,
              ),
              borderRadius: BorderRadius.circular(
                theme.radius(RawCorner.small),
              ),
            ),
            child: child,
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: KeycapSpacing.small,
              ),
              child: Center(widthFactor: 1, child: child),
            ),
          ),
        ),
      ),
    );
    final opacity = details.animation.drive(
      Animatable<double>.fromCallback((v) => v.clamp(0.0, 1.0)),
    );
    return FadeTransition(
      opacity: opacity,
      child: Semantics(
        liveRegion: true,
        container: true,
        child: KeycapPanel(
          color: panel,
          radius: BorderRadius.circular(theme.radius(RawCorner.medium)),
          shape: outline,
          // The keyboard's focus: the panel's own plastic lit along its
          // front.
          child: DecoratedBox(
            decoration: KeycapLitFloor(
              color: const Color(0x00000000),
              light: keycapFocusLight(c)
                  .withValues(alpha: details.focused ? 1 : 0),
              borderRadius: BorderRadius.circular(
                theme.radius(RawCorner.medium),
              ),
              shape: outline == null && edge == null
                  ? null
                  : (outline ??
                            RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                theme.radius(RawCorner.medium),
                              ),
                            ))
                        .copyWith(side: edge),
            ),
            child: Padding(
              padding:
                  layered.padding(Directionality.of(context)) ??
                  const EdgeInsetsDirectional.fromSTEB(
                    KeycapSpacing.regular,
                    KeycapSpacing.tight,
                    KeycapSpacing.tight,
                    KeycapSpacing.tight,
                  ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Row(
                  children: [
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: KeycapSpacing.small,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (shown.title != null)
                              keycapText(
                                shown.title!,
                                style: theme.textTheme.label.copyWith(
                                  color: ink,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            keycapText(
                              shown.message,
                              style: theme.textTheme.body
                                  .copyWith(
                                    color: ink,
                                    fontSize: 15,
                                    height: 22 / 15,
                                  )
                                  .merge(layered.textStyle),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (shown.action != null && details.runAction != null) ...[
                      const SizedBox(width: KeycapSpacing.small),
                      key(
                        label: t.actionLabel ?? '',
                        onPressed: details.runAction!,
                        child: keycapText(
                          shown.action!,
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
                      child: keycapGlyph(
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
    );
  }
}

/// Shows a toast with [message] at the bottom of the screen, and with a button if you give [actionLabel] and
/// [onAction]. It needs a [KeycapToaster], which a `KeycapHost` has.
///
/// It goes after [duration]: by default after 4 seconds, or 10 with a button. With [persist] it stays until the user
/// closes it.
///
/// [actionSemanticLabel] is the name of the button for a screen reader; null reads its label.
///
/// ```dart
/// showKeycapToast(context, const Text('Note moved to Work'), actionLabel: const Text('Undo'), onAction: undo)
/// ```
RawToastController showKeycapToast(
  BuildContext context,
  Widget message, {
  Widget? title,
  Widget? actionLabel,
  String? semanticLabel,
  String? actionSemanticLabel,
  VoidCallback? onAction,
  Duration? duration,
  bool persist = false,
}) => RawToaster.of(context).show(
  RawToast(
    message: semanticLabel ?? keycapTextOf(message) ?? '',
    title: keycapTextOf(title),
    actionLabel: actionLabel == null
        ? null
        : actionSemanticLabel ?? keycapTextOf(actionLabel) ?? '',
    onAction: onAction,
    duration: persist
        ? null
        : duration ?? Duration(seconds: actionLabel == null ? 4 : 10),
    data: _ToastWords(message: message, title: title, action: actionLabel),
  ),
);

// A toast's own widgets, carried in its [RawToast.data].
class _ToastWords {
  const _ToastWords({required this.message, this.title, this.action});

  final Widget message;
  final Widget? title;
  final Widget? action;
}
