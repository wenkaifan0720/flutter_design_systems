import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind, kPrimaryButton;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart'
    show
        RawMotion,
        RawPopover,
        RawPopoverPlacement,
        RawPopoverTapRegion,
        RawPopoverTrigger;

import 'bar.dart' show glassScreenText;
import 'change.dart' show GlassPanel;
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
/// The first of [items] is the row nearest the button, as in Apple's: from a button in the lower half of the screen the menu opens upwards,
/// and its rows go up from there. [fixedOrder] keeps them from the top down.
///
/// On macOS, Windows and Linux a click, the keyboard and a screen reader open a desktop's menu instead, under the button, on the same glass:
/// rows 24 high in 13-point words, a check column for [GlassMenuItem.checked], a shortcut column for [GlassMenuItem.shortcut] and the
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
    this.fixedOrder = false,
    @internal this.button = true,
    @internal this.glass = true,
    @internal this.below,
    @internal this.over,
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

  /// Whether the rows are always in the order of [items] from the top down, also where the menu opens upwards: for rows with an order of
  /// their own, as sizes or months. A desktop's menu always has them so.
  final bool fixedOrder;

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

  /// Where set, the button shows the value checked, and a desktop's menu opens over it as a Mac's pop-up does, the checked row over the
  /// button's words, which start this many points in from its leading side. Null: a desktop's menu opens under the button.
  @internal
  final double? over;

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
      ..add(DoubleProperty('over', over, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(FlagProperty('fixedOrder', value: fixedOrder, ifTrue: 'fixed'));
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
  final _side = UnfoldSide();
  // The submenus that are open, each out of a row of the one before: one at a time over a phone's menu, any number side by side on a wider
  // screen. The rows of the menu are the first panel, those of its submenu the second.
  final _over = OverlayPortalController(debugLabel: 'GlassMenu submenu');
  final _panels = [GlobalKey(debugLabel: 'GlassMenu rows')];
  final _subRows = <GlassMenuItem, GlobalKey>{};
  final _subKeys = <FocusNode>[];
  List<_Sub> _subs = const [];
  final _subAt =
      <_Sub>[]; // the last at each place, which stays on its way back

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
      _subs = const [];
      if (open) _items = widget.items;
    });
  }

  // Shows the rows of a row in the panel `depth`: over a phone's menu, beside the panel on a wider screen. The keyboard goes with them.
  void _openSub(GlassMenuItem item, int depth) {
    final overlay = Overlay.of(context).context.findRenderObject(),
        key = _subRows[item],
        row = key?.currentContext?.findRenderObject(),
        panel = _panels[depth].currentContext?.findRenderObject(),
        focus = FocusManager.instance.primaryFocus;
    if (overlay is! RenderBox || row is! RenderBox || panel is! RenderBox) {
      return;
    }
    Rect at(RenderBox box) =>
        box.localToGlobal(Offset.zero, ancestor: overlay) & box.size;
    if (_subKeys.length == depth) {
      _panels.add(GlobalKey(debugLabel: 'GlassMenu submenu rows'));
      _subKeys.add(
        FocusNode(debugLabel: 'GlassMenu submenu', skipTraversal: true),
      );
    }
    final sub = _Sub(
      item,
      panel: at(panel),
      row: at(row),
      asker:
          focus?.context?.findAncestorWidgetOfExactType<GlassRow>()?.key == key
          ? focus
          : null,
    );
    setState(() {
      _subs = [..._subs.take(depth), sub];
      _subAt.length > depth ? _subAt[depth] = sub : _subAt.add(sub);
    });
    _over.show();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_subs.contains(sub)) return;
      final keys = _subKeys[depth],
          first = sub.asker == null
              ? null
              : keys.traversalDescendants.firstOrNull;
      (first ?? keys).requestFocus();
    });
  }

  // Puts away the submenus from this one on.
  void _shutSubs([int from = 0]) {
    if (from >= _subs.length) return;
    final asker = _subs[from].asker;
    setState(() => _subs = _subs.sublist(0, from));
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
    required int depth,
    bool heading = false,
  }) {
    final more = item.items != null, does = item.onSelected;
    final act = heading
        ? _shutSubs
        : more
        ? () => _openSub(item, depth)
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
            // At accessibility sizes a menu shows its words alone.
            if (item.icon case final icon? when !_large(context))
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
    final words = MenuCheck(
      checked: item.checked,
      marks: mark,
      ink: ink,
      child: content,
    );
    final row = GlassRow(
      key: chosen
          ? _chosen
          : more && !heading
          ? _subRows.putIfAbsent(item, GlobalKey.new)
          : null,
      onTap: act,
      // On a wider screen the row whose submenu is open stays marked.
      child: more && wide
          ? _Opened(
              open: _subs.elementAtOrNull(depth)?.item == item,
              ink: _ink.at(dark, strong),
              child: words,
            )
          : words,
    );
    if (!more || !wide) return row;
    return CallbackShortcuts(
      bindings: {
        SingleActivator(
          Directionality.of(context) == TextDirection.ltr
              ? LogicalKeyboardKey.arrowRight
              : LogicalKeyboardKey.arrowLeft,
        ): act!,
      },
      child: row,
    );
  }

  void _openDesk({required bool keys}) {
    final overlay = Overlay.of(context).context.findRenderObject(),
        box = context.findRenderObject();
    if (overlay is! RenderBox || box is! RenderBox || !box.hasSize) return;
    setState(() {
      _items = widget.items;
      _deskKeys = keys;
      final at = box.localToGlobal(Offset.zero, ancestor: overlay) & box.size;
      _deskAt = switch (widget.over) {
        null => DeskAnchor.below(at),
        final words => DeskAnchor.over(at, words: words),
      };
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
    for (final keys in _subKeys) {
      keys.dispose();
    }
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
      side: _side,
      back: _subs.isEmpty
          ? 1
          : wide
          ? _sideBack
          : .968,
      content: (context) => TonesChange(
        brightness: widget.brightness,
        // A touch menu 250 points wide, wider as its words grow; at accessibility text sizes as wide as the screen's margins allow, its words
        // wrapping only past that (250 up to xxxLarge, 358 on a screen of 390 from accessibility 1 on).
        builder: (context, dark, strong) => ConstrainedBox(
          constraints: wide
              ? BoxConstraints.tightFor(width: _wideOf(context, _items))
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

  // Accessibility text: a menu's rows then show their words alone, wrapping, with no icon, and an iPad's is 343 points wide (Passwords' and
  // Files' More menus 224 wide up to xxxLarge, 343 from accessibility 1 on).
  static bool _large(BuildContext context) =>
      MediaQuery.textScalerOf(context).scale(17) / 17 > 1.5;

  Widget _menuBody(
    BuildContext context,
    bool wide,
    double dark,
    double strong,
  ) {
    return OverlayPortal(
      controller: _over,
      overlayChildBuilder: (context) => wide
          ? Stack(
              children: [
                for (var i = 0; i < _subKeys.length; i++)
                  Submenu.beside(
                    item: _subs.elementAtOrNull(i)?.item,
                    builder: (context, item) =>
                        _sideMenu(context, i, item, dark, strong),
                  ),
              ],
            )
          : Submenu(
              item: _subs.firstOrNull?.item,
              builder: (context, item) =>
                  _overMenu(context, item, dark, strong),
            ),
      child: _panel(
        0,
        // Under a phone's submenu the rows grey.
        AnimatedOpacity(
          opacity: wide || _subs.isEmpty ? 1 : .4,
          duration: const Duration(milliseconds: 150),
          child: _MenuScroll(
            padding: wide ? 8 : menuPad,
            chosen: _chosen,
            side: widget.fixedOrder ? null : _side,
            child: _rows(context, _items, wide, dark, strong),
          ),
        ),
      ),
    );
  }

  // The rows of the menu or of a submenu. While a submenu of theirs is open a tap on them puts it away.
  Widget _panel(int depth, Widget rows) {
    final under = _subs.length > depth;
    return GestureDetector(
      key: _panels[depth],
      excludeFromSemantics: true,
      onTap: under ? () => _shutSubs(depth) : null,
      child: AbsorbPointer(
        absorbing: under,
        child: ExcludeFocus(excluding: under, child: rows),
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
    int depth = 0,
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
      depth: depth,
      heading: item == heading,
    );
    return GlassRows(
      child: _MenuColumn(
        side: widget.fixedOrder ? null : _side,
        head: heading == null ? 0 : 2,
        children: [
          if (heading != null) ...[row(heading), line],
          for (final (i, item) in items.indexed)
            item.label == null
                ? line
                : row(
                    item,
                    chosen: depth == 0 && heading == null && i == first,
                  ),
        ],
      ),
    );
  }

  // On a phone, a row's own rows on glass of their own, as wide as the menu, their heading over the row, as in [GlassContextMenu].
  Widget _overMenu(
    BuildContext context,
    GlassMenuItem sub,
    double dark,
    double strong,
  ) {
    const pad = menuPad;
    final menu = _subAt[0].panel, top = _subAt[0].row.top;
    return CustomSingleChildLayout(
      delegate: _OverRow(
        menu: menu,
        top: top - menuUp(top - menu.top) - pad,
        room: 16,
        safe: MediaQuery.paddingOf(context),
      ),
      // Of the menu, so that a tap on it isn't one beside it.
      child: RawPopoverTapRegion(
        child: GlassPanel(
          thin: .75,
          child: Glass(
            shape: const GlassShape.rounded(34),
            brightness: widget.brightness,
            child: RowsScope(
              opened: context
                  .dependOnInheritedWidgetOfExactType<RowsScope>()!
                  .opened,
              label: sub.label,
              child: Focus(
                focusNode: _subKeys[0],
                includeSemantics: false,
                child: SubmenuRows(
                  heading:
                      MediaQuery.textScalerOf(context).scale(17) / 17 * 42 +
                      2 * pad,
                  child: SingleChildScrollView(
                    primary: false,
                    padding: const EdgeInsets.all(pad),
                    child: _rows(
                      context,
                      sub.items!,
                      false,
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
      ),
    );
  }

  // On a wider screen, a row's own rows on glass of their own beside the panel it is in, the first level with it, as an iPad's.
  Widget _sideMenu(
    BuildContext context,
    int depth,
    GlassMenuItem item,
    double dark,
    double strong,
  ) {
    final ltr = Directionality.of(context) == TextDirection.ltr;
    void shut() => _shutSubs(depth);
    final place = _Beside(
      _subAt[depth],
      width: _wideOf(context, item.items!),
      back: depth == 0 ? _sideBack : 1,
      above: depth == 0 && _side.above,
      ltr: ltr,
      safe: MediaQuery.paddingOf(context),
    );
    return LayoutBuilder(
      builder: (context, box) => SubmenuGrowth(
        from: place.from(box.biggest),
        full: _sideBack,
        child: CustomSingleChildLayout(
          delegate: place,
          // Of the menu, so that a tap on it isn't one beside it.
          child: RawPopoverTapRegion(
            child: GlassPanel(
              thin: .75,
              child: Glass(
                shape: const GlassShape.rounded(28),
                brightness: widget.brightness,
                child: RowsScope(
                  opened: context
                      .dependOnInheritedWidgetOfExactType<RowsScope>()!
                      .opened,
                  label: item.label,
                  child: CallbackShortcuts(
                    bindings: {
                      const SingleActivator(LogicalKeyboardKey.escape): shut,
                      SingleActivator(
                        ltr
                            ? LogicalKeyboardKey.arrowLeft
                            : LogicalKeyboardKey.arrowRight,
                      ): shut,
                    },
                    child: Focus(
                      focusNode: _subKeys[depth],
                      includeSemantics: false,
                      child: _panel(
                        depth + 1,
                        SingleChildScrollView(
                          primary: false,
                          padding: const EdgeInsets.all(_sidePad),
                          child: _rows(
                            context,
                            item.items!,
                            true,
                            dark,
                            strong,
                            depth: depth + 1,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // How wide a menu of [items] is on a wider screen: more with a chevron in it, and more at accessibility text.
  static double _wideOf(BuildContext context, List<GlassMenuItem> items) =>
      _large(context)
      ? 343
      : items.any((item) => item.items != null)
      ? 236
      : 224;
}

// Marks a row as a finger on it does, for as long as its submenu is [open].
class _Opened extends StatelessWidget {
  const _Opened({required this.open, required this.ink, required this.child});

  final bool open;
  final Color ink;
  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(end: open ? 1 : 0),
    duration: const Duration(milliseconds: 150),
    builder: (context, share, child) => DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: rowMark(ink, share),
      ),
      child: child,
    ),
    child: child,
  );
}

// An open submenu: the row it came out of, where on the overlay that and the rows round it were, and the row's focus where a key opened it.
class _Sub {
  const _Sub(this.item, {required this.panel, required this.row, this.asker});

  final GlassMenuItem item;
  final Rect panel, row;
  final FocusNode? asker;
}

// Beside a menu on a wider screen: how large that and the submenus are while one is open, how far a submenu lies over the edge of what it came
// out of, and the room round its rows.
const _sideBack = .99, _sideOver = 10.0, _sidePad = 8.0;

// A submenu's glass beside the panel its row is in: after it, or before it where there is no room, and moved to where all of it shows.
class _Beside extends SingleChildLayoutDelegate {
  const _Beside(
    this.sub, {
    required this.width,
    required this.back,
    required this.above,
    required this.ltr,
    required this.safe,
  });

  final _Sub sub;

  // The panel draws back to [back] of its size, towards its button.
  final double width, back;
  final bool above, ltr;
  final EdgeInsets safe;

  static const _room = 8.0;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints box) => BoxConstraints(
    minWidth: width,
    maxWidth: width,
    maxHeight: math.max(0, box.maxHeight - safe.vertical - 2 * _room),
  );

  double _left(Size size) {
    final panel = sub.panel,
        over = panel.width * (1 - back) / 2 + _sideOver,
        before = panel.left + over - width,
        after = panel.right - over;
    final least = safe.left + _room,
        most = size.width - safe.right - _room - width;
    final left = ltr
        ? (after <= most || before < least ? after : before)
        : (before >= least || after > most ? before : after);
    return left.clamp(least, math.max(least, most));
  }

  // The middle of the row it came out of.
  double get _level {
    final held = above ? sub.panel.bottom : sub.panel.top;
    return held + (sub.row.center.dy - held) * back;
  }

  /// Where it grows out of the panel, on an overlay of [size].
  Offset from(Size size) {
    final left = _left(size), after = left + width / 2 > sub.panel.center.dx;
    return Offset(after ? left : left + width, _level);
  }

  @override
  Offset getPositionForChild(Size size, Size child) {
    // Out of a menu that opened upwards it ends where that does at the latest.
    final top = safe.top + _room,
        foot = above ? sub.panel.bottom : size.height - safe.bottom - _room;
    return Offset(
      _left(size),
      (_level - sub.row.height / 2 - _sidePad).clamp(
        top,
        math.max(top, foot - child.height),
      ),
    );
  }

  @override
  bool shouldRelayout(_Beside old) =>
      sub != old.sub ||
      width != old.width ||
      back != old.back ||
      above != old.above ||
      ltr != old.ltr ||
      safe != old.safe;
}

// A menu's rows, the first at the top, or on glass that lies above its button the first at the foot. The [head], a submenu's heading and the
// line under it, stays at the top.
class _MenuColumn extends Column {
  const _MenuColumn({
    required this.side,
    required this.head,
    required super.children,
  }) : super(
         mainAxisSize: MainAxisSize.min,
         crossAxisAlignment: CrossAxisAlignment.stretch,
       );

  final UnfoldSide? side;
  final int head;

  @override
  RenderFlex createRenderObject(BuildContext context) =>
      _RenderMenuColumn(side, head);

  @override
  void updateRenderObject(BuildContext context, RenderFlex renderObject) {
    super.updateRenderObject(context, renderObject);
    (renderObject as _RenderMenuColumn).keep(side, head);
  }
}

class _RenderMenuColumn extends RenderFlex {
  _RenderMenuColumn(this._side, this._head)
    : super(
        direction: Axis.vertical,
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
      );

  UnfoldSide? _side;
  int _head;

  void keep(UnfoldSide? side, int head) {
    if (side == _side && head == _head) return;
    if (attached) _side?.unheard(_turned);
    _side = side;
    _head = head;
    if (attached) side?.hear(_turned);
    markNeedsLayout();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _side?.hear(_turned);
  }

  @override
  void detach() {
    _side?.unheard(_turned);
    super.detach();
  }

  // Each row and its height, as laid out.
  List<(FlexParentData, double)> _rows = const [];

  @override
  void performLayout() {
    super.performLayout();
    _rows = [
      for (final row in getChildrenAsList())
        (row.parentData! as FlexParentData, row.size.height),
    ];
    if (_side?.above ?? false) _place();
  }

  // Which way the glass opens is known only after its rows are laid out. Turned over they are as high, so they only change places.
  void _turned() {
    if (!hasSize) return;
    _place();
    markNeedsPaint();
    markNeedsSemanticsUpdate();
  }

  void _place() {
    final rest = _rows.sublist(math.min(_head, _rows.length));
    var y = 0.0;
    for (final (at, high) in [
      ..._rows.take(_head),
      ...(_side!.above ? rest.reversed : rest),
    ]) {
      at.offset = Offset(at.offset.dx, y);
      y += high;
    }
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

// The rows, which scroll where there are more than fit, as Apple's do: opened with the one chosen in the middle, or at the first.
class _MenuScroll extends StatefulWidget {
  const _MenuScroll({
    required this.padding,
    required this.chosen,
    required this.side,
    required this.child,
  });

  final double padding;
  final GlobalKey chosen;
  final UnfoldSide? side; // null: the first row is at the top either way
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
      if (!mounted || !_scroll.hasClients) return;
      final list = _scroll.position;
      if (list.maxScrollExtent <= 0) return;
      if (row != null) {
        list.ensureVisible(row, alignment: .5);
      } else if (widget.side?.above ?? false) {
        list.jumpTo(list.maxScrollExtent);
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
