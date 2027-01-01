/// Bottom sheets.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'barrier.dart';
import 'haptics.dart';
import 'internal/barrier_clip.dart';
import 'internal/dialog_head.dart';
import 'internal/gesture_focus.dart';
import 'internal/kept_clear.dart';
import 'internal/painted_barrier.dart';
import 'internal/quiet_focus.dart';
import 'internal/web_semantics.dart';
import 'internal/route_requests.dart';
import 'internal/route_spring.dart';
import 'internal/screen_part.dart';
import 'internal/shadow_way.dart';
import 'internal/sheet_scroll.dart';
import 'internal/taken_pointer.dart';
import 'localizations.dart';
import 'motion.dart';
import 'open_request.dart';
import 'pressable.dart';
import 'status_bar.dart' show SheetStatusBarScrollToTop;

/// Builds the panel of a bottom sheet.
///
/// {@category Overlays & routes}
typedef RawBottomSheetBuilder = Widget Function(
  BuildContext context,
  RawBottomSheetDetails details,
);

/// What the builder of a [RawBottomSheetRoute] gets.
///
/// {@category Overlays & routes}
@immutable
class RawBottomSheetDetails {
  /// Made by the route.
  const RawBottomSheetDetails({
    required this.animation,
    required this.size,
    required this.snapSizes,
    required this.dragging,
    required this.scrollController,
    required this.close,
    this.isDialog = false,
  });

  /// How far the sheet is open: 0 is closed, 1 is open. A spring can go past 1,
  /// so limit it to 1 for an `Opacity`. With Reduce Motion it stays at 1.
  final Animation<double> animation;

  /// The panel's height as a share of the space it has, also while it is
  /// dragged. Use it to make the corners square when the sheet reaches the top.
  final Animation<double> size;

  /// The sizes it can rest at ([RawBottomSheetRoute.snapSizes]); empty when it
  /// is as high as its content.
  final List<double> snapSizes;

  /// Whether the user is dragging it.
  final bool dragging;

  /// Give this to the scroll view in the panel, so that a drag resizes the
  /// sheet first and then scrolls the content.
  final ScrollController scrollController;

  /// Closes the sheet, for a close button. A `PopScope` or
  /// `onOpenChangeRequested` can refuse.
  final VoidCallback close;

  /// Whether it stands in the middle of a wide window as a dialog
  /// ([RawBottomSheetRoute.dialogFrom]); round all its corners then. Deeper in
  /// the panel, use [RawBottomSheetRoute.isDialogOf].
  final bool isDialog;
}

/// Resizes an open [RawBottomSheetRoute] from outside. Use it with one route at
/// a time, and dispose it yourself.
///
/// {@category Overlays & routes}
class RawBottomSheetController extends ChangeNotifier {
  _SheetHost? _host;

  /// Whether an open sheet uses it.
  bool get isAttached => _host != null;

  /// The panel's height as a share of the space it has. Read it only while
  /// [isAttached].
  double get size {
    assert(isAttached, 'the controller is not attached to a sheet');
    return _host!.share;
  }

  /// Moves the sheet to the nearest of its snap sizes.
  Future<void> animateTo(double size) {
    assert(isAttached, 'the controller is not attached to a sheet');
    return _host!.animateToSize(size);
  }

  /// Sets the sheet to the nearest of its snap sizes without moving.
  void jumpTo(double size) {
    assert(isAttached, 'the controller is not attached to a sheet');
    _host!.jumpToSize(size);
  }

  void _attach(_SheetHost host) {
    assert(_host == null, 'a controller drives one sheet at a time');
    _host = host;
  }

  void _detach(_SheetHost host) {
    if (_host == host) _host = null;
  }

  void _changed() => notifyListeners();
}

// What the controller and the drag handle reach of a route, whatever its T.
abstract interface class _SheetHost {
  double get share;
  List<double> get stops;
  double get stop;
  Future<void> animateToSize(double size);
  void jumpToSize(double size);
  void close();
  Listenable get changes;
  ValueListenable<bool> get dragging;
  bool get canDrag;
  // Whether the finger of a drag is being taken away.
  bool get isTaken;
  void dragStart();
  void dragUpdate(double dy);
  void dragEnd(double velocity);
}

