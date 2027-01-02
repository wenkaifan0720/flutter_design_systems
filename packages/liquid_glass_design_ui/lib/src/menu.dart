import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart'
    show PointerDeviceKind, kPrimaryButton, kSecondaryButton;
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart'
    show
        RawMotion,
        RawPopover,
        RawPopoverPlacement,
        RawPopoverTapRegion,
        RawPopoverTrigger;

import 'bar.dart' show bareInBar, glassScreenText, inGlassBar, isBarButton;
import 'change.dart' show GlassPanel;
import 'check_mark.dart';
import 'desk_menu.dart';
import 'enter.dart' show giveBack, keyboardNow;
import 'faint.dart' show Strength;
import 'float.dart' show menuPad, menuUp, tallestMenu;
import 'glass.dart';
import 'laws.dart';
import 'line.dart';
import 'menu_item.dart';
import 'menu_panels.dart';
import 'opened_by.dart' show clicked, openedByKeys;
import 'over_all.dart';
import 'resize.dart';
import 'rows.dart';
import 'run.dart' show Eased;
import 'source.dart' show Source;
import 'stay_route.dart';
import 'submenu.dart';
import 'tone.dart' show Toned;
import 'tones.dart';
import 'motion.dart' show GlassTouch;
import 'too_soon.dart';
import 'unfold.dart';
import 'web_focus.dart';
import 'window_active.dart' show CalmSigns;

/// A button of glass that opens a menu out of itself, and takes it back in.
///
/// A tap opens it, and so does a finger that rests on the button, which can then slide on to a row and choose it by letting go. A mouse and a
/// trackpad open it as they press the button, with their first or their second button, and can go on to a row in the same way. The arrows, Home
/// and End go through the rows, Enter chooses, Escape closes; a screen reader hears a menu named [semanticLabel]. On a wide screen it has the
/// sizes of an iPad's. What it offers stays as it was while it closes. Needs a [GlassScope] and an [Overlay] above it.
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
///   items: [GlassMenuItem(label: 'Share', icon: const Icon(Symbols.share), onPressed: share)],
///   child: const SizedBox.square(dimension: 48, child: Icon(Symbols.more_horiz)),
/// )
/// ```
class GlassMenu extends StatefulWidget {
  /// Creates it. The button is as large as [child].
  const GlassMenu({
    super.key,
    required this.items,
    this.onPressed,
    this.kind = GlassKind.regular,
    this.shape = const GlassShape.capsule(),
    this.brightness,
    this.semanticLabel,
    this.fixedOrder = false,
    required this.child,
  }) : button = true,
       glass = true,
       below = null,
       over = null,
       underAsker = false,
       framed = false,
       ringRoom = 0,
       shown = null,
       onShownChanged = null,
       from = null,
       tint = null,
       fade = null,
       onGone = null,
       keys = false,
       onStayed = null,
       melts = false,
       holds = null,
       onHeld = null,
       touches = true;

  /// The same, with what only this package's own parts set.
  @internal
  const GlassMenu.internal({
    super.key,
    required this.items,
    this.kind = GlassKind.regular,
    this.shape = const GlassShape.capsule(),
    this.brightness,
    this.semanticLabel,
    this.fixedOrder = false,
    this.button = true,
    this.glass = true,
    this.below,
    this.over,
    this.underAsker = false,
    this.framed = false,
    this.ringRoom = 0,
    this.shown,
    this.onShownChanged,
    this.from,
    this.keys = false,
    this.tint,
    this.fade,
    this.onGone,
    this.onStayed,
    this.melts = false,
    this.holds,
    this.onHeld,
    this.touches = true,
    required this.child,
  }) : onPressed = null;

  /// Whether the button's glass gives way under a finger.
  @internal
  final bool touches;

  /// The rows.
  final List<GlassMenuItem> items;

