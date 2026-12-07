/// What Keycap lays over the keyboard: a dialog (a panel of keycap plastic
/// set down over the keys, the keyboard dimmed under it), a sheet (a panel
/// sliding up from the keyboard's front edge) and a toast (a dark panel at
/// the foot).
library;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'cap.dart';
import 'parts/spring_value.dart';
import 'theme.dart';

/// A dialog: a panel of keycap plastic laid over the keyboard, with a
/// [title], its [content] and its [actions] at the foot. Below 600 wide the
/// actions share the row; wider they stand at its end. When they do not fit
/// in one row (long words, large text) they stack, each as wide as the
/// panel, the main one on top (ui_core's `RawActionBar`). When it confirms a loss, its last action is
/// `KeycapButton.accent(isDestructiveAction: true)`.
///
/// ```dart
/// showKeycapDialog(context: context, builder: (context) => KeycapDialog(title: const Text('Delete note?'), actions: [KeycapButton(onPressed: keep, child: const Text('Keep')), KeycapButton.accent(isDestructiveAction: true, onPressed: delete, child: const Text('Delete'))]))
/// ```
class KeycapDialog extends StatelessWidget {
  /// A dialog.
  const KeycapDialog({
    super.key,
    this.title,
    this.content,
    this.actions = const [],
    this.style,
  });

  /// The dialog's question or name.
  final Widget? title;

  /// What it says.
  final Widget? content;

  /// Its keys, the main one last.
  final List<Widget> actions;

  /// Overrides, over [KeycapThemeData.dialogStyle]: [RawStyle.backgroundColor] the
  /// panel, [RawStyle.padding] the room inside it.
  ///
  /// Reads only `fill`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`
  /// and `textStyle`.
  final KeycapStyle? style;

