/// A menu that opens with a right click or a long press.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'anchored_overlay.dart';
import 'haptics.dart';
import 'internal/browser_menu.dart';
import 'internal/control_click.dart';
import 'internal/key_owner.dart';
import 'internal/menu_items.dart';
import 'internal/surface_focus.dart';
import 'localizations.dart';
import 'menubar.dart';
import 'motion.dart' show RawMotion;
import 'open_request.dart';

/// Opens a menu of [menuChildren] over [child] with a right click, on a Mac also
/// a click with Control, a long press, Shift+F10 or the Menu key.
///
/// A screen reader gets a "Show menu" action; name the area with [regionLabel],
/// or set [mergeSemantics] when [child] is a single thing, such as a message.
/// On the web the browser's own menu doesn't open there. With one context menu
/// inside another, the inner one opens.
///
/// ```dart
/// RawContextMenu(
///   menuChildren: [RawMenuEntry(label: 'Copy', onPressed: () {})],
///   itemBuilder: (context, entry, level, states) => Text(entry.label),
///   surfaceBuilder: (context, info, items) =>
///       Column(mainAxisSize: MainAxisSize.min, children: items),
///   child: const Text('Report.pdf'),
/// )
/// ```
///
/// {@category Overlays & routes}
class RawContextMenu extends StatefulWidget {
  /// A menu of [menuChildren] over [child].
  const RawContextMenu({
    super.key,
    required this.menuChildren,
    required this.itemBuilder,
    required this.surfaceBuilder,
    required this.child,
    this.dividerBuilder,
    this.controller,
    this.onOpenChanged,
    this.onOpenChangeRequested,
    this.semanticLabel,
    this.regionLabel,
    this.mergeSemantics = false,
    this.blockSemantics,
    this.highlightFollowsPointer = true,
    this.enableFeedback = true,
    this.useRootOverlay = false,
    this.consumeOutsideTaps = false,
    this.placement,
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
    this.mouseCursor,
    this.submenuDelay,
  }) : assert(dampingRatio > 0 && stiffness > 0);

  /// The semantics identifier of the "Show menu" button that screen readers get
  /// on the web. Use it to find the button in a test.
  static const readerButtonIdentifier = 'RawContextMenu.showMenu';

  /// The menu's items. When empty, no menu opens.
  final List<RawMenuEntry> menuChildren;

  /// Builds an item.
  final RawMenuItemBuilder itemBuilder;

  /// Builds the menu's surface round its items. Let them scroll when they don't
  /// fit in [RawPopoverInfo.maxSize].
  final RawMenuBarOverlayBuilder surfaceBuilder;

  /// The area that opens the menu.
  final Widget child;

  /// Builds the line between items; null leaves a gap of 1 pixel.
  final WidgetBuilder? dividerBuilder;

  /// Opens the menu at a point of [child] with `open(position:)`, and closes
  /// it. Null creates one.
  final MenuController? controller;

  /// Called with true when it opens and false when it closes.
  final ValueChanged<bool>? onOpenChanged;

  /// Asked before the user opens or closes it; return false to refuse. Null
  /// allows everything. A refused item still runs its command. The [controller]
  /// doesn't ask.
  final RawOpenChangeRequestCallback? onOpenChangeRequested;

  /// The menu's name for a screen reader.
  final String? semanticLabel;

  /// The name of the area for a screen reader, such as "Files"; null uses the
  /// text in it. On the web it also names the button: "Show menu for Files".
  /// Not used with [mergeSemantics].
  final String? regionLabel;

  /// Whether a screen reader reads [child] as one thing, together with "Show
  /// menu". Use it for a message or a picture, and not for a [child] with
  /// several controls.
  final bool mergeSemantics;

  /// Whether a screen reader can't reach the page while the menu is open. Null
  /// does so, except for a menu opened from inside another popover
  /// ([RawPopover.blockSemantics]).
  final bool? blockSemantics;

  /// Whether the item under the pointer takes the keyboard focus, as
  /// [RawMenuBar.highlightFollowsPointer].
  final bool highlightFollowsPointer;

  /// Whether a long press vibrates ([RawHaptics.longPress]).
  final bool enableFeedback;

  /// Whether it opens in the root overlay and not in the nearest one.
  final bool useRootOverlay;

  /// Whether a tap that closes the menu does nothing else, also one on [child].
  final bool consumeOutsideTaps;

