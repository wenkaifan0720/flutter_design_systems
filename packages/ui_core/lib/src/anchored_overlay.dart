/// Popovers, menus and hover cards that open beside a widget.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart'
    show RenderAbstractViewport, RenderBlockSemantics;
import 'package:flutter/scheduler.dart';
import 'package:flutter/semantics.dart'
    show CustomSemanticsAction, SemanticsRole;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'internal/anchor_open.dart';
import 'internal/back.dart';
import 'internal/cancel_key.dart';
import 'internal/focus_held_for.dart';
import 'internal/focus_visible.dart';
import 'internal/held_key.dart';
import 'internal/kept_clear.dart';
import 'internal/menu_scope.dart';
import 'internal/open_surfaces.dart';
import 'internal/overlay_order.dart';
import 'internal/page_in_use.dart';
import 'internal/page_node.dart';
import 'internal/placement.dart';
import 'internal/flutter_portal.dart';
import 'internal/hit_by_content.dart';
import 'internal/quiet_focus.dart';
import 'internal/row_actions.dart';
import 'internal/screen_part.dart';
import 'internal/submenu_way.dart';
import 'internal/surface_focus.dart';
import 'internal/way_left.dart';
import 'internal/web_semantics.dart';
import 'localizations.dart';
import 'motion.dart';
import 'open_request.dart';
import 'reading_order.dart';
import 'type_to_find.dart';

/// The side of its anchor that a popover opens on. [start] and [end] follow the
/// text direction.
///
/// {@category Overlays & routes}
enum RawPopoverSide {
  /// Below the anchor.
  below,

  /// Above the anchor.
  above,

  /// Beside the anchor at its start: the left in left-to-right text.
  start,

  /// Beside the anchor at its end.
  end;

  /// The opposite side.
  RawPopoverSide get opposite => switch (this) {
    below => above,
    above => below,
    start => end,
    end => start,
  };

  /// Whether it is above or below the anchor.
  bool get isVertical => this == below || this == above;
}

/// How a popover lines up with its anchor.
///
/// {@category Overlays & routes}
enum RawPopoverAlign {
  /// At their start edges; at their top edges when the popover is beside the
  /// anchor.
  start,

  /// At their centres.
  center,

  /// At their end edges.
  end,
}

/// How much space a popover needs on its side before it opens on the other one
/// ([RawPopoverPlacement.fit]).
///
/// {@category Overlays & routes}
enum RawPopoverFit {
  /// For a list or a menu: it becomes as small as the space on its side and
  /// scrolls. It stays there while it has
  /// [RawPopoverPlacement.preferredExtent], or its own height when that is
  /// less.
  scroll,

  /// For a calendar or a grid: it isn't made smaller. It opens on the other
  /// side when only that one has space for it, and covers its anchor when
  /// neither has.
  ///
  /// Over an on-screen keyboard it doesn't cover an anchor above or below it.
  /// One that grows as it opens is measured at its full size, unless the part of
  /// it that grows stands inside a `Column`.
  whole,
}

/// What opens a popover.
///
/// {@category Overlays & routes}
enum RawPopoverTrigger {
  /// A press on the anchor, which must call [RawOverlayAnchor.toggle]: for a
  /// popover or a menu.
  press,

  /// For a hover card: a pointer resting on the anchor, keyboard focus, a long
  /// press, or a screen reader's action.
  hover,

  /// Only its controller.
  manual,
}

/// Where a popover opens relative to its anchor.
///
/// {@category Overlays & routes}
@immutable
class RawPopoverPlacement {
  /// Opens on [side], lined up by [align].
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

  /// The side it opens on when there is space.
  final RawPopoverSide side;

  /// How it lines up with the anchor.
  final RawPopoverAlign align;

  /// The space between the anchor and the popover.
  final double gap;

  /// The least space to the edges of the screen, inside the safe area.
  final double margin;

  /// Whether it may open on the opposite side when its own has too little
  /// space.
  final bool flip;

  /// The space it needs on its side; with less, it opens on the opposite side
  /// if that has more. Unused with [RawPopoverFit.whole], which needs its whole
  /// size.
  final double preferredExtent;

  /// Whether it gets smaller and scrolls, as a list, or needs its whole size,
  /// as a calendar.
  final RawPopoverFit fit;

  /// Whether it is as wide as its anchor, as the list of a select. It gets
  /// wider for a wider item, up to [maxWidth]. True by default; set it to false
  /// for a popover with a width of its own, such as a calendar.
  ///
  /// It has no effect beside the anchor. A lazy list, such as a `ListView`,
  /// always keeps the anchor's width.
  final bool matchAnchorWidth;

  /// How wide it may get for a wide item with [matchAnchorWidth]. An anchor
  /// that is wider keeps its own width.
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

/// What [RawPopover.anchorBuilder] gets to open and close the popover.
///
/// {@category Overlays & routes}
@immutable
class RawOverlayAnchor {
  /// The anchor of a popover with [controller].
  const RawOverlayAnchor({
    required this.controller,
    required this.isOpen,
    required this.open,
    required this.close,
    required this.toggle,
  });

  /// The popover's controller. Its own open and close don't ask
  /// [RawPopover.onOpenChangeRequested], while [open], [close] and [toggle] do.
  final MenuController controller;

  /// Whether the popover is open; false as soon as it begins to close.
  final bool isOpen;

  /// Opens it.
  final VoidCallback open;

  /// Closes it.
  final VoidCallback close;

  /// Opens or closes it. Call it when the anchor is pressed.
  final VoidCallback toggle;
}

/// What [RawPopover.overlayBuilder] gets to draw the popover.
///
/// {@category Overlays & routes}
@immutable
class RawPopoverInfo {
  /// A popover on [side] of [anchorRect]. Without a [surfaceRect] its place is
  /// unknown.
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

  /// The side it opened on, which can be the opposite of the one you asked for.
  final RawPopoverSide side;

