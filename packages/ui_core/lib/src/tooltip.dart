/// Tooltips that also show on keyboard focus and know which side they opened
/// on.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'anchored_overlay.dart';
import 'internal/anchor_open.dart';
import 'internal/cell_reason.dart';
import 'internal/flutter_portal.dart';
import 'internal/focus_visible.dart';
import 'internal/overlay_order.dart';
import 'internal/page_in_use.dart';
import 'internal/placement.dart';
import 'internal/screen_part.dart';

/// Makes a [RawTooltip] also show while the control has the keyboard focus,
/// which Flutter's doesn't do (flutter/flutter#196554).
///
/// Put it inside the tooltip, round the control. The tooltip hides when the
/// focus leaves, on Escape, and when the control opens a [RawPopover] or a
/// dialog. Put a [RawTooltipSemantics] round the tooltip as well.
///
/// ```dart
/// RawTooltip(
///   semanticsTooltip: 'Save the report',
///   tooltipBuilder: (context, animation) => const Text('Save the report'),
///   child: RawTooltipFocusTrigger(child: Focus(child: const Text('Save'))),
/// )
/// ```
///
/// {@category Overlays & routes}
// When ui_core's Flutter floor is a stable release whose RawTooltip shows on
// focus (flutter/flutter#196554), its body can defer to Flutter's; the widget
// stays.
class RawTooltipFocusTrigger extends StatefulWidget {
  /// Shows the tooltip round [child] while [child] has the keyboard focus.
  const RawTooltipFocusTrigger({super.key, required this.child});

  /// The control with the tooltip.
  final Widget child;

  @override
  State<RawTooltipFocusTrigger> createState() => _RawTooltipFocusTriggerState();
}

class _RawTooltipFocusTriggerState extends State<RawTooltipFocusTrigger> {
  // Whether the tip shows because of the focus here: only then does the
  // focus leaving hide it (a pointer may hold it up otherwise).
  bool _shown = false;

  // Whether the control has the focus, as last told.
  bool _focused = false;

  // Whether it explains what is wrong in a cell of a grid, where people are.
  bool? _isAtCell;

  // Whether the control opened a popover that still shows, and whether its page
  // is the one in front of its navigator.
  bool _open = false, _inUse = true;

  // Whether a mouse is over the control.
  bool _over = false;

  // Whether something stands over the pages round this one, and whether the
  // next frame is looked at for it.
  bool _covered = false, _watching = false;

  // The controls that the mouse is over, and the one whose tip it holds up.
  static final Set<_RawTooltipFocusTriggerState> _under = {};
  static _RawTooltipFocusTriggerState? _holder;

  // Until the mouse has been off the tip and the control for too long.
  Timer? _leaving;

  // Whether the mouse has come to the tip.
  bool _held = false;

  // The tip lets the pointer through, so RawTooltip takes the mouse on it for
  // gone: from the control on it is watched here, unless it is on another one,
  // whose own tip has taken this one's place.
  void _watchMouse(Offset at) {
    if (!mounted || _under.isNotEmpty) return;
    final tooltip = context.findAncestorWidgetOfExactType<RawTooltip>();
    final portal = context.findAncestorWidgetOfExactType<OverlayPortal>();
    if (!(tooltip?.ignorePointer ?? false) ||
        !(portal?.controller.isShowing ?? false)) {
      return;
    }
    _holder?._release();
    _holder = this;
    GestureBinding.instance.pointerRouter.addGlobalRoute(_moved);
    _follow(at);
  }

  void _moved(PointerEvent event) {
    if (event.kind != PointerDeviceKind.mouse) return;
    // A press takes every tip away.
    if (event is PointerDownEvent) return _release();
    _follow(event is PointerRemovedEvent ? null : event.position);
  }

  // The mouse is at [at], null for nowhere.
  void _follow(Offset? at) {
    final tooltip = context.findAncestorStateOfType<RawTooltipState>()!;
    final placement = context
        .findAncestorStateOfType<_RawTooltipPlacementState>();
    if (at != null && (placement?._isOnTip(at) ?? false)) {
      _leaving?.cancel();
      _leaving = null;
      if (_held) return;
      _held = true;
      if (!tooltip.ensureTooltipVisible()) return;
      // It was on its way out, as after Escape.
      _release();
      RawTooltip.dismissAllToolTips();
      return;
    }
    // One that the mouse never came to goes by itself.
    _leaving ??= Timer(tooltip.widget.dismissDelay, () {
      final held = _held;
      _release();
      if (held) RawTooltip.dismissAllToolTips();
    });
  }

