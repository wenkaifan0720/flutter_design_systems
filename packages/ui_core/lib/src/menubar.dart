/// A menu bar: menus in a row, as in a desktop app.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart' show RenderMetaData;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'anchored_overlay.dart';
import 'internal/key_owner.dart';
import 'internal/menu_items.dart';
import 'internal/menu_scope.dart';
import 'internal/quiet_focus.dart';
import 'internal/web_semantics.dart';
import 'localizations.dart';
import 'motion.dart' show RawMotion;
import 'pressable.dart';

/// An item of a menu: a command, a submenu with [children], or a line between
/// items.
///
/// {@category Overlays & routes}
@immutable
class RawMenuEntry {
  /// A command that calls [onPressed], or a submenu with [children]. A command
  /// without [onPressed] is disabled.
  const RawMenuEntry({
    required this.label,
    this.onPressed,
    this.children,
    this.shortcut,
    this.checked,
    this.data,
    this.isDestructiveAction = false,
    this.labelWidget,
    this.leading,
    this.accessKey,
    this.isRadio = false,
  }) : assert(accessKey == null || accessKey.length == 1),
       divider = false;

  /// A line between items.
  const RawMenuEntry.divider()
    : label = '',
      onPressed = null,
      children = null,
      shortcut = null,
      checked = null,
      data = null,
      isDestructiveAction = false,
      labelWidget = null,
      leading = null,
      accessKey = null,
      isRadio = false,
      divider = true;

  /// The item's text, also its name for a screen reader and for typed letters.
  final String label;

  /// Shown in place of [label]; null shows [label].
  final Widget? labelWidget;

  /// Shown before the label, such as an icon; null for none.
  final Widget? leading;

  /// Called when it is selected, after the menu has started to close.
  final VoidCallback? onPressed;

  /// The items of its submenu; null for a command.
  final List<RawMenuEntry>? children;

  /// Its keyboard shortcut as text, such as "Ctrl+S". `rawShortcutLabel` writes
  /// a [SingleActivator] the platform's way ("⌘ S" on macOS). It only shows the
  /// shortcut and doesn't set it up.
  final String? shortcut;

  /// The letter that chooses it at once while its menu is open, such as "N" for
  /// New. In a [RawMenuBar], Alt with the letter of a menu opens that menu.
  ///
  /// Give each item of a menu a letter of its own, and show it in your builder
  /// while [RawMenuBar.showsAccessKeysOf] says so, such as by a line under it.
  /// On Windows and Linux only: on a Mac, Alt types other characters. See
  /// [RawMenuBar.usesAccessKeys].
  final String? accessKey;

  /// Whether it has a check mark, for an item that is switched on and off; null
  /// for an item that isn't.
  final bool? checked;

  /// Whether it is one of several of which one is [checked], such as the way a
  /// list is sorted. A screen reader says so, and your builder can draw a dot
  /// in place of the check mark.
  final bool isRadio;

  /// Whether it can be selected: it has [onPressed] or [children].
  bool get enabled {
    return onPressed != null || (children?.isNotEmpty ?? false);
  }

  /// Anything else your builder needs to draw it.
  final Object? data;

  /// Whether it deletes or removes something, for a warning colour. It changes
  /// nothing else.
  final bool isDestructiveAction;

  /// Whether it is a line between items.
  final bool divider;

  /// Whether it opens a submenu.
  bool get isSubmenu => children != null;
}

/// Where an item stands: in the bar or in a menu.
///
/// {@category Overlays & routes}
enum RawMenuLevel {
  /// In the bar.
  bar,

  /// In a menu.
  menu,
}

/// Builds an item for its [states]: [WidgetState.focused] while the keyboard is
/// on it, [WidgetState.hovered] while the pointer is on it or in its submenu,
/// and [WidgetState.selected] while its menu is open.
///
/// {@category Overlays & routes}
typedef RawMenuItemBuilder = Widget Function(
  BuildContext context,
  RawMenuEntry entry,
  RawMenuLevel level,
  Set<WidgetState> states,
);

