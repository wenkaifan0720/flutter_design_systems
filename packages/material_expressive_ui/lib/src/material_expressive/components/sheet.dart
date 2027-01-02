/// Bottom sheets.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart' show SchedulerBinding, SchedulerPhase;
import 'package:flutter/services.dart'
    show PredictiveBackEvent, SystemMouseCursors;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../elevation.dart';
import '../component_themes.dart';
import '../parts/gesture_focus.dart';
import '../internal/tokens/tokens.g.dart';
import '../motion.dart';
import '../states.dart';
import '../strings.dart';
import '../theme.dart';
import 'overlays.dart' show ExpressiveBackHandleRoute;
import 'sheet_page.dart';
import '../parts/corners.dart';
import '../parts/part_style.dart';
import '../parts/style_layers.dart';
import 'page.dart'
    show
        ExpressivePage,
        ExpressivePredictiveBackRoute,
        ExpressivePredictiveBackTransition;

// --- The sheet ---------------------------------------------------------------

/// How far a bottom sheet is open.
enum ExpressiveSheetValue {
  /// It is closed.
  hidden,

  /// Half as high as the screen, or as high as its content when that is less.
  partiallyExpanded,

  /// As high as its content, up to the whole screen.
  expanded,
}

/// Opens and closes an [ExpressiveBottomSheet]. Use one for each sheet, and
/// dispose it yourself.
class ExpressiveSheetController extends ChangeNotifier {
  _ExpressiveBottomSheetState? _sheet;

  /// Whether it opens as soon as it is built.
  bool _showOnAttach = false;

  /// How far the sheet is open, or was before it started to move.
  ExpressiveSheetValue get currentValue =>
      _sheet?._current ?? ExpressiveSheetValue.hidden;

  /// How far the sheet will be open when it has stopped.
  ExpressiveSheetValue get targetValue =>
      _sheet?._target ?? ExpressiveSheetValue.hidden;

  /// Whether the sheet is open or opening.
  bool get isVisible => targetValue != ExpressiveSheetValue.hidden;

  /// Whether the sheet can be half open.
  bool get hasPartiallyExpandedState =>
      _sheet?._anchors?.containsKey(ExpressiveSheetValue.partiallyExpanded) ??
      false;

  /// Whether the sheet can be fully open.
  bool get hasExpandedState =>
      _sheet?._anchors?.containsKey(ExpressiveSheetValue.expanded) ?? false;

  /// The distance from the top to the sheet; null before it is laid out.
  double? get offset => _sheet?._anchors == null ? null : _sheet!._position;

  /// Opens the sheet halfway, or fully when it can't be half open.
  Future<void> show() {
    final sheet = _sheet;
    if (sheet == null) {
      _showOnAttach = true;
      return Future<void>.value();
    }
    return sheet._show();
  }

  /// Closes the sheet.
  Future<void> hide() =>
      _sheet?._animateTo(ExpressiveSheetValue.hidden, _hideMotion) ??
      Future<void>.value();

  /// Opens the sheet fully.
  Future<void> expand() =>
      _sheet?._animateTo(ExpressiveSheetValue.expanded, _showMotion) ??
      Future<void>.value();

  /// Opens the sheet halfway.
  Future<void> partialExpand() =>
      _sheet?._animateTo(ExpressiveSheetValue.partiallyExpanded, _hideMotion) ??
      Future<void>.value();

  void _changed() => notifyListeners();
}

/// The spring with which it opens.
const ExpressiveMotionKey _showMotion = ExpressiveMotionKey.defaultSpatial;

/// The spring with which it closes.
const ExpressiveMotionKey _hideMotion = ExpressiveMotionKey.fastEffects;

/// The spring with which it returns after a back gesture.
const ExpressiveMotionKey _backMotion = ExpressiveMotionKey.defaultEffects;

/// A bottom sheet over a page that can still be used. Give it the whole screen
/// to be in, such as in a `Stack`.
///
/// It is closed at first; open it with a [controller]. For a sheet that covers
/// the page use [showExpressiveBottomSheet].
class ExpressiveBottomSheet extends StatefulWidget {
  /// A sheet with [child].
  const ExpressiveBottomSheet({
    required this.child,
    this.controller,
    this.initialValue = ExpressiveSheetValue.hidden,
    this.skipPartiallyExpanded = false,
    this.gesturesEnabled = true,
    this.dragHandle = const ExpressiveSheetDragHandle(),
    this.onDismissRequest,
    this.confirmHide,
    this.predictiveBackProgress,
    this.style,
    super.key,
  });

  /// Its style, over [ExpressiveThemeData.bottomSheetTheme].
  final ExpressiveComponentThemeData? style;

  /// What it holds.
  final Widget child;

  /// Opens and closes it; null creates one.
  final ExpressiveSheetController? controller;

  /// How far it is open at first.
  final ExpressiveSheetValue initialValue;

  /// Whether it can't be half open.
  final bool skipPartiallyExpanded;

  /// Whether it can be dragged.
  final bool gesturesEnabled;

  /// The handle above the content, which can be pressed too; null for none.
  final Widget? dragHandle;

  /// Called when the user has closed it. Remove it then.
  final VoidCallback? onDismissRequest;

  /// Asked before the user closes it; return false to keep it open.
  final bool Function()? confirmHide;

  /// How far a back gesture has gone, from 0 to 1, which makes the sheet
  /// smaller; null for none.
  final ValueListenable<double>? predictiveBackProgress;

  /// The key of the sheet's surface.
  static const Key containerKey = ValueKey<String>(
    'expressive-sheet:container',
  );

  @override
  State<ExpressiveBottomSheet> createState() => _ExpressiveBottomSheetState();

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
      ..add(
        DiagnosticsProperty<ExpressiveSheetController?>(
          'controller',
          controller,
          defaultValue: null,
        ),
      )
      ..add(
        EnumProperty<ExpressiveSheetValue>(
          'initialValue',
          initialValue,
          defaultValue: ExpressiveSheetValue.hidden,
        ),
      )
      ..add(
        FlagProperty(
          'skipPartiallyExpanded',
          value: skipPartiallyExpanded,
          ifTrue: 'skipPartiallyExpanded',
        ),
      )
      ..add(
        DiagnosticsProperty<bool>(
          'gesturesEnabled',
          gesturesEnabled,
          defaultValue: true,
        ),
      )
      ..add(
        ObjectFlagProperty<VoidCallback?>.has(
          'onDismissRequest',
          onDismissRequest,
        ),
      )
      ..add(
        ObjectFlagProperty<bool Function()?>.has('confirmHide', confirmHide),
      )
      ..add(
        DiagnosticsProperty<ValueListenable<double>?>(
          'predictiveBackProgress',
          predictiveBackProgress,
          defaultValue: null,
        ),
      );
  }
}

