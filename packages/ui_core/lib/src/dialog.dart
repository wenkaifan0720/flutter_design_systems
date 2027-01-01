/// Dialogs, alerts and other pages that open over a page.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'action_bar.dart';
import 'adaptive_shell.dart' show RawWindowSizeClass;
import 'barrier.dart';
import 'internal/barrier_clip.dart';
import 'internal/desktop_semantics.dart';
import 'internal/heading_level.dart';
import 'internal/painted_barrier.dart';
import 'internal/route_requests.dart';
import 'internal/route_spring.dart';
import 'internal/web_semantics.dart';
import 'localizations.dart';
import 'motion.dart' show RawMotion;
import 'open_request.dart';
import 'pressable.dart';
import 'scrolling_body.dart';

/// Builds a dialog. [details] says how far it is open.
///
/// {@category Overlays & routes}
typedef RawDialogBuilder = Widget Function(
  BuildContext context,
  RawDialogDetails details,
);

/// Builds the page of a [RawModalRoute]. [details] says how far it is open.
///
/// {@category Overlays & routes}
typedef RawModalBuilder = Widget Function(
  BuildContext context,
  RawModalDetails details,
);

/// What the builder of a [RawModalRoute] gets.
///
/// {@category Overlays & routes}
@immutable
class RawModalDetails {
  /// Made by the route.
  const RawModalDetails({required this.animation, required this.close});

  /// How far the page is open: 0 is closed, 1 is open. Use it to scale, slide
  /// or fade the page. A spring can go past 1, so limit it to 1 for an
  /// `Opacity`.
  ///
  /// With Reduce Motion it stays at 1 and the route fades the page itself.
  final Animation<double> animation;

  /// Closes the page, for a close button. A `PopScope` or
  /// `onOpenChangeRequested` can refuse.
  final VoidCallback close;
}

/// What the builder of a [RawModalDialogRoute] gets.
///
/// {@category Overlays & routes}
@immutable
class RawDialogDetails extends RawModalDetails {
  /// Made by the route.
  const RawDialogDetails({
    required super.animation,
    required this.isAlert,
    required super.close,
  });

  /// Whether it is an alert ([RawModalDialogRoute.isAlert]).
  final bool isAlert;
}

