/// A row that slides aside to show actions, such as Delete.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'haptics.dart';
import 'internal/key_owner.dart';
import 'internal/row_actions.dart';
import 'internal/taken_pointer.dart';
import 'motion.dart';
import 'pressable.dart';
import 'web_semantics_actions.dart';

/// Opens and closes a [RawSwipeActions] from outside, and tells whether it is
/// open. You create one for each row and dispose it.
///
/// ```dart
/// RawSwipeActions(
///   controller: controller,
///   endActions: [
///     RawSwipeAction(label: 'Archive', onPressed: controller.close),
///   ],
///   actionBuilder: (context, action, details) => Text(action.label),
///   child: const Text('Message'),
/// )
/// ```
///
/// {@category Controls}
class RawSwipeActionsController extends ChangeNotifier {
  _RawSwipeActionsState? _row;
  bool _open = false;

  /// Whether the row is open or opening.
  bool get isOpen => _open;

  /// Opens the row at its [RawSwipeActions.startActions].
  void openStartActions() => _row?._openSide(true);

  /// Opens the row at its [RawSwipeActions.endActions].
  void openEndActions() => _row?._openSide(false);

  /// Closes the row.
  void close() => _row?.close();

  void _set(bool open) {
    if (open == _open) return;
    _open = open;
    notifyListeners();
  }
}

// The rows in one Scrollable: one open at a time.
final Expando<Set<_RawSwipeActionsState>> _groups = Expando(
  'RawSwipeActions groups',
);

/// An action of a [RawSwipeActions].
///
/// {@category Controls}
@immutable
class RawSwipeAction {
  /// An action with a [label] that calls [onPressed].
  const RawSwipeAction({
    required this.label,
    required this.onPressed,
    this.isDestructiveAction = false,
    this.data,
    this.labelWidget,
    this.leading,
  });

  /// The label, also the name for a screen reader.
  final String label;

  /// Shown in place of [label]; null shows [label].
  final Widget? labelWidget;

  /// Shown before the label, such as an icon; null for none.
  final Widget? leading;

  /// Called when it is pressed, and by a full swipe when it is at the edge.
  final VoidCallback onPressed;

  /// Whether it deletes the row. After a full swipe the row then slides away
  /// and stays away, so remove it in [onPressed].
  final bool isDestructiveAction;

  /// Anything else your builder needs to draw it.
  final Object? data;
}

/// What a [RawSwipeActionBuilder] gets to draw an action.
///
/// {@category Controls}
@immutable
class RawSwipeActionDetails {
  /// Made by the row.
  const RawSwipeActionDetails({
    required this.states,
    required this.reveal,
    required this.armed,
    required this.index,
    required this.count,
    required this.underlap,
  });

  /// The action's states.
  final Set<WidgetState> states;

  /// How far the actions show: 1 when they have their full width, and more when
  /// the row is swiped further.
  final double reveal;

  /// Whether letting go now runs the action.
  final bool armed;

  /// The place of the action, from 0 at the edge of the row.
  final int index;

  /// The number of actions on this side.
  final int count;

  /// How much of the action is under the row; keep its content out of there. It
  /// is 0 for all but the action next to the row ([RawSwipeActions.underlap]).
  final double underlap;
}

/// Builds an action.
///
/// {@category Controls}
typedef RawSwipeActionBuilder = Widget Function(
  BuildContext context,
  RawSwipeAction action,
  RawSwipeActionDetails details,
);