/// A bottom sheet, pushed with `Navigator.push`, its panel drawn by [builder].
///
/// It is as high as its content, or rests at one of the [snapSizes], between
/// which the user drags it. Dragging it down, Escape, Android's back button or a
/// tap on the barrier closes it, unless a `PopScope` or [onOpenChangeRequested]
/// refuses. The panel stands above a `RawAdaptiveShell`'s navigation bar unless
/// [coversNavigationBar] is true. In a wide window [constraints] limit its
/// width, or [dialogFrom] makes it a dialog. On a folding screen held like a
/// book it stands in one half ([anchorPoint]).
///
/// ```dart
/// RawBottomSheetRoute<void>(
///   snapSizes: const [0.5, 1],
///   builder: (context, details) => ListView(
///     controller: details.scrollController,
///     children: [for (var i = 0; i < 30; i++) Text('Row $i')],
///   ),
/// )
/// ```
///
/// {@category Overlays & routes}
class RawBottomSheetRoute<T> extends PopupRoute<T>
    with RawRouteCloseRequests<T> {
  /// A sheet with the panel that [builder] draws.
  RawBottomSheetRoute({
    required this.builder,
    List<double>? snapSizes,
    double? initialSize,
    this.sheetController,
    this.enableDrag = true,
    this.useSafeArea = false,
    this.coversNavigationBar = false,
    this.constraints,
    this.dialogFrom,
    this.transitionBuilder,
    this.motion,
    this.closeMotion,
    @Deprecated(
      'Use motion: RawMotion.spring(dampingRatio: ..., stiffness: ...). This was deprecated in ui_core 3.1.0.',
    )
    this.dampingRatio = 1,
    @Deprecated(
      'Use motion: RawMotion.spring(dampingRatio: ..., stiffness: ...). This was deprecated in ui_core 3.1.0.',
    )
    this.stiffness = 700,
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
    this.semanticLabel,
    this.anchorPoint,
    this.onOpenChangeRequested,
    super.settings,
  }) : assert(
         snapSizes == null ||
             (snapSizes.isNotEmpty &&
                 snapSizes.first > 0 &&
                 snapSizes.last <= 1 &&
                 _ascending(snapSizes)),
         'snapSizes ascend, each in (0, 1]',
       ),
       assert(
         initialSize == null ||
             (snapSizes != null && snapSizes.contains(initialSize)),
         'initialSize is one of snapSizes',
       ),
       assert(dampingRatio > 0 && stiffness > 0),
       assert((closeDampingRatio ?? 1) > 0 && (closeStiffness ?? 1) > 0),
       snapSizes = snapSizes == null
           ? const []
           : List<double>.unmodifiable(snapSizes),
       initialSize = initialSize ?? snapSizes?.first,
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

  /// Whether the sheet round [context] stands in the middle of the window as a
  /// dialog ([dialogFrom]). False outside a sheet.
  static bool isDialogOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_SheetScope>()?.isDialog ??
      false;

  static bool _ascending(List<double> sizes) {
    for (var i = 1; i < sizes.length; i++) {
      if (sizes[i] <= sizes[i - 1]) return false;
    }
    return true;
  }

  /// Builds the panel.
  final RawBottomSheetBuilder builder;

  /// The sizes it can rest at, from small to large, each a share of the space
  /// above 0 and up to 1. Empty: as high as its content.
  final List<double> snapSizes;

  /// The size it opens at, one of [snapSizes]; null uses the smallest.
  final double? initialSize;

  /// Resizes it from outside. You dispose it. A route's own `controller` is
  /// something else, its animation.
  final RawBottomSheetController? sheetController;

  /// Whether it can be dragged.
  final bool enableDrag;

  /// Whether it stays below the status bar or notch.
  final bool useSafeArea;

  /// Whether it covers the navigation bar of a `RawAdaptiveShell`. When false,
  /// it stands above the bar.
  final bool coversNavigationBar;

  /// The smallest and the largest size of the sheet, such as
  /// `BoxConstraints(maxWidth: 560)`. Null: as wide as the window.
  ///
  /// Within them it is as wide as its content, and it stands in the middle of
  /// the window. Beside it is the barrier: a press there closes the sheet. With
  /// [snapSizes] only the widths count.
  final BoxConstraints? constraints;

  /// The window width from which it opens in the middle as a dialog, such as
  /// 600; null for never. In one half of a folding screen, the half's width
  /// counts.
  final double? dialogFrom;

  /// Draws how it comes and goes as a dialog ([dialogFrom]), round the panel;
  /// null fades it in from a little below.
  ///
  /// At the foot of the window the sheet slides, and the animation stays at 1
  /// there. So it does with Reduce Motion, when the route fades the sheet.
  final RouteTransitionsBuilder? transitionBuilder;

  /// On a folding screen held like a book, the sheet stands in the half nearest
  /// to this point; null uses the half where reading starts.
  ///
  /// Half open on a table, the sheet lies over the fold. Only where a hinge hides
  /// a strip of the screen does it stand in one half there too: the lower, or the
  /// upper while the keyboard is open. As a dialog ([dialogFrom]) it is in the
  /// upper half.
  final Offset? anchorPoint;

  /// How it opens, settles and closes; with Reduce Motion it fades. Null is
  /// `RawMotion.spring(dampingRatio: 1, stiffness: 700)`, or the old
  /// [dampingRatio] and [stiffness].
  ///
  /// A timed motion runs as a spring of the same duration, unless it is
  /// [RawTimedMotion.exact].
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

  /// The sheet's name for a screen reader; null uses
  /// [RawWidgetsLocalizations.bottomSheetLabel], or
  /// [RawWidgetsLocalizations.dialogLabel] when it is a dialog.
  final String? semanticLabel;

  /// Asked before the user closes it; return false to refuse, and a dragged
  /// sheet springs back. Null allows everything. `Navigator.pop` doesn't ask.
  ///
  /// A `PopScope` in the sheet is asked first.
  final RawOpenChangeRequestCallback? onOpenChangeRequested;

  @override
  RawOpenChangeRequestCallback? get closeRequest => onOpenChangeRequested;

  final Color _scrim;
  final String? _givenBarrierLabel;
  final bool _dismissOnBarrier;
  final RouteSpring _spring;
  final RouteFocusReturn _focus = RouteFocusReturn();
  final GestureFocus _gestureFocus = GestureFocus();
  final ValueNotifier<bool> _dragging = ValueNotifier(false);
  late final _SheetDrag _drag = _SheetDrag(this);
  late final _SheetHost _host = _RouteHost(this);

  // As a dialog: whether its head stays where it opened ([DialogHead]).
  bool _keepsHead = false;
  final TakenPointer _finger = TakenPointer();
  late final ScrollController _scroll = enableDrag
      ? SheetScrollController(_drag)
      : ScrollController();

  // The size, in the sheet's own units: a share of the room with snap
  // sizes, else a multiple of its content's height (1 at rest).
  AnimationController? _size;
  late final _SizeShare _share = _SizeShare(this);

  // The room's height, and the content's own, as last laid out.
  double _room = 0;
  double _content = 0;
  // What stands under the panel from the screen's foot, as the page was last
  // built: the keyboard, or the bars it stands on where they are taller.
  double _under = 0;

  // A drag moved it since it last rested: under Reduce Motion it moves with
  // the finger, and slides on from there.
  bool _dragged = false;
  // Past the point where letting go closes it.
  bool _armed = false;
  // The size the drag began at.
  double _from = 1;
  // It stands in the middle of a wide window, as the page was last built.
  bool _dialog = false;
  // Popped or taken away: it is on its way out, or out, and a finger still on
  // it moves it no more.
  bool _gone = false;
  bool _disposed = false;

  bool get _snaps => snapSizes.isNotEmpty;

  List<double> get _stops => _snaps ? snapSizes : const [1];

  double get _min => _stops.first;
  double get _max => _stops.last;

  // The pixels one size unit is.
  double get _unit => _snaps ? _room : _content;

  double get _stop => _nearest(_size?.value ?? _min);

  double _nearest(double size) {
    var best = _stops.first;
    for (final s in _stops) {
      if ((s - size).abs() < (best - size).abs()) best = s;
    }
    return best;
  }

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

  // What the panel covers of the barrier, from the screen's foot: a screen
  // reader outlines the barrier above it, where a tap reaches it.
  final ValueNotifier<EdgeInsets> _barrierClip = ValueNotifier(EdgeInsets.zero);

  @override
  Widget buildModalBarrier() {
    final barrier = clippedModalBarrier(
      this,
      _barrierClip,
      onDismiss: () => requestClose(RawOpenChangeReason.outsidePress),
    );
    final paint = barrierBuilder;
    return paint == null ? barrier : paintedBarrier(paint, animation!, barrier);
  }

  @override
  void install() {
    final opener = FocusManager.instance.primaryFocus;
    final fromFocusedControl =
        opener != null &&
        opener is! FocusScopeNode &&
        FocusManager.instance.highlightMode == FocusHighlightMode.traditional;
    _focus.capture();
    super.install();
    if (fromFocusedControl) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        // Let the navigator and an explicit autofocus in the panel settle.
        scheduleMicrotask(() {
          final page = subtreeContext;
          if (_disposed || !isCurrent || page == null) return;
          final scope = FocusScope.of(page);
          if (scope.hasPrimaryFocus) {
            RawQuietFocus.open(scope, scope.nextFocus);
          }
        });
      });
    }
    _spring.attach(controller!);
    controller!.addStatusListener(_rested);
    _size = AnimationController.unbounded(
      vsync: navigator!,
      value: initialSize ?? 1,
    );
    final sheetController = this.sheetController;
    if (sheetController != null) {
      sheetController._attach(_host);
      _size!.addListener(sheetController._changed);
    }
  }

  /// The spring that opens or closes it.
  @override
  Simulation createSimulation({required bool forward}) =>
      _spring.simulation(navigator!.context, to: forward ? 1 : 0);

  @override
  bool didPop(T? result) {
    final popped = super.didPop(result);
    if (popped) _focus.giveBack(after: _gestureFocus);
    return popped;
  }

  @override
  void didComplete(T? result) {
    _gone = true;
    super.didComplete(result);
  }

  @override
  void dispose() {
    _disposed = true;
    if (_dragging.value) stopGestureLater(navigator);
    final sheetController = this.sheetController;
    if (sheetController != null) {
      _size?.removeListener(sheetController._changed);
      sheetController._detach(_host);
    }
    _size?.dispose();
    _scroll.dispose();
    _dragging.dispose();
    _barrierClip.dispose();
    super.dispose();
  }

  void _rested(AnimationStatus status) {
    if (!_dragging.value && !status.isAnimating) _dragged = false;
  }

  BuildContext get _here => subtreeContext ?? navigator!.context;

  void _close([RawOpenChangeReason reason = RawOpenChangeReason.close]) =>
      requestClose(reason);

  Future<void> _animateToSize(double size) {
    final to = _nearest(size);
    final s = _size!;
    if (s.value == to) return Future<void>.value();
    return s.animateWith(
      rawSpringSimulation(
        _spring.springAt(_here),
        from: s.value,
        to: to,
        velocity: s.velocity,
      ),
    );
  }

  void _jumpToSize(double size) {
    _size!
      ..stop()
      ..value = _nearest(size);
  }

  // -- The drag --------------------------------------------------------

  void _dragStart() {
    if (_dialog || _dragging.value || !isCurrent) return;
    controller!.stop();
    _size!.stop();
    _dragged = true;
    _from = _stop;
    _armed = controller!.value < 0.5;
    _dragging.value = true;
    // A user gesture takes the focus out of the route; let go open, the
    // route has it back.
    _gestureFocus.hold(this);
    navigator?.didStartUserGesture();
  }

  // [dy]: logical pixels, down positive. Returns what it did not take.
  double _dragUpdate(double dy, {required bool stretch}) {
    if (!_dragging.value) return dy;
    if (_gone) return 0;
    final c = controller!;
    final s = _size!;
    final unit = _unit;
    if (unit <= 0) return dy;
    final smallest = _min * unit;
    if (dy > 0) {
      // Down: to the smallest size, then away.
      var down = dy;
      if (s.value > _min) {
        final take = math.min(down, (s.value - _min) * unit);
        s.value -= take / unit;
        down -= take;
      }
      if (down > 0) c.value = (c.value - down / smallest).clamp(0.0, 1.0);
    } else {
      // Up: back in, then to the largest size, then (stretching) it gives.
      var up = -dy;
      if (c.value < 1) {
        final take = math.min(up, (1 - c.value) * smallest);
        c.value += take / smallest;
        up -= take;
      }
      if (up > 0 && s.value < _max) {
        final take = math.min(up, (_max - s.value) * unit);
        s.value += take / unit;
        up -= take;
      }
      if (up > 0 && stretch) {
        if (_snaps && _max < 1) {
          final over = ((s.value - _max) / (1 - _max)).clamp(0.0, 1.0);
          final give = up * 0.5 * math.pow(1 - over, 2);
          s.value = math.min(1.0, s.value + give / unit);
        }
        up = 0;
      }
      if (up > 0) return -up;
    }
    final armed = c.value < 0.5;
    if (armed && !_armed) {
      RawHaptics.of(_here).thresholdCrossed?.call();
    }
    _armed = armed;
    return 0;
  }

  // The content's scroll view went while a drag moved the sheet. It goes as
  // the tree is torn down, when nothing may rebuild, so the drag ends after
  // the frame: let go where it is, or just over with the route closing or
  // gone.
  void _dragAbandon() {
    if (_disposed || !_dragging.value) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_disposed || !_dragging.value) return;
      _dragEnd(0);
    }, debugLabel: 'RawBottomSheetRoute.dragAbandon');
  }

  // The window grew wide under a drag: nothing drags a dialog, so the finger has
  // it no more and it is open.
  void _dragDrop() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_disposed || !_dragging.value) return;
      _dragging.value = false;
      navigator?.didStopUserGesture();
      if (!_gone) _settle(_nearest(_from), 0, _min * _unit, _unit);
    }, debugLabel: 'RawBottomSheetRoute.dragDrop');
  }

  // A drag past this speed, in logical pixels a second, is a fling: it
  // settles on the next size it points to. Material's.
  static const double _fling = 700;

  // [velocity]: logical pixels a second, down positive.
  void _dragEnd(double velocity) {
    if (!_dragging.value) return;
    _dragging.value = false;
    navigator?.didStopUserGesture();
    // Closed under the finger (Back, the app): the pop took the finger away.
    if (_gone) return;
    final c = controller!;
    final s = _size!.value;
    final unit = _unit;
    final smallest = _min * unit;
    // A call took the finger: nobody chose a size or closed it.
    if (_finger.isTaken) {
      _settle(_nearest(_from), 0, smallest, unit);
      return;
    }
    final slid = c.value < 1;
    double? to;
    if (velocity >= _fling) {
      for (final stop in _stops.reversed) {
        if (stop < s - 1e-6) {
          to = stop;
          break;
        }
      }
      if (slid) to = null;
    } else if (velocity <= -_fling) {
      to = slid ? _min : _max;
      for (final stop in _stops) {
        if (!slid && stop > s + 1e-6) {
          to = stop;
          break;
        }
      }
    } else {
      to = c.value < 0.5 ? null : _nearest(s);
    }
    // Under a route that came over it meanwhile it stays: that one is on top.
    if (to == null && isCurrent) {
      _dismiss(velocity, smallest);
      return;
    }
    _settle(to ?? _min, velocity, smallest, unit);
  }

  void _settle(double to, double velocity, double smallest, double unit) {
    final c = controller!;
    final s = _size!;
    final here = _here;
    if (to != _from) RawHaptics.of(here).selectionChanged?.call();
    if (c.value < 1) {
      _spring.settle(
        here,
        1,
        velocity: smallest > 0 ? -velocity / smallest : 0,
      );
    }
    if (s.value != to) {
      s.animateWith(
        rawSpringSimulation(
          _spring.springAt(here),
          from: s.value,
          to: to,
          velocity: c.value < 1 || unit <= 0 ? 0 : -velocity / unit,
        ),
      );
    }
  }

  void _dismiss(double velocity, double smallest) {
    _spring.carry = smallest > 0 ? -velocity / smallest : null;
    final navigator = this.navigator;
    if (navigator == null) return;
    requestClose(RawOpenChangeReason.drag).then((_) {
      _spring.carry = null;
      // Refused (a PopScope): back open.
      if (!_gone && isActive) _settle(_min, 0, smallest, _unit);
    });
  }

  // -- The page --------------------------------------------------------

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    final words = RawWidgetsLocalizations.of(context);
    final window = MediaQuery.of(context);
    final part = _partOf(context);
    final round = roundPart(part, window.size);
    final media = window.removeDisplayFeatures(part);
    final dialog = _dialog = _standsInMiddle(context);
    if (dialog && _dragging.value) _dragDrop();
    final top = useSafeArea ? media.padding.top : 0.0;
    Widget panel = ValueListenableBuilder<bool>(
      valueListenable: _dragging,
      builder: (context, dragging, _) => builder(
        context,
        RawBottomSheetDetails(
          animation: _spring.reduced
              ? kAlwaysCompleteAnimation
              : _spring.presence,
          size: _share,
          snapSizes: snapSizes,
          dragging: dragging,
          scrollController: _scroll,
          close: _close,
          isDialog: dialog,
        ),
      ),
    );
    if (enableDrag) {
      // In the middle it stays in the tree and does nothing, so that the panel
      // keeps its state as the window's width changes.
      panel = GestureDetector(
        behavior: dialog
            ? HitTestBehavior.deferToChild
            : HitTestBehavior.opaque,
        dragStartBehavior: DragStartBehavior.down,
        onVerticalDragStart: dialog ? null : (_) => _dragStart(),
        onVerticalDragUpdate: dialog
            ? null
            : (d) => _dragUpdate(d.primaryDelta ?? 0, stretch: true),
        onVerticalDragEnd: dialog
            ? null
            : (d) => _dragEnd(d.primaryVelocity ?? 0),
        onVerticalDragCancel: dialog ? null : () => _dragEnd(0),
        child: _finger.listen(panel),
      );
    }