/// Opens a page of your own over the current one, with a barrier behind it. Use
/// [RawModalDialogRoute] for a dialog; this one tells a screen reader no role.
///
/// Escape, Android's back button, a tap on the barrier and
/// [RawModalDetails.close] close it; a `PopScope` or [onOpenChangeRequested]
/// can refuse. Tab stays inside, and the focus returns to where it was. If
/// nothing had it, Escape gives it to the [RawButton] that opened the page.
///
/// Name the page for a screen reader with a `Semantics` with `namesRoute` round
/// its title. Push it with `Navigator.of(context).push(route)`:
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
  /// A page that [builder] draws.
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

  /// How it opens, settles and closes; with Reduce Motion it fades. Null is
  /// `RawMotion.spring(dampingRatio: 1, stiffness: 1400)`, or the old
  /// [dampingRatio] and [stiffness].
  ///
  /// A timed motion runs as a spring of the same duration, unless it is
  /// `RawTimedMotion.exact`.
  final RawMotion? motion;

  /// How it closes; null uses [motion], or the old [closeDampingRatio] and
  /// [closeStiffness].
  final RawMotion? closeMotion;

  /// The spring's damping ratio. Use [motion].
  @Deprecated(
    'Use motion: RawMotion.spring(dampingRatio: ..., stiffness: ...). This was deprecated in ui_core 3.1.0.',
  )
  final double dampingRatio;

  /// The spring's stiffness. Use [motion].
  @Deprecated(
    'Use motion: RawMotion.spring(dampingRatio: ..., stiffness: ...). This was deprecated in ui_core 3.1.0.',
  )
  final double stiffness;

  /// The damping ratio of the closing spring; null uses [dampingRatio]. Use
  /// [closeMotion].
  @Deprecated(
    'Use closeMotion: RawMotion.spring(dampingRatio: ..., stiffness: ...). This was deprecated in ui_core 3.1.0.',
  )
  final double? closeDampingRatio;

  /// The stiffness of the closing spring; null uses [stiffness]. Use
  /// [closeMotion].
  @Deprecated(
    'Use closeMotion: RawMotion.spring(dampingRatio: ..., stiffness: ...). This was deprecated in ui_core 3.1.0.',
  )
  final double? closeStiffness;

  /// Draws the barrier in place of its colour; null uses the colour.
  final RawBarrierBuilder? barrierBuilder;

  /// On a folding screen, the page opens on the half nearest to this point;
  /// null uses the half where reading starts.
  final Offset? anchorPoint;

  /// Whether Escape closes it. Set it to false when the page uses Escape
  /// itself.
  ///
  /// ```dart
  /// RawModalRoute<void>(
  ///   closeOnEscape: false,
  ///   builder: (context, details) => const Text('Unsaved changes'),
  /// )
  /// ```
  final bool closeOnEscape;

  /// Asked before the user closes it; return false to refuse. Null allows
  /// everything. `Navigator.pop` doesn't ask.
  ///
  /// A `PopScope` in the page is asked first, and this only if it allows the
  /// pop.
  final RawOpenChangeRequestCallback? onOpenChangeRequested;

  @override
  RawOpenChangeRequestCallback? get closeRequest => onOpenChangeRequested;

  final RawModalBuilder _page;
  final Color _scrim;
  final String? _givenBarrierLabel;
  final bool _dismissOnBarrier;
  final RouteSpring _spring;
  final RouteFocusReturn _focus = RouteFocusReturn();

  /// The barrier's name for a screen reader; null uses
  /// [RawWidgetsLocalizations.modalBarrierDismissLabel].
  @override
  String? get barrierLabel {
    final context = navigator?.context;
    return _givenBarrierLabel ??
        (context == null
            ? null
            : RawWidgetsLocalizations.of(context).modalBarrierDismissLabel);
  }

  /// The barrier's colour; null when [barrierBuilder] draws it.
  @override
  Color? get barrierColor => barrierBuilder == null ? _scrim : null;

  /// Whether a tap on the barrier closes it.
  @override
  bool get barrierDismissible => _dismissOnBarrier;

  /// Keeps Tab inside: from the last control it goes to the first.
  @override
  TraversalEdgeBehavior get traversalEdgeBehavior =>
      TraversalEdgeBehavior.closedLoop;

  /// Not the real duration, which [motion] decides.
  @override
  Duration get transitionDuration => const Duration(milliseconds: 300);

  @override
  Widget buildModalBarrier() {
    final barrier = clippedModalBarrier(
      this,
      null,
      onDismiss: () => requestClose(RawOpenChangeReason.outsidePress),
    );
    final paint = barrierBuilder;
    return paint == null ? barrier : paintedBarrier(paint, animation!, barrier);
  }

  @override
  void install() {
    _focus.capture();
    RawWebSemantics.ensure();
    RawDesktopSemantics.ensure();
    super.install();
    _spring.attach(controller!);
  }

  /// The spring that opens or closes it.
  @override
  Simulation createSimulation({required bool forward}) =>
      _spring.simulation(navigator!.context, to: forward ? 1 : 0);

  @override
  bool didPop(T? result) {
    final popped = super.didPop(result);
    // Not where the back closed something in it (a LocalHistoryEntry).
    if (popped) _focus.giveBack();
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

/// A dialog or an alert. Push it with `Navigator.push` and draw it in
/// [builder], with a [RawAlertDialog] for the usual title, text and buttons.
///
/// Escape, Android's back button, [RawDialogDetails.close] and a tap on the
/// barrier close it; a tap doesn't close an alert ([isAlert]). A `PopScope` or
/// [onOpenChangeRequested] can refuse. Tab stays inside, and the focus returns
/// to where it was.
///
/// This one asks whether to delete; the push returns true for yes:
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
  /// A dialog that [builder] draws. [barrierDismissible] is true for a dialog
  /// and false for an alert unless you set it.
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

  /// Builds the dialog. It gets the whole screen; a [RawAlertDialog] places
  /// itself in it.
  final RawDialogBuilder builder;

  /// Whether it is an alert, which the user has to answer. A screen reader
  /// calls it an alert, and a tap on the barrier doesn't close it unless
  /// [barrierDismissible] is true.
  final bool isAlert;

  /// The dialog's name for a screen reader. Null uses the title of a
  /// [RawAlertDialog], or else [RawWidgetsLocalizations.dialogLabel] or
  /// [RawWidgetsLocalizations.alertDialogLabel].
  final String? semanticLabel;

  // The route's node, which says dialog (or alert) and the dialog's name.
  @override
  Widget _scope(Widget page) {
    final labelled = semanticLabel != null;
    final child = _DialogScope(
      isAlert: isAlert,
      labelled: labelled,
      child: page,
    );
    Widget node(bool? focused) => Semantics(
      role: isAlert ? SemanticsRole.alertDialog : SemanticsRole.dialog,
      scopesRoute: true,
      explicitChildNodes: true,
      namesRoute: labelled ? true : null,
      label: semanticLabel,
      focusable: focused,
      focused: focused,
      child: child,
    );
    return labelled ? _NameFocus(builder: node) : node(null);
  }
}