  /// Where the menu opens, from the point of the click; null is 2 pixels below it
  /// and 8 from the edges of the screen. A submenu opens beside its item, as far
  /// from the edges. Both are as wide as their items.
  final RawPopoverPlacement? placement;

  /// The mouse cursor over the items; a [WidgetStateMouseCursor] can differ by
  /// state. Null uses the click cursor over items that can be selected.
  final MouseCursor? mouseCursor;

  /// As [RawMenuBar.submenuDelay].
  final Duration? submenuDelay;

  /// How the menu opens and closes. Null is `RawMotion.spring(dampingRatio: 1,
  /// stiffness: 1400)`, or the old [dampingRatio] and [stiffness].
  ///
  /// A timed motion runs as a spring of the same duration, unless it is
  /// `RawTimedMotion.exact`.
  final RawMotion? motion;

  /// How the menu closes; null uses [motion] ([RawPopover.closeMotion]).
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

  @override
  State<RawContextMenu> createState() => _RawContextMenuState();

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
        DiagnosticsProperty<Duration>(
          'submenuDelay',
          submenuDelay,
          defaultValue: null,
        ),
      )
      ..add(IterableProperty<RawMenuEntry>('menuChildren', menuChildren))
      ..add(
        ObjectFlagProperty<RawMenuItemBuilder>.has('itemBuilder', itemBuilder),
      )
      ..add(
        ObjectFlagProperty<RawMenuBarOverlayBuilder>.has(
          'surfaceBuilder',
          surfaceBuilder,
        ),
      )
      ..add(
        ObjectFlagProperty<WidgetBuilder>.has('dividerBuilder', dividerBuilder),
      )
      ..add(
        DiagnosticsProperty<MenuController>(
          'controller',
          controller,
          defaultValue: null,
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
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(StringProperty('regionLabel', regionLabel, defaultValue: null))
      ..add(
        FlagProperty(
          'mergeSemantics',
          value: mergeSemantics,
          ifTrue: 'one node with its child',
          defaultValue: false,
        ),
      )
      ..add(
        FlagProperty(
          'blockSemantics',
          value: blockSemantics,
          ifTrue: 'hides the page from a screen reader',
          ifFalse: 'leaves the page in reach',
        ),
      )
      ..add(
        FlagProperty(
          'highlightFollowsPointer',
          value: highlightFollowsPointer,
          ifFalse: 'highlight stays with the keys',
        ),
      )
      ..add(
        FlagProperty(
          'enableFeedback',
          value: enableFeedback,
          ifFalse: 'no haptic',
        ),
      )
      ..add(
        FlagProperty(
          'useRootOverlay',
          value: useRootOverlay,
          ifTrue: 'root overlay',
        ),
      )
      ..add(
        FlagProperty(
          'consumeOutsideTaps',
          value: consumeOutsideTaps,
          ifTrue: 'consumes outside taps',
        ),
      )
      ..add(
        DiagnosticsProperty<RawPopoverPlacement>(
          'placement',
          placement,
          defaultValue: null,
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

// A finger or a stylus: a long press of a mouse opens nothing.
const Set<PointerDeviceKind> _touchKinds = {
  PointerDeviceKind.touch,
  PointerDeviceKind.stylus,
  PointerDeviceKind.invertedStylus,
  PointerDeviceKind.unknown,
};

class _RawContextMenuState extends State<RawContextMenu> {
  MenuController? _own;
  final GlobalKey _region = GlobalKey(debugLabel: 'RawContextMenu region');
  final RawBrowserMenuHold _browser = RawBrowserMenuHold();
  bool _hovered = false;
  bool _pressed = false;
  bool _focusedIn = false;
  bool _open = false;
  // The press that closed the menu, outside it: see [_holdThroughPress].
  bool _closing = false;
  int? _closingPointer;

  MenuController get _controller =>
      widget.controller ?? (_own ??= MenuController());

  bool get _enabled => widget.menuChildren.isNotEmpty;

  @override
  void didUpdateWidget(RawContextMenu oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_enabled && _controller.isOpen) {
      // Its rows are gone: closed once this frame is built.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !_enabled && _controller.isOpen) _controller.close();
      });
    }
    _holdBrowser();
  }

  @override
  void dispose() {
    if (_closing) {
      GestureBinding.instance.pointerRouter.removeGlobalRoute(_watchPress);
    }
    _browser.dispose();
    super.dispose();
  }

  void _holdBrowser() => _browser.hold(
    _enabled && (_hovered || _pressed || _focusedIn || _open || _closing),
  );

  // Closed by a press outside the region (a right click too), the browser's
  // menu stays shut till that press ends, and a frame after, where the
  // browser opens its menu on the release: the right click that closes this
  // menu never opens the browser's. Closed by no press (a key, an item, the
  // app), it lets go once the event that closed it is through.
  void _holdThroughPress() {
    if (_closing) return;
    _closing = true;
    // Added while the press goes out, it hears that press too.
    GestureBinding.instance.pointerRouter.addGlobalRoute(_watchPress);
    scheduleMicrotask(() {
      if (_closingPointer == null) _letGo();
    });
  }

  void _watchPress(PointerEvent event) {
    if (event is PointerDownEvent) {
      _closingPointer ??= event.pointer;
    } else if ((event is PointerUpEvent || event is PointerCancelEvent) &&
        event.pointer == _closingPointer) {
      SchedulerBinding.instance
        ..addPostFrameCallback((_) => _letGo())
        ..scheduleFrame();
    }
  }

  void _letGo() {
    if (!_closing) return;
    GestureBinding.instance.pointerRouter.removeGlobalRoute(_watchPress);
    _closing = false;
    _closingPointer = null;
    if (mounted) _holdBrowser();
  }

  // Whether [RawContextMenu.onOpenChangeRequested] lets it open ([open]) or
  // close, for [reason].
  bool _allows(bool open, RawOpenChangeReason reason) =>
      widget.onOpenChangeRequested?.call(
        RawOpenChangeRequest(open: open, reason: reason),
      ) ??
      true;

  void _openAt(Offset local) {
    if (!_enabled) return;
    // Open already, it moves to the point: no open to ask.
    if (!_open && !_allows(true, RawOpenChangeReason.anchor)) return;
    _controller.open(position: local);
  }

  void _secondaryTap(TapUpDetails details) => _openAt(details.localPosition);

  void _longPress(LongPressStartDetails details) {
    if (!_enabled) return;
    if (widget.enableFeedback) RawHaptics.of(context).longPress?.call();
    _openAt(details.localPosition);
  }

  RenderBox? get _box {
    final box = _region.currentContext?.findRenderObject();
    return box is RenderBox && box.hasSize ? box : null;
  }

  // A screen reader's "Show menu": at the region's middle.
  void _fromReader() {
    final box = _box;
    if (box != null) _openAt(box.size.center(Offset.zero));
  }

  // The focused widget's leading bottom corner, in the region.
  Offset _focusedCorner(RenderBox box) {
    final rect = FocusManager.instance.primaryFocus?.rect;
    if (rect == null) return box.size.center(Offset.zero);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final local = box.globalToLocal(rtl ? rect.bottomRight : rect.bottomLeft);
    return Offset(
      local.dx.clamp(0.0, box.size.width),
      local.dy.clamp(0.0, box.size.height),
    );
  }

  KeyEventResult _key(FocusNode node, KeyEvent event) {
    if (!_enabled || !opensContextMenu(event)) return KeyEventResult.ignored;
    final box = _box;
    if (box == null) return KeyEventResult.ignored;
    _openAt(_focusedCorner(box));
    return KeyEventResult.handled;
  }

  void _down(PointerDownEvent event) {
    _pressed = true;
    _holdBrowser();
    // A press that is not a right click, in the region, closes the menu, as
    // a tap outside it does.
    if (_controller.isOpen &&
        event.buttons & kSecondaryButton == 0 &&
        !ControlClickGestureRecognizer.begins(event)) {
      if (_open && !_allows(false, RawOpenChangeReason.outsidePress)) return;
      _controller.close();
    }
  }

  void _up(PointerEvent _) {
    _pressed = false;
    _holdBrowser();
  }

  void _openChanged(bool open) {
    if (_open && !open) _holdThroughPress();
    _open = open;
    // What is under the menu takes no press while it is open.
    if (widget.consumeOutsideTaps && mounted) setState(() {});
    _holdBrowser();
    widget.onOpenChanged?.call(open);
  }

  Widget _regionOf(BuildContext context) {
    final enabled = _enabled;
    Widget region = GestureDetector(
      behavior: HitTestBehavior.translucent,
      excludeFromSemantics: true,
      supportedDevices: _touchKinds,
      onLongPressStart: enabled ? _longPress : null,
      child: AbsorbPointer(
        absorbing: _open && widget.consumeOutsideTaps,
        child: widget.child,
      ),
    );
    region = GestureDetector(
      key: _region,
      behavior: HitTestBehavior.translucent,
      excludeFromSemantics: true,
      onSecondaryTapUp: enabled ? _secondaryTap : null,
      child: ControlClicks(
        onTapUp: enabled ? _secondaryTap : null,
        child: region,
      ),
    );
    region = Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: _down,
      onPointerUp: _up,
      onPointerCancel: _up,
      child: MouseRegion(
        onEnter: (_) {
          _hovered = true;
          _holdBrowser();
        },
        onExit: (_) {
          _hovered = false;
          _holdBrowser();
        },
        child: region,
      ),
    );
    region = Focus(
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      onKeyEvent: _key,
      onFocusChange: (focused) {
        _focusedIn = focused;
        _holdBrowser();
      },
      child: region,
    );
    final words = RawWidgetsLocalizations.of(context);
    final merge = widget.mergeSemantics;
    // A screen reader on the web has no long press and no custom actions:
    // there "Show menu" is a button the size of the region, named for it,
    // under the region's own controls so a touch on one still finds it (the
    // region's node, round its words and actions, holds it), or, merged with
    // its child, the region's tap (a tap of the child's own wins).
    final web = enabled && RawBrowserMenu.inBrowser;
    final reader = web && !merge;
    region = Semantics(
      // Merged, the MergeSemantics below is the region's one node; with the
      // web's button, the _ReaderRegion round it.
      container: !merge && !reader,
      label: merge ? null : widget.regionLabel,
      onTap: web && merge ? _fromReader : null,
      onLongPress: enabled ? _fromReader : null,
      onLongPressHint: enabled ? words.showMenuTooltip : null,
      customSemanticsActions: enabled
          ? {CustomSemanticsAction(label: words.showMenuTooltip): _fromReader}
          : null,
      child: region,
    );
    if (reader) {
      region = _ReaderRegion(
        name: widget.regionLabel,
        label: words.showMenuForLabel,
        bareLabel: words.showMenuTooltip,
        textDirection: Directionality.of(context),
        onShowMenu: _fromReader,
        child: region,
      );
    }
    return merge ? MergeSemantics(child: region) : region;
  }

  @override
  Widget build(BuildContext context) {
    // 2 px off the point, so a pointer resting there lights no row.
    final placement = widget.placement ?? const RawPopoverPlacement(gap: 2);
    return RawPopover(
      // Its anchor is a region, not a control: focus goes back where it
      // was, never to the region's first control.
      key: const RawRegionAnchorKey(),
      controller: _controller,
      trigger: RawPopoverTrigger.manual,
      arrowKeyNavigation: true,
      semanticLabel: widget.semanticLabel,
      blockSemantics: widget.blockSemantics,
      placement: RawPopoverPlacement(
        side: placement.side,
        align: placement.align,
        gap: placement.gap,
        margin: placement.margin,
        flip: placement.flip,
        preferredExtent: placement.preferredExtent,
        fit: placement.fit,
        matchAnchorWidth: false,
      ),
      onOpenChanged: _openChanged,
      onOpenChangeRequested: widget.onOpenChangeRequested,
      useRootOverlay: widget.useRootOverlay,
      consumeOutsideTaps: widget.consumeOutsideTaps,
      motion: widget._token,
      closeMotion: widget.closeMotion,
      anchorBuilder: (context, anchor) => _regionOf(context),
      overlayBuilder: (context, info) => RawMenuItems(
        info: info,
        entries: widget.menuChildren,
        root: _controller,
        closeRoot: () => info.closeFor(RawOpenChangeReason.itemPress),
        painters: RawMenuPainters(
          itemBuilder: widget.itemBuilder,
          surfaceBuilder: widget.surfaceBuilder,
          dividerBuilder: widget.dividerBuilder,
          highlightFollowsPointer: widget.highlightFollowsPointer,
          mouseCursor: widget.mouseCursor,
          submenuDelay: widget.submenuDelay,
          motion: widget._token,
          closeMotion: widget.closeMotion,
          margin: placement.margin,
        ),
      ),
    );
  }
}