/// Builds the surface of a menu round its `items`. Let them scroll when they
/// don't fit in [RawPopoverInfo.maxSize].
///
/// {@category Overlays & routes}
typedef RawMenuBarOverlayBuilder = Widget Function(
  BuildContext context,
  RawPopoverInfo info,
  List<Widget> items,
);

/// A menu bar, as in a desktop app.
///
/// Tab reaches it once, and the arrow keys move between the menus and their
/// items. While a menu is open, the pointer opens the one it moves to.
///
/// ```dart
/// RawMenuBar(
///   menus: [
///     RawMenuEntry(
///       label: 'File',
///       children: [RawMenuEntry(label: 'New', onPressed: () {})],
///     ),
///   ],
///   itemBuilder: (context, entry, level, states) => Text(entry.label),
///   surfaceBuilder: (context, info, items) =>
///       Column(mainAxisSize: MainAxisSize.min, children: items),
/// )
/// ```
///
/// {@category Overlays & routes}
class RawMenuBar extends StatefulWidget {
  /// A menu bar with [menus], each with [RawMenuEntry.children].
  const RawMenuBar({
    super.key,
    required this.menus,
    required this.itemBuilder,
    required this.surfaceBuilder,
    this.dividerBuilder,
    this.barBuilder,
    this.semanticLabel,
    this.highlightFollowsPointer = true,
    this.mouseCursor,
    this.placement = const RawPopoverPlacement(),
    this.motion,
    this.closeMotion,
    this.openOnPress = false,
    this.usesAccessKeys,
    this.submenuDelay,
    this.consumeOutsideTaps = false,
  });

  /// Whether a tap that closes the open menu does nothing else, as on a Mac. A
  /// tap on another menu of the bar opens that one in any case.
  final bool consumeOutsideTaps;

  /// How long the pointer rests on an item before its submenu opens, and on
  /// another item before it closes again, such as 400 milliseconds on Windows.
  ///
  /// Null opens it at once and closes it after 300 milliseconds, and the pointer
  /// may cross other items on its way into an open one. A press and a key
  /// open and close it at once in any case.
  final Duration? submenuDelay;

  /// Whether the menu bar around an item shows the letters of its
  /// [RawMenuEntry.accessKey]s; false outside of a menu bar.
  ///
  /// It does while Alt is held. After Alt alone, F10 or Alt with a letter it
  /// goes on until the focus leaves the bar or the pointer is pressed. Ask with
  /// the `context` of [itemBuilder], which then builds again.
  static bool showsAccessKeysOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_AccessKeysShown>()?.isShown ??
      false;

  /// Where a menu opens. A submenu opens beside its item, as far from the edges
  /// of the screen ([RawPopoverPlacement.margin]).
  final RawPopoverPlacement placement;

  /// Whether a menu opens as soon as the mouse is pressed, as on Windows and on
  /// a Mac, and not when it is let go.
  ///
  /// The pressed mouse can then go on to an item, or to another menu, and
  /// letting go chooses the item. Let go on the menu's name, the menu stays
  /// open; let go anywhere else, it closes. A finger opens a menu with a tap in
  /// any case.
  final bool openOnPress;

  /// Whether the keyboard opens the menus by their [RawMenuEntry.accessKey];
  /// null does so on Windows and Linux.
  ///
  /// Alt alone, or F10, then goes to the bar, and again back to where the focus
  /// was. So does Escape. A key that something on the page uses itself stays
  /// there.
  final bool? usesAccessKeys;

  /// How a menu opens and closes, and a submenu in it, as [RawPopover.motion].
  /// [surfaceBuilder] draws it with [RawPopoverInfo.animation].
  final RawMotion? motion;

  /// How a menu closes; null uses [motion].
  final RawMotion? closeMotion;

  /// The mouse cursor over the items; a [WidgetStateMouseCursor] can differ by
  /// state. Null uses the click cursor over items that can be selected.
  final MouseCursor? mouseCursor;

  /// The menus.
  final List<RawMenuEntry> menus;

