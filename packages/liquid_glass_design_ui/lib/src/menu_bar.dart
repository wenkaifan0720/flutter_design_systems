import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/gestures.dart' show GestureBinding, kPrimaryButton;
import 'package:flutter/rendering.dart' show SemanticsRole;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart'
    show
        RawMotion,
        RawPlatformScope,
        RawPopover,
        RawPopoverPlacement,
        RawPopoverTrigger,
        RawTypedLetters,
        RawWidgetsLocalizations;

import 'desk_menu.dart';
import 'menu_item.dart';
import 'over_all.dart';
import 'reader.dart';
import 'resize.dart';
import 'sizes.dart' show macLineHeight;
import 'tones.dart';

// Apple's menu bar, measured on a Mac: a strip 30 high with no plate of its own; titles in 13-point words about 22 apart, the first
// at 21; the open title in a capsule 24 high, 3 from the strip's top and 15 wider than its words each side; its menu's leading side 17
// before the title's words, so that the rows' words stand under them, and 1 under the strip.
const double _high = 30,
    _slot = 11,
    _first = 10,
    _capsuleSide = 15,
    _capsuleHigh = 24,
    _capsuleTop = 3,
    _menuIn = 17,
    _menuGap = 1;
const _ink = Tones(
  Color(0xFF000000),
  Color(0xFFFFFFFF),
  Color(0xFF000000),
  Color(0xFFFFFFFF),
);

/// An app's menus in a menu bar: on macOS the system's own bar at the top of the screen, elsewhere a bar of their titles along the top of
/// [child].
///
/// [menus] is one model for both: each a [GlassMenuItem.submenu], its rows [GlassMenuItem]s with their [GlassMenuItem.shortcut]s,
/// submenus and dividers. On macOS (not on the web) it hands them to the system through Flutter's [PlatformMenuBar], under an app menu of
/// its own (About, Services, Hide, Quit) named [appName]; the system draws them and runs their shortcuts; Flutter's system menus have no
/// checks and no rows that change, so a [GlassMenuItem.checked], a [GlassMenuItem.mixed] and a [GlassMenuItem.alternate] aren't shown there, though that one's shortcut
/// works, [GlassMenuItem.icons] and a [GlassMenuItem.heading] are rows, and every row closes its menu. Elsewhere it draws the bar in the window, 30 high and with no plate of its own,
/// over [child]: a click on a title opens its menu under it (a desktop's menu, as a [GlassContextMenu] shows on a desktop), the pointer
/// going across the titles opens theirs, and a click on the open title or beside the menu closes it. F10 or Control+F2, and on Windows and
/// Linux Alt by itself, takes the keyboard to the first title; the arrows go across the titles and into a menu, the arrows across go on to the next menu from inside one, typed
/// letters go to a title or a row, Return or Space chooses, and Escape goes back. The rows' shortcuts work while the window has the keys.
///
/// ```dart
/// GlassMenuBar(
///   appName: 'Photos',
///   menus: [
///     GlassMenuItem.submenu(label: 'File', items: [
///       GlassMenuItem(label: 'New Album', shortcut: const SingleActivator(LogicalKeyboardKey.keyN, meta: true), onPressed: newAlbum),
///       const GlassMenuItem.divider(),
///       GlassMenuItem(label: 'Close Window', shortcut: const SingleActivator(LogicalKeyboardKey.keyW, meta: true), onPressed: close),
///     ]),
///     GlassMenuItem.submenu(label: 'View', items: [
///       GlassMenuItem(label: 'Show Grid', checked: grid, onPressed: toggleGrid),
///     ]),
///   ],
///   child: const PhotosPage(),
/// )
/// ```
///
/// {@category Overlays}
class GlassMenuBar extends StatefulWidget {
  /// A bar of [menus] over [child].
  const GlassMenuBar({
    super.key,
    required this.menus,
    required this.child,
    this.appName,
    this.brightness,
    this.semanticLabel,
  });

  /// The menus, each a [GlassMenuItem.submenu]: its label is the title on the bar, its items the rows.
  final List<GlassMenuItem> menus;

  /// What the bar stands over: the app's page.
  final Widget child;

  /// The name on macOS's app menu, which macOS shows as the app's own name; null: none given.
  final String? appName;

  /// Light or dark, for the bar drawn in the window and its menus; null: the platform's.
  final Brightness? brightness;

  /// What a screen reader calls the bar drawn in the window; null: the platform's word for a menu bar.
  final String? semanticLabel;

  /// Whether the bar at [context] is the system's: on macOS, not on the web.
  static bool isNativeAt(BuildContext context) =>
      !kIsWeb && RawPlatformScope.of(context) == TargetPlatform.macOS;