  /// What a tap does, for a button that does one thing mostly and has a menu for the rest: a new note, and held, a new list or a new folder.
  /// Null, as usual: a tap opens the menu.
  ///
  /// With it a finger or a mouse that rests on the button opens the menu, and can go on to a row and choose it by letting go; so does a
  /// mouse's second button, and the arrow down with the keyboard on it. A screen reader says what a tap does, by [semanticLabel], and has
  /// "Show menu" among its actions. Without [items] only the tap is left.
  ///
  /// Nothing on the button shows that it has a menu, as on an iPhone: what stands in it has a place elsewhere too, or the button is a
  /// [GlassSplitButton], with an arrow for the rest.
  ///
  /// ```dart
  /// GlassMenu(
  ///   semanticLabel: 'New Note',
  ///   onPressed: newNote,
  ///   items: [
  ///     GlassMenuItem(label: 'New List', onPressed: newList),
  ///     GlassMenuItem(label: 'New Folder', onPressed: newFolder),
  ///   ],
  ///   child: const SizedBox.square(dimension: 48, child: Icon(Symbols.edit_square)),
  /// )
  /// ```
  final VoidCallback? onPressed;

  /// Regular or clear glass for the button. The menu is regular glass, so that it can be read over any page.
  final GlassKind kind;

  /// The outline of the button.
  final GlassShape shape;

  /// Light or dark; null follows the platform.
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

  /// See [GlassUnfold.ringRoom].
  @internal
  final double ringRoom;

  /// Whether the menu is there, for one that has no button and that something else opens (`showGlassMenu`). Null: its button opens it.
  @internal
  final bool? shown;

  /// With [shown], told as the menu closes by itself.
  @internal
  final ValueChanged<bool>? onShownChanged;

  /// With [shown], gives what is on the page there that the menu comes out of; see [GlassUnfold.from].
  @internal
  final ValueGetter<Source?>? from;

  /// With [shown], whether a key or a screen reader opened it: a desktop's menu then starts on its first row.
  @internal
  final bool keys;

  /// See [GlassUnfold.tint].
  @internal
  final Color? tint;

  /// See [GlassUnfold.tint].
  @internal
  final GlassFade? fade;

  /// See [GlassUnfold.onGone].
  @internal
  final VoidCallback? onGone;

  /// Told once a row has done what it is for that leaves the menu open.
  @internal
  final VoidCallback? onStayed;

  /// Whether the menu melts away as it folds, as a title's does whose place the field to rename it in has taken.
  @internal
  final bool melts;

  /// With [button] off, how long a press rests on [child] until it opens the menu, for a [child] that does something else on a click. It goes on
  /// from there as on a button: moved on to a row, letting go chooses it. Null: a press never does.
  @internal
  final Duration? holds;

