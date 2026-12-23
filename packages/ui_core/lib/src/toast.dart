/// Toasts, headless: a queue with stacking, per-toast timers that pause on
/// hover and focus, swipe and Escape to dismiss, a key that jumps focus to the
/// newest toast and back, and a live-region announcement. The design system
/// paints each toast from a [RawToastDetails].
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'internal/kept_clear.dart';
import 'internal/panes.dart';
import 'localizations.dart';
import 'motion.dart';

/// Why a toast left.
///
/// {@category Overlays & routes}
enum RawToastClosedReason {
  /// Its time ran out.
  timeout,

  /// Its action ran.
  action,

  /// It was dismissed: its close control, Escape, a screen reader's dismiss
  /// or [RawToasterState.dismiss].
  dismissed,

  /// It was swiped away.
  swiped,

  /// [RawToasterState.clear] removed it, shown or waiting.
  cleared,
}

/// What a toast says and does. The design system reads the fields it paints;
/// [data] carries anything else it needs (a tone, an icon).
///
/// {@category Overlays & routes}
@immutable
class RawToast {
  /// A toast reading [message].
  const RawToast({
    required this.message,
    this.title,
    this.actionLabel,
    this.onAction,
    this.duration = const Duration(seconds: 4),
    this.id,
    this.data,
    this.titleWidget,
    this.messageWidget,
    this.actionWidget,
  });

  /// The text, and what a screen reader announces.
  final String message;

  /// A heading above [message], when it has one.
  final String? title;

  /// The action's label ("Undo"), when it has one.
  final String? actionLabel;

  /// What the design system paints in place of [title]; null: [title].
  final Widget? titleWidget;

  /// What the design system paints in place of [message] (text with a link, a
  /// progress bar); null: [message]. [message] stays what a screen reader
  /// announces.
  final Widget? messageWidget;

  /// What the design system paints in place of [actionLabel]; null:
  /// [actionLabel]. [actionLabel] stays the action's name: a toast has an
  /// action while it has [actionLabel] and [onAction].
  final Widget? actionWidget;

  /// What the action does. The toast closes after it runs.
  final VoidCallback? onAction;

  /// How long it stays once shown, while not paused. Null: until dismissed.
  /// A toast with an action stays until dismissed while a screen reader
  /// runs ([MediaQueryData.accessibleNavigation], which the web turns on
  /// with its semantics), as Material's does; one without an action still
  /// leaves after its time.
  final Duration? duration;

  /// Showing a toast with the [id] of one already shown or waiting replaces
  /// it in place, its time restarted.
  final Object? id;

  /// Anything else the design system paints from.
  final Object? data;

  /// Whether it carries an action.
  bool get hasAction => actionLabel != null && onAction != null;
}

/// A shown or waiting toast, as [RawToasterState.show] returns it.
///
/// {@category Overlays & routes}
class RawToastController {
  RawToastController._(this._record);

  final _ToastRecord _record;

  /// The toast's id: its own [RawToast.id], or one the toaster made.
  Object get id => _record.id;

  /// Completes with why the toast left.
  Future<RawToastClosedReason> get closed => _record.completer.future;

  /// Dismisses it, shown or waiting.
  void dismiss() =>
      _record.owner?._close(_record, RawToastClosedReason.dismissed);
}

/// What the design system's [RawToaster.toastBuilder] paints one toast from.
///
/// {@category Overlays & routes}
@immutable
class RawToastDetails {
  /// The details of [toast]; the toaster makes these.
  const RawToastDetails({
    required this.toast,
    required this.index,
    required this.count,
    required this.animation,
    required this.remaining,
    required this.paused,
    required this.exiting,
    required this.focused,
    required this.dismiss,
    required this.runAction,
  });

  /// The toast to paint: what it says and does.
  final RawToast toast;

  /// Its place among the shown toasts, oldest first (0).
  final int index;

  /// How many toasts are shown.
  final int count;

  /// 0 to 1 as it enters, 1 to 0 as it leaves; on a spring, so it can
  /// overshoot 1 (never under Reduce Motion): clamp it before an
  /// `Opacity`, which asserts outside 0 to 1. A swiped toast goes to 0 as
  /// its slot closes, so a stack that places toasts by it moves the others
  /// up with it.
  final Animation<double> animation;

  /// The share of its time left, 1 to 0, in steps of a tenth of a second; stays
  /// at 1 for a toast without a time. A design system that draws it as a bar
  /// smooths it itself.
  final ValueListenable<double> remaining;

  /// Whether its time is paused (hover, focus, a modal route over the page,
  /// or a screen reader holding an action toast).
  final bool paused;

  /// Whether it is leaving (timed out, dismissed, acted on, or swiped
  /// away).
  final bool exiting;

  /// Whether the keyboard moved focus to it ([RawToaster.focusShortcut]),
  /// for its focus ring.
  final bool focused;

  /// Dismisses it: for its close control.
  final VoidCallback dismiss;

  /// Runs its action and closes it; null when it has none.
  final VoidCallback? runAction;

  /// Whether it is the newest shown.
  bool get isNewest => index == count - 1;
}

/// Paints one toast.
///
/// {@category Overlays & routes}
typedef RawToastBuilder = Widget Function(
  BuildContext context,
  RawToastDetails details,
);

/// Lays out the shown toasts, oldest first.
///
/// {@category Overlays & routes}
typedef RawToastStackBuilder = Widget Function(
  BuildContext context,
  List<Widget> toasts,
);