// The name of a dialog, which has the focus on a desktop until something in
// the dialog takes it: a screen reader there begins where the keyboard is, and
// would be nowhere.
class _NameFocus extends StatelessWidget {
  const _NameFocus({required this.builder});

  final Widget Function(bool? focused) builder;

  @override
  Widget build(BuildContext context) {
    if (!RawDesktopSemantics.isHere) return builder(null);
    final scope = FocusScope.of(context);
    return ListenableBuilder(
      listenable: scope,
      builder: (context, _) => builder(scope.hasPrimaryFocus ? true : null),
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

/// A button of a [RawAlertDialog].
///
/// {@category Overlays & routes}
@immutable
class RawDialogAction {
  /// A button with [label] that calls [onPressed].
  const RawDialogAction({
    required this.label,
    required this.onPressed,
    this.labelWidget,
    this.isDefaultAction = false,
    this.isDestructiveAction = false,
    this.data,
  });

  /// Its text, also its name for a screen reader.
  final String label;

  /// Shown in place of [label], such as an icon with text; null shows [label].
  final Widget? labelWidget;

  /// Called when it is pressed, usually with a `Navigator.pop`; null disables
  /// it.
  final VoidCallback? onPressed;

  /// Whether it is the main action, such as Save. It has the focus when the
  /// dialog opens, unless another action is destructive.
  final bool isDefaultAction;

  /// Whether it deletes or discards something. The dialog then opens with the
  /// focus on the first action that doesn't.
  final bool isDestructiveAction;

  /// Anything your [RawAlertDialog.actionBuilder] needs to draw it, such as an
  /// icon.
  final Object? data;

  /// Whether it can be pressed.
  bool get enabled => onPressed != null;
}

/// What a [RawDialogActionBuilder] gets beside the action.
///
/// {@category Overlays & routes}
@immutable
class RawDialogActionDetails {
  /// Made by the dialog.
  const RawDialogActionDetails({
    required this.states,
    required this.stacked,
    required this.index,
    required this.count,
  });

  /// The button's states.
  final Set<WidgetState> states;

  /// Whether the buttons stand one below the other, each as wide as the dialog,
  /// because they don't fit side by side.
  final bool stacked;

  /// Its place among the actions, from 0.
  final int index;

  /// How many actions the dialog has.
  final int count;
}

/// What a [RawAlertDialogPartBuilder] gets.
///
/// {@category Overlays & routes}
@immutable
class RawAlertDialogFrameDetails {
  /// Made by the dialog.
  const RawAlertDialogFrameDetails({
    required this.scrolled,
    required this.overflows,
    required this.stacked,
  });

  /// Whether the content is scrolled down, for a line below the top edge.
  final bool scrolled;

  /// Whether the content is too long and scrolls, for a line above the buttons.
  final bool overflows;

  /// Whether the buttons stand one below the other.
  final bool stacked;
}

/// Builds a button of a [RawAlertDialog].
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

/// Builds the surface round a [RawAlertDialog] or round its buttons; [child] is
/// the content.
///
/// {@category Overlays & routes}
typedef RawAlertDialogPartBuilder = Widget Function(
  BuildContext context,
  RawAlertDialogFrameDetails details,
  Widget child,
);

/// The layout of an alert: a [title] and [content] that scroll together, and
/// [actions] that stay below them.
///
/// The buttons stand side by side, and one below the other when they don't fit,
/// with the last on top. The focus starts on a safe one ([safeActionIndex]).
///
/// It stands in the centre, clear of the on-screen keyboard. It draws no
/// surface: give it one with [frameBuilder].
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
  /// An alert's layout of [title], [content] and [actions].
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
    this.minContentHeight = 0,
  }) : assert(actionSpacing >= 0 && stackedActionSpacing >= 0),
       assert(minContentHeight >= 0);