  void _release() {
    if (_holder != this) return;
    _holder = null;
    _held = false;
    _leaving?.cancel();
    _leaving = null;
    GestureBinding.instance.pointerRouter.removeGlobalRoute(_moved);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final open = AnchorOpen.of(context);
    final inUse = ModalRoute.isCurrentOf(context) ?? true;
    final opened = open && !_open, covered = !inUse && _inUse;
    _open = open;
    _inUse = inUse;
    final isAtCell = CellReason.of(context);
    if (isAtCell != _isAtCell) {
      _isAtCell = isAtCell;
      // It shows in the overlay, which may be built already in this frame.
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (mounted && (_isAtCell ?? false) != _focused) {
          _focusChanged(!_focused);
        }
      }, debugLabel: 'RawTooltipFocusTrigger.cell');
    }
    if (!opened && !covered) return;
    // An open tip also takes the first Escape from what the control opened.
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_open && _inUse) return;
      _dismiss();
    }, debugLabel: 'RawTooltipFocusTrigger.open');
  }

  void _dismiss() {
    _release();
    if (_shown) _hide();
    RawTooltip.dismissAllToolTips();
  }

  // The pages round this one tell it nothing: while a tip may show, each frame
  // that comes is looked at. It asks for none.
  void _watch() {
    if (_watching || !_over && !_shown && _holder != this) return;
    _watching = true;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _watching = false;
      if (!mounted) return;
      final covered = isCoveredOutside(context);
      if (covered && !_covered) _dismiss();
      _covered = covered;
      _watch();
    }, debugLabel: 'RawTooltipFocusTrigger.watch');
  }

  // The input, heard while it stands: the keys' focus shows the tip, a
  // pointer's does not.
  final RawFocusHearing _hearing = RawFocusVisible.hold();

  // Flutter 3.47's RawTooltip does not hide on Escape (3.50's does, flutter
  // #192966 and #193192), so this does while the tip it showed shows.
  KeyEventResult _escape(KeyEvent event) {
    if (event is! KeyDownEvent ||
        event.logicalKey != LogicalKeyboardKey.escape ||
        !_shown) {
      return KeyEventResult.ignored;
    }
    _hide();
    return RawTooltip.dismissAllToolTips()
        ? KeyEventResult.handled
        : KeyEventResult.ignored;
  }

  void _hide() {
    _shown = false;
    FocusManager.instance.removeEarlyKeyEventHandler(_escape);
  }

  void _focusChanged(bool focused) {
    _focused = focused;
    if (focused) {
      // Shown once the whole focus change is told: on a Tab from one tipped
      // control to the next, the control gaining the focus hears it first,
      // and the one losing it then dismisses every tip (RawTooltip hides no
      // single one), the next one's with it.
      scheduleMicrotask(_show);
    } else if (_shown) {
      _hide();
      RawTooltip.dismissAllToolTips();
    }
  }

  void _show() {
    // The keys' focus shows the tip; a pointer's does not (a dialog a click
    // opened, its safe action focused; a click on the web, which focuses
    // the node before the press), as for :focus-visible, nor focus given
    // back as a dialog closes.
    if (!mounted ||
        !_focused ||
        _shown ||
        _open ||
        !RawFocusVisible.keyboardArrival && _isAtCell != true) {
      return;
    }
    final tooltip = context.findAncestorStateOfType<RawTooltipState>();
    if (tooltip != null && tooltip.ensureTooltipVisible()) {
      _shown = true;
      _watch();
      FocusManager.instance.addEarlyKeyEventHandler(_escape);
    }
  }

  @override
  void dispose() {
    _release();
    _under.remove(this);
    _hearing.release();
    if (_shown) _hide();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MouseRegion(
    // Hears the mouse wherever the tooltip does, and leaves the hit to the
    // control, as if nothing stood round it.
    hitTestBehavior: HitTestBehavior.translucent,
    onEnter: (_) {
      _over = true;
      _under.add(this);
      _holder?._release();
      _watch();
    },
    onExit: (event) {
      _over = false;
      _under.remove(this);
      // Once every control has heard of the move.
      scheduleMicrotask(() => _watchMouse(event.position));
    },
    child: Focus(
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      onFocusChange: _focusChanged,
      child: widget.child,
    ),
  );
}

