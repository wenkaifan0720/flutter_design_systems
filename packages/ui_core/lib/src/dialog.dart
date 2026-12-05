/// A dialog, headless: a modal route that opens and closes on a spring,
/// traps focus and gives it back to whatever held it, closes on Escape and
/// Android's back, and tells a screen reader it is a dialog or an alert (or,
/// as a [RawModalRoute], states no role and lets its page name it); and
/// an alert's layout, its text scrolling under actions that stay put and
/// stack when they don't fit side by side, the safe action focused first.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'action_bar.dart';
import 'adaptive_shell.dart' show RawWindowSizeClass;
import 'barrier.dart';
import 'internal/barrier_clip.dart';
import 'internal/painted_barrier.dart';
import 'internal/route_requests.dart';
import 'internal/route_spring.dart';
import 'localizations.dart';
import 'motion.dart'
    show RawMotion, RawMotionMode, RawMotionPolicy, RawMotionScope;
import 'open_request.dart';
import 'pressable.dart';

/// Builds a dialog route's page: the design system's dialog, which [details]
/// lets it move as the route opens and closes.
///
/// {@category Overlays & routes}
typedef RawDialogBuilder = Widget Function(
  BuildContext context,
  RawDialogDetails details,
);

/// Builds a [RawModalRoute]'s page: what the design system paints over the
/// barrier, which [details] lets it move as the route opens and closes.
///
/// {@category Overlays & routes}
typedef RawModalBuilder = Widget Function(
  BuildContext context,
  RawModalDetails details,
);

/// What a [RawModalRoute]'s builder paints from.
///
/// {@category Overlays & routes}
@immutable
class RawModalDetails {
  /// The route's details; the route makes them.
  const RawModalDetails({required this.animation, required this.close});

  /// The page's presence on the route's spring: 0 gone, 1 open, for the
  /// design system's own scale, slide or fade. An underdamped token passes 1
  /// before it rests: clamp it before an `Opacity`, which asserts outside 0
  /// to 1, and let it overshoot only in a scale or a move. Under Reduce
  /// Motion it stays at 1 and the route fades the whole page itself.
  final Animation<double> animation;

  /// Closes the route through `Navigator.maybePop`, so a `PopScope` in it
  /// may refuse, and its `onOpenChangeRequested` hears
  /// [RawOpenChangeReason.close]: for a close button.
  final VoidCallback close;
}

/// What a [RawModalDialogRoute]'s builder paints from: a [RawModalDetails]
/// that says whether the dialog is an alert.
///
/// {@category Overlays & routes}
@immutable
class RawDialogDetails extends RawModalDetails {
  /// The route's details; the route makes them.
  const RawDialogDetails({
    required super.animation,
    required this.isAlert,
    required super.close,
  });

  /// Whether the route is an alert ([RawModalDialogRoute.isAlert]).
  final bool isAlert;
}