/// Hosts toasts over [child]: put it above the app's navigator
/// (`WidgetsApp.builder`), then call [RawToaster.of] and
/// [RawToasterState.show] from anywhere below.
///
/// At most [maxVisible] show at once, oldest first; the rest wait their turn
/// in order. Each shown toast's time runs only while the stack is neither
/// hovered (a pointer moved onto it; one it rises under, resting on the key
/// just pressed, does not count) nor holding focus. [focusShortcut] (F6)
/// moves focus to the newest toast; Escape there dismisses it and focus goes
/// back where it was.
///
/// While a modal route stands over the page (a dialog, a sheet, a menu that
/// blocks: any route that is not opaque, on the navigator below or one in
/// it), the toasts step aside, as a snackbar goes under a dialog's barrier:
/// they fade out, take no pointer, focus or screen reader, and their time
/// waits; as the route closes they come back with the time they had left.
/// A toast raised meanwhile waits under the same rule, so an action toast's
/// Undo is there when the page is again. The route is the one holding the
/// focus, which a route takes as it opens; a popover over the page (no
/// route), or a page pushed over it, leaves the toasts as they are, and so
/// does the route a toaster itself stands in.
///
/// At a desk a pane can hold a toaster of its own, as Material scopes a
/// `ScaffoldMessenger` round a pane: round a list/detail's detail, its
/// toasts stand in that pane, centred on it and above the parts it keeps
/// clear ([RawToasterKeepClear] keeps a part clear of the nearest toaster),
/// rather than centred on the window over both panes. [RawToaster.of] from
/// inside the pane finds the pane's; the rest of the app keeps the app's,
/// which the pane's kept parts do not lift.
///
/// ```dart
/// RawToaster(
///   toastBuilder: (context, details) => Text(details.toast.message),
///   child: const SizedBox(),
/// )
/// ```
///
/// {@category Overlays & routes}
class RawToaster extends StatefulWidget {
  /// A toaster over [child].
  const RawToaster({
    super.key,
    required this.child,
    required this.toastBuilder,
    this.stackBuilder,
    this.maxVisible = 3,
    this.alignment = AlignmentDirectional.bottomCenter,
    this.padding = const EdgeInsets.all(16),
    this.constraints = const BoxConstraints(maxWidth: 560),
    this.pauseOnHover = true,
    this.pauseOnFocus = true,
    this.swipeDirection = DismissDirection.horizontal,
    this.focusShortcut = const SingleActivator(LogicalKeyboardKey.f6),
    this.motion,
    @Deprecated(
      'Use motion: RawMotion.spring(dampingRatio: ..., stiffness: ...). This was deprecated in ui_core 3.1.0.',
    )
    this.dampingRatio = 1,
    @Deprecated(
      'Use motion: RawMotion.spring(dampingRatio: ..., stiffness: ...). This was deprecated in ui_core 3.1.0.',
    )
    this.stiffness = 700,
    this.regionLabel,
  }) : assert(dampingRatio > 0 && stiffness > 0),
       assert(maxVisible > 0);

  /// The app the toasts float over.
  final Widget child;

  /// Paints one toast.
  final RawToastBuilder toastBuilder;

  /// Lays out the shown toasts; null stacks them in a column, oldest first.
  final RawToastStackBuilder? stackBuilder;

  /// How many show at once; 1 is a snackbar's queue.
  final int maxVisible;

  /// Where the stack sits.
  final AlignmentGeometry alignment;

  /// Space between the stack and the screen's edge (inside the safe area),
  /// or a bar along that edge that a [RawToasterKeepClear] keeps clear.
  final EdgeInsetsGeometry padding;

  /// The stack's size limits.
  final BoxConstraints constraints;

  /// Whether a pointer moved over the stack pauses every shown toast's time.
  final bool pauseOnHover;

  /// Whether focus in the stack pauses every shown toast's time.
  final bool pauseOnFocus;

  /// Which way a toast swipes away; [DismissDirection.none] turns it off.
  final DismissDirection swipeDirection;

  /// The key that moves focus to the newest toast; null for none.
  final ShortcutActivator? focusShortcut;

  /// How a toast comes and goes: a spring ([RawMotion.spring]); a timed token
  /// or [RawMotion.none] runs as [RawMotionPolicy.springOf] gives it. Null:
  /// `RawMotion.spring(dampingRatio: 1, stiffness: 700)`, or the deprecated
  /// [dampingRatio] and [stiffness] when given.
  final RawMotion? motion;

  /// The presence spring's damping ratio (ζ); critically damped under
  /// Reduce Motion ([RawMotionPolicy]).
  /// Deprecated: [motion] holds it.
  @Deprecated(
    'Use motion: RawMotion.spring(dampingRatio: ..., stiffness: ...). This was deprecated in ui_core 3.1.0.',
  )
  final double dampingRatio;

  /// The presence spring's stiffness (k).
  /// Deprecated: [motion] holds it.
  @Deprecated(
    'Use motion: RawMotion.spring(dampingRatio: ..., stiffness: ...). This was deprecated in ui_core 3.1.0.',
  )
  final double stiffness;

  RawMotion get _token =>
      motion ??
      RawMotion.spring(dampingRatio: dampingRatio, stiffness: stiffness);

  /// What a screen reader calls the stack while it holds a toast; an empty
  /// stack is silent, so no screen stops on it. Null:
  /// [RawWidgetsLocalizations.toasterRegionLabel].
  final String? regionLabel;

  /// The nearest toaster's state.
  static RawToasterState of(BuildContext context) {
    final state = maybeOf(context);
    assert(state != null, 'No RawToaster above this context.');
    return state!;
  }

  /// The nearest toaster's state, or null.
  static RawToasterState? maybeOf(BuildContext context) =>
      context.findAncestorStateOfType<RawToasterState>();

  @override
  State<RawToaster> createState() => RawToasterState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        ObjectFlagProperty<RawToastBuilder>.has('toastBuilder', toastBuilder),
      )
      ..add(
        ObjectFlagProperty<RawToastStackBuilder>.has(
          'stackBuilder',
          stackBuilder,
        ),
      )
      ..add(IntProperty('maxVisible', maxVisible, defaultValue: 3))
      ..add(
        DiagnosticsProperty<AlignmentGeometry>(
          'alignment',
          alignment,
          defaultValue: AlignmentDirectional.bottomCenter,
        ),
      )
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'padding',
          padding,
          defaultValue: const EdgeInsets.all(16),
        ),
      )
      ..add(
        DiagnosticsProperty<BoxConstraints>(
          'constraints',
          constraints,
          defaultValue: const BoxConstraints(maxWidth: 560),
        ),
      )
      ..add(
        FlagProperty(
          'pauseOnHover',
          value: pauseOnHover,
          ifFalse: 'pauseOnHover: false',
          defaultValue: true,
        ),
      )
      ..add(
        FlagProperty(
          'pauseOnFocus',
          value: pauseOnFocus,
          ifFalse: 'pauseOnFocus: false',
          defaultValue: true,
        ),
      )
      ..add(
        DiagnosticsProperty<DismissDirection>(
          'swipeDirection',
          swipeDirection,
          defaultValue: DismissDirection.horizontal,
        ),
      )
      ..add(
        DiagnosticsProperty<ShortcutActivator>(
          'focusShortcut',
          focusShortcut,
          defaultValue: const SingleActivator(LogicalKeyboardKey.f6),
        ),
      )
      ..add(
        DiagnosticsProperty<RawMotion>('motion', motion, defaultValue: null),
      )
      ..add(DoubleProperty('dampingRatio', dampingRatio, defaultValue: 1))
      ..add(DoubleProperty('stiffness', stiffness, defaultValue: 700))
      ..add(StringProperty('regionLabel', regionLabel, defaultValue: null));
  }
}