  /// The anchor's rectangle in the overlay.
  final Rect anchorRect;

  /// The most space it has; a longer popover should scroll.
  final Size maxSize;

  /// Goes from 0 to 1 as it opens and back as it closes. A spring can go past
  /// 1, so limit it to 1 for an `Opacity`.
  final Animation<double> animation;

  /// Closes it and returns the focus. [RawPopover.onOpenChangeRequested] is
  /// asked, with [RawOpenChangeReason.close].
  final VoidCallback close;

  final ValueChanged<RawOpenChangeReason>? _closeWith;

  /// Closes it as [close] does, with a [reason] of your own, such as
  /// [RawOpenChangeReason.itemPress] for a menu item.
  void closeFor(RawOpenChangeReason reason) {
    final closeWith = _closeWith;
    closeWith == null ? close() : closeWith(reason);
  }

  /// The point it opened at, in the anchor's coordinates, as for a context
  /// menu; null when it opened from the anchor.
  final Offset? position;

  /// Where the popover stands in the overlay; null before its first layout.
  ///
  /// Use it to draw an arrow that points at the anchor: give it to a
  /// `CustomPainter` as its `repaint` and read it in `paint`. A widget that
  /// reads it while building is one frame late.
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

/// Returns the top-left corner of a [RawPopover] in the overlay.
///
/// {@category Overlays & routes}
typedef RawPopoverPositionDelegate = Offset Function(
  RawPopoverPositionContext context,
);

/// What a [RawPopoverPositionDelegate] gets to place a popover, in the
/// overlay's coordinates.
///
/// {@category Overlays & routes}
@immutable
class RawPopoverPositionContext {
  /// A popover of [surfaceSize] with its anchor at [anchorRect].
  const RawPopoverPositionContext({
    required this.anchorRect,
    required this.surfaceSize,
    required this.overlaySize,
    required this.bounds,
    required this.side,
    required this.textDirection,
    this.position,
  });

  /// The anchor's rectangle.
  final Rect anchorRect;

  /// The popover's size. It can be as large as [bounds].
  final Size surfaceSize;

  /// The overlay's size.
  final Size overlaySize;

  /// The space a popover keeps to: the overlay without the safe area, the
  /// on-screen keyboard, a [RawPopoverPadding] and
  /// [RawPopoverPlacement.margin]. You may place it outside.
  ///
  /// On a folding phone that is both halves. A popover without a delegate keeps
  /// to the half that the anchor is in.
  final Rect bounds;

  /// The side the popover would open on by itself.
  final RawPopoverSide side;

  /// The text direction.
  final TextDirection textDirection;

  /// The point it opened at, in the anchor's coordinates; null when it opened
  /// from the anchor.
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

/// Keeps popovers, menus and tooltips below it away from the edges of the
/// overlay by [padding], beside the safe area. Use it round pages that run
/// under a bar of your own, such as a side bar.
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
  /// Keeps popovers opened in [child] away from the edges by [padding].
  const RawPopoverPadding({
    super.key,
    required this.padding,
    required super.child,
  });

  /// The distance from each edge of the overlay.
  final EdgeInsetsGeometry padding;

  /// The nearest padding at [context]; [EdgeInsets.zero] without one.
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

/// Builds the anchor.
///
/// {@category Overlays & routes}
typedef RawOverlayAnchorBuilder = Widget Function(
  BuildContext context,
  RawOverlayAnchor anchor,
);

/// Builds the popover.
///
/// {@category Overlays & routes}
typedef RawPopoverOverlayBuilder = Widget Function(
  BuildContext context,
  RawPopoverInfo info,
);

/// Opens after a pointer has rested and closes after it has left.
class _HoverIntent extends ChangeNotifier {
  /// Waits [openDelay] and [closeDelay].
  _HoverIntent({
    this.openDelay = const Duration(milliseconds: 700),
    this.closeDelay = const Duration(milliseconds: 300),
  });

  /// How long a pointer rests before it opens.
  final Duration openDelay;

  /// How long it stays after the pointer has left.
  final Duration closeDelay;

  Timer? _timer;
  bool _open = false;
  bool _inside = false;

  /// Whether it should be open.
  bool get isOpen => _open;

  /// Whether something opened from inside it is open; it stays open then.
  bool get isKept => _isKept;
  bool _isKept = false;
  set isKept(bool value) {
    if (value == _isKept) return;
    _isKept = value;
    if (value) {
      if (_open) _timer?.cancel();
    } else if (!_inside) {
      exit();
    }
  }

  /// The pointer or the focus came to the anchor or the popover.
  void enter() {
    _inside = true;
    _timer?.cancel();
    if (_open) return;
    _timer = Timer(openDelay, () => _set(true));
  }

  /// The pointer left the anchor or the popover.
  void exit() {
    _inside = false;
    _timer?.cancel();
    if (!_open || _isKept) return;
    _timer = Timer(closeDelay, () => _set(false));
  }

  /// Opens without waiting.
  void openNow() {
    _timer?.cancel();
    _set(true);
  }

