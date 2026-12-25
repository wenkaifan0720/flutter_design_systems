/// A surface anchored to a widget, headless: popovers, hover cards and menu
/// anchors. Placement beside the anchor (or at a point in it) that flips to
/// the side with room and shifts to stay on screen, clear of the on-screen
/// keyboard (right to left aware), outside taps and Escape to close, focus
/// moved in on open and returned on close, arrow keys through a menu, hover
/// intent with delays. The design system paints the anchor and the surface.
///
/// Built on the widgets layer's [RawMenuAnchor] and [MenuController], so a
/// surface nested in another closes with it and a menubar's menus share one
/// group.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart' show RenderBlockSemantics;
import 'package:flutter/scheduler.dart';
import 'package:flutter/semantics.dart' show SemanticsRole;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'internal/back.dart';
import 'internal/focus_visible.dart';
import 'internal/kept_clear.dart';
import 'internal/placement.dart';
import 'internal/quiet_focus.dart';
import 'internal/surface_focus.dart';
import 'motion.dart';
import 'open_request.dart';

/// Which side of the anchor a surface sits on. [start] and [end] follow the
/// text direction.
///
/// {@category Overlays & routes}
enum RawPopoverSide {
  /// Under the anchor.
  below,

  /// Over the anchor.
  above,

  /// Before the anchor in reading order (left in left-to-right text).
  start,

  /// After the anchor in reading order.
  end;

  /// The side across the anchor.
  RawPopoverSide get opposite => switch (this) {
    below => above,
    above => below,
    start => end,
    end => start,
  };

  /// Whether the surface sits above or below.
  bool get isVertical => this == below || this == above;
}

/// How a surface lines up with its anchor along the side it sits on.
///
/// {@category Overlays & routes}
enum RawPopoverAlign {
  /// Their start edges line up (left edges in left-to-right text; top edges
  /// beside the anchor).
  start,

  /// Their centres line up.
  center,

  /// Their end edges line up.
  end,
}

/// How much of its own height (its width, beside the anchor) a surface
/// wants on its side before it takes the other: [RawPopoverPlacement.fit].
///
/// {@category Overlays & routes}
enum RawPopoverFit {
  /// It shrinks to the room on its side and scrolls inside (a list, a
  /// menu): it wants [RawPopoverPlacement.preferredExtent], or less when it
  /// is shorter, so a long list stays under its field while 200 px fit.
  scroll,

  /// It does not shrink (a calendar, a grid, a picker's wheels): it wants
  /// its whole measured extent, and takes the other side when its own can't
  /// hold it and the other has more room, so a month never runs off the
  /// screen, or shrinks and scrolls, while the other side holds it. It is
  /// measured on the roomier side, so a surface that caps itself at
  /// [RawPopoverInfo.maxSize] (scrolling where neither side holds it) still
  /// shows its whole extent.
  ///
  /// A surface that grows as it opens (a `SizeTransition`, an `Align` whose
  /// height factor follows [RawPopoverInfo.animation], an `AnimatedSize`)
  /// is measured whole from its first frame, so it opens on the side it
  /// ends on and keeps it through the reveal and back. This holds when the
  /// growing part is the surface itself or sits under single-child widgets
  /// such as a padding or a scroll view; a part growing inside a `Column`
  /// counts only as far as it has grown.
  whole,
}

/// What opens an anchored surface.
///
/// {@category Overlays & routes}
enum RawPopoverTrigger {
  /// The anchor's press toggles it ([RawOverlayAnchor.toggle]): a popover
  /// or a menu.
  press,

  /// A pointer resting on the anchor, keyboard focus on it, or a long press:
  /// a hover card.
  hover,

  /// Only its controller.
  manual,
}

/// Where a surface goes relative to its anchor.
///
/// {@category Overlays & routes}
@immutable
class RawPopoverPlacement {
  /// A placement on [side], lined up by [align].
  const RawPopoverPlacement({
    this.side = RawPopoverSide.below,
    this.align = RawPopoverAlign.start,
    this.gap = 4,
    this.margin = 8,
    this.flip = true,
    this.preferredExtent = 200,
    this.fit = RawPopoverFit.scroll,
    this.matchAnchorWidth = true,
    this.maxWidth = 320,
  }) : assert(maxWidth > 0);

  /// The side it prefers.
  final RawPopoverSide side;

  /// How it lines up along that side.
  final RawPopoverAlign align;

  /// Space between anchor and surface.
  final double gap;

  /// The least space between the surface and the screen's edge (beyond the
  /// safe area).
  final double margin;

  /// Whether it may move to the opposite side when its own lacks room.
  /// A leading-aligned menu with [matchAnchorWidth] can also align its
  /// trailing edge with the anchor to fit the screen. A trailing-aligned
  /// menu shifts only as far as the screen margin requires.
  final bool flip;

  /// The room it wants on its side before it flips: it flips when its side
  /// has less than this (or than its own extent, when shorter) and the
  /// opposite side has more. With [fit] at [RawPopoverFit.whole], it wants
  /// its whole extent instead, once measured.
  final double preferredExtent;

  /// Whether it shrinks to the room on its side and scrolls
  /// ([RawPopoverFit.scroll], a list's, the default) or wants its whole
  /// extent there before it picks the side ([RawPopoverFit.whole], a
  /// calendar's or a grid's).
  final RawPopoverFit fit;

  /// Whether, above or below the anchor, it is a list opened from a field
  /// (a select's, a combobox's, a menu from a form field): as wide as the
  /// anchor, wider only as far as its widest item needs, up to [maxWidth],
  /// never to the screen; with [align] at [RawPopoverAlign.start] it
  /// starts on the anchor's leading edge. Its width is set before its first
  /// frame, so a reveal inside it (an `Align` or a `SizeTransition` growing
  /// its height) stays under the field from the start. On by default; a
  /// popover that keeps its own width (a calendar under a date field, a
  /// picker) turns it off and sizes itself, its reveals sized to their
  /// child (`widthFactor: 1`) so they never spread to the overlay's width.
  /// Beside the anchor it has no effect.
  ///
  /// The widest item is read from the surface's intrinsic width, as
  /// `IntrinsicWidth` reads it: rows in a `Column` (in a
  /// `SingleChildScrollView` when they may scroll) say their width. A lazy
  /// list (a `ListView`) can't say it before it lays out, so it keeps the
  /// anchor's width.
  final bool matchAnchorWidth;

  /// With [matchAnchorWidth], the widest the surface grows past its anchor
  /// to fit its widest item, in logical pixels; an anchor wider than this
  /// keeps its own width. A long item past it wraps or fades, as the design
  /// system draws it.
  final double maxWidth;

  @override
  bool operator ==(Object other) =>
      other is RawPopoverPlacement &&
      other.side == side &&
      other.align == align &&
      other.gap == gap &&
      other.margin == margin &&
      other.flip == flip &&
      other.preferredExtent == preferredExtent &&
      other.fit == fit &&
      other.matchAnchorWidth == matchAnchorWidth &&
      other.maxWidth == maxWidth;

  @override
  int get hashCode => Object.hash(
    side,
    align,
    gap,
    margin,
    flip,
    preferredExtent,
    fit,
    matchAnchorWidth,
    maxWidth,
  );
}

/// The anchor, as [RawPopover.anchorBuilder] gets it.
///
/// {@category Overlays & routes}
@immutable
class RawOverlayAnchor {
  /// The anchor of an overlay driven by [controller].
  const RawOverlayAnchor({
    required this.controller,
    required this.isOpen,
    required this.open,
    required this.close,
    required this.toggle,
  });

  /// The overlay's controller: what [open], [close] and [toggle] call once
  /// [RawPopover.onOpenChangeRequested] lets them. Its own open and close
  /// ask nothing.
  final MenuController controller;

  /// Whether the surface is open. It becomes false as dismissal starts,
  /// so the anchor's expanded state follows the active menu.
  final bool isOpen;

  /// Opens it.
  final VoidCallback open;

  /// Closes it.
  final VoidCallback close;

  /// Opens it when closed, closes it when open: the anchor's press.
  final VoidCallback toggle;
}

/// What [RawPopover.overlayBuilder] paints the surface from.
///
/// {@category Overlays & routes}
@immutable
class RawPopoverInfo {
  /// Info for a surface on [side] of [anchorRect], opened at [position] when
  /// it opened at a point, whose place is told to [surfaceRect] (none, by
  /// default).
  const RawPopoverInfo({
    required this.side,
    required this.anchorRect,
    required this.maxSize,
    required this.animation,
    required this.close,
    this.position,
    this.surfaceRect = const _NoSurfaceRect(),
    ValueChanged<RawOpenChangeReason>? closeFor,
  }) : _closeWith = closeFor;