/// Makes a screen reader read a tooltip together with its control, and leaves
/// it out when it only repeats the control's name.
///
/// Put it round the [RawTooltip]. Without it the two are read separately.
///
/// ```dart
/// RawTooltipSemantics(
///   child: RawTooltip(
///     semanticsTooltip: 'Save',
///     tooltipBuilder: (context, animation) => const Text('Save'),
///     child: Semantics(button: true, label: 'Save', child: const Text('S')),
///   ),
/// )
/// ```
///
/// {@category Overlays & routes}
class RawTooltipSemantics extends SingleChildRenderObjectWidget {
  /// Joins the tooltip [child] with its control.
  const RawTooltipSemantics({super.key, required Widget super.child});

  /// Whether a [RawTooltip] stands round the widget of [context] and nothing
  /// else is inside it.
  ///
  /// Ask it in a control that shows its own name as a tooltip, and leave yours
  /// out when the app has put one round it already.
  ///
  /// ```dart
  /// Widget build(BuildContext context) =>
  ///     RawTooltipSemantics.isRound(context) ? button : tipped;
  /// ```
  static bool isRound(BuildContext context) {
    var found = false;
    context.visitAncestorElements((element) {
      final widget = element.widget;
      found = widget is RawTooltip;
      return !found &&
          widget is! Overlay &&
          widget is! SlottedMultiChildRenderObjectWidget &&
          widget is! SliverWithKeepAliveWidget &&
          !(widget is MultiChildRenderObjectWidget &&
              widget.children.length > 1);
    });
    return found;
  }

  @override
  RenderMergeSemantics createRenderObject(BuildContext context) =>
      _RenderTooltipSemantics(isSaid: CellReason.of(context) != null);

  @override
  void updateRenderObject(
    BuildContext context,
    covariant RenderMergeSemantics renderObject,
  ) => (renderObject as _RenderTooltipSemantics).isSaid =
      CellReason.of(context) != null;
}

class _RenderTooltipSemantics extends RenderMergeSemantics {
  _RenderTooltipSemantics({required this._isSaid});

  // Whether what is round it says the words already.
  bool get isSaid => _isSaid;
  bool _isSaid;
  set isSaid(bool value) {
    if (value == _isSaid) return;
    _isSaid = value;
    markNeedsSemanticsUpdate();
  }

  @override
  void assembleSemanticsNode(
    SemanticsNode node,
    SemanticsConfiguration config,
    Iterable<SemanticsNode> children,
  ) {
    final tooltip = config.tooltip.trim();
    super.assembleSemanticsNode(
      node,
      tooltip.isNotEmpty && (isSaid || _says(tooltip, config, children))
          ? (config.copy()..tooltip = '')
          : config,
      children,
    );
  }

  // Whether the merged node says [words] as its label or as one of the labels
  // in it: its own, or those of the nodes merged into it (a control with a node
  // of its own keeps its label there).
  static bool _says(
    String words,
    SemanticsConfiguration config,
    Iterable<SemanticsNode> children,
  ) {
    final labels = <String>[config.label.trim()];
    bool visit(SemanticsNode node) {
      labels.add(node.label.trim());
      node.visitChildren(visit);
      return true;
    }

    children.forEach(visit);
    return labels.contains(words) ||
        labels.where((label) => label.isNotEmpty).join('\n') == words ||
        labels.any((label) => label.split('\n').contains(words));
  }
}

/// What a tooltip shows, which stays as it was while the tooltip goes away.
///
/// Put it round what the `tooltipBuilder` of a [RawTooltip] builds. A press takes
/// the tooltip away, and may change what it says, as from "Pin" to "Unpin".
/// Without it the new words are seen while the tooltip fades.
///
/// ```dart
/// RawTooltip(
///   semanticsTooltip: pinned ? 'Unpin' : 'Pin',
///   tooltipBuilder: (context, animation) => RawTooltipContent(
///     animation: animation,
///     child: Text(pinned ? 'Unpin' : 'Pin'),
///   ),
///   child: button,
/// )
/// ```
///
/// {@category Overlays & routes}
class RawTooltipContent extends StatefulWidget {
  /// Shows [child] until the tooltip goes away.
  const RawTooltipContent({
    super.key,
    required this.animation,
    required this.child,
  });

  /// The animation that the `tooltipBuilder` is given.
  final Animation<double> animation;

  /// The tooltip.
  final Widget child;

  @override
  State<RawTooltipContent> createState() => _RawTooltipContentState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Animation<double>>('animation', animation),
    );
  }
}