  /// Closes without waiting.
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

/// Shows a popover, a menu or a hover card beside the widget that
/// [anchorBuilder] builds.
///
/// For a menu, set [arrowKeyNavigation]; for a hover card,
/// [RawPopoverTrigger.hover]. Escape, a tap outside and Android's back button
/// close it, and the focus returns. It stays clear of the on-screen keyboard,
/// and on a folding phone in the half that its anchor is in.
/// `controller.open(position: offset)` opens it at a point of the anchor.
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
  /// A popover beside the widget that [anchorBuilder] builds.
  const RawPopover({
    super.key,
    required this.anchorBuilder,
    required this.overlayBuilder,
    this.controller,
    this.trigger = RawPopoverTrigger.press,
    this.placement = const RawPopoverPlacement(),
    this.focusOnOpen = true,
    this.arrowKeyNavigation = false,
    this.typeToFind = true,
    this.tabCloses,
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
    this.closeMotion,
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

  /// Builds the anchor. With [RawPopoverTrigger.press], call
  /// [RawOverlayAnchor.toggle] when it is pressed.
  ///
  /// A `RawButton` with that as its `onPressed` says for a screen reader whether
  /// the popover is open. Where the press does more, tell it with its `expanded`
  /// or a `RawOpener`.
  final RawOverlayAnchorBuilder anchorBuilder;

  /// Builds the popover.
  final RawPopoverOverlayBuilder overlayBuilder;

  /// Opens and closes it from outside, also at a point (`open(position:)`).
  /// Null creates one.
  final MenuController? controller;

  /// What opens it.
  final RawPopoverTrigger trigger;

  /// Where it opens.
  final RawPopoverPlacement placement;

  /// Whether the focus moves into it when it opens. Set it to false for a hover
  /// card.
  ///
  /// The focus goes to a widget with `autofocus: true`, or to the first that
  /// can have it. A menu opened with a pointer highlights no item until an
  /// arrow key is pressed.
  final bool focusOnOpen;

  /// Whether the arrow keys, Home and End move between its items, as in a menu.
  final bool arrowKeyNavigation;

  /// Whether a typed letter goes to the next item that starts with it, as
  /// [RawTypeToFind] does. Only with [arrowKeyNavigation].
  final bool typeToFind;

  /// Whether Tab closes it and goes on from the button that opened it, and
  /// Shift+Tab goes back to that button. The menus it was opened from close
  /// too.
  ///
  /// Null does so for a menu ([arrowKeyNavigation] or [SemanticsRole.menu]).
  /// When false, Tab moves through it as [loopsFocus] says.
  final bool? tabCloses;

  /// The popover's name for a screen reader. Null uses its title, which is its
  /// first `Semantics` with `header`, if it takes the focus and is no menu.
  final String? semanticLabel;

  /// The popover's role for a screen reader, such as [SemanticsRole.menu] or
  /// [SemanticsRole.dialog]; null for none. Items with [SemanticsRole.menuItem]
  /// need a menu round them.
  ///
  /// In a browser a menu, which is one that Tab closes ([tabCloses]), has that
  /// role when this is null, and the buttons in it are its items.
  final SemanticsRole? role;

  /// Whether a screen reader can't reach the page while it is open.
  ///
  /// Null does so for a menu and for a popover that takes the focus
  /// ([focusOnOpen]), but not for a hover card or one opened from inside
  /// another.
  ///
  /// On macOS and Windows the page comes back into reach once the popover has
  /// gone, not as it starts to close, and a change while it is open counts the
  /// next time it opens.
  final bool? blockSemantics;

  /// Whether Android's back button closes it before it leaves the page. Set it
  /// to false when the page stays in use beside it.
  final bool holdsBack;

  /// Whether Tab stays inside it and goes round. Set it to false when the page
  /// stays in use beside it.
  final bool loopsFocus;

  /// Called with true when it opens and false when it closes.
  final ValueChanged<bool>? onOpenChanged;

  /// Asked before the user opens or closes it; return false to refuse. Null
  /// allows everything.
  ///
  /// It isn't asked when the [controller] opens or closes it, or when it closes
  /// by itself, as when another page covers it, the page scrolls or the window
  /// changes size.
  final RawOpenChangeRequestCallback? onOpenChangeRequested;

  /// How long the pointer rests before a hover card opens.
  final Duration hoverOpenDelay;

  /// How long a hover card stays after the pointer has left.
  final Duration hoverCloseDelay;

  /// Whether a tap outside only closes it and doesn't reach the page.
  final bool consumeOutsideTaps;

  /// Whether it opens in the root overlay and not in the nearest one.
  final bool useRootOverlay;

  /// How it opens and closes. Null is `RawMotion.spring(dampingRatio: 1,
  /// stiffness: 1400)`, or the old [dampingRatio] and [stiffness].
  ///
  /// A timed motion runs as a spring of the same duration, unless it is
  /// [RawTimedMotion.exact].
  final RawMotion? motion;

  /// How it closes; null uses [motion]. With this set, a tap reaches the page
  /// while it closes, even with [consumeOutsideTaps].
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

  RawMotion get _token =>
      motion ??
      RawMotion.spring(dampingRatio: dampingRatio, stiffness: stiffness);

  /// Places the popover yourself: returns its top-left corner in the overlay.
  /// Null places it by [placement].
  ///
  /// It can then be as large as [RawPopoverPositionContext.bounds] and may
  /// cover its anchor. A menu 12 below its anchor, with their ends in line:
  /// `(c) => Offset(c.textDirection == TextDirection.ltr ? c.anchorRect.right -
  /// c.surfaceSize.width : c.anchorRect.left, c.anchorRect.bottom + 12)`.
  final RawPopoverPositionDelegate? positionDelegate;

  /// Keeps the popovers round [context] open until [future] completes, for a
  /// page or a dialog that you open from inside one: `await
  /// RawPopover.stayOpenWhile(context, Navigator.of(context).push(route))`.
  ///
  /// Without it, the new page closes them. For an [OverlayPortal] use a
  /// [RawPopoverTapRegion]. Returns [future].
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
          'typeToFind',
          value: typeToFind,
          ifFalse: 'typeToFind: false',
          defaultValue: true,
        ),
      )
      ..add(
        FlagProperty(
          'tabCloses',
          value: tabCloses,
          ifTrue: 'tabCloses: true',
          ifFalse: 'tabCloses: false',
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
      ..add(
        DiagnosticsProperty<RawMotion>(
          'closeMotion',
          closeMotion,
          defaultValue: null,
        ),
      )
      ..add(DoubleProperty('dampingRatio', dampingRatio, defaultValue: 1))
      ..add(DoubleProperty('stiffness', stiffness, defaultValue: 1400));
  }
}

/// Makes a press on [child] count as a press inside the popover round it, so
/// that the popover stays open.
///
/// Put it round a list or a menu that a widget in a popover shows in an
/// [OverlayPortal]. ui_core's own widgets already have it. For a page or a
/// dialog use [RawPopover.stayOpenWhile]. Outside a popover it does nothing.
class RawPopoverTapRegion extends StatelessWidget {
  /// Makes [child] count as inside the popover round it.
  const RawPopoverTapRegion({super.key, required this.child});