  /// The side it sits on, after any flip: where an arrow points from, the
  /// edge a grow animation starts at.
  final RawPopoverSide side;

  /// The anchor's rectangle in the overlay.
  final Rect anchorRect;

  /// The most room it has on that side; a long surface scrolls within it.
  /// Placed by a [RawPopover.positionDelegate], which may put it anywhere,
  /// the size of the bounds it keeps to
  /// ([RawPopoverPositionContext.bounds]).
  final Size maxSize;

  /// 0 to 1 as it opens, 1 to 0 as it closes, on a spring (critically damped
  /// under Reduce Motion). An underdamped spring passes 1 before it rests:
  /// clamp it before an `Opacity`, which asserts outside 0 to 1, and let it
  /// overshoot only in a scale or a move.
  final Animation<double> animation;

  /// Closes it, focus going back to where it was: for an item's press.
  /// [RawPopover.onOpenChangeRequested] hears [RawOpenChangeReason.close].
  final VoidCallback close;

  final ValueChanged<RawOpenChangeReason>? _closeWith;

  /// Closes it as [close] does, [RawPopover.onOpenChangeRequested] hearing
  /// [reason]: a menu's row closes it for [RawOpenChangeReason.itemPress].
  void closeFor(RawOpenChangeReason reason) {
    final closeWith = _closeWith;
    closeWith == null ? close() : closeWith(reason);
  }

  /// The point it opened at, in the anchor's coordinates, as given to
  /// `MenuController.open(position:)` (a context menu at the pointer); null
  /// when it opened from the anchor. A surface opened at a point draws no
  /// arrow: [side] is the side of the point it took.
  final Offset? position;

  /// The surface's rectangle in the overlay once it is laid out, after any
  /// flip and shift; null before its first layout.
  ///
  /// It is set as the surface is laid out, before it is painted. So a
  /// `CustomPainter` given it as its `repaint` listenable, which reads it in
  /// `paint`, points a tail or an arrow at the anchor from the first frame
  /// and follows the surface as it moves: the anchor's middle in the
  /// surface's own coordinates is `anchorRect.center - surfaceRect.value!
  /// .topLeft` (or [position] less the surface's offset from the anchor, for
  /// a surface opened at a point). A widget that reads it while it builds (a
  /// `ValueListenableBuilder`) is one frame late: paint the tail instead.
  final ValueListenable<Rect?> surfaceRect;
}

// A surface rectangle no one tells: [RawPopoverInfo]'s default.
class _NoSurfaceRect implements ValueListenable<Rect?> {
  const _NoSurfaceRect();

  @override
  Rect? get value => null;

  @override
  void addListener(VoidCallback listener) {}

  @override
  void removeListener(VoidCallback listener) {}
}

/// Places a [RawPopover]'s surface where its caller says: the surface's
/// top-left corner in the overlay, from [RawPopoverPositionContext].
///
/// {@category Overlays & routes}
typedef RawPopoverPositionDelegate = Offset Function(
  RawPopoverPositionContext context,
);

/// What a [RawPopoverPositionDelegate] places the surface from: the anchor,
/// the surface's size and the room round them, in the overlay's coordinates.
///
/// {@category Overlays & routes}
@immutable
class RawPopoverPositionContext {
  /// The context of a surface of [surfaceSize] anchored at [anchorRect].
  const RawPopoverPositionContext({
    required this.anchorRect,
    required this.surfaceSize,
    required this.overlaySize,
    required this.bounds,
    required this.side,
    required this.textDirection,
    this.position,
  });

  /// The anchor's rectangle in the overlay.
  final Rect anchorRect;

  /// The surface's size, laid out within [bounds] (the delegate may place it
  /// anywhere in them, over its anchor too) by [RawPopoverPlacement]'s
  /// widths, not within the room on [side].
  final Size surfaceSize;

  /// The overlay's size.
  final Size overlaySize;

  /// What the popover keeps to when it places itself, and what the surface
  /// is sized within: the overlay less the safe area, the on-screen
  /// keyboard, a [RawPopoverPadding] and [RawPopoverPlacement.margin]. A
  /// delegate may place the surface past it.
  final Rect bounds;

  /// The side [RawPopoverInfo.side] says: the placement's side, or the other
  /// after a flip.
  final RawPopoverSide side;

  /// The reading direction at the popover.
  final TextDirection textDirection;

  /// The point it opened at, in the anchor's coordinates
  /// ([RawPopoverInfo.position]); null when it opened from the anchor.
  final Offset? position;

  @override
  bool operator ==(Object other) =>
      other is RawPopoverPositionContext &&
      other.anchorRect == anchorRect &&
      other.surfaceSize == surfaceSize &&
      other.overlaySize == overlaySize &&
      other.bounds == bounds &&
      other.side == side &&
      other.textDirection == textDirection &&
      other.position == position;

  @override
  int get hashCode => Object.hash(
    anchorRect,
    surfaceSize,
    overlaySize,
    bounds,
    side,
    textDirection,
    position,
  );
}

/// The edges a surface opened under it keeps clear of, beyond the screen's
/// safe area and the on-screen keyboard: a design system's own chrome over
/// its pages, such as a desktop side bar a page's overlay runs under.
///
/// Every [RawPopover] below it (and so every menu, list, popover,
/// context menu and tooltip of ui_core's) keeps its surface inside the
/// overlay less [padding], as it keeps clear of a notch. Put it round the
/// pages the chrome stands over: a side bar 280 wide at the start of the
/// screen, say.
///
/// ```dart
/// RawPopoverPadding(
///   padding: const EdgeInsetsDirectional.only(start: 280),
///   child: const Text('A page beside the side bar'),
/// )
/// ```
///
/// {@category Overlays & routes}
class RawPopoverPadding extends InheritedWidget {
  /// Keeps the surfaces opened in [child] [padding] clear of the overlay's
  /// edges.
  const RawPopoverPadding({
    super.key,
    required this.padding,
    required super.child,
  });

  /// How far in from each edge of the overlay a surface stays, resolved by
  /// the reading direction where it is directional.
  final EdgeInsetsGeometry padding;

  /// The padding above [context], resolved by its reading direction; none
  /// ([EdgeInsets.zero]) when there is none above it.
  static EdgeInsets of(BuildContext context) {
    final padding = context
        .dependOnInheritedWidgetOfExactType<RawPopoverPadding>()
        ?.padding;
    if (padding == null) return EdgeInsets.zero;
    return padding.resolve(Directionality.maybeOf(context));
  }

  @override
  bool updateShouldNotify(RawPopoverPadding oldWidget) =>
      padding != oldWidget.padding;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<EdgeInsetsGeometry>('padding', padding));
  }
}

/// Paints the anchor.
///
/// {@category Overlays & routes}
typedef RawOverlayAnchorBuilder = Widget Function(
  BuildContext context,
  RawOverlayAnchor anchor,
);

/// Paints the surface.
///
/// {@category Overlays & routes}
typedef RawPopoverOverlayBuilder = Widget Function(
  BuildContext context,
  RawPopoverInfo info,
);

/// Hover intent: open after the pointer rests, close after it leaves, so a
/// surface does not flash as a pointer crosses its anchor and a pointer can
/// travel from the anchor into the surface. Defaults follow Radix's hover
/// card: 700 ms to open, 300 ms to close.
class _HoverIntent extends ChangeNotifier {
  /// Intent with these delays.
  _HoverIntent({
    this.openDelay = const Duration(milliseconds: 700),
    this.closeDelay = const Duration(milliseconds: 300),
  });

  /// How long a pointer rests before it opens.
  final Duration openDelay;

  /// How long after the pointer leaves before it closes.
  final Duration closeDelay;

  Timer? _timer;
  bool _open = false;

  /// Whether it wants the surface open.
  bool get isOpen => _open;

  /// A pointer entered the anchor or the surface (or focus came to the
  /// anchor): both count, so the pointer can cross from one to the other.
  void enter() {
    _timer?.cancel();
    if (_open) return;
    _timer = Timer(openDelay, () => _set(true));
  }

  /// The pointer left the anchor or the surface.
  void exit() {
    _timer?.cancel();
    if (!_open) return;
    _timer = Timer(closeDelay, () => _set(false));
  }