class _ExpressiveBottomSheetState extends State<ExpressiveBottomSheet>
    with SingleTickerProviderStateMixin {
  /// Where the top of the sheet is while it moves.
  late final AnimationController _offset = AnimationController.unbounded(
    vsync: this,
  )..addListener(_onOffset);

  ExpressiveSheetController? _ownController;
  ExpressiveSheetController get _controller =>
      widget.controller ?? (_ownController ??= ExpressiveSheetController());

  late ExpressiveSheetValue _current = widget.initialValue;
  late ExpressiveSheetValue _target = widget.initialValue;

  /// Where the sheet is going.
  ExpressiveSheetValue? _animatingTo;
  Completer<void>? _arrival;

  bool _dragging = false;
  bool _showPending = false;

  /// The places where the sheet can stay.
  Map<ExpressiveSheetValue, double>? _anchors;
  double _fullHeight = 0;
  double _sheetHeight = 0;
  double _sheetWidth = 0;

  /// The height of the status bar.
  double _topInset = 0;

  /// The height of the on-screen keyboard.
  double _keyboard = 0;

  /// Whether the on-screen keyboard is open.
  bool _overKeyboard = false;
  final ValueNotifier<double> _topPadding = ValueNotifier<double>(0);

  late final _SheetScrollController _scroll = _SheetScrollController(this);

  @override
  void initState() {
    super.initState();
    _attach(_controller);
  }

  void _attach(ExpressiveSheetController controller) {
    controller._sheet = this;
    if (controller._showOnAttach) {
      controller._showOnAttach = false;
      _showPending = true;
    }
  }

  @override
  void didUpdateWidget(ExpressiveBottomSheet oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      final previous = oldWidget.controller ?? _ownController;
      if (previous?._sheet == this) previous!._sheet = null;
      _attach(_controller);
    }
  }

  @override
  void dispose() {
    if (_controller._sheet == this) _controller._sheet = null;
    _ownController?.dispose();
    _arrive();
    _offset.dispose();
    _topPadding.dispose();
    _scroll.dispose();
    super.dispose();
  }

  bool get _moving => _dragging || _offset.isAnimating;

  bool get _gesturesActive =>
      widget.gesturesEnabled && _current != ExpressiveSheetValue.hidden;

  double get _minAnchor => _anchors!.values.reduce(math.min);

  double get _maxAnchor => _anchors!.values.reduce(math.max);

  /// Where the top of the sheet is now.
  double get _position {
    if (_moving) return _offset.value;
    return _anchors?[_current] ?? _fullHeight;
  }

  void _onOffset() {
    final arrived = _animatingTo;
    if (arrived != null && !_offset.isAnimating) {
      _animatingTo = null;
      _current = arrived;
      _changed();
      _arrive();
    }
  }

  /// Tells the controller and builds the sheet again.
  void _changed() {
    _controller._changed();
    if (!mounted) return;
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      _afterLayout(() => setState(() {}));
    } else {
      setState(() {});
    }
  }

  void _arrive() {
    final arrival = _arrival;
    _arrival = null;
    if (arrival != null && !arrival.isCompleted) arrival.complete();
  }

  /// Finds the places where the sheet can stay, and returns where its top is.
  double _place(double fullHeight, double sheetHeight) {
    final previous = _anchors;
    _fullHeight = fullHeight;
    _sheetHeight = sheetHeight;
    final anchors = <ExpressiveSheetValue, double>{
      ExpressiveSheetValue.hidden: fullHeight,
      if (!widget.skipPartiallyExpanded)
        ExpressiveSheetValue.partiallyExpanded:
            fullHeight -
            math.min(
              fullHeight * ExpressiveBottomSheetBehavior.partialHeightFraction +
                  _keyboard,
              sheetHeight,
            ),
      if (sheetHeight != 0)
        ExpressiveSheetValue.expanded: math.max(0, fullHeight - sheetHeight),
    };
    _anchors = anchors;
    // `AnchoredDraggableState.updateAnchors`: new anchors retarget the
    // sheet; the same anchors leave it be.
    final changed = !mapEquals(previous, anchors);
    final partial = previous?[ExpressiveSheetValue.partiallyExpanded];
    final converged =
        !_overKeyboard &&
        partial != null &&
        partial == previous?[ExpressiveSheetValue.expanded];
    _overKeyboard = _keyboard > 0;
    final target = changed
        ? _retarget(_target, anchors, promote: converged)
        : _target;
    if (!_moving && (target != _current || target != _target)) {
      _current = target;
      _target = target;
      _afterLayout(_changed);
    }
    if (_showPending) {
      _showPending = false;
      _afterLayout(_show);
    }
    final position = _position;
    final padding = (_topInset - position).clamp(0.0, _topInset);
    if (padding != _topPadding.value) {
      _afterLayout(() => _topPadding.value = padding);
    }
    return position;
  }

  void _afterLayout(VoidCallback callback) =>
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (mounted) callback();
      });

  /// Where the sheet goes when its places change.
  ExpressiveSheetValue _retarget(
    ExpressiveSheetValue value,
    Map<ExpressiveSheetValue, double> anchors, {
    required bool promote,
  }) {
    final expanded = anchors.containsKey(ExpressiveSheetValue.expanded);
    switch (value) {
      case ExpressiveSheetValue.hidden:
        return ExpressiveSheetValue.hidden;
      case ExpressiveSheetValue.partiallyExpanded:
        if (promote && expanded) return ExpressiveSheetValue.expanded;
        if (anchors.containsKey(ExpressiveSheetValue.partiallyExpanded)) {
          return ExpressiveSheetValue.partiallyExpanded;
        }
        return expanded
            ? ExpressiveSheetValue.expanded
            : ExpressiveSheetValue.hidden;
      case ExpressiveSheetValue.expanded:
        return expanded
            ? ExpressiveSheetValue.expanded
            : ExpressiveSheetValue.hidden;
    }
  }

  Future<void> _show() {
    final anchors = _anchors;
    if (anchors == null) {
      _showPending = true;
      return Future<void>.value();
    }
    return _animateTo(
      anchors.containsKey(ExpressiveSheetValue.partiallyExpanded)
          ? ExpressiveSheetValue.partiallyExpanded
          : ExpressiveSheetValue.expanded,
      _showMotion,
    );
  }

  /// Moves the sheet to [value].
  Future<void> _animateTo(
    ExpressiveSheetValue value,
    ExpressiveMotionKey motion, {
    double velocity = 0,
  }) {
    final anchors = _anchors;
    if (anchors == null) {
      _current = _target = value;
      _changed();
      return Future<void>.value();
    }
    final resolved = anchors.containsKey(value)
        ? value
        : _retarget(value, anchors, promote: false);
    final from = _position;
    final to = anchors[resolved]!;
    _animatingTo = null;
    _arrive();
    _dragging = false;
    _offset
      ..stop()
      ..value = from;
    _target = resolved;
    _changed();
    _animatingTo = resolved;
    final arrival = _arrival = Completer<void>();
    if (from == to && velocity == 0) {
      _onOffset();
    } else {
      _offset.animateWith(
        rawSpringSimulation(
          ExpressiveMotion.of(context).spring(motion),
          from: from,
          to: to,
          velocity: velocity,
        ),
      );
    }
    return arrival.future;
  }

  /// Moves the sheet by [delta], and returns how far it went.
  double _dragBy(double delta) {
    if (_anchors == null) return 0;
    if (!_dragging) {
      final from = _position;
      _animatingTo = null;
      _arrive();
      _offset
        ..stop()
        ..value = from;
      _dragging = true;
    }
    final from = _offset.value;
    final to = (from + delta).clamp(_minAnchor, _maxAnchor);
    _offset.value = to;
    final target = _computeTarget(to, 0);
    if (target != _target) {
      _target = target;
      _changed();
    }
    return to - from;
  }

  /// Ends a drag: the sheet goes to a place where it can stay, or closes.
  void _settle(double velocity) {
    if (!_dragging) return;
    var target = _computeTarget(_offset.value, velocity);
    if (target == ExpressiveSheetValue.hidden && !_mayHide()) {
      target = _restingAnchor;
    }
    _animateTo(target, _showMotion, velocity: velocity).then((_) {
      if (mounted && _current == ExpressiveSheetValue.hidden) {
        widget.onDismissRequest?.call();
      }
    });
  }

  /// Where a sheet goes after a drag.
  ExpressiveSheetValue _computeTarget(double offset, double velocity) {
    final settled = _anchors![_current];
    if (settled == null || settled == offset) return _current;
    if (velocity.abs() >= ExpressiveSheetDefaultsBehavior.velocityThreshold) {
      return _closest(offset, downwards: velocity > 0);
    }
    final neighbour = _closest(offset, downwards: offset > settled);
    return (settled - offset).abs() <=
            ExpressiveSheetDefaultsBehavior.positionalThreshold
        ? _current
        : neighbour;
  }

  /// The nearest place in one direction.
  ExpressiveSheetValue _closest(double offset, {required bool downwards}) {
    ExpressiveSheetValue? best;
    var distance = double.infinity;
    for (final MapEntry(key: value, value: position) in _anchors!.entries) {
      final d = downwards ? position - offset : offset - position;
      if (d >= 0 && d < distance) {
        distance = d;
        best = value;
      }
    }
    return best ?? _current;
  }

  /// Slows a fast scroll that moves the sheet down.
  double _dampedFling(double velocity) {
    if (velocity <= 0) return velocity;
    const zone = ExpressiveSheetDefaultsBehavior.boundaryDampeningZone;
    final floor = math.max(0.0, _maxAnchor - _position);
    if (floor >= zone) return velocity;
    final factor = floor / zone;
    var damped = velocity * factor * factor;
    if (velocity >= ExpressiveSheetDefaultsBehavior.velocityThreshold) {
      damped = math.max(
        damped,
        ExpressiveSheetDefaultsBehavior.velocityThreshold,
      );
    }
    return damped;
  }

  /// Opens the sheet fully, or closes it when it is.
  void _handleTap() {
    switch (_current) {
      case ExpressiveSheetValue.expanded:
        _dismiss();
      case ExpressiveSheetValue.partiallyExpanded:
        _animateTo(ExpressiveSheetValue.expanded, _showMotion);
      case ExpressiveSheetValue.hidden:
        _show();
    }
  }

  /// Whether the user can close it now.
  bool _mayHide() => widget.confirmHide?.call() ?? true;

  /// Where a sheet goes that can't be closed.
  ExpressiveSheetValue get _restingAnchor {
    if (_current != ExpressiveSheetValue.hidden &&
        _anchors!.containsKey(_current)) {
      return _current;
    }
    return _anchors!.containsKey(ExpressiveSheetValue.partiallyExpanded)
        ? ExpressiveSheetValue.partiallyExpanded
        : ExpressiveSheetValue.expanded;
  }

  /// Closes the sheet for the user.
  void _dismiss() {
    if (!_mayHide()) return;
    _animateTo(ExpressiveSheetValue.hidden, _hideMotion).then((_) {
      if (mounted && _current == ExpressiveSheetValue.hidden) {
        widget.onDismissRequest?.call();
      }
    });
  }

  double get _backProgress => widget.predictiveBackProgress?.value ?? 0;

  /// How much higher the sheet is drawn while its spring goes too far.
  double _stretch() {
    if (_anchors == null || _sheetHeight <= 0) return 1;
    final overflow = _minAnchor - _position;
    return overflow > 0 ? (_sheetHeight + overflow) / _sheetHeight : 1;
  }

  /// How small the sheet is during a back gesture.
  ({double x, double y}) _backScale() {
    final progress = _backProgress;
    double scale(double extent, double distance) =>
        extent <= 0 ? 1 : 1 - math.min(distance, extent) * progress / extent;
    return (
      x: scale(
        _sheetWidth,
        ExpressiveBottomSheetBehavior.predictiveBackMaxScaleXDistance,
      ),
      y: scale(
        _sheetHeight,
        ExpressiveBottomSheetBehavior.predictiveBackMaxScaleYDistance,
      ),
    );
  }

  /// How the sheet is moved and scaled.
  Matrix4 _containerTransform() {
    final back = _backScale();
    final pivot = _position + _sheetHeight;
    return Matrix4.translationValues(0, pivot, 0)
      ..multiply(Matrix4.diagonal3Values(back.x, back.y, 1))
      ..multiply(Matrix4.translationValues(0, -pivot, 0))
      ..multiply(Matrix4.diagonal3Values(1, _stretch(), 1));
  }

  /// Keeps the content from being scaled with the sheet.
  double _contentScaleY() {
    final back = _backScale();
    final keep = back.y != 0 ? back.x / back.y : 1.0;
    return keep / _stretch();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    final media = MediaQuery.of(context);
    _topInset = media.padding.top;
    _keyboard = media.viewInsets.bottom;
    // Compose's modal window insets: the safe drawing area's bottom, the
    // keyboard included.
    final bottomInset = math.max(media.padding.bottom, media.viewInsets.bottom);
    final color = t.colors.role(
      ExpressiveSheetBottomTokens.dockedContainerColor,
    );
    final contentColor = t.colors.contentColorFor(color) ?? t.colors.onSurface;
    final localizations = RawWidgetsLocalizations.of(context);
    final motion = Listenable.merge(<Listenable?>[
      _offset,
      widget.predictiveBackProgress,
    ]);

    final content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        ValueListenableBuilder<double>(
          valueListenable: _topPadding,
          builder: (context, padding, _) => SizedBox(height: padding),
        ),
        if (widget.dragHandle case final handle?)
          Center(
            child: ListenableBuilder(
              listenable: _controller,
              builder: (context, _) => _DragHandle(
                color: color,
                contentColor: contentColor,
                current: _current,
                hasPartial:
                    _anchors?.containsKey(
                      ExpressiveSheetValue.partiallyExpanded,
                    ) ??
                    false,
                enabled: widget.gesturesEnabled,
                onTap: _gesturesActive ? _handleTap : null,
                onExpand: () =>
                    _animateTo(ExpressiveSheetValue.expanded, _showMotion),
                onCollapse: () => _animateTo(
                  ExpressiveSheetValue.partiallyExpanded,
                  _hideMotion,
                ),
                onDismiss: _dismiss,
                child: handle,
              ),
            ),
          ),
        Flexible(
          child: MediaQuery.removeViewInsets(
            context: context,
            removeBottom: true,
            child: MediaQuery.removePadding(
              context: context,
              removeTop: true,
              removeBottom: true,
              child: PrimaryScrollController(
                controller: _scroll,
                child: widget.child,
              ),
            ),
          ),
        ),
        SizedBox(height: bottomInset),
      ],
    );

    Widget scope(Widget child) => ModalRoute.of(context) is _ModalSheetRoute
        ? RawPageSemantics(
            fallbackLabel: localizations.bottomSheetLabel,
            child: child,
          )
        : Semantics(
            container: true,
            explicitChildNodes: true,
            namesRoute: true,
            label: localizations.bottomSheetLabel,
            child: child,
          );
    final surface = AnimatedBuilder(
      animation: motion,
      builder: (context, _) => ExpressiveSurface(
        key: ExpressiveBottomSheet.containerKey,
        style: widget.style,
        componentStyle: t.bottomSheetTheme,
        states: {if (_dragging) WidgetState.dragged},
        shape: t.shapes.of(ExpressiveSheetBottomTokens.dockedContainerShape),
        color: color,
        contentColor: contentColor,
        child: scope(
          AnimatedBuilder(
            animation: motion,
            builder: (context, child) => Transform(
              alignment: Alignment.topCenter,
              transform: Matrix4.diagonal3Values(1, _contentScaleY(), 1),
              child: child,
            ),
            child: content,
          ),
        ),
      ),
    );

    final active = _gesturesActive;
    final sheet = _SheetLayout(
      state: this,
      devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
      child: GestureDetector(
        onVerticalDragUpdate: active
            ? (details) => _dragBy(details.primaryDelta ?? 0)
            : null,
        onVerticalDragEnd: active
            ? (details) => _settle(details.primaryVelocity ?? 0)
            : null,
        onVerticalDragCancel: active ? () => _settle(0) : null,
        child: AnimatedBuilder(
          animation: motion,
          builder: (context, child) => Transform(
            alignment: Alignment.topCenter,
            transform: _containerTransform(),
            child: child,
          ),
          child: surface,
        ),
      ),
    );
    if (ModalRoute.of(context) is! _ModalSheetRoute) return sheet;
    // Nothing under a modal sheet hears of a tap on an iPhone's status bar: it
    // leads what is in the sheet to its top.
    return PrimaryScrollController(
      controller: _scroll,
      child: RawStatusBarScrollToTop(child: sheet),
    );
  }
}