/// A row that the user swipes aside to show [startActions] or [endActions],
/// such as Delete.
///
/// A long swipe runs the action at the edge ([fullSwipe]). On the keyboard,
/// Left and Right show the actions; a screen reader has them without a swipe.
/// Only one row of a scroll view is open at a time.
///
/// For rounded corners, clip the whole list and not its first and last row,
/// because a row takes its corners along when it slides.
///
/// ```dart
/// RawSwipeActions(
///   endActions: [
///     RawSwipeAction(
///       label: 'Delete',
///       onPressed: () {},
///       isDestructiveAction: true,
///     ),
///   ],
///   actionBuilder: (context, action, details) => Text(action.label),
///   child: const Text('Message'),
/// )
/// ```
///
/// {@category Controls}
class RawSwipeActions extends StatefulWidget {
  /// A row that slides aside to show actions.
  const RawSwipeActions({
    super.key,
    required this.child,
    required this.actionBuilder,
    this.startActions = const [],
    this.endActions = const [],
    this.actionExtent = 80,
    this.fullSwipe = true,
    this.fullSwipeFraction = 0.6,
    this.openFraction = 0.5,
    this.onOpenChanged,
    this.initiallyOpen = false,
    this.underlap = 0,
    this.controller,
    this.closeOnScroll = true,
    this.motion,
    @Deprecated(
      'Use motion: RawMotion.spring(dampingRatio: ..., stiffness: ...). This was deprecated in ui_core 3.1.0.',
    )
    this.dampingRatio = 1,
    @Deprecated(
      'Use motion: RawMotion.spring(dampingRatio: ..., stiffness: ...). This was deprecated in ui_core 3.1.0.',
    )
    this.stiffness = 700,
    this.mouseCursor,
  }) : assert(actionExtent > 0 && underlap >= 0),
       assert(openFraction >= 0 && openFraction <= 1),
       assert(dampingRatio > 0 && stiffness > 0);

  /// The row.
  final Widget child;

  /// The mouse cursor over an action, and over the row while it is open. Null
  /// uses the click cursor.
  final MouseCursor? mouseCursor;

  /// Builds an action.
  final RawSwipeActionBuilder actionBuilder;

  /// The actions at the start of the row, the first one at the edge. A swipe
  /// towards the end shows them.
  final List<RawSwipeAction> startActions;

  /// The actions at the end of the row, the first one at the edge. A swipe
  /// towards the start shows them.
  final List<RawSwipeAction> endActions;

  /// The width of an action.
  final double actionExtent;

  /// Whether a swipe past [fullSwipeFraction] runs the action at the edge.
  final bool fullSwipe;

  /// How far a full swipe goes, as a fraction of the row's width. It also has
  /// to go past all the actions.
  final double fullSwipeFraction;

  /// How far a slow swipe must show the actions for them to stay, as a fraction
  /// of their width. A quick swipe always opens or closes the row.
  final double openFraction;

  /// Called with true when it opens and false when it closes.
  final ValueChanged<bool>? onOpenChanged;

  /// Whether it starts open, such as to show the user that it can be swiped. It
  /// shows [endActions], or [startActions] when there are none.
  final bool initiallyOpen;

  /// How far the actions reach under the row. Set it for a row with rounded
  /// corners, so that no gap shows there.
  final double underlap;

  /// Opens and closes it from outside. You dispose it.
  final RawSwipeActionsController? controller;

  /// Whether it closes when the scroll view round it scrolls.
  final bool closeOnScroll;

  /// How the row slides. Null is `RawMotion.spring(dampingRatio: 1, stiffness:
  /// 700)`, or the old [dampingRatio] and [stiffness].
  ///
  /// A timed motion runs as a spring of the same duration.
  final RawMotion? motion;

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

  RawMotion get _token =>
      motion ??
      RawMotion.spring(dampingRatio: dampingRatio, stiffness: stiffness);

