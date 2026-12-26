import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind, kPrimaryButton;
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart'
    show
        RawMotion,
        RawPopover,
        RawPopoverPlacement,
        RawPopoverTapRegion,
        RawPopoverTrigger;

import 'bar.dart' show bareInBar, glassScreenText;
import 'change.dart' show GlassPanel;
import 'check_mark.dart';
import 'desk_menu.dart';
import 'float.dart' show menuPad, menuUp, tallestMenu;
import 'glass.dart';
import 'laws.dart';
import 'menu_item.dart';
import 'menu_panels.dart';
import 'resize.dart';
import 'rows.dart';
import 'submenu.dart';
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
    @internal this.underAsker = false,
    @internal this.framed = false,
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

  /// Whether a desktop's menu hangs under the button in [child] that asked for it with [GlassUnfold.ask], not under the whole glass: a
  /// bar's ··· or », or a button of a group with a menu. A menu belongs to what was pressed.
  @internal
  final bool underAsker;

  /// Off [glass], whether [child] draws its own frame and its own press, as a Mac's pop-up button: it doesn't fade while held, and the
  /// keyboard's ring lies round its edge.
  @internal
  final bool framed;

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
      ..add(
        FlagProperty(
          'underAsker',
          value: underAsker,
          ifTrue: 'under the asker',
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(FlagProperty('fixedOrder', value: fixedOrder, ifTrue: 'fixed'));
  }
}

class _GlassMenuState extends State<GlassMenu> with MenuPanels, ClosesOnResize {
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
  final _side = UnfoldSide();
  final _over = OverlayPortalController(debugLabel: 'GlassMenu submenu');

  @override
  Brightness? get brightness => widget.brightness;

  @override
  bool get showing => _open;

  @override
  RenderObject? get subGround => Overlay.of(context).context.findRenderObject();

  @override
  UnfoldSide? get order => widget.fixedOrder ? null : _side;

  // It draws back towards its button.
  @override
  Alignment get held =>
      _side.above ? Alignment.bottomCenter : Alignment.topCenter;

  @override
  void subComes() => _over.show();