  /// The title. It also names the dialog for a screen reader, unless the
  /// [RawModalDialogRoute] has a `semanticLabel`.
  final String? title;

  /// Shown in place of [title], such as an icon with text; null shows [title].
  /// A screen reader still reads [title] when there is one.
  final Widget? titleWidget;

  /// What stands below the title.
  final Widget? content;

  /// The buttons in reading order, with the one that cancels first.
  final List<RawDialogAction> actions;

  /// Builds a button. By default it is only its label.
  final RawDialogActionBuilder actionBuilder;

  /// Builds the title; null uses a plain `Text`.
  final Widget Function(BuildContext context, String title)? titleBuilder;

  /// Builds what stands round the row of buttons, such as padding or a line
  /// above it; null adds nothing.
  final RawAlertDialogPartBuilder? actionsBuilder;

  /// Builds the dialog's surface; null draws none.
  final RawAlertDialogPartBuilder? frameBuilder;

  /// The least space round it, inside the safe area and above the on-screen
  /// keyboard. 40 at the sides and 24 above and below by default.
  final EdgeInsetsGeometry insetPadding;

  /// Its smallest and largest size. 280 to 560 wide by default.
  final BoxConstraints constraints;

  /// The space between buttons side by side.
  final double actionSpacing;

  /// The space between buttons one below the other.
  final double stackedActionSpacing;

  /// The controller for scrolling the title and content; null creates one. You
  /// dispose the one you give.
  final ScrollController? scrollController;

  /// The least height the title and content need to scroll on their own. With
  /// less, the buttons scroll with them, so that a text field stays visible
  /// above the on-screen keyboard. Give it the field's height with its label.
  ///
  /// 0, the default, always keeps the buttons in place.
  final double minContentHeight;

  /// The index of the action that has the focus when a dialog with [actions]
  /// opens; null for none. If one is destructive, it is the first enabled one
  /// that isn't; otherwise the default action, or the first enabled one.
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
      )
      ..add(
        DoubleProperty('minContentHeight', minContentHeight, defaultValue: 0),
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

  // The title and content's scroll view stands one viewport in, inside that
  // of all three.
  bool _onMetrics(ScrollMetricsNotification n) {
    if (n.depth == 1) _read(n.metrics);
    return false;
  }

  bool _onScroll(ScrollNotification n) {
    if (n.depth == 1) _read(n.metrics);
    return false;
  }

  void _read(ScrollMetrics m) {
    final scrolled = m.pixels > m.minScrollExtent;
    final overflows = m.maxScrollExtent > m.minScrollExtent;
    if (scrolled == _scrolled && overflows == _overflows) return;
    _scrolled = scrolled;
    _overflows = overflows;
    if (SchedulerBinding.instance.schedulerPhase !=
        SchedulerPhase.persistentCallbacks) {
      return setState(() {});
    }
    // Told during layout, by content that springs back to its end.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() {});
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
    final body = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.titleWidget case final heading?)
          _NameFocus(
            builder: (focused) => Semantics(
              header: true,
              headingLevel: rawHeadingLevel,
              namesRoute: title != null && names ? true : null,
              label: title,
              focusable: names ? focused : null,
              focused: names ? focused : null,
              child: title == null ? heading : ExcludeSemantics(child: heading),
            ),
          )
        else if (title != null)
          _NameFocus(
            builder: (focused) => Semantics(
              header: true,
              headingLevel: rawHeadingLevel,
              namesRoute: names ? true : null,
              focusable: names ? focused : null,
              focused: names ? focused : null,
              child: widget.titleBuilder?.call(context, title) ?? Text(title),
            ),
          ),
        ?widget.content,
      ],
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
      child: NotificationListener<ScrollMetricsNotification>(
        onNotification: _onMetrics,
        child: NotificationListener<ScrollNotification>(
          onNotification: _onScroll,
          child: RawScrollingBody(
            controller: _scroll,
            minChildHeight: widget.minContentHeight,
            bottom: bar,
            child: body,
          ),
        ),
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