/// Lays out the sheet at the bottom, in the middle and at most 640 wide.
class _SheetLayout extends SingleChildRenderObjectWidget {
  const _SheetLayout({
    required this.state,
    required this.devicePixelRatio,
    required super.child,
  });

  final _ExpressiveBottomSheetState state;

  final double devicePixelRatio;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderSheetLayout(state, devicePixelRatio);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderSheetLayout renderObject,
  ) => renderObject
    ..state = state
    ..devicePixelRatio = devicePixelRatio;
}

class _RenderSheetLayout extends RenderShiftedBox {
  _RenderSheetLayout(this._state, this._devicePixelRatio) : super(null);

  double _devicePixelRatio;
  set devicePixelRatio(double value) {
    if (value == _devicePixelRatio) return;
    _devicePixelRatio = value;
    markNeedsLayout();
  }

  _ExpressiveBottomSheetState _state;
  set state(_ExpressiveBottomSheetState value) {
    if (value == _state) return;
    if (attached) _state._offset.removeListener(markNeedsLayout);
    _state = value;
    if (attached) _state._offset.addListener(markNeedsLayout);
    markNeedsLayout();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _state._offset.addListener(markNeedsLayout);
  }

  @override
  void detach() {
    _state._offset.removeListener(markNeedsLayout);
    super.detach();
  }