<<<<<<< HEAD
    // At the foot too, so that the panel keeps its state as the window's width
    // changes.
    if (transitionBuilder case final transition?) {
      panel = transition(
        context,
        dialog && !_spring.reduced
            ? _spring.presence
            : kAlwaysCompleteAnimation,
        secondaryAnimation,
        panel,
      );
    }
    final sheet = _SheetScope(host: _host, isDialog: dialog, child: panel);
=======
    final sheet = DialogHead(
      onKeep: () => _keepsHead = true,
      child: _SheetScope(host: _host, isDialog: dialog, child: panel),
    );
>>>>>>> d66a31bc66971f8a946369bee154ebcc06b5ab7d
    // It stands on the shell's navigation bar the nearest toaster keeps
    // clear (not on a page's foot, which it covers), or on the keyboard
    // where that is taller; the bar under it takes the bottom inset.
    final page = escapeCloses(
      context,
      onEscape: () => _close(RawOpenChangeReason.escape),
      KeptFloorBuilder(
        route: this,
        builder: (context, kept) {
          final floor = coversNavigationBar || dialog
              ? 0.0
              : math.max(0.0, kept - round.bottom);
          _under = math.max(media.viewInsets.bottom, floor);
          return Padding(
            padding:
                round +
                (dialog
                    ? const EdgeInsets.all(_besideDialog) +
                          media.padding.copyWith(
                            bottom: math.max(_under, media.padding.bottom),
                          )
                    : EdgeInsets.only(top: top, bottom: _under)),
            child: _SheetLayout(
              route: this,
              isDialog: dialog,
              round: round,
              child: Semantics(
                container: true,
                scopesRoute: true,
                namesRoute: true,
                explicitChildNodes: true,
                role: dialog ? SemanticsRole.dialog : SemanticsRole.none,
                label:
                    semanticLabel ??
                    (dialog ? words.dialogLabel : words.bottomSheetLabel),
                onDismiss: () => _close(RawOpenChangeReason.escape),
                child: MediaQuery(
                  data:
                      KeptFloorBuilder.standingOn(
                            _atSides(media, part.width),
                            floor,
                          )
                          .removeViewInsets(removeBottom: true)
                          .removePadding(
                            removeTop: useSafeArea || dialog,
                            removeLeft: dialog,
                            removeRight: dialog,
                            removeBottom: dialog,
                          ),
                  child: sheet,
                ),
              ),
            ),
          );
        },
      ),
    );
    return SheetStatusBarScrollToTop(controller: _scroll, child: page);
  }

  // A sheet narrower than its [room] is clear of a notch at the window's side.
  MediaQueryData _atSides(MediaQueryData media, double room) {
    final widest = constraints?.maxWidth ?? double.infinity;
    final free = (room - widest) / 2;
    if (free <= 0) return media;
    EdgeInsets less(EdgeInsets insets) => insets.copyWith(
      left: math.max(0, insets.left - free),
      right: math.max(0, insets.right - free),
    );
    return media.copyWith(
      padding: less(media.padding),
      viewPadding: less(media.viewPadding),
    );
  }

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => _spring.reduced && !_dragged
      ? FadeTransition(opacity: animation, child: child)
      : transitionBuilder == null && _standsInMiddle(context)
      ? FadeTransition(opacity: animation.drive(_dialogFade), child: child)
      : child;

  // What a dialog leaves free round it at the least.
  static const double _besideDialog = 16;

  // Solid by half its way, so that a flat face is not seen through for long; a
  // spring may pass 1.
  static final Animatable<double> _dialogFade = Animatable.fromCallback(
    (t) => (t * 2).clamp(0.0, 1.0),
  );

  bool _standsInMiddle(BuildContext context) {
    final from = dialogFrom;
    return from != null && _partOfSheet(context).width >= from;
  }

  // As a dialog it stands where the dialogs do: on a table in the upper half.
  Rect _partOf(BuildContext context) => _standsInMiddle(context)
      ? screenPartOf(
          context,
          toward: AlignmentDirectional.topStart,
          anchorPoint: anchorPoint,
          lieOverFold: false,
        )
      : _partOfSheet(context);

  // Over a hinge on a table the keyboard takes the lower part.
  Rect _partOfSheet(BuildContext context) => screenPartOf(
    context,
    toward: MediaQuery.viewInsetsOf(context).bottom > 0
        ? AlignmentDirectional.topStart
        : AlignmentDirectional.bottomStart,
    anchorPoint: anchorPoint,
  );
}

