/// Dialogs, tooltips and coach marks.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart' show SchedulerBinding, SchedulerPhase;
import 'package:flutter/services.dart'
    show HardwareKeyboard, KeyDownEvent, KeyEvent, LogicalKeyboardKey;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../component_themes.dart';
import '../elevation.dart';
import '../parts/styled_content.dart';
import '../internal/tokens/behavior.g.dart';
import '../internal/tokens/button_small_tokens.g.dart';
import '../internal/tokens/dialog_tokens.g.dart';
import '../internal/tokens/keys.g.dart';
import '../internal/tokens/plain_tooltip_tokens.g.dart';
import '../internal/tokens/rich_tooltip_tokens.g.dart';
import '../internal/tokens/scrim_tokens.g.dart';
import '../internal/tokens/text_button_tokens.g.dart';
import '../parts/width_probe.dart';
import '../motion.dart';
import '../shape.dart';
import '../states.dart';
import '../theme.dart';
import 'buttons.dart';
import '../parts/style_layers.dart';
import '../parts/child_widgets.dart';
import '../parts/field_room.dart';

// ---------------------------------------------------------------------------
// The popup route.

/// How long [spring] takes to come to rest.
Duration expressiveSettleTime(SpringDescription spring) {
  final simulation = rawSpringSimulation(spring, from: 0, to: 1);
  const step = Duration.microsecondsPerMillisecond;
  const limit = Duration.microsecondsPerSecond * 10;
  var elapsed = 0;
  while (elapsed < limit &&
      !simulation.isDone(elapsed / Duration.microsecondsPerSecond)) {
    elapsed += step;
  }
  return Duration(microseconds: elapsed);
}

/// The route of a menu, a popover or a dialog, which opens and closes with a
/// spring.
class ExpressivePopupRoute<T> extends PopupRoute<T>
    with ExpressiveBackHandleRoute<T> {
  /// A route that shows what [builder] builds.
  ExpressivePopupRoute({
    required this.builder,
    required this.spring,
    this.capturedThemes,
    this.transitionBuilder,
    this._barrierColor,
    this.barrierDismissible = true,
    this.barrierLabel,
    super.settings,
  });

  /// Builds the content.
  final WidgetBuilder builder;

  /// The spring with which it opens and closes.
  final SpringDescription spring;

  /// The themes of the place that opened it.
  final CapturedThemes? capturedThemes;

  /// Builds the transition around the content; null for none.
  final Widget Function(
    BuildContext context,
    Animation<double> animation,
    Widget child,
  )?
  transitionBuilder;

  final Color? _barrierColor;

  @override
  Color? get barrierColor => _barrierColor;

  @override
  final bool barrierDismissible;

  @override
  final String? barrierLabel;

  @override
  Duration get transitionDuration => expressiveSettleTime(spring);

  @override
  TickerFuture didPush() {
    final pushed = super.didPush();
    final controller = this.controller!;
    // With motion off (Reduce Motion) the route's own forward, which takes
    // no time, has already opened it.
    if (controller.isCompleted) return pushed;
    return controller.animateWith(
      rawSpringSimulation(spring, from: controller.value, to: 1),
    );
  }

  @override
  bool didPop(T? result) {
    // False when a local history entry took the pop: the route stays.
    if (!super.didPop(result)) return false;
    final controller = this.controller!;
    // With motion off the route's own reverse, which takes no time, has
    // closed it: a second run would finalize the route twice.
    if (controller.isDismissed) return true;
    controller.animateBackWith(
      rawSpringSimulation(spring, from: controller.value, to: 0),
    );
    return true;
  }

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    final page = Builder(builder: builder);
    return capturedThemes?.wrap(page) ?? page;
  }

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => transitionBuilder?.call(context, animation, child) ?? child;
}

/// Closes the popup around [context] with [result], if there is one.
void _closePopup(BuildContext context, [Object? result]) {
  final route = ModalRoute.of(context);
  if (route is! PopupRoute || !route.isActive) return;
  if (route.isCurrent) {
    Navigator.of(context).pop(result);
  } else {
    Navigator.of(context).removeRoute(route, result);
  }
}

// ---------------------------------------------------------------------------
// The system back over an open overlay.

/// Lets the back button close something that is open on a page, such as a menu,
/// before it leaves the page.
///
/// For a component of your own: call [sync] in every build, [release] when it
/// closes, and [dispose] at the end.
class ExpressiveBackHandle {
  /// Calls [onBack] on the back button, and [onEscape] on Escape.
  ExpressiveBackHandle({
    required this.onBack,
    this.onEscape,
    this.closeWhenCovered = false,
  });

  /// Closes what is open.
  final VoidCallback onBack;

  /// Closes what is open and gives the focus back, on Escape wherever the
  /// focus is: a finger or a mouse that opens a menu leaves it where it was.
  /// Null when Escape doesn't close it.
  final VoidCallback? onEscape;

  /// Whether it also closes when another page or dialog opens over it.
  final bool closeWhenCovered;

  ModalRoute<Object?>? _route;
  LocalHistoryEntry? _entry;

  // While a cover is watched for: the route the overlay is open over, the
  // focus scope round its page, and whether it was the top one when last
  // synced.
  ModalRoute<Object?>? _watched;
  FocusNode? _watchedScope;
  bool _watchedCurrent = true;
  bool _coverScheduled = false;

  // What is open and closes on Escape, the last opened last.
  static final List<ExpressiveBackHandle> _onEscape = <ExpressiveBackHandle>[];

  void _hearEscape(bool on) {
    if (onEscape == null || on == _onEscape.contains(this)) return;
    if (_onEscape.isEmpty) {
      FocusManager.instance.addEarlyKeyEventHandler(_escaped);
    }
    on ? _onEscape.add(this) : _onEscape.remove(this);
    if (_onEscape.isEmpty) {
      FocusManager.instance.removeEarlyKeyEventHandler(_escaped);
    }
  }