  @override
  void performLayout() {
    size = constraints.biggest;
    final child = this.child;
    if (child == null) return;
    final width = math.min(
      size.width,
      ExpressiveSheetDefaultsBehavior.maxWidth,
    );
    child.layout(
      BoxConstraints(minWidth: width, maxWidth: width, maxHeight: size.height),
      parentUsesSize: true,
    );
    _state._sheetWidth = child.size.width;
    final top = _state._place(size.height, child.size.height);
    (child.parentData! as BoxParentData).offset = Offset(
      (size.width - child.size.width) / 2,
      (top * _devicePixelRatio).roundToDouble() / _devicePixelRatio,
    );
  }

  @override
  bool hitTestSelf(Offset position) => false;
}

/// Lets a scroll in the sheet move the sheet too.
class _SheetScrollController extends ScrollController {
  _SheetScrollController(this.sheet);

  final _ExpressiveBottomSheetState sheet;

  @override
  ScrollPosition createScrollPosition(
    ScrollPhysics physics,
    ScrollContext context,
    ScrollPosition? oldPosition,
  ) => _SheetScrollPosition(
    sheet: sheet,
    physics: physics,
    context: context,
    oldPosition: oldPosition,
  );
}

class _SheetScrollPosition extends ScrollPositionWithSingleContext {
  _SheetScrollPosition({
    required this.sheet,
    required super.physics,
    required super.context,
    super.oldPosition,
  });