  /// Opens now: a long press on touch.
  void openNow() {
    _timer?.cancel();
    _set(true);
  }

  /// Closes now: Escape, or a tap elsewhere.
  void closeNow() {
    _timer?.cancel();
    _set(false);
  }

  void _set(bool value) {
    if (_open == value) return;
    _open = value;
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

class _FirstIntent extends Intent {
  const _FirstIntent();
}

// Down (forward) or Up in a menu.
class _StepIntent extends Intent {
  const _StepIntent({required this.forward});

  final bool forward;
}

class _LastIntent extends Intent {
  const _LastIntent();
}

// Never enabled: an arrow on a menu's anchor is left to the anchor's
// ancestors (a menubar, a toolbar's roving focus) instead of RawMenuAnchor
// moving focus by geometry.
class _LeaveArrows extends Action<DirectionalFocusIntent> {
  @override
  bool isEnabled(DirectionalFocusIntent intent) => false;

  @override
  Object? invoke(DirectionalFocusIntent intent) => null;
}

/// A surface anchored to [anchorBuilder]'s widget: a popover
/// ([RawPopoverTrigger.press], [focusOnOpen]), a hover card
/// ([RawPopoverTrigger.hover]) or a menu ([arrowKeyNavigation] on).
///
/// On open, focus moves into the surface (when [focusOnOpen]) and Tab stays
/// inside it; Escape, a tap outside or Android's back closes it, and focus
/// goes back to where it was (the anchor). The surface takes the side with
/// room ([RawPopoverPlacement]) and [RawPopoverInfo.side] says which;
/// it keeps clear of the screen's safe area, the on-screen keyboard and a
/// [RawPopoverPadding] above it. [RawPopoverInfo.surfaceRect] says
/// where it landed, for a tail or an arrow.
///
/// `controller.open(position: offset)` (an offset in the anchor) opens it at
/// that point, as a context menu opens at the pointer: below the point and
/// from its start in reading order, above it or towards its other end where
/// there is no room. [RawPopoverInfo.position] says so.
///
/// [positionDelegate] places the surface where the caller says instead (a
/// menu at the page's own place), sized by the bounds it keeps to rather
/// than one side's room, the popover keeping all else. [role] says what the
/// surface is to a screen reader (a menu, a dialog).
///
/// ```dart
/// RawPopover(
///   anchorBuilder: (context, anchor) =>
///       GestureDetector(onTap: anchor.toggle, child: const Text('More')),
///   overlayBuilder: (context, info) => const Text('Details'),
/// )
/// ```
///
/// {@category Recipes}
/// {@category Overlays & routes}
class RawPopover extends StatefulWidget {
  /// A surface anchored to [anchorBuilder]'s widget.
  const RawPopover({
    super.key,
    required this.anchorBuilder,
    required this.overlayBuilder,
    this.controller,
    this.trigger = RawPopoverTrigger.press,
    this.placement = const RawPopoverPlacement(),
    this.focusOnOpen = true,
    this.arrowKeyNavigation = false,
    this.semanticLabel,
    this.role,
    this.blockSemantics,
    this.holdsBack = true,
    this.loopsFocus = true,
    this.onOpenChanged,
    this.onOpenChangeRequested,
    this.hoverOpenDelay = const Duration(milliseconds: 700),
    this.hoverCloseDelay = const Duration(milliseconds: 300),
    this.consumeOutsideTaps = false,
    this.useRootOverlay = false,
    this.motion,
    @Deprecated(
      'Use motion: RawMotion.spring(dampingRatio: ..., stiffness: ...). This was deprecated in ui_core 3.1.0.',
    )
    this.dampingRatio = 1,
    @Deprecated(
      'Use motion: RawMotion.spring(dampingRatio: ..., stiffness: ...). This was deprecated in ui_core 3.1.0.',
    )
    this.stiffness = 1400,
    this.positionDelegate,
  }) : assert(dampingRatio > 0 && stiffness > 0);

  /// Paints the anchor; a press trigger calls [RawOverlayAnchor.toggle].
  final RawOverlayAnchorBuilder anchorBuilder;

  /// Paints the surface.
  final RawPopoverOverlayBuilder overlayBuilder;

  /// Opens and closes it from outside, and opens it at a point
  /// (`open(position:)`); null: it makes its own.
  final MenuController? controller;

  /// What opens it.
  final RawPopoverTrigger trigger;

  /// Where it goes.
  final RawPopoverPlacement placement;

  /// Whether focus moves into the surface when it opens (a popover, a menu)
  /// and Tab stays inside it; true by default. A hover card leaves focus on
  /// its anchor.
  ///
  /// A widget in the surface that asks for focus as it mounts
  /// (`autofocus: true`: a select's chosen option, a calendar's chosen day)
  /// takes it, however the surface was opened, and is kept in view.
  /// Otherwise it goes to the surface's first focusable widget, except in a
  /// menu ([arrowKeyNavigation]) a pointer opened: there it goes to the
  /// surface itself and no item is highlighted, as a menu opened with a
  /// click shows none; Down then focuses the first item and Up the last. A
  /// menu opened from the keyboard, or by a screen reader, starts on its
  /// first item.
  final bool focusOnOpen;

  /// Whether Up and Down move focus through the surface's items, wrapping,
  /// and Home and End go to the first and last: a menu; false by default.
  /// The arrows on the anchor are then the anchor's own and its ancestors'
  /// (a menubar moves along on them), never a move by geometry.
  final bool arrowKeyNavigation;

  /// What a screen reader calls the surface.
  final String? semanticLabel;

  /// What the surface is to a screen reader, on its node beside
  /// [semanticLabel]: [SemanticsRole.menu] for a menu, [SemanticsRole.dialog]
  /// for a popover that holds a task of its own. Null, the default: no role.
  ///
  /// The role is the surface's node's alone; the nodes inside keep their
  /// own. Flutter's debug checks of the role hold as anywhere: a menu holds
  /// at least one node, and a [SemanticsRole.menuItem] the design system
  /// gives a row sits under a menu.
  final SemanticsRole? role;

  /// Whether the page behind the open surface is hidden from a screen
  /// reader, as the page behind a modal route is ([BlockSemantics]): the
  /// reader reaches only the surface until it closes, as VoiceOver does in
  /// an iOS menu or popover and TalkBack in a Material menu that opens as a
  /// route. The anchor is hidden with the page.
  ///
  /// Null, the default: hidden for a menu ([arrowKeyNavigation]) and for a
  /// surface that takes the focus as it opens ([focusOnOpen]); not for a
  /// hover card ([RawPopoverTrigger.hover]), whose anchor keeps the focus,
  /// nor for a surface opened from inside another one (a submenu), which
  /// leaves that one in reach. False leaves the page in reach while it is
  /// open; true hides it from inside another surface too, that surface with
  /// it.
  ///
  /// The page is back as soon as the surface starts to close.
  final bool? blockSemantics;

  /// Whether a system back (Android's button or gesture, a
  /// `Navigator.maybePop`) closes it while it is open, and the page stays, as
  /// by default. False leaves back to the page, for a surface beside which the
  /// page is used on: then the page's own back button and iOS's swipe back
  /// work under it.
  final bool holdsBack;

  /// Whether Tab goes round in it, from its last item to its first, as by
  /// default. False lets Tab go on into the page at its ends, and from the
  /// page into it, for a surface beside which the page is used on.
  final bool loopsFocus;

  /// Called when it opens (true) or closes (false).
  final ValueChanged<bool>? onOpenChanged;

  /// Asked before a person opens or closes it, with what asked: the
  /// anchor's [RawOverlayAnchor.open], [RawOverlayAnchor.close] and
  /// [RawOverlayAnchor.toggle] ([RawOpenChangeReason.anchor]), a hover
  /// card's pointer or keyboard focus ([RawOpenChangeReason.hover]), Escape
  /// ([RawOpenChangeReason.escape]), a press outside it
  /// ([RawOpenChangeReason.outsidePress]), Android's back
  /// ([RawOpenChangeReason.back]), and [RawPopoverInfo.close]
  /// ([RawOpenChangeReason.close]) or [RawPopoverInfo.closeFor]. False
  /// refuses: it stays as it is, and the focus where it is. Null, the
  /// default: nothing is asked. [onOpenChanged] tells what went through.
  ///
  /// Not asked: its [controller]'s own open and close (the anchor's
  /// `controller` too), and the closes the popover makes itself, as a
  /// route is pushed over its anchor, the focus leaves its route, the page
  /// scrolls under it, the window resizes or another menu of its group
  /// opens.
  final RawOpenChangeRequestCallback? onOpenChangeRequested;

  /// A hover card's wait before it opens.
  final Duration hoverOpenDelay;

  /// A hover card's wait before it closes once the pointer leaves.
  final Duration hoverCloseDelay;

  /// Whether a tap outside that closes it goes no further.
  final bool consumeOutsideTaps;

  /// Whether it shows in the root overlay rather than the nearest.
  final bool useRootOverlay;

  /// How the surface comes and goes: a spring ([RawMotion.spring]); a timed
  /// token or [RawMotion.none] runs as [RawMotionPolicy.springOf] gives it.
  /// Null: `RawMotion.spring(dampingRatio: 1, stiffness: 1400)`, or the
  /// deprecated [dampingRatio] and [stiffness] when given.
  final RawMotion? motion;

  /// The presence spring's damping ratio (ζ).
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

  /// Places the surface where the caller says, as Flutter's
  /// `RawTooltip.positionDelegate` places a tooltip: from the anchor, the
  /// surface's size and the room round them, it returns the surface's
  /// top-left corner in the overlay, which the popover keeps as given, in
  /// either reading direction
  /// ([RawPopoverPositionContext.textDirection] says which). Null: the
  /// popover places itself by [placement].
  ///
  /// A surface the delegate places may land anywhere (turned over its
  /// anchor, say), so it is sized by the bounds the popover keeps to
  /// ([RawPopoverPositionContext.bounds]: the overlay less the safe area,
  /// the on-screen keyboard, a [RawPopoverPadding] and
  /// [RawPopoverPlacement.margin]), not by the room on one side of its
  /// anchor: as tall as it needs up to the bounds' height, as wide as
  /// [placement]'s widths allow within theirs, and [RawPopoverInfo.maxSize]
  /// is the bounds' size. [placement] still picks the side
  /// [RawPopoverInfo.side] says.
  ///
  /// The popover keeps all else: it opens, closes and moves focus as before,
  /// and a screen reader hears the same. [RawPopoverInfo.surfaceRect] says
  /// where it landed.
  ///
  /// A menu 12 px under its anchor, its trailing edge on the anchor's:
  /// `(c) => Offset(c.textDirection == TextDirection.ltr ? c.anchorRect.right -
  /// c.surfaceSize.width : c.anchorRect.left, c.anchorRect.bottom + 12)`.
  final RawPopoverPositionDelegate? positionDelegate;

  /// Keeps the popovers round [context] open while [future] runs: a route
  /// that a widget in a popover's surface pushes and waits on (a select's
  /// list or sheet, a picker) covers the popover rather than closing it, as
  /// a route pushed over its anchor would, and the popover is there again,
  /// focus and all, as the route goes. A popover opened from inside another
  /// keeps that one open with it. Returns [future].
  ///
  /// Until [future] completes, a press in the route or on its barrier is the
  /// route's, not a press outside the popover, and nothing closes the
  /// popover but its surface's own close ([RawPopoverInfo.close],
  /// [RawPopoverInfo.closeFor]).
  ///
  /// Pass it the push from a context in the surface:
  /// `await RawPopover.stayOpenWhile(context, Navigator.of(context).push(route))`.
  /// Outside a popover's surface it does nothing. An overlay shown from the
  /// surface (an [OverlayPortal]'s child) goes in a [RawPopoverTapRegion]
  /// instead.
  static Future<T> stayOpenWhile<T>(BuildContext context, Future<T> future) {
    for (
      var surface = context.getInheritedWidgetOfExactType<_InSurface>();
      surface != null && surface.owner.mounted;
      surface = surface.owner.context
          .getInheritedWidgetOfExactType<_InSurface>()
    ) {
      surface.owner._holdUntil(future);
    }
    return future;
  }

  @override
  State<RawPopover> createState() => _RawAnchoredOverlayState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        ObjectFlagProperty<RawOverlayAnchorBuilder>.has(
          'anchorBuilder',
          anchorBuilder,
        ),
      )
      ..add(
        ObjectFlagProperty<RawPopoverOverlayBuilder>.has(
          'overlayBuilder',
          overlayBuilder,
        ),
      )
      ..add(
        ObjectFlagProperty<RawPopoverPositionDelegate>.has(
          'positionDelegate',
          positionDelegate,
        ),
      )
      ..add(
        DiagnosticsProperty<MenuController>(
          'controller',
          controller,
          defaultValue: null,
        ),
      )
      ..add(
        EnumProperty<RawPopoverTrigger>(
          'trigger',
          trigger,
          defaultValue: RawPopoverTrigger.press,
        ),
      )
      ..add(
        DiagnosticsProperty<RawPopoverPlacement>(
          'placement',
          placement,
          defaultValue: const RawPopoverPlacement(),
        ),
      )
      ..add(
        FlagProperty(
          'focusOnOpen',
          value: focusOnOpen,
          ifFalse: 'focusOnOpen: false',
          defaultValue: true,
        ),
      )
      ..add(
        FlagProperty(
          'arrowKeyNavigation',
          value: arrowKeyNavigation,
          ifTrue: 'arrowKeyNavigation',
          defaultValue: false,
        ),
      )
      ..add(
        FlagProperty(
          'holdsBack',
          value: holdsBack,
          ifFalse: 'holdsBack: false',
          defaultValue: true,
        ),
      )
      ..add(
        FlagProperty(
          'loopsFocus',
          value: loopsFocus,
          ifFalse: 'loopsFocus: false',
          defaultValue: true,
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(EnumProperty<SemanticsRole>('role', role, defaultValue: null))
      ..add(
        FlagProperty(
          'blockSemantics',
          value: blockSemantics,
          ifTrue: 'hides the page from a screen reader',
          ifFalse: 'leaves the page in reach',
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<bool>>.has(
          'onOpenChanged',
          onOpenChanged,
        ),
      )
      ..add(
        ObjectFlagProperty<RawOpenChangeRequestCallback>.has(
          'onOpenChangeRequested',
          onOpenChangeRequested,
        ),
      )
      ..add(
        DiagnosticsProperty<Duration>(
          'hoverOpenDelay',
          hoverOpenDelay,
          defaultValue: const Duration(milliseconds: 700),
        ),
      )
      ..add(
        DiagnosticsProperty<Duration>(
          'hoverCloseDelay',
          hoverCloseDelay,
          defaultValue: const Duration(milliseconds: 300),
        ),
      )
      ..add(
        FlagProperty(
          'consumeOutsideTaps',
          value: consumeOutsideTaps,
          ifTrue: 'consumeOutsideTaps',
          defaultValue: false,
        ),
      )
      ..add(
        FlagProperty(
          'useRootOverlay',
          value: useRootOverlay,
          ifTrue: 'useRootOverlay',
          defaultValue: false,
        ),
      )
      ..add(
        DiagnosticsProperty<RawMotion>('motion', motion, defaultValue: null),
      )
      ..add(DoubleProperty('dampingRatio', dampingRatio, defaultValue: 1))
      ..add(DoubleProperty('stiffness', stiffness, defaultValue: 1400));
  }
}

/// A [TapRegion] in the group of the popover round it: a press on [child] is
/// a press in that popover, which stays open.
///
/// A list, a menu or a picker that a widget in a popover's surface shows in
/// an overlay of its own (an [OverlayPortal]'s child, drawn outside the
/// surface) goes in one, so that a pick in it does not close the popover.
/// `RawCombobox` and `RawTagInput` put their lists in one, and
/// `RawTextField` its selection menu. A [RawPopover]
/// opened from inside another needs none: it is in that one's group
/// already. A route pushed from the surface keeps the popover open by
/// [RawPopover.stayOpenWhile].
///
/// Outside a popover's surface it is [child] alone.
class RawPopoverTapRegion extends StatelessWidget {
  /// Puts [child] in the group of the popover round it.
  const RawPopoverTapRegion({super.key, required this.child});

  /// What a press in is a press in the popover.
  final Widget child;

  /// The tap region group of the popover round [context], for an overlay
  /// built outside it (an [OverlayEntry]'s child, a field's selection menu)
  /// to put in a [TapRegion] of its own: null outside a popover's surface.
  static Object? groupIdOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_InSurface>()?.groupId;

  @override
  Widget build(BuildContext context) {
    final surface = context.dependOnInheritedWidgetOfExactType<_InSurface>();
    if (surface == null) return child;
    return TapRegion(groupId: surface.groupId, child: child);
  }
}

class _RawAnchoredOverlayState extends State<RawPopover>
    with SingleTickerProviderStateMixin {
  MenuController? _own;
  late final AnimationController _presence = AnimationController.unbounded(
    vsync: this,
  );
  late final FocusScopeNode _scope = FocusScopeNode(debugLabel: 'RawPopover');
  // The input, heard while it stands: a keyboard's focus shows a hover
  // card, a pointer's does not; a surface a pointer opened shows no focus.
  final RawFocusHearing _hearing = RawFocusVisible.hold();
  // The surface itself, inside [_scope]: a menu a pointer opened holds the
  // keys here, no item lit.
  final FocusNode _surfaceNode = FocusNode(
    debugLabel: 'RawPopover surface',
    skipTraversal: true,
  );
  // Where the surface landed, for the look's tail.
  final RawSurfaceRect _placed = RawSurfaceRect();
  // The surface's extent along its side's axis as last laid out, measured
  // in the larger room round its anchor: what its side must hold.
  double? _extent;

  // Told the surface's extent as it is laid out. On the wrong side for it,
  // the surface waits unpainted for the next frame, built with it.
  void _onExtent(double extent, bool wrongSide) {
    _extent = extent;
    if (!wrongSide) return;
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        if (mounted) setState(() {});
      }, debugLabel: 'RawPopover.side')
      ..ensureVisualUpdate();
  }

  // Whether the pointer moved last in the surface, else the keys.
  final ValueNotifier<bool> _byPointer = ValueNotifier(false);
  // The keys of a surface no item holds (a menu's typed letters).
  final ValueNotifier<FocusOnKeyEventCallback?> _surfaceKeys = ValueNotifier(
    null,
  );
  _HoverIntent? _intent;
  FocusNode? _returnTo;
  bool _open = false;
  // Closing: its spring running down. Focus has gone back; drawn through the
  // spring, the surface takes no pointer and nothing in it takes the focus
  // again (built again with it).
  bool _closing = false;
  RawOpenedBy _openedBy = RawOpenedBy.other;
  // A pointer resting on the anchor (any trigger): a click that arrives as a
  // semantics tap with no press (the web, semantics on) is the pointer's.
  bool _anchorHovered = false;

  // Round the anchor, taking no focus itself: the anchor's own node is the
  // first one in it that can take focus.
  final FocusNode _anchorArea = FocusNode(
    debugLabel: 'RawPopover anchor',
    canRequestFocus: false,
    skipTraversal: true,
  );
  // A pointer pressed on the anchor, until the frame its press ends in: the
  // open it makes is the anchor's, though a tap leaves the focus where it
  // was.
  bool _anchorPressed = false;

  // Whether the anchor stands in another surface (a submenu's row).
  bool _inSurface = false;

  // What a widget in the surface waits on that it stays open while
  // (RawPopover.stayOpenWhile): a route over it.
  final Set<Object> _holds = {};
  // Closing by its own close (its surface's, a press outside it, a key),
  // not by one asked of it from outside.
  bool _closingItself = false;

  // Whether a widget in the surface waits on a route over it.
  bool get _heldUnder => _holds.isNotEmpty;

  void _holdUntil(Future<Object?> future) {
    final hold = Object();
    _holds.add(hold);
    future.whenComplete(() {
      if (!_holds.remove(hold) || !mounted || _heldUnder) return;
      // Done, with another route over the anchor's: closed, as under any.
      if (!_routeCurrent || _focusLeftRoute) _closeCovered();
    }).ignore();
  }

  // The overlay portal round the anchor hangs the surface's semantics from
  // its own node, round the anchor (its Semantics.traversalParentIdentifier,
  // read as the anchor builds): hidden with the page, that node would take
  // the surface with it on Android and iOS. While the page is hidden, a node
  // of this entry, over the page, holds that identifier in its place.
  Object? _traversalParent;
  OverlayEntry? _standIn;

  bool get _blocks =>
      widget.blockSemantics ??
      (widget.trigger != RawPopoverTrigger.hover &&
          (widget.arrowKeyNavigation || widget.focusOnOpen) &&
          !_inSurface);

  // Whether the surface hides the page now: while the stand-in holds the
  // surface's place, so no frame drops both, or has both.
  bool get _hidesPage =>
      _open &&
      !_closing &&
      (_traversalParent == null ? _blocks : _standIn != null);

  // Puts the stand-in in while the page is to be hidden, and takes it out.
  void _syncStandIn() {
    final want =
        mounted && _blocks && _open && !_closing && _traversalParent != null;
    if (want == (_standIn != null)) return;
    // The page left in reach by a surface that stays.
    final stays = mounted && _open && !_closing;
    if ((want || stays) &&
        SchedulerBinding.instance.schedulerPhase ==
            SchedulerPhase.persistentCallbacks) {
      WidgetsBinding.instance
        ..addPostFrameCallback((_) => _syncStandIn())
        ..ensureVisualUpdate();
      return;
    }
    if (!want) {
      _standIn!
        ..remove()
        ..dispose();
      _standIn = null;
      if (stays) setState(() {});
      return;
    }
    final overlay = Overlay.maybeOf(
      context,
      rootOverlay: widget.useRootOverlay,
    );
    if (overlay == null) return;
    final identifier = _traversalParent;
    _standIn = OverlayEntry(
      builder: (_) => IgnorePointer(
        child: Semantics(
          container: true,
          traversalParentIdentifier: identifier,
          child: const SizedBox.shrink(),
        ),
      ),
    );
    overlay.insert(_standIn!);
    setState(() {});
  }

  // The identifier the overlay portal round [context] (the anchor) gives
  // its node; null where none does.
  static Object? _traversalParentOf(BuildContext context) {
    Object? found;
    context.visitAncestorElements((element) {
      final widget = element.widget;
      if (widget is Semantics) {
        found = widget.properties.traversalParentIdentifier;
      }
      return found == null && widget is! RawMenuAnchor;
    });
    return found;
  }

  void _anchorReleased() {
    WidgetsBinding.instance
      ..addPostFrameCallback((_) => _anchorPressed = false)
      ..ensureVisualUpdate();
  }

  // Where focus goes when the surface closes: to the anchor, when the anchor
  // opened it (pressed, clicked, or from the keys while focused), even after
  // a tap, as a menu button's menu gives it back; else where it was.
  FocusNode? _returnFor(FocusNode current) {
    if (_anchorArea.hasFocus) return current;
    // A region's (a context menu's): where it was, as a right click there
    // moves no focus.
    if (widget.key is RawRegionAnchorKey) return current;
    if (_anchorPressed || _openedBy == RawOpenedBy.pointer) {
      for (final node in _anchorArea.descendants) {
        if (node.canRequestFocus && !node.skipTraversal) return node;
      }
    }
    return current;
  }

  // While the surface is open, the anchor's route holds [_back]: a system
  // back (Android's button or gesture) closes it, innermost first, and the
  // page stays; the next back pops the page.
  late final RawBackHold _back = RawBackHold(() {
    if (mounted) _closeFor(RawOpenChangeReason.back);
  });
  ModalRoute<Object?>? _route;

  void _holdBack(bool on) =>
      on && widget.holdsBack ? _back.hold(_route) : _back.release();

  MenuController get _controller =>
      widget.controller ?? (_own ??= MenuController());

  @override
  void initState() {
    super.initState();
    _syncIntent();
    _syncScope();
  }

  void _syncScope() => _scope.traversalEdgeBehavior = widget.loopsFocus
      ? TraversalEdgeBehavior.closedLoop
      : TraversalEdgeBehavior.parentScope;

  // Whether the anchor's route is its navigator's top one; a route pushed
  // over it (an alert, a dialog, a sheet) closes the surface.
  bool _routeCurrent = true;
  // The anchor's route's focus scope, watched while the surface is open: a
  // route pushed on another navigator (an alert on the root navigator, over
  // a page in a nested one) leaves the anchor's route current in its own,
  // but takes the focus out of it.
  FocusNode? _routeScope;
  // Closing because a route covers the anchor: focus is the new route's,
  // never sent back to the anchor under it.
  bool _covered = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _route = ModalRoute.of(context);
    if (_back.isHeld) _holdBack(true);
    final current = ModalRoute.isCurrentOf(context) ?? true;
    final pushedOver = _routeCurrent && !current;
    _routeCurrent = current;
    if (pushedOver) _closeCovered();
  }