class _RawTooltipContentState extends State<RawTooltipContent> {
  late Widget _shown = widget.child;

  @override
  void initState() {
    super.initState();
    widget.animation.addStatusListener(_statusChanged);
  }

  @override
  void didUpdateWidget(RawTooltipContent old) {
    super.didUpdateWidget(old);
    if (widget.animation != old.animation) {
      old.animation.removeStatusListener(_statusChanged);
      widget.animation.addStatusListener(_statusChanged);
    }
    if (widget.animation.status != AnimationStatus.reverse) {
      _shown = widget.child;
    }
  }

  // It may come back before it has gone.
  void _statusChanged(AnimationStatus status) {
    if (status != AnimationStatus.forward || _shown == widget.child) return;
    setState(() => _shown = widget.child);
  }

  @override
  void dispose() {
    widget.animation.removeStatusListener(_statusChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => HeardWhenMoved(child: _shown);
}

/// Places the tooltip that [builder] builds and tells it which side it opened
/// on, for an arrow that points at the control.
///
/// Give the `positionDelegate` of [builder] to the [RawTooltip], and read the
/// side in its `tooltipBuilder` with [sideOf]. The tooltip stays inside the
/// screen, clear of the on-screen keyboard and of a [RawPopoverPadding].
///
/// Set `ignorePointer` to true on a [RawTooltip] with nothing to press in it.
/// A click, the wheel and the hover then go to what is under it. It still stays
/// while the mouse is on it, with a [RawTooltipFocusTrigger] round the control.
///
/// ```dart
/// RawTooltipPlacement(
///   builder: (context, positionDelegate) => RawTooltip(
///     semanticsTooltip: 'Save the report',
///     positionDelegate: positionDelegate,
///     ignorePointer: true,
///     tooltipBuilder: (context, animation) =>
///         Text('Save the report, ${RawTooltipPlacement.sideOf(context)}'),
///     child: const RawTooltipFocusTrigger(child: Text('Save')),
///   ),
/// )
/// ```
///
/// {@category Overlays & routes}
// When ui_core's Flutter floor is a stable release whose RawTooltip tells its
// tooltipBuilder where the tip went (no issue filed yet), its body can defer
// to Flutter's; the widget stays.
class RawTooltipPlacement extends StatefulWidget {
  /// Places the tooltip that [builder] builds by [placement].
  const RawTooltipPlacement({
    super.key,
    this.placement = defaultPlacement,
    required this.builder,
  });

  /// Where the tooltip opens; [defaultPlacement] by default.
  final RawPopoverPlacement placement;

  /// Above the control and centred, 4 away from it; below when there is less
  /// than 48 above and more below.
  static const RawPopoverPlacement defaultPlacement = RawPopoverPlacement(
    side: RawPopoverSide.above,
    align: RawPopoverAlign.center,
    preferredExtent: 48,
    matchAnchorWidth: false,
  );

  /// Builds the [RawTooltip]. Pass it the `positionDelegate`.
  final Widget Function(
    BuildContext context,
    TooltipPositionDelegate positionDelegate,
  )
  builder;

  /// The side the tooltip at [context] opened on; null before its first layout.
  /// [context] is rebuilt when it changes.
  static RawPopoverSide? sideOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_TipSide>()?.notifier?.value;

  /// Where the control's centre is, in the coordinates of the tooltip at
  /// [context]; null outside a [RawTooltipPlacement].
  ///
  /// Use it to draw an arrow, also when the screen's edge has moved the tooltip
  /// aside: give it to a `CustomPainter` as its `repaint` and read it in
  /// `paint`. Its value is null before the first layout. A widget can't build
  /// from it.
  static ValueListenable<Offset?>? anchorOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_TipSide>()?.anchor;

  @override
  State<RawTooltipPlacement> createState() => _RawTooltipPlacementState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<RawPopoverPlacement>(
        'placement',
        placement,
        defaultValue: defaultPlacement,
      ),
    );
  }
}

class _RawTooltipPlacementState extends State<RawTooltipPlacement> {
  final ValueNotifier<RawPopoverSide?> _side = ValueNotifier(null);
  final ValueNotifier<Offset?> _anchor = ValueNotifier(null);
  TextDirection _direction = TextDirection.ltr;
  MediaQueryData? _view;
  EdgeInsets _padding = EdgeInsets.zero;

  // Whether the control opened a popover that still shows.
  bool _open = false;

