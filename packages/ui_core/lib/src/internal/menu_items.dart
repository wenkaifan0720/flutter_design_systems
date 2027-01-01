/// The items of a menu, for the menu bar, the context menu and the split
/// button. Not exported.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../anchored_overlay.dart';
import '../menu_row.dart';
import '../menubar.dart';
import '../motion.dart' show RawMotion;
import 'key_owner.dart';
import 'submenu_way.dart';
import 'surface_focus.dart';

/// Whether an app has access keys by itself: on Windows and Linux, where Alt
/// types nothing.
bool get accessKeysByPlatform =>
    defaultTargetPlatform == TargetPlatform.windows ||
    defaultTargetPlatform == TargetPlatform.linux;

/// Which of [entries] the letter of [event] chooses, or -1.
int accessKeyIndex(List<RawMenuEntry> entries, KeyEvent event) {
  final letter = event.logicalKey.keyLabel.toUpperCase();
  return entries.indexWhere(
    (entry) => entry.enabled && entry.accessKey?.toUpperCase() == letter,
  );
}

/// A command as it lies on the screen, for a mouse that was pressed elsewhere
/// and is let go over it.
@immutable
class RawMenuCommand {
  /// The command that [choose] chooses, in a menu of [owner].
  const RawMenuCommand(this.owner, this.choose);

  /// The bar.
  final Object owner;

  /// Closes the menu and runs the command.
  final VoidCallback choose;
}

/// The builders that draw a menu, passed on to its submenus.
@immutable
class RawMenuPainters {
  /// The builders for a menu.
  const RawMenuPainters({
    required this.itemBuilder,
    required this.surfaceBuilder,
    this.dividerBuilder,
    this.onKeyNavigation,
    this.highlightFollowsPointer = true,
    this.mouseCursor,
    this.motion,
    this.closeMotion,
    this.margin = 8,
    this.usesAccessKeys,
    this.owner,
    this.submenuDelay,
  });

  /// How long the pointer is on an item before its submenu opens, and on another
  /// one before it closes; null opens it at once and closes it after 300
  /// milliseconds.
  final Duration? submenuDelay;

  /// Whether the letter of an item's [RawMenuEntry.accessKey] chooses it; null
  /// asks [accessKeysByPlatform].
  final bool? usesAccessKeys;

  /// The bar whose pressed mouse can be let go over a command, which is then a
  /// [RawMenuCommand]; null for a menu without.
  final Object? owner;

  /// The least space between a submenu and the edges of the screen.
  final double margin;

  /// How a submenu opens and closes: as the menu it is in.
  final RawMotion? motion;

  /// How a submenu closes; null uses [motion].
  final RawMotion? closeMotion;

  /// The mouse cursor over an item; null uses [RawMenuRow]'s.
  final MouseCursor? mouseCursor;

  /// Builds an item.
  final RawMenuItemBuilder itemBuilder;

  /// Builds the surface round the items.
  final RawMenuBarOverlayBuilder surfaceBuilder;

  /// Builds the line between items; null leaves a gap of 1 pixel.
  final WidgetBuilder? dividerBuilder;

  /// Called when a key is pressed in the menu.
  final VoidCallback? onKeyNavigation;

  /// Whether the item under the pointer takes the keyboard focus.
  final bool highlightFollowsPointer;
}

/// The items of a menu, in the surface that [painters] builds. A command closes
/// [root], the whole menu, and runs.
class RawMenuItems extends StatefulWidget {
  /// The items [entries] in the popover that [info] describes.
  const RawMenuItems({
    super.key,
    required this.info,
    required this.entries,
    required this.root,
    required this.painters,
    this.closeRoot,
  });

  /// Closes the whole menu when a command is selected; null closes [root].
  final VoidCallback? closeRoot;

  /// The popover the items are in.
  final RawPopoverInfo info;

  /// The items, in order.
  final List<RawMenuEntry> entries;

  /// The controller of the whole menu.
  final MenuController root;

  /// The builders.
  final RawMenuPainters painters;

  @override
  State<RawMenuItems> createState() => _RawMenuItemsState();
}