  final _ExpressiveBottomSheetState sheet;

  /// Whether this drag has moved the sheet.
  bool _movedSheet = false;

  @override
  void applyUserOffset(double delta) {
    if (!sheet._gesturesActive || sheet._anchors == null) {
      return super.applyUserOffset(delta);
    }
    if (delta < 0) {
      // onPreScroll: rising, the sheet goes first.
      final moved = sheet._dragBy(delta);
      if (moved != 0) _movedSheet = true;
      final rest = delta - moved;
      if (rest != 0) super.applyUserOffset(rest);
      return;
    }
    // onPostScroll: falling, the content scrolls to its top first.
    final room = math.max(0.0, pixels - minScrollExtent);
    final scroll = math.min(delta, room);
    if (scroll > 0) super.applyUserOffset(scroll);
    final rest = delta - scroll;
    if (rest > 0 && sheet._dragBy(rest) != 0) _movedSheet = true;
  }

  @override
  void goBallistic(double velocity) {
    // A scroll's velocity is the content's (up positive); the sheet's is
    // the finger's (down positive). onPreFling takes a rising fling while
    // the sheet is below its top anchor; onPostFling settles a sheet this
    // gesture moved.
    final sheetVelocity = -velocity;
    final moved = _movedSheet;
    _movedSheet = false;
    if (sheet._dragging && (moved || sheetVelocity < 0)) {
      sheet._settle(sheet._dampedFling(sheetVelocity));
      super.goBallistic(0);
      return;
    }
    super.goBallistic(velocity);
  }
}

/// The small bar at the top of a sheet by which it is dragged.
class ExpressiveSheetDragHandle extends StatelessWidget {
  /// A handle for a sheet.
  const ExpressiveSheetDragHandle({this.style, super.key});

  /// Its style. The theme has none for it.
  ///
  /// Uses only `backgroundColor`, `side`, `shape`, `corners`, `borderRadius`,
  /// `padding`, `minimumSize`, `maximumSize` and `fixedSize`.
  final ExpressiveComponentThemeData? style;

  /// The key of the handle with the space around it.
  static const Key boxKey = ValueKey<String>('expressive-sheet:drag-handle');