// How finely a toast's time is counted.
const _tick = Duration(milliseconds: 100);

class _ToastRecord {
  _ToastRecord(this.id, this.toast, this.owner);

  final Object id;
  RawToast toast;
  RawToasterState? owner;
  final completer = Completer<RawToastClosedReason>();
  final focusNode = FocusNode(debugLabel: 'RawToast');
  AnimationController? presence;
  // The clock: a periodic tick while it runs, counted into [elapsed]. Not a
  // Ticker, which would draw a frame every vsync for the whole duration,
  // and not a stopwatch, which a test's fake clock cannot drive.
  Timer? ticker;
  Duration elapsed = Duration.zero;
  final remaining = ValueNotifier<double>(1);
  bool shown = false;
  bool exiting = false;
  // Swiped out and its slot closing; it leaves when the slot has.
  bool swiped = false;
  bool focused = false;

  void dispose() {
    ticker?.cancel();
    presence?.dispose();
    remaining.dispose();
    focusNode.dispose();
  }
}

class _JumpToToastIntent extends Intent {
  const _JumpToToastIntent();
}

/// The state of a [RawToaster]: show and dismiss toasts through it.
///
/// {@category Overlays & routes}
class RawToasterState extends State<RawToaster> with TickerProviderStateMixin {
  final List<_ToastRecord> _shown = [];
  final List<_ToastRecord> _waiting = [];
  int _nextId = 0;
  bool _hovered = false;
  FocusNode? _returnFocus;
  // The F6 cycle the toaster's toasts are a pane of.
  final GlobalKey<PaneCycleState> _cycle = GlobalKey();

  // Where the parts kept clear stand in the toaster ([RawToasterKeepClear]),
  // each part's rect in a box [_keptSize] large, and the bands they keep
  // clear along its edges ([_keptBands]); [_area] carries the top and bottom
  // bands to the surfaces opened below.
  final Map<Object, _KeptPart> _kept = {};
  Size _keptSize = Size.zero;
  EdgeInsets _clear = EdgeInsets.zero;
  // The parts kept clear that join no band and reach neither edge (a page's
  // foot that follows a short body), which the toasts step over only where
  // their place would cover one ([_ToastPlace]).
  List<Rect> _floating = const [];
  final KeptClear _area = KeptClear();

  void _keepClear(Object part, _KeptPart kept, RenderBox area) {
    _area.box = area;
    if (_kept[part] == kept && _keptSize == area.size) return;
    _kept[part] = kept;
    _keptSize = area.size;
    _clearChanged();
  }

  void _letGo(Object part) {
    if (_kept.remove(part) != null) _clearChanged();
  }