/// A modal route whose page states no role: a sheet, a lightbox, a page laid
/// over the page, where a screen reader hears the page's own text and no
/// dialog. Push it with `Navigator.push`; its page is `builder`'s, over a
/// barrier.
///
/// It is the route [RawModalDialogRoute] builds on, without the dialog. It
/// opens on [motion], a spring by default, and closes on the same one, or
/// on its own [closeMotion], from wherever it is when it turns; under
/// reduced motion ([RawMotionScope.of] not [RawMotionMode.full]) it fades
/// instead. As it opens it takes focus and keeps Tab
/// inside it, on the web too, where a route lets Tab leave the page by
/// default; as it closes, focus goes back to the node that held it when it
/// was pushed.
///
/// Escape (unless [closeOnEscape] is false), Android's back, a barrier tap
/// (when [barrierDismissible]) and [RawModalDetails.close] all close it
/// through `Navigator.maybePop`, so a `PopScope` in it may refuse any of
/// them, and [onOpenChangeRequested] is asked with what asked.
///
/// To a screen reader it is a route: a scope that keeps the page under it out
/// of reach while it is open, with no role, named as its page names it (a
/// `Semantics` with `namesRoute` round its title). Flutter's
/// `RawDialogRoute` states no role either: a dialog says so from the widget
/// on its page, as [RawModalDialogRoute] does from this route.
///
/// A recipe laid over the page from the bottom, pushed with
/// `Navigator.of(context).push(route)`:
///
/// ```dart
/// RawModalRoute<void>(
///   builder: (context, details) => Align(
///     alignment: Alignment.bottomCenter,
///     child: Semantics(
///       namesRoute: true,
///       header: true,
///       child: const Text('Lemon tart'),
///     ),
///   ),
/// )
/// ```
///
/// {@category Overlays & routes}
class RawModalRoute<T> extends PopupRoute<T> with RawRouteCloseRequests<T> {
  /// A modal route whose page [builder] paints.
  RawModalRoute({
    required RawModalBuilder builder,
    this.motion,
    this.closeMotion,
    @Deprecated(
      'Use motion: RawMotion.spring(dampingRatio: ..., stiffness: ...). This was deprecated in ui_core 3.1.0.',
    )
    this.dampingRatio = 1,
    @Deprecated(
      'Use motion: RawMotion.spring(dampingRatio: ..., stiffness: ...). This was deprecated in ui_core 3.1.0.',
    )
    this.stiffness = 1400,
    @Deprecated(
      'Use closeMotion: RawMotion.spring(dampingRatio: ..., stiffness: ...). This was deprecated in ui_core 3.1.0.',
    )
    this.closeDampingRatio,
    @Deprecated(
      'Use closeMotion: RawMotion.spring(dampingRatio: ..., stiffness: ...). This was deprecated in ui_core 3.1.0.',
    )
    this.closeStiffness,
    Color barrierColor = const Color(0x66000000),
    this.barrierBuilder,
    String? barrierLabel,
    bool barrierDismissible = true,
    this.anchorPoint,
    this.closeOnEscape = true,
    this.onOpenChangeRequested,
    super.settings,
  }) : assert(dampingRatio > 0 && stiffness > 0),
       assert((closeDampingRatio ?? 1) > 0 && (closeStiffness ?? 1) > 0),
       _page = builder,
       _scrim = barrierColor,
       _givenBarrierLabel = barrierLabel,
       _dismissOnBarrier = barrierDismissible,
       _spring = RouteSpring(
         motion: motion,
         closeMotion: closeMotion,
         dampingRatio: dampingRatio,
         stiffness: stiffness,
         closeDampingRatio: closeDampingRatio,
         closeStiffness: closeStiffness,
       );

  /// How it opens, settles and closes: a spring ([RawMotion.spring]); a timed
  /// token or [RawMotion.none] runs as [RawMotionPolicy.springOf] gives it.
  /// Under Reduce Motion it fades on the effects spring instead. Null:
  /// `RawMotion.spring(dampingRatio: 1, stiffness: 1400)`, or the deprecated
  /// [dampingRatio] and [stiffness] when given.
  final RawMotion? motion;

  /// How it closes, for a design system whose page falls away on a motion
  /// of its own; null: [motion], or the deprecated [closeDampingRatio] and
  /// [closeStiffness] when given.
  final RawMotion? closeMotion;

  /// The open spring's damping ratio (ζ), and the close spring's unless
  /// [closeDampingRatio] is given. Defaults to 1.
  /// Deprecated: [motion] holds it.
  @Deprecated(
    'Use motion: RawMotion.spring(dampingRatio: ..., stiffness: ...). This was deprecated in ui_core 3.1.0.',
  )
  final double dampingRatio;

  /// The open spring's stiffness (k), and the close spring's unless
  /// [closeStiffness] is given. Defaults to 1400.
  /// Deprecated: [motion] holds it.
  @Deprecated(
    'Use motion: RawMotion.spring(dampingRatio: ..., stiffness: ...). This was deprecated in ui_core 3.1.0.',
  )
  final double stiffness;

  /// The close spring's damping ratio (ζ); null: [dampingRatio]. A design
  /// system whose page falls away on a spring of its own sets it with
  /// [closeStiffness].
  /// Deprecated: [closeMotion] holds it.
  @Deprecated(
    'Use closeMotion: RawMotion.spring(dampingRatio: ..., stiffness: ...). This was deprecated in ui_core 3.1.0.',
  )
  final double? closeDampingRatio;