  @override
  State<RawSwipeActions> createState() => _RawSwipeActionsState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<MouseCursor>(
        'mouseCursor',
        mouseCursor,
        defaultValue: null,
      ),
    );
    properties
      ..add(
        ObjectFlagProperty<RawSwipeActionBuilder>.has(
          'actionBuilder',
          actionBuilder,
        ),
      )
      ..add(
        IterableProperty<RawSwipeAction>(
          'startActions',
          startActions,
          defaultValue: const <RawSwipeAction>[],
        ),
      )
      ..add(
        IterableProperty<RawSwipeAction>(
          'endActions',
          endActions,
          defaultValue: const <RawSwipeAction>[],
        ),
      )
      ..add(DoubleProperty('actionExtent', actionExtent, defaultValue: 80))
      ..add(
        FlagProperty(
          'fullSwipe',
          value: fullSwipe,
          ifFalse: 'fullSwipe: false',
          defaultValue: true,
        ),
      )
      ..add(
        DoubleProperty(
          'fullSwipeFraction',
          fullSwipeFraction,
          defaultValue: 0.6,
        ),
      )
      ..add(DoubleProperty('openFraction', openFraction, defaultValue: 0.5))
      ..add(
        ObjectFlagProperty<ValueChanged<bool>>.has(
          'onOpenChanged',
          onOpenChanged,
        ),
      )
      ..add(
        FlagProperty(
          'initiallyOpen',
          value: initiallyOpen,
          ifTrue: 'initiallyOpen',
          defaultValue: false,
        ),
      )
      ..add(DoubleProperty('underlap', underlap, defaultValue: 0))
      ..add(
        DiagnosticsProperty<RawSwipeActionsController>(
          'controller',
          controller,
          defaultValue: null,
        ),
      )
      ..add(
        FlagProperty(
          'closeOnScroll',
          value: closeOnScroll,
          ifFalse: 'closeOnScroll: false',
          defaultValue: true,
        ),
      )
      ..add(
        DiagnosticsProperty<RawMotion>('motion', motion, defaultValue: null),
      )
      ..add(DoubleProperty('dampingRatio', dampingRatio, defaultValue: 1))
      ..add(DoubleProperty('stiffness', stiffness, defaultValue: 700));
  }
}