  void _clearChanged() {
    final parts = _kept.values.toList();
    final clear = _keptBands(parts, _keptSize);
    final floating = _floatingParts(parts, _keptSize);
    final navigation = _keptBands(parts, _keptSize, navigation: true);
    _area.update(top: navigation.top, bottom: navigation.bottom);
    if (clear == _clear && listEquals(floating, _floating)) return;
    _clear = clear;
    _floating = floating;
    // With nothing shown, the next toast's build reads it.
    if (!mounted || (_shown.isEmpty && _waiting.isEmpty)) return;
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() {});
      });
    } else {
      setState(() {});
    }
  }

  /// How many toasts are shown, leaving ones included.
  int get shownCount => _shown.length;

  /// How many toasts wait for a place.
  int get waitingCount => _waiting.length;

  /// Whether the shown toasts' time is paused: a pointer over them, focus
  /// in them, or a modal route over the page, which puts them aside.
  bool get paused =>
      _aside ||
      (widget.pauseOnHover && _hovered) ||
      (widget.pauseOnFocus && _shown.any((r) => r.focusNode.hasFocus));

  // The modal route standing over the page (a dialog, a sheet, a menu that
  // blocks), read from the focus it holds; while it stands, the toasts step
  // aside ([_aside]) and [_standing] fades them out.
  ModalRoute<Object?>? _modal;
  ModalRoute<Object?>? _ownRoute;
  bool _aside = false;
  late final AnimationController _standing = AnimationController(
    vsync: this,
    duration: _asideDuration,
    value: 1,
  );
  static const _asideDuration = Duration(milliseconds: 200);

  @override
  void initState() {
    super.initState();
    FocusManager.instance.addListener(_focusMoved);
  }

  // Focus moved anywhere in the app. Flutter tells the parts a focus leaves
  // only while the focused node stays in the tree: a focused key leaving
  // with its toast, or rebuilt by the look (the web's semantics focus the
  // key a click lands on), told the stack nothing, and every later toast
  // waited for good. So focus is read from where it is now.
  void _focusMoved() {
    if (!mounted) return;
    var moved = false;
    for (final record in _shown) {
      final focused = record.focusNode.hasFocus;
      if (record.focused == focused) continue;
      record.focused = focused;
      moved = true;
    }
    if (moved) setState(() {});
    _readModal();
    _syncTimers();
  }

  // A route takes the focus as it opens and gives it back as it closes, so
  // the route holding it says what stands over the page: one that is not
  // opaque (it shows the page under its barrier) is modal. Focus outside
  // every route (an app's menu bar above the navigator) keeps the last
  // reading while that route stands.
  void _readModal() {
    final route = _routeOf(FocusManager.instance.primaryFocus);
    if (route != null) {
      _modal = !route.opaque && route != _ownRoute ? route : null;
    } else if (_modal?.isActive == false) {
      _modal = null;
    }
    _stepAside(_modal != null);
  }

  ModalRoute<Object?>? _routeOf(FocusNode? node) {
    final scope = node is FocusScopeNode ? node : node?.enclosingScope;
    final context = scope?.context;
    if (context == null || !context.mounted) return null;
    return ModalRoute.of(context);
  }

  // The toasts step aside while a modal route stands, and come back as it
  // leaves.
  void _stepAside(bool aside) {
    if (aside == _aside) return;
    _aside = aside;
    if (rawReduceMotionOf(context)) {
      _standing.value = aside ? 0 : 1;
    } else if (aside) {
      _standing.reverse();
    } else {
      _standing.forward();
    }
    setState(() {});
    _syncTimers();
  }

  /// Shows [toast], or queues it while [RawToaster.maxVisible] are shown.
  /// A toast whose [RawToast.id] matches one shown or waiting replaces
  /// that one in place.
  RawToastController show(RawToast toast) {
    final id = toast.id;
    if (id != null) {
      for (final record in [..._shown, ..._waiting]) {
        if (record.id == id && !record.exiting) {
          setState(() => record.toast = toast);
          if (record.shown) _restartTimer(record);
          return RawToastController._(record);
        }
      }
    }
    final record = _ToastRecord(id ?? _ToastId(_nextId++), toast, this);
    _waiting.add(record);
    _promote();
    return RawToastController._(record);
  }

  /// Dismisses the toast with [id], shown or waiting.
  void dismiss(Object id) {
    for (final record in [..._shown, ..._waiting]) {
      if (record.id == id) _close(record, RawToastClosedReason.dismissed);
    }
  }

  /// Removes every toast, shown and waiting.
  void clear() {
    for (final record in [..._waiting]) {
      _close(record, RawToastClosedReason.cleared);
    }
    for (final record in [..._shown]) {
      _close(record, RawToastClosedReason.cleared);
    }
  }

  void _promote() {
    if (!mounted) return;
    var changed = false;
    // A leaving toast keeps its place until it is gone.
    while (_waiting.isNotEmpty && _shown.length < widget.maxVisible) {
      final record = _waiting.removeAt(0);
      record.presence = AnimationController.unbounded(vsync: this);
      record.shown = true;
      _shown.add(record);
      record.presence!.springTo(1, _spring());
      _restartTimer(record);
      changed = true;
    }
    if (!changed) return;
    _remeasure();
    setState(() {});
  }

  // Reads where each kept part stands now, before a toast shows: a part that
  // moved with no layout or paint of its own (its page in a repaint boundary
  // under a transform) still says where it stood.
  void _remeasure() {
    final phase = SchedulerBinding.instance.schedulerPhase;
    if (phase == SchedulerPhase.persistentCallbacks) return;
    for (final part in _kept.keys.toList()) {
      if (part is _RenderKeepClear) part._report();
    }
  }

  SpringDescription _spring() =>
      RawMotionPolicy.of(context).springOf(widget._token);

  bool _held(_ToastRecord record) {
    final duration = record.toast.duration;
    if (duration == null) return true;
    final reader = MediaQuery.maybeAccessibleNavigationOf(context) ?? false;
    return reader && record.toast.hasAction;
  }

  void _restartTimer(_ToastRecord record) {
    record.ticker?.cancel();
    record.ticker = null;
    record.elapsed = Duration.zero;
    record.remaining.value = 1;
    _runTimer(record);
  }

  void _runTimer(_ToastRecord record) {
    if (!record.shown ||
        record.exiting ||
        record.swiped ||
        paused ||
        _held(record)) {
      record.ticker?.cancel();
      record.ticker = null;
      return;
    }
    record.ticker ??= Timer.periodic(_tick, (_) => _onTick(record));
  }

  void _onTick(_ToastRecord record) {
    final duration = record.toast.duration;
    if (duration == null || record.exiting) return;
    record.elapsed += _tick;
    final left = 1 - record.elapsed.inMicroseconds / duration.inMicroseconds;
    record.remaining.value = left.clamp(0.0, 1.0);
    if (record.elapsed >= duration) {
      record.ticker?.cancel();
      record.ticker = null;
      _close(record, RawToastClosedReason.timeout);
    }
  }

  void _syncTimers() {
    for (final record in _shown) {
      _runTimer(record);
    }
  }

  void _close(_ToastRecord record, RawToastClosedReason reason) {
    if (record.completer.isCompleted) return;
    record.completer.complete(reason);
    if (_waiting.remove(record)) {
      record.owner = null;
      record.dispose();
      return;
    }
    if (!_shown.contains(record) || !mounted) return;
    final hadFocus = record.focusNode.hasFocus;
    record.exiting = true;
    record.ticker?.cancel();
    record.ticker = null;
    if (reason == RawToastClosedReason.swiped) {
      // A dismissed Dismissible must leave the tree in this frame.
      _remove(record);
    } else {
      setState(() {});
      record.presence!.springTo(0, _spring()).whenComplete(() {
        if (mounted && _shown.contains(record)) _remove(record);
      });
    }
    if (hadFocus) _restoreFocus();
  }

  // Its swipe has carried it out, and its slot starts to close: it leaves
  // as any toast does, its animation going to 0 as the slot closes.
  void _swipedOut(_ToastRecord record) {
    if (record.exiting || record.swiped) return;
    record.ticker?.cancel();
    record.ticker = null;
    setState(() => record.swiped = true);
    record.presence!.animateTo(
      0,
      duration: rawReduceMotionOf(context) ? Duration.zero : _swipeResize,
      curve: _swipeResizeCurve,
    );
  }

  // Dismissible's own: its slot closes over this, on this curve.
  static const _swipeResize = Duration(milliseconds: 300);
  static const _swipeResizeCurve = Interval(0.4, 1, curve: Curves.ease);

  void _remove(_ToastRecord record) {
    setState(() => _shown.remove(record));
    record.owner = null;
    // Disposed after this frame: its presence may still be read.
    WidgetsBinding.instance.addPostFrameCallback((_) => record.dispose());
    _promote();
  }

  void _restoreFocus() {
    final target = _returnFocus;
    _returnFocus = null;
    if (target != null && target.context != null && target.canRequestFocus) {
      target.requestFocus();
    } else {
      FocusManager.instance.primaryFocus?.unfocus();
    }
  }

  Object? _jump(_JumpToToastIntent intent) {
    // With other panes about (a shell's), F6 cycles through them all.
    final cycle = _cycle.currentState;
    if (cycle != null && cycle.cycles) {
      cycle.move(forward: true);
      return null;
    }
    _focusNewest();
    return null;
  }

  // Focuses the newest toast, remembering where focus was; false with none.
  bool _focusNewest() {
    if (_aside) return false;
    final live = _shown.where((r) => !r.exiting).toList();
    if (live.isEmpty) return false;
    final current = FocusManager.instance.primaryFocus;
    final inside = live.any((r) => r.focusNode.hasFocus);
    if (!inside) _returnFocus = current;
    live.last.focusNode.requestFocus();
    return true;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // The route the toaster stands in, if any, is not over it.
    _ownRoute = ModalRoute.of(context);
    // A screen reader turning on or off holds or frees action toasts.
    _syncTimers();
  }

  @override
  void didUpdateWidget(RawToaster oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncTimers();
    if (widget.maxVisible != oldWidget.maxVisible) _promote();
  }

  @override
  void dispose() {
    FocusManager.instance.removeListener(_focusMoved);
    _standing.dispose();
    for (final record in [..._shown, ..._waiting]) {
      if (!record.completer.isCompleted) {
        record.completer.complete(RawToastClosedReason.cleared);
      }
      record.dispose();
    }
    _area.dispose();
    super.dispose();
  }

  Widget _toast(BuildContext context, _ToastRecord record, int index) {
    final toast = record.toast;
    VoidCallback? action;
    if (toast.hasAction) {
      action = () {
        if (record.exiting) return;
        toast.onAction!();
        _close(record, RawToastClosedReason.action);
      };
    }
    final details = RawToastDetails(
      toast: toast,
      index: index,
      count: _shown.length,
      animation: record.presence!,
      remaining: record.remaining,
      paused: paused || _held(record),
      exiting: record.exiting || record.swiped,
      focused: record.focused,
      dismiss: () => _close(record, RawToastClosedReason.dismissed),
      runAction: action,
    );
    Widget face = Semantics(
      container: true,
      liveRegion: true,
      onDismiss: record.exiting
          ? null
          : () => _close(record, RawToastClosedReason.dismissed),
      child: widget.toastBuilder(context, details),
    );
    face = Focus(
      focusNode: record.focusNode,
      onKeyEvent: (node, event) {
        if (event is KeyDownEvent &&
            event.logicalKey == LogicalKeyboardKey.escape) {
          _close(record, RawToastClosedReason.dismissed);
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;
      },
      child: face,
    );
    if (record.exiting) {
      face = IgnorePointer(child: ExcludeFocus(child: face));
    }
    if (widget.swipeDirection != DismissDirection.none && !record.exiting) {
      face = Dismissible(
        key: ValueKey<Object>(record.id),
        direction: widget.swipeDirection,
        confirmDismiss: (_) async {
          _swipedOut(record);
          return true;
        },
        onDismissed: (_) => _close(record, RawToastClosedReason.swiped),
        child: face,
      );
    }
    return KeyedSubtree(key: ObjectKey(record), child: face);
  }

  @override
  Widget build(BuildContext context) {
    final toasts = [
      for (var i = 0; i < _shown.length; i++) _toast(context, _shown[i], i),
    ];
    Widget stack =
        widget.stackBuilder?.call(context, toasts) ??
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: toasts,
        );
    stack = Semantics(
      container: true,
      explicitChildNodes: true,
      label: _shown.isEmpty
          ? null
          : widget.regionLabel ??
                RawWidgetsLocalizations.of(context).toasterRegionLabel,
      child: stack,
    );
    // A pointer moved over the stack pauses it, as Radix's toast viewport
    // pauses on a pointer's move: a toast that rises under a resting pointer
    // (on the key just pressed) is not hovered, and runs its time.
    stack = MouseRegion(
      onHover: (event) {
        // Not a finger's hover: the web sends one as a finger lifts, and no
        // exit follows it.
        if (_hovered || event.kind == PointerDeviceKind.touch) return;
        _hovered = true;
        setState(() {});
        _syncTimers();
      },
      onExit: (_) {
        _hovered = false;
        setState(() {});
        _syncTimers();
      },
      child: stack,
    );
    Widget app = KeptClearScope(area: _area, child: widget.child);
    final shortcut = widget.focusShortcut;
    if (shortcut != null) {
      app = Shortcuts(
        shortcuts: {shortcut: const _JumpToToastIntent()},
        // The keys alone: no semantics node of its own, which would merge the
        // nodes of what it holds (a heading and the text under it) into one.
        includeSemantics: false,
        child: Actions(
          actions: {
            _JumpToToastIntent: CallbackAction<_JumpToToastIntent>(
              onInvoke: _jump,
            ),
          },
          child: app,
        ),
      );
    }
    // Shown, the toasts are one of F6's panes, entered at the newest.
    stack = Pane(debugLabel: 'RawToaster', enter: _focusNewest, child: stack);
    // Under a modal route the toasts step aside: out of sight, out of reach
    // of a pointer, the focus and a screen reader, which hear the route.
    stack = FadeTransition(
      opacity: _standing,
      child: IgnorePointer(
        ignoring: _aside,
        child: ExcludeFocus(
          excluding: _aside,
          child: ExcludeSemantics(excluding: _aside, child: stack),
        ),
      ),
    );
    // Where the stack's box starts in the toaster, as the SafeArea and the
    // padding below inset it, so the parts kept clear (measured in the
    // toaster) read in the box's own space.
    final direction = Directionality.maybeOf(context);
    final view = MediaQuery.paddingOf(context);
    final padding = widget.padding.resolve(direction);
    final origin = Offset(
      math.max(view.left, _clear.left) + padding.left,
      math.max(view.top, _clear.top) + padding.top,
    );
    // The region stays mounted when empty: an unmounted MouseRegion never
    // reports its exit, and the next toast would wait out a stale hover.
    final toaster = Stack(
      children: [
        app,
        Positioned.fill(
          child: SafeArea(
            // A part kept clear takes the safe inset on its edge.
            minimum: _clear,
            child: Padding(
              padding: widget.padding,
              child: _ToastPlace(
                alignment: widget.alignment.resolve(direction),
                floating: [for (final r in _floating) r.shift(-origin)],
                padding: padding,
                child: ConstrainedBox(
                  constraints: widget.constraints,
                  child: stack,
                ),
              ),
            ),
          ),
        ),
      ],
    );
    // F6 and Shift+F6 cycle the panes: the toasts, and a shell's below.
    return PaneCycle(key: _cycle, child: toaster);
  }
}