  // The scope a route puts round its page, which holds the anchor and the
  // surface (an overlay portal's child is focused where its portal is): of
  // the focus nodes round the anchor, the one its navigator holds.
  FocusNode? _scopeOfRoute() {
    final navigator = Navigator.maybeOf(context)?.focusNode;
    final here = Focus.maybeOf(context, scopeOk: true, createDependency: false);
    if (navigator == null || here == null) return null;
    for (final node in [here, ...here.ancestors]) {
      if (identical(node.parent, navigator)) return node;
    }
    return null;
  }

  bool get _focusLeftRoute {
    final scope = _routeScope;
    final primary = FocusManager.instance.primaryFocus;
    // The app sent to the background parks focus on the root scope.
    if (scope == null ||
        primary == null ||
        primary == FocusManager.instance.rootScope) {
      return false;
    }
    return primary != scope && !primary.ancestors.contains(scope);
  }

  void _focusMoved() {
    if (_controller.isOpen && _focusLeftRoute) _closeCovered();
  }

  void _watchFocus(bool on) {
    FocusManager.instance.removeListener(_focusMoved);
    _routeScope = on ? _scopeOfRoute() : null;
    if (on && _routeScope != null) {
      FocusManager.instance.addListener(_focusMoved);
    }
  }

  // Left open, the surface stays drawn in its own route, under the new
  // one, and keeps the focus. Closed once this frame is built.
  void _closeCovered() {
    if (!_controller.isOpen) return;
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        if (!mounted || !_controller.isOpen || _heldUnder) return;
        if (_routeCurrent && !_focusLeftRoute) return;
        _covered = true;
        _controller.close();
      })
      ..ensureVisualUpdate();
  }

  @override
  void didUpdateWidget(RawPopover oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.trigger != widget.trigger ||
        oldWidget.hoverOpenDelay != widget.hoverOpenDelay ||
        oldWidget.hoverCloseDelay != widget.hoverCloseDelay) {
      _syncIntent();
    }
    if (oldWidget.blockSemantics != widget.blockSemantics) _syncStandIn();
    if (oldWidget.loopsFocus != widget.loopsFocus) _syncScope();
    if (oldWidget.holdsBack != widget.holdsBack && _open && !_closing) {
      _holdBack(true);
    }
  }

  void _syncIntent() {
    _intent?.removeListener(_hoverChanged);
    _intent?.dispose();
    _intent = null;
    if (widget.trigger == RawPopoverTrigger.hover) {
      _intent = _HoverIntent(
        openDelay: widget.hoverOpenDelay,
        closeDelay: widget.hoverCloseDelay,
      )..addListener(_hoverChanged);
    }
  }

  void _hoverChanged() {
    final intent = _intent!;
    if (intent.isOpen && !_controller.isOpen) {
      _openFor(RawOpenChangeReason.hover);
    } else if (!intent.isOpen && _controller.isOpen) {
      _closeFor(RawOpenChangeReason.hover);
    }
  }

  @override
  void dispose() {
    _standIn
      ?..remove()
      ..dispose();
    _standIn = null;
    _hearing.release();
    _watchFocus(false);
    _holdBack(false);
    _intent?.removeListener(_hoverChanged);
    _intent?.dispose();
    _presence.dispose();
    _scope.dispose();
    _surfaceNode.dispose();
    _placed.dispose();
    _byPointer.dispose();
    _surfaceKeys.dispose();
    _anchorArea.dispose();
    super.dispose();
  }

  SpringDescription get _spring =>
      RawMotionPolicy.of(context).springOf(widget._token);

  void _onOpenRequested(Offset? position, VoidCallback showOverlay) {
    _closing = false;
    _openedBy = rawOpenedBy(pressed: _anchorPressed, hovered: _anchorHovered);
    _byPointer.value = _openedBy == RawOpenedBy.pointer;
    _placed.value = null;
    final current = FocusManager.instance.primaryFocus;
    if (current != null && !_scope.hasFocus && !_scope.hasPrimaryFocus) {
      _returnTo = _returnFor(current);
    }
    _holdBack(true);
    showOverlay();
    _presence.springTo(1, _spring);
  }

  void _onOpen() {
    if (!_open) {
      _open = true;
      widget.onOpenChanged?.call(true);
    }
    _watchFocus(true);
    _holdBack(true);
    _syncStandIn();
    if (widget.focusOnOpen) {
      // The surface mounts in this frame; focus it once it has.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !_controller.isOpen) return;
        // A widget that asked for focus as it mounted has it now, ahead of
        // the first item.
        FocusManager.instance.applyFocusChangesIfNeeded();
        final primary = FocusManager.instance.primaryFocus;
        // The surface itself asked for as it mounted (a select the pointer
        // opened, no option lit) keeps it too.
        if (primary == _surfaceNode) return;
        if (primary != null &&
            primary != _scope &&
            primary.ancestors.contains(_scope)) {
          _keepInView(primary);
          return;
        }
        if (widget.arrowKeyNavigation && _openedBy == RawOpenedBy.pointer) {
          _focusSurface();
        } else {
          _focusEdge(first: true);
        }
      });
    }
  }

  // The keys on the surface itself, no item lit.
  void _focusSurface() {
    if (_closing || !_controller.isOpen) return;
    if (_surfaceNode.context != null) _surfaceNode.requestFocus();
  }

  // Down or Up in a menu: from the surface itself, to the first or last
  // item; from an item, on to the next or previous, round past the ends.
  void _step({required bool forward}) {
    if (_surfaceNode.hasPrimaryFocus) {
      _focusEdge(first: forward);
      return;
    }
    final primary = FocusManager.instance.primaryFocus;
    forward ? primary?.nextFocus() : primary?.previousFocus();
  }

  void _onCloseRequested(VoidCallback hideOverlay) {
    // A menu that opens asks all its group's menus to close, itself among
    // them, before it shows: that request is not a close.
    if (!_controller.isOpen || _closing) return;
    // Under a route a widget in it pushed, only its own close closes it: a
    // press in that route reaches the menus round it as a press outside
    // theirs, and they ask theirs to close.
    if (_heldUnder && !_closingItself) return;
    setState(() => _closing = true);
    if (_open) {
      setState(() => _open = false);
      widget.onOpenChanged?.call(false);
    }
    // A back while it closes is the page's, and so is a screen reader.
    _holdBack(false);
    _syncStandIn();
    _restoreFocus();
    _intent?.closeNow();
    if (!_presence.isAnimating && _presence.value <= 0) {
      hideOverlay();
      return;
    }
    _presence.springTo(0, _spring).whenComplete(() {
      if (mounted && _presence.value <= 0.001) hideOverlay();
    });
  }

  void _onClose() {
    _closing = false;
    _holds.clear();
    _watchFocus(false);
    _holdBack(false);
    _presence.value = 0;
    if (_open) {
      _open = false;
      widget.onOpenChanged?.call(false);
    }
    _syncStandIn();
  }

  void _restoreFocus() {
    final target = _returnTo;
    _returnTo = null;
    final primary = FocusManager.instance.primaryFocus;
    final inside = _scope.hasFocus || primary == null;
    if (_covered) {
      // A route over the anchor's has focus, or takes it as it builds.
      _covered = false;
      if (_scope.hasFocus) _scope.unfocus();
      return;
    }
    if (!inside) return;
    if (target != null && target.context != null && target.canRequestFocus) {
      // Given back, not given by the user: a field's list stays closed.
      RawQuietFocus.restore(target);
    } else {
      _scope.unfocus();
    }
  }

  // Focuses the surface's first or last item and keeps it wholly in view.
  // From Home or End ([run]), a lazy list, which builds only the rows near
  // its view, runs to that end first, so its first or last row is built.
  void _focusEdge({required bool first, bool run = false}) {
    final nodes = _inReadingOrder(
      _scope.traversalDescendants
          .where((n) => n.canRequestFocus && !n.skipTraversal)
          .toList(),
    );
    if (nodes.isEmpty) {
      _scope.requestFocus();
      return;
    }
    final node = first ? nodes.first : nodes.last;
    final context = node.context;
    final position = context == null ? null : _innerScroll(context);
    if (run && position != null && position.hasContentDimensions) {
      final end = first ? position.minScrollExtent : position.maxScrollExtent;
      if (position.pixels != end) {
        position.jumpTo(end);
        WidgetsBinding.instance
          ..addPostFrameCallback((_) {
            if (mounted && _controller.isOpen) _focusEdge(first: first);
          })
          ..ensureVisualUpdate();
        return;
      }
    }
    node.requestFocus();
    _keepInView(node, position);
  }

  // Keeps [node]'s widget wholly in view in the list that scrolls it inside
  // the surface ([position], when known).
  void _keepInView(FocusNode node, [ScrollPosition? position]) {
    final context = node.context;
    position ??= context == null ? null : _innerScroll(context);
    final row = context?.findRenderObject();
    if (position == null || row == null || !row.attached) return;
    position
      ..ensureVisible(
        row,
        alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
      ).ignore()
      ..ensureVisible(
        row,
        alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtStart,
      ).ignore();
  }

  // [nodes] as they are read, top to bottom, then from the line's start: a
  // lazy list adds the rows it builds after those it built before, so the
  // order they joined the focus tree in is not where they are.
  List<FocusNode> _inReadingOrder(List<FocusNode> nodes) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    Rect? at(FocusNode node) {
      final box = node.context?.findRenderObject();
      return box is RenderBox && box.attached && box.hasSize ? node.rect : null;
    }

    final placed = [
      for (final (i, node) in nodes.indexed) (i: i, node: node, rect: at(node)),
    ];
    placed.sort((a, b) {
      final ra = a.rect, rb = b.rect;
      if (ra == null || rb == null) return a.i.compareTo(b.i);
      if ((ra.top - rb.top).abs() > 0.5) return ra.top.compareTo(rb.top);
      final along = rtl
          ? rb.right.compareTo(ra.right)
          : ra.left.compareTo(rb.left);
      return along != 0 ? along : a.i.compareTo(b.i);
    });
    return [for (final p in placed) p.node];
  }

  // The list that scrolls [context] inside the surface, if any: never the
  // page's round the anchor, which the surface sees as well (it inherits from
  // where its anchor is).
  ScrollPosition? _innerScroll(BuildContext context) {
    final inner = Scrollable.maybeOf(context);
    final scope = _scope.context;
    final outer = scope == null ? null : Scrollable.maybeOf(scope);
    return inner == null || identical(inner, outer) ? null : inner.position;
  }

  // Whether [RawPopover.onOpenChangeRequested] lets it open ([open]) or
  // close, for [reason].
  bool _allows(bool open, RawOpenChangeReason reason) =>
      widget.onOpenChangeRequested?.call(
        RawOpenChangeRequest(open: open, reason: reason),
      ) ??
      true;

  // A person's open: asked while it is shut or closing.
  void _openFor(RawOpenChangeReason reason) {
    final shut = !_controller.isOpen || _closing;
    if (shut && !_allows(true, reason)) return;
    _controller.open();
  }

  // A person's close: asked while it is open and not closing.
  void _closeFor(RawOpenChangeReason reason) {
    final open = _controller.isOpen && !_closing;
    if (open && !_allows(false, reason)) return;
    _closingItself = true;
    try {
      _controller.close();
    } finally {
      _closingItself = false;
    }
  }

  // The overlay's own view, which the surface keeps clear of: the anchor's
  // may have had the keyboard's inset or the status bar's padding taken out
  // by a page's scaffold round it. A dependency on it, so a keyboard that
  // opens or a window that turns moves an open surface.
  MediaQueryData? _overlayView(BuildContext context) {
    final overlay = Overlay.maybeOf(
      context,
      rootOverlay: widget.useRootOverlay,
    )?.context;
    final view = overlay?.getElementForInheritedWidgetOfExactType<MediaQuery>();
    if (view == null) return MediaQuery.maybeOf(context);
    context.dependOnInheritedElement(view);
    return (view.widget as MediaQuery).data;
  }

  // The surface's keys while it holds them itself (no item lit): Tab goes to
  // the first item (Shift+Tab the last), anything else to [_surfaceKeys].
  KeyEventResult _onSurfaceKey(FocusNode node, KeyEvent event) {
    if (event is! KeyUpEvent) _byPointer.value = false;
    if (!_surfaceNode.hasPrimaryFocus) return KeyEventResult.ignored;
    if (event is KeyDownEvent && event.logicalKey == LogicalKeyboardKey.tab) {
      _focusEdge(first: !HardwareKeyboard.instance.isShiftPressed);
      return KeyEventResult.handled;
    }
    return _surfaceKeys.value?.call(node, event) ?? KeyEventResult.ignored;
  }

  // The overlay's bounds less the shell's navigation a toaster keeps clear
  // along the top and the bottom (its tab bar, its top header; not a page's
  // foot, which is the page's), and the margin from them: where the surface
  // would rather stay. Null when there is none, or where the anchor stands
  // in it (a menu from the tab bar).
  Rect? _clearOf(BuildContext context, Rect bounds, Rect anchor) {
    final area = KeptClearScope.maybeOf(context);
    final overlay = Overlay.maybeOf(
      context,
      rootOverlay: widget.useRootOverlay,
    )?.context.findRenderObject();
    if (area == null || overlay is! RenderBox) return null;
    final free = area.freeIn(overlay);
    if (free == null) return null;
    final margin = widget.placement.margin;
    var top = bounds.top;
    var bottom = bounds.bottom;
    if (anchor.top >= free.top) top = math.max(top, free.top + margin);
    if (anchor.bottom <= free.bottom) {
      bottom = math.min(bottom, free.bottom - margin);
    }
    if (bottom <= top || (top == bounds.top && bottom == bounds.bottom)) {
      return null;
    }
    return Rect.fromLTRB(bounds.left, top, bounds.right, bottom);
  }

  Widget _surface(BuildContext context, RawMenuOverlayInfo raw) {
    final direction = Directionality.of(context);
    final outer = rawOverlayBounds(
      overlaySize: raw.overlaySize,
      view: _overlayView(context),
      padding: RawPopoverPadding.of(context),
      margin: widget.placement.margin,
    );
    // Opened at a point (a context menu at the pointer): placed round the
    // point, in the anchor's coordinates.
    final position = raw.position;
    final anchor = position == null
        ? raw.anchorRect
        : Rect.fromLTWH(
            raw.anchorRect.left + position.dx,
            raw.anchorRect.top + position.dy,
            0,
            0,
          );
    final delegate = widget.positionDelegate;
    // Clear of the shell's navigation where a side there holds it; a caller
    // that places it keeps the whole bounds.
    final clear = delegate == null ? _clearOf(context, outer, anchor) : null;
    final bounds = rawResolveBounds(
      anchor,
      outer,
      clear,
      widget.placement,
      direction,
      extent: _extent,
    );
    final gap = widget.placement.gap;
    final side = rawResolveSide(
      anchor,
      bounds,
      widget.placement,
      direction,
      extent: _extent,
    );
    // Placed by the caller, anywhere in the bounds (over its anchor too): as
    // large as the bounds, not one side's room.
    final maxSize = delegate != null
        ? bounds.size
        : rawOverlayMaxSize(anchor, bounds, side, gap, direction);
    final info = RawPopoverInfo(
      side: side,
      anchorRect: raw.anchorRect,
      maxSize: maxSize,
      animation: _presence,
      close: () => _closeFor(RawOpenChangeReason.close),
      closeFor: _closeFor,
      position: position,
      surfaceRect: _placed,
    );
    Widget surface = Semantics(
      container: true,
      explicitChildNodes: true,
      label: widget.semanticLabel,
      role: widget.role,
      child: widget.overlayBuilder(context, info),
    );
    surface = _InSurface(
      owner: this,
      groupId: raw.tapRegionGroupId,
      child: surface,
    );
    surface = RawSurfaceFocus(
      focusSurface: _focusSurface,
      byPointer: _byPointer,
      onKey: _surfaceKeys,
      openedBy: _openedBy,
      child: surface,
    );
    if (widget.arrowKeyNavigation) {
      // The pointer moved: the rows follow it again, not the keys.
      surface = Listener(
        behavior: HitTestBehavior.translucent,
        onPointerHover: (_) => _byPointer.value = true,
        onPointerMove: (_) => _byPointer.value = true,
        onPointerDown: (_) => _byPointer.value = true,
        child: surface,
      );
    }
    surface = FocusScope(
      node: _scope,
      skipTraversal: widget.loopsFocus,
      canRequestFocus: widget.focusOnOpen || widget.arrowKeyNavigation,
      child: Focus(
        focusNode: _surfaceNode,
        includeSemantics: false,
        onKeyEvent: _onSurfaceKey,
        // Closing: nothing in it takes the focus again, as nothing in a route
        // going out does.
        child: ExcludeFocus(
          excluding: _closing,
          child: FocusTraversalGroup(child: surface),
        ),
      ),
    );
    // Above the scope, so a key from the scope itself bubbles through them.
    final shortcuts = <ShortcutActivator, Intent>{
      const SingleActivator(LogicalKeyboardKey.escape): const DismissIntent(),
      if (widget.arrowKeyNavigation) ...{
        const SingleActivator(LogicalKeyboardKey.arrowDown): const _StepIntent(
          forward: true,
        ),
        const SingleActivator(LogicalKeyboardKey.arrowUp): const _StepIntent(
          forward: false,
        ),
        const SingleActivator(LogicalKeyboardKey.home): const _FirstIntent(),
        const SingleActivator(LogicalKeyboardKey.end): const _LastIntent(),
      },
    };
    surface = Shortcuts(
      shortcuts: shortcuts,
      // The keys alone: no empty semantics node of its own round the
      // surface's.
      includeSemantics: false,
      child: Actions(
        actions: {
          DismissIntent: CallbackAction<DismissIntent>(
            onInvoke: (_) => _closeFor(RawOpenChangeReason.escape),
          ),
          _FirstIntent: CallbackAction<_FirstIntent>(
            onInvoke: (_) => _focusEdge(first: true, run: true),
          ),
          _LastIntent: CallbackAction<_LastIntent>(
            onInvoke: (_) => _focusEdge(first: false, run: true),
          ),
          _StepIntent: CallbackAction<_StepIntent>(
            onInvoke: (intent) => _step(forward: intent.forward),
          ),
        },
        child: surface,
      ),
    );
    // Closing, drawn through its spring: it takes no pointer, as a route
    // going out takes none (nor a screen reader's tap), and a tap on it is a
    // tap outside it.
    surface = IgnorePointer(ignoring: _closing, child: surface);
    final intent = _intent;
    if (intent != null) {
      surface = MouseRegion(
        hitTestBehavior: HitTestBehavior.deferToChild,
        onEnter: (_) => intent.enter(),
        onExit: (_) => intent.exit(),
        child: surface,
      );
    }
    surface = TapRegion(
      groupId: raw.tapRegionGroupId,
      consumeOutsideTaps: widget.consumeOutsideTaps,
      // Under a route a widget in it pushed, a press is the route's.
      onTapOutside: (_) {
        if (!_heldUnder) _closeFor(RawOpenChangeReason.outsidePress);
      },
      child: surface,
    );
    final layout = RawOverlayLayout(
      anchor: anchor,
      bounds: bounds,
      side: side,
      placement: widget.placement,
      textDirection: direction,
      maxSize: maxSize,
      placed: _placed,
      outer: outer,
      clear: clear,
      // The caller's place.
      placeAt: delegate == null
          ? null
          : (surfaceSize) => delegate(
              RawPopoverPositionContext(
                anchorRect: raw.anchorRect,
                surfaceSize: surfaceSize,
                overlaySize: raw.overlaySize,
                bounds: bounds,
                side: side,
                textDirection: direction,
                position: position,
              ),
            ),
    );
    final placed = ConstrainedBox(
      constraints: BoxConstraints.loose(raw.overlaySize),
      child: RawOverlayPlace(
        layout: layout,
        onExtent: _onExtent,
        // Its own layer: a surface over the page repaints on its own, and
        // the alignment checks read its pixels. A list from a field is as
        // wide as its widest item within the layout's least and most.
        child: layout.matchesAnchor
            ? RawListWidth(child: RepaintBoundary(child: surface))
            : RepaintBoundary(child: surface),
      ),
    );
    // The page behind it hidden from a screen reader: the surface is painted
    // after the page in the overlay, so blocking what was painted before it
    // hides the page and every surface opened before this one.
    return _PageBlock(
      blocking: _hidesPage,
      overlay: Overlay.maybeOf(
        context,
        rootOverlay: widget.useRootOverlay,
      )?.context.findRenderObject(),
      child: placed,
    );
  }

  @override
  Widget build(BuildContext context) {
    return RawMenuAnchor(
      controller: _controller,
      consumeOutsideTaps: widget.consumeOutsideTaps,
      useRootOverlay: widget.useRootOverlay,
      onOpenRequested: _onOpenRequested,
      onCloseRequested: _onCloseRequested,
      onOpen: _onOpen,
      onClose: _onClose,
      overlayBuilder: _surface,
      builder: (context, controller, _) {
        _inSurface =
            context.getInheritedWidgetOfExactType<_InSurface>() != null;
        _traversalParent = _traversalParentOf(context);
        void toggle() => _open
            ? _closeFor(RawOpenChangeReason.anchor)
            : _openFor(RawOpenChangeReason.anchor);
        Widget anchor = widget.anchorBuilder(
          context,
          RawOverlayAnchor(
            controller: controller,
            isOpen: _open,
            open: () => _openFor(RawOpenChangeReason.anchor),
            close: () => _closeFor(RawOpenChangeReason.anchor),
            toggle: toggle,
          ),
        );
        anchor = Listener(
          onPointerDown: (_) => _anchorPressed = true,
          onPointerUp: (_) => _anchorReleased(),
          onPointerCancel: (_) => _anchorReleased(),
          child: MouseRegion(
            onEnter: (_) => _anchorHovered = true,
            onExit: (_) => _anchorHovered = false,
            child: Focus(
              focusNode: _anchorArea,
              includeSemantics: false,
              child: anchor,
            ),
          ),
        );
        if (widget.arrowKeyNavigation) {
          anchor = Actions(
            actions: {DirectionalFocusIntent: _LeaveArrows()},
            child: anchor,
          );
        }
        final intent = _intent;
        if (intent != null) {
          anchor = MouseRegion(
            onEnter: (_) => intent.enter(),
            onExit: (_) => intent.exit(),
            child: Focus(
              canRequestFocus: false,
              skipTraversal: true,
              includeSemantics: false,
              onFocusChange: (focused) {
                // A keyboard's focus shows the card; a tap's or a click's
                // does not, as for :focus-visible, nor focus given back.
                final keyboard = RawFocusVisible.keyboardArrival;
                if (focused && keyboard) {
                  intent.enter();
                } else if (!focused) {
                  intent.closeNow();
                }
              },
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                excludeFromSemantics: true,
                onLongPress: intent.openNow,
                child: anchor,
              ),
            ),
          );
        }
        return anchor;
      },
    );
  }
}