  @override
  void choose(VoidCallback act) {
    _set(false);
    act();
  }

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
      subs = const [];
      if (open) _items = widget.items;
    });
  }

  void _openDesk({required bool keys}) {
    final overlay = Overlay.of(context).context.findRenderObject(),
        asker = widget.underAsker
            ? GlassUnfold.asking?.findRenderObject()
            : null,
        box = asker is RenderBox && asker.hasSize
            ? asker
            : context.findRenderObject();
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
    super.dispose();
  }

  // A pointer's press is told before the button asks to open: a mouse or a trackpad on a desktop gets a desktop's menu.
  @override
  Widget build(BuildContext context) {
    final wide = wideMenus(context);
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
      // Off glass in a bar it has no background, as a bar's buttons there.
      bare: !widget.glass || widget.button && bareInBar(context),
      framed: widget.framed,
      below: widget.below,
      side: _side,
      back: subs.isEmpty
          ? 1
          : wide
          ? subBack
          : .968,
      content: (context) => TonesChange(
        brightness: widget.brightness,
        builder: (context, dark, strong) => SizedBox(
          width: menuWidthOn(context, _items),
          child: _menuBody(context, wide, dark, strong),
        ),
      ),
      child: widget.child,
    );
  }

  Widget _menuBody(
    BuildContext context,
    bool wide,
    double dark,
    double strong,
  ) {
    return OverlayPortal(
      controller: _over,
      overlayChildBuilder: (context) => wide
          ? Stack(children: subsBeside(dark, strong))
          : Submenu(
              item: subs.firstOrNull?.item,
              builder: (context, item) =>
                  _overMenu(context, item, dark, strong),
            ),
      child: panel(
        0,
        // Under a phone's submenu the rows grey.
        AnimatedOpacity(
          opacity: wide || subs.isEmpty ? 1 : .4,
          duration: const Duration(milliseconds: 150),
          child: _MenuScroll(
            padding: wide ? 8 : menuPad,
            chosen: chosenRow,
            side: order,
            child: rows(context, _items, wide, dark, strong),
          ),
        ),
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
    final menu = subAt[0].panel, top = subAt[0].row.top;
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
                focusNode: subKeys[0],
                includeSemantics: false,
                child: SubmenuRows(
                  heading:
                      MediaQuery.textScalerOf(context).scale(17) / 17 * 42 +
                      2 * pad,
                  child: SingleChildScrollView(
                    primary: false,
                    padding: const EdgeInsets.all(pad),
                    child: rows(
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

// Measured on Apple's.
/// Where a touch menu's rows have their words, icons, checks and chevrons, from the ends of a row. Some places move as the text gets larger:
/// each of those is a pair, where it is at the usual size and how much further at twice that.
enum MenuPlaces {
  /// An iPhone's, whose rows are [menuPad] from the glass's edges: words 28 points from the edge, an icon's middle 40, words beside one 64,
  /// words in a menu with checks 43.
  phone(
    words: 18,
    icon: (24.4, 38),
    gap: 11.7,
    check: (17.6, 12.7),
    mark: 12.2,
    checks: (15.3, 13.4),
    over: 10.6,
    chevron: (20, 9.5),
    row: (42, 40.4),
  ),

  /// An iPad's, 8 from them: 20, 33, 55 and 32.
  tablet(
    words: 12,
    icon: (26.2, 33),
    gap: 8.8,
    check: (14.2, 11.6),
    mark: 10.7,
    checks: (12, 11.6),
    over: 10,
    chevron: (15.5, 7),
    row: (38, 35.5),
  );

  const MenuPlaces({
    required this.words,
    required this._icon,
    required this.gap,
    required this._check,
    required this.mark,
    required this._checks,
    required this.over,
    required this._chevron,
    required this._row,
  });

  /// Where a row's words begin, or its icon's box.
  final double words;

  /// Between an icon's box and the words.
  final double gap;

  /// The size of the words a check is drawn for.
  final double mark;

  /// Over a row's words and under them, which shows where they wrap, with words of the usual size.
  final double over;

  final (double, double) _icon, _check, _checks, _chevron, _row;

  static double _at((double, double) place, double scale) =>
      place.$1 + place.$2 * (scale - 1);

  /// Where a row begins that has room for a check where the menu [checks], with words [scale] times their usual size.
  double start(double scale, {required bool checks}) =>
      words + (checks ? _at(_checks, scale) : 0);

  /// How wide an icon's box is.
  double icon(double scale) => _at(_icon, scale);

  /// The middle of a check.
  double check(double scale) => _at(_check, scale);

  /// Room for a chevron at a row's end, its middle in the middle.
  double chevron(double scale) => 2 * _at(_chevron, scale);

  /// How high a row of one line is at least.
  double row(double scale) => _at(_row, scale);
}

/// A touch menu's row that is on or off: its check in the room the row leaves for one at its start where it [marks], and a screen reader
/// hears whether it is [checked].
class MenuCheck extends StatelessWidget {
  /// Creates it.
  const MenuCheck({
    super.key,
    required this.checked,
    required this.marks,
    this.places = MenuPlaces.phone,
    required this.ink,
    required this.child,
  });

  /// Whether it is on; null for a row that doesn't toggle.
  final bool? checked;

  /// Whether the check is drawn here, in the room the menu leaves for it.
  final bool marks;

  /// Where the check stands.
  final MenuPlaces places;

  /// The check's ink.
  final Color ink;

  /// The rest of the row.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (checked == null && !marks) return child;
    final scale = MediaQuery.textScalerOf(context).scale(17) / 17,
        mark = CheckMarkPainter.bold(ink, places.mark * scale);
    return Semantics(
      checked: checked,
      child: !marks
          ? child
          : Stack(
              children: [
                child,
                if (checked == true)
                  PositionedDirectional(
                    start: places.check(scale) - mark.side / 2,
                    top: 0,
                    bottom: 0,
                    width: mark.side,
                    child: CustomPaint(painter: mark),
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
                top: .45 * MediaQuery.textScalerOf(context).scale(17) / 17,
              ),
              child: Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 13,
                  height: 18 / 13,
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