/// The edge of a [RawToaster] a part kept clear stands along
/// ([RawToasterKeepClear.edge]).
///
/// {@category Overlays & routes}
enum RawKeepClearEdge {
  /// The top: the toasts stand below it.
  top,

  /// The bottom: the toasts stand above it.
  bottom,

  /// The start in reading order (the left in left-to-right text): the toasts
  /// stand beside it, centred on what is left.
  start,

  /// The end in reading order.
  end,
}

/// Keeps the nearest [RawToaster]'s toasts clear of [child]: a bar along
/// the bottom (a tab bar, a bottom app bar, a docked composer) keeps them
/// above it, and one along the top keeps them below it, as Material's
/// `Scaffold` keeps a snackbar above its bottom navigation bar. With an
/// [edge] it keeps them off that edge whatever it reaches: a rail or a
/// sidebar along the start keeps them beside it, so they centre on the page
/// rather than the window. It reads where [child] stands in the toaster each
/// frame it is laid out or painted, and while its route moves (a page
/// pushed over it, or popped back to it), so the toasts follow a bar that
/// springs in or away, and lets go as it leaves the tree. It lets go too
/// while tickers are off where it stands ([TickerMode]): on a route an
/// opaque one covers, as the [Overlay] turns them off there, and in a hidden
/// branch of a shell; it keeps clear again as they come back on. A route
/// under one that is not opaque (a dialog) keeps its bar in sight, and its
/// toasts clear of it.
///
/// Without an [edge], a part that stands on one kept clear along the bottom
/// (its bottom on that one's top, the two overlapping across), as a page's
/// foot stands on a status line or a tab bar, keeps the toasts above both,
/// as `Scaffold` keeps a snackbar above its footer buttons and those above
/// its bottom navigation bar; chains of bars and feet stack, and along the
/// top a part hanging under a kept top bar keeps top toasts below both. A
/// part that floats over the band with a gap, or reaches neither edge with
/// nothing kept under or over it (a page's foot that follows a short body),
/// keeps no band: the toasts keep their place at the edge, and stand over it
/// (or, along the top, under it) only where their place would cover it. A
/// part reaching both edges, or both bands, keeps nothing clear. The covered
/// edge takes the place of the screen's safe inset there (a bar takes that
/// inset itself); [RawToaster.padding] stays between the band and the toasts.
///
/// A surface opened over the page (a popover, a menu, a select's list)
/// prefers the side of its anchor where it stays clear of the shell's
/// navigation along the top and bottom: a calendar under a date field near a
/// phone's tab bar opens above the field when it fits there. Where neither
/// side holds it, it may cover the bar. A page's own foot or top bar kept
/// clear for the toasts is the page's: a surface opens over it as over the
/// rest of the page, and a sheet covers it. `RawAdaptiveShell` keeps its
/// bar clear along the bottom, its top header along the top and its rail or
/// sidebar along the start.
///
/// On a page of the shell, a part at the page's foot also rides on the bar
/// as the bar leaves or comes back.
///
/// ```dart
/// Column(
///   children: [
///     const Expanded(child: Text('Messages')),
///     RawToasterKeepClear(
///       child: SafeArea(
///         top: false,
///         child: SizedBox(height: 56, child: Text('Composer')),
///       ),
///     ),
///   ],
/// )
/// ```
///
/// {@category Overlays & routes}
class RawToasterKeepClear extends SingleChildRenderObjectWidget {
  /// Keeps the nearest toaster's toasts clear of [child].
  const RawToasterKeepClear({super.key, this.edge, super.child});