/// A [RawBottomSheetRoute] as a page for a [Navigator]'s list of pages, as
/// routers use it.
///
/// A new page with the same key changes [builder], [semanticLabel],
/// [barrierDismissible] and [onOpenChangeRequested] of the open sheet;
/// everything else stays as it was when it opened.
///
/// ```dart
/// Navigator(
///   pages: [
///     const RawPage<void>(
///       transitionsBuilder: FadeUpwardsPageTransitionsBuilder(),
///       child: Text('Recipe'),
///     ),
///     RawBottomSheetPage<void>(
///       builder: (context, details) => const Text('Share'),
///     ),
///   ],
///   onDidRemovePage: (page) {},
/// )
/// ```
///
/// {@category Overlays & routes}
class RawBottomSheetPage<T> extends Page<T> {
  /// A sheet page with the panel that [builder] draws.
  const RawBottomSheetPage({
    required this.builder,
    this.snapSizes,
    this.initialSize,
    this.sheetController,
    this.enableDrag = true,
    this.useSafeArea = false,
    this.coversNavigationBar = false,
    this.constraints,
    this.dialogFrom,
    this.transitionBuilder,
    this.motion,
    this.closeMotion,
    @Deprecated(
      'Use motion: RawMotion.spring(dampingRatio: ..., stiffness: ...). This was deprecated in ui_core 3.1.0.',
    )
    this.dampingRatio = 1,
    @Deprecated(
      'Use motion: RawMotion.spring(dampingRatio: ..., stiffness: ...). This was deprecated in ui_core 3.1.0.',
    )
    this.stiffness = 700,
    @Deprecated(
      'Use closeMotion: RawMotion.spring(dampingRatio: ..., stiffness: ...). This was deprecated in ui_core 3.1.0.',
    )
    this.closeDampingRatio,
    @Deprecated(
      'Use closeMotion: RawMotion.spring(dampingRatio: ..., stiffness: ...). This was deprecated in ui_core 3.1.0.',
    )
    this.closeStiffness,
    this.barrierColor = const Color(0x66000000),
    this.barrierBuilder,
    this.barrierLabel,
    this.barrierDismissible = true,
    this.semanticLabel,
    this.anchorPoint,
    this.onOpenChangeRequested,
    super.key,
    super.canPop,
    super.onPopInvoked,
    super.name,
    super.arguments,
    super.restorationId,
  });

