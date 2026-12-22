import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind, kPrimaryButton;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart'
    show
        RawMotion,
        RawPopover,
        RawPopoverPlacement,
        RawPopoverTapRegion,
        RawPopoverTrigger;

import 'bar.dart' show glassScreenText;
import 'check_mark.dart';
import 'desk_menu.dart';
import 'float.dart'
    show MenuChevron, MenuLine, menuPad, menuRed, menuUp, tallestMenu;
import 'glass.dart';
import 'laws.dart';
import 'menu_item.dart';
import 'resize.dart';
import 'rows.dart';
import 'submenu.dart';
import 'tone.dart' show ColourOnGlass, GlassTextTone, glassTextStyle;
import 'tones.dart';
import 'unfold.dart';
import 'web_focus.dart';

/// A button of glass that opens a menu out of itself, and takes it back in.
///
/// A tap opens it, and so does a finger that rests on the button, which can then slide on to a row and choose it by letting go. The arrows,
/// Home and End go through the rows, Enter chooses, Escape closes; a screen reader hears a menu named [semanticLabel]. On a wide screen it has
/// the sizes of an iPad's. What it offers stays as it was while it closes. Needs a [GlassScope] and an [Overlay] above it.
///
/// On macOS, Windows and Linux a click, the keyboard and a screen reader open a desktop's menu instead, under the button as a Mac's pop-up
/// does: rows 24 high in 13-point words, a check column for [GlassMenuItem.checked], a shortcut column for [GlassMenuItem.shortcut] and the
/// row under the pointer or the arrows in an accent capsule; see [GlassContextMenu]. A finger or a pen gets the glass that unfolds.
///
/// ```dart
/// GlassMenu(
///   semanticLabel: 'More',
///   items: [GlassMenuItem(label: 'Share', icon: const Icon(Symbols.share), onSelected: share)],
///   child: const SizedBox.square(dimension: 48, child: Icon(Symbols.more_horiz)),
/// )
/// ```
class GlassMenu extends StatefulWidget {
  /// Creates it. The button is as large as [child].
  const GlassMenu({
    super.key,
    required this.items,
    this.kind = GlassKind.regular,
    this.shape = const GlassShape.capsule(),
    this.brightness,
    this.semanticLabel,
    @internal this.button = true,
    @internal this.glass = true,
    @internal this.below,
    required this.child,
  });

  /// The rows.
  final List<GlassMenuItem> items;

  /// Regular or clear glass for the button. The menu is regular glass, so that it can be read over any page.
  final GlassKind kind;

  /// The outline of the button.
  final GlassShape shape;

  /// Light or dark; the platform's when null.
  final Brightness? brightness;

  /// What a screen reader calls the button and the menu.
  final String? semanticLabel;

  /// Whether the glass is the button that opens the menu. Off, buttons in [child] act on their own and one of them opens it with
  /// [GlassUnfold.ask], as the arrow of a split button does; see [GlassUnfold.button].
  @internal
  final bool button;

  /// Whether the button is glass. Off, [child] lies on the page, as a `.menu` Picker's words do in a page's content, fainter while held, and
  /// the menu grows out of it; keep the glass for toolbars and over photos.
  @internal
  final bool glass;

  /// Where set, the menu opens under its button, its top this many points under the button's middle, where there is room for it there.
  /// Null: over the button. See [GlassUnfold.below].
  @internal
  final double? below;

  /// What is on the button.
  final Widget child;