  /// The edge it stands along; null: the top or the bottom, read from where
  /// it stands.
  final RawKeepClearEdge? edge;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderKeepClear(
    RawToaster.maybeOf(context),
    TickerMode.valuesOf(context).enabled,
    edge,
    Directionality.maybeOf(context) ?? TextDirection.ltr,
    ModalRoute.of(context),
    KeptNavigationBar.of(context),
    BarOverPageScope.maybeOf(context),
  );

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderKeepClear)
      ..toaster = RawToaster.maybeOf(context)
      ..onstage = TickerMode.valuesOf(context).enabled
      ..edge = edge
      ..textDirection = Directionality.maybeOf(context) ?? TextDirection.ltr
      ..route = ModalRoute.of(context)
      ..navigationBar = KeptNavigationBar.of(context)
      ..over = BarOverPageScope.maybeOf(context);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      EnumProperty<RawKeepClearEdge>('edge', edge, defaultValue: null),
    );
  }
}

// The side of the toaster a part is kept along, resolved from its edge.
enum _Side { top, bottom, left, right }

@immutable
class _KeptPart {
  const _KeptPart(
    this.rect,
    this.side, {
    this.raised = false,
    this.navigationBar = false,
  });

  final Rect rect;

  // Null: read from where it stands.
  final _Side? side;

  // Whether it stands on a popup (a sheet's own foot), not on a page.
  final bool raised;

  // Whether it is the shell's navigation bar, the one part a sheet stands on.
  final bool navigationBar;

  @override
  bool operator ==(Object other) =>
      other is _KeptPart &&
      other.rect == rect &&
      other.side == side &&
      other.raised == raised &&
      other.navigationBar == navigationBar;

  @override
  int get hashCode => Object.hash(rect, side, raised, navigationBar);
}

class _RenderKeepClear extends RenderProxyBox {
  _RenderKeepClear(
    this._toaster,
    this._onstage,
    this._edge,
    this._textDirection,
    this._route,
    this._navigationBar,
    this._over,
  );

  RawToasterState? _toaster;
  set toaster(RawToasterState? value) {
    if (identical(value, _toaster)) return;
    _toaster?._letGo(this);
    _toaster = value;
    _measure();
  }

  // Whether tickers are on where it stands. Off, it is out of sight (on a
  // covered route, which may still be laid out as it rebuilds): it keeps
  // nothing clear.
  bool _onstage;
  set onstage(bool value) {
    if (value == _onstage) return;
    _onstage = value;
    if (value) {
      _measure();
    } else {
      _toaster?._letGo(this);
    }
  }