// BlockSemantics whose block, put on or taken off, reaches the overlay round
// it. Flutter keeps, for each branch of the overlay, whether it blocks the
// branches before it, and while a branch is blocked itself (by a surface
// opened after it, still closing) a change inside it does not clear what was
// kept: a menu opened again as the next one closes would leave the page in
// reach. Each render object up to the overlay drops what it kept.
class _PageBlock extends SingleChildRenderObjectWidget {
  const _PageBlock({
    required this.blocking,
    required this.overlay,
    required super.child,
  });

  final bool blocking;
  final RenderObject? overlay;

  @override
  RenderBlockSemantics createRenderObject(BuildContext context) =>
      _RenderPageBlock(blocking: blocking)..overlay = overlay;

  @override
  void updateRenderObject(BuildContext context, _RenderPageBlock renderObject) {
    renderObject
      ..overlay = overlay
      ..blocking = blocking;
  }
}

class _RenderPageBlock extends RenderBlockSemantics {
  _RenderPageBlock({required super.blocking});

  RenderObject? overlay;

  @override
  set blocking(bool value) {
    if (value == blocking) return;
    super.blocking = value;
    for (var node = parent; node != null; node = node.parent) {
      node.markNeedsSemanticsUpdate();
      if (identical(node, overlay)) break;
    }
  }
}

// Marks a surface's subtree: a popover opened from inside it is a submenu,
// an overlay shown from it joins its tap region group (RawPopoverTapRegion),
// and a route pushed from it can keep it open (RawPopover.stayOpenWhile).
class _InSurface extends InheritedWidget {
  const _InSurface({
    required this.owner,
    required this.groupId,
    required super.child,
  });

  final _RawAnchoredOverlayState owner;

  // The tap region group of the surface's menus (RawMenuOverlayInfo's).
  final Object groupId;

  @override
  bool updateShouldNotify(_InSurface oldWidget) => groupId != oldWidget.groupId;
}