  /// The content.
  final Widget child;

  /// The group for a [TapRegion] of your own round an overlay that isn't built
  /// below the popover, such as an [OverlayEntry]'s; null outside a popover.
  static Object? groupIdOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_InSurface>()?.groupId;

  @override
  Widget build(BuildContext context) {
    final surface = context.dependOnInheritedWidgetOfExactType<_InSurface>();
    if (surface == null) return child;
    return TapRegion(
      groupId: surface.groupId,
      child: HitByContent(child: child),
    );
  }
}

class _RawAnchoredOverlayState extends State<RawPopover>
    with SingleTickerProviderStateMixin
    implements SurfaceOverPage {
  MenuController? _own;
  late final AnimationController _presence = AnimationController.unbounded(
    vsync: this,
  )..addListener(_letGo);
  // Its closing, and what takes it out of the overlay.
  RawWayLeft? _left;
  VoidCallback? _hide;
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
  // What is in the surface keeps its places here, as in a route of its own.
  final PageStorageBucket _storage = PageStorageBucket();
  // The surface's extent along its side's axis as last laid out, measured
  // in the larger room round its anchor: what its side must hold.
  double? _extent;
  // Whether the next frame lays the surface out anew, on its other side or with
  // more room.
  bool _isPlacedAnew = false;

  // Told the surface's extent as it is laid out. On the wrong side for it,
  // the surface waits unpainted for the next frame, built with it; with too
  // little room it is built again too.
  void _onExtent(double extent, bool isWrong) {
    _extent = extent;
    _isPlacedAnew = isWrong;
    if (!isWrong) return;
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        if (mounted) setState(() {});
      }, debugLabel: 'RawPopover.side')
      ..ensureVisualUpdate();
  }

  // Whether the pointer moved last in the surface, else the keys.
  final ValueNotifier<bool> _byPointer = ValueNotifier(false);
  final RawSubmenuWay _submenuWay = RawSubmenuWay();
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
  // Where, while it is.
  Offset? _pressedAt;

  // Whether the anchor stands in another surface (a submenu's row).
  bool _inSurface = false;
  // While it is open: the surface its anchor stands in, and the ones open from
  // inside this one.
  _RawAnchoredOverlayState? _outer;
  final Set<_RawAnchoredOverlayState> _inner = {};

  void _joinOuter() {
    final outer = context.getInheritedWidgetOfExactType<_InSurface>()?.owner;
    if (identical(outer, _outer)) return;
    _leaveOuter();
    _outer = outer;
    outer?._inner.add(this);
    outer?._intent?.isKept = true;
  }

  void _leaveOuter() {
    final outer = _outer;
    _outer = null;
    outer?._inner.remove(this);
    if (outer != null && outer._inner.isEmpty) outer._intent?.isKept = false;
  }

  // A press in the surface is one beside what opened from inside it, as on a
  // page: but on that one's own anchor, which answers itself. A menu's rows
  // keep their submenus as the pointer moves over them.
  void _pressIn(PointerDownEvent event) {
    for (final inner in _inner.toList()) {
      if (!inner._isOnAnchor(event.position)) {
        inner._closeFor(RawOpenChangeReason.outsidePress);
      }
    }
  }

  bool _isOnAnchor(Offset position) {
    final box = context.findRenderObject();
    return box is RenderBox &&
        box.hasSize &&
        (Offset.zero & box.size).contains(box.globalToLocal(position));
  }

  // The open ones, the last opened last: Escape closes the last, also with the
  // focus outside it.
  static final List<_RawAnchoredOverlayState> _opened = [];

  // Escape with the focus outside one that a pointer opened, or a hover card:
  // nothing there has the focus to hear it with. It comes before the page's
  // own, as a tooltip's does: a field on the page keeps every Escape.
  static KeyEventResult _earlyKey(KeyEvent event) => _escaped(
    event,
    (top) =>
        top.widget.trigger == RawPopoverTrigger.hover ||
        top._openedBy == RawOpenedBy.pointer,
  );

  // One the app opened comes after the page's own.
  static KeyEventResult _lateKey(KeyEvent event) =>
      _escaped(event, (_) => true);

  static KeyEventResult _escaped(
    KeyEvent event,
    bool Function(_RawAnchoredOverlayState top) isHeard,
  ) {
    final keys = HardwareKeyboard.instance;
    if (event is! KeyDownEvent ||
        event.logicalKey != LogicalKeyboardKey.escape ||
        keys.isShiftPressed ||
        keys.isControlPressed ||
        keys.isAltPressed ||
        keys.isMetaPressed ||
        _opened.isEmpty) {
      return KeyEventResult.ignored;
    }
    final top = _opened.last;
    if (!isHeard(top) ||
        top._scope.hasFocus ||
        top._anchorArea.hasFocus ||
        !top._routeCurrent ||
        top._focusLeftRoute ||
        top._hidden ||
        top._heldUnder) {
      return KeyEventResult.ignored;
    }
    top._closeFor(RawOpenChangeReason.escape);
    return top._open ? KeyEventResult.ignored : KeyEventResult.handled;
  }

  void _hearEscape(bool on) {
    _opened.remove(this);
    if (on) _opened.add(this);
    FocusManager.instance
      ..removeEarlyKeyEventHandler(_earlyKey)
      ..removeLateKeyEventHandler(_lateKey);
    if (_opened.isEmpty) return;
    FocusManager.instance
      ..addEarlyKeyEventHandler(_earlyKey)
      ..addLateKeyEventHandler(_lateKey);
  }

