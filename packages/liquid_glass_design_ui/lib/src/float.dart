import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/gestures.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart'
    show
        RawButton,
        RawControlActions,
        RawHaptics,
        RawMotion,
        RawPopover,
        RawPopoverPadding,
        RawPopoverPlacement,
        RawPopoverTrigger,
        RawWidgetsLocalizations;

import 'alert.dart' show glassDimDark, glassDimLight;
import 'beside_open.dart';
import 'button.dart' show GlassButtonSize;
import 'change.dart' show clearTurnsDark, GlassPanel;
import 'desk_menu.dart';
import 'draggable.dart' show Carry, CarryScope;
import 'enter.dart' show giveBack, keyboardNow;
import 'fold.dart' show halfAt;
import 'glass.dart';
import 'hover.dart';
import 'laws.dart' show GlassKind;
import 'lifted.dart';
import 'line.dart';
import 'lists.dart' show MenuAsked, RowGround, RowGroundPainter;
import 'menu.dart' show GlassMenu, MenuCheck, MenuPlaces, MenuWords;
import 'nav.dart' show offWordsAt;
import 'opened_by.dart' show openedByKeys;
import 'over_all.dart';
import 'resize.dart';
import 'menu_icons.dart';
import 'menu_item.dart';
import 'menu_panels.dart';
import 'menu_press.dart';
import 'ring.dart';
import 'row_picture.dart';
import 'rows.dart';
import 'run.dart';
import 'sizes.dart';
import 'source.dart' show boxIn;
import 'submenu.dart';
import 'tone.dart' show ColourOnGlass, GlassTextTone, glassTextStyle;
import 'tones.dart';
import 'unfold.dart' show GlassUnfold, PressSource, UnfoldHold;
import 'squircle.dart';
import 'too_soon.dart';

// Measured on Apple's context menus: where the menu comes, at the accessibility sizes, and beside the middle.
/// Lifts [child] out of the page under a finger that rests on it, and shows a menu of [items] with it, as iOS shows a context menu.
///
/// Under the finger [child] grows a little, with a shadow round it. Held for .42 s, on an iPad for .35 s, it opens, also when the finger goes after that: the page
/// dims as it does under an alert, [child] lifts to 1.14 times its size with a soft shadow under it, and the menu comes out from behind it,
/// 20 below it where [child] is in the upper half of the screen, 20 above it in the lower half. The finger can go on into the rows and choose
/// one by letting go there; a tap beside them, Escape or the system's back put it all away. Where lifted [child] and the menu don't fit
/// together, [child] moves and the rows scroll. A long click of a mouse or a trackpad lifts [child] as a finger does, and so do Shift+F10, the
/// menu key and a screen reader's "Show menu". A right click shows the menu alone at the pointer, as the button comes down, and a row that it
/// is let go on is chosen.
///
/// To a screen reader [child] stays one thing. A row, a card or a button in it keeps its name and its tap, and has the long press, the [items]
/// and "Show menu" as actions of its own.
///
/// A [preview] comes out of [child] instead, larger or smaller than it, and goes back into it: a photo's whole picture out of its square, a
/// message out of its row. The menu is always below it. One too long for the room there goes off the screen's foot: moved up, it makes the
/// preview smaller until it is all in sight, and then its rows scroll. On a wider screen the menu is beside the preview, which moves aside
/// for it.
///
/// On macOS, Windows and Linux a mouse, a trackpad, the keyboard and a screen reader get a desktop's menu instead, as a Mac draws it: at the
/// pointer (or under [child] from the keys), nothing lifted, rows 24 high in 13-point words, a check column for [GlassMenuItem.checked], a
/// shortcut column for [GlassMenuItem.shortcut], the row under the pointer or the arrows in an accent capsule, typed letters going to a
/// row, and submenus beside their row on hover. On a Mac it opens as the right button comes down, or the left one with Control, and a row the
/// button is let go on is chosen. A finger or a pen gets the menu above, everywhere.
///
/// The menu is 250 wide, its rows 42 high, 21 between groups, its labels 17 points; at the accessibility sizes it is as wide as the screen
/// allows and has no icons. It stands under a [child] near the middle of the screen, under its trailing side when [child] is
/// beside the middle, under its leading side when it is before it. A row of [GlassMenuItem.submenu] lays its rows over the menu.
///
/// On a wide screen it has the sizes of an iPad's, as a [GlassMenu] has: 224 wide, or 236 with a submenu in it, rows 38 high and labels 15
/// points. A submenu opens beside it, level with its row; the arrow keys go in and out. Where a long menu fits neither under [child] nor over
/// it, it stands beside [child].
///
/// Round a [GlassDraggable] the same hold carries [child] off too: as the finger goes on, the menu closes and [child] goes along.
///
/// [child] itself is lifted, not a copy of it: its place in the page stays empty meanwhile, and what it holds, a video or words typed in a
/// field, goes on. When it is gone from the page before the menu is, as after a row that deletes it, it fades where it was.
///
/// ```dart
/// GlassContextMenu(
///   items: [
///     GlassMenuItem(label: 'Copy', icon: const Icon(Symbols.content_copy), onPressed: copy),
///     GlassMenuItem(label: 'Share', icon: const Icon(Symbols.ios_share), onPressed: share),
///     const GlassMenuItem.divider(),
///     GlassMenuItem(label: 'Delete', icon: const Icon(Symbols.delete), isDestructiveAction: true, onPressed: delete),
///   ],
///   child: photo,
/// )
/// ```
class GlassContextMenu extends StatefulWidget {
  /// Creates it.
  const GlassContextMenu({
    super.key,
    required this.items,
    this.preview,
    this.previewShape = const RoundedSuperellipseBorder(
      borderRadius: BorderRadius.all(Radius.circular(20)),
    ),
    this.onPreviewTap,
    this.brightness,
    this.semanticLabel,
    required this.child,
  });

  /// The rows of the menu, in order. With none it does not open.
  final List<GlassMenuItem> items;

  /// What comes out of [child], centred where [child] is; [child] itself, a little larger, when null.
  ///
  /// It is laid out at the size it wants, 600 high at most and as wide as the screen but 20 on either side; on a wider screen 343 by 480 at
  /// most. It is built as the hold begins, so that a picture in it is there when the menu opens; until it is, [child] stands in for it.
  final Widget? preview;

  /// The outline of what is lifted: it is clipped to it, and its shadow follows it.
  final ShapeBorder previewShape;

  /// Called on a tap of what is lifted, once the menu has begun to close; a tap there only closes it when null.
  final VoidCallback? onPreviewTap;

  /// Light or dark glass; the platform's when null.
  final Brightness? brightness;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// What is held.
  final Widget child;

  @override
  State<GlassContextMenu> createState() => _GlassContextMenuState();

  /// Shows the menu of the [GlassContextMenu] around [context] alone, hanging from the foot of [context]'s box at its leading side, as a
  /// pull-down menu does: for a button inside [child] that opens the menu with a tap.
  static void showBelow(BuildContext context) => context
      .findAncestorStateOfType<_GlassContextMenuState>()
      ?._openBelow(context);
}

// Apple's, frame by frame (three holds): the tile starts to grow about .16 s after the finger comes down and is 1.075 of its size .65 s
// after it (181 at 183 ms, 185 at 316, 189 at 450, 193 at 650), and lifts about .78 s after it (767, 781, 863 ms), also when the finger goes
// before, from .43 s on; when it goes at .40 s it was a tap. The page dims as under
// an alert, in about .2 s; the tile goes from the hold's size to 1.144 (206 of 180) in about .17 s. Closing, the tile goes all the way back
// to its own size in about .18 s, a point short of it and back by .37 s, and the dim is gone in about .28 s.
const _holds = Duration(milliseconds: 420),
    _opens = Duration(milliseconds: 360),
    _growth = Duration(milliseconds: 650),
    _press = 1.075;

// On an iPad (iPadOS 27.2, 18 holds) all of that comes sooner: gone at .342 s it was no hold, gone at .351 s the menu comes, and it takes the
// finger about .15 s earlier than on an iPhone (.79 to .81 s after it came down, where that is .94 to .99).
double _pace(BuildContext context) =>
    MediaQuery.sizeOf(context).shortestSide >= 600 ? .825 : 1;

// The hold's growth: nothing for the first .16 s of the .65, then 1 - (1 - x)^1.3 of the rest, within half a point of Apple's.
class _Grow extends Curve {
  const _Grow();

  @override
  double transformInternal(double t) =>
      t < .25 ? 0 : 1 - math.pow(1 - (t - .25) / .75, 1.3).toDouble();
}

// A long press that also tells that it has lost its finger to something else: Flutter's tells it only of a finger that went past its own 18
// points, and a list takes one before that.
class _Hold extends LongPressGestureRecognizer {
  _Hold();

  // How long a finger is held until it counts.
  Duration rest = _holds;

  @override
  Duration? get deadline => rest;

  // The finger was lost after the hold, which Flutter's doesn't tell either.
  VoidCallback? onLost;

  @override
  void handlePrimaryPointer(PointerEvent event) {
    super.handlePrimaryPointer(event);
    if (event is PointerCancelEvent) onLost?.call();
  }

  @override
  void rejectGesture(int pointer) {
    final lost =
        pointer == primaryPointer && state == GestureRecognizerState.possible;
    super.rejectGesture(pointer);
    if (lost) onLongPressCancel?.call();
  }
}