class _RawSwipeActionsState extends State<RawSwipeActions>
    with TickerProviderStateMixin {
  // Offset along the reading direction: positive shows the start actions.
  late final AnimationController _offset = AnimationController.unbounded(
    vsync: this,
  );
  // How far the edge action has widened over the others as it arms, 0 to
  // 1, and where it is going.
  late final AnimationController _arm = AnimationController(vsync: this);
  bool _armedNow = false;
  final FocusNode _actionsScope = FocusNode(
    debugLabel: 'RawSwipeActions actions',
    canRequestFocus: false,
    skipTraversal: true,
  );
  final FocusNode _row = FocusNode(
    debugLabel: 'RawSwipeActions row',
    canRequestFocus: false,
    skipTraversal: true,
  );
  // The row's width as the finger came down: how far a swipe goes.
  double _width = 0;
  bool _open = false;

  Set<_RawSwipeActionsState>? _group;
  ValueListenable<bool>? _scrolling;
  bool _dragging = false;
  final TakenPointer _finger = TakenPointer();
  // Where the row was when a drag started: at its actions, or closed.
  double _from = 0;

  @override
  void initState() {
    super.initState();
    widget.controller?._row = this;
    if (!widget.initiallyOpen) return;
    final start = widget.endActions.isEmpty;
    if ((start ? widget.startActions : widget.endActions).isEmpty) return;
    _offset.value = start ? _rest(true) : -_rest(false);
    _open = true;
    widget.controller?._set(true);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // The scroll view it is in: its group, and its scrolling.
    final scrollable = Scrollable.maybeOf(context);
    _group?.remove(this);
    _group = scrollable == null
        ? null
        : (_groups[scrollable] ??= <_RawSwipeActionsState>{});
    _group?.add(this);
    final scrolling = scrollable?.position.isScrollingNotifier;
    if (scrolling != _scrolling) {
      _scrolling?.removeListener(_scrolled);
      _scrolling = scrolling?..addListener(_scrolled);
    }
  }

  @override
  void didUpdateWidget(RawSwipeActions oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      if (oldWidget.controller?._row == this) oldWidget.controller!._row = null;
      widget.controller?._row = this;
      widget.controller?._set(_open);
    }
    // A row at rest open stays as far open as its actions are wide: they widen
    // with the reader's text size, or with a font that arrives.
    if (_open &&
        !_dragging &&
        !_offset.isAnimating &&
        oldWidget.actionExtent != widget.actionExtent) {
      _offset.value = _offset.value > 0 ? _rest(true) : -_rest(false);
    }
  }

  void _scrolled() {
    if (widget.closeOnScroll &&
        (_scrolling?.value ?? false) &&
        !_dragging &&
        _offset.value != 0) {
      close();
    }
  }

  // Opening this row closes the others in its scroll view.
  void _closeOthers() {
    for (final row in [...?_group]) {
      if (row != this && row._offset.value != 0) row.close();
    }
  }

  @override
  void dispose() {
    _group?.remove(this);
    _scrolling?.removeListener(_scrolled);
    if (widget.controller?._row == this) widget.controller!._row = null;
    _offset.dispose();
    _arm.dispose();
    _actionsScope.dispose();
    _row.dispose();
    super.dispose();
  }

  double _rest(bool start) =>
      (start ? widget.startActions : widget.endActions).length *
      widget.actionExtent;

  // Runs [controller] to [to] on the row's spring, at [velocity]; under
  // Reduce Motion it is there at once. The arm widens a slot, a shorter
  // way than the slide: twice as stiff ([quick]).
  TickerFuture _spring(
    AnimationController controller,
    double to, {
    double velocity = 0,
    bool quick = false,
  }) {
    if (rawReduceMotionOf(context)) {
      controller.value = to;
      return TickerFuture.complete();
    }
    final spring = const RawMotionPolicy().springOf(widget._token);
    return controller.animateWith(
      rawSpringSimulation(
        quick
            ? SpringDescription(
                mass: spring.mass,
                stiffness: spring.stiffness * 2,
                damping: spring.damping * math.sqrt2,
              )
            : spring,
        from: controller.value,
        to: to,
        velocity: velocity,
      ),
    );
  }

  // Widens the edge action's slot as it arms, and narrows it back.
  void _arming(bool armed) {
    if (armed == _armedNow) return;
    _armedNow = armed;
    _spring(_arm, armed ? 1.0 : 0.0, quick: true);
  }

  void _settle(double to, {double velocity = 0}) {
    _arming(false);
    final open = to != 0;
    if (open) _closeOthers();
    if (open != _open) {
      _open = open;
      widget.onOpenChanged?.call(open);
      widget.controller?._set(open);
    }
    _spring(_offset, to, velocity: velocity);
    setState(() {});
  }

  void close() => _settle(0);

  void _openSide(bool start, {bool focus = false}) {
    final actions = start ? widget.startActions : widget.endActions;
    if (actions.isEmpty) return;
    _settle(start ? _rest(true) : -_rest(false));
    if (focus) _focusFirstAction();
  }

  // Focuses the first action once it is built: the actions mount when the
  // row has left its rest, a frame or more into the slide.
  void _focusFirstAction() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final nodes = _actionsScope.traversalDescendants
          .where((n) => n.canRequestFocus && !n.skipTraversal)
          .toList();
      if (nodes.isNotEmpty) {
        nodes.first.requestFocus();
      } else if (_offset.isAnimating) {
        _focusFirstAction();
      }
    });
  }

  void _run(RawSwipeAction action) {
    final returnFocus = _actionsScope.hasFocus;
    close();
    if (returnFocus) _focusRow();
    action.onPressed();
  }

  void _focusRow() {
    final nodes = _row.traversalDescendants
        .where(
          (n) =>
              n.canRequestFocus &&
              !n.skipTraversal &&
              !_actionsScope.traversalDescendants.contains(n),
        )
        .toList();
    if (nodes.isNotEmpty) nodes.first.requestFocus();
  }

  bool get _rtl => Directionality.of(context) == TextDirection.rtl;

  void _dragStart(DragStartDetails d) {
    _width = context.size?.width ?? 0;
    _dragging = true;
    _from = !_open
        ? 0
        : _offset.value > 0
        ? _rest(true)
        : -_rest(false);
    _closeOthers();
  }

  void _dragUpdate(DragUpdateDetails d) {
    var delta = d.primaryDelta ?? 0;
    if (_rtl) delta = -delta;
    var next = _offset.value + delta;
    if (widget.startActions.isEmpty && next > 0) next = 0;
    if (widget.endActions.isEmpty && next < 0) next = 0;
    final full = widget.fullSwipe ? _width : _rest(next > 0);
    next = next.clamp(-full, full);
    _offset.value = next;
    final armed = _armed(next);
    if (armed && !_armedNow) {
      RawHaptics.of(context).thresholdCrossed?.call();
    }
    _arming(armed);
  }

  void _dragEnd(DragEndDetails d) {
    _dragging = false;
    var v = d.primaryVelocity ?? 0;
    if (_rtl) v = -v;
    final x = _offset.value;
    if (x == 0) return;
    final start = x > 0;
    final rest = _rest(start);
    final actions = start ? widget.startActions : widget.endActions;
    // A call took the finger: nobody chose an action, and it stays as it was.
    if (_finger.isTaken) {
      _settle(_from);
      return;
    }
    if (_armed(x)) {
      final edge = actions.first;
      if (edge.isDestructiveAction) {
        // Slid away at the fling's speed, then run.
        _spring(
          _offset,
          start ? _width : -_width,
          velocity: v,
        ).whenComplete(edge.onPressed);
        _open = false;
        widget.controller?._set(false);
      } else {
        close();
        edge.onPressed();
      }
      return;
    }
    final outward = start ? v > 300 : v < -300;
    final inward = start ? v < -300 : v > 300;
    if (outward || (!inward && x.abs() >= rest * widget.openFraction)) {
      _settle(start ? rest : -rest, velocity: v);
    } else {
      _settle(0, velocity: v);
    }
  }

  bool _armed(double x) =>
      widget.fullSwipe &&
      _width > 0 &&
      x.abs() >= _width * widget.fullSwipeFraction &&
      x.abs() > _rest(x > 0);

  KeyEventResult _key(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent || isShortcutHeld) {
      return KeyEventResult.ignored;
    }
    final key = event.logicalKey;
    final toStart = _rtl
        ? LogicalKeyboardKey.arrowRight
        : LogicalKeyboardKey.arrowLeft;
    final toEnd = _rtl
        ? LogicalKeyboardKey.arrowLeft
        : LogicalKeyboardKey.arrowRight;
    if (key == LogicalKeyboardKey.escape && _offset.value != 0) {
      final inside = _actionsScope.hasFocus;
      close();
      if (inside) _focusRow();
      return KeyEventResult.handled;
    }
    if (_actionsScope.hasFocus) return KeyEventResult.ignored;
    if (key == toStart && widget.endActions.isNotEmpty) {
      _openSide(false, focus: true);
      return KeyEventResult.handled;
    }
    if (key == toEnd && widget.startActions.isNotEmpty) {
      _openSide(true, focus: true);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  Widget _actions(bool start, double x) {
    final actions = start ? widget.startActions : widget.endActions;
    final shown = start ? x > 0 : x < 0;
    final reveal = _rest(start) == 0 ? 0.0 : x.abs() / _rest(start);
    final armed = shown && _armed(x);
    final n = actions.length;
    // The edge action widens to four shares as it arms; the innermost runs
    // on under the row by the underlap.
    final shares = n + 3 * _arm.value;
    Widget slot(int i, RawSwipeAction a) => RawButton(
      onPressed: () => _run(a),
      mouseCursor: widget.mouseCursor,
      semanticLabel: a.label,
      excludeSemantics: true,
      builder: (context, states, _) => widget.actionBuilder(
        context,
        a,
        RawSwipeActionDetails(
          states: states,
          reveal: reveal,
          armed: armed && i == 0,
          index: i,
          count: n,
          underlap: i == n - 1 ? widget.underlap : 0,
        ),
      ),
    );
    final row = Row(
      children: [
        for (final (i, a) in actions.indexed)
          if (i == n - 1)
            Expanded(child: slot(i, a))
          else
            SizedBox(
              width: x.abs() * (i == 0 ? 1 + 3 * _arm.value : 1) / shares,
              child: slot(i, a),
            ),
      ],
    );
    // The first action sits at the row's edge: reverse the end side.
    return Focus(
      focusNode: _actionsScope,
      includeSemantics: false,
      child: Directionality(
        textDirection: start == !_rtl ? TextDirection.ltr : TextDirection.rtl,
        child: row,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final rtl = _rtl;
    final all = [...widget.startActions, ...widget.endActions];
    // The actions on the row's own node (see RawSwipeActionsSemantics); a
    // control in the row keeps its node, and the actions behind it, when
    // open, are nodes of their own.
    final actions = {
      for (final a in all) CustomSemanticsAction(label: a.label): a.onPressed,
    };
    final row = RawRowActions(actions: actions, child: widget.child);
    return Focus(
      focusNode: _row,
      includeSemantics: false,
      onKeyEvent: _key,
      // The swipe, and the tap that closes an open row, are the pointer's: a
      // screen reader takes the actions from the row's custom actions, so
      // neither gesture adds an unlabelled node.
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        excludeFromSemantics: true,
        onHorizontalDragStart: _dragStart,
        onHorizontalDragUpdate: _dragUpdate,
        onHorizontalDragEnd: _dragEnd,
        onHorizontalDragCancel: () => _dragging = false,
        child: _finger.listen(
          AnimatedBuilder(
            animation: Listenable.merge([_offset, _arm]),
            builder: (context, child) {
              final x = _offset.value;
              final dx = rtl ? -x : x;
              final behind = x == 0
                  ? null
                  : Positioned(
                      top: 0,
                      bottom: 0,
                      left: dx > 0 ? 0 : null,
                      right: dx < 0 ? 0 : null,
                      width: x.abs() + widget.underlap,
                      // Cut where the row uncovers them, at the strip's
                      // start and end only: an action's shadow still
                      // reaches past the row's top and bottom.
                      child: ClipRect(
                        clipper: const _AlongTheSwipe(),
                        child: _actions(x > 0, x),
                      ),
                    );
              // The row covers the whole area, so its visible strip
              // takes the tap that closes it. Off its rest it is cut at
              // its start and end, as the strip is: its words never run
              // past the row onto what stands beside it (a well's wall,
              // a card's padding), and a shadow still reaches past its
              // top and bottom. At rest nothing is cut, so a focus ring
              // round the row shows whole.
              return ClipRect(
                clipper: const _AlongTheSwipe(),
                clipBehavior: x == 0 ? Clip.none : Clip.hardEdge,
                child: Stack(
                  fit: StackFit.passthrough,
                  children: [
                    ?behind,
                    Transform.translate(
                      offset: Offset(dx, 0),
                      // While open, the row is one target that closes it,
                      // and the pointer says so.
                      child: MouseRegion(
                        cursor: x == 0
                            ? MouseCursor.defer
                            : widget.mouseCursor == null
                            ? SystemMouseCursors.click
                            : WidgetStateProperty.resolveAs<MouseCursor>(
                                widget.mouseCursor!,
                                const {WidgetState.hovered},
                              ),
                        opaque: x != 0,
                        child: GestureDetector(
                          behavior: HitTestBehavior.translucent,
                          excludeFromSemantics: true,
                          onTap: x != 0 ? close : null,
                          child: AbsorbPointer(
                            absorbing: x != 0,
                            // Open, the actions' own buttons are there.
                            child: RawWebSemanticsActions(
                              actions: x == 0 ? actions : const {},
                              child: child!,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
            child: row,
          ),
        ),
      ),
    );
  }
}

// The uncovered strip's clip, and a slid row's: at its start and end only,
// open above and below by its own height, more than any shadow an action
// casts. Its
// approximate rect is the clip itself, so a reader of the paint clip (the
// clipped-shadow check) sees where it cuts.
/// Offers what a row does to a screen reader: the actions that a swipe shows, or
/// the menu of a row that can be held.
///
/// They are on the row's own node: on its button when that is all there is in
/// the row, or at least half of it, else on the row's texts. So the row, or a
/// card or a button, stays one thing to hear, with its name and its tap.
/// [RawSwipeActions] does this by itself; use it for a swipe or a menu of your
/// own. With one [RawRowActions] in another the row has the actions of both.
///
/// ```dart
/// RawRowActions(
///   onLongPress: () => debugPrint('the menu opens'),
///   onLongPressHint: 'Show menu',
///   actions: {
///     const CustomSemanticsAction(label: 'Copy'): () => debugPrint('copied'),
///   },
///   child: RawButton(
///     onPressed: () => debugPrint('opened'),
///     builder: (context, states, child) => child!,
///     child: const Text('Canal path'),
///   ),
/// )
/// ```
///
/// It only adds to what a screen reader can do. The gesture itself is yours.
/// VoiceOver on iOS has no long press, so a menu's rows belong in [actions] too.
///
/// {@category Controls}
class RawRowActions extends StatelessWidget {
  /// Offers [actions] and [onLongPress] on the row in [child].
  const RawRowActions({
    super.key,
    this.actions = const {},
    this.onLongPress,
    this.onLongPressHint,
    required this.child,
  });

  /// The actions, each with a label. Empty offers none.
  final Map<CustomSemanticsAction, VoidCallback> actions;

  /// What a long press by a screen reader does. A button that has a long press
  /// of its own keeps that.
  final VoidCallback? onLongPress;

  /// What a screen reader says that the long press does, such as "Show menu".
  /// Android says it.
  final String? onLongPressHint;

  /// The row.
  final Widget child;

  @override
  Widget build(BuildContext context) => RowActions(
    actions: actions,
    onLongPress: onLongPress,
    onLongPressHint: onLongPressHint,
    child: child,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        IterableProperty<String?>('actions', [
          for (final action in actions.keys) action.label,
        ], ifEmpty: null),
      )
      ..add(ObjectFlagProperty<VoidCallback>.has('onLongPress', onLongPress))
      ..add(
        StringProperty('onLongPressHint', onLongPressHint, defaultValue: null),
      );
  }
}

/// Offers the actions of a [RawSwipeActions] to a screen reader, for a row that
/// has a `Semantics(container: true)`. Other rows don't need it. It offers
/// those of a [RawRowActions] too.
///
/// Put it in that `Semantics`, round the whole content of the row.
///
/// ```dart
/// RawSwipeActions(
///   endActions: [RawSwipeAction(label: 'Delete', onPressed: () {})],
///   actionBuilder: (context, action, details) => Text(action.label),
///   child: Semantics(
///     container: true,
///     button: true,
///     onTap: () {},
///     child: const RawSwipeActionsSemantics(child: Text('Message')),
///   ),
/// )
/// ```
///
/// {@category Controls}
class RawSwipeActionsSemantics extends StatelessWidget {
  /// Offers the row's actions on the `Semantics` round it.
  const RawSwipeActionsSemantics({super.key, required this.child});

  /// The content of the row.
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      RowActionsScope.isIn(context) ? RowActionsTarget(child: child) : child;
}

class _AlongTheSwipe extends CustomClipper<Rect> {
  const _AlongTheSwipe();

  @override
  Rect getClip(Size size) =>
      Rect.fromLTRB(0, -size.height, size.width, 2 * size.height);

  @override
  Rect getApproximateClipRect(Size size) => getClip(size);

  @override
  bool shouldReclip(_AlongTheSwipe oldClipper) => false;
}