  // Whether it explains a cell of a grid. Most people go down from there.
  bool _isOfCell = false;

  RawPopoverPlacement get _placement {
    final placement = widget.placement;
    if (!_isOfCell || placement.side == RawPopoverSide.above) return placement;
    return RawPopoverPlacement(
      side: RawPopoverSide.above,
      align: placement.align,
      gap: placement.gap,
      margin: placement.margin,
      flip: placement.flip,
      preferredExtent: placement.preferredExtent,
      fit: placement.fit,
      matchAnchorWidth: placement.matchAnchorWidth,
      maxWidth: placement.maxWidth,
    );
  }

  // Where the tip and its control are, in the overlay's coordinates.
  Rect _tip = Rect.zero, _control = Rect.zero;

  // Whether [at], on the screen, is on the tip or between it and the control.
  bool _isOnTip(Offset at) {
    final overlay = Overlay.maybeOf(context)?.context.findRenderObject();
    if (overlay is! RenderBox) return false;
    final point = overlay.globalToLocal(at);
    final left = math.max(_tip.left, _control.left);
    final top = math.max(_tip.top, _control.top);
    final right = math.min(_tip.right, _control.right);
    final bottom = math.min(_tip.bottom, _control.bottom);
    final between = Rect.fromPoints(Offset(left, top), Offset(right, bottom));
    return _tip.contains(point) || between.contains(point);
  }

  @override
  void dispose() {
    _side.dispose();
    _anchor.dispose();
    super.dispose();
  }

  // RawTooltip lays its tip out in the overlay less the on-screen keyboard,
  // and gives [position] the tip's target (the control's centre) and size in
  // the overlay's coordinates.
  Offset _position(TooltipPositionContext tip) {
    final placement = _placement;
    final anchor = Rect.fromCenter(
      center: tip.target,
      width: tip.targetSize.width,
      height: tip.targetSize.height,
    );
    final bounds = rawOverlayBounds(
      overlaySize: tip.overlaySize,
      view: _view?.removeViewInsets(removeBottom: true),
      padding: _padding,
      margin: placement.margin,
      half: screenHalfOf(
        anchor,
        overlay: Overlay.maybeOf(context)?.context.findRenderObject(),
        view: _view,
        textDirection: _direction,
      ),
    );
    final side = rawResolveSide(anchor, bounds, placement, _direction);
    final layout = RawOverlayLayout(
      anchor: anchor,
      bounds: bounds,
      side: side,
      placement: placement,
      textDirection: _direction,
      maxSize: rawOverlayMaxSize(
        anchor,
        bounds,
        side,
        placement.gap,
        _direction,
      ),
    );
    if (_open) {
      // The mouse came before the menu did, and rests on its key.
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (mounted && _open) RawTooltip.dismissAllToolTips();
      }, debugLabel: 'RawTooltipPlacement.open');
    }
    if (_side.value != side) {
      // Told after the frame that laid it out: the tip builds again then.
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (mounted) _side.value = side;
      }, debugLabel: 'RawTooltipPlacement.side');
      SchedulerBinding.instance.ensureVisualUpdate();
    }
    final at = layout.getPositionForChild(tip.overlaySize, tip.tooltipSize);
    _anchor.value = tip.target - at;
    _tip = at & tip.tooltipSize;
    _control = anchor;
    return at;
  }

  // The overlay's own view (the keyboard and the safe area as it has them),
  // with a dependency.
  MediaQueryData? _overlayView(BuildContext context) {
    final overlay = Overlay.maybeOf(context)?.context;
    final view = overlay?.getElementForInheritedWidgetOfExactType<MediaQuery>();
    if (view == null) return MediaQuery.maybeOf(context);
    context.dependOnInheritedElement(view);
    return (view.widget as MediaQuery).data;
  }

  @override
  Widget build(BuildContext context) {
    _direction = Directionality.of(context);
    _view = _overlayView(context);
    _padding = RawPopoverPadding.of(context);
    _open = AnchorOpen.of(context);
    _isOfCell = CellReason.of(context) != null;
    return _TipSide(
      notifier: _side,
      anchor: _anchor,
      child: FlutterPortal(
        child: Builder(
          builder: (context) => widget.builder(context, _position),
        ),
      ),
    );
  }
}

class _TipSide extends InheritedNotifier<ValueNotifier<RawPopoverSide?>> {
  const _TipSide({
    required super.notifier,
    required this.anchor,
    required super.child,
  });

  final ValueListenable<Offset?> anchor;
}