  /// Builds the panel ([RawBottomSheetRoute.builder]).
  final RawBottomSheetBuilder builder;

  /// The sizes it can rest at ([RawBottomSheetRoute.snapSizes]); null makes it
  /// as high as its content.
  final List<double>? snapSizes;

  /// The size it opens at ([RawBottomSheetRoute.initialSize]).
  final double? initialSize;

  /// Resizes it from outside ([RawBottomSheetRoute.sheetController]).
  final RawBottomSheetController? sheetController;

  /// Whether it can be dragged.
  final bool enableDrag;

  /// Whether it stays below the status bar or notch.
  final bool useSafeArea;

  /// Whether it covers the navigation bar
  /// ([RawBottomSheetRoute.coversNavigationBar]).
  final bool coversNavigationBar;

  /// The smallest and the largest size of the sheet
  /// ([RawBottomSheetRoute.constraints]); null: as wide as the window.
  final BoxConstraints? constraints;

  /// The window width from which it opens in the middle as a dialog
  /// ([RawBottomSheetRoute.dialogFrom]); null for never.
  final double? dialogFrom;

  /// Draws how it comes and goes as a dialog
  /// ([RawBottomSheetRoute.transitionBuilder]).
  final RouteTransitionsBuilder? transitionBuilder;

  /// The point that chooses its half of a folding screen
  /// ([RawBottomSheetRoute.anchorPoint]).
  final Offset? anchorPoint;

  /// How it opens, settles and closes; with Reduce Motion it fades. Null is
  /// `RawMotion.spring(dampingRatio: 1, stiffness: 700)`, or the old
  /// [dampingRatio] and [stiffness].
  ///
  /// A timed motion runs as a spring of the same duration, unless it is
  /// [RawTimedMotion.exact].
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

  /// The barrier's colour.
  final Color barrierColor;

  /// Draws the barrier in place of [barrierColor].
  final RawBarrierBuilder? barrierBuilder;

  /// The barrier's name for a screen reader; null uses
  /// [RawWidgetsLocalizations.modalBarrierDismissLabel].
  final String? barrierLabel;

  /// Whether a tap on the barrier closes it.
  final bool barrierDismissible;

  /// The sheet's name for a screen reader; null uses
  /// [RawWidgetsLocalizations.bottomSheetLabel].
  final String? semanticLabel;

  /// Asked before the user closes it
  /// ([RawBottomSheetRoute.onOpenChangeRequested]). A [canPop] that is false
  /// refuses first.
  final RawOpenChangeRequestCallback? onOpenChangeRequested;