  /// The close spring's stiffness (k); null: [stiffness].
  /// Deprecated: [closeMotion] holds it.
  @Deprecated(
    'Use closeMotion: RawMotion.spring(dampingRatio: ..., stiffness: ...). This was deprecated in ui_core 3.1.0.',
  )
  final double? closeStiffness;

  /// Paints the barrier in place of the barrier colour (a design system's
  /// own screen); null: the colour.
  final RawBarrierBuilder? barrierBuilder;

  /// Which half of a folding screen it opens on: the half nearest this
  /// point (`DisplayFeatureSubScreen`); null: the reading start's.
  final Offset? anchorPoint;

  /// Whether Escape closes it. Defaults to true. False leaves Escape to the
  /// page (a form that asks first, an editor whose Escape is its own);
  /// Android's back, a barrier tap and [RawModalDetails.close] still close
  /// it.
  ///
  /// ```dart
  /// RawModalRoute<void>(
  ///   closeOnEscape: false,
  ///   builder: (context, details) => const Text('Unsaved changes'),
  /// )
  /// ```
  final bool closeOnEscape;

  /// Asked before a person closes it, with what asked: Escape
  /// ([RawOpenChangeReason.escape]), a barrier tap
  /// ([RawOpenChangeReason.outsidePress]), Android's back or a
  /// `Navigator.maybePop` from elsewhere ([RawOpenChangeReason.back]) and
  /// [RawModalDetails.close] ([RawOpenChangeReason.close]). False refuses:
  /// it stays open. Null, the default: nothing is asked.
  ///
  /// A `PopScope` in it that refuses answers first, and nothing is asked;
  /// one that lets it pop hears the refused pop (`didPop` false) before the
  /// pop, as with any route that asks before it pops. `Navigator.pop` is
  /// not asked.
  final RawOpenChangeRequestCallback? onOpenChangeRequested;

  @override
  RawOpenChangeRequestCallback? get closeRequest => onOpenChangeRequested;

  final RawModalBuilder _page;
  final Color _scrim;
  final String? _givenBarrierLabel;
  final bool _dismissOnBarrier;
  final RouteSpring _spring;
  final RouteFocusReturn _focus = RouteFocusReturn();

  /// What a screen reader calls the barrier; null:
  /// [RawWidgetsLocalizations.modalBarrierDismissLabel].
  @override
  String? get barrierLabel {
    final context = navigator?.context;
    return _givenBarrierLabel ??
        (context == null
            ? null
            : RawWidgetsLocalizations.of(context).modalBarrierDismissLabel);
  }

  /// The barrier's colour; null while [barrierBuilder] paints it.
  @override
  Color? get barrierColor => barrierBuilder == null ? _scrim : null;

  /// Whether a barrier tap closes it. Defaults to true.
  @override
  bool get barrierDismissible => _dismissOnBarrier;

  /// Focus stays inside it: Tab from its last stop goes to its first.
  @override
  TraversalEdgeBehavior get traversalEdgeBehavior =>
      TraversalEdgeBehavior.closedLoop;

  /// Nominal: the spring decides how long it takes ([createSimulation]).
  @override
  Duration get transitionDuration => const Duration(milliseconds: 300);

  @override
  Widget buildModalBarrier() {
    // Asking first, the barrier says what asked; else Flutter's own.
    final barrier = asksBeforeClose
        ? clippedModalBarrier(
            this,
            null,
            onDismiss: () => requestClose(RawOpenChangeReason.outsidePress),
          )
        : super.buildModalBarrier();
    final paint = barrierBuilder;
    return paint == null ? barrier : paintedBarrier(paint, animation!, barrier);
  }

  @override
  void install() {
    _focus.capture();
    super.install();
    _spring.attach(controller!);
  }

  /// The spring from where the page is to open or gone.
  @override
  Simulation createSimulation({required bool forward}) =>
      _spring.simulation(navigator!.context, to: forward ? 1 : 0);