class _RawMenuItemsState extends State<RawMenuItems> {
  final List<FocusNode> _nodes = [];
  // One for each entry, used by those with a submenu.
  final List<MenuController> _submenus = [];
  // Where the surface's own keys go, while this panel holds them.
  ValueNotifier<FocusOnKeyEventCallback?>? _onKey;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final onKey = RawSurfaceFocus.maybeOf(context)?.onKey;
    if (!identical(onKey, _onKey)) {
      _release();
      _onKey = onKey;
      onKey?.value = _key;
    }
  }

  void _release() {
    final onKey = _onKey;
    if (onKey != null && onKey.value == _key) onKey.value = null;
  }

  @override
  void dispose() {
    _release();
    for (final n in _nodes) {
      n.dispose();
    }
    super.dispose();
  }

  void _sync() {
    while (_nodes.length < widget.entries.length) {
      _nodes.add(FocusNode(debugLabel: 'menu item ${_nodes.length}'));
      _submenus.add(MenuController());
    }
    while (_nodes.length > widget.entries.length) {
      _nodes.removeLast().dispose();
      _submenus.removeLast();
    }
  }

  KeyEventResult _key(FocusNode node, KeyEvent event) {
    if (event is! KeyUpEvent) widget.painters.onKeyNavigation?.call();
    final keys = HardwareKeyboard.instance;
    if (event is! KeyDownEvent ||
        !(widget.painters.usesAccessKeys ?? accessKeysByPlatform) ||
        keys.isControlPressed ||
        keys.isMetaPressed ||
        isTextFocused ||
        // The letters are the submenu's.
        _submenus.any((menu) => menu.isOpen)) {
      return KeyEventResult.ignored;
    }
    final at = accessKeyIndex(widget.entries, event);
    if (at < 0) return KeyEventResult.ignored;
    final entry = widget.entries[at];
    if (entry.isSubmenu) {
      _nodes[at].requestFocus();
      // The focus moves in a microtask queued before this one.
      scheduleMicrotask(() {
        if (mounted && at < _submenus.length) _submenus[at].open();
      });
    } else {
      _choose(entry);
    }
    return KeyEventResult.handled;
  }

  void _choose(RawMenuEntry entry) {
    (widget.closeRoot ?? widget.root.close)();
    entry.onPressed?.call();
  }

  // The row of a command, which a mouse that is pressed elsewhere finds.
  Widget _command(RawMenuEntry entry, Widget row) =>
      switch (widget.painters.owner) {
        final owner? when entry.enabled => MetaData(
          metaData: RawMenuCommand(owner, () => _choose(entry)),
          child: row,
        ),
        _ => row,
      };

  List<Widget> _rows(BuildContext context) {
    final painters = widget.painters;
    return [
      for (final (i, e) in widget.entries.indexed)
        if (e.divider)
          ExcludeSemantics(
            child:
                painters.dividerBuilder?.call(context) ??
                const SizedBox(height: 1),
          )
        else if (e.isSubmenu)
          RawSubmenu(
            entry: e,
            painters: painters,
            root: widget.root,
            closeRoot: widget.closeRoot,
            focusNode: _nodes[i],
            controller: _submenus[i],
          )
        else
          _command(
            e,
            RawMenuRow(
              focusNode: _nodes[i],
              highlightFollowsPointer: painters.highlightFollowsPointer,
              mouseCursor: painters.mouseCursor,
              onPressed: e.enabled ? () => _choose(e) : null,
              checked: e.checked,
              isRadio: e.isRadio,
              semanticLabel: e.label,
              semanticHint: e.shortcut,
              builder: (context, states) =>
                  painters.itemBuilder(context, e, RawMenuLevel.menu, states),
            ),
          ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    _sync();
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      onKeyEvent: _key,
      child: Builder(
        builder: (context) => widget.painters.surfaceBuilder(
          context,
          widget.info,
          _rows(context),
        ),
      ),
    );
  }
}

/// The row of a submenu and the menu beside it. Right (Left in right to left),
/// Enter, Space and a press open it at its first row; Left, or Escape, closes it
/// and the focus comes back here. A pointer resting on it opens it, after
/// [RawMenuPainters.submenuDelay], and no row is highlighted.
class RawSubmenu extends StatefulWidget {
  /// The row of [entry], with its children beside it.
  const RawSubmenu({
    super.key,
    required this.entry,
    required this.painters,
    required this.root,
    required this.focusNode,
    required this.controller,
    this.closeRoot,
  });

  /// The item, with its children.
  final RawMenuEntry entry;

  /// The builders.
  final RawMenuPainters painters;

  /// The controller of the whole menu, closed by a command.
  final MenuController root;

  /// Closes the whole menu when a command is selected; null closes [root].
  final VoidCallback? closeRoot;

  /// The focus of its row.
  final FocusNode focusNode;

  /// Opens it.
  final MenuController controller;

  @override
  State<RawSubmenu> createState() => _RawSubmenuState();
}

class _RawSubmenuState extends State<RawSubmenu> {
  MenuController get _menu => widget.controller;

  FocusNode get _node => widget.focusNode;

  Timer? _leaving, _opening;

  // Whether the focus, which the pointer takes along, is here or in the submenu.
  bool _current = false;