  @override
  Route<T> createRoute(BuildContext context) =>
      _PageBasedRawBottomSheetRoute<T>(this);
}

// RawBottomSheetPage's route: it reads the page it holds now.
class _PageBasedRawBottomSheetRoute<T> extends RawBottomSheetRoute<T> {
  _PageBasedRawBottomSheetRoute(RawBottomSheetPage<T> page)
    : super(
        builder: page.builder,
        snapSizes: page.snapSizes,
        initialSize: page.initialSize,
        sheetController: page.sheetController,
        enableDrag: page.enableDrag,
        useSafeArea: page.useSafeArea,
        coversNavigationBar: page.coversNavigationBar,
        constraints: page.constraints,
        dialogFrom: page.dialogFrom,
        transitionBuilder: page.transitionBuilder,
        motion: page.motion,
        closeMotion: page.closeMotion,
        dampingRatio: page.dampingRatio,
        stiffness: page.stiffness,
        closeDampingRatio: page.closeDampingRatio,
        closeStiffness: page.closeStiffness,
        barrierColor: page.barrierColor,
        barrierBuilder: page.barrierBuilder,
        barrierLabel: page.barrierLabel,
        barrierDismissible: page.barrierDismissible,
        semanticLabel: page.semanticLabel,
        anchorPoint: page.anchorPoint,
        onOpenChangeRequested: page.onOpenChangeRequested,
        settings: page,
      );

  RawBottomSheetPage<T> get _page => settings as RawBottomSheetPage<T>;

  @override
  RawBottomSheetBuilder get builder => _page.builder;

  @override
  String? get semanticLabel => _page.semanticLabel;

  @override
  bool get barrierDismissible => _page.barrierDismissible;

  @override
  RawOpenChangeRequestCallback? get onOpenChangeRequested =>
      _page.onOpenChangeRequested;
}

/// A page that slides up over the whole screen. It can't be dragged; use a
/// [RawBottomSheetRoute] for that. With Reduce Motion it fades.
///
/// Escape and Android's back button close it; a [PopScope] or
/// [onOpenChangeRequested] can refuse.
///
/// ```dart
/// RawSheetRoute<void>(builder: (context) => const Text('Edit recording'))
/// ```
///
/// {@category Overlays & routes}
class RawSheetRoute<T> extends PageRoute<T> with RawRouteCloseRequests<T> {
  /// A full-screen page that [builder] draws. [motion] and [closeMotion] work
  /// as in a [RawBottomSheetRoute].
  RawSheetRoute({
    required this.builder,
    this.semanticLabel,
    RawMotion? motion,
    RawMotion? closeMotion,
    @Deprecated(
      'Use motion: RawMotion.spring(dampingRatio: ..., stiffness: ...). This was deprecated in ui_core 3.1.0.',
    )
    double dampingRatio = 1,
    @Deprecated(
      'Use motion: RawMotion.spring(dampingRatio: ..., stiffness: ...). This was deprecated in ui_core 3.1.0.',
    )
    double stiffness = 700,
    @Deprecated(
      'Use closeMotion: RawMotion.spring(dampingRatio: ..., stiffness: ...). This was deprecated in ui_core 3.1.0.',
    )
    double? closeDampingRatio,
    @Deprecated(
      'Use closeMotion: RawMotion.spring(dampingRatio: ..., stiffness: ...). This was deprecated in ui_core 3.1.0.',
    )
    double? closeStiffness,
    this.onOpenChangeRequested,
    super.settings,
  }) : assert(dampingRatio > 0 && stiffness > 0),
       assert((closeDampingRatio ?? 1) > 0 && (closeStiffness ?? 1) > 0),
       _spring = RouteSpring(
         motion: motion,
         closeMotion: closeMotion,
         dampingRatio: dampingRatio,
         stiffness: stiffness,
         closeDampingRatio: closeDampingRatio,
         closeStiffness: closeStiffness,
       ),
       super(fullscreenDialog: true);

  /// Builds the page, with its background.
  final WidgetBuilder builder;

  /// The page's name for a screen reader; null uses
  /// [RawWidgetsLocalizations.bottomSheetLabel].
  final String? semanticLabel;

  /// Asked before the user closes it, with Escape or Android's back button;
  /// return false to refuse. Null allows everything.
  final RawOpenChangeRequestCallback? onOpenChangeRequested;

  @override
  RawOpenChangeRequestCallback? get closeRequest => onOpenChangeRequested;

  final RouteSpring _spring;
  final RouteFocusReturn _focus = RouteFocusReturn();

  @override
  bool get maintainState => true;
  @override
  Color? get barrierColor => null;
  @override
  String? get barrierLabel => null;
  @override
  Duration get transitionDuration => const Duration(milliseconds: 300);

  @override
  void install() {
    _focus.capture();
    super.install();
    _spring.attach(controller!);
  }

  @override
  Simulation createSimulation({required bool forward}) =>
      _spring.simulation(navigator!.context, to: forward ? 1 : 0);

  @override
  bool didPop(T? result) {
    final popped = super.didPop(result);
    if (popped) _focus.giveBack();
    return popped;
  }

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => escapeCloses(
    context,
    onEscape: () => requestClose(RawOpenChangeReason.escape),
    Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label:
          semanticLabel ?? RawWidgetsLocalizations.of(context).bottomSheetLabel,
      child: SizedBox.expand(child: Builder(builder: builder)),
    ),
  );

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => _spring.reduced
      ? FadeTransition(opacity: animation, child: child)
      : SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 1),
            end: Offset.zero,
          ).animate(_spring.presence),
          child: child,
        );
}

// The panel's height as a share of the room.
class _SizeShare extends Animation<double>
    with AnimationWithParentMixin<double> {
  _SizeShare(this.route);

  final RawBottomSheetRoute<Object?> route;

  @override
  Animation<double> get parent => route._size ?? kAlwaysCompleteAnimation;

  @override
  double get value {
    final size = route._dialog ? route._max : route._size?.value ?? route._min;
    if (route._snaps) return size.clamp(0.0, 1.0);
    final room = route._room;
    if (room <= 0) return 1;
    return (math.min(route._content * size, room) / room).clamp(0.0, 1.0);
  }
}

class _RouteHost implements _SheetHost {
  _RouteHost(this.route);

  final RawBottomSheetRoute<Object?> route;

  @override
  double get share => route._share.value;

  @override
  List<double> get stops => route._stops;

