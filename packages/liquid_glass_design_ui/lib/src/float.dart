import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart'
    show
        RawButton,
        RawHaptics,
        RawMotion,
        RawPopover,
        RawPopoverPadding,
        RawPopoverPlacement,
        RawPopoverTrigger,
        RawWidgetsLocalizations;

import 'alert.dart' show glassDimDark, glassDimLight;
import 'button.dart' show GlassButtonSize;
import 'change.dart' show GlassPanel;
import 'desk_menu.dart';
import 'glass.dart';
import 'hover.dart';
import 'laws.dart' show GlassKind;
import 'menu.dart' show GlassMenu, MenuCheck, MenuWords;
import 'nav.dart' show offWordsAt;
import 'resize.dart';
import 'menu_item.dart';
import 'menu_panels.dart';
import 'ring.dart';
import 'rows.dart';
import 'run.dart';
import 'sizes.dart';
import 'submenu.dart';
import 'tone.dart' show ColourOnGlass, GlassTextTone, glassTextStyle;
import 'tones.dart';
import 'unfold.dart' show GlassUnfold, PressSource;

// Measured on Apple's context menus: where the menu comes, at the accessibility sizes, and beside the middle.
/// Lifts [child] out of the page under a finger that rests on it, and shows a menu of [items] with it, as iOS shows a context menu.
///
/// Under the finger [child] grows a little, and after about half a second the page dims as it does under an alert, [child] lifts to 1.14
/// times its size with a soft shadow under it, and the menu comes out of the side facing it, 20 below it, or 20 above it when there is no
/// room below. The finger can go on into the rows and choose one by letting go there; a tap beside them, Escape or the
/// system's back put it all away. Where lifted [child] and the menu don't fit together, [child] moves up and the rows scroll. A right click
/// shows the menu alone at the pointer; Shift+F10 and the menu key lift [child] as a finger does, and so does a screen reader's "Show menu".
///
/// On macOS, Windows and Linux a mouse, a trackpad, the keyboard and a screen reader get a desktop's menu instead, as a Mac draws it: at the
/// pointer (or under [child] from the keys), nothing lifted, rows 24 high in 13-point words, a check column for [GlassMenuItem.checked], a
/// shortcut column for [GlassMenuItem.shortcut], the row under the pointer or the arrows in an accent capsule, typed letters going to a
/// row, and submenus beside their row on hover. A finger or a pen gets the menu above, everywhere.
///
/// The menu is 250 wide, its rows 42 high, 21 between groups, its labels 17 points; at the accessibility sizes it is as wide as the screen
/// allows and has no icons. It stands under a [child] near the middle of the screen, under its trailing side when [child] is
/// beside the middle, under its leading side when it is before it. A row of [GlassMenuItem.submenu] lays its rows over the menu.
///
/// On a wide screen it has the sizes of an iPad's, as a [GlassMenu] has: 224 wide, or 236 with a submenu in it, rows 38 high and labels 15
/// points. A submenu opens beside it, level with its row; the arrow keys go in and out. Where a long menu fits neither under [child] nor over
/// it, it stands beside [child].
///
/// It lies in the [Overlay] over [child], which is hidden meanwhile; [preview], when given, is lifted in its place. What is lifted is a
/// second build of [child], as with Flutter's own context menu, and the keys don't go to it: give [child] no [GlobalKey] or [FocusNode] of
/// its own, as they can't be in two places.
///
/// ```dart
/// GlassContextMenu(
///   items: [
///     GlassMenuItem(label: 'Copy', icon: const Icon(Symbols.content_copy), onSelected: copy),
///     GlassMenuItem(label: 'Share', icon: const Icon(Symbols.ios_share), onSelected: share),
///     const GlassMenuItem.divider(),
///     GlassMenuItem(label: 'Delete', icon: const Icon(Symbols.delete), destructive: true, onSelected: delete),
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
      borderRadius: BorderRadius.all(Radius.circular(16)),
    ),
    this.onPreviewTap,
    this.brightness,
    this.semanticLabel,
    required this.child,
  });

  /// The rows of the menu, in order. With none it does not open.
  final List<GlassMenuItem> items;

  /// What is lifted in place of [child], at its own size and centred where [child] is; a larger [child] when null.
  final Widget? preview;

  /// The outline of what is lifted: it is clipped to it, and its shadow follows it.
  final ShapeBorder previewShape;

  /// Called on a tap of what is lifted, once the menu has begun to close; a tap there only closes it when null.
  final VoidCallback? onPreviewTap;

  /// Light or dark glass; the platform's when null.
  final Brightness? brightness;

  /// What a screen reader calls the menu.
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
// after it (181 at 183 ms, 185 at 316, 189 at 450, 193 at 650), and lifts about .78 s after it (767, 781, 863 ms). The page dims as under
// an alert, in about .2 s; the tile goes from the hold's size to 1.144 (206 of 180) in about .17 s. Closing, the tile goes all the way back
// to its own size in about .18 s, a point short of it and back by .37 s, and the dim is gone in about .28 s.
const _wait = Duration(milliseconds: 780), _press = 1.075, _lift = 206 / 180;