  /// Where the bar is in a handle of this [size].
  static Rect barIn(Size size) => Rect.fromCenter(
    center: size.center(Offset.zero),
    width: ExpressiveSheetBottomTokens.dockedDragHandleWidth,
    height: ExpressiveSheetBottomTokens.dockedDragHandleHeight,
  );

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    final own = ExpressivePartStyle(
      const ExpressiveComponentThemeData(),
      style,
    );
    final layered = const ExpressiveComponentThemeData().layeredUnder(style);
    final size = own.minimumSize;
    final natural = Size(
      size?.width ?? ExpressiveSheetBottomTokens.dockedDragHandleWidth,
      size?.height ?? ExpressiveSheetBottomTokens.dockedDragHandleHeight,
    );
    // A style's own or most size over the token's (its least size stands
    // for the token's, as before).
    final fixed = own.fixedSize;
    final most = own.maximumSize;
    final drawn = fixed == null && most == null
        ? natural
        : expressiveStyleBounds(
            natural,
            minimum: size,
            maximum: most,
            fixed: fixed,
          ).constrain(natural);
    return Semantics(
      label: ExpressiveLocalizations.of(context).sheetDragHandle,
      child: Padding(
        key: boxKey,
        padding:
            own.padding ??
            const EdgeInsets.symmetric(
              vertical:
                  ExpressiveSheetDefaultsBehavior.dragHandleVerticalPadding,
            ),
        child: SizedBox(
          width: drawn.width,
          height: drawn.height,
          child: DecoratedBox(
            decoration: ShapeDecoration(
              color:
                  own.background ??
                  t.colors.role(
                    ExpressiveSheetBottomTokens.dockedDragHandleColor,
                  ),
              shape: expressiveOutline(
                t,
                layered,
                const <WidgetState>{},
                t.shapes.extraLarge,
              ).copyWith(side: own.side ?? BorderSide.none),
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
      DiagnosticsProperty<ExpressiveComponentThemeData?>(
        'style',
        style,
        defaultValue: null,
      ),
    );
  }
}

/// The handle of a sheet, which can be pressed, dragged and used with the
/// keyboard.
class _DragHandle extends StatelessWidget {
  const _DragHandle({
    required this.child,
    required this.color,
    required this.contentColor,
    required this.current,
    required this.hasPartial,
    required this.enabled,
    required this.onTap,
    required this.onExpand,
    required this.onCollapse,
    required this.onDismiss,
  });

  final Widget child;
  final Color color;
  final Color contentColor;
  final ExpressiveSheetValue current;
  final bool hasPartial;
  final bool enabled;
  final VoidCallback? onTap;
  final VoidCallback onExpand;
  final VoidCallback onCollapse;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    final strings = ExpressiveLocalizations.of(context);
    final actions = <CustomSemanticsAction, VoidCallback>{
      if (enabled)
        CustomSemanticsAction(label: strings.sheetDismiss): onDismiss,
      if (enabled && current == ExpressiveSheetValue.partiallyExpanded)
        CustomSemanticsAction(label: strings.sheetExpand): onExpand
      else if (enabled && hasPartial)
        CustomSemanticsAction(label: strings.sheetCollapse): onCollapse,
    };
    return RawWebSemanticsActions(
      // A press of the handle does the others.
      actions: {
        if (enabled &&
            hasPartial &&
            current != ExpressiveSheetValue.partiallyExpanded)
          CustomSemanticsAction(label: strings.sheetCollapse): onCollapse,
      },
      child: Semantics(
        customSemanticsActions: actions,
        child: ExpressivePressable(
          shapes: ExpressivePressShapes.all(
            t.shapes.of(ExpressiveShapeKey.cornerNone),
          ),
          motion: ExpressiveMotionKey.defaultEffects,
          color: color,
          contentColor: contentColor,
          mouseCursor: enabled
              ? SystemMouseCursors.grab
              : SystemMouseCursors.basic,
          // The ring follows the bar (the default handle's), or the whole of
          // a handle the app drew itself.
          focusRect: child is ExpressiveSheetDragHandle
              ? ExpressiveSheetDragHandle.barIn
              : null,
          focusShape: t.shapes.extraLarge,
          // Compose's `clickable` on the handle: hover and a press draw the
          // state layer and the ripple over the handle's box (the bar with
          // the space above and below it), cut square at its edges. Tappable,
          // so it keeps the touch target round its 32dp bar: a control a
          // finger must find.
          onPressed: onTap,
          child: child,
        ),
      ),
    );
  }
}

// --- The routes --------------------------------------------------------------

/// How long [spring] takes to come to rest.
Duration _settleTime(SpringDescription spring) {
  final simulation = rawSpringSimulation(spring, from: 0, to: 1);
  var ms = 0;
  while (!simulation.isDone(ms / Duration.millisecondsPerSecond) &&
      ms < Duration.millisecondsPerMinute) {
    ms += 1;
  }
  return Duration(milliseconds: ms);
}

/// Whether [platform] has no back gesture like that of Android.
bool _isApple(TargetPlatform platform) =>
    platform == TargetPlatform.iOS || platform == TargetPlatform.macOS;

/// The route of a sheet that covers the page.
class _ModalSheetRoute<T> extends PopupRoute<T> {
  _ModalSheetRoute({
    required this.content,
    required this.skipPartiallyExpanded,
    required this.dismissLabel,
    required ExpressiveMotion motion,
    this.capturedThemes,
    this.style,
    super.settings,
  }) : _showDuration = _settleTime(motion.spring(_showMotion)),
       _hideDuration = _settleTime(motion.spring(_hideMotion));

  /// Builds the content.
  final WidgetBuilder content;

  final bool skipPartiallyExpanded;
  final String? dismissLabel;

  /// The themes of the place that opened it; null for a page.
  final CapturedThemes? capturedThemes;
  final ExpressiveComponentThemeData? style;

  final Duration _showDuration;
  final Duration _hideDuration;

  final ExpressiveSheetController sheet = ExpressiveSheetController();

  /// Whether it opens with an animation.
  bool _pushed = false;

  late final AnimationController _scrim;
  late final AnimationController _back;
  late final _SheetBackObserver _observer = _SheetBackObserver(this);
  bool _scrimShown = false;

  ExpressiveMotion get _springs => ExpressiveMotion.of(navigator!.context);

  @override
  Duration get transitionDuration => _showDuration;

  @override
  Duration get reverseTransitionDuration => _hideDuration;

  @override
  bool get barrierDismissible => true;

  @override
  Color? get barrierColor => null;

  @override
  String? get barrierLabel => dismissLabel;

  @override
  void install() {
    _scrim = AnimationController.unbounded(vsync: navigator!);
    _back = AnimationController.unbounded(vsync: navigator!);
    super.install();
    sheet.addListener(_onSheet);
    WidgetsBinding.instance.addObserver(_observer);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(_observer);
    sheet
      ..removeListener(_onSheet)
      ..dispose();
    _scrim.dispose();
    _back.dispose();
    super.dispose();
  }

  /// Shows or hides what darkens the page.
  void _onSheet() {
    final shown = sheet.targetValue != ExpressiveSheetValue.hidden;
    if (shown == _scrimShown) return;
    _scrimShown = shown;
    _scrim.springTo(
      shown ? 1 : 0,
      _springs.spring(ExpressiveModalBottomSheetBehavior.scrimMotion),
    );
  }

  @override
  void didAdd() {
    super.didAdd();
    _scrimShown = true;
    _scrim.value = 1;
  }

  @override
  TickerFuture didPush() {
    _pushed = true;
    final pushed = super.didPush();
    sheet.show();
    // With motion off (Reduce Motion) the route's own forward, which takes
    // no time, has already opened it.
    if (controller!.isCompleted) return pushed;
    return controller!.animateWith(
      rawSpringSimulation(_springs.spring(_showMotion), from: 0, to: 1),
    );
  }

  @override
  bool didPop(T? result) {
    // False when an overlay held open in the sheet took the pop
    // ([ExpressiveBackHandle]): the sheet stays where it is.
    if (!super.didPop(result)) return false;
    sheet.hide();
    if (_scrimShown) {
      _scrimShown = false;
      _scrim.springTo(
        0,
        _springs.spring(ExpressiveModalBottomSheetBehavior.scrimMotion),
      );
    }
    // With motion off the route's own reverse, which takes no time, has
    // closed it: a second run would finalize the route twice.
    if (controller!.isDismissed) return true;
    controller!.animateBackWith(
      rawSpringSimulation(
        _springs.spring(_hideMotion),
        from: controller!.value,
        to: 0,
      ),
    );
    return true;
  }

  /// Whether the back button makes it half open and doesn't close it.
  bool get _collapsesOnBack =>
      sheet.currentValue == ExpressiveSheetValue.expanded &&
      sheet.hasPartiallyExpandedState;

  @override
  RoutePopDisposition get popDisposition {
    // An overlay held open in the sheet takes the back first, before the
    // settle and any PopScope ([ExpressiveBackHandleRoute]'s rule, written
    // out: [_popVetoed] reads the PopScopes past it).
    if (willHandlePopInternally) return RoutePopDisposition.pop;
    return _collapsesOnBack
        ? RoutePopDisposition.doNotPop
        : super.popDisposition;
  }

  @override
  void onPopInvokedWithResult(bool didPop, T? result) {
    if (!didPop && _collapsesOnBack) sheet.partialExpand();
    super.onPopInvokedWithResult(didPop, result);
  }

  /// Whether something in the sheet, such as a [PopScope], keeps it open.
  bool get _popVetoed => super.popDisposition == RoutePopDisposition.doNotPop;

  /// Asks whether the sheet can be closed.
  bool _confirmHide() {
    if (!_popVetoed) return true;
    super.onPopInvokedWithResult(false, null);
    return false;
  }

  /// Removes the route when the user has closed the sheet.
  void _dismiss() {
    final navigator = this.navigator;
    if (navigator == null || !isActive) return;
    if (_popVetoed) {
      // Vetoed after the sheet hid (a pop entry that arrived meanwhile):
      // bring it back rather than leave an invisible route.
      sheet.show();
      return;
    }
    if (isCurrent) {
      // An overlay held open in the sheet goes with it: each of its pops
      // closes one before the route's own.
      while (willHandlePopInternally) {
        navigator.pop();
      }
      navigator.pop();
    } else {
      navigator.removeRoute(this);
    }
  }

  // Predictive back (Android): the sheet scales with the gesture, and a
  // commit settles it as the system back does.

  bool _claim(PredictiveBackEvent event) {
    final navigator = this.navigator;
    if (navigator == null ||
        event.isButtonEvent ||
        !isCurrent ||
        !sheet.isVisible ||
        // An overlay held open in the sheet takes the back: the gesture
        // falls through to the navigator, whose pop closes it.
        willHandlePopInternally ||
        // A vetoed dismissal is not previewed: the gesture falls through
        // to the navigator, whose refused pop tells the pop entries.
        (_popVetoed && !_collapsesOnBack) ||
        _isApple(RawPlatformScope.of(navigator.context))) {
      return false;
    }
    _back
      ..stop()
      ..value = ExpressivePage.predictiveBackEasing.transform(event.progress);
    return true;
  }

  void _follow(PredictiveBackEvent event) => _back.value = ExpressivePage
      .predictiveBackEasing
      .transform(event.progress);

  void _commit() {
    if (_collapsesOnBack) {
      sheet.partialExpand();
      _back.springTo(0, _springs.spring(_backMotion));
    } else if (isCurrent && _confirmHide()) {
      // The sheet hides still scaled, as Compose's does.
      navigator?.pop();
    } else {
      // A pop entry arrived mid-gesture and refused: the sheet stays.
      _back.springTo(0, _springs.spring(_backMotion));
    }
  }

  void _cancel() => _back.springTo(0, _springs.spring(_backMotion));

  @override
  Widget buildModalBarrier() {
    final Widget barrier = Stack(
      fit: StackFit.expand,
      children: <Widget>[
        IgnorePointer(
          child: Builder(
            builder: (context) {
              final scrim = context.expressiveTheme.colors.role(
                ExpressiveScrimTokens.containerColor,
              );
              return AnimatedBuilder(
                animation: _scrim,
                builder: (context, _) => ColoredBox(
                  color: scrim.withValues(
                    alpha:
                        ExpressiveScrimTokens.containerOpacity *
                        _scrim.value.clamp(0.0, 1.0),
                  ),
                ),
              );
            },
          ),
        ),
        ModalBarrier(
          semanticsLabel: dismissLabel,
          // The scrim hides the sheet and dismisses it
          // (`animateToDismiss`), whatever its anchor.
          // A PopScope in the sheet vetoes it, as with `maybePop`.
          onDismiss: () {
            if (isCurrent && _confirmHide()) navigator?.pop();
          },
        ),
      ],
    );
    return capturedThemes?.wrap(barrier) ?? barrier;
  }

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    Widget page = ExpressiveBottomSheet(
      style: switch (settings) {
        ExpressiveSheetPage<Object?>(style: final value) => value,
        _ => style,
      },
      controller: sheet,
      initialValue: _pushed
          ? ExpressiveSheetValue.hidden
          : ExpressiveSheetValue.partiallyExpanded,
      skipPartiallyExpanded: skipPartiallyExpanded,
      predictiveBackProgress: _back,
      onDismissRequest: _dismiss,
      confirmHide: _confirmHide,
      child: RawRoutePresentationScope(
        presentation: RawRoutePresentation.sheet,
        child: Builder(builder: content),
      ),
    );
    // Inside the captured themes, so the page's own theme wins.
    if (settings case ExpressiveSheetPage<Object?>(theme: _?)) {
      page = _SheetPageTheme(sheet: page);
    }
    return capturedThemes?.wrap(page) ?? page;
  }
}

/// Puts [ExpressiveSheetPage.theme] around the sheet.
class _SheetPageTheme extends StatelessWidget {
  const _SheetPageTheme({required this.sheet});