  @override
  State<GlassMenuBar> createState() => _GlassMenuBarState();
}

class _GlassMenuBarState extends State<GlassMenuBar> with ClosesOnResize {
  final _popover = MenuController();
  final _bar = GlobalKey();
  final List<GlobalKey> _words = [];
  final List<FocusNode> _nodes = [];
  int? _open, _lit; // the title whose menu is open; the title the keys are on
  bool _keys = false; // whether the keys opened the menu
  FocusNode? _back; // what had the keys before the bar
  final RawTypedLetters _letters = RawTypedLetters();
  bool _altAlone = false; // whether Alt went down and nothing since

  List<GlassMenuItem> get _menus => [
    for (final m in widget.menus)
      if (m.opens) m,
  ];

  void _sync() {
    final n = _menus.length;
    while (_nodes.length < n) {
      _nodes.add(
        FocusNode(debugLabel: 'GlassMenuBar title', skipTraversal: true),
      );
      _words.add(GlobalKey());
    }
    while (_nodes.length > n) {
      _nodes.removeLast().dispose();
      _words.removeLast();
    }
    if ((_open ?? -1) >= n) _open = null;
    if ((_lit ?? -1) >= n) _lit = null;
  }

  @override
  void initState() {
    super.initState();
    FocusManager.instance
      ..addEarlyKeyEventHandler(_watchAlt)
      ..addLateKeyEventHandler(_alt);
    GestureBinding.instance.pointerRouter.addGlobalRoute(_pointer);
  }

  @override
  void dispose() {
    FocusManager.instance
      ..removeEarlyKeyEventHandler(_watchAlt)
      ..removeLateKeyEventHandler(_alt);
    GestureBinding.instance.pointerRouter.removeGlobalRoute(_pointer);
    _letters.dispose();
    for (final n in _nodes) {
      n.dispose();
    }
    super.dispose();
  }

  int _wrap(int i) => (i % _menus.length + _menus.length) % _menus.length;

  // Where title [i]'s menu drops, in the overlay's coordinates: its leading side 17 before the title's words, 1 under the bar.
  DeskAnchor? _anchor(int i) {
    final overlay = overlayOver(context).context.findRenderObject(),
        words = _words[i].currentContext?.findRenderObject();
    final bar = _bar.currentContext?.findRenderObject();
    if (overlay is! RenderBox || words is! RenderBox || bar is! RenderBox) {
      return null;
    }
    final at = words.localToGlobal(Offset.zero, ancestor: overlay) & words.size;
    final bottom = bar
        .localToGlobal(Offset(0, bar.size.height), ancestor: overlay)
        .dy;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return DeskAnchor.drop(
      Offset(rtl ? at.right + _menuIn : at.left - _menuIn, bottom + _menuGap),
    );
  }

  Rect? _hole() {
    final overlay = overlayOver(context).context.findRenderObject(),
        bar = _bar.currentContext?.findRenderObject();
    if (overlay is! RenderBox || bar is! RenderBox) return null;
    return bar.localToGlobal(Offset.zero, ancestor: overlay) & bar.size;
  }

  void _show(int i, {required bool keys}) {
    _back ??= FocusManager.instance.primaryFocus;
    setState(() {
      _open = i;
      _lit = null;
      _keys = keys;
    });
    if (!_popover.isOpen) _popover.open();
  }

  @override
  void closeForResize() => _close();

  // Closes the menu; the keys go back where they were before the bar.
  void _close() {
    if (_open == null) return;
    _popover.close();
    setState(() => _open = null);
    _leave();
  }

  void _leave() {
    final back = _back;
    _back = null;
    if (back != null && back.context != null && back.canRequestFocus) {
      back.requestFocus();
    } else {
      for (final n in _nodes) {
        if (n.hasFocus) n.unfocus();
      }
    }
  }

  void _pointer(PointerEvent event) {
    if (event is PointerDownEvent) _altAlone = false;
  }

  static bool _isAlt(KeyEvent event) =>
      event.logicalKey == LogicalKeyboardKey.altLeft ||
      event.logicalKey == LogicalKeyboardKey.altRight;

  // Sees each key before the page does, and leaves it to the page.
  KeyEventResult _watchAlt(KeyEvent event) {
    if (event is KeyDownEvent) {
      _altAlone =
          _isAlt(event) &&
          HardwareKeyboard.instance.logicalKeysPressed.length == 1;
    } else if (!_isAlt(event) || event.synthesized) {
      _altAlone = false;
    }
    return KeyEventResult.ignored;
  }