  /// Told as the menu opens by [holds], so that [child] gives up the press.
  @internal
  final VoidCallback? onHeld;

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

class _GlassMenuState extends State<GlassMenu>
    with JustOpened, MenuPanels, ClosesOnResize {
  bool _open = false;
  bool _fromBar = false; // what it comes out of lies in a bar
  late List<GlassMenuItem> _items = widget.items; // as they were when it closed
  final _desk = MenuController();
  PointerDeviceKind? _kind; // what last pressed on it, until it asks to open
  bool _lifted = false; // and whether that is over
  DeskAnchor? _deskAt;
  FocusNode? _before; // what had the keyboard as it opened
  bool _deskKeys = false;
  // A mouse's press that opened a desktop's menu, while it is down: where it pressed, and whether it has moved on from there.
  final _held = DeskHeld();
  Offset? _heldAt;
  bool _heldMoved = false;
  Timer? _holding;
  final _side = UnfoldSide();
  final _over = OverlayPortalController(debugLabel: 'GlassMenu submenu');

  @override
  Brightness? get brightness => widget.brightness;

  @override
  bool get showing => _open;

  @override
  RenderObject? get subGround =>
      overlayOver(context).context.findRenderObject();

  @override
  UnfoldSide? get order => widget.fixedOrder ? null : _side;

  // It draws back towards its button.
  @override
  Alignment get held => _side.held;

  @override
  void subComes() => _over.show();

  @override
  void choose(VoidCallback act) {
    _set(false);
    act();
  }

  @override
  void stay(VoidCallback act) {
    act();
    widget.onStayed?.call();
  }

  void _set(bool open) {
    // A press that did something else, or a neighbour's, has nothing to do with a key that comes after it.
    final kind = _lifted && openedByKeys(context) ? null : _kind;
    _kind = null;
    // Open already, from the press of the click that asks.
    if (open && _deskAt != null) return;
    if (open && !_open && deskMenuFor(context, kind)) {
      return _openDesk(
        keys: widget.shown == null
            ? kind == null && !clicked(context)
            : widget.keys,
      );
    }
    if (open == _open) return;
    setState(() {
      _open = open;
      subs = const [];
      if (!open) return;
      _items = widget.items;
      _fromBar = widget.from?.call()?.bar ?? false;
    });
    if (!open) _told();
  }

  // Tells who opened it from outside that it has closed.
  void _told() {
    if (widget.shown ?? false) widget.onShownChanged?.call(false);
  }

  @override
  void didUpdateWidget(GlassMenu old) {
    super.didUpdateWidget(old);
    // Without any it goes on with those it has, until the app closes it or it is closed.
    if ((_open || _deskAt != null) && widget.items.isNotEmpty) {
      renew(_items, widget.items);
      _items = widget.items;
    }
    final shown = widget.shown;
    if (shown == null || shown == old.shown) return;
    // An overlay may not open while widgets are built.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || widget.shown != shown) return;
      if (!shown) _closeDesk();
      _set(shown);
    });
  }

  void _openDesk({required bool keys}) {
    final overlay = overlayOver(context).context.findRenderObject(),
        asker = widget.underAsker
            ? GlassUnfold.asking?.findRenderObject()
            : null,
        box = asker is RenderBox && asker.hasSize
            ? asker
            : context.findRenderObject();
    if (overlay is! RenderBox || box is! RenderBox || !box.hasSize) return;
    _before = keyboardNow();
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
    giveBack(_before);
    _desk.close();
    setState(() => _deskAt = null);
    settleFocus(alive: () => mounted && !_open && _deskAt == null);
    _told();
  }

  // A mouse's press on a desktop opens the desktop's menu at once, as a Mac's pop-up button does: held and moved on to a row, letting go
  // there chooses it; let go where it pressed, as a click, the menu stays.
  void _down(PointerDownEvent e) {
    _kind = e.kind;
    _lifted = false;
    final holds = widget.holds,
        // Its button, or one on it, does something else on a click, and asks for the menu itself while it is held.
        late = widget.button
            ? widget.onPressed != null
            : widget.underAsker;
    if (!widget.button && holds == null && !late ||
        widget.items.isEmpty ||
        _deskAt != null ||
        e.buttons != kPrimaryButton &&
            !(late && e.buttons == kSecondaryButton) ||
        !deskMenuFor(context, e.kind)) {
      return;
    }
    _heldAt = e.position;
    _heldMoved = false;
    if (late) return;
    if (holds == null) return _openDesk(keys: false);
    _holding?.cancel();
    _holding = Timer(holds, () {
      if (!mounted || _deskAt != null) return;
      widget.onHeld?.call();
      _openDesk(keys: false);
    });
  }

  // A press that goes, or moves on, before it has rested long enough is the child's alone.
  bool _stillWaits() {
    if (!(_holding?.isActive ?? false)) return false;
    _holding!.cancel();
    _heldAt = null;
    return true;
  }

  @override
  void dispose() {
    // The pointer goes on telling the button where it is when an app takes that away.
    _heldAt = null;
    _holding?.cancel();
    _held.dispose();
    super.dispose();
  }

  // A pointer's press is told before the button asks to open: a mouse or a trackpad on a desktop gets a desktop's menu.
  @override
  Widget build(BuildContext context) {
    final wide = wideMenus(context);
    return RawPopover(
      controller: _desk,
      useRootOverlay: goesOver(context),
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
        if (on || _deskAt == null) return;
        setState(() => _deskAt = null);
        _told();
      },
      overlayBuilder: (context, _) => _deskAt == null
          ? const SizedBox.shrink()
          : OverScreen(
              builder: (context) => deskStage(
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
                    onStayed: widget.onStayed,
                  ),
                ),
              ),
            ),
      // A node of its own round the button: this popover and the button's each hang what they open from the node they find there, and of one
      // node for both only the first would be found. On a sheet a screen reader then never came to the menu.
      anchorBuilder: (context, _) => Semantics(
        container: true,
        child: Listener(
          onPointerDown: _down,
          onPointerMove: (e) {
            final at = _heldAt;
            if (at == null) return;
            if (_deskAt == null && _holding == null) {
              _heldAt = e.position; // not open yet
            } else if ((e.position - at).distance > 4) {
              if (!_stillWaits()) _heldMoved = true;
            }
          },
          onPointerUp: (_) {
            // What a tap does is done before this.
            scheduleMicrotask(() => _lifted = true);
            if (_heldAt == null || _stillWaits()) return;
            _heldAt = null;
            if (_deskAt == null) return;
            _held.lift(moved: _heldMoved);
          },
          onPointerCancel: (_) {
            _stillWaits();
            _heldAt = null;
          },
          child: _unfold(context, wide),
        ),
      ),
    );
  }

  Widget _unfold(BuildContext context, bool wide) {
    return GlassUnfold.internal(
      open: _open,
      onOpenChanged: widget.items.isEmpty ? null : _set,
      acts: widget.onPressed,
      // What has to be read lies on regular glass, whatever the button is made of.
      kind: _open ? GlassKind.regular : widget.kind,
      shape: widget.shape,
      brightness: widget.brightness,
      // 16 from a phone's sides, 8 from an iPad's (Passwords' More… menu 8 from the window's edge, level with the key's top).
      margin: wide ? 8 : 16,
      openShape: GlassShape.rounded(wide ? 28 : 34),
      semanticLabel: widget.semanticLabel,
      tint: widget.tint,
      fade: widget.fade,
      onGone: widget.onGone,
      touch: widget.touches ? const GlassTouch() : null,
      button: widget.button,
      // A desktop's menu has its own ([_down]).
      pressed: !deskMenuFor(context, PointerDeviceKind.mouse),
      // Off glass in a bar it has no background, as a bar's buttons there.
      bare: !widget.glass || widget.button && bareInBar(context),
      framed: widget.framed,
      ringRoom: widget.ringRoom,
      below: widget.below,
      // Measured on Apple's, two phones: past the button by 1.7 at the start and 3.7 at the end. On an iPad 2 at its sides and 1.5 over it.
      past: !_fromBar && !inGlassBar(context)
          ? null
          : wide
          ? (start: 2, end: 2, over: 1.5)
          : (start: 1.7, end: 3.7, over: 0),
      side: _side,
      from: switch (widget.from) {
        null => null,
        final from => () => from()?.box,
      },
      back: subs.isEmpty
          ? 1
          : wide
          ? subBack
          : .968,
      round: (all) => _FoldsBack(
        open: _open && (widget.shown ?? true),
        // Measured on Apple's: gone in eight pictures.
        child: Eased(
          to: widget.melts && !_open ? 0 : 1,
          seconds: widget.melts && !_open ? .13 : 0,
          curve: Curves.easeIn,
          builder: (context, there, child) =>
              Strength(strength: there, child: child),
          child: all,
        ),
      ),
      // A picker's button takes the keys of a closed select.
      select: widget.over == null
          ? null
          : (shown: _open || _deskAt != null, value: chosenRow),
      content: (context) => TonesChange(
        brightness: widget.brightness,
        builder: (context, dark, strong) => SizedBox(
          width: menuWidthOn(context, _items),
          child: _menuBody(context, wide, dark, strong),
        ),
      ),
      child:
          widget.button &&
              widget.tint == null &&
              (inGlassBar(context) || isBarButton(context))
          ? CalmSigns(child: widget.child)
          : widget.child,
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
      overlayLocation: placeOver(context),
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
            // Only a picker opens at its choice, as Apple's; a menu with checks opens at its top, wherever they are.
            chosen: widget.over == null ? null : chosenRow,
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
    final menu = subAt[0].panel, top = subAt[0].row.top, up = _side.above;
    return CustomSingleChildLayout(
      delegate: _OverRow(
        menu: menu,
        // The heading over its row, which has gone towards the button with the menu.
        top:
            top -
            pad +
            (up ? .032 * (menu.bottom - top) - 1.1 : -menuUp(top - menu.top)),
        foot: up ? menu.bottom - 12.1 : null,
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
    required this.foot,
    required this.room,
    required this.safe,
  });

  final Rect menu;
  final double top, room;

  // How far down it goes at the most; null: as far as there is room.
  final double? foot;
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
        math.max(
          least,
          (foot ?? size.height - safe.bottom - room) - child.height,
        ),
      ),
    );
  }

  @override
  bool shouldRelayout(_OverRow old) =>
      menu != old.menu ||
      top != old.top ||
      foot != old.foot ||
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
    this.mixed = false,
    required this.marks,
    this.places = MenuPlaces.phone,
    required this.ink,
    required this.child,
  });

  /// Whether it is on; null for a row that doesn't toggle.
  final bool? checked;

  /// Whether it is neither: a line in the check's place.
  final bool mixed;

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
        mark = CheckMarkPainter.bold(ink, places.mark * scale, mixed: mixed);
    return Semantics(
      checked: checked,
      mixed: mixed ? true : null,
      child: !marks
          ? child
          : Stack(
              children: [
                child,
                if (checked == true || mixed)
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

/// The words of a touch menu's row: its [label], and under it its [subtitle] in 13 points, its letters 19 under the label's (the label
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
      (ink) => SystemLine.own(
        child: Text(
          this.label,
          style: TextStyle(
            fontSize: size,
            color: ink,
            fontWeight: weight,
            decoration: TextDecoration.none,
          ),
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
              padding:
                  const EdgeInsets.only(top: .87, bottom: .58) *
                  (MediaQuery.textScalerOf(context).scale(17) / 17),
              child: Toned(
                on: true,
                child: Text(
                  subtitle,
                  // The last line ends with its letters: what it would have under them stands over the first, as in Apple's row.
                  textHeightBehavior: const TextHeightBehavior(
                    applyHeightToLastDescent: false,
                  ),
                  style: const TextStyle(
                    fontSize: 13,
                    height: 18.2 / 13,
                    leadingDistribution: TextLeadingDistribution.even,
                    decoration: TextDecoration.none,
                  ).merge(grey),
                ),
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
  final GlobalKey? chosen;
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
      final row = widget.chosen?.currentContext?.findRenderObject();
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

// Lets the menu of [showGlassMenu] fold back into the widget it came out of. Its route is over as soon as it closes, and a popover shuts at once
// when its route is no longer the one on top.
class _FoldsBack extends StatefulWidget {
  const _FoldsBack({required this.open, required this.child});

  final bool open;
  final Widget child;

  @override
  State<_FoldsBack> createState() => _FoldsBackState();
}

class _FoldsBackState extends State<_FoldsBack> {
  Completer<void>? _folding;

  void _hold() {
    final route = ModalRoute.of(context);
    if (widget.open ||
        _folding != null ||
        route is! StayRoute ||
        route.isActive) {
      return;
    }
    _folding = Completer();
    RawPopover.stayOpenWhile(context, _folding!.future);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _hold();
  }

  @override
  void didUpdateWidget(_FoldsBack old) {
    super.didUpdateWidget(old);
    _hold();
  }

  // Folded back, the menu is built no more.
  @override
  void dispose() {
    _folding?.complete();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
