/// Toasts: short messages over the app, one after another.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'internal/desktop_semantics.dart';
import 'internal/kept_clear.dart';
import 'internal/panes.dart';
import 'localizations.dart';
import 'motion.dart';

/// Why a toast closed.
///
/// {@category Overlays & routes}
enum RawToastClosedReason {
  /// Its time was over.
  timeout,

  /// Its action was pressed.
  action,

  /// Its close button, Escape, a screen reader or [RawToasterState.dismiss]
  /// closed it.
  dismissed,

  /// The user swiped it away.
  swiped,

  /// [RawToasterState.clear] removed it.
  cleared,
}

/// A toast: its text, its action and how long it stays.
///
/// {@category Overlays & routes}
@immutable
class RawToast {
  /// A toast with the text [message].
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

  /// The text, which a screen reader announces.
  final String message;

  /// A title above [message]; null for none.
  final String? title;

  /// The action's label, such as "Undo"; null for none.
  final String? actionLabel;

  /// Shown in place of [title]; null shows [title].
  final Widget? titleWidget;

  /// Shown in place of [message], such as text with a link; null shows
  /// [message]. A design system must still have a screen reader read [message].
  final Widget? messageWidget;

  /// Shown in place of [actionLabel]; null shows [actionLabel]. A toast has an
  /// action only with both [actionLabel] and [onAction].
  final Widget? actionWidget;

  /// Called when the action is pressed; then the toast closes.
  final VoidCallback? onAction;

  /// How long it stays; null keeps it until it is dismissed.
  ///
  /// With a screen reader on, a toast with an action always stays until it is
  /// dismissed.
  final Duration? duration;

  /// A toast with the same id replaces the one that is shown or waiting, and
  /// its time starts again.
  final Object? id;

  /// Anything else the design system needs to draw it, such as an icon.
  final Object? data;

  /// Whether it has an action.
  bool get hasAction => actionLabel != null && onAction != null;
}

/// A toast that is shown or waiting, returned by [RawToasterState.show].
///
/// {@category Overlays & routes}
class RawToastController {
  RawToastController._(this._record) : _toast = _record.toast;

  final _ToastRecord _record;
  final RawToast _toast;

  /// The toast's id: its [RawToast.id], or one that was made for it.
  Object get id => _record.id;

  /// Completes when the toast closes, with the reason.
  Future<RawToastClosedReason> get closed => _record.completer.future;

  /// Whether another toast with the same [RawToast.id] has taken its place, which
  /// [dismiss] would close.
  bool get isReplaced => !identical(_record.toast, _toast);

  /// Closes the toast, also when it is still waiting.
  void dismiss() =>
      _record.owner?._close(_record, RawToastClosedReason.dismissed);
}

/// What [RawToaster.toastBuilder] gets.
///
/// {@category Overlays & routes}
@immutable
class RawToastDetails {
  /// Made by the toaster.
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

  /// The toast.
  final RawToast toast;

  /// Its place among the visible toasts, from 0 for the oldest.
  final int index;

  /// How many toasts are visible.
  final int count;

  /// Goes from 0 to 1 as it opens and back as it closes. A spring can go past
  /// 1, so limit it to 1 for an `Opacity`.
  final Animation<double> animation;

  /// How much of its time is left, from 1 to 0, updated ten times a second. It
  /// stays at 1 without a [RawToast.duration].
  final ValueListenable<double> remaining;

  /// Whether its time stands still: while it is hovered or has the focus, while
  /// a dialog is open, or when it stays until it is dismissed.
  final bool paused;

  /// Whether it is closing.
  final bool exiting;

  /// Whether it has the focus, for a focus ring.
  final bool focused;

  /// Closes it, for a close button.
  final VoidCallback dismiss;

  /// Runs the action and closes it; null without an action.
  final VoidCallback? runAction;

  /// Whether it is the newest.
  bool get isNewest => index == count - 1;
}

/// Builds one toast.
///
/// {@category Overlays & routes}
typedef RawToastBuilder = Widget Function(
  BuildContext context,
  RawToastDetails details,
);

/// Lays out the visible toasts, oldest first.
///
/// {@category Overlays & routes}
typedef RawToastStackBuilder = Widget Function(
  BuildContext context,
  List<Widget> toasts,
);