  /// Builds an item of the bar or of a menu.
  final RawMenuItemBuilder itemBuilder;

  /// Builds the surface of a menu round its `items`. Let them scroll when they
  /// don't fit in [RawPopoverInfo.maxSize].
  final RawMenuBarOverlayBuilder surfaceBuilder;

  /// Builds the line between items; null leaves a gap of 1 pixel.
  final WidgetBuilder? dividerBuilder;

  /// Builds the bar round its items; null uses a plain row.
  final Widget Function(BuildContext context, List<Widget> items)? barBuilder;

  /// The bar's name for a screen reader; null uses
  /// [RawWidgetsLocalizations.menuBarLabel].
  final String? semanticLabel;

  /// Whether the item under the pointer takes the keyboard focus, so that only
  /// one is highlighted: [WidgetState.hovered] after the pointer moved,
  /// [WidgetState.focused] after a key.
  final bool highlightFollowsPointer;

  @override
  State<RawMenuBar> createState() => _RawMenuBarState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<RawMenuEntry>('menus', menus))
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
        ObjectFlagProperty<
          Widget Function(BuildContext context, List<Widget> items)
        >.has('barBuilder', barBuilder),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        FlagProperty(
          'highlightFollowsPointer',
          value: highlightFollowsPointer,
          ifFalse: 'highlight stays with the keys',
        ),
      )
      ..add(
        DiagnosticsProperty<MouseCursor>(
          'mouseCursor',
          mouseCursor,
          defaultValue: null,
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
          'openOnPress',
          value: openOnPress,
          ifTrue: 'opens on press',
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
        DiagnosticsProperty<bool>(
          'usesAccessKeys',
          usesAccessKeys,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<Duration>(
          'submenuDelay',
          submenuDelay,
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
      );
  }
}

class _RawMenuBarState extends State<RawMenuBar> {
  final MenuController _group = MenuController();
  final List<MenuController> _menus = [];
  final List<FocusNode> _nodes = [];
  int _current = 0;
  int? _openIndex;
  bool _showOpenTitle = true;

  // What had the focus before Alt or a press of the mouse went to the bar.
  FocusNode? _before;
  // Has the focus while a name or an item of a menu has it.
  final FocusNode _bar = FocusNode(
    debugLabel: 'RawMenuBar',
    canRequestFocus: false,
    skipTraversal: true,
  );
  // Where the mouse was pressed on a name, and whether that press has done
  // something, so that the button under it does nothing more.
  Offset _pressedAt = Offset.zero;
  bool _pressUsed = false;
  // Whether the bar hears every key, and whether Alt went down and nothing else
  // happened since.
  bool _hears = false, _altAlone = false;
  // Whether the letters are shown, and what hides them as another window gets
  // the focus: Alt is let go there.
  bool _showsKeys = false;
  AppLifecycleListener? _window;

  bool get _usesAccessKeys =>
      (widget.usesAccessKeys ?? accessKeysByPlatform) &&
      widget.menus.any((menu) => menu.accessKey != null);

  @override
  void initState() {
    super.initState();
    _hear(_usesAccessKeys);
  }

  @override
  void didUpdateWidget(RawMenuBar old) {
    super.didUpdateWidget(old);
    _hear(_usesAccessKeys);
  }

  @override
  void dispose() {
    _hear(false);
    for (final n in _nodes) {
      n.dispose();
    }
    _bar.dispose();
    super.dispose();
  }

  void _hear(bool on) {
    if (on == _hears) return;
    _hears = on;
    _altAlone = false;
    _showsKeys = false;
    final focus = FocusManager.instance,
        pointers = GestureBinding.instance.pointerRouter;
    if (on) {
      focus
        ..addEarlyKeyEventHandler(_watchAlt)
        ..addLateKeyEventHandler(_accessKey);
      pointers.addGlobalRoute(_pointer);
      _window = AppLifecycleListener(onInactive: () => _showKeys(false));
    } else {
      focus
        ..removeEarlyKeyEventHandler(_watchAlt)
        ..removeLateKeyEventHandler(_accessKey);
      pointers.removeGlobalRoute(_pointer);
      _window?.dispose();
      _window = null;
    }
  }

  void _showKeys(bool on) {
    if (on != _showsKeys && mounted) setState(() => _showsKeys = on);
  }

  void _pointer(PointerEvent event) {
    if (event is! PointerDownEvent) return;
    _altAlone = false;
    _showKeys(false);
  }

  bool get _isReachable =>
      _nodes.any((node) => node.canRequestFocus) &&
      ModalRoute.isCurrentOf(context) != false;

  static bool _isAlt(KeyEvent event) =>
      event.logicalKey == LogicalKeyboardKey.altLeft ||
      event.logicalKey == LogicalKeyboardKey.altRight;

  // Sees each key before the page does, and leaves all of them to it.
  KeyEventResult _watchAlt(KeyEvent event) {
    if (event is KeyDownEvent) {
      _altAlone =
          _isAlt(event) &&
          HardwareKeyboard.instance.logicalKeysPressed.length == 1;
      if (_altAlone && _isReachable) _showKeys(true);
    } else if (!_isAlt(event) || event.synthesized) {
      _altAlone = false;
    }
    if (event is KeyUpEvent && _isAlt(event)) {
      // After [_accessKey], which may go to the bar with it.
      scheduleMicrotask(() {
        if (_before == null && !_bar.hasFocus) _showKeys(false);
      });
    }
    return KeyEventResult.ignored;
  }

  // The keys that nothing on the page has used.
  KeyEventResult _accessKey(KeyEvent event) {
    final keys = HardwareKeyboard.instance;
    if (event is KeyRepeatEvent || !_isReachable) return KeyEventResult.ignored;
    if (_altAlone && _isAlt(event) && event is KeyUpEvent ||
        event is KeyDownEvent &&
            event.logicalKey == LogicalKeyboardKey.f10 &&
            keys.logicalKeysPressed.length == 1) {
      _altAlone = false;
      _before == null && _openIndex == null ? _enter() : _leave();
      return KeyEventResult.handled;
    }
    if (event is! KeyDownEvent ||
        !keys.isAltPressed ||
        keys.isControlPressed ||
        keys.isMetaPressed ||
        keys.isShiftPressed) {
      return KeyEventResult.ignored;
    }
    final at = accessKeyIndex(widget.menus, event);
    if (at < 0) return KeyEventResult.ignored;
    _remember();
    _goTo(at, open: true);
    return KeyEventResult.handled;
  }

  void _remember() {
    if (!_bar.hasFocus) _before = FocusManager.instance.primaryFocus;
  }

  // Alt: the focus goes to the first menu's name.
  void _enter() {
    final first = widget.menus.indexWhere((menu) => menu.enabled);
    if (first < 0) return;
    _remember();
    _showKeys(true);
    _goTo(first, open: false);
  }

  // Closes the open menu and gives the focus back.
  void _leave() {
    final before = _before;
    _before = null;
    if (_openIndex case final open?) _menus[open].close();
    if (before == null) return;
    if (before is FocusScopeNode ||
        before.context == null ||
        !before.canRequestFocus) {
      // Nothing had it, or what had it is gone.
      _nodes[_current].unfocus();
    } else {
      RawQuietFocus.restore(before);
    }
  }

  // The mouse is pressed on the name of the menu [i].
  void _pressed(int i, PointerDownEvent event) {
    _pressedAt = event.position;
    if (event.kind != PointerDeviceKind.mouse ||
        event.buttons != kPrimaryButton ||
        !widget.menus[i].enabled ||
        _openIndex == i) {
      return;
    }
    _pressUsed = true;
    _remember();
    // A text field lets go of the focus later in this event.
    scheduleMicrotask(() {
      if (mounted && i < _menus.length) _goTo(i, open: true);
    });
  }

  // The mouse that was pressed on a menu's name is let go.
  void _released(PointerUpEvent event) {
    if (event.kind != PointerDeviceKind.mouse) return;
    // The button's own press comes with this event, too.
    scheduleMicrotask(() => _pressUsed = false);
    // Without room below it, the menu may lie over its name.
    if (_openIndex == null ||
        (event.position - _pressedAt).distance <= kPrecisePointerPanSlop) {
      return;
    }
    final hit = HitTestResult();
    WidgetsBinding.instance.hitTestInView(hit, event.position, event.viewId);
    var inside = false;
    for (final entry in hit.path) {
      if (entry.target case RenderMetaData(:final metaData)) {
        if (metaData is RawMenuCommand && metaData.owner == this) {
          _pressUsed = true;
          metaData.choose();
          return;
        }
        inside = inside || metaData == this;
      }
    }
    if (inside) return;
    _pressUsed = true;
    _leave();
  }

  void _sync() {
    final n = widget.menus.length;
    while (_menus.length < n) {
      _menus.add(MenuController());
      _nodes.add(FocusNode(debugLabel: 'RawMenuBar ${_nodes.length}'));
    }
    while (_menus.length > n) {
      _menus.removeLast();
      _nodes.removeLast().dispose();
    }
    if (_current >= n) _current = n == 0 ? 0 : n - 1;
    if ((_openIndex ?? -1) >= n) _openIndex = null;
    for (var i = 0; i < n; i++) {
      _nodes[i].skipTraversal = i != _current;
    }
  }

  int _wrap(int i) => i % widget.menus.length;

  // Leaving the title and its panels clears their pointer highlight. The menu
  // stays expanded, ready for a key or for the pointer to return.
  void _highlightTitle(int i, bool show) {
    if (_openIndex != i || _showOpenTitle == show) return;
    setState(() => _showOpenTitle = show);
  }

  // Moves to top item [i]; [open] opens its menu once focus is on it, so
  // the menu gives focus back there when it closes.
  void _goTo(int i, {required bool open}) {
    final was = _openIndex;
    if (was != null && was != i) _menus[was].close();
    setState(() => _current = i);
    _nodes[i].requestFocus();
    if (open && _openIndex != i) {
      // The focus change applies in a microtask queued before this one.
      scheduleMicrotask(() {
        if (mounted && _current == i && i < _menus.length) _menus[i].open();
      });
    }
  }

  KeyEventResult _barKey(int i, FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    if (isShortcutHeld) return KeyEventResult.ignored;
    if (_hears && _nodes[i].hasPrimaryFocus && event is KeyDownEvent) {
      if (accessKeyIndex(widget.menus, event) case final at when at >= 0) {
        _goTo(at, open: true);
        return KeyEventResult.handled;
      }
      if (_before != null && event.logicalKey == LogicalKeyboardKey.escape) {
        _leave();
        return KeyEventResult.handled;
      }
    }
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final key = event.logicalKey;
    final next = rtl
        ? LogicalKeyboardKey.arrowLeft
        : LogicalKeyboardKey.arrowRight;
    final back = rtl
        ? LogicalKeyboardKey.arrowRight
        : LogicalKeyboardKey.arrowLeft;
    final inMenu = !_nodes[i].hasPrimaryFocus;
    if (key == next) {
      _goTo(_wrap(i + 1), open: inMenu);
    } else if (key == back) {
      _goTo(_wrap(i - 1), open: inMenu);
    } else if (!inMenu &&
        (key == LogicalKeyboardKey.arrowDown ||
            key == LogicalKeyboardKey.arrowUp)) {
      _goTo(i, open: true);
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    _sync();
    final items = <Widget>[
      for (var i = 0; i < widget.menus.length; i++) _top(context, i),
    ];
    final label =
        widget.semanticLabel ??
        RawWidgetsLocalizations.of(context).menuBarLabel;
    final Widget bar = _AccessKeysShown(
      isShown: _showsKeys,
      child: RawMenuAnchorGroup(
        controller: _group,
        child: FocusTraversalGroup(
          policy: ReadingOrderTraversalPolicy(
            requestFocusCallback: FocusTraversalGroup.maybeOf(context)
                ?.requestFocusCallback,
          ),
          child: Focus(
            focusNode: _bar,
            includeSemantics: false,
            onFocusChange: (focused) {
              if (focused) return;
              _before = null;
              if (!HardwareKeyboard.instance.isAltPressed) _showKeys(false);
            },
            child: _marked(
              widget.barBuilder?.call(context, items) ??
                  Row(mainAxisSize: MainAxisSize.min, children: items),
            ),
          ),
        ),
      ),
    );
    return RawWebSemantics.inBrowser
        ? MenuNode(label: label, isBar: true, child: bar)
        : Semantics(
            container: true,
            explicitChildNodes: true,
            label: label,
            child: bar,
          );
  }

  // Marks [child] as a part of the bar, for where the mouse is let go.
  Widget _marked(Widget child) =>
      widget.openOnPress ? MetaData(metaData: this, child: child) : child;

  Widget _top(BuildContext context, int i) {
    final entry = widget.menus[i];
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      onKeyEvent: (node, event) => _barKey(i, node, event),
      child: RawPopover(
        placement: widget.placement,
        motion: widget.motion,
        closeMotion: widget.closeMotion,
        consumeOutsideTaps: widget.consumeOutsideTaps,
        controller: _menus[i],
        trigger: RawPopoverTrigger.manual,
        arrowKeyNavigation: true,
        semanticLabel: entry.label,
        onOpenChanged: (open) {
          if (open) {
            _openIndex = i;
            _showOpenTitle = true;
          } else if (_openIndex == i) {
            _openIndex = null;
          }
        },
        anchorBuilder: (context, anchor) {
          Widget name = RawButton(
            focusNode: _nodes[i],
            onPressed: entry.enabled
                ? () {
                    if (_pressUsed) return;
                    setState(() => _current = i);
                    anchor.isOpen && _before != null
                        ? _leave()
                        : anchor.toggle();
                  }
                : null,
            mouseCursor: widget.mouseCursor,
            selected: anchor.isOpen && _showOpenTitle,
            expanded: anchor.isOpen,
            semanticLabel: entry.label,
            excludeSemantics: true,
            builder: (context, states, _) =>
                widget.itemBuilder(context, entry, RawMenuLevel.bar, states),
          );
          if (widget.openOnPress) {
            name = Listener(
              onPointerDown: (event) => _pressed(i, event),
              onPointerUp: _released,
              child: name,
            );
          }
          return MouseRegion(
            onEnter: (_) {
              final open = _openIndex;
              _highlightTitle(i, true);
              if (entry.enabled && open != null && open != i) {
                _goTo(i, open: true);
              }
            },
            onExit: (_) => _highlightTitle(i, false),
            child: name,
          );
        },
        overlayBuilder: (context, info) => RawMenuItems(
          info: info,
          entries: entry.children ?? const [],
          root: _menus[i],
          closeRoot: () => _before == null ? _menus[i].close() : _leave(),
          painters: RawMenuPainters(
            usesAccessKeys: widget.usesAccessKeys,
            submenuDelay: widget.submenuDelay,
            owner: widget.openOnPress ? this : null,
            itemBuilder: widget.itemBuilder,
            surfaceBuilder: (context, info, items) => MouseRegion(
              onEnter: (_) => _highlightTitle(i, true),
              onExit: (_) => _highlightTitle(i, false),
              child: _marked(widget.surfaceBuilder(context, info, items)),
            ),
            onKeyNavigation: () => _highlightTitle(i, true),
            mouseCursor: widget.mouseCursor,
            dividerBuilder: widget.dividerBuilder,
            highlightFollowsPointer: widget.highlightFollowsPointer,
            motion: widget.motion,
            closeMotion: widget.closeMotion,
            margin: widget.placement.margin,
          ),
        ),
      ),
    );
  }
}

/// Tells the items of a menu bar and of its menus whether to show their letters.
class _AccessKeysShown extends InheritedWidget {
  const _AccessKeysShown({required this.isShown, required super.child});

  final bool isShown;

  @override
  bool updateShouldNotify(_AccessKeysShown old) => isShown != old.isShown;
}