  RawKeepClearEdge? _edge;
  set edge(RawKeepClearEdge? value) {
    if (value == _edge) return;
    _edge = value;
    _measure();
  }

  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    _measure();
  }

  // Its route, whose transitions move it under a transform that may lay out
  // and paint nothing in it (a page sits in a repaint boundary).
  ModalRoute<Object?>? _route;
  set route(ModalRoute<Object?>? value) {
    if (identical(value, _route)) return;
    if (attached) _listen(_route, false);
    _route = value;
    if (attached) _listen(value, true);
  }

  // Whether it stands in the shell's navigation bar (KeptNavigationBar).
  bool _navigationBar;
  set navigationBar(bool value) {
    if (value == _navigationBar) return;
    _navigationBar = value;
    _measure();
  }

  // The shell's bar over the page it stands on. As the bar moves, a part at
  // the page's foot rides on it: a layer of its own is moved, and nothing in
  // the page is laid out or painted.
  BarOverPage? _over;
  set over(BarOverPage? value) {
    if (identical(value, _over)) return;
    if (attached) _over?.removeListener(_ride);
    final had = isRepaintBoundary;
    _over = value;
    if (attached) value?.addListener(_ride);
    if (isRepaintBoundary != had) markNeedsCompositingBitsUpdate();
    markNeedsPaint();
  }

  double _lift = 0;

  void _ride() {
    markNeedsCompositedLayerUpdate();
    markNeedsSemanticsUpdate();
    _measure();
  }

  @override
  bool get isRepaintBoundary => _over != null;

  @override
  OffsetLayer updateCompositedLayer({
    required covariant TransformLayer? oldLayer,
  }) {
    _lift = _over?.liftOf(this, _route) ?? 0;
    return (oldLayer ?? TransformLayer())
      ..transform = Matrix4.translationValues(0, -_lift, 0);
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) {
    super.applyPaintTransform(child, transform);
    if (_lift != 0) transform.translateByDouble(0, -_lift, 0, 1);
  }

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) =>
      _lift == 0
      ? super.hitTest(result, position: position)
      : result.addWithPaintOffset(
          offset: Offset(0, -_lift),
          position: position,
          hitTest: (result, position) =>
              super.hitTest(result, position: position),
        );

  void _listen(ModalRoute<Object?>? route, bool on) {
    for (final animation in [route?.animation, route?.secondaryAnimation]) {
      if (on) {
        animation?.addListener(_measure);
      } else {
        animation?.removeListener(_measure);
      }
    }
  }

  bool _measuring = false;

  // After the frame's layout and paint: where the part stands then.
  void _measure() {
    if (_measuring) return;
    _measuring = true;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _measuring = false;
      _report();
    });
  }

  void _report() {
    final toaster = _toaster;
    if (!_onstage) return;
    if (toaster == null || !toaster.mounted || !attached || !hasSize) return;
    final area = toaster.context.findRenderObject();
    if (area is! RenderBox || !area.hasSize || !area.attached) return;
    final rect = MatrixUtils.transformRect(
      getTransformTo(area),
      Offset(0, -_lift) & size,
    );
    final ltr = _textDirection == TextDirection.ltr;
    final side = switch (_edge) {
      null => null,
      RawKeepClearEdge.top => _Side.top,
      RawKeepClearEdge.bottom => _Side.bottom,
      RawKeepClearEdge.start => ltr ? _Side.left : _Side.right,
      RawKeepClearEdge.end => ltr ? _Side.right : _Side.left,
    };
    toaster._keepClear(
      this,
      _KeptPart(
        rect,
        side,
        raised: _route is PopupRoute,
        navigationBar: _navigationBar,
      ),
      area,
    );
  }

  @override
  void performLayout() {
    super.performLayout();
    _measure();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    super.paint(context, offset);
    _measure();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _listen(_route, true);
    _over?.addListener(_ride);
  }

  @override
  void detach() {
    _over?.removeListener(_ride);
    _listen(_route, false);
    _toaster?._letGo(this);
    super.detach();
  }
}

bool _atTop(Rect r) => r.top <= 0.5;

bool _atBottom(Rect r, double height) => r.bottom >= height - 0.5;

// Which of [parts] make the bottom band ([low]) and the top one ([high]) of a
// toaster [height] tall, as [_keptBands] reads them, and which would join
// both ([both]) and so keep nothing clear.
({Set<int> low, Set<int> high, Set<int> both}) _bandParts(
  List<_KeptPart> parts,
  double height, {
  bool navigation = false,
}) {
  bool meets(double a, double b) => (a - b).abs() <= 0.5;
  bool across(Rect a, Rect b) =>
      math.min(a.right, b.right) - math.max(a.left, b.left) > 0.5;
  bool atTop(Rect r) => _atTop(r);
  bool atBottom(Rect r) => _atBottom(r, height);
  // The parts of the bottom band ([bottom]) or the top one, [skip] aside.
  Set<int> band({required bool bottom, Set<int> skip = const {}}) {
    final reached = {
      for (var i = 0; i < parts.length; i++)
        if (switch (parts[i].side) {
          null =>
            bottom
                ? atBottom(parts[i].rect) && !atTop(parts[i].rect)
                : atTop(parts[i].rect) && !atBottom(parts[i].rect),
          _Side.bottom => bottom && (!navigation || atBottom(parts[i].rect)),
          _Side.top => !bottom,
          _Side.left || _Side.right => false,
        })
          i,
    };
    for (var grew = true; grew;) {
      grew = false;
      for (var i = 0; i < parts.length; i++) {
        final r = parts[i].rect;
        if (parts[i].side != null) continue;
        if (reached.contains(i) || skip.contains(i)) continue;
        if (atTop(r) || atBottom(r)) continue;
        if (reached.any((j) {
          final kept = parts[j].rect;
          return across(r, kept) &&
              (bottom ? meets(r.bottom, kept.top) : meets(r.top, kept.bottom));
        })) {
          reached.add(i);
          grew = true;
        }
      }
    }
    return reached;
  }

  var low = band(bottom: true);
  var high = band(bottom: false);
  final both = low.intersection(high);
  if (both.isNotEmpty) {
    low = band(bottom: true, skip: both);
    high = band(bottom: false, skip: both);
  }
  return (low: low, high: high, both: both);
}

