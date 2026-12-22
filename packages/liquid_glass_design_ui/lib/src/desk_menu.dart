import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart'
    show BoxHitTestResult, RenderProxyBox, SemanticsRole;
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart'
    show RawPlatformScope, RawPopoverPadding, rawShortcutKeys;

import 'float.dart' show MenuChevron;
import 'fonts.dart';
import 'glass.dart';
import 'hover.dart' show presentsAsDesktop;
import 'key_cap.dart' show shortcutSign, signPen;
import 'needs.dart' show NeedsScope;
import 'tones.dart';
import 'menu_item.dart';

const _fingers = {
  PointerDeviceKind.touch,
  PointerDeviceKind.stylus,
  PointerDeviceKind.invertedStylus,
};

/// Whether a menu that [kind] opens is a desktop's: on macOS, Windows and Linux, a mouse's, a trackpad's, the keyboard's or a screen
/// reader's (null). A finger or a pen opens the iOS menu everywhere.
bool deskMenuFor(BuildContext context, PointerDeviceKind? kind) =>
    presentsAsDesktop(context) && !_fingers.contains(kind);

/// [menu] over the whole overlay, from the surface of a [RawPopover] that lies at the corner of its bounds (`positionDelegate: (c) =>
/// c.bounds.topLeft`), so that a [DeskMenu]'s coordinates are the overlay's.
Widget deskStage(BuildContext context, Widget menu) {
  final pad = MediaQuery.paddingOf(context),
      more = RawPopoverPadding.of(context),
      size = MediaQuery.sizeOf(context);
  return SizedBox.expand(
    child: Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: -(pad.left + more.left),
          top: -(pad.top + more.top),
          width: size.width,
          height: size.height,
          child: menu,
        ),
      ],
    ),
  );
}

/// Where a desktop menu opens, in the coordinates of the [DeskMenu]: with its leading top corner at a point (a right click, turning to fit),
/// under a rect (a button), its rows in line with the rect's leading edge, or dropped from a menu bar's title (sliding to fit).
@immutable
class DeskAnchor {
  /// At [point].
  const DeskAnchor.point(Offset this.point) : rect = null, drop = false;

  /// Under [rect].
  const DeskAnchor.below(Rect this.rect) : point = null, drop = false;

  /// Its leading top corner at [point], as a menu bar's menu, moved in rather than turned where it doesn't fit.
  const DeskAnchor.drop(Offset this.point) : rect = null, drop = true;

  /// The point, or null.
  final Offset? point;

  /// The rect, or null.
  final Rect? rect;

  /// Whether it is a menu bar's.
  final bool drop;

  @override
  bool operator ==(Object other) =>
      other is DeskAnchor &&
      other.point == point &&
      other.rect == rect &&
      other.drop == drop;

  @override
  int get hashCode => Object.hash(point, rect, drop);
}

// Measured on Apple's Mac menus: rows 24 high, 5 in from the panel's sides, top and bottom; a separator 11 high with a 1-point line at 14 %
// of the words' colour, from the labels' start to 17 short of the trailing side; corners 12; labels 13 points at 85 %, 17 from the leading
// side, or 31 when the menu has a check, whose middle is 18 from it; shortcuts and a submenu's chevron end 20.5 from the trailing side, at
// 25 %, 24 or more after the longest label; the row under the pointer or the keys an accent capsule with corners 6 and white words. A
// submenu's first row is level with the row that opened it, its leading side on that row's capsule edge, 5.5 into the menu. The pop-up
// under a button: 8 below it, its rows' capsules in line with the button's leading edge. The panel is all but opaque: the dark one is (32,
// 32, 32) over a white window and over a photograph alike, so ours is dense glass, which nothing of the page's shapes comes through.
// Apple's capsule, (52, 120, 246), leaves white words at 4.1 to 1; ours is the same hue a step darker, for 4.6.
const double _row = 24,
    _pad = 5,
    _sepHigh = 11,
    _radius = 12,
    _labelAt = 17,
    _checkedAt = 31,
    _checkMid = 18,
    _endAt = 20.5,
    _gapAfter = 24;