// The hold's growth: nothing for the first .16 s of the .65, then 1 - (1 - x)^1.3 of the rest, within half a point of Apple's.
class _Grow extends Curve {
  const _Grow();

  @override
  double transformInternal(double t) =>
      t < .25 ? 0 : 1 - math.pow(1 - (t - .25) / .75, 1.3).toDouble();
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
  late final _hold = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 650),
  );
  late final _shown = AnimationController.unbounded(vsync: this)
    ..addStatusListener(_settled);
  final _menu = MenuController();
  final _inside = FocusNode(
    debugLabel: 'GlassContextMenu',
    skipTraversal: true,
  );
  final _rows = OpenedRows();
  bool _away = false,
      _going = false,
      _keys = false,
      _slides = false,
      _desk = false;
  DeskAnchor? _deskAt;
  Rect _rest = Rect.zero;
  Offset? _point;
  double _pressed = 1, _from = 1;
  List<GlassMenuItem> _items = const [];

  bool get _enabled => widget.items.any((e) => e.label != null);

  @override
  void dispose() {
    _hold.dispose();
    _shown.dispose();
    _inside.dispose();
    super.dispose();
  }

  void _down(LongPressDownDetails details) {
    if (_enabled && !_menu.isOpen && Moves.of(context) == Moves.all) {
      _hold.forward();
    }
  }

  void _cancel() {
    if (!_menu.isOpen) _hold.reverse();
  }

  void _held(LongPressStartDetails details) {
    if (!_enabled) return;
    RawHaptics.of(context).longPress?.call();
    _open();
  }

  // The finger that opened it chooses a row only once it has gone on from where it was: letting go where it opened, over a row that has come
  // under it, chooses nothing.
  void _slide(LongPressMoveUpdateDetails e) {
    _slides = _slides || e.offsetFromOrigin.distance > 10;
    if (_slides) _rows.point(e.globalPosition);
  }

  void _letGo(LongPressEndDetails e) {
    if (_slides) _rows.choose(e.globalPosition);
    _slides = false;
  }

  void _open({Offset? at, bool keys = false}) {
    if (!_enabled || (_menu.isOpen && !_going)) return;
    final overlay = Overlay.of(context).context.findRenderObject(),
        box = context.findRenderObject();
    if (overlay is! RenderBox || box is! RenderBox || !box.hasSize) return;
    _rest = box.localToGlobal(Offset.zero, ancestor: overlay) & box.size;
    _point = at == null ? null : overlay.globalToLocal(at);
    _pressed = 1 + (_press - 1) * const _Grow().transform(_hold.value);
    _items = widget.items;
    _keys = keys;
    _going = false;
    if (!_menu.isOpen) _menu.open();
    setState(() => _away = _point == null);
    _run(1);
    _enter();
  }

  void _openBelow(BuildContext trigger) {
    final box = trigger.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return;
    if (deskMenuFor(context, null)) {
      return _openDesk(
        below: box.localToGlobal(Offset.zero) & box.size,
        keys: true,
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
    final overlay = Overlay.of(context).context.findRenderObject();
    if (overlay is! RenderBox) return;
    _items = widget.items;
    setState(() {
      _desk = true;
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
    _menu.close();
    setState(() {
      _desk = false;
      _deskAt = null;
    });
  }

  @override
  void closeForResize() => _close();

  // Closed by the popover itself, as when a route covers it: what was lifted is back in its place.
  void _closed() {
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
    if (!_menu.isOpen || _going) return;
    setState(() {
      _going = true;
      _from = _shown.value.clamp(.001, 1.0);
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
        moves == Moves.calm ? _calm : (to == 1 ? _comes : _goes),
        _shown.value,
        to,
        _shown.velocity,
      ),
    );
  }

  void _settled(AnimationStatus status) {
    if (status != AnimationStatus.completed || !_going || !mounted) return;
    _going = false;
    _shown.value = 0;
    _hold.value = 0;
    _menu.close();
    setState(() => _away = false);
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
    if (!_enabled || event is! KeyDownEvent) return KeyEventResult.ignored;
    final keys = HardwareKeyboard.instance, key = event.logicalKey;
    final shiftF10 =
        key == LogicalKeyboardKey.f10 &&
        keys.isShiftPressed &&
        !keys.isControlPressed &&
        !keys.isAltPressed &&
        !keys.isMetaPressed;
    if (key != LogicalKeyboardKey.contextMenu && !shiftF10) {
      return KeyEventResult.ignored;
    }
    _openFromKeys();
    return KeyEventResult.handled;
  }

  // Where the popover's surface starts: the safe area's corner. What is lifted is laid out over the whole overlay from there.
  Offset _corner(BuildContext context) {
    final pad = MediaQuery.paddingOf(context),
        more = RawPopoverPadding.of(context);
    return Offset(pad.left + more.left, pad.top + more.top);
  }

  Widget _stage(BuildContext context) {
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
        ),
      );
    }
    final corner = _corner(context),
        size = MediaQuery.sizeOf(context),
        dark =
            (widget.brightness ?? MediaQuery.platformBrightnessOf(context)) ==
            Brightness.dark;
    final calm = Moves.of(context) != Moves.all, point = _point;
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
              child: AnimatedBuilder(
                animation: _shown,
                builder: (context, child) => Opacity(
                  opacity: calm ? _shown.value.clamp(0.0, 1.0) : 1,
                  child: child,
                ),
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        excludeFromSemantics: true,
                        onTap: _close,
                        child: point != null
                            ? null
                            : AnimatedBuilder(
                                animation: _shown,
                                builder: (context, _) {
                                  // The dim comes and goes a little behind what is lifted (.39 of it 57 ms into the lift, .57 at 87, .75 at 120;
                                  // going, .29 gone at 66 ms, .53 at 100, .8 at 150).
                                  final dim = dark
                                          ? glassDimDark
                                          : glassDimLight,
                                      v = _shown.value.clamp(0.0, 1.0),
                                      way = _going
                                          ? 1 - math.pow(1 - v, 2)
                                          : math.pow(v, 1.3);
                                  return ColoredBox(
                                    color: dim.withValues(
                                      alpha: dim.a * (calm ? 1 : way),
                                    ),
                                  );
                                },
                              ),
                      ),
                    ),
                    Positioned.fill(
                      child: Focus(
                        focusNode: _inside,
                        includeSemantics: false,
                        child: _Lifted(
                          animation: calm ? kAlwaysCompleteAnimation : _shown,
                          close: _close,
                          rest: _rest,
                          pressed: _pressed,
                          going: _going,
                          from: _from,
                          point: point,
                          items: _items,
                          preview: widget.preview,
                          shape: widget.previewShape,
                          onPreviewTap: widget.onPreviewTap,
                          brightness: widget.brightness,
                          label: widget.semanticLabel,
                          rows: _rows,
                          child: widget.child,
                        ),
                      ),
                    ),
                  ],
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
    final enabled = _enabled, words = RawWidgetsLocalizations.of(context);
    return RawPopover(
      controller: _menu,
      trigger: RawPopoverTrigger.manual,
      arrowKeyNavigation: true,
      focusOnOpen: false,
      blockSemantics: true,
      consumeOutsideTaps: true,
      motion: RawMotion.none,
      placement: const RawPopoverPlacement(
        matchAnchorWidth: false,
        margin: 0,
        flip: false,
      ),
      positionDelegate: (c) => c.bounds.topLeft,
      // Escape, a press beside it, the system's back: it goes the way it came.
      onOpenChangeRequested: (request) {
        if (!request.open) _close();
        return false;
      },
      onOpenChanged: (on) => on ? null : _closed(),
      overlayBuilder: (context, _) => _stage(context),
      anchorBuilder: (context, _) {
        Widget region = AnimatedBuilder(
          animation: _hold,
          builder: (context, child) => Transform.scale(
            scale: 1 + (_press - 1) * const _Grow().transform(_hold.value),
            child: child,
          ),
          child: widget.child,
        );
        region = RawGestureDetector(
          // A screen reader's long press is the one on the node below, with the child's words.
          excludeFromSemantics: true,
          gestures: {
            if (enabled)
              LongPressGestureRecognizer:
                  GestureRecognizerFactoryWithHandlers<
                    LongPressGestureRecognizer
                  >(
                    () => LongPressGestureRecognizer(
                      duration: _wait,
                      supportedDevices: _touch,
                    ),
                    (r) => r
                      ..onLongPressDown = _down
                      ..onLongPressCancel = _cancel
                      ..onLongPressStart = _held
                      ..onLongPressMoveUpdate = _slide
                      ..onLongPressEnd = _letGo,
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
        region = Focus(
          canRequestFocus: false,
          skipTraversal: true,
          includeSemantics: false,
          onKeyEvent: _key,
          child: Opacity(opacity: _away ? 0 : 1, child: region),
        );
        // One node: what is held, in its own words, with the long press and the action that show the menu.
        return Semantics(
          container: true,
          onLongPress: enabled ? _openFromKeys : null,
          onLongPressHint: enabled ? words.showMenuTooltip : null,
          customSemanticsActions: enabled
              ? {
                  CustomSemanticsAction(label: words.showMenuTooltip):
                      _openFromKeys,
                }
              : null,
          child: region,
        );
      },
    );
  }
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
// leading side, the label 65 from it, or 29 in a menu without icons; a submenu's chevron 30 from the trailing side. A submenu's heading lies
// a little above the row that opened it, with the row's icon and a chevron down.
const _gap = 20.0, _margin = 20.0;

/// How far over the row that opened it a submenu's heading stands, the row [down] the menu: 3.6 over one 52 down, 4.8 over one 94 down.
double menuUp(double down) => 2.1 + .0287 * down;

/// How high a touch menu grows at most; a longer one scrolls, its foot clipped (12 to 24 rows on phones 874 and 956 high and on an iPad 1,210
/// high; 10 rows, 440, don't).
const tallestMenu = 520.0;

enum _Slot { preview, menu, sub }

// Where the menu stands: the point of it that it comes out of, set as it is laid out and read as it is painted.
class _Spot {
  Alignment from = Alignment.topCenter;
}

class _Lifted extends StatefulWidget {
  const _Lifted({
    required this.animation,
    required this.close,
    required this.rest,
    required this.pressed,
    required this.going,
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
  final VoidCallback close;
  final Rect rest;
  final double pressed;
  // Going, and how far it had come out when it began to go.
  final bool going;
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

class _LiftedState extends State<_Lifted> with MenuPanels {
  final _spot = _Spot();
  final _ground = GlobalKey(debugLabel: 'GlassContextMenu');
  final _panel = GlobalKey(debugLabel: 'GlassContextMenu menu');
  final _keys = <GlassMenuItem, GlobalKey>{};
  final _scroll = ScrollController();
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
    if (!widget.going) return;
    subs = const [];
    _sub = null;
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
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
  }

  void _shut() => setState(() => _sub = null);

  Widget _row(
    GlassMenuItem e, {
    required bool icons,
    required bool checks,
    required Color ink,
    required TextStyle Function(double opacity) grey,
    bool heading = false,
  }) {
    final more = e.items != null,
        act = heading
            ? _shut
            : (more
                  ? () => _open(e)
                  : (e.onSelected == null
                        ? null
                        : () => choose(e.onSelected!)));
    return MenuRow(
      key: more && !heading ? _keys.putIfAbsent(e, GlobalKey.new) : null,
      label: e.label!,
      subtitle: e.subtitle,
      grey: grey(act == null ? .3 : 1),
      checked: e.checked,
      checks: checks,
      icon: icons ? e.icon : null,
      icons: icons,
      onTap: act,
      color: ink,
      destructive: e.destructive,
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
    final icons = !big && items.any((e) => e.icon != null),
        checks = items.any((e) => e.checked != null);
    // The rows scroll with the room over and under them, so that a long menu's foot is what is cut off.
    final rows = RowsScope(
      opened: widget.rows,
      label: heading?.label ?? widget.label,
      child: SingleChildScrollView(
        primary: false,
        child: Padding(
          padding: const EdgeInsets.all(menuPad),
          child: GlassRows(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (heading != null) ...[
                  _row(
                    heading,
                    icons: icons || (!big && heading.icon != null),
                    checks: checks,
                    ink: ink,
                    grey: grey,
                    heading: true,
                  ),
                  MenuLine(ink: ink),
                ],
                for (final e in items)
                  e.label == null
                      ? MenuLine(ink: ink)
                      : _row(
                          e,
                          icons: icons,
                          checks: checks,
                          ink: ink,
                          grey: grey,
                        ),
              ],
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
              controller: _scroll,
              padding: const EdgeInsets.all(8),
              child: rows(context, widget.items, true, dark, strong),
            ),
          ),
        ),
      ),
    ),
  );

  Widget _lifted() {
    final custom = widget.preview != null,
        shape = widget.shape,
        rtl = Directionality.of(context);
    return GestureDetector(
      onTap: () => widget.onPreviewTap == null
          ? widget.close()
          : choose(widget.onPreviewTap!),
      child: AnimatedBuilder(
        animation: widget.animation,
        builder: (context, child) {
          final t = widget.animation.value,
              seen = t.clamp(0.0, 1.0),
              lift = _Place.liftOf(widget.rest.size, _Place.boundsOf(context));
          final began = widget.pressed + (lift - widget.pressed) * widget.from;
          final scale = custom
              ? .9 + .1 * t
              : widget.going
              ? 1 + (began - 1) * t / widget.from
              : widget.pressed + (lift - widget.pressed) * t;
          return Transform.scale(
            scale: scale,
            child: Opacity(
              opacity: custom ? seen : 1,
              child: DecoratedBox(
                decoration: ShapeDecoration(
                  shape: shape,
                  shadows: [
                    BoxShadow(
                      color: const Color(0xFF000000)
                          .withValues(alpha: .28 * seen),
                      blurRadius: 40,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: ClipPath(
                  clipper: ShapeBorderClipper(shape: shape, textDirection: rtl),
                  child: child,
                ),
              ),
            ),
          );
        },
        // A picture of what was held: the keys stay in the menu.
        child: ExcludeFocus(child: (custom ? widget.preview : widget.child)!),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.textScalerOf(context).scale(17),
        big = size >= 28,
        bounds = _Place.boundsOf(context),
        wide = wideMenus(context)
            ? math.min(menuWidthOn(context, widget.items), bounds.width)
            : null,
        width = big ? bounds.width : math.min(menuWidth, bounds.width);
    final sub = _sub;
    return TonesChange(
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
          menu = GestureDetector(
            onTap: _shut,
            child: AbsorbPointer(
              child: Transform.scale(scale: (width - 8) / width, child: menu),
            ),
          );
        }
        final laid = CustomMultiChildLayout(
          delegate: _Place(
            animation: widget.animation,
            rest: widget.rest,
            bounds: bounds,
            custom: widget.preview != null,
            point: widget.point,
            rtl: Directionality.of(context) == TextDirection.rtl,
            spot: _spot,
            subTop: _subTop,
            wide: wide,
            scroll: _scroll,
          ),
          children: [
            if (widget.point == null)
              LayoutId(id: _Slot.preview, child: _lifted()),
            LayoutId(
              id: _Slot.menu,
              child: AnimatedBuilder(
                animation: widget.animation,
                builder: (context, child) {
                  final t = widget.animation.value;
                  return Opacity(
                    opacity: t.clamp(0.0, 1.0),
                    child: Transform.scale(
                      scale: .4 + .6 * t,
                      alignment: _spot.from,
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
  }
}

class _Place extends MultiChildLayoutDelegate {
  _Place({
    required this.animation,
    required this.rest,
    required this.bounds,
    required this.custom,
    required this.point,
    required this.rtl,
    required this.spot,
    required this.subTop,
    required this.wide,
    required this.scroll,
  }) : super(relayout: animation);

  final Animation<double> animation;
  final Rect rest, bounds;
  final bool custom, rtl;
  final Offset? point;
  final _Spot spot;
  final double subTop;

  // The menu's width on a wider screen, where it can stand beside what is lifted; null on a phone.
  final double? wide;

  // How far such a menu scrolls.
  final ScrollController scroll;

  // Inside the screen's padding (and the keyboard), 20 from it.
  static Rect boundsOf(BuildContext context) {
    final media = MediaQuery.of(context),
        pad = media.padding,
        size = media.size;
    return Rect.fromLTRB(
      pad.left + _margin,
      pad.top + _margin,
      size.width - pad.right - _margin,
      size.height - math.max(pad.bottom, media.viewInsets.bottom) - _margin,
    );
  }

  // How much larger [size] is lifted: 1.144, less when that would not leave half the room for the menu.
  static double liftOf(Size size, Rect bounds) => math.max(
    0.0,
    math.min(
      _lift,
      math.min(
        bounds.width / math.max(size.width, 1),
        bounds.height / 2 / math.max(size.height, 1),
      ),
    ),
  );

  // Where a menu [wide] starts beside what is lifted, [shown] large: after it, or before it where there is no room; null where there is none.
  double? _aside(Size shown, double wide) {
    final left = (rest.center.dx - shown.width / 2).clamp(
          bounds.left,
          math.max(bounds.left, bounds.right - shown.width),
        ),
        after = left + shown.width + _gap,
        before = left - _gap - wide;
    final fits = [
      if (after + wide <= bounds.right) after,
      if (before >= bounds.left) before,
    ];
    return (rtl ? fits.reversed : fits).firstOrNull;
  }

  @override
  void performLayout(Size size) {
    final t = animation.value;
    var shown = Size.zero;
    Size? box;
    if (hasChild(_Slot.preview)) {
      box = layoutChild(
        _Slot.preview,
        custom
            ? BoxConstraints.loose(Size(bounds.width, bounds.height / 2))
            : BoxConstraints.tight(rest.size),
      );
      shown = custom ? box : rest.size * liftOf(rest.size, bounds);
    }
    // On a wider screen a menu with too many rows for the room under and over what is lifted stands beside it.
    final aside = switch (wide) {
      final wide? when box != null => _aside(shown, wide),
      _ => null,
    };
    final room =
        bounds.height -
        (box == null || aside != null ? 0 : shown.height + _gap);
    final menu = layoutChild(
      _Slot.menu,
      BoxConstraints(
        maxWidth: bounds.width,
        maxHeight: math.max(
          0.0,
          box == null ? room : math.min(room, tallestMenu),
        ),
      ),
    );
    double clampIn(double v, double lo, double hi) =>
        v.clamp(lo, math.max(lo, hi));
    late Offset at;
    final point = this.point;
    if (point != null || box == null) {
      // The menu alone, its leading top corner at the pointer, or its trailing one where it would not fit.
      final p = point ?? rest.center, wide = menu.width;
      var x = rtl ? p.dx - wide : p.dx;
      if (x + wide > bounds.right || x < bounds.left) {
        x = rtl ? p.dx : p.dx - wide;
      }
      final below = p.dy + menu.height <= bounds.bottom;
      spot.from = Alignment(x < p.dx ? 1 : -1, below ? -1 : 1);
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
      final left = clampIn(
        rest.center.dx - shown.width / 2,
        bounds.left,
        bounds.right - shown.width,
      );
      var below = true;
      double? beside;
      // One that can stand beside it does so unless all its rows have room under it or over it, also those that wouldn't show.
      final high =
          menu.height + (aside == null ? 0 : scroll.position.maxScrollExtent);
      if (top + shown.height + _gap + high <= bounds.bottom) {
        // Under it.
      } else if (top - _gap - high >= bounds.top) {
        below = false;
      } else if (aside != null) {
        beside = aside;
      } else {
        // Neither: on the side with more room, [child] moved away from it (a tile at 420 lifts to 156 over the menu, one at 650 to 622
        // under it).
        below = rest.center.dy <= bounds.center.dy;
        top = below
            ? math.max(
                bounds.top,
                bounds.bottom - menu.height - _gap - shown.height,
              )
            : math.min(
                bounds.bottom - shown.height,
                bounds.top + menu.height + _gap,
              );
      }
      final lifted = Rect.fromLTWH(left, top, shown.width, shown.height),
          middle = bounds.center.dx,
          off = lifted.center.dx - middle;
      final c = Offset.lerp(rest.center, lifted.center, t)!;
      positionChild(_Slot.preview, c - Offset(box.width / 2, box.height / 2));
      if (beside != null) {
        spot.from = Alignment(beside > left ? -1 : 1, -1);
        at = Offset(
          beside,
          clampIn(top, bounds.top, bounds.bottom - menu.height),
        );
      } else {
        final side = off.abs() < bounds.width / 10 ? 0.0 : off.sign;
        spot.from = Alignment(side, below ? -1 : 1);
        at = Offset(
          clampIn(
            side == 0
                ? lifted.center.dx - menu.width / 2
                : (side > 0 ? lifted.right - menu.width : lifted.left),
            bounds.left,
            bounds.right - menu.width,
          ),
          below ? lifted.bottom + _gap : lifted.top - _gap - menu.height,
        );
      }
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
    this.checks = false,
    this.icon,
    this.icons = false,
    required this.onTap,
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

  /// Whether the menu leaves room for a check before every row.
  final bool checks;

  /// Its mark, in a box 22 wide at the start.
  final Widget? icon;

  /// Whether the menu leaves the box for a mark, so that the labels line up.
  final bool icons;

  /// What a tap does; null: nothing, and it shows so.
  final VoidCallback? onTap;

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
    final scaler = MediaQuery.textScalerOf(context),
        size = scaler.scale(17),
        shown = onTap == null ? color.withValues(alpha: color.a * .3) : color;
    Widget inked(Widget Function(Color ink) build) => destructive
        ? ColourOnGlass(
            colour: menuRed,
            opacity: onTap == null ? .3 : 1,
            builder: build,
          )
        : build(shown);
    return GlassRow(
      onTap: onTap,
      child: MenuCheck(
        checked: checked,
        marks: checks,
        ink: shown,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight:
                2.375 * size + 1.625 + (subtitle == null ? 0 : 18 * size / 17),
          ),
          child: Padding(
            padding: EdgeInsetsDirectional.only(
              start: checks ? 12.3 + 21 * size / 17 : 29 - menuPad,
              end: more != null ? 0 : 29 - menuPad,
            ),
            child: Row(
              spacing: 14,
              children: [
                if (icons)
                  inked(
                    (ink) => IconTheme.merge(
                      data: IconThemeData(
                        size: 20,
                        color: ink,
                        applyTextScaling: true,
                      ),
                      child: SizedBox(
                        width: scaler.scale(22),
                        child: Center(child: icon),
                      ),
                    ),
                  ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 1),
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
                    width: 40,
                    child: Center(
                      child: MenuChevron(
                        way: way,
                        color: shown,
                        height: scaler.scale(10),
                        weight: 1.7,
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
/// The line between a glass menu's groups: 1 high in a gap of 21, [ink] at 8 per cent, 24 from the menu's start and 25 from its end.
/// [above] and [below] change the gap around it.
class MenuLine extends StatelessWidget {
  /// A phone's.
  const MenuLine({
    super.key,
    required this.ink,
    this.above = 10,
    this.below = 10,
  }) : _start = 24 - menuPad,
       _end = 25 - menuPad;

  /// An iPad's: in a gap of 17, 20 from either side of a menu whose rows are 8 from it.
  const MenuLine.wide({super.key, required this.ink})
    : above = 8,
      below = 8,
      _start = 12,
      _end = 12;

  /// Its ink, before its alpha.
  final Color ink;

  /// The room over it and under it.
  final double above, below;
  final double _start, _end;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsetsDirectional.only(
      start: _start,
      end: _end,
      top: above,
      bottom: below,
    ),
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
  });

  /// Where it points.
  final AxisDirection way;

  /// Its ink.
  final Color color;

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
      painter: _ChevronPainter(way, color, weight),
    );
  }
}

class _ChevronPainter extends CustomPainter {
  const _ChevronPainter(this.way, this.color, this.weight);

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
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = weight
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_ChevronPainter old) =>
      old.way != way || old.color != color || old.weight != weight;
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
/// the arrows go through, Enter chooses and Escape closes. A screen reader hears the action by [semanticLabel] (else its words) and the arrow
/// as [menuLabel] (by default "More options", localised). Off when [onPressed] is null, the action shows so and the arrow still opens the menu.
///
/// ```dart
/// GlassSplitButton(
///   label: const Text('Reply'),
///   onPressed: reply,
///   items: [
///     GlassMenuItem(label: 'Reply All', onSelected: replyAll),
///     GlassMenuItem(label: 'Forward', onSelected: forward),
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

  /// Light or dark; the platform's when null.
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
    final line = GlassSizes.isDesktopOf(context) ? 16 / 13 : 20 / 17,
        high = scaler.scale(size.text * line) + pad.vertical;
    final menuWords = menuLabel ?? words.splitButtonMenuLabel;
    return GlassMenu(
      items: items,
      kind: kind,
      brightness: brightness,
      semanticLabel: menuWords,
      // The glass is no button: the action and the arrow are, and the arrow asks the menu to open.
      button: false,
      child: TonesChange(
        brightness: brightness,
        builder: (context, dark, strong) {
          // Clear glass is dark for everyone who asks for less transparency or more contrast: the words on it are white, as a GlassButton's.
          final shade =
                  kind == GlassKind.clear &&
                  (GlassScope.highContrastOf(context) ||
                      GlassScope.reduceTransparencyOf(context)),
              look = shade ? 1.0 : dark;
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
                    DefaultTextStyle.merge(style: style, child: label),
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
          return ClipRSuperellipse(
            borderRadius: BorderRadius.circular(high / 2),
            // On a desktop what marks a half keeps in from the edge, and the keyboard's ring lies round it.
            clipBehavior: desk ? Clip.none : Clip.antiAlias,
            child: IntrinsicHeight(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  action,
                  Center(
                    child: SizedBox(
                      width: 1,
                      height: high * .52,
                      child: ColoredBox(color: ink.withValues(alpha: .18)),
                    ),
                  ),
                  arrow,
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