/// Shows toasts over [child]. Put it above the app's navigator, in
/// `WidgetsApp.builder`, and call [RawToaster.of] and [RawToasterState.show]
/// below it.
///
/// At most [maxVisible] are visible and the others wait. Their time stands
/// still while one is hovered or focused, and they are hidden while a dialog or
/// a sheet is open. F6 ([focusShortcut]) focuses the newest.
///
/// Put a second toaster round a pane to show toasts inside it. Use
/// [RawToasterKeepClear] for bars that toasts mustn't cover.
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
  /// Shows toasts over [child].
  const RawToaster({
    super.key,
    required this.child,
    required this.toastBuilder,
    this.stackBuilder,
    this.gap = 0,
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
       assert(maxVisible > 0),
       assert(gap >= 0);

  /// The app.
  final Widget child;

  /// Builds one toast.
  final RawToastBuilder toastBuilder;

  /// Lays out the visible toasts; null puts them in a column, oldest first.
  final RawToastStackBuilder? stackBuilder;

  /// The space between two toasts. It opens and closes with the toast that
  /// comes or goes. A [stackBuilder] leaves its own.
  final double gap;

  /// How many are visible at once; the others wait.
  final int maxVisible;

  /// Where the toasts stand.
  final AlignmentGeometry alignment;

  /// The space between the toasts and the edge of the safe area, or of a bar
  /// with a [RawToasterKeepClear].
  final EdgeInsetsGeometry padding;

  /// How wide a toast can be. It is as wide as its content; a minimum width
  /// makes a short one wider, such as `BoxConstraints.tightFor(width: 360)` for
  /// toasts of one width.
  ///
  /// A toast with a [LayoutBuilder] inside needs a fixed width, because its
  /// content can't be measured.
  final BoxConstraints constraints;

  /// Whether the time stands still while the pointer is over a toast.
  final bool pauseOnHover;

  /// Whether the time stands still while a toast has the focus.
  final bool pauseOnFocus;

  /// The direction to swipe a toast away; [DismissDirection.none] for none.
  final DismissDirection swipeDirection;

  /// The key that moves the focus to the newest toast; null for none.
  final ShortcutActivator? focusShortcut;

  /// How a toast opens and closes. Null is `RawMotion.spring(dampingRatio: 1,
  /// stiffness: 700)`, or the old [dampingRatio] and [stiffness].
  ///
  /// A timed motion runs as a spring of the same duration, unless it is
  /// [RawTimedMotion.exact].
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

  /// The name of the group of toasts for a screen reader; null uses
  /// [RawWidgetsLocalizations.toasterRegionLabel].
  final String? regionLabel;

  /// The nearest toaster. There must be one.
  static RawToasterState of(BuildContext context) {
    final state = maybeOf(context);
    assert(state != null, 'No RawToaster above this context.');
    return state!;
  }

  /// The nearest toaster, or null.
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
      ..add(DoubleProperty('gap', gap, defaultValue: 0))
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
  const _JumpToToastIntent(this.toaster);

  // A toaster in another has the key first; it leaves it to the other one
  // while it has no toast.
  final RawToasterState toaster;
}

class _JumpToToast extends Action<_JumpToToastIntent> {
  @override
  bool isEnabled(_JumpToToastIntent intent) => intent.toaster._canJump;

  @override
  Object? invoke(_JumpToToastIntent intent) => intent.toaster._jump();
}

/// Shows and closes the toasts of a [RawToaster].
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

  // The toaster this one fills from edge to edge, whose toasts keep clear of
  // the same parts.
  RawToasterState? get _filled {
    final around = context.findAncestorStateOfType<RawToasterState>();
    final own = context.findRenderObject();
    final area = around?.context.findRenderObject();
    if (own is! RenderBox || !own.hasSize) return null;
    if (area is! RenderBox || !area.hasSize) return null;
    final place = MatrixUtils.transformRect(
      own.getTransformTo(area),
      Offset.zero & own.size,
    );
    return place == Offset.zero & area.size ? around : null;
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

  /// How many toasts are visible, also those that are closing.
  int get shownCount => _shown.length;

  /// How many toasts are waiting.
  int get waitingCount => _waiting.length;

  /// Whether the time of all toasts stands still: while one is hovered or has
  /// the focus, or while a dialog or a sheet is open.
  bool get paused =>
      _aside ||
      (widget.pauseOnHover && _hovered) ||
      (widget.pauseOnFocus && _shown.any((r) => r.focusNode.hasFocus));

  // The modal route standing over the page (a dialog, a sheet, a menu that
  // blocks), read from the focus it holds; while it stands, the toasts step
  // aside ([_aside]) and [_standing] fades them out.
  ModalRoute<Object?>? _modal;
  // The route that held the focus last.
  ModalRoute<Object?>? _focused;
  ModalRoute<Object?>? _ownRoute;
  bool _aside = false;
  final _place = GlobalKey();
  late final AnimationController _standing = AnimationController(
    vsync: this,
    duration: _asideDuration,
    value: 1,
  );
  static const _asideDuration = Duration(milliseconds: 200);

  @override
  void initState() {
    super.initState();
    RawDesktopSemantics.ensure();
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
    if (route != null && route != _focused) {
      _focused = route;
      if (route != _ownRoute) {
        unawaited(route.completed.then((_) => _tellPlace()));
      }
    }
    if (route != null) {
      _modal = !route.opaque && route != _ownRoute ? route : null;
    } else if (_modal?.isActive == false) {
      _modal = null;
    }
    _stepAside(_modal != null);
  }

  // A route over the page, a whole page too, hides it from a screen reader until
  // it has left, some time after it closed. Flutter 3.47 forgets where a hidden
  // part has moved and how large it has become: a toast shown as a dialog
  // closed was in a region that still had no size, and never heard. So the
  // region and what is in it tell their place once more when the route is gone.
  void _tellPlace() {
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        void tell(RenderObject part) => part
          ..markNeedsSemanticsUpdate()
          ..visitChildren(tell);

        if (!mounted) return;
        if (_place.currentContext?.findRenderObject() case final place?) {
          tell(place);
        }
      })
      ..ensureVisualUpdate();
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

  /// Shows [toast], or lets it wait when [RawToaster.maxVisible] are visible. A
  /// toast with the same [RawToast.id] is replaced.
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

  /// Closes the toast with [id], also when it is still waiting.
  void dismiss(Object id) {
    for (final record in [..._shown, ..._waiting]) {
      if (record.id == id) _close(record, RawToastClosedReason.dismissed);
    }
  }

  /// Closes all toasts, also those that are waiting.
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
      _run(record.presence!, 1);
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

  // Back to 0, its status says so, as a route's animation does.
  TickerFuture _run(AnimationController presence, double target) {
    final policy = RawMotionPolicy.of(context);
    final simulation = policy.simulationOf(
      widget._token,
      from: presence.value,
      to: target,
      velocity: presence.velocity,
      // Under reduced motion as short as a fade, whatever the look's own.
      effects: policy.reduceMotion,
    );
    return target == 0
        ? presence.animateBackWith(simulation)
        : presence.animateWith(simulation);
  }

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
      _run(record.presence!, 0).whenComplete(() {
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

  bool get _canJump =>
      (_cycle.currentState?.cycles ?? false) ||
      !_aside && _shown.any((r) => !r.exiting);

  Object? _jump() {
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
      // As it leaves it is built anew, and a browser would read it out again.
      liveRegion: !record.exiting,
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
    final direction = Directionality.maybeOf(context);
    final alignment = widget.alignment.resolve(direction);
    final toasts = [
      for (var i = 0; i < _shown.length; i++) _toast(context, _shown[i], i),
    ];
    Widget stack =
        widget.stackBuilder?.call(context, toasts) ??
        _ToastColumn(
          gap: widget.gap,
          alignment: alignment,
          presences: [
            for (final record in _shown)
              RawMotionPolicy.of(context).reduceMotion
                  ? kAlwaysCompleteAnimation
                  : record.presence!,
          ],
          children: [
            for (final toast in toasts)
              ConstrainedBox(
                key: toast.key,
                constraints: BoxConstraints(
                  minWidth: widget.constraints.minWidth,
                ),
                child: IntrinsicWidth(child: toast),
              ),
          ],
        );
    // Without toasts it is no node. One of no size, which gets its first toast
    // while a menu or a dialog silences the page, would keep that size and stay
    // silent after it.
    stack = Semantics(
      container: _shown.isNotEmpty,
      explicitChildNodes: _shown.isNotEmpty,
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
        shortcuts: {shortcut: _JumpToToastIntent(this)},
        // The keys alone: no semantics node of its own, which would merge the
        // nodes of what it holds (a heading and the text under it) into one.
        includeSemantics: false,
        child: Actions(
          actions: {_JumpToToastIntent: _JumpToToast()},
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
                key: _place,
                alignment: alignment,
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

/// The edge of a [RawToaster] that a bar stands along.
///
/// {@category Overlays & routes}
enum RawKeepClearEdge {
  /// The top: toasts stand below it.
  top,

  /// The bottom: toasts stand above it.
  bottom,

  /// The start: toasts stand beside it, in the middle of the space that is
  /// left.
  start,

  /// The end: toasts stand beside it, in the middle of the space that is left.
  end,
}

/// Keeps the nearest [RawToaster]'s toasts from covering [child], such as a tab
/// bar, a top bar or a button at the bottom of a page.
///
/// It finds out by itself whether [child] stands at the top or the bottom, also
/// when it moves or stands on another such bar. Set [edge] for a side bar. A
/// widget in the middle of the page moves the toasts only when they would cover
/// it.
///
/// `RawAdaptiveShell` has this already for its own bars. Popovers keep away
/// from the shell's bars too when there is space.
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
  /// Keeps the nearest toaster's toasts from covering [child].
  const RawToasterKeepClear({super.key, this.edge, super.child});

  /// The edge that [child] stands along; null finds the top or the bottom by
  /// itself.
  ///
  /// Set [RawKeepClearEdge.start] for a side bar or a list beside the page.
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

  // Those that keep it clear: the nearest, and each that one fills.
  final Set<RawToasterState> _told = {};

  void _letGo() {
    for (final toaster in _told) {
      toaster._letGo(this);
    }
    _told.clear();
  }

  RawToasterState? _toaster;
  set toaster(RawToasterState? value) {
    if (identical(value, _toaster)) return;
    _letGo();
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
      _letGo();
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
    if (!_onstage || !attached || !hasSize) return;
    final before = {..._told};
    _told.clear();
    for (
      var toaster = _toaster;
      toaster != null && toaster.mounted;
      toaster = toaster._filled
    ) {
      _tell(toaster);
      _told.add(toaster);
    }
    for (final toaster in before.difference(_told)) {
      toaster._letGo(this);
    }
  }

  void _tell(RawToasterState toaster) {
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
    _letGo();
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
    super.key,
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

// The toasts below one another, oldest first.
//
// It is as high as all of them from the start, so that it stands clear of the
// same parts of the page while one opens. Within it a toast that opens or
// closes takes as much room as it has appeared, and the others move over with
// it instead of jumping to their places.
class _ToastColumn extends MultiChildRenderObjectWidget {
  const _ToastColumn({
    required this.gap,
    required this.alignment,
    required this.presences,
    required super.children,
  });

  final double gap;
  final Alignment alignment;
  final List<Animation<double>> presences;

  @override
  _RenderToastColumn createRenderObject(BuildContext context) =>
      _RenderToastColumn(gap: gap, alignment: alignment, presences: presences);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderToastColumn renderObject,
  ) {
    renderObject
      ..gap = gap
      ..alignment = alignment
      ..presences = presences;
  }
}

class _ToastColumnData extends ContainerBoxParentData<RenderBox> {}

class _RenderToastColumn extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _ToastColumnData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _ToastColumnData> {
  _RenderToastColumn({
    required this._gap,
    required this._alignment,
    required this._presences,
  });

  double get gap => _gap;
  double _gap;
  set gap(double value) {
    if (value == _gap) return;
    _gap = value;
    markNeedsLayout();
  }

  Alignment get alignment => _alignment;
  Alignment _alignment;
  set alignment(Alignment value) {
    if (value == _alignment) return;
    _alignment = value;
    markNeedsLayout();
  }

  List<Animation<double>> get presences => _presences;
  List<Animation<double>> _presences;
  set presences(List<Animation<double>> value) {
    if (listEquals(value, _presences)) return;
    if (attached) _listen(false);
    _presences = value;
    if (attached) _listen(true);
    markNeedsLayout();
  }

  void _listen(bool on) {
    for (final presence in _presences) {
      on
          ? presence.addListener(markNeedsLayout)
          : presence.removeListener(markNeedsLayout);
    }
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _listen(true);
  }

  @override
  void detach() {
    _listen(false);
    super.detach();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _ToastColumnData) {
      child.parentData = _ToastColumnData();
    }
  }

  // A toast that is swiped away gets lower than the gap, and the gap with it.
  double _gapOf(double height) => math.min(gap, height);

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _layOut(constraints, ChildLayoutHelper.dryLayoutChild);

  Size _layOut(BoxConstraints constraints, ChildLayouter layoutChild) {
    final inner = BoxConstraints(maxWidth: constraints.maxWidth);
    var width = 0.0, height = 0.0, gaps = 0.0;
    for (var child = firstChild; child != null; child = childAfter(child)) {
      final size = layoutChild(child, inner);
      width = math.max(width, size.width);
      height += size.height;
      gaps += _gapOf(size.height);
    }
    return constraints.constrain(Size(width, height + math.max(0, gaps - gap)));
  }

  @override
  void performLayout() {
    size = _layOut(constraints, ChildLayoutHelper.layoutChild);
    final rooms = [
      for (final presence in presences) presence.value.clamp(0.0, 1.0),
    ];
    final across = (alignment.x.sign + 1) / 2, along = (alignment.y + 1) / 2;
    // Where each stands from the top of the room they take together.
    final tops = <double>[];
    var height = 0.0, gaps = 0.0, i = 0;
    for (var child = firstChild; child != null; child = childAfter(child)) {
      final room = rooms[i++], own = child.size.height;
      gaps += _gapOf(own) * room;
      tops.add(height + math.max(0, gaps - gap) - along * own * (1 - room));
      height += own * room;
    }
    final start = along * (size.height - height - math.max(0, gaps - gap));
    i = 0;
    for (var child = firstChild; child != null; child = childAfter(child)) {
      (child.parentData! as _ToastColumnData).offset = Offset(
        across * (size.width - child.size.width),
        start + tops[i++],
      );
    }
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('gap', gap))
      ..add(DiagnosticsProperty<Alignment>('alignment', alignment));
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