  final Widget sheet;

  @override
  Widget build(BuildContext context) {
    final page =
        ModalRoute.of(context)!.settings as ExpressiveSheetPage<Object?>;
    final theme = page.theme;
    if (theme == null) return sheet;
    return ListenableBuilder(
      listenable: page.themeListenable ?? const _Unchanging(),
      builder: (context, _) =>
          ExpressiveTheme(data: theme(context), child: sheet),
    );
  }
}

/// A listenable that never calls.
class _Unchanging implements Listenable {
  const _Unchanging();

  @override
  void addListener(VoidCallback listener) {}

  @override
  void removeListener(VoidCallback listener) {}
}

/// Gives the back gesture of Android to a sheet.
class _SheetBackObserver with WidgetsBindingObserver {
  _SheetBackObserver(this.route);

  final _ModalSheetRoute<dynamic> route;

  @override
  bool handleStartBackGesture(PredictiveBackEvent backEvent) =>
      route._claim(backEvent);

  @override
  void handleUpdateBackGestureProgress(PredictiveBackEvent backEvent) =>
      route._follow(backEvent);

  @override
  void handleCommitBackGesture() => route._commit();

  @override
  void handleCancelBackGesture() => route._cancel();
}

/// The route of a dialog over the whole screen, which comes from the bottom.
class _FullScreenDialogRoute<T> extends PageRoute<T>
    with ExpressivePredictiveBackRoute<T>, ExpressiveBackHandleRoute<T> {
  _FullScreenDialogRoute({
    required this.content,
    required ExpressiveMotion motion,
    super.settings,
  }) : _showDuration = _settleTime(motion.spring(_showMotion)),
       _hideDuration = _settleTime(motion.spring(_hideMotion)),
       super(fullscreenDialog: true);

  final WidgetBuilder content;
  final Duration _showDuration;
  final Duration _hideDuration;

  ExpressiveMotion get _springs => ExpressiveMotion.of(navigator!.context);

  @override
  Duration get transitionDuration => _showDuration;

  @override
  Duration get reverseTransitionDuration => _hideDuration;

  @override
  Color? get barrierColor => null;

  @override
  String? get barrierLabel => null;

  @override
  bool get maintainState => true;

  /// Whether the back gesture can close it.
  @override
  bool get popGestureEnabled =>
      !isFirst &&
      !willHandlePopInternally &&
      popDisposition != RoutePopDisposition.doNotPop &&
      animation!.isCompleted;

  @override
  TickerFuture didPush() {
    final pushed = super.didPush();
    // With motion off the route's own forward has already opened it.
    if (controller!.isCompleted) return pushed;
    return controller!.animateWith(
      rawSpringSimulation(_springs.spring(_showMotion), from: 0, to: 1),
    );
  }

  @override
  bool didPop(T? result) {
    // False when an overlay held open in the dialog took the pop.
    if (!super.didPop(result)) return false;
    // With motion off the route's own reverse has closed it.
    if (controller!.isDismissed) return true;
    controller!.animateBackWith(
      rawSpringSimulation(
        _springs.spring(_hideMotion),
        from: controller!.value,
        to: 0,
      ),
    );
    return true;
  }

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => Semantics(
    scopesRoute: true,
    explicitChildNodes: true,
    child: ColoredBox(
      color: context.expressiveTheme.colors.surface,
      child: SizedBox.expand(
        child: RawRoutePresentationScope(
          presentation: RawRoutePresentation.sheet,
          child: Builder(builder: content),
        ),
      ),
    ),
  );

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final swipes = _isApple(RawPlatformScope.of(context));
    return ExpressivePredictiveBackTransition(
      route: this,
      animation: animation,
      rise: true,
      // One tree on every platform; only iOS listens.
      child: GestureDetector(
        onVerticalDragStart: swipes ? _dragStart : null,
        onVerticalDragUpdate: swipes ? _dragUpdate : null,
        onVerticalDragEnd: swipes ? _dragEnd : null,
        onVerticalDragCancel: swipes ? _dragCancel : null,
        child: child,
      ),
    );
  }