// On the web, the region's node, holding the button that opens its menu for
// a screen reader there. The button names the region, as a page's buttons
// that each open one row's menu must ("Show menu for Report.pdf"): by
// [name], else the region's own words (the text that merges into it), else
// the words of the first node in it, a tile's, the first line of them.
class _ReaderRegion extends SingleChildRenderObjectWidget {
  const _ReaderRegion({
    required this.name,
    required this.label,
    required this.bareLabel,
    required this.textDirection,
    required this.onShowMenu,
    required super.child,
  });

  final String? name;
  final String Function(String name) label;
  final String bareLabel;
  final TextDirection textDirection;
  final VoidCallback onShowMenu;

  @override
  _RenderReaderRegion createRenderObject(BuildContext context) =>
      _RenderReaderRegion(
        name: name,
        label: label,
        bareLabel: bareLabel,
        textDirection: textDirection,
        onShowMenu: onShowMenu,
      );

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderReaderRegion renderObject,
  ) {
    renderObject
      ..name = name
      ..label = label
      ..bareLabel = bareLabel
      ..textDirection = textDirection
      ..onShowMenu = onShowMenu;
  }
}

class _RenderReaderRegion extends RenderProxyBox {
  _RenderReaderRegion({
    required this._name,
    required this._label,
    required this._bareLabel,
    required this._textDirection,
    required this.onShowMenu,
  });