  /// The widest a dialog stands.
  static const double maxWidth = 440;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.dialogStyle], const {});
    final narrow = MediaQuery.sizeOf(context).width < 600;
    // In its route (showKeycapDialog) the dialog stands within the screen, so
    // words taller than the room scroll between the title and the keys; shown
    // at rest in a page it takes its words' height.
    final routed = ModalRoute.of(context) is RawModalDialogRoute;
    final body = content == null
        ? null
        : DefaultTextStyle.merge(
            style: theme.textTheme.body.copyWith(color: c.textMuted),
            child: content!,
          );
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
          child: Padding(
            padding:
                layered.padding(Directionality.of(context)) ??
                const EdgeInsets.fromLTRB(
                  KeycapSpacing.large,
                  KeycapSpacing.large,
                  KeycapSpacing.large,
                  KeycapSpacing.regular + 4,
                ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (title != null)
                  Semantics(
                    header: true,
                    namesRoute: true,
                    child: keycapText(
                      title!,
                      style: theme.textTheme.title
                          .copyWith(fontSize: 20, height: 26 / 20)
                          .merge(layered.textStyle),
                    ),
                  ),
                if (body != null) ...[
                  if (title != null)
                    const SizedBox(height: KeycapSpacing.small),
                  if (routed)
                    Flexible(child: SingleChildScrollView(child: body))
                  else
                    body,
                ],
                if (actions.isNotEmpty) ...[
                  const SizedBox(height: KeycapSpacing.large),
                  RawActionBar(
                    spacing: KeycapSpacing.small,
                    overflowSpacing: KeycapSpacing.small,
                    expanded: narrow,
                    children: actions,
                  ),
                ],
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

/// Lays [builder]'s dialog over the keyboard on the app's root navigator:
/// the keyboard dims, the panel settles down onto it, and Escape or a tap
/// on the dim closes it. [barrierDismissible] says whether a tap on the dim
/// closes it; null closes on a tap unless [isAlert], which also marks it an
/// alert for a screen reader.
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
  return Navigator.of(context, rootNavigator: true).push<T>(
    RawModalDialogRoute<T>(
      motion: RawMotion.spring(
        dampingRatio: KeycapTheme.of(context).motion.panelSpring.dampingRatio,
        stiffness: KeycapTheme.of(context).motion.panelSpring.stiffness,
      ),
      isAlert: isAlert,
      barrierDismissible: barrierDismissible,
      barrierColor: theme.colors.scrim,
      builder: (context, details) => KeycapTheme(
        data: theme,
        child: _ClearOfKeyboard(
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

class _ClearOfKeyboard extends StatelessWidget {
  const _ClearOfKeyboard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
    child: MediaQuery.removeViewInsets(
      context: context,
      removeBottom: true,
      child: child,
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

/// A sheet: a panel sliding up from the keyboard's front edge, a grip at
/// its top (pressed, or Down on it, closes the sheet), a [title], a close
/// key, its [child] scrolling, and [footer] keys sharing its foot.
///
/// ```dart
/// showKeycapSheet(context: context, builder: (context) => KeycapSheet(title: const Text('Move to folder'), child: folders))
/// ```
class KeycapSheet extends StatelessWidget {
  /// A sheet.
  const KeycapSheet({
    super.key,
    required this.child,
    this.title,
    this.onClose,
    this.footer = const [],
    this.style,
  });

  /// What the sheet holds.
  final Widget child;

  /// Its name.
  final Widget? title;

  /// Called by its close key; shows one when given.
  final VoidCallback? onClose;

  /// Keys at its foot, sharing the row.
  final List<Widget> footer;

  /// Overrides, over [KeycapThemeData.dialogStyle].
  ///
  /// Reads only `fill`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`
  /// and `textStyle`.
  final KeycapStyle? style;

  /// The widest a sheet stands.
  static const double maxWidth = 560;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.dialogStyle], const {});
    final media = MediaQuery.of(context);
    final words = RawWidgetsLocalizations.of(context);
    final top = Radius.circular(theme.radius(RawCorner.large));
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
          radius: BorderRadius.only(topLeft: top, topRight: top),
          child: Padding(
            padding: EdgeInsets.only(bottom: media.padding.bottom),
            child: Stack(
              children: [
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: KeycapSpacing.regular),
                    Padding(
                      // The close key ends on the content's edge.
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        KeycapSpacing.large,
                        KeycapSpacing.small,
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
                    Flexible(
                      child: SingleChildScrollView(
                        controller: _SheetScroll.of(context),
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
                    if (footer.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          KeycapSpacing.large,
                          0,
                          KeycapSpacing.large,
                          KeycapSpacing.large,
                        ),
                        // Sharing the foot while they fit, else stacked, the
                        // main key on top.
                        child: RawActionBar(
                          spacing: KeycapSpacing.small,
                          overflowSpacing: KeycapSpacing.small,
                          expanded: true,
                          children: footer,
                        ),
                      ),
                  ],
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
                                      ? c.focus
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

/// Slides [builder]'s sheet up from the screen's foot on the app's root
/// navigator: the keyboard dims, a tap on the dim (unless
/// [barrierDismissible] is false), Escape or a drag down closes it.
///
/// ```dart
/// showKeycapSheet(context: context, builder: (context) => KeycapSheet(title: const Text('Move'), child: list))
/// ```
Future<T?> showKeycapSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
  String? semanticLabel,
}) {
  final theme = KeycapTheme.of(context);
  return Navigator.of(context, rootNavigator: true).push<T>(
    RawBottomSheetRoute<T>(
      motion: RawMotion.spring(
        dampingRatio: KeycapTheme.of(context).motion.sheetSpring.dampingRatio,
        stiffness: KeycapTheme.of(context).motion.sheetSpring.stiffness,
      ),
      barrierColor: theme.colors.scrim,
      barrierDismissible: barrierDismissible,
      semanticLabel: semanticLabel,
      builder: (context, details) => KeycapTheme(
        data: theme,
        child: _SheetScroll(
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

/// [showKeycapSheet] with a [KeycapSheet] round [builder]'s content, named
/// [title], with a close key and [footer] keys.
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
}) => showKeycapSheet<T>(
  context: context,
  barrierDismissible: barrierDismissible,
  semanticLabel: semanticLabel ?? keycapTextOf(title),
  builder: (context) => KeycapSheet(
    title: title,
    footer: footer,
    onClose: () => Navigator.of(context).maybePop(),
    child: Builder(builder: builder),
  ),
);

/// Shows [showKeycapToast]'s toasts over [child]: install it once, under
/// [KeycapTheme] (`KeycapHost` does).
///
/// ```dart
/// KeycapToaster(child: app)
/// ```
class KeycapToaster extends StatelessWidget {
  /// A toaster over [child].
  const KeycapToaster({super.key, required this.child, this.style});

  /// The app.
  final Widget child;

  /// Overrides, over [KeycapThemeData.toastStyle]: [RawStyle.backgroundColor] the
  /// panel, [RawStyle.foregroundColor] its words.
  ///
  /// Reads only `fill`, `foreground`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize` and
  /// `textStyle`.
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
          builder: (context, wash, child) => DecoratedBox(
            decoration: BoxDecoration(
              color: wash,
              borderRadius: BorderRadius.circular(
                theme.radius(RawCorner.small),
              ),
              border: Border.all(
                color: states.contains(WidgetState.focused)
                    ? c.focus
                    : c.focus.withValues(alpha: 0),
                width: KeycapMetrics.focusWidth,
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
          child: DecoratedBox(
            decoration: outline == null && edge == null
                ? BoxDecoration(
                    borderRadius: BorderRadius.circular(
                      theme.radius(RawCorner.medium),
                    ),
                    border: Border.all(
                      color: details.focused
                          ? c.focus
                          : c.focus.withValues(alpha: 0),
                      width: KeycapMetrics.focusWidth,
                    ),
                  )
                : ShapeDecoration(
                    shape:
                        (outline ??
                                RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(
                                    theme.radius(RawCorner.medium),
                                  ),
                                ))
                            .copyWith(
                              side: details.focused || edge == null
                                  ? BorderSide(
                                      color: details.focused
                                          ? c.focus
                                          : c.focus.withValues(alpha: 0),
                                      width: KeycapMetrics.focusWidth,
                                    )
                                  : edge,
                            ),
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
                    if (shown.action != null && details.runAction != null)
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

/// Shows a toast at the foot of the screen: [message] (and a [title]),
/// with an [actionLabel] key calling [onAction]. It leaves after
/// [duration]: by default 4 seconds, and 10 with an action key, long enough
/// to read it and reach the key. [persist] keeps it until it is closed. A
/// screen reader hears [semanticLabel], or the [Text]s' words; the action
/// key, [actionSemanticLabel] or its [Text]'s words.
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