  @override
  bool didPop(T? result) {
    final popped = super.didPop(result);
    _focus.giveBack();
    return popped;
  }

  // The route's node round its page: a scope with no role, named as the
  // page names it. A dialog states its role here.
  Widget _scope(Widget page) =>
      Semantics(scopesRoute: true, explicitChildNodes: true, child: page);

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    final reduced = _spring.reduced;
    final page = _scope(
      Builder(
        builder: (context) => _page(
          context,
          RawModalDetails(
            animation: reduced ? kAlwaysCompleteAnimation : _spring.presence,
            close: () => requestClose(RawOpenChangeReason.close),
          ),
        ),
      ),
    );
    return DisplayFeatureSubScreen(
      anchorPoint: anchorPoint,
      child: closeOnEscape
          ? escapeCloses(
              context,
              page,
              onEscape: () => requestClose(RawOpenChangeReason.escape),
            )
          : escapeKept(context, page),
    );
  }

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => _spring.reduced
      ? FadeTransition(opacity: animation, child: child)
      : child;
}

/// A modal dialog or alert. Push it with `Navigator.push`; its page is
/// [builder]'s, over a barrier. It is a [RawModalRoute] that says dialog.
///
/// It opens on [motion], a spring by default, and closes on the same one,
/// or on its own [closeMotion], from wherever it is when it turns; under
/// reduced motion ([RawMotionScope.of] not [RawMotionMode.full]) it fades
/// instead. As it opens it takes focus and keeps Tab
/// inside it; as it closes, focus goes back to the node that held it when
/// it was pushed (the button that opened it, when the keyboard pressed it).
///
/// Escape (unless [closeOnEscape] is false), Android's back, a barrier tap
/// (when [barrierDismissible]) and [RawDialogDetails.close] all close it
/// through `Navigator.maybePop`, so a `PopScope` in it may refuse any of
/// them, and [onOpenChangeRequested] is asked with what asked. Escape closes
/// an alert too, though its barrier does not.
///
/// A screen reader hears a dialog (an alert when [isAlert]) named by
/// [semanticLabel]; with none, a [RawAlertDialog] inside names it by its
/// title, or by the label for a dialog or an alert.
///
/// An alert that asks whether to delete, pushed with
/// `Navigator.of(context).push(route)`; the push's future answers true:
///
/// ```dart
/// RawModalDialogRoute<bool>(
///   isAlert: true,
///   builder: (context, details) => RawAlertDialog(
///     title: 'Delete the draft?',
///     content: const Text('It cannot be brought back.'),
///     actions: [
///       RawDialogAction(
///         label: 'Cancel',
///         onPressed: () => Navigator.of(context).pop(false),
///       ),
///       RawDialogAction(
///         label: 'Delete',
///         isDestructiveAction: true,
///         onPressed: () => Navigator.of(context).pop(true),
///       ),
///     ],
///     actionBuilder: (context, action, details) => Text(action.label),
///   ),
/// )
/// ```
///
/// {@category Recipes}
/// {@category Overlays & routes}
class RawModalDialogRoute<T> extends RawModalRoute<T> {
  /// A dialog whose page [builder] paints. A barrier tap closes a dialog,
  /// and an alert only when [barrierDismissible] is true.
  RawModalDialogRoute({
    required this.builder,
    this.isAlert = false,
    this.semanticLabel,
    super.motion,
    super.closeMotion,
    @Deprecated(
      'Use motion: RawMotion.spring(dampingRatio: ..., stiffness: ...). This was deprecated in ui_core 3.1.0.',
    )
    super.dampingRatio = 1,
    @Deprecated(
      'Use motion: RawMotion.spring(dampingRatio: ..., stiffness: ...). This was deprecated in ui_core 3.1.0.',
    )
    super.stiffness = 1400,
    @Deprecated(
      'Use closeMotion: RawMotion.spring(dampingRatio: ..., stiffness: ...). This was deprecated in ui_core 3.1.0.',
    )
    super.closeDampingRatio,
    @Deprecated(
      'Use closeMotion: RawMotion.spring(dampingRatio: ..., stiffness: ...). This was deprecated in ui_core 3.1.0.',
    )
    super.closeStiffness,
    super.barrierColor = const Color(0x66000000),
    super.barrierBuilder,
    super.barrierLabel,
    bool? barrierDismissible,
    super.anchorPoint,
    super.closeOnEscape,
    super.onOpenChangeRequested,
    super.settings,
  }) : super(
         builder: (context, details) => builder(
           context,
           RawDialogDetails(
             animation: details.animation,
             isAlert: isAlert,
             close: details.close,
           ),
         ),
         barrierDismissible: barrierDismissible ?? !isAlert,
       );