final _comes = SpringDescription.withDampingRatio(
      mass: 1,
      stiffness: 600,
      ratio: .82,
    ),
    _goes = SpringDescription.withDampingRatio(
      mass: 1,
      stiffness: 730,
      ratio: .82,
    ),
    // A preview of its own comes out of what is held: the box's height and top within .7 of a point of Apple's.
    _flies = SpringDescription.withDampingRatio(
      mass: 1,
      stiffness: 504,
      ratio: .82,
    );
final _calm = SpringDescription.withDampingRatio(mass: 1, stiffness: 600);
const _touch = {
  PointerDeviceKind.touch,
  PointerDeviceKind.stylus,
  PointerDeviceKind.invertedStylus,
  PointerDeviceKind.unknown,
};

// It lies in an overlay, not a route: a route that comes cancels the finger that opened it, which goes on into the rows.
class _GlassContextMenuState extends State<GlassContextMenu>
    with TickerProviderStateMixin, ClosesOnResize {
  late final _hold = AnimationController(vsync: this, duration: _growth)
    ..addListener(_rise);
  late final _grown = _hold.drive(CurveTween(curve: const _Grow()));
  late final _shown = AnimationController.unbounded(vsync: this)
    ..addStatusListener(_settled)
    ..addListener(_follow);
  final _menu = MenuController(), _over = OverlayPortalController();
  final _inside = FocusNode(
    debugLabel: 'GlassContextMenu',
    skipTraversal: true,
  );
  final _rows = OpenedRows();
  final _carry = Carry();
  // What is held, which goes from its place in the page into the menu's layer and back, the preview, and the menu's layer.
  final _held = GlobalKey(debugLabel: 'GlassContextMenu child'),
      _ahead = GlobalKey(debugLabel: 'GlassContextMenu preview'),
      _layer = GlobalKey(debugLabel: 'GlassContextMenu layer');
  Timer? _soon;
  Afterimage? _left;
  // Whether what is held is in the menu's layer, and whether the popover has closed before it was back: the rest of its way it goes in the layer
  // in which it grew under the finger.
  bool _away = false,
      _ends = false,
      _going = false,
      _keys = false,
      _slides = false,
      _gone = false,
      _desk = false,
      _rightClicked = false; // whether a right click opened the Mac's menu
  DeskAnchor? _deskAt;
  Color? _ground;
  FocusNode? _before; // what had the keyboard as a Mac's menu opened
  final _opener = DeskHeld(); // the press that opened it, while it is down
  // Where it was in the page when it was lifted, and where that place is now.
  Rect _rest = Rect.zero, _home = Rect.zero;

  // How large it is laid out, which isn't how large it is drawn on a sheet short of its full height.
  Size _laid = Size.zero;
  Offset? _point;
  double _pressed = 1, _from = 1;
  List<GlassMenuItem> _items = const [];

  bool get _enabled => widget.items.any((e) => e.isRow || e.isIcons);

  // Gone from the page with its menu open: what was seen of both stays a moment, and fades.
  @override
  void deactivate() {
    final layer = _layer.currentContext?.findRenderObject();
    if (_left case final left? when layer is RenderKeptLayer) {
      if (layer.picture(View.of(context).devicePixelRatio)
          case final picture?) {
        left.show(picture);
      }
    }
    super.deactivate();
  }

  @override
  void activate() {
    super.activate();
    _left?.drop();
  }

  @override
  void dispose() {
    _soon?.cancel();
    _left?.leave();
    _hold.dispose();
    _shown.dispose();
    _inside.dispose();
    _opener.dispose();
    super.dispose();
  }

  // What it shows changes with the app's rows while it is open.
  @override
  void didUpdateWidget(GlassContextMenu old) {
    super.didUpdateWidget(old);
    if (_menu.isOpen && !_going && _enabled) _items = widget.items;
  }

  // Kept, but not shown, as a tab behind another is: nothing moves there.
  bool get _hidden => !TickerMode.valuesOf(context).enabled;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_ends || !_hidden) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _ends && _hidden) _closed();
    });
  }

  void _down(LongPressDownDetails details) {
    if (_enabled && !_menu.isOpen && !_ends && Moves.of(context) == Moves.all) {
      _gone = false;
      _hold
        ..duration = _growth * _pace(context)
        ..forward();
    }
  }

  void _cancel() {
    if (!_menu.isOpen) _hold.reverse();
  }

  // As it grows, what is held is over the page, or what is painted after it would hide its edges and its shadow.
  void _rise() {
    final over = _grown.value > 0;
    if (over == _over.isShowing || _away) return;
    final place = _place();
    if (place == null) return;
    setState(() {
      _rest = place;
      over ? _over.show() : _over.hide();
    });
  }

  // Held long enough: it opens at the end of its growth, whether the finger stays or goes.
  void _heldLong(LongPressStartDetails details) {
    if (!_enabled) return;
    _soon?.cancel();
    _soon = Timer(_opens * _pace(context), () {
      if (!mounted || !_enabled) return _cancel();
      RawHaptics.of(context).longPress?.call();
      _open();
    });
  }

  // The mouse that opened it can go on to a row, as a finger can.
  Offset _clicked = Offset.zero;

  void _clickDown(Offset at) {
    _open(at: at);
    _clicked = at;
  }

  void _clickMove(Offset at) {
    _slides = _slides || (at - _clicked).distance > 10;
    if (_slides) _rows.point(at);
  }

  void _clickUp(Offset at) {
    if (_slides) _rows.choose(at);
    _slides = false;
  }

  // On a Mac it chooses by the row that it is let go on, once it has gone further than a step.
  void _deskDown(Offset at) {
    _openDesk(at: at);
    _clicked = at;
    _slides = false;
  }

  void _deskMove(Offset at) =>
      _slides = _slides || (at - _clicked).distance > 4;

  void _deskUp(Offset at) {
    _opener.lift(moved: _slides);
    _slides = false;
  }

  // The finger that opened it chooses a row only once it has gone on from where it was: letting go where it opened, over a row that has come
  // under it, chooses nothing.
  void _slide(LongPressMoveUpdateDetails e) {
    if (_carry.on) return _carry.move(e.globalPosition);
    final slides = _slides || e.offsetFromOrigin.distance > 10;
    if (slides && !_slides && _carry.can) {
      _soon?.cancel();
      _carry
        ..start(e.globalPosition - e.offsetFromOrigin)
        ..move(e.globalPosition);
      setState(() => _gone = true);
      if (_menu.isOpen) return _close();
      // What carries it off shows it from here on, so nothing of it goes back to its place.
      _hold.value = 0;
      return;
    }
    _slides = slides;
    if (_slides) _rows.point(e.globalPosition);
  }

  void _letGo(LongPressEndDetails e) {
    if (_carry.on) return _carry.end(e.velocity);
    if (_slides) _rows.choose(e.globalPosition);
    _slides = false;
  }

  // Where its place in the page is now, on the overlay.
  Rect? _place() {
    final overlay = overlayOver(context).context.findRenderObject(),
        box = context.findRenderObject();
    if (overlay is! RenderBox || box is! RenderBox || !box.hasSize) return null;
    _laid = box.size;
    return boxIn(box, overlay);
  }

  // It flies back to its place, also when that has moved meanwhile.
  void _follow() {
    if (!_going || !_away) return;
    final home = _place();
    if (home != null && home != _home) setState(() => _home = home);
  }

  void _open({Offset? at, bool keys = false}) {
    if (!_enabled || _ends || (_menu.isOpen && !_going)) return;
    final overlay = overlayOver(context),
        layer = overlay.context.findRenderObject(),
        place = _place();
    if (layer is! RenderBox || place == null) return;
    _soon?.cancel();
    _slides = false;
    _rest = _home = place;
    _point = at == null ? null : layer.globalToLocal(at);
    _pressed = 1 + (_press - 1) * _grown.value;
    _items = widget.items;
    _keys = keys;
    _going = _gone = false;
    if (!_menu.isOpen) _menu.open();
    // Under Reduce Motion a preview of its own comes and goes over the page, and what was held stays in it.
    setState(() {
      _away =
          _point == null &&
          (widget.preview == null || Moves.of(context) == Moves.all);
      if (_away && _over.isShowing) _over.hide();
    });
    if (_point == null) _left ??= Afterimage(overlay, context);
    _run(1);
    _enter();
  }

  void _openBelow(BuildContext trigger) {
    final box = trigger.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return;
    if (deskMenuFor(context, null)) {
      return _openDesk(
        below: box.localToGlobal(Offset.zero) & box.size,
        keys: openedByKeys(trigger),
      );
    }
    final rtl = Directionality.of(trigger) == TextDirection.rtl;
    _open(
      at: box.localToGlobal(
        rtl
            ? box.size.bottomRight(const Offset(0, 6))
            : box.size.bottomLeft(const Offset(0, 6)),
      ),
    );
  }

  // From the keys or a screen reader: a desktop's menu under [child], its first row marked; else [child] lifts.
  void _openFromKeys() {
    final box = context.findRenderObject();
    if (deskMenuFor(context, null) && box is RenderBox && box.hasSize) {
      return _openDesk(
        below: box.localToGlobal(Offset.zero) & box.size,
        keys: true,
      );
    }
    _open(keys: true);
  }

  // A desktop's menu at a point or under a rect, both global.
  void _openDesk({Offset? at, Rect? below, bool keys = false}) {
    if (!_enabled || (_menu.isOpen && !_desk && !_going)) return;
    final overlay = overlayOver(context).context.findRenderObject();
    if (overlay is! RenderBox) return;
    _items = widget.items;
    if (!_desk) _before = keyboardNow();
    setState(() {
      _desk = true;
      _rightClicked = at != null;
      _keys = keys;
      _away = false;
      _deskAt = at != null
          ? DeskAnchor.point(overlay.globalToLocal(at))
          : DeskAnchor.below(
              overlay.globalToLocal(below!.topLeft) & below.size,
            );
    });
    if (!_menu.isOpen) _menu.open();
  }

  void _closeDesk() {
    if (!_desk) return;
    giveBack(_before);
    _menu.close();
    setState(() {
      _desk = false;
      _deskAt = null;
    });
  }

  @override
  void closeForResize() => _close();

  // Closed by the popover itself, by a scroll, a turned screen or a route over it, it goes back as well, unless nobody sees it.
  void _closed() {
    if (_away && !_hidden) {
      _over.show();
      setState(() => _ends = true);
      if (!_going) _back();
      return;
    }
    if (_ends) _over.hide();
    _ends = false;
    _left?.remove();
    _left = null;
    if (!_away && !_going && !_desk) return;
    _going = false;
    _shown.value = 0;
    _hold.value = 0;
    setState(() {
      _away = _desk = false;
      _deskAt = null;
    });
  }

  // Going, what is lifted shrinks from where it is all the way to its own size, not to the hold's.
  void _close() {
    if (_desk) return _closeDesk();
    if (_menu.isOpen && !_going) _back();
  }

  void _back() {
    setState(() {
      _going = true;
      _from = _shown.value.clamp(.001, 1.0);
      _home = _place() ?? _home;
    });
    _run(0);
  }

  void _run(double to) {
    final moves = Moves.of(context);
    if (moves == Moves.none) {
      _shown.value = to;
      return _settled(AnimationStatus.completed);
    }
    _shown.animateWith(
      SpringSimulation(
        moves == Moves.calm
            ? _calm
            : to == 0
            ? _goes
            : widget.preview != null && _away
            ? _flies
            : _comes,
        _shown.value,
        to,
        _shown.velocity,
        snapToEnd: true,
      ),
    );
  }

  // It is back: first what was held is in the page again, then the menu's layer goes.
  void _settled(AnimationStatus status) {
    if (status != AnimationStatus.completed || !_going || !mounted) return;
    _hold.value = 0;
    setState(() => _away = false);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _away) return;
      _menu.close();
      _closed();
    });
  }

  // The keyboard goes in once the rows are there: onto the first one after a key or a screen reader, else onto the menu itself, so that the
  // arrows go from there.
  void _enter([int tries = 30]) {
    SchedulerBinding.instance
      ..addPostFrameCallback((_) {
        if (!mounted || !_menu.isOpen || _going) return;
        if (_inside.context == null) {
          return tries > 0 ? _enter(tries - 1) : null;
        }
        final first = _keys
            ? _inside.traversalDescendants
                  .where(
                    (node) =>
                        node.canRequestFocus &&
                        !node.skipTraversal &&
                        node.context
                                ?.findAncestorWidgetOfExactType<GlassRow>() !=
                            null,
                  )
                  .firstOrNull
            : null;
        (first ?? _inside).requestFocus();
      })
      ..ensureVisualUpdate();
  }

  KeyEventResult _key(FocusNode node, KeyEvent event) {
    if (!_enabled || !_asksForMenu(event)) return KeyEventResult.ignored;
    _openFromKeys();
    return KeyEventResult.handled;
  }

  // Where the popover's surface starts: the safe area's corner. What is lifted is laid out over the whole overlay from there.
  Offset _corner(BuildContext context) {
    final pad = MediaQuery.paddingOf(context),
        more = RawPopoverPadding.of(context);
    return Offset(pad.left + more.left, pad.top + more.top);
  }

  // It is built as the hold begins, and goes on as it is when the menu opens.
  Widget? get _preview => switch (widget.preview) {
    final preview? => KeyedSubtree(key: _ahead, child: preview),
    null => null,
  };

  // Whether it lies over the page and grows under the finger.
  bool get _grows => _over.isShowing && !_ends;

  // What is held, in the page and in the menu's layer.
  Widget get _child => CarryScope(
    key: _held,
    carry: _enabled ? _carry : null,
    child: CustomPaint(
      // Off its card, a row has the card's colour under it.
      painter: RowGroundPainter((_away || _grows) && !_gone ? _ground : null),
      child: MenuAsked(asked: _desk && _rightClicked, child: widget.child),
    ),
  );

  // Whether the rows are half there.
  bool get _readable {
    final v = _shown.value;
    return (_point != null || Moves.of(context) != Moves.all
            ? v
            : liftComes(v)) >=
        .5;
  }

  // Laid out from [corner].
  Widget _stage(BuildContext context, Offset corner) {
    if (_desk && _deskAt != null) {
      return deskStage(
        context,
        DeskMenu(
          items: _items,
          anchor: _deskAt!,
          onClose: _closeDesk,
          brightness: widget.brightness,
          label: widget.semanticLabel,
          keys: _keys,
          held: _opener,
        ),
      );
    }
    final size = MediaQuery.sizeOf(context),
        dark =
            (widget.brightness ?? MediaQuery.platformBrightnessOf(context)) ==
            Brightness.dark;
    final calm = Moves.of(context) != Moves.all, point = _point;
    final dimmed = point != null
        ? null
        : AnimatedBuilder(
            animation: _shown,
            builder: (context, _) {
              // The dim comes and goes a little behind what is lifted (.39 of it 57 ms into the lift, .57 at 87, .75 at 120;
              // going, .29 gone at 66 ms, .53 at 100, .8 at 150).
              final dim = dark ? glassDimDark : glassDimLight,
                  v = _shown.value.clamp(0.0, 1.0),
                  way = calm
                      ? v
                      : _going
                      ? 1 - math.pow(1 - v, 2)
                      : math.pow(v, 1.3);
              return ColoredBox(color: dim.withValues(alpha: dim.a * way));
            },
          );
    return SizedBox.expand(
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: -corner.dx,
            top: -corner.dy,
            width: size.width,
            height: size.height,
            child: IgnorePointer(
              ignoring: _going,
              child: TooSoon(
                when: () => !_readable,
                rows: _rows,
                child: KeptLayer(
                  key: _layer,
                  child: Stack(
                    children: [
                      Positioned.fill(
                        // Pulled beside it, an iPad's goes and the page scrolls; an iPhone's stays, and only a tap closes it.
                        child: BesideOpen(
                          open: !_going,
                          pulls: wideMenus(context),
                          onLeave: _close,
                          child: dimmed,
                        ),
                      ),
                      Positioned.fill(
                        child: Focus(
                          focusNode: _inside,
                          includeSemantics: false,
                          child: _Lifted(
                            animation: _shown,
                            calm: calm,
                            whole:
                                _keys ||
                                MediaQuery.accessibleNavigationOf(context),
                            close: _close,
                            rest: _rest,
                            home: _home,
                            laid: _laid,
                            pressed: _pressed,
                            going: _going,
                            gone: _gone,
                            from: _from,
                            point: point,
                            items: _items,
                            preview: _preview,
                            shape: Squircle.border(widget.previewShape),
                            onPreviewTap: widget.onPreviewTap,
                            brightness: widget.brightness,
                            label: widget.semanticLabel,
                            rows: _rows,
                            child: _away
                                // The keys stay in the menu, and are free to go back to what is held as it goes.
                                ? ExcludeFocus(
                                    excluding: !_going,
                                    child: _child,
                                  )
                                : const SizedBox(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final enabled = _enabled,
        words = RawWidgetsLocalizations.of(context),
        click = MenuByClick._isRound(context);
    _ground = RowGround.of(context);
    return RawPopover(
      controller: _menu,
      useRootOverlay: goesOver(context),
      trigger: RawPopoverTrigger.manual,
      arrowKeyNavigation: true,
      // As in a [GlassMenu].
      tabCloses: false,
      focusOnOpen: false,
      blockSemantics: true,
      // A tap beside it only closes it; on its way back one counts again.
      consumeOutsideTaps: !_going,
      placement: const RawPopoverPlacement(
        matchAnchorWidth: false,
        margin: 0,
        flip: false,
      ),
      positionDelegate: (c) => c.bounds.topLeft,
      motion: RawMotion.none,
      // Escape, a press beside it, the system's back: it goes the way it came.
      onOpenChangeRequested: (request) {
        if (!request.open) _close();
        return false;
      },
      onOpenChanged: (on) => on ? null : _closed(),
      overlayBuilder: (context, _) => _ends
          ? const SizedBox()
          : OverScreen(builder: (context) => _stage(context, _corner(context))),
      anchorBuilder: (context, _) {
        final held = _child;
        Widget region = OverlayPortal.overlayChildLayoutBuilder(
          controller: _over,
          overlayLocation: placeOver(context),
          overlayChildBuilder: (context, page) => _ends
              ? ExcludeFocus(
                  child: OverScreen(
                    builder: (context) => _stage(context, Offset.zero),
                  ),
                )
              : Stack(
                  children: [
                    if (_preview case final preview?)
                      Positioned.fill(
                        child: LiftAhead(
                          at: _rest.center,
                          most: _Place.mostOf(
                            _Place.boundsOf(context, _rest.center),
                            wideMenus(context),
                          ),
                          child: ExcludeFocus(child: preview),
                        ),
                      ),
                    Transform(
                      transform: page.childPaintTransform,
                      child: Align(
                        alignment: Alignment.topLeft,
                        child: SizedBox.fromSize(
                          size: page.childSize,
                          // Its place in the page goes on hearing the fingers.
                          child: IgnorePointer(
                            child: AnimatedBuilder(
                              animation: _hold,
                              builder: (context, child) => Transform.scale(
                                scale: 1 + (_press - 1) * _grown.value,
                                child: child,
                              ),
                              child: CustomPaint(
                                painter: HoldShadow(
                                  _grown,
                                  Squircle.border(widget.previewShape),
                                  Directionality.of(context),
                                ),
                                child: held,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
          child: _away || _grows ? SizedBox.fromSize(size: _laid) : held,
        );
        region = RawGestureDetector(
          // A screen reader's long press is the one on the node below, with the child's words.
          excludeFromSemantics: true,
          gestures: {
            // On a desktop's sizes a mouse gets a desktop's menu.
            if (enabled && !deskMenuFor(context, PointerDeviceKind.mouse))
              MenuPress: GestureRecognizerFactoryWithHandlers<MenuPress>(
                MenuPress.new,
                (r) => r
                  ..opens = ((event) => event.buttons == kSecondaryButton)
                  ..onPress = _clickDown
                  ..onMove = _clickMove
                  ..onUp = _clickUp
                  ..onLost = () => _slides = false,
              ),
            if (enabled && !click)
              _Hold: GestureRecognizerFactoryWithHandlers<_Hold>(
                _Hold.new,
                (r) => r
                  ..rest = _holds * _pace(context)
                  ..supportedDevices = {
                    ..._touch,
                    // A long click of an iPad's mouse or trackpad is a hold.
                    if (!deskMenuFor(context, PointerDeviceKind.mouse))
                      PointerDeviceKind.mouse,
                  }
                  ..onLongPressDown = _down
                  ..onLongPressCancel = _cancel
                  ..onLongPressStart = _heldLong
                  ..onLongPressMoveUpdate = _slide
                  ..onLongPressEnd = _letGo
                  ..onLost = _carry.cancel,
              ),
          },
          child: GestureDetector(
            // All of the child answers, where it draws nothing too.
            behavior: enabled ? HitTestBehavior.opaque : null,
            excludeFromSemantics: true,
            onSecondaryTapUp: enabled
                ? (e) => deskMenuFor(context, e.kind)
                      ? _openDesk(at: e.globalPosition)
                      : _open(at: e.globalPosition)
                : null,
            child: region,
          ),
        );
        // Without rows too: what is held stays the same, with its state, as they come and go.
        final desk = enabled && deskMenuFor(context, PointerDeviceKind.mouse);
        region = RawGestureDetector(
          behavior: desk ? HitTestBehavior.opaque : null,
          excludeFromSemantics: true,
          gestures: {
            if (desk)
              MenuPress: GestureRecognizerFactoryWithHandlers<MenuPress>(
                MenuPress.new,
                (r) => r
                  ..opens = _asksOnMac
                  ..onPress = _deskDown
                  ..onMove = _deskMove
                  ..onUp = _deskUp
                  ..onLost = () => _slides = false,
              ),
          },
          child: region,
        );
        if (click) return region;
        region = Focus(
          canRequestFocus: false,
          skipTraversal: true,
          includeSemantics: false,
          onKeyEvent: _key,
          child: region,
        );
        if (MenuToldOutside._isRound(context)) return region;
        // What is held is one thing to a screen reader, in its own words, with its tap if it has one, and what its menu does.
        return RawControlActions(
          onLongPress: enabled ? _openFromKeys : null,
          onLongPressHint: words.showMenuTooltip,
          actions: {
            if (enabled) ...{
              ...menuActions(context, widget.items),
              CustomSemanticsAction(label: words.showMenuTooltip):
                  _openFromKeys,
            },
          },
          child: region,
        );
      },
    );
  }
}

// The press that asks for a context menu on a Mac: the right button's, or the left one's with Control. AppKit opens the menu as it comes down,
// other systems as it is let go.
bool _asksOnMac(PointerDownEvent event) =>
    defaultTargetPlatform == TargetPlatform.macOS &&
    (event.buttons == kSecondaryButton ||
        event.buttons == kPrimaryButton &&
            HardwareKeyboard.instance.isControlPressed);

// Shift+F10 or the menu key.
bool _asksForMenu(KeyEvent event) {
  if (event is! KeyDownEvent) return false;
  final keys = HardwareKeyboard.instance, key = event.logicalKey;
  return key == LogicalKeyboardKey.contextMenu ||
      key == LogicalKeyboardKey.f10 &&
          keys.isShiftPressed &&
          !keys.isControlPressed &&
          !keys.isAltPressed &&
          !keys.isMetaPressed;
}

/// Round a control with a [GlassContextMenu] in it, not round it: the control has the focus, and tells a screen reader what the menu does.
class MenuToldOutside extends StatelessWidget {
  /// Creates it.
  const MenuToldOutside({super.key, required this.child});

  /// What has such controls in it.
  final Widget child;

  static bool _isRound(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_Told>() != null;

  // The menu lies below what has the focus.
  static KeyEventResult _key(FocusNode _, KeyEvent event) {
    final focused = FocusManager.instance.primaryFocus?.context;
    if (focused == null || !_asksForMenu(event)) return KeyEventResult.ignored;
    final menu = _menuIn(focused);
    if (menu == null || !menu._enabled) return KeyEventResult.ignored;
    menu._openFromKeys();
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) => _Told(
    child: Afterimages(
      child: Focus(
        canRequestFocus: false,
        skipTraversal: true,
        includeSemantics: false,
        onKeyEvent: _key,
        child: child,
      ),
    ),
  );
}

// The first [GlassContextMenu] in [context].
_GlassContextMenuState? _menuIn(BuildContext context) {
  _GlassContextMenuState? menu;
  void find(Element e) {
    if (menu != null) return;
    if (e case StatefulElement(:final _GlassContextMenuState state)) {
      menu = state;
    } else {
      e.visitChildElements(find);
    }
  }

  find(context as Element);
  return menu;
}

/// Round a [GlassContextMenu] that by itself only a click opens: a finger's hold does something else there, and for the keys and a screen
/// reader somebody else asks for it, with [openMenuIn].
class MenuByClick extends InheritedWidget {
  /// Creates it.
  const MenuByClick({super.key, required super.child});

  static bool _isRound(BuildContext context) =>
      context.getInheritedWidgetOfExactType<MenuByClick>() != null;

  @override
  bool updateShouldNotify(MenuByClick old) => false;
}

/// Opens the first [GlassContextMenu] in [context], hanging from the foot of what is in it.
void openMenuIn(BuildContext context) {
  final menu = _menuIn(context);
  menu?._openBelow(menu.context);
}

class _Told extends InheritedWidget {
  const _Told({required super.child});

  @override
  bool updateShouldNotify(_Told old) => false;
}

// Measured on Apple's.
/// The red of a glass menu's row that destroys something: the system red in light and dark mode, whose hue it keeps while its shade follows the
/// glass (see [ColourOnGlass]), and as it shows with more contrast.
const menuRed = Tones(
  Color(0xFFFF383C),
  Color(0xFFFF4245),
  Color(0xFFE5132A),
  Color(0xFFFF8488),
);

// 20 from what is lifted to the menu and from the screen's padding; the menu 250 wide with 10 above and below its rows, rows 42 high at 17
// points (80 at 33), groups 21 apart with a line in the middle of the gap, 24 and 25 short of the sides. An icon's middle 40 from the menu's
// leading side, the label 64 from it, or 28 in a row without an icon; a submenu's chevron 30 from the trailing side. A submenu's heading lies
// a little above the row that opened it, with the row's icon and a chevron down.
const _gap = 20.0, _margin = 20.0;

/// How far over the row that opened it a submenu's heading stands, the row [down] the menu: 3.6 over one 52 down, 4.8 over one 94 down.
double menuUp(double down) => 2.1 + .0287 * down;

/// How high a touch menu grows at most; a longer one scrolls, its foot clipped (12 to 24 rows on phones 874 and 956 high and on an iPad 1,210
/// high; 10 rows, 440, don't).
const tallestMenu = 520.0;

enum _Slot { preview, menu, sub }

// Where the menu stands, set as it is laid out and read as it is painted: the corner of it at what is lifted, and the point of it that comes
// out from behind what was held.
class _Spot extends LiftedSpot {
  Alignment from = Alignment.topCenter, grows = Alignment.topCenter;

  // How many points of the menu are out of sight under a preview of its own, which gives them when the rows are moved up.
  double hidden = 0;
}

class _Lifted extends StatefulWidget {
  const _Lifted({
    required this.animation,
    required this.calm,
    required this.whole,
    required this.close,
    required this.rest,
    required this.home,
    required this.laid,
    required this.pressed,
    required this.going,
    required this.gone,
    required this.from,
    required this.point,
    required this.items,
    required this.preview,
    required this.shape,
    required this.onPreviewTap,
    required this.brightness,
    required this.label,
    required this.rows,
    required this.child,
  });

  final Animation<double> animation;
  // Nothing moves: it only comes and goes.
  final bool calm;
  // For the keys and a screen reader the menu is all in sight at once.
  final bool whole;
  final VoidCallback close;
  final Rect rest, home;
  final Size laid;
  final double pressed;
  // Going, and how far it had come out when it began to go.
  final bool going;
  // Carried off by the finger.
  final bool gone;
  final double from;
  final Offset? point;
  final List<GlassMenuItem> items;
  final Widget? preview;
  final ShapeBorder shape;
  final VoidCallback? onPreviewTap;
  final Brightness? brightness;
  final String? label;
  final OpenedRows rows;
  final Widget child;

  @override
  State<_Lifted> createState() => _LiftedState();
}

class _LiftedState extends State<_Lifted>
    with JustOpened, MenuPanels, TickerProviderStateMixin {
  final _spot = _Spot();
  // How much of its height a preview of its own has given to the menu, of what the menu needs.
  late final _given = AnimationController.unbounded(
    vsync: this,
    value: widget.whole ? 1 : 0,
  );
  late final _rows = GivingScroll(_given, () => _spot.hidden);
  late final _came = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 200),
  );
  bool _gives = false;
  final _ground = GlobalKey(debugLabel: 'GlassContextMenu');
  final _panel = GlobalKey(debugLabel: 'GlassContextMenu menu');
  final _keys = <GlassMenuItem, GlobalKey>{};
  GlassMenuItem? _sub;
  double _subTop = 0;

  @override
  Brightness? get brightness => widget.brightness;

  @override
  bool get showing => !widget.going;

  @override
  RenderObject? get subGround => _ground.currentContext?.findRenderObject();

  @override
  Alignment get held => _spot.from;

  @override
  void didUpdateWidget(_Lifted old) {
    super.didUpdateWidget(old);
    if (!widget.going) return _renew(old.items, widget.items);
    subs = const [];
    _sub = null;
  }

  @override
  void dispose() {
    _rows.dispose();
    _given.dispose();
    _came.dispose();
    super.dispose();
  }

  // The rows have changed while it shows: a submenu that is open goes on with the ones in the same places.
  void _renew(List<GlassMenuItem> was, List<GlassMenuItem> now) {
    if (identical(was, now)) return;
    renew(was, now);
    for (final (i, item) in was.indexed) {
      final key = _keys.remove(item);
      if (key != null && i < now.length) _keys[now[i]] = key;
    }
    if (_sub case final sub?) {
      final at = was.indexOf(sub);
      _sub = at < 0 ? null : now.elementAtOrNull(at);
      if (!(_sub?.opens ?? false)) _sub = null;
    }
  }

  // Under a preview that hides part of it, also a menu whose rows all have room can be moved.
  void _measured(Duration _) {
    if (mounted && _gives != _spot.hidden > 0) {
      setState(() => _gives = !_gives);
    }
  }

  // Once the keys are on a row, they can go to all of them.
  void _focused(bool on) {
    if (on && _spot.hidden > 0 && _given.value < 1) {
      _given.animateTo(1, duration: const Duration(milliseconds: 200));
    }
  }

  @override
  void choose(VoidCallback act) {
    widget.close();
    act();
  }

  void _open(GlassMenuItem entry) {
    final row = _keys[entry]?.currentContext?.findRenderObject(),
        panel = _panel.currentContext?.findRenderObject();
    if (row is! RenderBox || panel is! RenderBox) return;
    setState(() {
      _sub = entry;
      _subTop = row.localToGlobal(Offset.zero, ancestor: panel).dy;
    });
    opens();
  }

  void _shut() => setState(() => _sub = null);

  VoidCallback? _does(GlassMenuItem e) => switch (e.onPressed) {
    null => null,
    final act when e.closeOnActivate => () => choose(act),
    final act => () => stay(act),
  };

  Widget _row(
    GlassMenuItem e, {
    required bool big,
    required bool checks,
    required Color ink,
    required TextStyle Function(double opacity) grey,
    bool heading = false,
  }) {
    final more = e.opens,
        icon = big ? null : e.icon,
        act = heading
            ? _shut
            : more
            ? () => _open(e)
            : _does(e);
    return MenuRow(
      key: more && !heading ? _keys.putIfAbsent(e, GlobalKey.new) : null,
      label: e.label!,
      subtitle: e.subtitle,
      grey: grey(act == null ? .3 : 1),
      checked: e.on,
      mixed: e.mixed,
      checks: checks,
      icon: icon,
      icons: icon != null,
      onTap: act,
      waits: heading ? () => justOpened : null,
      color: ink,
      destructive: e.isDestructiveAction,
      more: more ? (heading ? AxisDirection.down : AxisDirection.right) : null,
      strong: heading,
    );
  }

  Widget _menu(
    List<GlassMenuItem> items, {
    required double width,
    required double size,
    required bool big,
    required Color ink,
    required TextStyle Function(double opacity) grey,
    GlassMenuItem? heading,
    bool faded = false,
    Key? key,
  }) {
    final lines = menuLines(items, least: big ? 4 : 2),
        checks = lines.any((e) => e.on != null);
    // The rows scroll with the room over and under them, so that a long menu's foot is what is cut off.
    final rows = RowsScope(
      opened: widget.rows,
      label: heading?.label ?? widget.label,
      child: SingleChildScrollView(
        primary: false,
        controller: heading == null ? _rows : null,
        physics: heading == null && _gives
            ? const AlwaysScrollableScrollPhysics()
            : null,
        child: Padding(
          padding: const EdgeInsets.all(menuPad),
          child: MenuArrows(
            icons: lines.any((e) => e.isIcons),
            child: GlassRows(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (heading != null) ...[
                    _row(
                      heading,
                      big: big,
                      checks: checks,
                      ink: ink,
                      grey: grey,
                      heading: true,
                    ),
                    MenuLine(ink: ink),
                  ],
                  for (final e in lines)
                    if (e.isRow)
                      _row(e, big: big, checks: checks, ink: ink, grey: grey)
                    else if (e.isDivider)
                      MenuLine(ink: ink)
                    else if (e.isHeading)
                      MenuHeading(e.label!, checks: checks, grey: grey(1))
                    else if (e.isIcons)
                      MenuIcons(items: e.items!, ink: ink, onTap: _does)
                    else
                      SizedBox(height: menuIconsApart(wide: false)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    return GlassPanel(
      thin: .75,
      child: Glass(
        key: key,
        shape: const GlassShape.rounded(34),
        brightness: widget.brightness,
        child: SizedBox(
          width: width,
          child: heading != null
              ? SubmenuRows(heading: size / 17 * 42 + 2 * menuPad, child: rows)
              : AnimatedOpacity(
                  opacity: faded ? .4 : 1,
                  duration: const Duration(milliseconds: 150),
                  child: rows,
                ),
        ),
      ),
    );
  }

  // An iPad's: its own measures, and submenus beside it, from which it draws back a little.
  Widget _wideMenu(double width, double dark, double strong) => AnimatedScale(
    scale: subs.isEmpty ? 1 : subBack,
    alignment: held,
    duration: const Duration(milliseconds: 150),
    child: GlassPanel(
      thin: .75,
      child: Glass(
        shape: const GlassShape.rounded(28),
        brightness: widget.brightness,
        child: SizedBox(
          width: width,
          child: panel(
            0,
            SingleChildScrollView(
              controller: _rows,
              physics: _gives ? const AlwaysScrollableScrollPhysics() : null,
              padding: const EdgeInsets.all(8),
              child: rows(context, widget.items, true, dark, strong),
            ),
          ),
        ),
      ),
    ),
  );

  Widget _lifted() => GestureDetector(
    onTap: () => widget.onPreviewTap == null
        ? widget.close()
        : choose(widget.onPreviewTap!),
    child: LiftedBox(
      animation: widget.animation,
      spot: _spot,
      rest: widget.laid,
      going: widget.going,
      gone: widget.gone,
      from: widget.from,
      shape: widget.shape,
      came: _came,
      stayed: widget.calm && widget.preview != null,
      held: widget.child,
      preview: switch (widget.preview) {
        final preview? => ExcludeFocus(child: preview),
        null => null,
      },
    ),
  );

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.textScalerOf(context).scale(17),
        big = size >= 28,
        bounds = _Place.boundsOf(context, widget.point ?? widget.rest.center),
        wide = wideMenus(context)
            ? math.min(menuWidthOn(context, widget.items), bounds.width)
            : null,
        width = big ? bounds.width : math.min(menuWidth, bounds.width);
    final sub = _sub;
    WidgetsBinding.instance.addPostFrameCallback(_measured);
    final lifted = TonesChange(
      brightness: widget.brightness,
      builder: (context, dark, strong) {
        final ink = menuInk.at(dark, strong);
        TextStyle grey(double opacity) => glassTextStyle(
          GlassTextTone.secondary,
          dark,
          strong,
          opacity: opacity,
        );
        Widget menu = wide != null
            ? _wideMenu(wide, dark, strong)
            : _menu(
                widget.items,
                width: width,
                size: size,
                big: big,
                ink: ink,
                grey: grey,
                faded: sub != null,
                key: _panel,
              );
        // Under a submenu the menu draws back a little, 4 points on each side, and its rows grey.
        if (sub != null) {
          menu = Semantics(
            onTap: _shut,
            child: GestureDetector(
              excludeFromSemantics: true,
              onTap: () => justOpened ? null : _shut(),
              child: AbsorbPointer(
                child: Transform.scale(scale: (width - 8) / width, child: menu),
              ),
            ),
          );
        }
        final laid = CustomMultiChildLayout(
          delegate: _Place(
            given: _given,
            animation: widget.calm
                ? kAlwaysCompleteAnimation
                : widget.animation,
            rest: widget.rest,
            home: widget.home,
            pressed: widget.pressed,
            lift: widget.calm ? 1 : liftedBy,
            going: widget.going,
            from: widget.from,
            bounds: bounds,
            custom: widget.preview != null,
            point: widget.point,
            rtl: Directionality.of(context) == TextDirection.rtl,
            spot: _spot,
            subTop: _subTop,
            wide: wide,
            scroll: _rows,
          ),
          children: [
            if (widget.point == null)
              LayoutId(id: _Slot.preview, child: _lifted()),
            LayoutId(
              id: _Slot.menu,
              child: AnimatedBuilder(
                animation: widget.animation,
                builder: (context, child) {
                  final t = widget.animation.value, from = widget.from;
                  return Opacity(
                    // Beside what is lifted it comes and goes with a preview.
                    opacity: widget.calm || widget.point != null
                        ? t.clamp(0.0, 1.0)
                        : !widget.going
                        ? liftComes(t)
                        : from <= 0
                        ? 0
                        : liftComes(from) * liftStays(t / from),
                    child: Transform.scale(
                      scale: widget.calm
                          ? 1
                          : widget.point == null
                          ? .2 + .8 * t
                          : .4 + .6 * t,
                      alignment: _spot.grows,
                      child: child,
                    ),
                  );
                },
                child: menu,
              ),
            ),
            LayoutId(
              id: _Slot.sub,
              child: Submenu(
                item: sub,
                builder: (context, sub) => _menu(
                  sub.items!,
                  width: width,
                  size: size,
                  big: big,
                  ink: ink,
                  grey: grey,
                  heading: sub,
                ),
              ),
            ),
          ],
        );
        return wide == null
            ? laid
            : RowsScope(
                opened: widget.rows,
                label: widget.label,
                child: Stack(
                  key: _ground,
                  fit: StackFit.expand,
                  children: [laid, ...subsBeside(dark, strong)],
                ),
              );
      },
    );
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      onFocusChange: _focused,
      child: lifted,
    );
  }
}

class _Place extends MultiChildLayoutDelegate {
  _Place({
    required this.given,
    required this.animation,
    required this.rest,
    required this.home,
    required this.pressed,
    required this.lift,
    required this.going,
    required this.from,
    required this.bounds,
    required this.custom,
    required this.point,
    required this.rtl,
    required this.spot,
    required this.subTop,
    required this.wide,
    required this.scroll,
  }) : super(relayout: Listenable.merge([animation, given]));

  // How much of what the menu needs a preview of its own has given it.
  final Animation<double> given;
  final Animation<double> animation;

  // Where what is held was in the page, and where that place is now.
  final Rect rest, home;

  // How much larger it was under the finger, and how much larger it is lifted.
  final double pressed, lift;
  final bool going;
  final double from;
  final Rect bounds;
  final bool custom, rtl;
  final Offset? point;
  final _Spot spot;
  final double subTop;

  // The menu's width on a wider screen, where it can stand beside what is lifted; null on a phone.
  final double? wide;

  // How far such a menu scrolls.
  final ScrollController scroll;

  // Inside the screen's padding (and the keyboard), 20 from it, and inside the half of a folding screen that what is held, [at], is in.
  static Rect boundsOf(BuildContext context, Offset at) {
    final media = MediaQuery.of(context),
        pad = media.padding,
        size = media.size,
        room = Rect.fromLTRB(
          pad.left,
          pad.top,
          size.width - pad.right,
          size.height - math.max(pad.bottom, media.viewInsets.bottom),
        ),
        half = halfAt(context, at);
    return (half == null ? room : room.intersect(half)).deflate(_margin);
  }

  // How much larger what is held is lifted: less than [lift] when that would not leave half the room for the menu.
  double get _grown => math.max(
    0.0,
    math.min(
      lift,
      math.min(
        bounds.width / math.max(rest.width, 1),
        bounds.height / 2 / math.max(rest.height, 1),
      ),
    ),
  );

  // How large a preview of its own may be: beside its menu 343 by 480; over it as wide as there is room and as high as leaves 170 for the menu,
  // which may go down to the screen's padding then. That is 600 high on a screen of 420 by 912, as Apple's.
  static BoxConstraints mostOf(Rect bounds, bool wide) {
    final over = bounds.height + _margin - _gap - 170;
    return BoxConstraints(
      maxWidth: wide ? math.min(343, bounds.width) : bounds.width,
      maxHeight: math.max(0, math.min(wide ? 480 : 600, over)),
    );
  }

  // Where what is lifted, [shown] large, and a menu [wide] beside it start: the menu after it, or before it where there is no room. A preview
  // of its own has it on its right also from right to left, and moves aside for it, both as Apple's. Null where it has no room.
  ({double shown, double menu})? _aside(Size shown, double wide) {
    final left = (rest.center.dx - shown.width / 2)
            .clamp(
              bounds.left,
              math.max(bounds.left, bounds.right - shown.width),
            )
            .toDouble(),
        after = left + shown.width + _gap,
        before = left - _gap - wide;
    final fits = [
      if (after + wide <= bounds.right) after,
      if (before >= bounds.left) before,
    ];
    if (fits.isNotEmpty) {
      return (shown: left, menu: rtl && !custom ? fits.last : fits.first);
    }
    final moved = bounds.right - wide - _gap - shown.width;
    return custom && moved >= bounds.left
        ? (shown: moved, menu: bounds.right - wide)
        : null;
  }

  // The box of what is lifted, [t] of the way to [place]: out of its place in the page as it was under the finger, back into it as it is.
  Rect _boxAt(double t, Rect place) {
    final held = Rect.fromCenter(
      center: rest.center,
      width: rest.width * pressed,
      height: rest.height * pressed,
    );
    if (!going) return Rect.lerp(held, place, t)!;
    // Under Reduce Motion it is back at once.
    if (animation == kAlwaysCompleteAnimation) return custom ? place : home;
    return Rect.lerp(home, Rect.lerp(held, place, from), t / from)!;
  }

  @override
  void performLayout(Size size) {
    final t = animation.value;
    Size? shown;
    if (hasChild(_Slot.preview)) {
      shown = layoutChild(
        _Slot.preview,
        custom
            ? mostOf(bounds, wide != null)
            : BoxConstraints.tight(rest.size * _grown),
      );
    }
    // On a wider screen a menu stands beside a preview of its own, and so does one with too many rows for the room under and over what is
    // lifted.
    final aside = switch (wide) {
      final wide? when shown != null => _aside(shown, wide),
      _ => null,
    };
    final room = switch (shown) {
      // Under a preview of its own it may go off the screen's foot: moved up it is all there. The preview keeps a part of the room then.
      _? when custom && aside == null => bounds.height * .7,
      final shown? when aside == null => bounds.height - shown.height - _gap,
      _ => bounds.height,
    };
    final menu = layoutChild(
      _Slot.menu,
      BoxConstraints(
        maxWidth: bounds.width,
        maxHeight: math.max(0.0, math.min(room, tallestMenu)),
      ),
    );
    double clampIn(double v, double lo, double hi) =>
        v.clamp(lo, math.max(lo, hi));
    late Offset at;
    final point = this.point;
    if (point != null || shown == null) {
      // The menu alone, its leading top corner at the pointer, or its trailing one where it would not fit.
      final p = point ?? rest.center, wide = menu.width;
      var x = rtl ? p.dx - wide : p.dx;
      if (x + wide > bounds.right || x < bounds.left) {
        x = rtl ? p.dx : p.dx - wide;
      }
      final below = p.dy + menu.height <= bounds.bottom;
      spot.from = spot.grows = Alignment(x < p.dx ? 1 : -1, below ? -1 : 1);
      at = Offset(
        clampIn(x, bounds.left, bounds.right - wide),
        clampIn(
          below ? p.dy : p.dy - menu.height,
          bounds.top,
          bounds.bottom - menu.height,
        ),
      );
    } else {
      var top = clampIn(
        rest.center.dy - shown.height / 2,
        bounds.top,
        bounds.bottom - shown.height,
      );
      var left = clampIn(
        rest.center.dx - shown.width / 2,
        bounds.left,
        bounds.right - shown.width,
      );
      // Under what is in the upper half of the room, over what is in the lower half; always under a preview of its own.
      var below = custom || rest.center.dy < bounds.center.dy + .5;
      double? beside;
      if (aside != null) {
        // All its rows, also those that wouldn't show.
        final high = menu.height + scroll.position.maxScrollExtent,
            under = top + shown.height + _gap + high <= bounds.bottom,
            over = top - _gap - high >= bounds.top;
        if (custom || !under && !over) {
          (shown: left, menu: beside) = aside;
        } else if (below ? !under : !over) {
          below = !below;
        }
      }
      if (beside != null) {
        // Level with it, which goes up as far as the menu needs.
        if (custom) {
          top = clampIn(top, bounds.top, bounds.bottom - menu.height);
        }
      } else {
        // What is lifted makes room for the menu.
        top = below
            ? clampIn(
                top,
                bounds.top,
                bounds.bottom - menu.height - _gap - shown.height,
              )
            : math.min(
                bounds.bottom - shown.height,
                math.max(top, bounds.top + menu.height + _gap),
              );
      }
      var place = Rect.fromLTWH(left, top, shown.width, shown.height);
      final off = place.center.dx - bounds.center.dx,
          side = off.abs() < bounds.width / 10 ? 0.0 : off.sign;
      spot
        ..hidden = custom && beside == null
            ? math.max(0, place.bottom + _gap + menu.height - bounds.bottom)
            : 0
        ..less = 1 - spot.hidden * given.value / math.max(shown.height, 1);
      // Smaller for the menu it keeps the side the menu is at.
      place = Alignment(side, -1).inscribe(shown * spot.less, place);
      spot
        ..place = place
        ..box = _boxAt(t, place);
      positionChild(_Slot.preview, place.topLeft);
      if (beside != null) {
        spot.from = spot.grows = Alignment(beside > left ? -1 : 1, -1);
        at = Offset(
          beside,
          clampIn(top, bounds.top, bounds.bottom - menu.height),
        );
      } else {
        spot
          ..from = Alignment(side, below ? -1 : 1)
          ..grows = Alignment(0, below ? -1 : 1);
        at = Offset(
          clampIn(
            side == 0
                ? place.center.dx - menu.width / 2
                : (side > 0 ? place.right - menu.width : place.left),
            bounds.left,
            bounds.right - menu.width,
          ),
          below ? place.bottom + _gap : place.top - _gap - menu.height,
        );
      }
      // It comes from behind the middle of what was held, and goes back there.
      final comes = at + spot.grows.alongSize(menu);
      at += Offset.lerp((going ? home : rest).center, comes, t)! - comes;
    }
    positionChild(_Slot.menu, at);
    if (hasChild(_Slot.sub)) {
      final sub = layoutChild(
        _Slot.sub,
        BoxConstraints(maxWidth: bounds.width, maxHeight: bounds.height),
      );
      positionChild(
        _Slot.sub,
        Offset(
          at.dx,
          clampIn(
            at.dy + subTop - menuUp(subTop) - menuPad,
            bounds.top,
            bounds.bottom - sub.height,
          ),
        ),
      );
    }
  }

  @override
  bool shouldRelayout(_Place old) =>
      old.rest != rest ||
      old.home != home ||
      old.pressed != pressed ||
      old.lift != lift ||
      old.going != going ||
      old.from != from ||
      old.bounds != bounds ||
      old.custom != custom ||
      old.point != point ||
      old.rtl != rtl ||
      old.subTop != subTop ||
      old.wide != wide ||
      old.animation != animation;
}

// Measured on Apple's.
/// A row of a glass menu, the context menu's or the edit menu's: an icon in a box at the start when the menu shows [icons], the
/// [label] in 17 points, and a chevron where it opens more ([more]). 42 high at 17 points, 80 at 33; [color] dims to a
/// third when it does nothing, and a row that destroys something ([destructive]) is in [menuRed]. Lies in a [GlassRows].
class MenuRow extends StatelessWidget {
  /// Creates it.
  const MenuRow({
    super.key,
    required this.label,
    this.subtitle,
    this.grey,
    this.checked,
    this.mixed = false,
    this.checks = false,
    this.icon,
    this.icons = false,
    required this.onTap,
    this.waits,
    required this.color,
    this.destructive = false,
    this.more,
    this.strong = false,
  });

  /// What it says.
  final String label;

  /// A second line under the [label], in [grey].
  final String? subtitle;

  /// The secondary tone on the menu's glass.
  final TextStyle? grey;

  /// Whether it is on, for a row that toggles.
  final bool? checked;

  /// Whether it is neither: a line in the check's place.
  final bool mixed;

  /// Whether the menu leaves room for a check before every row.
  final bool checks;

  /// Its mark, in a box of [MenuPlaces.icon] at the start.
  final Widget? icon;

  /// Whether the menu leaves the box for a mark, so that the labels line up.
  final bool icons;

  /// What a tap does; null: nothing, and it shows so.
  final VoidCallback? onTap;

  /// See [GlassRow.waits].
  final ValueGetter<bool>? waits;

  /// Its ink.
  final Color color;

  /// Whether it destroys something: its icon and label are then in [menuRed], and [color] is for its chevron.
  final bool destructive;

  /// Where its chevron points, when it opens more.
  final AxisDirection? more;

  /// Whether its label is semibold, as a submenu's heading.
  final bool strong;

  @override
  Widget build(BuildContext context) {
    const places = MenuPlaces.phone;
    final scaler = MediaQuery.textScalerOf(context),
        size = scaler.scale(17),
        shown = onTap == null ? color.withValues(alpha: color.a * .3) : color,
        inked = menuInked(
          ink: color,
          destructive: destructive,
          off: onTap == null,
        );
    return GlassRow.internal(
      onTap: onTap,
      waits: waits,
      checked: checked,
      child: MenuCheck(
        checked: checked,
        mixed: mixed,
        marks: checks,
        ink: shown,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight:
                places.row(size / 17) + (subtitle == null ? 0 : 18 * size / 17),
          ),
          child: Padding(
            padding: EdgeInsetsDirectional.only(
              start: places.start(size / 17, checks: checks),
              end: more != null ? 0 : 29 - menuPad,
            ),
            child: Row(
              children: [
                if (icons) ...[
                  inked(
                    (ink) => IconTheme.merge(
                      data: IconThemeData(
                        size: 22,
                        color: ink,
                        applyTextScaling: true,
                      ),
                      child: SizedBox(
                        width: places.icon(size / 17),
                        child: Center(
                          child: switch (icon) {
                            final icon? => RowPicture(child: icon),
                            null => null,
                          },
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: places.gap),
                ],
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      vertical: places.over * size / 17,
                    ),
                    child: MenuWords(
                      label: label,
                      subtitle: subtitle,
                      weight: strong ? FontWeight.w600 : null,
                      inked: inked,
                      grey: grey,
                    ),
                  ),
                ),
                if (more case final way?)
                  SizedBox(
                    width: places.chevron(size / 17),
                    child: Center(
                      child: MenuChevron(
                        way: way,
                        color: shown,
                        height: 8.7 * size / 17,
                        weight: 1.7 * size / 17,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Measured on Apple's.
/// The line between a glass menu's groups: 1 high in a gap of 21, [ink] at 8 per cent, 24 from the menu's sides.
/// [above] and [below] change the gap around it.
class MenuLine extends StatelessWidget {
  /// A phone's.
  const MenuLine({
    super.key,
    required this.ink,
    this.above = 10,
    this.below = 10,
  }) : _side = 24 - menuPad;

  /// An iPad's: in a gap of 17, 20 from either side of a menu whose rows are 8 from it.
  const MenuLine.wide({super.key, required this.ink})
    : above = 8,
      below = 8,
      _side = 12;

  /// Its ink, before its alpha.
  final Color ink;

  /// The room over it and under it.
  final double above, below;
  final double _side;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(_side, above, _side, below),
    child: SizedBox(
      height: 1,
      width: double.infinity,
      child: ColoredBox(color: ink.withValues(alpha: .08)),
    ),
  );
}

/// A glass menu's sides: the room between its edge and its rows.
const double menuPad = 10;

// Measured on Apple's.
/// A glass menu's width, but at the largest text sizes.
const double menuWidth = 250;

/// A menu's chevron: pointing to the end of the line ([AxisDirection.right]; to the left in a right-to-left text), to its start
/// ([AxisDirection.left]) or down. Its ink is [height] high and a little over half as wide, in lines of [weight].
class MenuChevron extends StatelessWidget {
  /// Creates it.
  const MenuChevron({
    super.key,
    required this.way,
    required this.color,
    this.height = 10.7,
    this.weight = 2,
  }) : ink = null;

  /// Creates one that is drawn with [ink], as a step in the glass it lies on (see [glassStepPaint]).
  const MenuChevron.inked({
    super.key,
    required this.way,
    required Paint this.ink,
    this.height = 10.7,
    this.weight = 2,
  }) : color = const Color(0xFF000000);

  /// Where it points.
  final AxisDirection way;

  /// Its ink.
  final Color color;

  /// What it is drawn with in place of [color].
  final Paint? ink;

  /// How high its ink is, pointing sideways; how wide, pointing down.
  final double height;

  /// How thick its lines are.
  final double weight;

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final way = switch (this.way) {
      AxisDirection.right when rtl => AxisDirection.left,
      AxisDirection.left when rtl => AxisDirection.right,
      final w => w,
    };
    final across = way == AxisDirection.up || way == AxisDirection.down,
        side = height * .56 + weight;
    return CustomPaint(
      size: across ? Size(height + weight, side) : Size(side, height + weight),
      painter: _ChevronPainter(way, color, weight, ink),
    );
  }
}

class _ChevronPainter extends CustomPainter {
  const _ChevronPainter(this.way, this.color, this.weight, this.ink);

  final Paint? ink;
  final AxisDirection way;
  final Color color;
  final double weight;

  @override
  void paint(Canvas canvas, Size size) {
    final w = weight / 2,
        r = Rect.fromLTRB(w, w, size.width - w, size.height - w);
    final (a, b, c) = switch (way) {
      AxisDirection.right => (r.topLeft, r.centerRight, r.bottomLeft),
      AxisDirection.left => (r.topRight, r.centerLeft, r.bottomRight),
      AxisDirection.down => (r.topLeft, r.bottomCenter, r.topRight),
      AxisDirection.up => (r.bottomLeft, r.topCenter, r.bottomRight),
    };
    canvas.drawPath(
      Path()
        ..moveTo(a.dx, a.dy)
        ..lineTo(b.dx, b.dy)
        ..lineTo(c.dx, c.dy),
      (switch (ink) {
          final ink? => Paint.from(ink),
          null => Paint()..color = color,
        })
        ..style = PaintingStyle.stroke
        ..strokeWidth = weight
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_ChevronPainter old) =>
      old.way != way ||
      old.color != color ||
      old.weight != weight ||
      old.ink?.color != ink?.color ||
      old.ink?.blendMode != ink?.blendMode;
}

// ---------------------------------------------------------------------------------------------------------------------------------------
// The split button, a design of our own.

const _splitInk = Tones(
  Color(0xFF000000),
  Color(0xFFFFFFFF),
  Color(0xFF000000),
  Color(0xFFFFFFFF),
);

/// A main action and, on the same capsule of glass, an arrow that opens a menu of the others, as Reply beside Reply All and Forward: the two
/// parted by a hairline, the menu unfolding out of the whole capsule.
///
/// The action and the arrow are two buttons: a tap, Enter or Space runs the action; the arrow, or Down on either, opens the menu, whose rows
/// the arrows go through, Enter chooses and Escape closes. With an iPad's sizes a mouse's second button opens it on either too. A screen reader
/// hears the action by [semanticLabel] (else its words) and the arrow as [menuLabel] (by default "More options", localised). Off when
/// [onPressed] is null, the action shows so and the arrow still opens the menu.
///
/// ```dart
/// GlassSplitButton(
///   label: const Text('Reply'),
///   onPressed: reply,
///   items: [
///     GlassMenuItem(label: 'Reply All', onPressed: replyAll),
///     GlassMenuItem(label: 'Forward', onPressed: forward),
///   ],
/// )
/// ```
class GlassSplitButton extends StatefulWidget {
  /// Creates it.
  const GlassSplitButton({
    super.key,
    required this.label,
    this.icon,
    required this.onPressed,
    required this.items,
    this.size = GlassButtonSize.medium,
    this.kind = GlassKind.regular,
    this.brightness,
    this.semanticLabel,
    this.menuLabel,
  });

  /// The action's words, mostly a [Text].
  final Widget label;

  /// Comes before [label].
  final Widget? icon;

  /// The action; off when null.
  final VoidCallback? onPressed;

  /// The menu's rows. The arrow is off when there are none.
  final List<GlassMenuItem> items;

  /// How large it is: the size of its words and the room round them, as a [GlassButton]'s.
  final GlassButtonSize size;

  /// Regular or clear glass. The menu is regular glass, so that it can be read over any page.
  final GlassKind kind;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  /// What a screen reader calls the action, in place of its words.
  final String? semanticLabel;

  /// What a screen reader calls the arrow and the menu; "More options", localised, when null.
  final String? menuLabel;

  @override
  State<GlassSplitButton> createState() => _GlassSplitButtonState();
}

class _GlassSplitButtonState extends State<GlassSplitButton> {
  // The arrow's own focus. The arrow takes the keyboard as it asks the menu to open, however it was pressed, so that the menu gives the
  // keyboard back to the arrow as it closes (with Escape, say), and not to the action, the first button under the menu's anchor.
  FocusNode? _arrow;
  final _press = PressSource();

  @override
  Widget build(BuildContext context) {
    final GlassSplitButton(
      :label,
      :icon,
      :onPressed,
      :items,
      :kind,
      :brightness,
      :semanticLabel,
      :menuLabel,
    ) = widget;
    final size = widget.size.at(context),
        words = RawWidgetsLocalizations.of(context),
        scaler = MediaQuery.textScalerOf(context),
        pad = size.padding.resolve(Directionality.of(context));
    final line = macSizesAt(context) ? 16 / 13 : 20 / 17,
        high = scaler.scale(size.text * line) + pad.vertical;
    final menuWords = menuLabel ?? words.splitButtonMenuLabel;
    return GlassMenu.internal(
      items: items,
      kind: kind,
      brightness: brightness,
      semanticLabel: menuWords,
      // The glass is no button: the action and the arrow are, and the arrow asks the menu to open.
      button: false,
      child: TonesChange(
        brightness: brightness,
        builder: (context, dark, strong) {
          final look = clearTurnsDark(context, kind) ? 1.0 : dark;
          final ink = _splitInk.at(look, strong), on = onPressed != null;
          final style = TextStyle(
            fontSize: size.text,
            fontWeight: FontWeight.w400,
            color: on ? ink : offWordsAt(look, strong),
            decoration: TextDecoration.none,
          );
          // Each half answers a pointer as a button in a group of a bar does: on a desktop a capsule 4 in from the half's edges, a 4.6 %
          // black or 4.8 % white, at once; on an iPad nothing before a press. Held, a capsule takes a tenth of the ink: on a desktop the
          // same, on an iPad as wide as the half and 4 in from its top and foot.
          final desk = presentsAsDesktop(context),
              tone = Color.lerp(
                const Color(0xFF000000),
                const Color(0xFFFFFFFF),
                look,
              )!,
              strength = .046 + .002 * look;
          Widget washed(Set<WidgetState> states, Widget child) {
            final off = states.contains(WidgetState.disabled),
                held = !off && states.contains(WidgetState.pressed);
            final over = !off && hoverShown(context, states);
            return Ring(
              shown: states.contains(WidgetState.focused),
              shape: const GlassShape.capsule(),
              child: Stack(
                fit: StackFit.passthrough,
                children: [
                  Positioned.fill(
                    child: Padding(
                      padding: desk
                          ? const EdgeInsets.all(4)
                          : const EdgeInsets.symmetric(vertical: 3.8),
                      child: DecoratedBox(
                        decoration: ShapeDecoration(
                          shape: const StadiumBorder(),
                          color: held
                              ? ink.withValues(alpha: .1)
                              : tone.withValues(alpha: over ? strength : 0),
                        ),
                      ),
                    ),
                  ),
                  child,
                ],
              ),
            );
          }

          // Down on either half opens the menu on its first row, as Enter or Space on the arrow does.
          KeyEventResult down(FocusNode node, KeyEvent event) {
            if (items.isEmpty ||
                event is! KeyDownEvent ||
                event.logicalKey != LogicalKeyboardKey.arrowDown) {
              return KeyEventResult.ignored;
            }
            GlassUnfold.ask(context, keys: true);
            return KeyEventResult.handled;
          }

          final action = RawButton(
            onPressed: onPressed,
            semanticLabel: semanticLabel,
            onKeyEvent: down,
            builder: (context, states, child) => washed(states, child!),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: high),
              child: Padding(
                padding: EdgeInsetsDirectional.only(
                  start: pad.left,
                  end: pad.left - 2,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 6,
                  children: [
                    if (icon != null)
                      IconTheme.merge(
                        data: IconThemeData(
                          size: scaler.scale(size.text + 2),
                          color: style.color,
                        ),
                        child: icon,
                      ),
                    DefaultTextStyle.merge(
                      style: style,
                      child: SystemLine.own(child: label),
                    ),
                  ],
                ),
              ),
            ),
          );
          // A click or a tap opens the menu with nothing marked; Enter, Space or a screen reader start the keyboard on its first row.
          final arrow = _press.wrap(
            RawButton(
              onPressed: items.isEmpty
                  ? null
                  : () {
                      if (_arrow case final arrow?
                          when !arrow.hasPrimaryFocus) {
                        arrow.requestFocus();
                        FocusManager.instance.applyFocusChangesIfNeeded();
                      }
                      GlassUnfold.ask(context, keys: _press.keys);
                    },
              semanticLabel: menuWords,
              onKeyEvent: down,
              builder: (context, states, child) => washed(states, child!),
              child: Builder(
                builder: (context) {
                  _arrow = Focus.maybeOf(context);
                  return ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: high,
                      minWidth: high * .9,
                    ),
                    child: Padding(
                      padding: EdgeInsetsDirectional.only(
                        start: pad.left - 4,
                        end: pad.left - 2,
                      ),
                      child: Center(
                        widthFactor: 1,
                        child: MenuChevron(
                          way: AxisDirection.down,
                          color: items.isEmpty ? offWordsAt(look, strong) : ink,
                          height: scaler.scale(size.text * .7),
                          weight: 2,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          );
          return GlassClipRSuperellipse(
            borderRadius: BorderRadius.circular(high / 2),
            // On a desktop what marks a half keeps in from the edge, and the keyboard's ring lies round it.
            clipBehavior: desk ? Clip.none : Clip.antiAlias,
            child: IntrinsicHeight(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  UnfoldHold.second(mouse: !desk, child: action),
                  Center(
                    child: SizedBox(
                      width: 1,
                      height: high * .52,
                      child: ColoredBox(color: ink.withValues(alpha: .18)),
                    ),
                  ),
                  UnfoldHold(mouse: !desk, child: arrow),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