// The bands along the edges of a toaster [size] large that the parts kept
// clear keep its toasts out of. A part with an edge of its own makes a band
// along that edge to its far side. A part without one, reaching the top or
// the bottom and not the other, makes a band to its far side; a part
// reaching neither that stands on a part of the bottom band (its bottom on
// that one's top, the two overlapping across) joins the band, as Material's
// Scaffold keeps a snackbar above its footer buttons and those above its
// navigation bar; along the top, one hanging under a part of the top band
// joins that. Chains repeat. A part that would join both (a rail between a
// kept top bar and a kept status line), like a part reaching both edges,
// keeps nothing clear.
//
// With [navigation], the bands the shell's navigation takes: its bar along
// the bottom, reaching the bottom edge, where a sheet stands, and its top
// header, which a popover keeps clear of with the bar. A page's foot or top
// bar (standing on the bar or on the screen's edge) is left out, as the
// surfaces opened over the page cover it with the page; so are a part with
// an edge that floats over the bar (a key) and a part on a popup (a sheet's
// own foot).
EdgeInsets _keptBands(
  List<_KeptPart> allParts,
  Size size, {
  bool navigation = false,
}) {
  final parts = navigation
      ? [
          for (final p in allParts)
            if (p.navigationBar && !p.raised) p,
        ]
      : allParts;
  final height = size.height;
  final (:low, :high, both: _) = _bandParts(
    parts,
    height,
    navigation: navigation,
  );
  var top = 0.0;
  var bottom = 0.0;
  for (final i in high) {
    top = math.max(top, parts[i].rect.bottom.clamp(0.0, height));
  }
  for (final i in low) {
    bottom = math.max(bottom, (height - parts[i].rect.top).clamp(0.0, height));
  }
  var left = 0.0;
  var right = 0.0;
  for (final part in parts) {
    if (part.side == _Side.left) {
      left = math.max(left, part.rect.right.clamp(0.0, size.width));
    } else if (part.side == _Side.right) {
      right = math.max(
        right,
        (size.width - part.rect.left).clamp(0.0, size.width),
      );
    }
  }
  return EdgeInsets.fromLTRB(left, top, right, bottom);
}

// The parts kept clear that keep no band: without an edge, reaching neither
// the top nor the bottom, and standing in neither band (a page's foot that
// follows a short body, or one floating over a bar with a gap). A part that
// would join both bands (a rail between a kept top bar and a kept status line)
// is left out, as from the bands.
List<Rect> _floatingParts(List<_KeptPart> parts, Size size) {
  final (:low, :high, :both) = _bandParts(parts, size.height);
  return [
    for (var i = 0; i < parts.length; i++)
      if (parts[i].side == null &&
          !_atTop(parts[i].rect) &&
          !_atBottom(parts[i].rect, size.height) &&
          !low.contains(i) &&
          !high.contains(i) &&
          !both.contains(i))
        parts[i].rect,
  ];
}

// Places the toasts' stack where [alignment] puts it in the box, as [Align]
// does; then, for a stack along the bottom (or the top), where it would cover
// a part kept clear that keeps no band ([floating], in the box's own space),
// it stands over the part (or under it), [padding] apart, as above a band.
// A stack that covers none keeps its place; a centred one always does.
//
// A render object of its own rather than a CustomSingleChildLayout: the
// toaster's layer adds no widget of a public layout type, so a lookup of a
// page's own (a select's list, read as the last CustomSingleChildLayout)
// finds what it found before.
class _ToastPlace extends SingleChildRenderObjectWidget {
  const _ToastPlace({
    required this.alignment,
    required this.floating,
    required this.padding,
    super.child,
  });

  final Alignment alignment;
  final List<Rect> floating;
  final EdgeInsets padding;

  @override
  _RenderToastPlace createRenderObject(BuildContext context) =>
      _RenderToastPlace(
        alignment: alignment,
        floating: floating,
        padding: padding,
      );

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderToastPlace renderObject,
  ) {
    renderObject
      ..alignment = alignment
      ..floating = floating
      ..padding = padding;
  }
}

class _RenderToastPlace extends RenderShiftedBox {
  _RenderToastPlace({
    required this._alignment,
    required this._floating,
    required this._padding,
  }) : super(null);

  Alignment get alignment => _alignment;
  Alignment _alignment;
  set alignment(Alignment value) {
    if (value == _alignment) return;
    _alignment = value;
    markNeedsLayout();
  }

  List<Rect> get floating => _floating;
  List<Rect> _floating;
  set floating(List<Rect> value) {
    if (listEquals(value, _floating)) return;
    _floating = value;
    markNeedsLayout();
  }

  EdgeInsets get padding => _padding;
  EdgeInsets _padding;
  set padding(EdgeInsets value) {
    if (value == _padding) return;
    _padding = value;
    markNeedsLayout();
  }

  // The box takes the room it is given, as [Align] does, and wraps the stack
  // along an axis without a bound.
  Size _sizeFor(BoxConstraints constraints, Size childSize) =>
      constraints.constrain(
        Size(
          constraints.hasBoundedWidth ? double.infinity : childSize.width,
          constraints.hasBoundedHeight ? double.infinity : childSize.height,
        ),
      );

  @override
  Size computeDryLayout(BoxConstraints constraints) => _sizeFor(
    constraints,
    child?.getDryLayout(constraints.loosen()) ?? Size.zero,
  );

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = _sizeFor(constraints, Size.zero);
      return;
    }
    child.layout(constraints.loosen(), parentUsesSize: true);
    size = _sizeFor(constraints, child.size);
    (child.parentData! as BoxParentData).offset = _place(size, child.size);
  }

  Offset _place(Size size, Size childSize) {
    final at = alignment.alongOffset(size - childSize as Offset);
    if (alignment.y == 0 || floating.isEmpty) return at;
    final up = alignment.y > 0;
    var y = at.dy;
    // Each step moves one way only, so the walk ends.
    for (var moved = true; moved;) {
      moved = false;
      final place = Offset(at.dx, y) & childSize;
      for (final part in floating) {
        final covered = place.intersect(part);
        if (covered.width <= 0.5 || covered.height <= 0.5) continue;
        final next = up
            ? part.top - padding.bottom - childSize.height
            : part.bottom + padding.top;
        if (up ? next < y : next > y) {
          y = next;
          moved = true;
        }
      }
    }
    return Offset(
      at.dx,
      y.clamp(0.0, math.max(0.0, size.height - childSize.height)),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Alignment>('alignment', alignment))
      ..add(IterableProperty<Rect>('floating', floating))
      ..add(DiagnosticsProperty<EdgeInsets>('padding', padding));
  }
}

@immutable
class _ToastId {
  const _ToastId(this.n);

  final int n;

  @override
  bool operator ==(Object other) => other is _ToastId && other.n == n;

  @override
  int get hashCode => n.hashCode;

  @override
  String toString() => 'toast#$n';
}