  /// Paints the dialog's page, which fills the screen: a [RawAlertDialog]
  /// places itself in it.
  final RawDialogBuilder builder;

  /// Whether it is an alert, which asks for an answer: a screen reader hears
  /// an alert (`SemanticsRole.alertDialog`; the web's `alertdialog`) and a
  /// barrier tap does not close it unless [barrierDismissible] says so.
  /// Defaults to false: a dialog.
  final bool isAlert;

  /// What a screen reader calls the dialog, usually its title; null: a
  /// [RawAlertDialog]'s title names it, else
  /// [RawWidgetsLocalizations.dialogLabel] or
  /// [RawWidgetsLocalizations.alertDialogLabel].
  final String? semanticLabel;

  // The route's node, which says dialog (or alert) and the dialog's name.
  @override
  Widget _scope(Widget page) {
    final labelled = semanticLabel != null;
    return Semantics(
      role: isAlert ? SemanticsRole.alertDialog : SemanticsRole.dialog,
      scopesRoute: true,
      explicitChildNodes: true,
      namesRoute: labelled ? true : null,
      label: semanticLabel,
      child: _DialogScope(isAlert: isAlert, labelled: labelled, child: page),
    );
  }
}

// What a RawAlertDialog reads of the route round it.
class _DialogScope extends InheritedWidget {
  const _DialogScope({
    required this.isAlert,
    required this.labelled,
    required super.child,
  });

  final bool isAlert;
  final bool labelled;

  static _DialogScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_DialogScope>();

  @override
  bool updateShouldNotify(_DialogScope oldWidget) =>
      isAlert != oldWidget.isAlert || labelled != oldWidget.labelled;
}

/// An action at the foot of a [RawAlertDialog].
///
/// {@category Overlays & routes}
@immutable
class RawDialogAction {
  /// An action [label]led, that [onPressed] runs.
  const RawDialogAction({
    required this.label,
    required this.onPressed,
    this.labelWidget,
    this.isDefaultAction = false,
    this.isDestructiveAction = false,
    this.data,
  });

  /// Its text, and what a screen reader calls it.
  final String label;

  /// What the action paints in place of [label] (an icon beside the text);
  /// null: [label]. [label] stays its name.
  final Widget? labelWidget;

  /// Runs it (usually `Navigator.pop` with an answer); null disables it.
  final VoidCallback? onPressed;

  /// Whether it is the one the dialog is for (Save, Send), which the design
  /// system draws first in rank. With no destructive action, it takes focus
  /// as the dialog opens. Defaults to false.
  final bool isDefaultAction;

  /// Whether it destroys or removes something (Delete, Discard), which the
  /// design system draws as a warning. While a dialog has one, focus opens
  /// on the first action that is not. Defaults to false.
  final bool isDestructiveAction;

  /// Anything else the action builder needs to paint it (an icon, a variant).
  final Object? data;

  /// Whether it takes presses.
  bool get enabled => onPressed != null;
}

/// What a [RawDialogActionBuilder] paints a [RawDialogAction] from.
///
/// {@category Overlays & routes}
@immutable
class RawDialogActionDetails {
  /// The action's details; the dialog makes them.
  const RawDialogActionDetails({
    required this.states,
    required this.stacked,
    required this.index,
    required this.count,
  });

  /// Its pressable states: focused only when the keyboard moved focus to it.
  final Set<WidgetState> states;

  /// Whether the actions are stacked, one to a line and each as wide as the
  /// dialog, because they do not fit side by side ([RawActionBar]).
  final bool stacked;

  /// Its place among the actions, 0 for the first given.
  final int index;