  final GlobalKey _items = GlobalKey(debugLabel: 'submenu');

  // The pointer's way into the submenu, across the rows between.
  RawSubmenuWay? _way;
  Offset? _pointer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _way = RawSurfaceFocus.maybeOf(context)?.submenuWay;
  }

  @override
  void dispose() {
    _leaving?.cancel();
    _opening?.cancel();
    _way?.closed(_node);
    super.dispose();
  }

  Rect? _place() {
    final box = _items.currentContext?.findRenderObject();
    return box is RenderBox && box.attached && box.hasSize
        ? MatrixUtils.transformRect(
            box.getTransformTo(null),
            Offset.zero & box.size,
          )
        : null;
  }

  void _openChanged(bool open) {
    setState(_stopOpening);
    if (!open) {
      _way?.closed(_node);
    } else if (widget.painters.submenuDelay == null) {
      _way?.opened(_node, _place, _pointer);
    }
  }

  // The pointer is on the row: after [RawMenuPainters.submenuDelay] its menu
  // opens, unless the pointer or the focus went on.
  void _pointerOver() {
    if (!widget.entry.enabled || _menu.isOpen || _opening != null) return;
    _node.requestFocus();
    final delay = widget.painters.submenuDelay;
    if (delay == null) {
      scheduleMicrotask(() {
        if (mounted) _menu.open();
      });
    } else {
      _opening = Timer(delay, () {
        _opening = null;
        _menu.open();
      });
    }
  }

  void _stopOpening() {
    _opening?.cancel();
    _opening = null;
  }

  // The pointer took the focus to another row of this menu. It has a moment to
  // go on into the submenu, across the rows between.
  void _focusMoved(bool inside) {
    setState(() => _current = inside);
    _leaving?.cancel();
    if (!inside) _stopOpening();
    if (!inside &&
        _menu.isOpen &&
        FocusScope.of(context, createDependency: false).hasFocus) {
      _leaving = Timer(
        widget.painters.submenuDelay ?? const Duration(milliseconds: 300),
        _menu.close,
      );
    }
  }

  KeyEventResult _key(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final opens = rtl
        ? LogicalKeyboardKey.arrowLeft
        : LogicalKeyboardKey.arrowRight;
    final closes = rtl
        ? LogicalKeyboardKey.arrowRight
        : LogicalKeyboardKey.arrowLeft;
    final key = event.logicalKey;
    if (_node.hasPrimaryFocus && key == opens && widget.entry.enabled) {
      _menu.open();
      return KeyEventResult.handled;
    }
    if (!_node.hasPrimaryFocus && _menu.isOpen && key == closes) {
      _menu.close();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final e = widget.entry;
    final painters = widget.painters;
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      onFocusChange: _focusMoved,
      onKeyEvent: _key,
      child: RawPopover(
        motion: painters.motion,
        closeMotion: painters.closeMotion,
        controller: _menu,
        trigger: RawPopoverTrigger.manual,
        arrowKeyNavigation: true,
        semanticLabel: e.label,
        placement: RawPopoverPlacement(
          side: RawPopoverSide.end,
          gap: 0,
          margin: painters.margin,
          // With too little room on both sides, as on a phone, it has its own
          // width and lies over its menu.
          fit: RawPopoverFit.whole,
        ),
        onOpenChanged: _openChanged,
        anchorBuilder: (context, anchor) => MouseRegion(
          opaque: false,
          onEnter: (event) => _pointer = event.position,
          onHover: (event) => _pointer = event.position,
          onExit: (_) {
            _pointer = null;
            _stopOpening();
          },
          child: RawMenuRow(
            focusNode: _node,
            highlightFollowsPointer: painters.highlightFollowsPointer,
            mouseCursor: painters.mouseCursor,
            // It stays open under a second press: another row, or a press outside the
            // menu, closes it.
            onPressed: !e.enabled
                ? null
                : () {
                    if (!anchor.isOpen) anchor.open();
                  },
            selected: anchor.isOpen,
            expanded: anchor.isOpen,
            semanticLabel: e.label,
            onPointerOver: _pointerOver,
            builder: (context, states) => painters.itemBuilder(
              context,
              e,
              RawMenuLevel.menu,
              // Lit too while the pointer or the keys are in its submenu.
              anchor.isOpen && _current && !states.contains(WidgetState.focused)
                  ? {...states, WidgetState.hovered}
                  : states,
            ),
          ),
        ),
        overlayBuilder: (context, info) => RawMenuItems(
          key: _items,
          info: info,
          entries: e.children ?? const [],
          root: widget.root,
          closeRoot: widget.closeRoot,
          painters: painters,
        ),
      ),
    );
  }
}