  // Alt by itself, let go: on Windows and Linux it takes the keys to the bar and back. In an open menu it shows the rows' alternates.
  KeyEventResult _alt(KeyEvent event) {
    if (!_altAlone ||
        event is! KeyUpEvent ||
        !_isAlt(event) ||
        _open != null ||
        ModalRoute.isCurrentOf(context) == false) {
      return KeyEventResult.ignored;
    }
    switch (RawPlatformScope.of(context)) {
      case TargetPlatform.windows || TargetPlatform.linux:
        _altAlone = false;
        _nodes.any((node) => node.hasFocus) ? _leave() : _enter();
        return KeyEventResult.handled;
      case _:
        return KeyEventResult.ignored;
    }
  }

  // F10 or Control+F2: the keys to the first title.
  void _enter() {
    if (_menus.isEmpty) return;
    _back ??= FocusManager.instance.primaryFocus;
    _nodes.first.requestFocus();
  }

  KeyEventResult _titleKey(int i, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final key = event.logicalKey,
        rtl = Directionality.of(context) == TextDirection.rtl;
    final forward = rtl
            ? LogicalKeyboardKey.arrowLeft
            : LogicalKeyboardKey.arrowRight,
        back = rtl
            ? LogicalKeyboardKey.arrowRight
            : LogicalKeyboardKey.arrowLeft;
    if (key == forward || key == back) {
      _nodes[_wrap(i + (key == forward ? 1 : -1))].requestFocus();
    } else if (key == LogicalKeyboardKey.arrowDown ||
        key == LogicalKeyboardKey.arrowUp ||
        key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.numpadEnter ||
        key == LogicalKeyboardKey.space) {
      _show(i, keys: true);
    } else if (key == LogicalKeyboardKey.escape) {
      _leave();
    } else if (RawTypedLetters.letterOf(event) case final letter?) {
      final to = _letters.next(letter, [
        for (final menu in _menus) menu.label,
      ], i);
      if (to != null) _nodes[to].requestFocus();
    } else if (key != LogicalKeyboardKey.tab) {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  // A press on title [i]: its menu opens, or closes when it is the open one. Told on the press, as a Mac does, before the overlay hears it.
  void _press(int i) => _open == i ? _close() : _show(i, keys: false);

  // The rows' shortcuts, while the window has the keys: the system runs them on macOS.
  // It knows nothing of their alternates, whose shortcuts are run here there too.
  Map<ShortcutActivator, VoidCallback> _bindings({bool native = false}) {
    final out = <ShortcutActivator, VoidCallback>{
      if (!native) ...{
        const SingleActivator(LogicalKeyboardKey.f10): _enter,
        const SingleActivator(LogicalKeyboardKey.f2, control: true): _enter,
      },
    };
    void add(GlassMenuItem e) {
      if ((e.shortcut, e.onPressed) case (
        final ShortcutActivator s,
        final VoidCallback run,
      )) {
        out[s] = run;
      }
    }

    void walk(List<GlassMenuItem> items) {
      for (final e in items) {
        if (e.items case final more?) walk(more);
        if (!native) add(e);
        if (e.alternate case final other?) add(other);
      }
    }

    walk(_menus);
    return out;
  }

  List<PlatformMenuItem> _native() {
    List<PlatformMenuItem> rows(List<GlassMenuItem> items) {
      final out = <PlatformMenuItem>[];
      var group = <PlatformMenuItem>[];
      void flush() {
        if (group.isNotEmpty) out.add(PlatformMenuItemGroup(members: group));
        group = [];
      }

      // The system draws neither icons side by side nor a heading: they are rows, the heading one that does nothing.
      for (final e in menuLines(items, most: 0)) {
        if (e.isDivider) {
          flush();
        } else if (e.items case final more?) {
          group.add(PlatformMenu(label: e.label!, menus: rows(more)));
        } else {
          group.add(
            PlatformMenuItem(
              label: e.label!,
              shortcut: e.shortcut,
              onSelected: e.onPressed,
            ),
          );
        }
      }
      flush();
      return out;
    }

    PlatformMenuItem? given(PlatformProvidedMenuItemType type) =>
        PlatformProvidedMenuItem.hasMenu(type)
        ? PlatformProvidedMenuItem(type: type)
        : null;
    final app = [
      for (final types in const [
        [PlatformProvidedMenuItemType.about],
        [PlatformProvidedMenuItemType.servicesSubmenu],
        [
          PlatformProvidedMenuItemType.hide,
          PlatformProvidedMenuItemType.hideOtherApplications,
          PlatformProvidedMenuItemType.showAllApplications,
        ],
        [PlatformProvidedMenuItemType.quit],
      ])
        if ([for (final t in types) ?given(t)] case final members
            when members.isNotEmpty)
          PlatformMenuItemGroup(members: members),
    ];
    return [
      PlatformMenu(label: widget.appName ?? '', menus: app),
      for (final m in _menus)
        PlatformMenu(label: m.label!, menus: rows(m.items!)),
    ];
  }

  @override
  Widget build(BuildContext context) {
    if (GlassMenuBar.isNativeAt(context)) {
      return PlatformMenuBar(
        menus: _native(),
        child: CallbackShortcuts(
          bindings: _bindings(native: true),
          child: widget.child,
        ),
      );
    }
    _sync();
    final menus = _menus;
    return CallbackShortcuts(
      bindings: _bindings(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          RawPopover(
            controller: _popover,
            useRootOverlay: goesOver(context),
            trigger: RawPopoverTrigger.manual,
            blockSemantics: false,
            consumeOutsideTaps: false,
            motion: RawMotion.none,
            placement: const RawPopoverPlacement(
              matchAnchorWidth: false,
              margin: 0,
              flip: false,
            ),
            positionDelegate: (c) => c.bounds.topLeft,
            // The menu closes itself (a press beside it, Escape, a row chosen); a press on the titles reaches them through its hole.
            onOpenChangeRequested: (_) => false,
            // Closed by the popover itself, as when a route covers it.
            onOpenChanged: (on) {
              if (!on && _open != null) setState(() => _open = null);
            },
            overlayBuilder: (context, _) {
              final open = _open, anchor = open == null ? null : _anchor(open);
              if (open == null || anchor == null) {
                return const SizedBox.shrink();
              }
              return OverScreen(
                builder: (context) => deskStage(
                  context,
                  DeskMenu(
                    key: ValueKey(open),
                    items: menus[open].items!,
                    anchor: anchor,
                    onClose: _close,
                    brightness: widget.brightness,
                    label: menus[open].label,
                    keys: _keys,
                    hole: _hole(),
                    onAcross: (step) => _show(_wrap(open + step), keys: true),
                  ),
                ),
              );
            },
            anchorBuilder: (context, _) => _strip(context, menus),
          ),
          Expanded(child: widget.child),
        ],
      ),
    );
  }

  Widget _strip(BuildContext context, List<GlassMenuItem> menus) {
    return TonesChange(
      brightness: widget.brightness,
      builder: (context, dark, strong) {
        final ink = _ink.at(dark, strong);
        final style = DefaultTextStyle.of(context).style.merge(
          TextStyle(
            fontSize: 13,
            height: macLineHeight,
            leadingDistribution: TextLeadingDistribution.even,
            color: ink.withValues(alpha: .85),
            decoration: TextDecoration.none,
          ),
        );
        return Semantics(
          key: _bar,
          container: true,
          explicitChildNodes: true,
          role: SemanticsRole.menuBar,
          label:
              widget.semanticLabel ??
              RawWidgetsLocalizations.of(context).menuBarLabel,
          child: SizedBox(
            height: _high,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsetsDirectional.only(start: _first),
              child: Row(
                children: [
                  for (var i = 0; i < menus.length; i++)
                    _title(context, i, menus[i].label!, style, ink),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _title(
    BuildContext context,
    int i,
    String label,
    TextStyle style,
    Color ink,
  ) {
    final lit = _open == i || (_open == null && _lit == i);
    return Focus(
      focusNode: _nodes[i],
      onFocusChange: (on) =>
          setState(() => _lit = on ? i : (_lit == i ? null : _lit)),
      onKeyEvent: (_, event) => _titleKey(i, event),
      child: Semantics(
        role: SemanticsRole.menuItem,
        button: knowsFlagsAlone ? true : null,
        label: label,
        expanded: _open == i,
        onTap: () => _open == i ? _close() : _show(i, keys: true),
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          onEnter: (_) {
            if (_open != null && _open != i) _show(i, keys: false);
          },
          child: Listener(
            behavior: HitTestBehavior.opaque,
            onPointerDown: (e) {
              if (e.buttons == kPrimaryButton) _press(i);
            },
            child: SizedBox(
              height: _high,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  if (lit)
                    Positioned(
                      left: _slot - _capsuleSide,
                      right: _slot - _capsuleSide,
                      top: _capsuleTop,
                      height: _capsuleHigh,
                      child: DecoratedBox(
                        decoration: ShapeDecoration(
                          color: ink.withValues(alpha: .1),
                          shape: const StadiumBorder(),
                        ),
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: _slot),
                    child: Center(
                      widthFactor: 1,
                      child: ExcludeSemantics(
                        child: Text(
                          label,
                          key: _words[i],
                          style: style,
                          maxLines: 1,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