  /// How many actions the dialog has.
  final int count;
}

/// What a [RawAlertDialogPartBuilder] paints a [RawAlertDialog]'s frame and
/// action bar from.
///
/// {@category Overlays & routes}
@immutable
class RawAlertDialogFrameDetails {
  /// The layout's details; the dialog makes them.
  const RawAlertDialogFrameDetails({
    required this.scrolled,
    required this.overflows,
    required this.stacked,
  });

  /// Whether the title and content are scrolled off their top: when a
  /// design system draws its line under the top edge.
  final bool scrolled;

  /// Whether the title and content run past the room they have and scroll:
  /// when a design system draws its line over the actions.
  final bool overflows;

  /// Whether the actions are stacked ([RawDialogActionDetails.stacked]).
  final bool stacked;
}

/// Paints an action of a [RawAlertDialog].
///
/// {@category Overlays & routes}
typedef RawDialogActionBuilder = Widget Function(
  BuildContext context,
  RawDialogAction action,
  RawDialogActionDetails details,
);

Widget _actionLabel(
  BuildContext context,
  RawDialogAction action,
  RawDialogActionDetails details,
) => action.labelWidget ?? Text(action.label);

/// Wraps a part of a [RawAlertDialog] (its frame or its action bar) in the
/// design system's paint.
///
/// {@category Overlays & routes}
typedef RawAlertDialogPartBuilder = Widget Function(
  BuildContext context,
  RawAlertDialogFrameDetails details,
  Widget child,
);

/// An alert's or a simple dialog's layout: [title] and [content] scroll
/// together over [actions], which stay put. The actions sit side by side,
/// sharing the row on a compact screen and aligned at the end on a larger
/// screen. When their labels do not fit, including at a large text size,
/// they stack in one column, each as wide as the dialog, the last given (the
/// confirm) on top and the first (the dismissive one) at the bottom, as
/// Material and iOS stack them: a [RawActionBar] lays them out, which a
/// design system's own dialog can use as it is.
///
/// As the dialog opens, focus goes to the safe action: while an action is
/// destructive, the first enabled action that is not (Cancel); else the
/// default action; else the first enabled one. Enter or Space presses the
/// focused action; nothing presses one the keyboard has not reached.
///
/// It centres itself in the room the screen's insets, the on-screen
/// keyboard and [insetPadding] leave, between [constraints]' widths, and is
/// as wide as its text and actions need. Its builders paint the rest:
/// [frameBuilder] the surface round all of it, [actionsBuilder] the bar
/// round the actions, [titleBuilder] the title, [actionBuilder] each action.
///
/// ```dart
/// RawAlertDialog(
///   title: 'Discard changes?',
///   content: const Text('Your edits to this note will be lost.'),
///   actions: [
///     RawDialogAction(label: 'Keep editing', onPressed: () {}),
///     RawDialogAction(
///       label: 'Discard',
///       isDestructiveAction: true,
///       onPressed: () {},
///     ),
///   ],
///   actionBuilder: (context, action, details) => Text(action.label),
///   frameBuilder: (context, details, child) => DecoratedBox(
///     decoration: const BoxDecoration(color: Color(0xFFFFFFFF)),
///     child: child,
///   ),
/// )
/// ```
///
/// {@category Recipes}
/// {@category Overlays & routes}
class RawAlertDialog extends StatefulWidget {
  /// A dialog's layout of [title], [content] and [actions].
  const RawAlertDialog({
    super.key,
    this.title,
    this.content,
    this.actions = const [],
    this.actionBuilder = _actionLabel,
    this.titleBuilder,
    this.actionsBuilder,
    this.frameBuilder,
    this.insetPadding = const EdgeInsets.symmetric(
      horizontal: 40,
      vertical: 24,
    ),
    this.constraints = const BoxConstraints(minWidth: 280, maxWidth: 560),
    this.actionSpacing = 8,
    this.stackedActionSpacing = 8,
    this.scrollController,
    this.titleWidget,
  }) : assert(actionSpacing >= 0 && stackedActionSpacing >= 0);