  static KeyEventResult _escaped(KeyEvent event) {
    if (event is! KeyDownEvent ||
        event.logicalKey != LogicalKeyboardKey.escape) {
      return KeyEventResult.ignored;
    }
    for (final open in _onEscape.reversed) {
      if (!open._onTop) continue;
      open.onEscape!();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  // Whether no other page or dialog is over it.
  bool get _onTop {
    for (var route = _route; route != null;) {
      if (!route.isCurrent) return false;
      final navigator = route.navigator;
      route = navigator == null ? null : ModalRoute.of(navigator.context);
    }
    return true;
  }

  /// Takes the back button and Escape while [open].
  void sync(BuildContext context, {required bool open}) {
    _hearEscape(open);
    final route = open ? ModalRoute.of(context) : null;
    _watch(route, context);
    if (route == _route) return;
    release();
    _hearEscape(open);
    if (route == null) return;
    late final LocalHistoryEntry entry;
    entry = LocalHistoryEntry(
      onRemove: () => _removed(entry),
      impliesAppBarDismissal: false,
    );
    _route = route;
    _entry = entry;
    route.addLocalHistoryEntry(entry);
    _tell(route);
  }

  /// Gives the back button and Escape free, when it has closed.
  void release() {
    _hearEscape(false);
    final route = _route;
    final entry = _entry;
    _route = null;
    _entry = null;
    if (route == null || entry == null) return;
    entry.remove();
    _tell(route);
  }

  /// Gives the back button free for good.
  void dispose() {
    release();
    _watch(null, null);
  }

  // Watches [route] for a cover while the overlay is open over it: its
  // being the top route (synced on each build; [ModalRoute.of] rebuilds the
  // component when it changes), and the focus.
  void _watch(ModalRoute<Object?>? route, BuildContext? context) {
    if (!closeWhenCovered) return;
    if (!identical(route, _watched)) {
      if (_watched != null) {
        FocusManager.instance.removeListener(_focusMoved);
      }
      _watched = route;
      _watchedScope = route == null || context == null
          ? null
          : _scopeOfRoute(context);
      _watchedCurrent = route?.isCurrent ?? true;
      if (route != null) FocusManager.instance.addListener(_focusMoved);
      return;
    }
    if (route == null) return;
    final current = route.isCurrent;
    final pushedOver = _watchedCurrent && !current;
    _watchedCurrent = current;
    if (pushedOver) _covered();
  }

  // The focus scope a route puts round its page, which holds the anchor and
  // the overlay (an overlay portal's child is focused where its portal is):
  // of the focus nodes round [context], the one its navigator holds.
  static FocusNode? _scopeOfRoute(BuildContext context) {
    final navigator = Navigator.maybeOf(context)?.focusNode;
    final here = Focus.maybeOf(context, scopeOk: true, createDependency: false);
    if (navigator == null || here == null) return null;
    for (final node in [here, ...here.ancestors]) {
      if (identical(node.parent, navigator)) return node;
    }
    return null;
  }

  // Whether the focus is somewhere outside the watched route's page: on a
  // route over it, or on another navigator's. The app sent to the
  // background parks the focus on the root scope, which is no cover.
  bool get _focusLeft {
    final scope = _watchedScope;
    final primary = FocusManager.instance.primaryFocus;
    if (scope == null ||
        primary == null ||
        identical(primary, FocusManager.instance.rootScope)) {
      return false;
    }
    return !identical(primary, scope) && !primary.ancestors.contains(scope);
  }

  void _focusMoved() {
    if (_focusLeft) _covered();
  }

  // Tells [onBack] once the frame that covered the route is built (never
  // mid-build), if the overlay is still open and still covered.
  void _covered() {
    if (_coverScheduled) return;
    _coverScheduled = true;
    SchedulerBinding.instance
      ..addPostFrameCallback((_) {
        _coverScheduled = false;
        final route = _watched;
        if (route == null) return;
        if (route.isCurrent && !_focusLeft) return;
        onBack();
      }, debugLabel: 'ExpressiveBackHandle.covered')
      ..ensureVisualUpdate();
  }

  void _removed(LocalHistoryEntry entry) {
    // [release] removing its own entry.
    if (!identical(entry, _entry)) return;
    _hearEscape(false);
    final route = _route!;
    _route = null;
    _entry = null;
    _tell(route);
    onBack();
  }

  /// Tells the platform whether the app takes the back button now.
  static void _tell(ModalRoute<Object?> route) {
    void tell() {
      final context = route.subtreeContext;
      if (context == null || !context.mounted || !route.isCurrent) return;
      NavigationNotification(
        canHandlePop:
            route.willHandlePopInternally ||
            route.popDisposition == RoutePopDisposition.doNotPop,
      ).dispatch(context);
    }

    final scheduler = SchedulerBinding.instance;
    if (scheduler.schedulerPhase == SchedulerPhase.postFrameCallbacks) {
      tell();
      return;
    }
    scheduler
      ..addPostFrameCallback(
        (_) => tell(),
        debugLabel: 'ExpressiveBackHandle.tell',
      )
      ..ensureVisualUpdate();
  }
}

/// A route on which the back button first closes what is open, and only then
/// asks a `PopScope`.
mixin ExpressiveBackHandleRoute<T> on ModalRoute<T> {
  @override
  RoutePopDisposition get popDisposition =>
      willHandlePopInternally ? RoutePopDisposition.pop : super.popDisposition;
}

// ---------------------------------------------------------------------------
// Dialogs.

/// A button of an [ExpressiveDialog]. It closes the dialog, which returns
/// [value], and then calls [onPressed].
@immutable
class ExpressiveDialogAction {
  /// A button with [label].
  const ExpressiveDialogAction(
    this.label, {
    this.onPressed,
    this.value,
    this.closesDialog = true,
    this.enabled = true,
    this.filled = false,
    this.isDestructiveAction = false,
  });

  /// The label.
  final Widget label;

  /// Whether it is a filled button, for the one action that matters most.
  final bool filled;

  /// Called when pressed, after the dialog has closed.
  final VoidCallback? onPressed;

  /// What the dialog returns.
  final Object? value;

  /// Whether it closes the dialog.
  final bool closesDialog;

  /// Whether the action destroys something, such as deleting. It then has the
  /// colour of errors.
  final bool isDestructiveAction;

  /// Whether it can be pressed. Without [onPressed] and with [closesDialog]
  /// false it can't.
  final bool enabled;

  /// Whether a press does something.
  bool get inUse => enabled && (closesDialog || onPressed != null);
}

/// A dialog with a [title], a [text] or [content], and [actions].
///
/// Open it with [showExpressiveDialog]. Long content scrolls, and buttons that
/// don't fit beside each other are below each other.
class ExpressiveDialog extends StatelessWidget {
  /// A dialog with [title], [text] or [content], and [actions].
  const ExpressiveDialog({
    this.title,
    this.style,
    this.text,
    this.content,
    this.icon,
    this.actions = const <ExpressiveDialogAction>[],
    super.key,
  }) : assert(text == null || content == null, 'text or content, not both');

  /// Its style, over [ExpressiveThemeData.dialogTheme].
  final ExpressiveComponentThemeData? style;

  /// The title.
  final Widget? title;

  /// The text below the title.
  final Widget? text;

  /// Other content in place of [text].
  final Widget? content;

  /// An icon above the title.
  final Widget? icon;

  /// The buttons, with the one that confirms last.
  final List<ExpressiveDialogAction> actions;

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    final c = t.colors;
    final body = text != null ? expressiveTextChild(text!) : content;
    final theme = t.dialogTheme.layeredUnder(style);
    Color on(ExpressiveColorRole role) => ExpressiveComponentThemeData.resolve(
      theme.foregroundColor,
      const <WidgetState>{},
      c.role(role),
    );
    return ConstrainedBox(
      constraints: const BoxConstraints(
        minWidth: ExpressiveAlertDialogBehavior.minWidth,
        maxWidth: ExpressiveAlertDialogBehavior.maxWidth,
      ),
      // Raised by showExpressiveDialog, the route's node is the dialog (its
      // role, and the title names it); laid out in place, the dialog scopes
      // its own words.
      child: Semantics(
        scopesRoute: ModalRoute.of(context) is RawModalDialogRoute
            ? null
            : true,
        explicitChildNodes: true,
        child: ExpressiveSurface(
          style: style,
          componentStyle: t.dialogTheme,
          padding: const EdgeInsets.all(ExpressiveAlertDialogBehavior.padding),
          shape: t.shapes.of(ExpressiveDialogTokens.containerShape),
          color: ExpressiveComponentThemeData.resolve(
            theme.backgroundColor,
            const <WidgetState>{},
            c.role(ExpressiveDialogTokens.containerColor),
          ),
          child: IntrinsicWidth(
            child: RawScrollingBody(
              minChildHeight: expressiveFieldRoom(context),
              top: icon == null && title == null
                  ? null
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        if (icon != null)
                          Padding(
                            padding: const EdgeInsets.only(
                              bottom: ExpressiveAlertDialogBehavior
                                  .iconPaddingBottom,
                            ),
                            child: Center(
                              child: expressivePlainIconChild(
                                icon!,
                                size:
                                    theme.iconSize?.resolve(const {}) ??
                                    ExpressiveDialogTokens.iconSize,
                                color: c.role(ExpressiveDialogTokens.iconColor),
                              ),
                            ),
                          ),
                        if (title != null)
                          Padding(
                            padding: const EdgeInsets.only(
                              bottom: ExpressiveAlertDialogBehavior
                                  .titlePaddingBottom,
                            ),
                            child: Semantics(
                              header: true,
                              namesRoute: true,
                              child: expressiveTextChild(
                                title!,
                                textAlign: icon == null
                                    ? TextAlign.start
                                    : TextAlign.center,
                                style: t.type
                                    .of(ExpressiveDialogTokens.headlineFont)
                                    .merge(theme.textStyle?.resolve(const {}))
                                    .copyWith(
                                      color: on(
                                        ExpressiveDialogTokens.headlineColor,
                                      ),
                                    ),
                              ),
                            ),
                          ),
                      ],
                    ),
              bottom: actions.isEmpty
                  ? null
                  : Padding(
                      padding: EdgeInsets.only(
                        top: body == null
                            ? 0
                            : ExpressiveAlertDialogBehavior.textPaddingBottom,
                      ),
                      child: Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: _DialogActions(actions: actions),
                      ),
                    ),
              child: DefaultTextStyle.merge(
                style: t.type
                    .of(ExpressiveDialogTokens.supportingTextFont)
                    .merge(theme.textStyle?.resolve(const {}))
                    .copyWith(
                      color: on(ExpressiveDialogTokens.supportingTextColor),
                    ),
                child: body ?? const SizedBox.shrink(),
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
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(DiagnosticsProperty<Widget>('title', title, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('text', text, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('icon', icon, defaultValue: null))
      ..add(
        IterableProperty<ExpressiveDialogAction>(
          'actions',
          actions,
          defaultValue: const <ExpressiveDialogAction>[],
        ),
      );
  }
}

/// The buttons, beside or below each other.
class _DialogActions extends StatelessWidget {
  const _DialogActions({required this.actions});

  final List<ExpressiveDialogAction> actions;

  @override
  Widget build(BuildContext context) {
    // What the minimum touch target already adds around each 40dp action
    // comes off the stacked spacing (`buttonPaddingFromMICS`).
    final touch = math.max(
      0.0,
      ExpressiveMinimumInteractiveSize.minimumSizeAt(context).height -
          ExpressiveButtonSmallTokens.containerHeight,
    );
    final runSpacing = clampDouble(
      ExpressiveAlertDialogBehavior.actionRunSpacing - touch,
      0,
      ExpressiveAlertDialogBehavior.actionRunSpacing,
    );
    return RawActionBar(
      spacing: ExpressiveAlertDialogBehavior.actionSpacing,
      overflowSpacing: runSpacing,
      children: <Widget>[
        for (final action in actions) _action(context, action),
      ],
    );
  }

  Widget _action(BuildContext context, ExpressiveDialogAction action) {
    final VoidCallback? press = action.inUse
        ? () {
            if (action.closesDialog) _closePopup(context, action.value);
            action.onPressed?.call();
          }
        : null;
    // A filled confirm: the small (40dp) filled button, the height of the
    // text actions beside it.
    final c = context.expressiveTheme.colors;
    return action.filled
        ? ExpressiveFilledButton(
            onPressed: press,
            style: action.isDestructiveAction
                ? ExpressiveFilledButton.styleFrom(
                    backgroundColor: c.error,
                    foregroundColor: c.onError,
                  )
                : null,
            child: action.label,
          )
        : _TextAction(
            label: action.label,
            onPressed: press,
            destructive: action.isDestructiveAction,
          );
  }
}

// Compose's `TextButton` as dialogs and rich tooltips hold it: a 40dp
// label in `primary` on no container, 12dp either side (Compose's
// `TextButtonContentPadding`, not the shapes button's 16), at least 58dp
// wide, on the full corner, inside the touch target. An app's own
// text button is [ExpressiveTextButton].
class _TextAction extends StatelessWidget {
  const _TextAction({
    required this.label,
    this.onPressed,
    this.destructive = false,
  });

  /// The label.
  final Widget label;

  /// Whether it has the colour of errors.
  final bool destructive;

  /// Called when pressed; null disables it.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    final c = t.colors;
    final enabled = onPressed != null;
    final content = enabled
        ? (destructive
              ? c.error
              : c.role(ExpressiveTextButtonTokens.labelColor))
        : c
              .role(ExpressiveTextButtonTokens.disabledLabelColor)
              .withValues(
                alpha: ExpressiveTextButtonTokens.disabledLabelOpacity,
              );
    return ExpressivePressable(
      componentStyle: t.buttonTheme.layeredUnder(t.textButtonTheme),
      shapes: ExpressivePressShapes.all(
        t.shapes.of(ExpressiveButtonSmallTokens.containerShapeRound),
      ),
      motion: ExpressiveButtonBehavior.pressMotion,
      color: content.withValues(alpha: 0),
      contentColor: content,
      onPressed: onPressed,
      // Stacked, the action bar gives every action the column's width: the
      // words stand at its end, where they stand in a row (as Compose's
      // AlertDialog stacks its text buttons, at the end of each line).
      child: ExpressiveFillProbedWidth(
        child: Align(
          alignment: AlignmentDirectional.centerEnd,
          widthFactor: 1,
          heightFactor: 1,
          child: ExpressiveStyledContent(
            minimumSize: const Size(
              ExpressiveAlertDialogBehavior.actionMinWidth,
              ExpressiveButtonSmallTokens.containerHeight,
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: ExpressiveAlertDialogBehavior.actionHorizontalPadding,
              // The small button's top and bottom: at large text a text
              // action stands as tall as a filled confirm beside it.
              vertical: ExpressiveButtonBehavior.smallVerticalPadding,
            ),
            textStyle: t.type.of(ExpressiveDialogTokens.actionLabelTextFont),
            // Compose's TextButton text wraps: a label wider than the
            // dialog (large text) breaks between its words rather than
            // losing its end.
            child: expressiveTextChild(label, textAlign: TextAlign.center),
          ),
        ),
      ),
    );
  }
}

/// Shows the dialog that [builder] builds, and returns what it closes with.
///
/// Escape and the back button close it, and so does a press outside unless
/// [barrierDismissible] is false.
Future<T?> showExpressiveDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
  bool useRootNavigator = true,
}) {
  final navigator = Navigator.of(context, rootNavigator: useRootNavigator);
  final colors = context.expressiveTheme.colors;
  // Compose's dialog rides the platform window's fade; the default effects
  // spring is Expressive's rendition of it (Compose names no motion key for
  // a dialog). The route runs the token through ui_core's motion policy, as
  // ExpressiveMotion.spring does: the same spring, and the same short fade
  // under Reduce Motion.
  final spring = ExpressiveMotion.of(context)
      .tokenOf(ExpressiveMotionKey.defaultEffects);
  final themes = InheritedTheme.capture(from: context, to: navigator.context);
  return navigator.push<T>(
    _ExpressiveDialogRoute<T>(
      motion: spring,
      barrierColor: colors
          .role(ExpressiveScrimTokens.containerColor)
          .withValues(alpha: ExpressiveScrimTokens.containerOpacity),
      barrierDismissible: barrierDismissible,
      barrierLabel: RawWidgetsLocalizations.of(context)
          .modalBarrierDismissLabel,
      // The fade over the whole safe area, as 0.2 had it: the dialog is drawn
      // in the same layer, so its pixels are 0.2's.
      builder: (context, details) => themes.wrap(
        FadeTransition(
          opacity: _Unit(details.animation),
          child: SafeArea(
            child: Padding(
              padding:
                  MediaQuery.viewInsetsOf(context) +
                  const EdgeInsets.all(ExpressiveAlertDialogBehavior.padding),
              child: Center(child: Builder(builder: builder)),
            ),
          ),
        ),
      ),
    ),
  );
}

/// The route of a dialog.
class _ExpressiveDialogRoute<T> extends RawModalDialogRoute<T>
    with ExpressiveBackHandleRoute<T> {
  _ExpressiveDialogRoute({
    required super.builder,
    required super.motion,
    required super.barrierColor,
    required super.barrierDismissible,
    super.barrierLabel,
  });
}

/// The values of [parent], kept between 0 and 1.
class _Unit extends Animation<double> with AnimationWithParentMixin<double> {
  _Unit(this.parent);

  @override
  final Animation<double> parent;

  @override
  double get value => clampDouble(parent.value, 0, 1);
}

// ---------------------------------------------------------------------------
// Tooltips.

/// Where a tooltip opens. When there is no room, it opens on the other side.
enum ExpressiveTooltipPosition {
  /// Above.
  above,

  /// Below.
  below,
}

/// The arrow of a tooltip that points at its control.
@immutable
class ExpressiveTooltipCaret {
  /// An arrow [x] from the left edge.
  const ExpressiveTooltipCaret({required this.below, required this.x})
    : fromStart = false;

  /// An arrow [start] from the start edge.
  const ExpressiveTooltipCaret.start({
    required this.below,
    required double start,
  }) : x = start,
       fromStart = true;

  /// Whether the tooltip is below its control, so that the arrow is at its top.
  final bool below;

  /// The distance from the edge.
  final double x;

  /// Whether [x] counts from the start edge and not from the left one.
  final bool fromStart;

  @override
  bool operator ==(Object other) =>
      other is ExpressiveTooltipCaret &&
      other.below == below &&
      other.x == x &&
      other.fromStart == fromStart;

  @override
  int get hashCode => Object.hash(below, x, fromStart);
}

/// The surface of a plain tooltip, for a place on a page.
///
/// To show it at a control use an [ExpressiveTooltip].
class ExpressivePlainTooltip extends StatelessWidget {
  /// A tooltip with [message].
  const ExpressivePlainTooltip(
    this.message, {
    this.caret,
    this.style,
    super.key,
  });

  /// The text.
  final Widget message;

  /// The arrow; null for none.
  final ExpressiveTooltipCaret? caret;

  /// Its style, over [ExpressiveThemeData.tooltipTheme].
  final ExpressiveComponentThemeData? style;

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    final scoped = t.tooltipTheme.layeredUnder(style);
    return ConstrainedBox(
      constraints: const BoxConstraints(
        minWidth: ExpressiveTooltipBehavior.minWidth,
        maxWidth: ExpressiveTooltipBehavior.plainMaxWidth,
        minHeight: ExpressiveTooltipBehavior.minHeight,
      ),
      child: ExpressiveSurface(
        style: style,
        componentStyle: t.tooltipTheme,
        shapeDecorator: (shape) => _withCaret(shape, caret),
        shape: _withCaret(
          t.shapes.of(ExpressivePlainTooltipTokens.containerShape),
          caret,
        ),
        color: t.colors.role(ExpressivePlainTooltipTokens.containerColor),
        clipBehavior: Clip.none,
        padding: const EdgeInsets.symmetric(
          horizontal: ExpressiveTooltipBehavior.plainHorizontalPadding,
        ),
        // Above and below the text as Compose pads it, not moved by
        // density: a denser surface would lose it while the least height
        // stays, and the text would ride the top edge.
        child: Padding(
          padding: const EdgeInsets.symmetric(
            vertical: ExpressiveTooltipBehavior.plainVerticalPadding,
          ),
          child: expressiveTextChild(
            message,
            style: t.type
                .of(ExpressivePlainTooltipTokens.supportingTextFont)
                .merge(scoped.textStyle?.resolve(const {}))
                .copyWith(
                  color:
                      scoped.foregroundColor?.resolve(const {}) ??
                      t.colors.role(
                        ExpressivePlainTooltipTokens.supportingTextColor,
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
      ..add(DiagnosticsProperty<Widget>('message', message))
      ..add(
        DiagnosticsProperty<ExpressiveTooltipCaret?>(
          'caret',
          caret,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

/// The surface of a tooltip with a title, a text and a button, for a place on a
/// page.
///
/// To show it at a control use [ExpressiveTooltip.rich]. Give it an
/// [actionLabel] with [onAction], or an [action], but not both.
class ExpressiveRichTooltip extends StatelessWidget {
  /// A tooltip with [text].
  const ExpressiveRichTooltip({
    required this.text,
    this.title,
    this.style,
    this.actionLabel,
    this.onAction,
    this.action,
    this.caret,
    super.key,
  }) : assert(
         action == null || (actionLabel == null && onAction == null),
         'A rich tooltip takes its action as a widget (action) or as a text '
         'button (actionLabel, onAction), not both.',
       );

  /// Its style, over [ExpressiveThemeData.tooltipTheme].
  final ExpressiveComponentThemeData? style;

  /// The text.
  final Widget text;

  /// The title.
  final Widget? title;

  /// The label of the button; null for none.
  final Widget? actionLabel;

  /// Called when the button is pressed.
  final VoidCallback? onAction;

  /// A widget in place of the button.
  final Widget? action;

  /// The arrow; null for none.
  final ExpressiveTooltipCaret? caret;

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    final c = t.colors;
    final scoped = t.tooltipTheme.layeredUnder(style);
    Color on(ExpressiveColorRole role) =>
        scoped.foregroundColor?.resolve(const {}) ?? c.role(role);
    final hasTitle = title != null;
    final slot = action;
    final hasAction = slot != null || actionLabel != null;
    final textStyle = t.type
        .of(ExpressiveRichTooltipTokens.supportingTextFont)
        .merge(scoped.textStyle?.resolve(const {}))
        .copyWith(color: on(ExpressiveRichTooltipTokens.supportingTextColor));
    // `Modifier.textVerticalPadding`: from the baseline under a subhead or
    // over an action, else the plain tooltip's padding.
    final Widget body = hasTitle || hasAction
        ? Padding(
            padding: const EdgeInsets.only(
              bottom: ExpressiveTooltipBehavior.textBottomPadding,
            ),
            child: _FromBaseline(
              ExpressiveTooltipBehavior.textBaseline,
              child: expressiveTextChild(text, style: textStyle),
            ),
          )
        : Padding(
            padding: const EdgeInsets.symmetric(
              vertical: ExpressiveTooltipBehavior.plainVerticalPadding,
            ),
            child: expressiveTextChild(text, style: textStyle),
          );
    return ConstrainedBox(
      constraints: const BoxConstraints(
        minWidth: ExpressiveTooltipBehavior.minWidth,
        maxWidth: ExpressiveTooltipBehavior.richMaxWidth,
        minHeight: ExpressiveTooltipBehavior.minHeight,
      ),
      child: ExpressiveSurface(
        style: style,
        componentStyle: t.tooltipTheme,
        shapeDecorator: (shape) => _withCaret(shape, caret),
        shape: _withCaret(
          t.shapes.of(ExpressiveRichTooltipTokens.containerShape),
          caret,
        ),
        color: c.role(ExpressiveRichTooltipTokens.containerColor),
        shadowElevation: ExpressiveRichTooltipTokens.containerElevation,
        clipBehavior: Clip.none,
        padding: const EdgeInsets.symmetric(
          horizontal: ExpressiveTooltipBehavior.richHorizontalPadding,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            if (hasTitle)
              _FromBaseline(
                ExpressiveTooltipBehavior.titleBaseline,
                child: expressiveTextChild(
                  title!,
                  style: t.type
                      .of(ExpressiveRichTooltipTokens.subheadFont)
                      .merge(scoped.textStyle?.resolve(const {}))
                      .copyWith(
                        color: on(ExpressiveRichTooltipTokens.subheadColor),
                      ),
                ),
              ),
            body,
            if (hasAction)
              Padding(
                padding: const EdgeInsets.only(
                  bottom: ExpressiveTooltipBehavior.actionBottomPadding,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: ExpressiveTooltipBehavior.actionMinHeight,
                  ),
                  child: slot == null
                      ? _TextAction(label: actionLabel!, onPressed: onAction)
                      : _ActionSlot(child: slot),
                ),
              ),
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
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(DiagnosticsProperty<Widget>('text', text))
      ..add(DiagnosticsProperty<Widget>('title', title, defaultValue: null))
      ..add(
        DiagnosticsProperty<Widget>(
          'actionLabel',
          actionLabel,
          defaultValue: null,
        ),
      )
      ..add(ObjectFlagProperty<VoidCallback?>.has('onAction', onAction))
      ..add(
        DiagnosticsProperty<ExpressiveTooltipCaret?>(
          'caret',
          caret,
          defaultValue: null,
        ),
      );
  }
}

/// Gives [ExpressiveRichTooltip.action] the text style and the colour of a
/// button.
class _ActionSlot extends StatelessWidget {
  const _ActionSlot({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    final color = t.colors.role(
      ExpressiveRichTooltipTokens.actionLabelTextColor,
    );
    return Align(
      alignment: AlignmentDirectional.topStart,
      widthFactor: 1,
      heightFactor: 1,
      child: IconTheme.merge(
        data: IconThemeData(color: color),
        child: DefaultTextStyle(
          style: t.type
              .of(ExpressiveRichTooltipTokens.actionLabelTextFont)
              .copyWith(color: color),
          child: child,
        ),
      ),
    );
  }
}

/// Places [child] so that its first line of text is [baseline] below the top.
class _FromBaseline extends SingleChildRenderObjectWidget {
  const _FromBaseline(this.baseline, {required Widget super.child});

  final double baseline;

  @override
  _RenderFromBaseline createRenderObject(BuildContext context) =>
      _RenderFromBaseline(baseline, MediaQuery.devicePixelRatioOf(context));

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderFromBaseline renderObject,
  ) {
    renderObject
      ..baseline = baseline
      ..pixelRatio = MediaQuery.devicePixelRatioOf(context);
  }
}

class _RenderFromBaseline extends RenderShiftedBox {
  _RenderFromBaseline(this._baseline, this._pixelRatio) : super(null);

  double _baseline;
  set baseline(double value) {
    if (value == _baseline) return;
    _baseline = value;
    markNeedsLayout();
  }

  double _pixelRatio;
  set pixelRatio(double value) {
    if (value == _pixelRatio) return;
    _pixelRatio = value;
    markNeedsLayout();
  }

  @override
  void performLayout() {
    final child = this.child!;
    child.layout(constraints.loosen(), parentUsesSize: true);
    final r = _pixelRatio;
    final childBaseline =
        child.getDistanceToBaseline(TextBaseline.alphabetic) ??
        child.size.height;
    final top = math.max(
      ((_baseline * r).round() - (childBaseline * r).round()) / r,
      0.0,
    );
    final height = (child.size.height * r - 1e-6).ceil() / r;
    (child.parentData! as BoxParentData).offset = Offset(0, top);
    size = constraints.constrain(Size(child.size.width, top + height));
  }

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) {
    final child = this.child!;
    final d = child.getDistanceToActualBaseline(baseline);
    return d == null
        ? null
        : d + (child.parentData! as BoxParentData).offset.dy;
  }
}

ShapeBorder _withCaret(OutlinedBorder shape, ExpressiveTooltipCaret? caret) =>
    caret == null ? shape : _CaretBorder(shape, caret);

/// The shape of a tooltip with its arrow.
class _CaretBorder extends ShapeBorder {
  const _CaretBorder(this.shape, this.caret);

  final OutlinedBorder shape;
  final ExpressiveTooltipCaret caret;

  @override
  EdgeInsetsGeometry get dimensions => shape.dimensions;

  @override
  ShapeBorder scale(double t) =>
      _CaretBorder(shape.scale(t) as OutlinedBorder, caret);

  Path _caret(Rect rect, TextDirection? textDirection) {
    const half = ExpressiveTooltipBehavior.caretWidth / 2;
    final radii = switch (shape) {
      final ExpressiveCornerBorder corners => corners.radiiOn(rect),
      _ => BorderRadius.zero,
    };
    final inset = caret.below
        ? math.max(radii.topLeft.x, radii.topRight.x)
        : math.max(radii.bottomLeft.x, radii.bottomRight.x);
    final low = rect.left + inset + half;
    final high = rect.right - inset - half;
    final along = caret.fromStart && textDirection == TextDirection.rtl
        ? rect.right - caret.x
        : rect.left + caret.x;
    final x = low > high ? rect.center.dx : clampDouble(along, low, high);
    final edge = caret.below ? rect.top : rect.bottom;
    final tip = caret.below
        ? edge - ExpressiveTooltipBehavior.caretHeight
        : edge + ExpressiveTooltipBehavior.caretHeight;
    return Path()
      ..moveTo(x - half, edge)
      ..lineTo(x, tip)
      ..lineTo(x + half, edge)
      ..close();
  }

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) => Path.combine(
    PathOperation.union,
    shape.getOuterPath(rect, textDirection: textDirection),
    _caret(rect, textDirection),
  );

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      getOuterPath(rect, textDirection: textDirection);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {}

  @override
  bool operator ==(Object other) =>
      other is _CaretBorder && other.shape == shape && other.caret == caret;

  @override
  int get hashCode => Object.hash(shape, caret);
}

/// Shows and hides an [ExpressiveTooltip]. Dispose it yourself.
class ExpressiveTooltipController extends ChangeNotifier {
  bool _visible = false;

  /// Whether the tooltip is shown.
  bool get isVisible => _visible;

  /// Shows the tooltip.
  void show() {
    if (_visible) return;
    _visible = true;
    notifyListeners();
  }

  /// Hides the tooltip.
  void dismiss() {
    if (!_visible) return;
    _visible = false;
    notifyListeners();
  }
}

/// A short text about a control, shown when the pointer is on it, on a long
/// press or when it gets the keyboard's focus.
///
/// Don't put anything important in it: not everybody gets to see it.
class ExpressiveTooltip extends StatefulWidget {
  /// A tooltip with one text.
  const ExpressiveTooltip.plain({
    required Widget this.message,
    required this.child,
    this.style,
    this.position = ExpressiveTooltipPosition.above,
    this.persistent = false,
    this.controller,
    super.key,
  }) : title = null,
       text = null,
       actionLabel = null,
       onAction = null,
       caret = false;

  /// A tooltip with a text, an optional [title] and an optional button. With a
  /// button it stays until a press outside.
  const ExpressiveTooltip.rich({
    required Widget this.text,
    required this.child,
    this.style,
    this.title,
    this.actionLabel,
    this.onAction,
    this.position = ExpressiveTooltipPosition.above,
    bool? persistent,
    this.caret = false,
    this.controller,
    super.key,
  }) : message = null,
       persistent = persistent ?? actionLabel != null;

  /// Its style, over [ExpressiveThemeData.tooltipTheme].
  final ExpressiveComponentThemeData? style;

  /// The text of a plain tooltip.
  final Widget? message;

  /// The title of a rich tooltip.
  final Widget? title;

  /// The text of a rich tooltip.
  final Widget? text;

  /// The label of the button in a rich tooltip.
  final Widget? actionLabel;

  /// Called when the button is pressed. The tooltip closes first.
  final VoidCallback? onAction;

  /// Where it opens.
  final ExpressiveTooltipPosition position;

  /// Whether it stays until a press outside, and doesn't go away by itself.
  final bool persistent;

  /// Whether it has an arrow that points at [child].
  final bool caret;

  /// Shows and hides the tooltip.
  final ExpressiveTooltipController? controller;

  /// The control.
  final Widget child;

  @override
  State<ExpressiveTooltip> createState() => _ExpressiveTooltipState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(DiagnosticsProperty<Widget>('message', message, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('title', title, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('text', text, defaultValue: null))
      ..add(
        DiagnosticsProperty<Widget>(
          'actionLabel',
          actionLabel,
          defaultValue: null,
        ),
      )
      ..add(ObjectFlagProperty<VoidCallback?>.has('onAction', onAction))
      ..add(
        EnumProperty<ExpressiveTooltipPosition>(
          'position',
          position,
          defaultValue: ExpressiveTooltipPosition.above,
        ),
      )
      ..add(FlagProperty('persistent', value: persistent, ifTrue: 'persistent'))
      ..add(FlagProperty('caret', value: caret, ifTrue: 'caret'))
      ..add(
        DiagnosticsProperty<ExpressiveTooltipController?>(
          'controller',
          controller,
          defaultValue: null,
        ),
      );
  }
}

class _ExpressiveTooltipState extends State<ExpressiveTooltip> {
  late final _TooltipPresenter _presenter = _TooltipPresenter(
    anchor: context,
    bubble: _bubble,
    position: () => widget.position,
    caret: () => widget.caret,
    persistent: () => widget.persistent,
    onDismissed: () => widget.controller?.dismiss(),
  );

  ExpressiveTooltipController? _listened;
  bool _keyboardFocus = false;
  bool _focused = false;
  bool _hovered = false;

  // Whether the pointer has gone from the control onto the tooltip, which
  // stays while it is there: to read it, or to magnify it.
  bool _overTip = false;

  // The one whose control the pointer is on, and the one whose tooltip it is
  // on: a control under a tooltip shows its own in that one's place.
  static _ExpressiveTooltipState? _atControl, _atTip;

  // Runs while the pointer may be on its way between the two.
  Timer? _leaving;

  static const Duration _crossing = Duration(milliseconds: 100);

  void _leave() {
    _leaving?.cancel();
    _leaving = Timer(_crossing, () {
      if (_hovered || _overTip || _keyboardFocus || widget.persistent) return;
      _presenter.hide();
    });
  }

  // Escape takes it away, wherever the focus is, before anything it lies over
  // hears the key.
  KeyEventResult _escape(KeyEvent event) {
    if (event is! KeyDownEvent ||
        event.logicalKey != LogicalKeyboardKey.escape ||
        !_pageInUse) {
      return KeyEventResult.ignored;
    }
    _presenter.hide();
    widget.controller?.dismiss();
    return KeyEventResult.handled;
  }

  void _shownChanged() {
    if (_presenter._shown.value) {
      FocusManager.instance.addEarlyKeyEventHandler(_escape);
    } else {
      _overTip = false;
      FocusManager.instance.removeEarlyKeyEventHandler(_escape);
    }
  }

  // Whether the anchor shows its focus, as ui_core's own parts decide it:
  // after a key, not after a pointer's press. The keyboard's focus opens the
  // tooltip. Made with the tooltip, not at the anchor's first focus: it hears
  // which input came last from then on, the key that brings the focus too.
  late final RawFocusShown _focusShown;

  void _focusChanged(bool focused) {
    _focused = focused;
    _focusShown.onFocusChange(focused);
  }

  void _focusShownChanged(bool shown) {
    _keyboardFocus = shown;
    if (shown) {
      _presenter.show(timeout: false);
    } else if (!_focused && !_hovered && _listened?.isVisible != true) {
      _presenter.hide();
    }
  }

  @override
  void initState() {
    super.initState();
    _focusShown = RawFocusShown(_focusShownChanged);
    _presenter._shown.addListener(_shownChanged);
    _listen();
  }

  // Whether the page it is on is the one in front.
  bool _pageInUse = true;

  // It goes as a menu or a dialog opens over its page: a screen reader's press
  // on the control brings no pointer down that would do it.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final inUse = ModalRoute.isCurrentOf(context) ?? true;
    final covered = _pageInUse && !inUse;
    _pageInUse = inUse;
    if (!covered || widget.persistent) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_pageInUse) _presenter.hide();
    }, debugLabel: 'ExpressiveTooltip.covered');
  }

  @override
  void didUpdateWidget(ExpressiveTooltip oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) _listen();
    _presenter.markNeedsBuild();
  }

  void _listen() {
    _listened?.removeListener(_follow);
    _listened = widget.controller?..addListener(_follow);
  }

  void _follow() {
    if (widget.controller?.isVisible ?? false) {
      _presenter.show(timeout: false);
    } else {
      _presenter.hide();
    }
  }

  @override
  void dispose() {
    _listened?.removeListener(_follow);
    _focusShown.dispose();
    _leaving?.cancel();
    if (_atControl == this) _atControl = null;
    if (_atTip == this) _atTip = null;
    if (_presenter._shown.value) {
      FocusManager.instance.removeEarlyKeyEventHandler(_escape);
    }
    _presenter.dispose();
    super.dispose();
  }

  Widget _bubble(BuildContext context, ExpressiveTooltipCaret? caret) =>
      MouseRegion(
        // A click on a plain one goes to what is under it.
        opaque: widget.message == null,
        onEnter: (_) {
          if (_atControl != null && _atControl != this) {
            return _presenter.hide();
          }
          // One that fades away does not come back.
          _overTip = _presenter._shown.value;
          _atTip = this;
        },
        onExit: (_) {
          _overTip = false;
          if (_atTip == this) _atTip = null;
          _leave();
        },
        child: IgnorePointer(
          ignoring: widget.message != null,
          child: _tip(caret),
        ),
      );

  Widget _tip(ExpressiveTooltipCaret? caret) {
    final message = widget.message;
    if (message != null) {
      // The control says a message that is text.
      return ExcludeSemantics(
        excluding: expressiveChildText(message) != null,
        child: ExpressivePlainTooltip(
          message,
          caret: caret,
          style: widget.style,
        ),
      );
    }
    return ExpressiveRichTooltip(
      style: widget.style,
      title: widget.title,
      text: widget.text!,
      actionLabel: widget.actionLabel,
      onAction: widget.actionLabel == null
          ? null
          : () {
              _presenter.hide();
              widget.controller?.dismiss();
              widget.onAction?.call();
            },
      caret: caret,
    );
  }

  void _showByUser() => _presenter.show(timeout: !widget.persistent);

  // Merged, the tip is on the tipped control's own node (a button's, a
  // link's), as Compose's TooltipBox sets it on its anchor: a screen reader
  // hears the control's name with its tip, not the tip on a node above it.
  @override
  Widget build(BuildContext context) => RawTooltipSemantics(
    child: Semantics(
      tooltip: expressiveChildText(widget.message ?? widget.text),
      onLongPress: _showByUser,
      child: Focus(
        canRequestFocus: false,
        skipTraversal: true,
        onFocusChange: _focusChanged,
        child: MouseRegion(
          onEnter: (_) {
            _hovered = true;
            _atControl = this;
            if (_atTip != this) _atTip?._presenter.hide();
            _presenter.show(timeout: false);
          },
          onExit: (_) {
            _hovered = false;
            if (_atControl == this) _atControl = null;
            _leave();
          },
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            excludeFromSemantics: true,
            onLongPress: _showByUser,
            child: widget.child,
          ),
        ),
      ),
    ),
  );
}

/// A tooltip that explains one feature and stays while [visible].
///
/// Its button, a press outside, Escape and the back button close it. Set
/// [visible] to false in [onDismissed]. For several steps use an
/// `ExpressiveTour`.
class ExpressiveCoachMark extends StatefulWidget {
  /// An explanation of [child], shown while [visible].
  const ExpressiveCoachMark({
    required this.visible,
    required this.text,
    required this.child,
    this.title,
    this.style,
    this.actionLabel,
    this.onAction,
    this.action,
    this.onDismissed,
    this.position = ExpressiveTooltipPosition.below,
    super.key,
  }) : assert(
         action == null || (actionLabel == null && onAction == null),
         'A coach mark takes its action as a widget (action) or as a text '
         'button (actionLabel, onAction), not both.',
       );

  /// Its style, over [ExpressiveThemeData.tooltipTheme].
  final ExpressiveComponentThemeData? style;

  /// Whether it is shown.
  final bool visible;

  /// The title.
  final Widget? title;

  /// The text.
  final Widget text;

  /// The label of the button, such as "Got it".
  final Widget? actionLabel;

  /// Called when the button is pressed. It closes first.
  final VoidCallback? onAction;

  /// A widget in place of the button. Set [visible] to false when it is
  /// pressed.
  final Widget? action;

  /// Called when the user closes it.
  final VoidCallback? onDismissed;

  /// Where it opens.
  final ExpressiveTooltipPosition position;

  /// What it explains.
  final Widget child;

  @override
  State<ExpressiveCoachMark> createState() => _ExpressiveCoachMarkState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(DiagnosticsProperty<bool>('visible', visible))
      ..add(DiagnosticsProperty<Widget>('title', title, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('text', text))
      ..add(
        DiagnosticsProperty<Widget>(
          'actionLabel',
          actionLabel,
          defaultValue: null,
        ),
      )
      ..add(ObjectFlagProperty<VoidCallback?>.has('onAction', onAction))
      ..add(ObjectFlagProperty<VoidCallback?>.has('onDismissed', onDismissed))
      ..add(
        EnumProperty<ExpressiveTooltipPosition>(
          'position',
          position,
          defaultValue: ExpressiveTooltipPosition.below,
        ),
      );
  }
}

class _ExpressiveCoachMarkState extends State<ExpressiveCoachMark> {
  late final ExpressiveBackHandle _back = ExpressiveBackHandle(
    onBack: _dismiss,
    onEscape: _dismiss,
  );
  final FocusScopeNode _bubbleFocus = FocusScopeNode(
    debugLabel: 'ExpressiveCoachMark bubble',
  );
  late final _TooltipPresenter _presenter = _TooltipPresenter(
    anchor: context,
    bubble: (context, caret) => ExpressiveRichTooltip(
      title: widget.title,
      style: widget.style,
      text: widget.text,
      actionLabel: widget.actionLabel,
      onAction: widget.actionLabel == null
          ? null
          : () {
              _close();
              widget.onDismissed?.call();
              widget.onAction?.call();
            },
      action: widget.action,
      caret: caret,
    ),
    position: () => widget.position,
    caret: () => true,
    persistent: () => true,
    onDismissed: () {
      _down();
      widget.onDismissed?.call();
    },
    rootOverlay: false,
    focus: _bubbleFocus,
    onEscape: _dismiss,
  );

  /// Whether it is shown.
  bool _up = false;

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(ExpressiveCoachMark oldWidget) {
    super.didUpdateWidget(oldWidget);
    _presenter.markNeedsBuild();
    if (oldWidget.visible != widget.visible) _sync();
  }

  void _sync() {
    // After the frame that lays the anchor out.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (widget.visible) {
        if (_presenter.show(timeout: false)) _setUp(true);
      } else {
        _close();
      }
    });
  }

  /// Hides it, and gives the back button free.
  void _close() {
    _presenter.hide();
    _down();
  }

  /// Closes it on Escape or the back button.
  void _dismiss() {
    if (!_up) return;
    _close();
    widget.onDismissed?.call();
  }

  /// Gives the back button free when it closes.
  void _down() {
    _back.release();
    _setUp(false);
  }

  void _setUp(bool up) {
    if (_up == up || !mounted) return;
    setState(() => _up = up);
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (!_up || event is! KeyDownEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.escape) {
      _dismiss();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.tab &&
        !HardwareKeyboard.instance.isShiftPressed &&
        _presenter.focusInto()) {
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  void dispose() {
    _back.dispose();
    _presenter.dispose();
    _bubbleFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _back.sync(context, open: _up);
    // Hears Escape and Tab from the anchor's controls; adds no node, takes
    // no focus and draws nothing.
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      onKeyEvent: _onKey,
      child: widget.child,
    );
  }
}

/// Shows and hides a tooltip beside [anchor].
class _TooltipPresenter {
  _TooltipPresenter({
    required this.anchor,
    required this.bubble,
    required this.position,
    required this.caret,
    required this.persistent,
    required this.onDismissed,
    this.rootOverlay = true,
    this.focus,
    this.onEscape,
  });

  final BuildContext anchor;
  final Widget Function(BuildContext context, ExpressiveTooltipCaret? caret)
  bubble;
  final ExpressiveTooltipPosition Function() position;
  final bool Function() caret;
  final bool Function() persistent;
  final VoidCallback onDismissed;

  /// Whether it is over the whole app, and not only over the nearest overlay.
  final bool rootOverlay;

  /// The focus in it; null for a tooltip without controls.
  final FocusScopeNode? focus;

  /// Called on Escape in it.
  final VoidCallback? onEscape;

  OverlayEntry? _entry;
  final ValueNotifier<bool> _shown = ValueNotifier<bool>(false);
  Timer? _timer;

  /// What had the focus before.
  FocusNode? _returnTo;

  /// Shows it. Returns false when there is no overlay.
  bool show({required bool timeout}) {
    _timer?.cancel();
    _timer = timeout
        ? Timer(
            const Duration(
              milliseconds: ExpressiveTooltipBehavior.showDuration,
            ),
            hide,
          )
        : null;
    if (_entry == null) {
      final overlay = Overlay.maybeOf(anchor, rootOverlay: rootOverlay);
      if (overlay == null) return false;
      final themes = InheritedTheme.capture(from: anchor, to: overlay.context);
      final direction = Directionality.of(anchor);
      final motion = ExpressiveMotion.of(anchor);
      _entry = OverlayEntry(
        builder: (context) => themes.wrap(
          _TooltipLayer(
            textDirection: direction,
            anchor: () => _anchorRect(overlay),
            motion: motion,
            shown: _shown,
            position: position(),
            caret: caret(),
            onOutside: persistent() ? _outside : null,
            onGone: _remove,
            focus: focus,
            onEscape: onEscape,
            bubble: bubble,
          ),
        ),
      );
      overlay.insert(_entry!);
    }
    _shown.value = true;
    return true;
  }

  Rect _anchorRect(OverlayState overlay) {
    final box = anchor.findRenderObject() as RenderBox?;
    final ground = overlay.context.findRenderObject() as RenderBox?;
    if (box == null || !box.attached || ground == null) return Rect.zero;
    return MatrixUtils.transformRect(
      box.getTransformTo(ground),
      Offset.zero & box.size,
    );
  }

  /// Moves the focus to its first control. Returns false when there is none.
  bool focusInto() {
    final scope = focus;
    final context = scope?.context;
    if (scope == null || context == null || !_shown.value) return false;
    final first = FocusTraversalGroup.of(context)
        .findFirstFocus(scope, ignoreCurrentFocus: true);
    if (first == null || identical(first, scope)) return false;
    _returnTo = FocusManager.instance.primaryFocus;
    first.requestFocus();
    return true;
  }

  /// Gives the focus back.
  void _returnFocus() {
    final scope = focus;
    final to = _returnTo;
    _returnTo = null;
    if (scope == null || !scope.hasFocus) return;
    if (to != null && to.context != null && to.canRequestFocus) {
      to.requestFocus();
    } else {
      scope.unfocus(disposition: UnfocusDisposition.previouslyFocusedChild);
    }
  }

  void _outside() {
    hide();
    onDismissed();
  }

  void hide() {
    _timer?.cancel();
    _timer = null;
    _shown.value = false;
    _returnFocus();
  }

  /// Builds it again after this frame.
  void markNeedsBuild() {
    if (_entry == null) return;
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _entry?.markNeedsBuild(),
    );
  }

  void _remove() {
    if (_shown.value) return;
    _entry
      ?..remove()
      ..dispose();
    _entry = null;
  }

  void dispose() {
    _timer?.cancel();
    _entry
      ?..remove()
      ..dispose();
    _entry = null;
    _shown.dispose();
  }
}

/// The tooltip in its place, with its animation.
class _TooltipLayer extends StatefulWidget {
  const _TooltipLayer({
    required this.textDirection,
    required this.anchor,
    required this.motion,
    required this.shown,
    required this.position,
    required this.caret,
    required this.onOutside,
    required this.onGone,
    required this.bubble,
    this.focus,
    this.onEscape,
  });

  /// The reading direction.
  final TextDirection textDirection;

  final Rect Function() anchor;

  /// The motion.
  final ExpressiveMotion motion;

  final ValueListenable<bool> shown;
  final ExpressiveTooltipPosition position;
  final bool caret;
  final VoidCallback? onOutside;
  final VoidCallback onGone;
  final Widget Function(BuildContext context, ExpressiveTooltipCaret? caret)
  bubble;

  /// The focus in it; null for a tooltip without controls.
  final FocusScopeNode? focus;
  final VoidCallback? onEscape;

  @override
  State<_TooltipLayer> createState() => _TooltipLayerState();
}

class _TooltipLayerState extends State<_TooltipLayer>
    with TickerProviderStateMixin {
  late final AnimationController _scale = AnimationController.unbounded(
    vsync: this,
    value: ExpressiveTooltipBehavior.closedScale,
  );
  late final AnimationController _alpha = AnimationController(vsync: this);
  final _TooltipGeometry _geometry = _TooltipGeometry();

  @override
  void initState() {
    super.initState();
    widget.shown.addListener(_turn);
    _alpha.addStatusListener((status) {
      if (status == AnimationStatus.dismissed && !widget.shown.value) {
        widget.onGone();
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _turn();
    });
  }

  void _turn() {
    final motion = widget.motion;
    final shown = widget.shown.value;
    _scale.springTo(
      shown ? 1 : ExpressiveTooltipBehavior.closedScale,
      motion.spring(ExpressiveTooltipBehavior.scaleMotion),
    );
    final effects = motion.spring(ExpressiveTooltipBehavior.alphaMotion);
    if (shown) {
      _alpha.animateWith(
        rawSpringSimulation(effects, from: _alpha.value, to: 1),
      );
    } else {
      _alpha.animateBackWith(
        rawSpringSimulation(effects, from: _alpha.value, to: 0),
      );
    }
  }

  @override
  void dispose() {
    widget.shown.removeListener(_turn);
    _scale.dispose();
    _alpha.dispose();
    _geometry.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Widget bubble = ListenableBuilder(
      listenable: _geometry,
      builder: (context, _) => widget.bubble(
        context,
        widget.caret && _geometry.anchorX != null
            ? ExpressiveTooltipCaret(
                below: _geometry.below,
                x: _geometry.anchorX!,
              )
            : null,
      ),
    );
    if (widget.onOutside != null) {
      bubble = TapRegion(
        onTapOutside: (_) => widget.onOutside!(),
        child: bubble,
      );
    }
    final focus = widget.focus;
    if (focus != null) {
      bubble = FocusScope(
        node: focus,
        // No node of its own: the bubble's live node holds its words.
        includeSemantics: false,
        onKeyEvent: (node, event) {
          final escape = widget.onEscape;
          if (escape == null ||
              event is! KeyDownEvent ||
              event.logicalKey != LogicalKeyboardKey.escape) {
            return KeyEventResult.ignored;
          }
          escape();
          return KeyEventResult.handled;
        },
        child: bubble,
      );
    }
    return CustomSingleChildLayout(
      delegate: _TooltipPlacement(
        // Read as the layer builds: a layout may not read another box's size.
        anchor: widget.anchor(),
        position: widget.position,
        spacing: widget.caret
            ? ExpressiveTooltipBehavior.anchorSpacing +
                  ExpressiveTooltipBehavior.caretHeight
            : ExpressiveTooltipBehavior.anchorSpacing,
        geometry: _geometry,
      ),
      child: FadeTransition(
        opacity: _alpha,
        child: ScaleTransition(
          scale: _scale,
          child: Directionality(
            textDirection: widget.textDirection,
            child: Semantics(liveRegion: true, child: bubble),
          ),
        ),
      ),
    );
  }
}

/// Where the tooltip is, for its arrow.
class _TooltipGeometry extends ChangeNotifier {
  bool below = false;
  double? anchorX;
  bool _disposed = false;

  void place({required bool below, required double anchorX}) {
    if (below == this.below && anchorX == this.anchorX) return;
    this.below = below;
    this.anchorX = anchorX;
    // Layout is no place to rebuild: the caret follows at the frame's end.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_disposed) notifyListeners();
    });
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

/// Places a tooltip above or below its control.
class _TooltipPlacement extends SingleChildLayoutDelegate {
  _TooltipPlacement({
    required this.anchor,
    required this.position,
    required this.spacing,
    required this.geometry,
  });

  final Rect anchor;
  final ExpressiveTooltipPosition position;
  final double spacing;
  final _TooltipGeometry geometry;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      constraints.loosen();

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final a = anchor;
    final x = clampDouble(
      a.left + (a.width - childSize.width) / 2,
      0,
      math.max(0, size.width - childSize.width),
    );
    final above = a.top - childSize.height - spacing;
    final below = a.bottom + spacing;
    final preferred = position == ExpressiveTooltipPosition.above
        ? (above < 0 ? below : above)
        : (below + childSize.height > size.height ? above : below);
    final y = clampDouble(
      preferred,
      0,
      math.max(0, size.height - childSize.height),
    );
    geometry.place(below: y >= a.center.dy, anchorX: a.center.dx - x);
    return Offset(x, y);
  }

  @override
  bool shouldRelayout(_TooltipPlacement oldDelegate) =>
      oldDelegate.anchor != anchor ||
      oldDelegate.position != position ||
      oldDelegate.spacing != spacing;
}