const double _below = 8, _into = 5.5, _margin = 4;
const _accent = Color(0xFF226CF5);
const _ink = Tones(
  Color(0xFF000000),
  Color(0xFFFFFFFF),
  Color(0xFF000000),
  Color(0xFFFFFFFF),
);

class _Level {
  _Level(this.items, {this.from});

  final List<GlassMenuItem> items;
  final Rect? from; // the row that opened it, in the menu's coordinates
  final rows = <int, GlobalKey>{};
  int? at;

  GlobalKey keyOf(int i) =>
      rows.putIfAbsent(i, () => GlobalKey(debugLabel: 'desk row $i'));

  bool canPoint(int i) =>
      items[i].label != null &&
      (items[i].onSelected != null || (items[i].items?.isNotEmpty ?? false));
}

/// The press of a button that opened a desktop's menu, while it is down: the menu chooses the row it lets go on, as a Mac's pop-up does
/// for a pointer pressed on its button, moved on to a row and let go there.
class DeskHeld extends ChangeNotifier {
  /// Whether the pointer went further than a step from where it pressed before it let go.
  bool get moved => _moved;
  bool _moved = false;

  /// Let go.
  void lift({required bool moved}) {
    _moved = moved;
    notifyListeners();
  }
}

/// A menu as a Mac draws it under a pointer: [items] in rows 24 high, 13-point words, as wide as its words, a check column when a row
/// can be checked and a shortcut column, the row under the pointer or the keys in an accent capsule with white words, and submenus beside
/// the row that opens them, on hover.
///
/// It fills the overlay it lies in: a press beside its panels, Escape at its top level or a choice asks [onClose]. The arrows go through
/// the rows (forward opens a submenu, back closes it, and at the top level asks [onAcross] for the menu beside it, as in a menu bar), Home
/// and End go to the ends, Return and Space choose, and typed letters go to the row whose label starts with them. A pointer that heads from
/// a submenu's row into the submenu across other rows keeps it open.
class DeskMenu extends StatefulWidget {
  /// Creates it.
  const DeskMenu({
    super.key,
    required this.items,
    required this.anchor,
    required this.onClose,
    this.brightness,
    this.label,
    this.keys = false,
    this.onAcross,
    this.hole,
    this.held,
  });

  /// The rows.
  final List<GlassMenuItem> items;

  /// Where it opens.
  final DeskAnchor anchor;

  /// Asked to close it.
  final VoidCallback onClose;

  /// Light or dark; the platform's when null.
  final Brightness? brightness;

  /// What a screen reader calls it.
  final String? label;

  /// Whether the keyboard opened it: its first row is highlighted.
  final bool keys;

  /// At the top level, the arrow back (-1) or forward (+1) asks for the menu beside it; null: those arrows do nothing there.
  final ValueChanged<int>? onAcross;

  /// Where a press doesn't close it and the pointer reaches what is under it (a menu bar's titles), in its coordinates; null: nowhere.
  final Rect? hole;

  /// The press that opened it, still down: let go on a row, it chooses that row.
  final DeskHeld? held;

  @override
  State<DeskMenu> createState() => _DeskMenuState();
}

class _DeskMenuState extends State<DeskMenu> {
  final _focus = FocusNode(debugLabel: 'DeskMenu');
  final _place = _Rects();
  late List<_Level> _levels = [_Level(widget.items)];
  String _typed = '';
  Timer? _typing, _grace;
  Offset? _apex; // where the pointer last was on the row whose submenu is open