  @override
  double get stop => route._stop;

  @override
  Future<void> animateToSize(double size) => route._animateToSize(size);

  @override
  void jumpToSize(double size) => route._jumpToSize(size);

  @override
  void close() => route._close();

  @override
  Listenable get changes => route._size!;

  @override
  ValueListenable<bool> get dragging => route._dragging;

  @override
  bool get canDrag => route.enableDrag && !route._dialog;

  @override
  bool get isTaken => route._finger.isTaken;

  @override
  void dragStart() => route._dragStart();

  @override
  void dragUpdate(double dy) => route._dragUpdate(dy, stretch: true);

  @override
  void dragEnd(double velocity) => route._dragEnd(velocity);
}

// The sheet's own drag, for the content's scroll view to hand over.
class _SheetDrag implements SheetDragTarget {
  _SheetDrag(this.route);

  final RawBottomSheetRoute<Object?> route;

  @override
  bool get canGrow =>
      !route._dialog &&
      (route.animation!.value < 1 || (route._size?.value ?? 1) < route._max);

  @override
  bool get atLargest => !canGrow;

  @override
  void dragStart() => route._dragStart();

  @override
  double dragUpdate(double dy, {bool stretch = true}) =>
      route._dragUpdate(dy, stretch: stretch);

  @override
  void dragEnd(double velocity) => route._dragEnd(velocity);

  @override
  void dragAbandon() => route._dragAbandon();
}

// Lays the panel out at its size, at the room's foot, slid down by how far
// it is from open; or in the room's middle, a little under it until it is open.
class _SheetLayout extends SingleChildRenderObjectWidget {
  const _SheetLayout({
    required this.route,
    required this.isDialog,
    required this.round,
    required super.child,
  });

  final RawBottomSheetRoute<Object?> route;
  final bool isDialog;
  final EdgeInsets round;

  // One route, one layout: the route is the same in every build.
  @override
  _RenderSheetLayout createRenderObject(BuildContext context) =>
      _RenderSheetLayout(route, isDialog, round);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderSheetLayout renderObject,
  ) => renderObject
    ..isDialog = isDialog
    ..round = round;
}

class _RenderSheetLayout extends RenderShiftedBox {
  _RenderSheetLayout(this._route, this._isDialog, this._round) : super(null);

  final RawBottomSheetRoute<Object?> _route;

  bool get isDialog => _isDialog;
  bool _isDialog;
  set isDialog(bool value) {
    if (_isDialog == value) return;
    _isDialog = value;
    markNeedsLayout();
  }

  // What is round the sheet's part of a folding screen.
  EdgeInsets get round => _round;
  EdgeInsets _round;
  set round(EdgeInsets value) {
    if (_round == value) return;
    _round = value;
    markNeedsLayout();
  }

  // How far under its place a dialog begins.
  static const double _dialogRise = 24;

  // The height a dialog had that keeps its head: it is the one in the middle.
  double? _opened;

  double _dialogTop(double room, double height) {
    if (!_route._keepsHead) return (room - height) / 2;
    final opened = _opened ??= height;
    return math.max(0, math.min((room - opened) / 2, room - height));
  }

  Listenable? _listening;

  void _listen() {
    final size = _route._size;
    _listening = Listenable.merge([?size, _route.animation]);
    _listening!.addListener(markNeedsLayout);
  }

  void _unlisten() {
    _listening?.removeListener(markNeedsLayout);
    _listening = null;
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _listen();
  }

  @override
  void detach() {
    _unlisten();
    super.detach();
  }

  @override
  void performLayout() {
    size = constraints.biggest;
    final child = this.child;
    if (child == null) return;
    final route = _route;
    final room = size.height;
    route._room = room;
    final within = (route.constraints ?? BoxConstraints(minWidth: size.width))
        .enforce(BoxConstraints.loose(size));
    final units = _isDialog ? route._max : route._size?.value ?? route._min;
    double height;
    if (route._snaps) {
      height = (units.clamp(0.0, 1.0)) * room;
      child.layout(
        within.copyWith(minHeight: height, maxHeight: height),
        parentUsesSize: true,
      );
    } else {
      child.layout(within, parentUsesSize: true);
      height = child.size.height;
      route._content = height;
    }
    // The barrier's node stops at the sheet's top (and the keyboard under
    // it), as Material's modal bottom sheet's does; round a dialog it is whole.
    // In one half of a book it is the other half.
    route._barrierClip.value = _isDialog
        ? EdgeInsets.zero
        : round.right > 0
        ? EdgeInsets.only(left: round.left + size.width)
        : round.left > 0
        ? EdgeInsets.only(right: size.width)
        : EdgeInsets.only(
            bottom: math.min(height, room) + route._under + round.bottom,
          );
    final c = route.animation!.value;
    final shown = route._spring.reduced && !route._dragged
        ? 1.0
        : c.clamp(0.0, 1.0);
<<<<<<< HEAD
    final rise = route.transitionBuilder == null ? _dialogRise : 0.0;
=======
    if (!_isDialog) _opened = null;
>>>>>>> d66a31bc66971f8a946369bee154ebcc06b5ab7d
    final data = child.parentData! as BoxParentData;
    // In the middle on whole pixels, so that its words and lines stay sharp.
    data.offset = Offset(
      ((size.width - child.size.width) / 2).roundToDouble(),
      _isDialog
<<<<<<< HEAD
          ? ((room - height) / 2).roundToDouble() + rise * (1 - shown)
=======
          ? _dialogTop(room, height).roundToDouble() + _dialogRise * (1 - shown)
>>>>>>> d66a31bc66971f8a946369bee154ebcc06b5ab7d
          // Its shadow leaves the window with it.
          : room - height * shown + rawShadowWay(shown),
    );
  }

  @override
  bool hitTestSelf(Offset position) => false;
}

// The open sheet, for its drag handle and its panel.
class _SheetScope extends InheritedWidget {
  const _SheetScope({
    required this.host,
    required this.isDialog,
    required super.child,
  });

  final _SheetHost host;
  final bool isDialog;

  @override
  bool updateShouldNotify(_SheetScope oldWidget) =>
      host != oldWidget.host || isDialog != oldWidget.isDialog;
}

class _GrowIntent extends Intent {
  const _GrowIntent();
}

class _ShrinkIntent extends Intent {
  const _ShrinkIntent();
}