  /// The heading, a screen reader's header; it names the route when the
  /// [RawModalDialogRoute] has no `semanticLabel`. Null: none.
  final String? title;

  /// What the dialog paints as its heading in place of [title] (text with
  /// an icon); null: [title]. [title] stays what names the route and what a
  /// screen reader reads; with no [title], the widget speaks for itself.
  final Widget? titleWidget;

  /// The body, under the title; it scrolls with it when long. Null: none.
  final Widget? content;

  /// The actions at the foot, in reading order (the dismissive one first).
  final List<RawDialogAction> actions;

  /// Paints an action from [actions]. Defaults to its label.
  final RawDialogActionBuilder actionBuilder;

  /// Paints the title; null: a plain `Text`.
  final Widget Function(BuildContext context, String title)? titleBuilder;

  /// Wraps the action bar (its padding, a line over it when the title and
  /// content overflow); null: the bar as it is.
  final RawAlertDialogPartBuilder? actionsBuilder;

  /// Wraps the whole dialog in the design system's surface; null: no surface.
  final RawAlertDialogPartBuilder? frameBuilder;

  /// The least room left round it, inside the screen's insets and the
  /// on-screen keyboard. Defaults to 40 at the sides and 24 above and
  /// below, as Material's.
  final EdgeInsetsGeometry insetPadding;

  /// Its least and most size. Defaults to 280 to 560 wide, as Material's.
  final BoxConstraints constraints;

  /// The gap between actions side by side. Defaults to 8.
  final double actionSpacing;

  /// The gap between stacked actions. Defaults to 8.
  final double stackedActionSpacing;

  /// The controller of the scroll view the title and content scroll in;
  /// null: the dialog makes its own and disposes it. One given is never
  /// disposed by the dialog.
  final ScrollController? scrollController;

  /// The index of the action that takes focus as a dialog of [actions]
  /// opens, or null when none can: while one is destructive, the first
  /// enabled action that is not; else the first enabled default action;
  /// else the first enabled one.
  static int? safeActionIndex(List<RawDialogAction> actions) {
    final enabled = [
      for (final (i, a) in actions.indexed)
        if (a.enabled) i,
    ];
    if (enabled.isEmpty) return null;
    if (actions.any((a) => a.isDestructiveAction)) {
      for (final i in enabled) {
        if (!actions[i].isDestructiveAction) return i;
      }
      return null;
    }
    for (final i in enabled) {
      if (actions[i].isDefaultAction) return i;
    }
    return enabled.first;
  }

  @override
  State<RawAlertDialog> createState() => _RawDialogState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Widget>(
        'titleWidget',
        titleWidget,
        defaultValue: null,
      ),
    );
    properties
      ..add(StringProperty('title', title, defaultValue: null))
      ..add(
        ObjectFlagProperty<RawDialogActionBuilder>.has(
          'actionBuilder',
          actionBuilder,
        ),
      )
      ..add(
        ObjectFlagProperty<Widget Function(BuildContext, String)>.has(
          'titleBuilder',
          titleBuilder,
        ),
      )
      ..add(
        ObjectFlagProperty<RawAlertDialogPartBuilder>.has(
          'actionsBuilder',
          actionsBuilder,
        ),
      )
      ..add(
        ObjectFlagProperty<RawAlertDialogPartBuilder>.has(
          'frameBuilder',
          frameBuilder,
        ),
      )
      ..add(
        DiagnosticsProperty<ScrollController>(
          'scrollController',
          scrollController,
          defaultValue: null,
        ),
      )
      ..add(
        IterableProperty<RawDialogAction>(
          'actions',
          actions,
          defaultValue: const <RawDialogAction>[],
        ),
      )
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>('insetPadding', insetPadding),
      )
      ..add(DiagnosticsProperty<BoxConstraints>('constraints', constraints))
      ..add(DoubleProperty('actionSpacing', actionSpacing, defaultValue: 8))
      ..add(
        DoubleProperty(
          'stackedActionSpacing',
          stackedActionSpacing,
          defaultValue: 8,
        ),
      );
  }
}

class _RawDialogState extends State<RawAlertDialog> {
  ScrollController? _own;
  bool _scrolled = false;
  bool _overflows = false;
  bool _stacked = false;

