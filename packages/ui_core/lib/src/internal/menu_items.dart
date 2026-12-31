/// The items of a menu, for the menu bar, the context menu and the split
/// button. Not exported.
library;

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../anchored_overlay.dart';
import '../menu_row.dart';
import '../menubar.dart';
import '../motion.dart' show RawMotion;
import 'surface_focus.dart';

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
  });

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

// A menu's items' focus, and its typed letters: a letter goes to the next
// item its label starts with, round past the end, so the same letter steps
// through the items it starts; letters typed in a run (each within [_run]
// of the last) spell the start, the item on it kept while it fits.
class _RawMenuItemsState extends State<RawMenuItems> {
  final List<FocusNode> _nodes = [];
  String _typed = '';
  Timer? _pause;
  // Where the surface's own keys go, while this panel holds them.
  ValueNotifier<FocusOnKeyEventCallback?>? _onKey;

  static const Duration _run = Duration(milliseconds: 700);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final onKey = RawSurfaceFocus.maybeOf(context)?.onKey;
    if (!identical(onKey, _onKey)) {
      _release();
      _onKey = onKey;
      // The surface's own keys (no row lit) are typed letters too.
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
    _pause?.cancel();
    for (final n in _nodes) {
      n.dispose();
    }
    super.dispose();
  }

  void _sync() {
    while (_nodes.length < widget.entries.length) {
      _nodes.add(FocusNode(debugLabel: 'menu item ${_nodes.length}'));
    }
    while (_nodes.length > widget.entries.length) {
      _nodes.removeLast().dispose();
    }
  }

  // The letter a key types, lower case; null for a key that types none (a
  // space presses the item) or one held with Ctrl, Alt or Cmd.
  static String? _letter(KeyEvent event) {
    final c = event.character;
    if (c == null || c.trim().isEmpty || c.codeUnitAt(0) < 0x20) return null;
    final keys = HardwareKeyboard.instance;
    if (keys.isControlPressed || keys.isAltPressed || keys.isMetaPressed) {
      return null;
    }
    return c.toLowerCase();
  }

  KeyEventResult _key(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    widget.painters.onKeyNavigation?.call();
    final letter = _letter(event);
    if (letter == null) return KeyEventResult.ignored;
    _typed += letter;
    _pause?.cancel();
    _pause = Timer(_run, () => _typed = '');
    final entries = widget.entries;
    final from = _nodes.indexWhere((n) => n.hasPrimaryFocus);
    final start = from < 0 ? 0 : from + (_typed.length == 1 ? 1 : 0);
    for (var k = 0; k < entries.length; k++) {
      final i = (start + k) % entries.length;
      final e = entries[i];
      if (!e.divider && e.enabled && e.label.toLowerCase().startsWith(_typed)) {
        _nodes[i].requestFocus();
        break;
      }
    }
    return KeyEventResult.handled;
  }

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
          _Submenu(
            entry: e,
            painters: painters,
            root: widget.root,
            closeRoot: widget.closeRoot,
            focusNode: _nodes[i],
          )
        else
          RawMenuRow(
            focusNode: _nodes[i],
            highlightFollowsPointer: painters.highlightFollowsPointer,
            mouseCursor: painters.mouseCursor,
            onPressed: e.enabled
                ? () {
                    (widget.closeRoot ?? widget.root.close)();
                    e.onPressed?.call();
                  }
                : null,
            checked: e.checked,
            semanticLabel: e.label,
            semanticHint: e.shortcut,
            builder: (context, states) =>
                painters.itemBuilder(context, e, RawMenuLevel.menu, states),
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

// A submenu's row: Right (Left in right to left), Enter, Space and a press
// open it at its first row; Left, or Escape, closes it and focus comes back
// here. A pointer resting on it opens it, no row lit.
class _Submenu extends StatefulWidget {
  const _Submenu({
    required this.entry,
    required this.painters,
    required this.root,
    required this.focusNode,
    this.closeRoot,
  });

  final RawMenuEntry entry;
  final RawMenuPainters painters;
  final MenuController root;
  final VoidCallback? closeRoot;

  // Its row's focus, its menu's (for the typed letters).
  final FocusNode focusNode;

  @override
  State<_Submenu> createState() => _SubmenuState();
}

class _SubmenuState extends State<_Submenu> {
  final MenuController _menu = MenuController();

  FocusNode get _node => widget.focusNode;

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
      onKeyEvent: _key,
      child: RawPopover(
        motion: painters.motion,
        closeMotion: painters.closeMotion,
        controller: _menu,
        trigger: RawPopoverTrigger.manual,
        arrowKeyNavigation: true,
        semanticLabel: e.label,
        placement: const RawPopoverPlacement(side: RawPopoverSide.end, gap: 0),
        onOpenChanged: (_) => setState(() {}),
        anchorBuilder: (context, anchor) => RawMenuRow(
          focusNode: _node,
          highlightFollowsPointer: painters.highlightFollowsPointer,
          onPressed: e.enabled ? anchor.toggle : null,
          selected: anchor.isOpen,
          expanded: anchor.isOpen,
          semanticLabel: e.label,
          onPointerOver: () {
            if (e.enabled && !anchor.isOpen) {
              _node.requestFocus();
              scheduleMicrotask(() {
                if (mounted) _menu.open();
              });
            }
          },
          builder: (context, states) =>
              painters.itemBuilder(context, e, RawMenuLevel.menu, states),
        ),
        overlayBuilder: (context, info) => RawMenuItems(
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