  // Enter held since it opened the surface presses nothing in it.
  final RawHeldKey _held = RawHeldKey();

  // What a widget in the surface waits on that it stays open while
  // (RawPopover.stayOpenWhile): a route over it.
  final Set<Object> _holds = {};
  // Closing by its own close (its surface's, a press outside it, a key),
  // not by one asked of it from outside.
  bool _closingItself = false;
  // Closing by Escape.
  bool _escaping = false;

  // Whether a widget in the surface waits on a route over it.
  bool get _heldUnder => _holds.isNotEmpty;

  void _holdUntil(Future<Object?> future) {
    final hold = Object();
    _holds.add(hold);
    future.whenComplete(() {
      if (!_holds.remove(hold) || !mounted || _heldUnder) return;
      // Done, with another route over the anchor's: closed, as under any.
      if (!_routeCurrent || _focusLeftRoute || _hidden) _closeCovered();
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
      _keeps ??
      widget.blockSemantics ??
      (widget.trigger != RawPopoverTrigger.hover &&
          (widget.arrowKeyNavigation || widget.focusOnOpen) &&
          !_inSurface);

  // On a Mac and on Windows, whether it hides the page from the moment it
  // opens until it has gone; null while it is closed, and elsewhere. The
  // surface hangs from the stand-in or from the anchor's node, and Flutter
  // doesn't send it again when it goes from one to the other. The engine there
  // takes no such update, and the page was gone for a screen reader from then
  // on, which only heard what opened next (common/accessibility_bridge.cc,
  // "will not be in the tree and is not the new root").
  bool? _keeps;

  // Opening again while it closes: Flutter closes it first, in the same frame,
  // and its surface stays.
  bool _opensAgain = false;

  static bool get _losesWhatMoves =>
      !kIsWeb &&
      switch (defaultTargetPlatform) {
        TargetPlatform.macOS || TargetPlatform.windows => true,
        _ => false,
      };

  // Whether a screen reader has the surface: until it closes, or has gone.
  bool get _isHeard => _open && !_closing || _keeps != null;

  // Whether it is a page of its own to a screen reader, which hears its name as
  // it opens, and no menu or list, of which it hears the item that is marked.
  bool get _isPage =>
      _blocks &&
      !_isMenu &&
      (widget.role == null || widget.role == SemanticsRole.dialog);

  // Whether the surface hides the page now: while the stand-in holds the
  // surface's place, so no frame drops both, or has both.
  bool get _hidesPage =>
      _isHeard && (_traversalParent == null ? _blocks : _standIn != null);

  // Puts the stand-in in while the page is to be hidden, and takes it out.
  void _syncStandIn() {
    final want = mounted && _blocks && _isHeard && _traversalParent != null;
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

  // Whether the anchor has a semantics node of its own, for that identifier. A
  // node keeps one alone, the outermost: with a tooltip or another popover
  // round this one, a screen reader never came to its surface. Where the
  // surface hides the page, the stand-in keeps it.
  bool _apart = false;

  // Whether something round this one hangs its surface from the same node.
  bool _sharesNode() {
    var shares = false;
    context.visitAncestorElements((element) {
      final widget = element.widget;
      if (widget is Semantics) {
        shares = widget.properties.traversalParentIdentifier != null;
        return !shares && !widget.container;
      }
      return widget is! Overlay;
    });
    return shares;
  }

  void _anchorReleased() {
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        _anchorPressed = false;
        _pressedAt = null;
      })
      ..ensureVisualUpdate();
  }

  // Where focus goes when the surface closes: to the anchor, when the anchor
  // opened it (pressed, clicked, or from the keys while focused), even after
  // a tap, as a menu button's menu gives it back; else where it was.
  FocusNode? _returnFor(FocusNode current) {
    final focused = _anchorArea.hasFocus;
    // Of several controls (a split button's halves), the one pressed; a field
    // among them keeps the caret.
    if (focused &&
        (!_anchorPressed ||
            current.context?.findAncestorStateOfType<EditableTextState>() !=
                null)) {
      return current;
    }
    // A region's (a context menu's): where it was, as a right click there
    // moves no focus.
    if (widget.key is RawRegionAnchorKey) return current;
    if (_anchorPressed || _openedBy == RawOpenedBy.pointer) {
      final at = _pressedAt;
      FocusNode? first;
      for (final node in _anchorArea.descendants) {
        if (!node.canRequestFocus || node.skipTraversal) continue;
        if (at != null && node.rect.contains(at)) return node;
        first ??= node;
      }
      if (first != null && !focused) return first;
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
    SurfaceOverPage.all.add(this);
    _syncIntent();
    _syncScope();
  }

  @override
  bool get holdsPage => !_closing && _hidesPage;

  @override
  bool shows(BuildContext context) {
    var surface = context.getElementForInheritedWidgetOfExactType<_InSurface>();
    while (surface != null) {
      if (identical((surface.widget as _InSurface).owner, this)) return true;
      // The one that this one was opened from.
      InheritedElement? outer;
      surface.visitAncestorElements((above) {
        outer = above.getElementForInheritedWidgetOfExactType<_InSurface>();
        return false;
      });
      surface = outer;
    }
    return false;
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
  // The anchor is kept but not shown (a tab behind another, a Visibility that
  // maintains its state): nothing moves there, so the surface can't play its
  // way out and goes at once.
  bool _hidden = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _route = ModalRoute.of(context);
    if (_back.isHeld) _holdBack(true);
    final current = ModalRoute.isCurrentOf(context) ?? true;
    final pushedOver = _routeCurrent && !current;
    _routeCurrent = current;
    final hidden = !TickerMode.valuesOf(context).enabled;
    final tookAway = hidden && !_hidden;
    _hidden = hidden;
    if (pushedOver || tookAway) _closeCovered();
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
  // one, or over the tab shown now, and keeps the focus. Closed once this
  // frame is built.
  void _closeCovered() {
    if (!_controller.isOpen) return;
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        if (!mounted || !_controller.isOpen || _heldUnder) return;
        if (_routeCurrent && !_focusLeftRoute && !_hidden) return;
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
    SurfaceOverPage.all.remove(this);
    _standIn
      ?..remove()
      ..dispose();
    _standIn = null;
    _tellAround(false);
    _hearing.release();
    _leaveOuter();
    _hearEscape(false);
    _watchFocus(false);
    _holdBack(false);
    _intent?.removeListener(_hoverChanged);
    _intent?.dispose();
    _presence.dispose();
    _scope.dispose();
    _surfaceNode.dispose();
    _placed.dispose();
    _byPointer.dispose();
    _submenuWay.dispose();
    _surfaceKeys.dispose();
    _anchorArea.dispose();
    super.dispose();
  }

  bool get _consumesTaps =>
      widget.consumeOutsideTaps && !(_closing && widget.closeMotion != null);

  // The surface's presence to [target] on [token], from where it is.
  // Back to 0, its status says so, as a route's animation does.
  TickerFuture _run(double target, RawMotion token) {
    final policy = RawMotionPolicy.of(context);
    final simulation = policy.simulationOf(
      token,
      from: _presence.value,
      to: target,
      velocity: _presence.velocity,
      // Under reduced motion as short as a fade, whatever the look's own.
      effects: policy.reduceMotion,
    );
    _left = target == 0
        ? RawWayLeft(simulation, presence: _presence.value)
        : null;
    return target == 0
        ? _presence.animateBackWith(simulation)
        : _presence.animateWith(simulation);
  }

  // Closing: once nothing more can be seen of its going, it is gone. It doesn't
  // stand there until its spring has ended.
  void _letGo() {
    final elapsed = _presence.lastElapsedDuration;
    if (elapsed == null ||
        !(_left?.isOver(
              _scope.context?.findRenderObject(),
              presence: _presence.value,
              elapsed: elapsed,
            ) ??
            false)) {
      return;
    }
    _left = null;
    _presence.stop();
    _hide?.call();
  }

  void _onOpenRequested(Offset? position, VoidCallback showOverlay) {
    _closing = false;
    _openedBy = rawOpenedBy(pressed: _anchorPressed, hovered: _anchorHovered);
    _byPointer.value = _openedBy == RawOpenedBy.pointer;
    _placed.value = null;
    final current = FocusManager.instance.primaryFocus;
    if (current != null && !_scope.hasFocus && !_scope.hasPrimaryFocus) {
      _returnTo = _returnFor(current);
    }
    _held.reset();
    _holdBack(true);
    if (!_blocks && !_apart && _sharesNode()) setState(() => _apart = true);
    _opensAgain = _controller.isOpen;
    showOverlay();
    _opensAgain = false;
    _run(1, widget._token);
  }

  // What round it waits for it to close, such as the controls of a player.
  OpenSurfaces? _around;

  void _tellAround(bool isOpen) {
    if (isOpen) _around = OpenSurfaces.maybeOf(context);
    _around?.onChanged(this, isOpen: isOpen);
    if (!isOpen) _around = null;
  }

  void _onOpen() {
    if (!_open) {
      _open = true;
      _tellAround(true);
      widget.onOpenChanged?.call(true);
    }
    if (_losesWhatMoves) _keeps ??= _blocks;
    _joinOuter();
    _hearEscape(true);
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
        // The app opens a menu in answer to a press, too: of the second mouse
        // button, or with a controller from the press of a control elsewhere.
        if (widget.arrowKeyNavigation &&
            (_openedBy == RawOpenedBy.pointer ||
                _openedBy == RawOpenedBy.other &&
                    RawFocusVisible.pressedLast)) {
          _focusSurface();
        } else {
          RawQuietFocus.open(_scope, () => _focusEdge(first: true));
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
    if (!_controller.isOpen || (_closing && !_hidden)) return;
    // Under a route a widget in it pushed, only its own close closes it: a
    // press in that route reaches the menus round it as a press outside
    // theirs, and they ask theirs to close.
    if (_heldUnder && !_closingItself) return;
    setState(() => _closing = true);
    if (_open) {
      setState(() => _open = false);
      _tellAround(false);
      widget.onOpenChanged?.call(false);
    }
    _leaveOuter();
    _hearEscape(false);
    // A back while it closes is the page's, and so is a screen reader.
    _holdBack(false);
    _syncStandIn();
    _restoreFocus();
    _intent?.closeNow();
    if (_hidden || (!_presence.isAnimating && _presence.value <= 0)) {
      hideOverlay();
      return;
    }
    _hide = hideOverlay;
    _run(0, widget.closeMotion ?? widget._token).whenComplete(() {
      if (mounted && _presence.value <= 0.001) hideOverlay();
    });
  }

  void _onClose() {
    _closing = false;
    if (!_opensAgain) _keeps = null;
    _left = null;
    _holds.clear();
    _leaveOuter();
    _hearEscape(false);
    _watchFocus(false);
    _holdBack(false);
    _presence.value = 0;
    if (_open) {
      _open = false;
      _tellAround(false);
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
    // Escape gives the anchor the focus that a pointer's press left where it
    // was.
    if (!inside && !(_escaping && _openedBy == RawOpenedBy.pointer)) return;
    // Nothing on the page had it: the page's scope, with nothing chosen in it,
    // so a field the closing brings takes it by its autofocus.
    if (identical(target, _scope.enclosingScope)) {
      _scope.unfocus();
      return;
    }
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
    if (_isPlacedAnew) {
      // The room it has now is not the room it stays in.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !_controller.isOpen || !node.hasFocus) return;
        _isPlacedAnew = false;
        _keepInView(node);
      }, debugLabel: 'RawPopover.keepInView');
      return;
    }
    final context = node.context;
    position ??= context == null ? null : _innerScroll(context);
    final row = context?.findRenderObject();
    if (position == null || row == null || !row.attached) return;
    final part = FocusHeldFor.of(node);
    if (part != null) {
      _showPart(context!, part);
      return;
    }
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

  // Shows [part] of what stands at [context], a calendar's day, in each list
  // that scrolls it inside the surface. A list it shows in stays as it opened;
  // else half as much again shows after it, that there is more.
  void _showPart(BuildContext context, RenderObject part) {
    final scope = _scope.context;
    final outer = scope == null ? null : Scrollable.maybeOf(scope);
    final tall = part is RenderBox && part.hasSize ? part.size : Size.zero;
    var from = context;
    while (true) {
      final scrollable = Scrollable.maybeOf(from);
      if (scrollable == null || identical(scrollable, outer)) return;
      final position = scrollable.position;
      final viewport = RenderAbstractViewport.maybeOf(from.findRenderObject());
      if (viewport == null || !position.hasContentDimensions) return;
      double toReveal(double alignment) => viewport
          .getOffsetToReveal(part, alignment, axis: position.axis)
          .offset;
      final least = toReveal(1), most = toReveal(0);
      final more = position.axis == Axis.vertical ? tall.height : tall.width;
      if (position.pixels < least) {
        position.jumpTo(
          math.min(math.min(least + more / 2, most), position.maxScrollExtent),
        );
      } else if (position.pixels > most) {
        position.jumpTo(math.max(most, position.minScrollExtent));
      }
      from = scrollable.context;
    }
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

  // A person's close: asked while it is open and not closing. [byKey] gives the
  // anchor the focus as Escape does.
  void _closeFor(RawOpenChangeReason reason, {bool byKey = false}) {
    final open = _controller.isOpen && !_closing;
    if (open && !_allows(false, reason)) return;
    _closingItself = true;
    _escaping = byKey || reason == RawOpenChangeReason.escape;
    try {
      _controller.close();
    } finally {
      _closingItself = _escaping = false;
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
    if (_held.isFromBefore(event)) return KeyEventResult.handled;
    if (_closesAtTab && _isTab(event) && _isFocusMine) return _tabOut();
    if (!_surfaceNode.hasPrimaryFocus) return KeyEventResult.ignored;
    if (event is KeyDownEvent && event.logicalKey == LogicalKeyboardKey.tab) {
      _focusEdge(first: !HardwareKeyboard.instance.isShiftPressed);
      return KeyEventResult.handled;
    }
    return _surfaceKeys.value?.call(node, event) ?? KeyEventResult.ignored;
  }

  bool get _closesAtTab =>
      widget.tabCloses ??
      (widget.arrowKeyNavigation || widget.role == SemanticsRole.menu);

  // Whether it is a menu: what Tab closes, unless it has another role. A form
  // may take the arrows too, but Tab goes through it.
  bool get _isMenu =>
      _closesAtTab &&
      (widget.role == null || widget.role == SemanticsRole.menu);

  static bool _isTab(KeyEvent event) {
    final keys = HardwareKeyboard.instance;
    return event is! KeyUpEvent &&
        event.logicalKey == LogicalKeyboardKey.tab &&
        !keys.isControlPressed &&
        !keys.isAltPressed &&
        !keys.isMetaPressed;
  }

  // Whether the focus is in this surface itself, not in one opened from it.
  bool get _isFocusMine {
    final primary = FocusManager.instance.primaryFocus;
    return primary != null && identical(primary.nearestScope, _scope);
  }

  // Tab closes the menu, and those it was opened from, the innermost first. The
  // focus goes back to the button, and from there on.
  KeyEventResult _tabOut() {
    _RawAnchoredOverlayState? menu = this;
    while (menu != null && menu._closesAtTab) {
      final outer = menu._outer;
      menu._closeFor(RawOpenChangeReason.outsidePress, byKey: true);
      // The app can refuse.
      if (menu._open) return KeyEventResult.handled;
      FocusManager.instance.applyFocusChangesIfNeeded();
      menu = outer;
    }
    if (HardwareKeyboard.instance.isShiftPressed) return KeyEventResult.handled;
    final on = FocusManager.instance.primaryFocus?.nextFocus() ?? false;
    // Past the last control Tab leaves the app for the browser.
    return on ? KeyEventResult.handled : KeyEventResult.skipRemainingHandlers;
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
    final view = _overlayView(context);
    final delegate = widget.positionDelegate;
    final outer = rawOverlayBounds(
      overlaySize: raw.overlaySize,
      view: view,
      padding: RawPopoverPadding.of(context),
      margin: widget.placement.margin,
      // A caller that places it keeps the whole bounds: it may cover the page
      // beside what it shows.
      half: delegate != null
          ? null
          : screenHalfOf(
              anchor,
              overlay: Overlay.maybeOf(
                context,
                rootOverlay: widget.useRootOverlay,
              )?.context.findRenderObject(),
              view: view,
              textDirection: direction,
            ),
    );
    // Clear of the shell's navigation where a side there holds it; here too a
    // caller that places it keeps them all.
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
    // A field that is typed in stays in view over the on-screen keyboard.
    final mayCover =
        delegate == null &&
        (!side.isVertical || (view?.viewInsets.bottom ?? 0) == 0);
    final covers =
        mayCover &&
        rawCoversAnchor(
          anchor,
          bounds,
          widget.placement,
          direction,
          extent: _extent,
        );
    // Placed by the caller, anywhere in the bounds (over its anchor too), or
    // held by neither side: as large as the bounds, not one side's room.
    final maxSize = delegate != null || covers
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
    // Not the page's storage, which the surface sees from its anchor: in a list
    // that remembers its place, a list in here would open at that place.
    final content = PageStorage(
      bucket: _storage,
      // Nor is a list in it the page's: the keys, and iOS's tap on the status
      // bar, would not know which one to scroll.
      child: PrimaryScrollController.none(
        child: HitByContent(child: widget.overlayBuilder(context, info)),
      ),
    );
    Widget surface = _isMenu && RawWebSemantics.inBrowser
        ? MenuNode(label: widget.semanticLabel, child: content)
        : _isPage
        ? PageNode(
            label: widget.semanticLabel,
            role: widget.role ?? SemanticsRole.none,
            child: MenuScope.none(child: content),
          )
        : Semantics(
            container: true,
            explicitChildNodes: true,
            label: widget.semanticLabel,
            role: widget.role,
            // Opened from an item of a menu, it is no part of that menu.
            child: MenuScope.none(child: content),
          );
    surface = _InSurface(
      owner: this,
      groupId: raw.tapRegionGroupId,
      child: surface,
    );
    if (!widget.arrowKeyNavigation) {
      surface = Listener(onPointerDown: _pressIn, child: surface);
    } else {
      // The pointer moved: the rows follow it again, not the keys.
      surface = Listener(
        behavior: HitTestBehavior.translucent,
        onPointerHover: (_) => _byPointer.value = true,
        onPointerMove: (_) => _byPointer.value = true,
        onPointerDown: (_) => _byPointer.value = true,
        child: surface,
      );
    }
    final order = RawReadingOrderTraversalPolicy(
      requestFocusCallback: FocusTraversalGroup.maybeOf(context)
          ?.requestFocusCallback,
    );
    // The scope in a group of its own too: Tab moves through the surface in
    // the surface's order, not in that of what holds its anchor (a toolbar,
    // which is one stop).
    surface = FocusTraversalGroup(
      policy: order,
      child: FocusScope(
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
            child: FocusTraversalGroup(policy: order, child: surface),
          ),
        ),
      ),
    );
    // Round the scope, so the surface is found from the scope itself too.
    surface = RawSurfaceFocus(
      focusSurface: _focusSurface,
      byPointer: _byPointer,
      onKey: _surfaceKeys,
      openedBy: _openedBy,
      submenuWay: _submenuWay,
      child: surface,
    );
    // Above the scope, so a key from the scope itself bubbles through them.
    final shortcuts = <ShortcutActivator, Intent>{
      const SingleActivator(LogicalKeyboardKey.escape): const DismissIntent(),
      ...commandPeriod,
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
    surface = RawTypeToFind(
      enabled: widget.arrowKeyNavigation && widget.typeToFind && !_closing,
      inMenu: true,
      child: surface,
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
      consumeOutsideTaps: _consumesTaps,
      // Under a route a widget in it pushed, a press is the route's.
      onTapOutside: (event) {
        _back.pressedBeside(event);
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
      mayCover: mayCover,
      covers: covers,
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
    return OverlayOrder(
      child: _PageBlock(
        blocking: _hidesPage,
        overlay: Overlay.maybeOf(
          context,
          rootOverlay: widget.useRootOverlay,
        )?.context.findRenderObject(),
        child: placed,
      ),
    );
  }

  // The same in every build: a button with one of them as its press opens this
  // popover, and says whether it is open.
  void _toggleByAnchor() => _open
      ? _closeFor(RawOpenChangeReason.anchor)
      : _openFor(RawOpenChangeReason.anchor);

  void _openByAnchor() => _openFor(RawOpenChangeReason.anchor);

  // Escape on the anchor closes the open surface, whatever takes it further
  // out; the arrows are never the surface's there.
  static Map<ShortcutActivator, Intent> get _anchorKeys => {
    const SingleActivator(LogicalKeyboardKey.escape): const DismissIntent(),
    ...commandPeriod,
  };

  @override
  Widget build(BuildContext context) {
    // Flutter's menu anchor turns the arrows into focus moves for everything
    // in it, its menu open or not: the caret of a field there stood still, and
    // a list round it heard no arrow. What is in the anchor passes its keys on
    // to what is round the anchor instead.
    final around = Focus.maybeOf(context, scopeOk: true);
    return Semantics(
      container: _apart,
      child: FlutterPortal(
        child: RawMenuAnchor(
          // No consumeOutsideTaps, which the surface's region does while there
          // is one: in a menu bar, the anchors of the other menus would go on
          // taking the taps on the page after the open one has closed.
          controller: _controller,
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
            Widget anchor = widget.anchorBuilder(
              context,
              RawOverlayAnchor(
                controller: controller,
                isOpen: _open,
                open: _openByAnchor,
                close: () => _closeFor(RawOpenChangeReason.anchor),
                toggle: _toggleByAnchor,
              ),
            );
            final hover = _intent;
            if (hover != null) {
              // A screen reader has no pointer to rest there, and no long press on
              // iOS: an action on the anchor's own node opens it.
              final words = RawWidgetsLocalizations.of(context);
              anchor = RowActions(
                actions: {
                  CustomSemanticsAction(label: words.showMoreLabel):
                      hover.openNow,
                },
                child: anchor,
              );
            }
            anchor = Listener(
              onPointerDown: (event) {
                _anchorPressed = true;
                _pressedAt = event.position;
              },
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
            anchor = AnchorOpen(
              open: _open || AnchorOpen.of(context),
              opens: {
                ...AnchorOpen.opensOf(context),
                _toggleByAnchor: _open,
                _openByAnchor: _open,
              },
              child: anchor,
            );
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
                    } else if (!focused && !intent.isKept) {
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
            return Focus(
              parentNode: around,
              canRequestFocus: false,
              skipTraversal: true,
              includeSemantics: false,
              child: Shortcuts(
                shortcuts: _open ? _anchorKeys : const {},
                includeSemantics: false,
                child: anchor,
              ),
            );
          },
        ),
      ),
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