  ScrollController get _scroll =>
      widget.scrollController ?? (_own ??= ScrollController());

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  bool _onMetrics(ScrollMetricsNotification n) {
    _read(n.metrics);
    return false;
  }

  bool _onScroll(ScrollNotification n) {
    if (n.depth == 0) _read(n.metrics);
    return false;
  }

  void _read(ScrollMetrics m) {
    final scrolled = m.pixels > m.minScrollExtent;
    final overflows = m.maxScrollExtent > m.minScrollExtent;
    if (scrolled == _scrolled && overflows == _overflows) return;
    setState(() {
      _scrolled = scrolled;
      _overflows = overflows;
    });
  }

  void _onStacked(bool stacked) {
    if (!mounted || stacked == _stacked) return;
    setState(() => _stacked = stacked);
  }

  @override
  Widget build(BuildContext context) {
    final scope = _DialogScope.maybeOf(context);
    final words = RawWidgetsLocalizations.of(context);
    final names = !(scope?.labelled ?? false);
    final details = RawAlertDialogFrameDetails(
      scrolled: _scrolled,
      overflows: _overflows,
      stacked: _stacked,
    );
    final title = widget.title;
    final body = NotificationListener<ScrollMetricsNotification>(
      onNotification: _onMetrics,
      child: NotificationListener<ScrollNotification>(
        onNotification: _onScroll,
        child: SingleChildScrollView(
          controller: _scroll,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (widget.titleWidget case final heading?)
                Semantics(
                  header: true,
                  namesRoute: title != null && names ? true : null,
                  label: title,
                  child: title == null
                      ? heading
                      : ExcludeSemantics(child: heading),
                )
              else if (title != null)
                Semantics(
                  header: true,
                  namesRoute: names ? true : null,
                  child:
                      widget.titleBuilder?.call(context, title) ?? Text(title),
                ),
              ?widget.content,
            ],
          ),
        ),
      ),
    );
    final actions = widget.actions;
    final safe = RawAlertDialog.safeActionIndex(actions);
    Widget? bar;
    if (actions.isNotEmpty) {
      bar = RawActionBar(
        spacing: widget.actionSpacing,
        overflowSpacing: widget.stackedActionSpacing,
        expanded: RawWindowSizeClass.of(context) == RawWindowSizeClass.compact,
        onStackedChanged: _onStacked,
        children: [
          for (final (i, a) in actions.indexed)
            RawButton(
              onPressed: a.onPressed,
              autofocus: i == safe,
              semanticLabel: a.label,
              excludeSemantics: true,
              builder: (context, states, _) => widget.actionBuilder(
                context,
                a,
                RawDialogActionDetails(
                  states: states,
                  stacked: _stacked,
                  index: i,
                  count: actions.length,
                ),
              ),
            ),
        ],
      );
      bar = widget.actionsBuilder?.call(context, details, bar) ?? bar;
    }
    Widget dialog = IntrinsicWidth(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Flexible(child: body),
          ?bar,
        ],
      ),
    );
    dialog = widget.frameBuilder?.call(context, details, dialog) ?? dialog;
    // With neither the route's label nor a title, the dialog names itself.
    if (title == null && names) {
      dialog = Semantics(
        container: true,
        namesRoute: true,
        label: (scope?.isAlert ?? false)
            ? words.alertDialogLabel
            : words.dialogLabel,
        child: dialog,
      );
    }
    final room =
        widget.insetPadding.resolve(Directionality.of(context)) +
        MediaQuery.paddingOf(context) +
        MediaQuery.viewInsetsOf(context);
    return Padding(
      padding: room,
      child: MediaQuery.removeViewInsets(
        context: context,
        removeLeft: true,
        removeTop: true,
        removeRight: true,
        removeBottom: true,
        child: MediaQuery.removePadding(
          context: context,
          removeLeft: true,
          removeTop: true,
          removeRight: true,
          removeBottom: true,
          child: Center(
            child: ConstrainedBox(
              constraints: widget.constraints,
              child: dialog,
            ),
          ),
        ),
      ),
    );
  }
}