/// The drag handle of a [RawBottomSheetRoute]. It can also be pressed: it moves
/// the sheet to its next size, and closes a sheet that has only one. The up and
/// down arrow keys resize it.
///
/// It is empty when the sheet stands in the middle as a dialog. Its states
/// contain [WidgetState.dragged] while the sheet is dragged.
///
/// ```dart
/// RawBottomSheetDragHandle(
///   builder: (context, states) => const SizedBox(width: 32, height: 4),
/// )
/// ```
///
/// {@category Overlays & routes}
class RawBottomSheetDragHandle extends StatelessWidget {
  /// A drag handle that [builder] draws.
  const RawBottomSheetDragHandle({
    super.key,
    required this.builder,
    this.semanticLabel,
    this.mouseCursor,
  });

  /// Draws the handle for its states.
  final Widget Function(BuildContext context, Set<WidgetState> states) builder;

  /// The mouse cursor; a [WidgetStateMouseCursor] can differ by state. Null
  /// uses the click cursor.
  final MouseCursor? mouseCursor;

  /// The handle's name for a screen reader; null uses
  /// [RawWidgetsLocalizations.dragHandleLabel].
  final String? semanticLabel;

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
        ObjectFlagProperty<Widget Function(BuildContext, Set<WidgetState>)>.has(
          'builder',
          builder,
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }

  @override
  Widget build(BuildContext context) {
    final sheet = context.dependOnInheritedWidgetOfExactType<_SheetScope>();
    if (sheet != null && sheet.isDialog) return const SizedBox.shrink();
    final host = sheet?.host;
    final words = RawWidgetsLocalizations.of(context);
    final label = semanticLabel ?? words.dragHandleLabel;
    if (host == null) {
      // Outside a sheet: painted, but it moves nothing.
      return RawButton(
        semanticLabel: label,
        excludeSemantics: true,
        minimumSize: const Size(40, 40),
        mouseCursor: mouseCursor,
        builder: (context, states, _) => builder(context, states),
      );
    }
    // A handle that sizes its sheet says larger and smaller (a read of one
    // flag after the first).
    RawWebSemantics.ensure();
    return ListenableBuilder(
      listenable: Listenable.merge([host.changes, host.dragging]),
      builder: (context, _) {
        final dragged = host.dragging.value;
        final stops = host.stops;
        final at = stops.indexOf(host.stop);
        final larger = at + 1 < stops.length ? stops[at + 1] : null;
        final smaller = at > 0 ? stops[at - 1] : null;
        void grow() => host.animateToSize(larger!);
        void shrink() => host.animateToSize(smaller!);
        // Its size, said as a share of the room: on the web a slider with no
        // value says a bare counter.
        String? share(double? size) => size == null || stops.length == 1
            ? null
            : words.formatPercent(size);
        void press() => stops.length == 1
            ? host.close()
            : host.animateToSize(larger ?? stops.first);
        return MergeSemantics(
          child: Semantics(
            value: share(host.stop),
            increasedValue: share(larger),
            decreasedValue: share(smaller),
            onIncrease: larger == null ? null : grow,
            onDecrease: smaller == null ? null : shrink,
            child: _HandleDrag(
              host: host,
              onPressed: press,
              child: RawButton(
                onPressed: press,
                mouseCursor: mouseCursor,
                semanticLabel: label,
                excludeSemantics: true,
                minimumSize: const Size(40, 40),
                shortcuts: const {
                  SingleActivator(LogicalKeyboardKey.arrowUp): _GrowIntent(),
                  SingleActivator(LogicalKeyboardKey.arrowDown):
                      _ShrinkIntent(),
                },
                actions: {
                  _GrowIntent: CallbackAction<_GrowIntent>(
                    onInvoke: (_) => larger == null ? null : grow(),
                  ),
                  _ShrinkIntent: CallbackAction<_ShrinkIntent>(
                    onInvoke: (_) => smaller == null ? null : shrink(),
                  ),
                },
                builder: (context, states, _) => builder(
                  context,
                  dragged
                      ? Set.unmodifiable({...states, WidgetState.dragged})
                      : states,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

// The handle's own drag of its sheet, taken at the first move so the sheet
// follows the finger from there: the sheet's drag, started on a button,
// waits for the touch slop and then jumps to the finger. Let go within the
// slop, slowly, it was a press.
class _HandleDrag extends StatefulWidget {
  const _HandleDrag({
    required this.host,
    required this.onPressed,
    required this.child,
  });

  final _SheetHost host;
  final VoidCallback onPressed;
  final Widget child;

  @override
  State<_HandleDrag> createState() => _HandleDragState();
}

class _HandleDragState extends State<_HandleDrag> {
  // Where the finger went down and where it is, down the screen.
  double _from = 0;
  double _at = 0;
  PointerDeviceKind _kind = PointerDeviceKind.touch;

  void _start(DragStartDetails details) {
    _from = _at = details.globalPosition.dy;
    _kind = details.kind ?? PointerDeviceKind.touch;
    widget.host.dragStart();
  }

  void _update(DragUpdateDetails details) {
    _at = details.globalPosition.dy;
    widget.host.dragUpdate(details.primaryDelta ?? 0);
  }

  void _end(DragEndDetails details) {
    final velocity = details.primaryVelocity ?? 0;
    final slop = computeHitSlop(
      _kind,
      MediaQuery.maybeGestureSettingsOf(context),
    );
    final pressed =
        !widget.host.isTaken &&
        (_at - _from).abs() < slop &&
        velocity.abs() < kMinFlingVelocity;
    widget.host.dragEnd(pressed ? 0 : velocity);
    if (pressed) widget.onPressed();
  }

  @override
  Widget build(BuildContext context) => RawGestureDetector(
    // The handle says its sizes itself.
    excludeFromSemantics: true,
    gestures: widget.host.canDrag ? _gestures : const {},
    child: widget.child,
  );

  Map<Type, GestureRecognizerFactory> get _gestures => {
    VerticalDragGestureRecognizer:
        GestureRecognizerFactoryWithHandlers<VerticalDragGestureRecognizer>(
          () => VerticalDragGestureRecognizer(debugOwner: this),
          (drag) => drag
            // Any move down or up takes it.
            ..gestureSettings = const DeviceGestureSettings(touchSlop: 0)
            ..dragStartBehavior = DragStartBehavior.down
            ..onStart = _start
            ..onUpdate = _update
            ..onEnd = _end
            ..onCancel = () => widget.host.dragEnd(0),
        ),
  };
}