  String? get name => _name;
  String? _name;
  set name(String? value) {
    if (value == _name) return;
    _name = value;
    markNeedsSemanticsUpdate();
  }

  String Function(String name) get label => _label;
  String Function(String name) _label;
  set label(String Function(String name) value) {
    if (value == _label) return;
    _label = value;
    markNeedsSemanticsUpdate();
  }

  String get bareLabel => _bareLabel;
  String _bareLabel;
  set bareLabel(String value) {
    if (value == _bareLabel) return;
    _bareLabel = value;
    markNeedsSemanticsUpdate();
  }

  TextDirection get textDirection => _textDirection;
  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsSemanticsUpdate();
  }

  // Read when the button is tapped: no update needed.
  VoidCallback onShowMenu;

  SemanticsNode? _button;

  @override
  void describeSemanticsConfiguration(SemanticsConfiguration config) {
    super.describeSemanticsConfiguration(config);
    config.isSemanticBoundary = true;
  }

  @override
  void assembleSemanticsNode(
    SemanticsNode node,
    SemanticsConfiguration config,
    Iterable<SemanticsNode> children,
  ) {
    final name = _nameOf(config.label, children);
    final button = _button ??= SemanticsNode();
    button
      ..rect = semanticBounds
      ..updateWith(
        config: SemanticsConfiguration()
          ..identifier = RawContextMenu.readerButtonIdentifier
          ..isButton = true
          ..label = name == null ? bareLabel : label(name)
          ..textDirection = textDirection
          ..onTap = () => onShowMenu(),
      );
    // First, under the region's own controls (the list runs from the
    // bottom), as a widget painted first is.
    node.updateWith(
      config: config,
      childrenInInversePaintOrder: [button, ...children],
    );
  }

  String? _nameOf(String words, Iterable<SemanticsNode> children) {
    final given = name;
    if (given != null && given.isNotEmpty) return given;
    if (words.isNotEmpty) return _firstLine(words);
    // The first in reading order of the nodes in it with words.
    SemanticsNode? first;
    Rect? at;
    for (final child in children) {
      final named = _named(child);
      if (named == null) continue;
      final rect = MatrixUtils.transformRect(
        child.transform ?? Matrix4.identity(),
        child.rect,
      );
      if (at == null || _before(rect, at)) {
        first = named;
        at = rect;
      }
    }
    return first == null ? null : _firstLine(first.label);
  }

  // [node], or the first node under it with words.
  static SemanticsNode? _named(SemanticsNode node) {
    if (node.label.isNotEmpty) return node;
    SemanticsNode? found;
    node.visitChildren((child) {
      found = _named(child);
      return found == null;
    });
    return found;
  }

  bool _before(Rect a, Rect b) {
    if ((a.top - b.top).abs() >= 1) return a.top < b.top;
    return textDirection == TextDirection.rtl
        ? a.right > b.right
        : a.left < b.left;
  }

  // Merged words are a line each: the first names the thing (a tile's
  // title, above its details).
  static String _firstLine(String words) => words.split('\n').first.trim();

  @override
  void clearSemantics() {
    super.clearSemantics();
    _button = null;
  }
}