  @override
  void initState() {
    super.initState();
    widget.held?.addListener(_lifted);
    if (widget.keys) _levels.first.at = _next(_levels.first, -1, 1);
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focus.requestFocus();
    });
  }

  @override
  void didUpdateWidget(DeskMenu old) {
    super.didUpdateWidget(old);
    if (old.held != widget.held) {
      old.held?.removeListener(_lifted);
      widget.held?.addListener(_lifted);
    }
    if (!identical(old.items, widget.items)) {
      _levels = [_Level(widget.items)];
      if (widget.keys) _levels.first.at = _next(_levels.first, -1, 1);
    }
  }

  @override
  void dispose() {
    widget.held?.removeListener(_lifted);
    _typing?.cancel();
    _grace?.cancel();
    _focus.dispose();
    super.dispose();
  }

  bool get _rtl => Directionality.of(context) == TextDirection.rtl;

  // The next row the keys can reach from [from] going [step], wrapping; null when there is none.
  int? _next(_Level level, int from, int step) {
    final n = level.items.length;
    for (var k = 1; k <= n; k++) {
      final i = ((from + step * k) % n + n) % n;
      if (level.canPoint(i)) return i;
    }
    return null;
  }

  // Marks row [i] of level [l] and shows its submenu, or closes the deeper ones.
  void _mark(int l, int? i) {
    _grace?.cancel();
    final level = _levels[l];
    if (level.at == i &&
        (i == null || level.items[i].items == null || _levels.length > l + 1)) {
      if (i != null && level.items[i].items == null && _levels.length > l + 1) {
        setState(() => _levels = _levels.sublist(0, l + 1));
      }
      return;
    }
    setState(() {
      level.at = i;
      _levels = _levels.sublist(0, l + 1);
      final e = i == null ? null : level.items[i];
      if (e?.items case final more? when more.isNotEmpty) {
        _levels.add(_Level(more, from: _rowRect(level, i!)));
      }
    });
  }

  Rect? _rowRect(_Level level, int i) {
    final row = level.rows[i]?.currentContext?.findRenderObject(),
        me = context.findRenderObject();
    if (row is! RenderBox || me is! RenderBox || !row.hasSize) return null;
    return row.localToGlobal(Offset.zero, ancestor: me) & row.size;
  }

  // Whether [at] lies in the triangle from where the pointer left the open submenu's row to that submenu's near side: on its way there.
  bool _heading(int l, Offset at) {
    final apex = _apex,
        sub = _place.rects.length > l + 1 ? _place.rects[l + 1] : null,
        menu = _place.rects.length > l ? _place.rects[l] : null;
    if (apex == null || sub == null || menu == null) return false;
    final x = sub.center.dx >= menu.center.dx ? sub.left : sub.right;
    final a = Offset(x, sub.top - 4), b = Offset(x, sub.bottom + 4);
    double side(Offset p, Offset q, Offset r) =>
        (p.dx - r.dx) * (q.dy - r.dy) - (q.dx - r.dx) * (p.dy - r.dy);
    final d1 = side(at, apex, a), d2 = side(at, a, b), d3 = side(at, b, apex);
    final neg = d1 < 0 || d2 < 0 || d3 < 0, pos = d1 > 0 || d2 > 0 || d3 > 0;
    return !(neg && pos);
  }

  void _hover(int l, int i, Offset at) {
    final level = _levels[l];
    final open = _levels.length > l + 1 ? level.at : null;
    if (open != null && open == i) {
      _grace?.cancel();
      _apex = at;
      return;
    }
    final target = level.canPoint(i) ? i : null;
    if (open != null && _heading(l, at)) {
      // On its way into the submenu: the row under it is marked only once it rests there.
      _grace?.cancel();
      _grace = Timer(const Duration(milliseconds: 300), () {
        if (mounted) _mark(l, target);
      });
      return;
    }
    if (target != null && level.items[target].items != null) _apex = at;
    if (level.at != target ||
        (target != null &&
            level.items[target].items != null &&
            _levels.length == l + 1)) {
      _mark(l, target);
    }
  }

  void _leave(int l) {
    // A submenu that is open keeps its row marked; elsewhere the pointer leaving the panel marks nothing.
    if (_levels.length > l + 1) return;
    if (_levels[l].at != null) setState(() => _levels[l].at = null);
  }

  void _choose(GlassMenuItem e) {
    final act = e.onSelected;
    if (act == null) return;
    widget.onClose();
    act();
  }

  void _press(int l, int i, {bool keys = false}) {
    final level = _levels[l], e = level.items[i];
    if (!level.canPoint(i)) return;
    if (e.items != null) {
      if (level.at != i || _levels.length == l + 1) _mark(l, i);
      if (keys && _levels.length > l + 1) {
        setState(() => _levels[l + 1].at = _next(_levels[l + 1], -1, 1));
      }
      return;
    }
    _choose(e);
  }

  // The press that opened it let go: on a row, as a Mac's menu does, that row is chosen; anywhere else after the pointer moved, it closes;
  // where it pressed, it stays open, as after a click.
  void _lifted() {
    final l = _active, at = _levels[l].at;
    if (at != null) {
      if (_levels[l].items[at].items == null) _press(l, at);
      return;
    }
    if (widget.held?.moved ?? false) widget.onClose();
  }

  int get _active {
    for (var l = _levels.length - 1; l >= 0; l--) {
      if (_levels[l].at != null) return l;
    }
    return 0;
  }

  KeyEventResult _key(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final key = event.logicalKey,
        l = _active,
        level = _levels[l],
        at = level.at;
    final forward = _rtl
            ? LogicalKeyboardKey.arrowLeft
            : LogicalKeyboardKey.arrowRight,
        back = _rtl
            ? LogicalKeyboardKey.arrowRight
            : LogicalKeyboardKey.arrowLeft;
    void move(int? i) {
      if (i == null) return;
      setState(() {
        level.at = i;
        _levels = _levels.sublist(0, l + 1);
      });
    }

    if (key == LogicalKeyboardKey.arrowDown) {
      move(_next(level, at ?? -1, 1));
    } else if (key == LogicalKeyboardKey.arrowUp) {
      move(_next(level, at ?? level.items.length, -1));
    } else if (key == LogicalKeyboardKey.home) {
      move(_next(level, -1, 1));
    } else if (key == LogicalKeyboardKey.end) {
      move(_next(level, level.items.length, -1));
    } else if (key == forward) {
      if (at != null && level.items[at].items != null) {
        _press(l, at, keys: true);
      } else if (widget.onAcross case final across?) {
        across(1);
      }
    } else if (key == back) {
      // Back closes the deepest submenu, the one the keys are in or one the pointer opened; its row stays marked.
      if (_levels.length > 1) {
        setState(
          () => _levels = _levels.sublist(
            0,
            l == _levels.length - 1 ? l : _levels.length - 1,
          ),
        );
      } else if (widget.onAcross case final across?) {
        across(-1);
      }
    } else if (key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.numpadEnter ||
        key == LogicalKeyboardKey.space) {
      if (at != null) _press(l, at, keys: true);
    } else if (key == LogicalKeyboardKey.escape) {
      if (_levels.length > 1) {
        setState(() => _levels = _levels.sublist(0, _levels.length - 1));
      } else {
        widget.onClose();
      }
    } else if (key == LogicalKeyboardKey.tab) {
      // The keys stay in the menu.
    } else if (event.character case final c?
        when c.trim().isNotEmpty &&
            !HardwareKeyboard.instance.isMetaPressed &&
            !HardwareKeyboard.instance.isControlPressed) {
      _typing?.cancel();
      _typing = Timer(const Duration(seconds: 1), () => _typed = '');
      _typed += c.toLowerCase();
      final n = level.items.length;
      for (var k = 0; k < n; k++) {
        final i = ((at ?? -1) + (_typed.length > 1 ? 0 : 1) + k) % n;
        if (level.canPoint(i) &&
            level.items[i].label!.toLowerCase().startsWith(_typed)) {
          move(i);
          break;
        }
      }
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final pad = MediaQuery.paddingOf(context);
    return Focus(
      focusNode: _focus,
      onKeyEvent: _key,
      child: TonesChange(
        brightness: widget.brightness,
        builder: (context, dark, strong) {
          final ink = _ink.at(dark, strong);
          return Stack(
            children: [
              Positioned.fill(
                child: _Hole(
                  hole: widget.hole,
                  child: Listener(
                    behavior: HitTestBehavior.opaque,
                    onPointerDown: (_) => widget.onClose(),
                  ),
                ),
              ),
              CustomMultiChildLayout(
                delegate: _Place(
                  anchor: widget.anchor,
                  froms: [for (final l in _levels) l.from],
                  rtl: _rtl,
                  pad: pad,
                  rects: _place,
                ),
                children: [
                  for (var l = 0; l < _levels.length; l++)
                    LayoutId(
                      id: l,
                      child: _Panel(
                        level: _levels[l],
                        ink: ink,
                        brightness: widget.brightness,
                        label: l == 0
                            ? widget.label
                            : _levels[l - 1].items[_levels[l - 1].at!].label,
                        open: l + 1 < _levels.length ? _levels[l].at : null,
                        onHover: (i, at) => _hover(l, i, at),
                        onLeave: () => _leave(l),
                        onPress: (i) => _press(l, i),
                      ),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Rects {
  final rects = <Rect>[];
}

class _Place extends MultiChildLayoutDelegate {
  _Place({
    required this.anchor,
    required this.froms,
    required this.rtl,
    required this.pad,
    required this.rects,
  });

  final DeskAnchor anchor;
  final List<Rect?> froms;
  final bool rtl;
  final EdgeInsets pad;
  final _Rects rects;

  @override
  void performLayout(Size size) {
    final b = (pad + const EdgeInsets.all(_margin)).deflateRect(
      Offset.zero & size,
    );
    double clampIn(double v, double lo, double hi) =>
        v.clamp(lo, math.max(lo, hi));
    rects.rects.clear();
    for (var l = 0; l < froms.length; l++) {
      if (!hasChild(l)) break;
      final s = layoutChild(l, BoxConstraints.loose(b.size));
      double x, y;
      if (l == 0) {
        if (anchor.point case final p? when anchor.drop) {
          x = rtl ? p.dx - s.width : p.dx;
          y = p.dy;
        } else if (anchor.point case final p?) {
          x = rtl ? p.dx - s.width : p.dx;
          if (!rtl && x + s.width > b.right) x = p.dx - s.width;
          if (rtl && x < b.left) x = p.dx;
          y = p.dy + s.height > b.bottom ? p.dy - s.height : p.dy;
        } else {
          final r = anchor.rect!;
          x = rtl ? r.right + _pad - s.width : r.left - _pad;
          y = r.bottom + _below;
          if (y + s.height > b.bottom && r.top - _below - s.height >= b.top) {
            y = r.top - _below - s.height;
          }
        }
      } else {
        final parent = rects.rects[l - 1], from = froms[l] ?? parent;
        final ahead = rtl
                ? parent.left + _into - s.width
                : parent.right - _into,
            behind = rtl ? parent.right - _into : parent.left + _into - s.width;
        x = (rtl ? ahead >= b.left : ahead + s.width <= b.right)
            ? ahead
            : behind;
        y = from.top - _pad;
        if (y + s.height > b.bottom) y = b.bottom - s.height;
      }
      x = clampIn(x, b.left, b.right - s.width);
      y = clampIn(y, b.top, b.bottom - s.height);
      positionChild(l, Offset(x, y));
      rects.rects.add(Offset(x, y) & s);
    }
  }

  @override
  bool shouldRelayout(_Place old) =>
      old.anchor != anchor ||
      !listEquals(old.froms, froms) ||
      old.rtl != rtl ||
      old.pad != pad;
}

class _Panel extends StatelessWidget {
  const _Panel({
    required this.level,
    required this.ink,
    required this.brightness,
    required this.label,
    required this.open,
    required this.onHover,
    required this.onLeave,
    required this.onPress,
  });

  final _Level level;
  final Color ink;
  final Brightness? brightness;
  final String? label;
  final int? open;
  final void Function(int i, Offset at) onHover;
  final VoidCallback onLeave;
  final ValueChanged<int> onPress;

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context),
        dir = Directionality.of(context);
    final style = DefaultTextStyle.of(context).style.merge(
      TextStyle(
        fontSize: 13,
        color: ink.withValues(alpha: .85),
        decoration: TextDecoration.none,
        height: 1.2,
      ),
    );
    final items = level.items;
    final checks = items.any((e) => e.checked != null),
        icons = items.any((e) => e.icon != null);
    Fonts.follow(context);
    final iconSide = scaler.scale(16),
        labelAt = (checks ? _checkedAt : _labelAt) + (icons ? iconSide + 6 : 0);
    double measure(String s) {
      final p = TextPainter(
        text: TextSpan(text: s, style: style),
        textDirection: dir,
        textScaler: scaler,
        maxLines: 1,
      )..layout();
      final w = p.width;
      p.dispose();
      return w;
    }

    final platform = RawPlatformScope.of(context);
    final keys = [
      for (final e in items)
        e.shortcut == null
            ? null
            : rawShortcutKeys(context, e.shortcut!, platform: platform),
    ];
    final signSide = scaler.scale(11);
    double modsWidth(List<String> k) => k.length <= 1
        ? 0
        : [
            for (final m in k.sublist(0, k.length - 1))
              _sign(m, platform) != null ? signSide + 1 : measure(m),
          ].fold(0.0, (a, b) => a + b);
    var mods = 0.0, last = 0.0, words = 0.0;
    var chevron = false;
    for (var i = 0; i < items.length; i++) {
      final e = items[i];
      if (e.label == null) continue;
      words = math.max(words, measure(e.label!));
      chevron = chevron || e.items != null;
      if (keys[i] case final k? when k.isNotEmpty) {
        mods = math.max(mods, modsWidth(k));
        last = math.max(
          last,
          _sign(k.last, platform) != null
              ? _signWidth(k.last, signSide)
              : measure(k.last),
        );
      }
    }
    final trailing = math.max(
      mods > 0 || last > 0 ? mods + 4 + last : 0.0,
      chevron ? 8.0 : 0.0,
    );
    final width =
        labelAt + words + (trailing > 0 ? _gapAfter + trailing : 0) + _endAt;
    final rowHigh = math.max(_row, scaler.scale(13) + 11);
    return Semantics(
      role: SemanticsRole.menu,
      container: true,
      explicitChildNodes: true,
      label: label,
      child: NeedsScope(
        dense: true,
        child: Glass(
          shape: const GlassShape.rounded(_radius),
          brightness: brightness,
          child: SizedBox(
            width: width,
            child: MouseRegion(
              onExit: (_) => onLeave(),
              child: SingleChildScrollView(
                primary: false,
                padding: const EdgeInsets.symmetric(vertical: _pad),
                child: DefaultTextStyle(
                  style: style,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var i = 0; i < items.length; i++)
                        if (items[i].label == null)
                          Padding(
                            padding: EdgeInsetsDirectional.only(
                              start: labelAt,
                              end: _endAt - 3.5,
                              top: (_sepHigh - 1) / 2,
                              bottom: (_sepHigh - 1) / 2,
                            ),
                            child: SizedBox(
                              height: 1,
                              child: ColoredBox(
                                color: ink.withValues(alpha: .14),
                              ),
                            ),
                          )
                        else
                          _Row(
                            key: level.keyOf(i),
                            entry: items[i],
                            shortcut: keys[i],
                            marked: level.at == i,
                            open: open == i,
                            enabled: level.canPoint(i),
                            high: rowHigh,
                            labelAt: labelAt,
                            checks: checks,
                            iconSide: icons ? iconSide : null,
                            modsWidth: mods,
                            lastWidth: last,
                            signSide: signSide,
                            ink: ink,
                            onHover: (at) => onHover(i, at),
                            onPress: () => onPress(i),
                          ),
                    ],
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

class _Row extends StatelessWidget {
  const _Row({
    super.key,
    required this.entry,
    required this.shortcut,
    required this.marked,
    required this.open,
    required this.enabled,
    required this.high,
    required this.labelAt,
    required this.checks,
    required this.iconSide,
    required this.modsWidth,
    required this.lastWidth,
    required this.signSide,
    required this.ink,
    required this.onHover,
    required this.onPress,
  });

  final GlassMenuItem entry;
  final List<String>? shortcut;
  final bool marked, open, enabled, checks;
  final double high, labelAt, modsWidth, lastWidth, signSide;
  final double? iconSide;
  final Color ink;
  final ValueChanged<Offset> onHover;
  final VoidCallback onPress;

  @override
  Widget build(BuildContext context) {
    const white = Color(0xFFFFFFFF);
    final main = marked
        ? white
        : (enabled ? ink.withValues(alpha: .85) : ink.withValues(alpha: .25));
    final quiet = marked ? white : ink.withValues(alpha: .25);
    final more = entry.items != null, keys = shortcut;
    Widget sign(String k, Color color) => IconTheme(
      data: IconThemeData(size: signSide, color: color),
      child:
          _sign(k, RawPlatformScope.of(context)) ??
          Text(k, style: TextStyle(color: color)),
    );
    final inner = labelAt - _pad, end = _endAt - _pad;
    return Semantics(
      role: entry.checked != null
          ? SemanticsRole.menuItemCheckbox
          : SemanticsRole.menuItem,
      container: true,
      enabled: enabled,
      checked: entry.checked,
      expanded: more ? open : null,
      label: entry.label,
      hint: keys == null || keys.isEmpty
          ? null
          : rawShortcutKeys(
              context,
              entry.shortcut!,
              platform: RawPlatformScope.of(context),
              appleSymbols: false,
            ).join(' '),
      onTap: enabled ? onPress : null,
      child: ExcludeSemantics(
        child: MouseRegion(
          cursor: enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
          onEnter: (e) => onHover(e.position),
          onHover: (e) => onHover(e.position),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: enabled ? onPress : null,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: _pad),
              child: DecoratedBox(
                decoration: ShapeDecoration(
                  color: marked ? _accent : null,
                  shape: RoundedSuperellipseBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                child: SizedBox(
                  height: high,
                  child: Stack(
                    children: [
                      if (checks && entry.checked == true)
                        PositionedDirectional(
                          start: _checkMid - _pad - 4.5,
                          top: 0,
                          bottom: 0,
                          child: Center(
                            child: CustomPaint(
                              size: const Size(9, 8),
                              painter: _Check(main),
                            ),
                          ),
                        ),
                      PositionedDirectional(
                        start: inner - (iconSide == null ? 0 : iconSide! + 6),
                        end: end,
                        top: 0,
                        bottom: 0,
                        child: Row(
                          children: [
                            if (iconSide case final side?)
                              Padding(
                                padding: const EdgeInsetsDirectional.only(
                                  end: 6,
                                ),
                                child: IconTheme(
                                  data: IconThemeData(size: side, color: main),
                                  child: SizedBox(
                                    width: side,
                                    child: Center(child: entry.icon),
                                  ),
                                ),
                              ),
                            Expanded(
                              child: Text(
                                entry.label!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(color: main),
                              ),
                            ),
                            if (more)
                              MenuChevron(
                                way: AxisDirection.right,
                                color: main,
                                height: 9,
                                weight: 1.5,
                              )
                            else if (keys case final k? when k.isNotEmpty)
                              Directionality(
                                // A shortcut reads the same way on every page.
                                textDirection: TextDirection.ltr,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    SizedBox(
                                      width: modsWidth,
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.end,
                                        spacing: 1,
                                        children: [
                                          for (final m in k.sublist(
                                            0,
                                            k.length - 1,
                                          ))
                                            sign(m, quiet),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    SizedBox(
                                      width: lastWidth,
                                      child: Align(
                                        alignment: Alignment.centerLeft,
                                        child: sign(k.last, quiet),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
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

// A check as a menu draws it: 9 wide and 8 high, in lines of 1.6.
class _Check extends CustomPainter {
  const _Check(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPath(
      Path()
        ..moveTo(size.width * .05, size.height * .55)
        ..lineTo(size.width * .38, size.height * .92)
        ..lineTo(size.width * .95, size.height * .08),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_Check old) => old.color != color;
}

// Lets presses and the pointer through to what is under [hole] (a menu bar's titles): elsewhere [child] takes them.
class _Hole extends SingleChildRenderObjectWidget {
  const _Hole({required this.hole, required super.child});

  final Rect? hole;

  @override
  _RenderHole createRenderObject(BuildContext context) => _RenderHole(hole);

  @override
  void updateRenderObject(BuildContext context, _RenderHole renderObject) =>
      renderObject.hole = hole;
}

class _RenderHole extends RenderProxyBox {
  _RenderHole(this.hole);

  Rect? hole;

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) =>
      !(hole?.contains(position) ?? false) &&
      super.hitTest(result, position: position);
}

// A key's sign where a Mac draws one: the modifiers, Return and the arrows (as GlassShortcut draws them), and the delete keys (⌫, ⌦).
// In [ink] in place of the IconTheme's colour, beside words in a tone of the glass.
Widget? _sign(String key, TargetPlatform platform, {Paint? ink}) {
  final apple =
      platform == TargetPlatform.macOS || platform == TargetPlatform.iOS;
  return shortcutSign(key, ink: ink) ??
      (apple && (key == 'Backspace' || key == 'Delete')
          ? _Erase(back: key == 'Backspace', ink: ink)
          : null);
}

double _signWidth(String key, double side) =>
    key == 'Backspace' || key == 'Delete' ? side * 1.4 : side;

/// One key of a shortcut as a Mac shows it, [side] high, in the words' colour or tone: drawn where the menus draw it (the modifiers, Return, the
/// arrows and the delete keys), for a text face may not have those and a page's fallback for them comes late; otherwise in words.
class ShortcutKeySign extends StatelessWidget {
  /// Shows the key called [name]: a sign such as ⌘ or ⌫, or a letter or word.
  const ShortcutKeySign(this.name, {super.key, required this.side});

  /// The key's sign or word.
  final String name;

  /// How high a drawn sign is.
  final double side;

  @override
  Widget build(BuildContext context) {
    final words = DefaultTextStyle.of(context).style;
    final drawn = _sign(
      switch (name) {
        '⌫' => 'Backspace',
        '⌦' => 'Delete',
        '↩' => '↵',
        _ => name,
      },
      TargetPlatform.macOS,
      ink: words.foreground,
    );
    return drawn == null
        ? Text(name)
        : IconTheme(
            data: IconThemeData(size: side, color: words.color),
            child: drawn,
          );
  }
}

// ⌫ (back) or ⌦: a tag pointing back or forward with a cross in it, in the IconTheme's colour or in [ink], as wide as 1.4 of its size.
class _Erase extends StatelessWidget {
  const _Erase({required this.back, required this.ink});

  final bool back;
  final Paint? ink;

  @override
  Widget build(BuildContext context) {
    final icon = IconTheme.of(context), side = icon.size ?? 11;
    return CustomPaint(
      size: Size(side * 1.4, side),
      painter: _ErasePainter(
        back: back,
        color: icon.color ?? const Color(0xFF000000),
        ink: ink,
      ),
    );
  }
}

class _ErasePainter extends CustomPainter {
  _ErasePainter({required this.back, required this.color, required this.ink});

  final bool back;
  final Color color;
  final Paint? ink;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height, stroke = h / 11;
    canvas.save();
    if (!back) {
      canvas
        ..translate(w, 0)
        ..scale(-1, 1);
    }
    final top = h * .14, bottom = h * .86, tip = w * .3;
    final c = Offset(w * .62, h / 2), arm = h * .17;
    canvas
      ..drawPath(
        Path()
          ..addPolygon([
            Offset(stroke, h / 2),
            Offset(tip, top),
            Offset(w - stroke, top),
            Offset(w - stroke, bottom),
            Offset(tip, bottom),
          ], true)
          ..addPolygon([c - Offset(arm, arm), c + Offset(arm, arm)], false)
          ..addPolygon([c - Offset(-arm, arm), c + Offset(-arm, arm)], false),
        signPen(stroke, color, ink),
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_ErasePainter old) =>
      old.back != back ||
      old.color != color ||
      old.ink?.color != ink?.color ||
      old.ink?.blendMode != ink?.blendMode;
}