  @override
  State<GlassMenu> createState() => _GlassMenuState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty('items', items.map((item) => item.label)))
      ..add(EnumProperty('kind', kind))
      ..add(FlagProperty('glass', value: glass, ifFalse: 'bare words'))
      ..add(DoubleProperty('below', below, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

class _GlassMenuState extends State<GlassMenu> with ClosesOnResize {
  bool _open = false;
  late List<GlassMenuItem> _items = widget.items; // as they were when it opened
  final _desk = MenuController();
  PointerDeviceKind? _kind; // what last pressed on it, until it asks to open
  DeskAnchor? _deskAt;
  bool _deskKeys = false;
  // A mouse's press that opened a desktop's menu, while it is down: where it pressed, and whether it has moved on from there.
  final _held = DeskHeld();
  Offset? _heldAt;
  bool _heldMoved = false;
  final _chosen = GlobalKey(); // the row checked first
  // The submenu that lies over the menu, the row that opened it, and where on the overlay both are.
  final _over = OverlayPortalController(debugLabel: 'GlassMenu submenu');
  final _panel = GlobalKey(debugLabel: 'GlassMenu rows');
  final _subRows = <GlassMenuItem, GlobalKey>{};
  final _subKeys = FocusNode(
    debugLabel: 'GlassMenu submenu',
    skipTraversal: true,
  );
  GlassMenuItem? _sub;
  FocusNode?
  _subAsker; // the row's, where a key opened it, which gets the focus back
  Rect _subFrom = Rect.zero;
  double _subTop = 0;

  static const _ink = Tones(
    Color(0xFF000000),
    Color(0xFFFFFFFF),
    Color(0xFF000000),
    Color(0xFFFFFFFF),
  );

  void _set(bool open) {
    final kind = _kind;
    _kind = null;
    // Open already, from the press of the click that asks.
    if (open && _deskAt != null) return;
    if (open && !_open && deskMenuFor(context, kind)) {
      return _openDesk(keys: kind == null);
    }
    if (open == _open) return;
    setState(() {
      _open = open;
      _sub = null;
      if (open) _items = widget.items;
    });
  }

  // Lays a row's own rows over the menu, their heading over that row. The keyboard goes with it.
  void _openSub(GlassMenuItem item) {
    final overlay = Overlay.of(context).context.findRenderObject(),
        key = _subRows[item],
        row = key?.currentContext?.findRenderObject(),
        panel = _panel.currentContext?.findRenderObject(),
        focus = FocusManager.instance.primaryFocus;
    if (overlay is! RenderBox || row is! RenderBox || panel is! RenderBox) {
      return;
    }
    setState(() {
      _sub = item;
      _subAsker =
          focus?.context?.findAncestorWidgetOfExactType<GlassRow>()?.key == key
          ? focus
          : null;
      _subFrom =
          panel.localToGlobal(Offset.zero, ancestor: overlay) & panel.size;
      _subTop = row.localToGlobal(Offset.zero, ancestor: overlay).dy;
    });
    _over.show();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _sub != item) return;
      final first = _subAsker == null
          ? null
          : _subKeys.traversalDescendants.firstOrNull;
      (first ?? _subKeys).requestFocus();
    });
  }

  void _shutSub() {
    final asker = _subAsker;
    setState(() => _sub = null);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _open) asker?.requestFocus();
    });
  }

  Widget _row(
    BuildContext context,
    GlassMenuItem item, {
    required bool chosen,
    required bool wide,
    required double box,
    required bool checks,
    required double dark,
    required double strong,
    bool heading = false,
  }) {
    final more = item.items != null, does = item.onSelected;
    final act = heading
        ? _shutSub
        : more
        ? () => _openSub(item)
        : does == null
        ? null
        : () {
            _set(false);
            does();
          };
    final color = item.destructive
            ? menuRed.at(dark, strong)
            : _ink.at(dark, strong),
        ink = act == null ? color.withValues(alpha: color.a * .3) : color;
    // A row that destroys something has its icon and label in red, their shade following the glass.
    Widget inked(Widget Function(Color ink) build) => item.destructive
        ? ColourOnGlass(
            colour: menuRed,
            opacity: act == null ? .3 : 1,
            builder: build,
          )
        : build(ink);
    // On iPhone a menu with rows that are on or off sets every row's words 33.3 points in, the check 12.3 in and 10.3 across, as measured.
    final mark = checks && !wide,
        k = MediaQuery.textScalerOf(context).scale(17) / 17,
        large = wide && _large(context);
    final content = ConstrainedBox(
      // A touch menu's rows grow with the words, about twice their line: 42, 50.3, 56.7, 67.3, 80, 96.7 and 126 points at iOS's large,
      // xxLarge, xxxLarge and accessibility 1, 2, 3 and 5 text.
      constraints: BoxConstraints(
        minHeight:
            (wide ? 38 : 1.6 + 40.4 * k) +
            (item.subtitle == null ? 0 : (wide ? 16 : 18) * k),
      ),
      child: Padding(
        padding: EdgeInsetsDirectional.only(
          start: mark ? 12.3 + 21 * k : 14,
          end: more ? 0 : 14,
        ),
        child: Row(
          spacing: wide ? 12 : 14,
          children: [
            // A wider menu with rows that are on or off keeps a column at their start for the check.
            if (checks && wide)
              SizedBox.square(
                dimension: box,
                child: item.checked == true
                    ? CustomPaint(
                        painter: CheckMarkPainter(
                          ink,
                          MediaQuery.textScalerOf(context)
                              .scale(wide ? 15 : 17),
                        ),
                      )
                    : null,
              ),
            // At accessibility sizes an iPad's menu shows its words alone.
            if (item.icon case final icon? when !large)
              inked(
                (ink) => IconTheme.merge(
                  data: IconThemeData(
                    size: wide ? 20 : 22,
                    color: ink,
                    applyTextScaling: true,
                  ),
                  child: SizedBox.square(
                    dimension: box,
                    child: Center(child: icon),
                  ),
                ),
              ),
            Expanded(
              child: Padding(
                // At accessibility sizes an iPad's rows keep about 10 points above and below their words for each 15 of the words' size (rows 61,
                // 72, 86.5, 127.5 and 174 at accessibility 1, 2, 3 and 5).
                padding: EdgeInsets.symmetric(vertical: large ? 10 * k : 6),
                child: MenuWords(
                  label: item.label!,
                  subtitle: item.subtitle,
                  size: wide ? 15 : 17,
                  weight: heading ? FontWeight.w600 : null,
                  inked: inked,
                  grey: glassTextStyle(
                    GlassTextTone.secondary,
                    dark,
                    strong,
                    opacity: act == null ? .3 : 1,
                  ),
                ),
              ),
            ),
            if (more)
              SizedBox(
                width: 40,
                child: Center(
                  child: MenuChevron(
                    way: heading ? AxisDirection.down : AxisDirection.right,
                    color: ink,
                    height: 10 * k,
                    weight: 1.7,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
    return GlassRow(
      key: chosen
          ? _chosen
          : more && !heading
          ? _subRows.putIfAbsent(item, GlobalKey.new)
          : null,
      onTap: act,
      child: MenuCheck(
        checked: item.checked,
        marks: mark,
        ink: ink,
        child: content,
      ),
    );
  }

  void _openDesk({required bool keys}) {
    final overlay = Overlay.of(context).context.findRenderObject(),
        box = context.findRenderObject();
    if (overlay is! RenderBox || box is! RenderBox || !box.hasSize) return;
    setState(() {
      _items = widget.items;
      _deskKeys = keys;
      _deskAt = DeskAnchor.below(
        box.localToGlobal(Offset.zero, ancestor: overlay) & box.size,
      );
    });
    _desk.open();
  }

  @override
  void closeForResize() => _closeDesk();

  void _closeDesk() {
    if (_deskAt == null) return;
    _desk.close();
    setState(() => _deskAt = null);
    settleFocus(alive: () => mounted && !_open && _deskAt == null);
  }

  // A mouse's press on a desktop opens the desktop's menu at once, as a Mac's pop-up button does: held and moved on to a row, letting go
  // there chooses it; let go where it pressed, as a click, the menu stays.
  void _down(PointerDownEvent e) {
    _kind = e.kind;
    if (!widget.button ||
        widget.items.isEmpty ||
        _deskAt != null ||
        e.buttons != kPrimaryButton ||
        !deskMenuFor(context, e.kind)) {
      return;
    }
    _heldAt = e.position;
    _heldMoved = false;
    _openDesk(keys: false);
  }

  @override
  void dispose() {
    _held.dispose();
    _subKeys.dispose();
    super.dispose();
  }

  // A pointer's press is told before the button asks to open: a mouse or a trackpad on a desktop gets a desktop's menu.
  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).shortestSide >= 600;
    return RawPopover(
      controller: _desk,
      trigger: RawPopoverTrigger.manual,
      blockSemantics: true,
      consumeOutsideTaps: true,
      motion: RawMotion.none,
      placement: const RawPopoverPlacement(
        matchAnchorWidth: false,
        margin: 0,
        flip: false,
      ),
      positionDelegate: (c) => c.bounds.topLeft,
      onOpenChangeRequested: (request) {
        if (!request.open) _closeDesk();
        return false;
      },
      // Closed by the popover itself, as when a route covers it.
      onOpenChanged: (on) {
        if (!on && _deskAt != null) setState(() => _deskAt = null);
      },
      overlayBuilder: (context, _) => _deskAt == null
          ? const SizedBox.shrink()
          : deskStage(
              context,
              // The app's size of text, not the cap of a bar the button is on.
              MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: glassScreenText(context)),
                child: DeskMenu(
                  items: _items,
                  anchor: _deskAt!,
                  onClose: _closeDesk,
                  brightness: widget.brightness,
                  label: widget.semanticLabel,
                  keys: _deskKeys,
                  held: _held,
                ),
              ),
            ),
      anchorBuilder: (context, _) => Listener(
        onPointerDown: _down,
        onPointerMove: (e) {
          if (_heldAt case final at? when (e.position - at).distance > 4) {
            _heldMoved = true;
          }
        },
        onPointerUp: (_) {
          if (_heldAt == null) return;
          _heldAt = null;
          _held.lift(moved: _heldMoved);
        },
        onPointerCancel: (_) => _heldAt = null,
        child: _unfold(context, wide),
      ),
    );
  }

  Widget _unfold(BuildContext context, bool wide) {
    return GlassUnfold(
      open: _open,
      onOpenChanged: widget.items.isEmpty ? null : _set,
      // What has to be read lies on regular glass, whatever the button is made of.
      kind: _open ? GlassKind.regular : widget.kind,
      shape: widget.shape,
      brightness: widget.brightness,
      // 16 from a phone's sides, 8 from an iPad's (Passwords' More… menu 8 from the window's edge, level with the key's top).
      margin: wide ? 8 : 16,
      openShape: GlassShape.rounded(wide ? 28 : 34),
      semanticLabel: widget.semanticLabel,
      button: widget.button,
      bare: !widget.glass,
      below: widget.below,
      back: _sub != null,
      content: (context) => TonesChange(
        brightness: widget.brightness,
        // A touch menu 250 points wide, wider as its words grow; at accessibility text sizes as wide as the screen's margins allow, its words
        // wrapping only past that (250 up to xxxLarge, 358 on a screen of 390 from accessibility 1 on).
        builder: (context, dark, strong) => ConstrainedBox(
          constraints: wide
              ? BoxConstraints.tightFor(width: _large(context) ? 343 : 224)
              : BoxConstraints(
                  minWidth:
                      MediaQuery.textScalerOf(context).scale(17) / 17 > 1.5
                      ? MediaQuery.sizeOf(context).width - 32
                      : 250,
                ),
          child: wide
              ? _menuBody(context, wide, dark, strong)
              : IntrinsicWidth(child: _menuBody(context, wide, dark, strong)),
        ),
      ),
      child: widget.child,
    );
  }

  // Accessibility text: an iPad's menu is then 343 points wide and its rows show their words alone, wrapping, with no icon
  // (Passwords' and Files' More menus 224 wide up to xxxLarge, 343 from accessibility 1 on).
  static bool _large(BuildContext context) =>
      MediaQuery.textScalerOf(context).scale(17) / 17 > 1.5;

  Widget _menuBody(
    BuildContext context,
    bool wide,
    double dark,
    double strong,
  ) {
    final sub = _sub;
    return OverlayPortal(
      controller: _over,
      overlayChildBuilder: (context) => Submenu(
        item: sub,
        builder: (context, sub) => _subMenu(context, sub, wide, dark, strong),
      ),
      // Under a submenu the rows grey, and a tap on them puts it away.
      child: GestureDetector(
        key: _panel,
        excludeFromSemantics: true,
        onTap: sub == null ? null : _shutSub,
        child: AbsorbPointer(
          absorbing: sub != null,
          child: ExcludeFocus(
            excluding: sub != null,
            child: AnimatedOpacity(
              opacity: sub == null ? 1 : .4,
              duration: const Duration(milliseconds: 150),
              child: _MenuScroll(
                padding: wide ? 8 : menuPad,
                chosen: _chosen,
                child: _rows(context, _items, wide, dark, strong),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _rows(
    BuildContext context,
    List<GlassMenuItem> items,
    bool wide,
    double dark,
    double strong, {
    GlassMenuItem? heading,
  }) {
    final line = MenuLine(ink: _ink.at(dark, strong)),
        first = items.indexWhere((item) => item.checked == true),
        checks = items.any((item) => item.checked != null);
    Widget row(GlassMenuItem item, {bool chosen = false}) => _row(
      context,
      item,
      chosen: chosen,
      wide: wide,
      box: MediaQuery.textScalerOf(context).scale(wide ? 22 : 24),
      checks: checks,
      dark: dark,
      strong: strong,
      heading: item == heading,
    );
    return GlassRows(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (heading != null) ...[row(heading), line],
          for (final (i, item) in items.indexed)
            item.label == null
                ? line
                : row(item, chosen: heading == null && i == first),
        ],
      ),
    );
  }

  // A row's own rows on glass of their own, as wide as the menu, their heading over the row, as in [GlassContextMenu].
  Widget _subMenu(
    BuildContext context,
    GlassMenuItem sub,
    bool wide,
    double dark,
    double strong,
  ) {
    final pad = wide ? 8.0 : menuPad;
    return CustomSingleChildLayout(
      delegate: _OverRow(
        menu: _subFrom,
        top: _subTop - menuUp(_subTop - _subFrom.top) - pad,
        room: (wide ? 8.0 : 16.0),
        safe: MediaQuery.paddingOf(context),
      ),
      // Of the menu, so that a tap on it isn't one beside it.
      child: RawPopoverTapRegion(
        child: Glass(
          shape: GlassShape.rounded(wide ? 28 : 34),
          brightness: widget.brightness,
          child: RowsScope(
            opened: context
                .dependOnInheritedWidgetOfExactType<RowsScope>()!
                .opened,
            label: sub.label,
            child: Focus(
              focusNode: _subKeys,
              includeSemantics: false,
              child: SubmenuRows(
                heading:
                    MediaQuery.textScalerOf(context).scale(17) / 17 * 42 +
                    2 * pad,
                child: SingleChildScrollView(
                  primary: false,
                  padding: EdgeInsets.all(pad),
                  child: _rows(
                    context,
                    sub.items!,
                    wide,
                    dark,
                    strong,
                    heading: sub,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// A submenu's glass: as wide as the menu and at its side, its heading over the row that opened it, moved to where all of it shows.
class _OverRow extends SingleChildLayoutDelegate {
  const _OverRow({
    required this.menu,
    required this.top,
    required this.room,
    required this.safe,
  });

  final Rect menu;
  final double top, room;
  final EdgeInsets safe;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints box) => BoxConstraints(
    minWidth: menu.width,
    maxWidth: menu.width,
    maxHeight: math.max(0, box.maxHeight - safe.vertical - 2 * room),
  );

  @override
  Offset getPositionForChild(Size size, Size child) {
    final least = safe.top + room;
    return Offset(
      menu.left,
      top.clamp(
        least,
        math.max(least, size.height - safe.bottom - room - child.height),
      ),
    );
  }

  @override
  bool shouldRelayout(_OverRow old) =>
      menu != old.menu ||
      top != old.top ||
      room != old.room ||
      safe != old.safe;
}

/// A touch menu's row that is on or off, as an iPhone's: its check 12.3 points from its start and 10.3 across where it [marks], and a screen
/// reader hears whether it is [checked].
class MenuCheck extends StatelessWidget {
  /// Creates it.
  const MenuCheck({
    super.key,
    required this.checked,
    required this.marks,
    required this.ink,
    required this.child,
  });

  /// Whether it is on; null for a row that doesn't toggle.
  final bool? checked;

  /// Whether the check is drawn here, in the room the menu leaves for it.
  final bool marks;

  /// The check's ink.
  final Color ink;

  /// The rest of the row.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (checked == null && !marks) return child;
    final scaler = MediaQuery.textScalerOf(context);
    return Semantics(
      checked: checked,
      child: !marks
          ? child
          : Stack(
              children: [
                child,
                if (checked == true)
                  PositionedDirectional(
                    start: 12.3,
                    top: 0,
                    bottom: 0,
                    width: 10.3 * scaler.scale(17) / 17,
                    child: CustomPaint(
                      painter: CheckMarkPainter(ink, scaler.scale(12.2)),
                    ),
                  ),
              ],
            ),
    );
  }
}

/// The words of a touch menu's row: its [label], and under it its [subtitle] in 13 points, its baseline 18.5 under the label's (the label
/// where it is in a row without one), heard as one: "Filters, 3 on".
class MenuWords extends StatelessWidget {
  /// Creates it.
  const MenuWords({
    super.key,
    required this.label,
    this.subtitle,
    this.size = 17,
    this.weight,
    required this.inked,
    this.grey,
  });

  /// What the row says.
  final String label;

  /// The second line.
  final String? subtitle;

  /// The label's size and weight.
  final double size;

  /// See [size].
  final FontWeight? weight;

  /// Gives the label its ink.
  final Widget Function(Widget Function(Color ink) build) inked;

  /// The secondary tone on this glass, for the [subtitle].
  final TextStyle? grey;

  @override
  Widget build(BuildContext context) {
    final label = inked(
      (ink) => Text(
        this.label,
        style: TextStyle(
          fontSize: size,
          color: ink,
          fontWeight: weight,
          decoration: TextDecoration.none,
        ),
      ),
    );
    final subtitle = this.subtitle;
    if (subtitle == null) return label;
    return Semantics(
      label: '${this.label}, $subtitle',
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            label,
            Padding(
              padding: EdgeInsets.only(
                top: 4.4 * MediaQuery.textScalerOf(context).scale(17) / 17,
              ),
              child: Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 13,
                  height: 1,
                  decoration: TextDecoration.none,
                ).merge(grey),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// The rows, which scroll where there are more than fit, as Apple's do: opened with the one chosen in the middle.
class _MenuScroll extends StatefulWidget {
  const _MenuScroll({
    required this.padding,
    required this.chosen,
    required this.child,
  });

  final double padding;
  final GlobalKey chosen;
  final Widget child;

  @override
  State<_MenuScroll> createState() => _MenuScrollState();
}

class _MenuScrollState extends State<_MenuScroll> {
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    // Before anything of the menu shows: it is laid out a moment before the glass comes.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final row = widget.chosen.currentContext?.findRenderObject();
      if (!mounted || row == null || !_scroll.hasClients) return;
      if (_scroll.position.maxScrollExtent > 0) {
        _scroll.position.ensureVisible(row, alignment: .5);
      }
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxHeight: tallestMenu),
    child: SingleChildScrollView(
      controller: _scroll,
      padding: EdgeInsets.all(widget.padding),
      child: widget.child,
    ),
  );
}