  // The iOS swipe down.

  /// Whether a finger is dragging it down.
  bool _dragging = false;

  final ExpressiveGestureFocus _gestureFocus = ExpressiveGestureFocus();

  void _dragStart(DragStartDetails details) {
    final navigator = this.navigator;
    if (navigator == null ||
        !isCurrent ||
        !popGestureEnabled ||
        navigator.userGestureInProgress) {
      return;
    }
    _dragging = true;
    controller!.stop();
    // The gesture takes the focus out of the route; let go open, the route
    // has it back.
    _gestureFocus.hold(this);
    navigator.didStartUserGesture();
  }

  /// The height of the page.
  double get _travel => subtreeContext?.size?.height ?? 0;

  void _dragUpdate(DragUpdateDetails details) {
    final travel = _travel;
    if (!_dragging || travel <= 0) return;
    controller!.value = (controller!.value - details.primaryDelta! / travel)
        .clamp(0.0, 1.0);
  }

  void _dragEnd(DragEndDetails details) {
    if (!_dragging) return;
    final velocity = details.velocity.pixelsPerSecond.dy;
    final dragged = (1 - controller!.value) * _travel;
    final dismiss =
        velocity.abs() >= ExpressiveSheetDefaultsBehavior.velocityThreshold
        ? velocity > 0
        : dragged > ExpressiveSheetDefaultsBehavior.positionalThreshold;
    _endDrag(dismiss: dismiss);
  }

  void _dragCancel() {
    if (_dragging) _endDrag(dismiss: false);
  }

  /// Ends the drag: closes the page, or brings it back.
  void _endDrag({required bool dismiss}) {
    _dragging = false;
    final navigator = this.navigator!;
    if (dismiss && isCurrent) {
      navigator.pop();
    } else {
      controller!.animateWith(
        rawSpringSimulation(
          _springs.spring(_showMotion),
          from: controller!.value,
          to: 1,
        ),
      );
    }
    navigator.didStopUserGesture();
  }
}

// --- The pages ---------------------------------------------------------------

/// The child of the page as it is now.
Widget _pageChild(BuildContext context) =>
    (ModalRoute.of(context)!.settings as ExpressiveSheetPage<Object?>).child;

/// The route of an `ExpressiveSheetPage`.
Route<T> expressiveSheetPageRoute<T>(
  BuildContext context,
  Page<T> page, {
  required bool drawer,
  required bool skipPartiallyExpanded,
}) {
  final motion = ExpressiveMotion.of(context);
  if (drawer) {
    return _FullScreenDialogRoute<T>(
      settings: page,
      motion: motion,
      content: _pageChild,
    );
  }
  return _ModalSheetRoute<T>(
    settings: page,
    motion: motion,
    skipPartiallyExpanded: skipPartiallyExpanded,
    dismissLabel: RawWidgetsLocalizations.of(context).modalBarrierDismissLabel,
    content: _pageChild,
  );
}

/// Shows what [builder] builds in a sheet from the bottom, and returns what it
/// closes with.
///
/// It opens halfway when its content is high; [skipPartiallyExpanded] opens it
/// fully at once. [style] is over [ExpressiveThemeData.bottomSheetTheme].
///
/// ```dart
/// showExpressiveBottomSheet<void>(context, builder: (context) => const ExpressiveListTile(title: Text('Share')))
/// ```
Future<T?> showExpressiveBottomSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  bool skipPartiallyExpanded = false,
  bool useRootNavigator = true,
  ExpressiveComponentThemeData? style,
}) {
  final navigator = Navigator.of(context, rootNavigator: useRootNavigator);
  return navigator.push<T>(
    expressiveBottomSheetRoute<T>(
      context,
      navigator,
      builder: builder,
      skipPartiallyExpanded: skipPartiallyExpanded,
      style: style,
    ),
  );
}

/// The route of a sheet with what [builder] builds, for [navigator].
Route<T> expressiveBottomSheetRoute<T>(
  BuildContext context,
  NavigatorState navigator, {
  required WidgetBuilder builder,
  bool skipPartiallyExpanded = false,
  ExpressiveComponentThemeData? style,
}) => _ModalSheetRoute<T>(
  style: style,
  content: builder,
  skipPartiallyExpanded: skipPartiallyExpanded,
  motion: ExpressiveMotion.of(context),
  dismissLabel: RawWidgetsLocalizations.of(context).modalBarrierDismissLabel,
  capturedThemes: InheritedTheme.capture(from: context, to: navigator.context),
);
