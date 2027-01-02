import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart'
    show
        BoxHitTestResult,
        RenderAbstractViewport,
        RenderProxyBox,
        SemanticsRole;
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart'
    show
        RawCapCenter,
        RawPlatformScope,
        RawPopoverPadding,
        RawTypedLetters,
        RawWidgetsLocalizations,
        rawShortcutKeys;

import 'change.dart' show GlassPanel, ReadGlass;
import 'float.dart' show MenuChevron;
import 'fonts.dart';
import 'glass.dart';
import 'key_cap.dart' show shortcutSign, signPen;
import 'run.dart' show Moves;
import 'over_all.dart' show maybeOverlayOver, sameLook;
import 'reader.dart';
import 'row_picture.dart';
import 'rows.dart' show rowMark;
import 'sizes.dart' show GlassDevice, macSizesAt;
import 'tones.dart';
import 'tooltip.dart' show GlassTooltip;
import 'menu_item.dart';
import 'squircle.dart';

const _fingers = {
  PointerDeviceKind.touch,
  PointerDeviceKind.stylus,
  PointerDeviceKind.invertedStylus,
};

/// Whether a menu that [kind] opens is a desktop's: where the parts have a Mac's sizes ([GlassDevice]), a mouse's, a trackpad's, the
/// keyboard's or a screen reader's (null). A finger or a pen opens the iOS menu everywhere.
bool deskMenuFor(BuildContext context, PointerDeviceKind? kind) =>
    macSizesAt(context) && !_fingers.contains(kind);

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
/// under a rect (a button), its rows in line with the rect's leading edge, over a rect (a button that shows the value chosen), or dropped
/// from a menu bar's title. Over a button and from a title it slides to fit.
@immutable
class DeskAnchor {
  /// At [point].
  const DeskAnchor.point(Offset this.point)
    : rect = null,
      words = null,
      drop = false;

  /// Under [rect].
  const DeskAnchor.below(Rect this.rect)
    : point = null,
      words = null,
      drop = false;

  /// Over [rect], a button whose words start [words] in from its leading side: the row checked lies over them, level with them.
  const DeskAnchor.over(Rect this.rect, {required double this.words})
    : point = null,
      drop = false;

  /// Its leading top corner at [point], as a menu bar's menu, moved in rather than turned where it doesn't fit.
  const DeskAnchor.drop(Offset this.point)
    : rect = null,
      words = null,
      drop = true;

  /// The point, or null.
  final Offset? point;

  /// The rect, or null.
  final Rect? rect;

  /// How far in from the rect's leading side the words of the button it lies over start; null where it lies over none.
  final double? words;

  /// Whether it is a menu bar's.
  final bool drop;

  @override
  bool operator ==(Object other) =>
      other is DeskAnchor &&
      other.point == point &&
      other.rect == rect &&
      other.words == words &&
      other.drop == drop;

  @override
  int get hashCode => Object.hash(point, rect, words, drop);
}

// Measured on Apple's Mac menus: rows 24 high, 5 in from the panel's sides, top and bottom; a separator 11 high with a 1-point line at 10 %
// of the words' colour in the light and 14 % in the dark, from the labels' start to 17 short of the trailing side; corners 12; labels 13
// points at 85 %, 17 from the leading side, or 31 when the menu has a check, whose middle is 18 from it; shortcuts and a submenu's chevron
// end 20.5 from the trailing side, 24 or more after the longest label; a row that is off, and every shortcut, at 25 %; the row under the pointer or the keys an accent capsule
// with corners 6 and white words. A submenu's first row is level with the row that opened it, its leading side on that row's capsule edge,
// 5.5 into the menu. The menu of a button that acts: 8 below it, its rows' capsules in line with the button's leading edge. The menu of a
// button that shows a value: its checked row over the button, at least as wide as the button, and starting 12.5 before it, 24.5 before the
// button's words. The panel is regular glass: what lies under it comes through soft, and is bent at its rim.
// A shortcut's signs are 9.5 high, 3 apart, and its key stands in the middle of a column of its own, a wide sign such as ⌫ over both sides.
// Icons side by side are 33 wide and 31 high, without a gap; a heading is 11 points, semibold and a row high.
// A second line under a label is 11 points and makes its row 12 higher.
// With more contrast, ours: the capsule a step darker, shortcuts at 60 %.
const double _row = 24,
    _second = 12,
    _pad = 5,
    _sepHigh = 11,
    _radius = 12,
    _labelAt = 17,
    _checkedAt = 31,
    _checkMid = 18,
    _endAt = 20.5,
    _gapAfter = 24,
    _signGap = 3,
    _keyGap = 4.5,
    _keyWide = 9,
    _iconHigh = 31,
    _iconWide = 33;
const double _below = 8, _into = 5.5, _margin = 4, _before = 24.5;
const double _off = .25, _strongShortcut = .60;
// Closed, it fades where it is, in .2 s along an ease; a row chosen first loses its mark for four frames, has it again, and the fade starts a tenth
// of a second after the choice (NSMenu, macOS 27.3, at 60 frames a second).
const _fades = Duration(milliseconds: 200),
    _blinks = Duration(milliseconds: 60),
    _chosenFor = Duration(milliseconds: 100);
// Taller than the window, it goes on by itself while the pointer is at the edge where there is more, as high there as a row: 16 rows of NSMenu's,
// 384 points, took it 1.58 s (macOS 26.7). How the sign there looks is ours.
const double _edge = _row, _onward = 240;
// A submenu comes this long after the pointer has lit its row (NSMenu, macOS 26.7: .28, .21 and .27 s).
const _rests = Duration(milliseconds: 250);
// A mouse chooses where it lets go, which the menu sees itself; the rows hear the others.
const _taps = {
  PointerDeviceKind.touch,
  PointerDeviceKind.stylus,
  PointerDeviceKind.invertedStylus,
  PointerDeviceKind.trackpad,
  PointerDeviceKind.unknown,
};
const _ink = Tones(
  Color(0xFF000000),
  Color(0xFFFFFFFF),
  Color(0xFF000000),
  Color(0xFFFFFFFF),
);

double _rowHighAt(TextScaler scaler, [GlassMenuItem? of]) =>
    math.max(_row, scaler.scale(13) + 11) +
    (of?.subtitle == null ? 0 : scaler.scale(_second));

// An icon beside others, with a larger size of text as much larger as a row's.
double _iconHighAt(TextScaler scaler) => scaler.scale(16) + _iconHigh - 16;
double _iconWideAt(TextScaler scaler) => scaler.scale(16) + _iconWide - 16;

class _Level {
  _Level(this.given, {this.from, bool other = false}) : _other = other {
    show(given);
  }

  List<GlassMenuItem> given;
  final plain = <GlassMenuItem>[]; // each of the icons side by side for itself
  final items = <GlassMenuItem>[]; // the same as they show now
  final _beside = <int, (int, int)>{}; // the first and the last of its line
  final Rect? from; // the row that opened it, in the menu's coordinates
  final rows = <int, GlobalKey>{};
  bool above = false, below = false; // whether there is more than shows

  // The row marked, and the icon marked last.
  int? get at => _at;
  int? _at, _icon;
  set at(int? i) {
    _at = i;
    if (i != null && isIcon(i)) _icon = i;
  }

  // Whether the rows that have an alternate are that now.
  bool get other => _other;
  bool _other;
  set other(bool value) {
    _other = value;
    _turn();
  }

  void _turn() {
    items
      ..clear()
      ..addAll([for (final e in plain) _other ? e.alternate ?? e : e]);
    if (_at case final i? when i >= items.length || !canPoint(i)) _at = null;
  }

  // Shows [now], with the row in the same place marked.
  void show(List<GlassMenuItem> now) {
    given = now;
    plain.clear();
    _beside.clear();
    for (final e in menuLines(now, most: null)) {
      if (!e.isIcons) {
        plain.add(e);
        continue;
      }
      final first = plain.length, last = first + e.items!.length - 1;
      plain.addAll(e.items!);
      for (var i = first; i <= last; i++) {
        _beside[i] = (first, last);
      }
    }
    _turn();
  }

  bool isIcon(int i) => _beside.containsKey(i);

  // The last of the icons that [i] is the first of; null: it is not.
  int? lastFrom(int i) => switch (_beside[i]) {
    (final first, final last) when first == i => last,
    _ => null,
  };

  // The icon that the keys go to from the icon [i], a [step] along its line; null: there is none.
  int? beside(int i, int step) {
    final (first, last) = _beside[i] ?? (i, i);
    for (var to = i + step; to >= first && to <= last; to += step) {
      if (canPoint(to)) return to;
    }
    return null;
  }

  // The next row the keys can reach from [from] going [step]; null: there is none. Icons side by side are one row, where the keys come back to
  // the one marked last.
  int? next(int from, int step) {
    final here = _beside[from];
    for (var i = from + step; i >= 0 && i < items.length; i += step) {
      final line = _beside[i];
      if (!canPoint(i) || line != null && line == here) continue;
      if (line == null) return i;
      if (_icon case final icon? when _beside[icon] == line && canPoint(icon)) {
        return icon;
      }
      return canPoint(line.$1) ? line.$1 : beside(line.$1, 1);
    }
    return null;
  }

  GlobalKey keyOf(int i) =>
      rows.putIfAbsent(i, () => GlobalKey(debugLabel: 'desk row $i'));

  bool canPoint(int i) =>
      items[i].isRow &&
      (items[i].onPressed != null || (items[i].items?.isNotEmpty ?? false));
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
/// It fills the overlay it lies in: a press beside its panels, Escape or a choice asks [onClose]. The arrows go through the rows and stop at
/// both ends (forward opens a submenu, back closes it, and at the top level asks [onAcross] for the menu beside it, as in a menu bar), Home,
/// End, Page Up and Page Down go to the ends, Return and Space choose, and typed letters go to the row whose label starts with them. A
/// submenu comes as the pointer has rested on its row a moment, or at once by a click; a pointer that heads from there into the submenu
/// across other rows keeps it open. A pointer pressed in it and let go on another row chooses that one, and let go beside it closes it.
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
    this.takesFocus = true,
    this.onStayed,
  });

  /// The rows.
  final List<GlassMenuItem> items;

  /// Where it opens.
  final DeskAnchor anchor;

  /// Asked to close it.
  final VoidCallback onClose;

  /// Light or dark; null follows the platform.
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

  /// Whether it takes the focus while it is open. A field's menu doesn't: the field keeps it, with its selection and its caret, and every key
  /// goes to the menu before it.
  final bool takesFocus;

  /// Told once a row has done what it is for that leaves the menu open.
  final VoidCallback? onStayed;

  @override
  State<DeskMenu> createState() => _DeskMenuState();
}

class _DeskMenuState extends State<DeskMenu> {
  final _focus = FocusNode(debugLabel: 'DeskMenu');
  final _place = _Rects();
  late List<_Level> _levels = [_Level(widget.items, other: _other)];
  bool _other = _option; // the rows are what Option makes of them
  final RawTypedLetters _letters = RawTypedLetters();
  Timer? _grace;
  Offset? _apex; // where the pointer last was on the row whose submenu is open

  final _scroll = ScrollController();
  int? _mouse; // the pointer pressed in a panel and still down
  bool _closed = false;

  // Where the pointer was last, and whether the keys have marked a row since: one that only rests takes the mark back when it moves, not when
  // a row comes under it as the menu scrolls.
  Offset? _pointer;
  bool _keyed = false;

  // The row that lies over the button's words: the one checked, or the first.
  int get _overRow => math.max(_checked, 0);
  int get _checked => _levels.first.plain.indexWhere((e) => e.checked ?? false);

  // The value of a pop-up, or null: its keys go on from there, also after a click that left no row marked.
  int? get _value {
    final i = widget.anchor.words == null ? -1 : _checked;
    return i < 0 ? null : i;
  }

  // Where the keys start: at the value chosen, or at the first row.
  int? _start(_Level level) =>
      widget.anchor.words != null && level.canPoint(_overRow)
      ? _overRow
      : level.next(-1, 1);

  // Option and no other such key: VoiceOver's own are Control and Option.
  static bool get _option {
    final held = HardwareKeyboard.instance;
    return held.isAltPressed &&
        !held.isControlPressed &&
        !held.isShiftPressed &&
        !held.isMetaPressed;
  }

  // Any key may change what is held. The menu only looks.
  bool _looks(KeyEvent _) {
    final other = _option;
    if (other != _other) {
      setState(() {
        _other = other;
        for (final level in _levels) {
          level.other = other;
        }
      });
    }
    return false;
  }

  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_looks);
    widget.held?.addListener(_lifted);
    if (widget.keys) _levels.first.at = _start(_levels.first);
    if (!widget.takesFocus) {
      FocusManager.instance.addEarlyKeyEventHandler(_before);
    }
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (widget.takesFocus) _focus.requestFocus();
      // Taller than the window, it shows the value chosen.
      if (widget.anchor.words != null && _scroll.position.maxScrollExtent > 0) {
        final all = _scroll.position,
            row = _topOf(_overRow) - all.viewportDimension / 2;
        _scroll.jumpTo(row.clamp(0, all.maxScrollExtent));
      }
    });
  }

  // How high a row is, and how far down the menu row [i] starts.
  double _rowHigh(int row) =>
      _rowHighAt(MediaQuery.textScalerOf(context), _levels.first.items[row]);
  double _topOf(int row) {
    final level = _levels.first;
    var y = _pad;
    for (var i = 0; i < row; i++) {
      if (level.lastFrom(i) case final last?) {
        if (last >= row) break;
        y += _iconHighAt(MediaQuery.textScalerOf(context));
        i = last;
      } else {
        y += level.items[i].isDivider ? _sepHigh : _rowHigh(i);
      }
    }
    return y;
  }

  @override
  void didUpdateWidget(DeskMenu old) {
    super.didUpdateWidget(old);
    if (old.held != widget.held) {
      old.held?.removeListener(_lifted);
      widget.held?.addListener(_lifted);
    }
    if (identical(old.items, widget.items)) return;
    if (old.anchor == widget.anchor) return _renew();
    _grace?.cancel();
    _levels = [_Level(widget.items, other: _other)];
    if (widget.keys) _levels.first.at = _start(_levels.first);
  }

  // The app has given the open menu other rows: what is marked and open goes on in the same places.
  void _renew() {
    var items = widget.items;
    for (var l = 0; l < _levels.length; l++) {
      final level = _levels[l], at = level.at;
      final row = at == null ? null : level.items[at];
      level.show(items);
      if (at != null && level.items.elementAtOrNull(at) != row) {
        _grace?.cancel();
      }
      final more = level.at == null ? null : level.items[level.at!].items;
      if (l + 1 == _levels.length) return;
      if (more == null || more.isEmpty) {
        _grace?.cancel();
        _levels = _levels.sublist(0, l + 1);
        return;
      }
      items = more;
    }
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_looks);
    FocusManager.instance.removeEarlyKeyEventHandler(_before);
    widget.held?.removeListener(_lifted);
    _letters.dispose();
    _grace?.cancel();
    _focus.dispose();
    _scroll.dispose();
    super.dispose();
  }

  bool get _rtl => Directionality.of(context) == TextDirection.rtl;

  // Marks row [i] of level [l], with no submenu of it yet, and closes the deeper ones.
  void _light(int l, int? i) => setState(() {
    _levels[l].at = i;
    _levels = _levels.sublist(0, l + 1);
  });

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
        _levels.add(_Level(more, from: _rowRect(level, i!), other: _other));
      }
    });
  }

  // Brings row [i] into view in a menu taller than the window, with the gap at the menu's edge.
  void _reveal(_Level level, int i) {
    final row = level.rows[i]?.currentContext;
    if (row == null) return;
    final box = row.findRenderObject()!, list = Scrollable.of(row).position;
    final view = RenderAbstractViewport.of(box);
    // From where it stands at the foot to where it stands at the top.
    final last = view.getOffsetToReveal(box, 0).offset,
        first = view.getOffsetToReveal(box, 1).offset;
    // Clear of an edge that stands for more, and at the menu's own with the gap there.
    final to = math
        .min(math.max(list.pixels, first + _edge), last - _edge)
        .clamp(0.0, list.maxScrollExtent);
    if (to != list.pixels) list.jumpTo(to);
  }

  Rect? _rowRect(_Level level, int i) {
    final row = level.rows[i]?.currentContext?.findRenderObject(),
        me = context.findRenderObject();
    if (row is! RenderBox || me is! RenderBox || !row.hasSize) return null;
    return row.localToGlobal(Offset.zero, ancestor: me) & row.size;
  }

  // Whether [at] lies in the triangle from where the pointer left the open submenu's row to that submenu's near side: on its way there.
  bool _heading(int l, Offset at) {
    if (_place.levels.elementAtOrNull(l + 1) != _levels[l + 1]) return false;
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

  // Until the next frame a panel that has gone can still hear the pointer.
  bool _current(int l, _Level level) =>
      mounted && !_closed && _levels.elementAtOrNull(l) == level;

  void _hover(int l, int i, Offset at) {
    if (_keyed && at == _pointer) return;
    _keyed = false;
    _pointer = at;
    final level = _levels[l];
    final open = _levels.length > l + 1 ? level.at : null;
    if (open != null && open == i) {
      _grace?.cancel();
      _apex = at;
      return;
    }
    final row = level.items[i], target = level.canPoint(i) ? i : null;
    void mark() {
      if (_current(l, level) && level.items.elementAtOrNull(i) == row) {
        _mark(l, target);
      }
    }

    if (open != null && _heading(l, at)) {
      // On its way into the submenu: the row under it is marked only once it rests there.
      _grace?.cancel();
      _grace = Timer(const Duration(milliseconds: 300), mark);
      return;
    }
    final opens = target != null && row.items != null;
    if (opens) _apex = at;
    final waits = level.at == target && (_grace?.isActive ?? false);
    if (level.at != target) {
      _grace?.cancel();
      _light(l, target);
    }
    if (opens && !waits && _levels.length == l + 1) {
      _grace = Timer(_rests, mark);
    }
  }

  void _leave(int l) {
    // A submenu that is open keeps its row marked; elsewhere the pointer leaving the panel marks nothing.
    if (_levels.length > l + 1) return;
    _grace?.cancel();
    if (_levels[l].at != null) setState(() => _levels[l].at = null);
  }

  void _choose(int l, GlassMenuItem e) {
    final act = e.onPressed;
    if (act == null) return;
    if (!e.closeOnActivate) {
      act();
      widget.onStayed?.call();
      return;
    }
    _close(chosen: true);
    act();
  }

  // It closes at once, and the page is in use again; what fades is a picture of it.
  void _close({bool chosen = false}) {
    _closed = true;
    _mouse = null;
    _grace?.cancel();
    final overlay = maybeOverlayOver(context),
        to = overlay?.context.findRenderObject(),
        me = context.findRenderObject();
    if (overlay != null &&
        to is RenderBox &&
        me is RenderBox &&
        me.hasSize &&
        _place.rects.length == _levels.length &&
        Moves.of(context) != Moves.none) {
      final by = me.localToGlobal(Offset.zero, ancestor: to),
          look = sameLook(context, overlay.context);
      final panels = [
        for (final (l, level) in _levels.indexed)
          (
            at: _place.rects[l].shift(by),
            level: _Level(level.given, other: level.other)..at = level.at,
            least: _leastOf(l),
            scrolled: l == 0 && _scroll.hasClients ? _scroll.offset : 0.0,
          ),
      ];
      late final OverlayEntry entry;
      entry = OverlayEntry(
        builder: (context) => look(
          _Going(
            panels: panels,
            chosen: chosen,
            brightness: widget.brightness,
            onGone: () => entry
              ..remove()
              ..dispose(),
          ),
        ),
      );
      overlay.insert(entry);
    }
    widget.onClose();
  }

  // How wide the panel of level [l] is at the least.
  double _leastOf(int l) =>
      l == 0 && widget.anchor.words != null ? widget.anchor.rect!.width : 0;

  void _press(int l, int i, {bool keys = false}) {
    final level = _levels[l], e = level.items[i];
    if (!level.canPoint(i)) return;
    if (e.items != null) {
      if (level.at != i || _levels.length == l + 1) _mark(l, i);
      if (keys && _levels.length > l + 1) {
        setState(() => _levels[l + 1].at = _levels[l + 1].next(-1, 1));
      }
      return;
    }
    setState(() => level.at = i);
    _choose(l, e);
  }

  // The press that opened it let go: where it pressed, it stays open, as after a click, also with a row under the pointer; moved on to a
  // row, as in a Mac's menu, that row is chosen; anywhere else it closes.
  void _lifted() {
    if (_closed || !(widget.held?.moved ?? false)) return;
    final l = _active, at = _levels[l].at;
    if (at != null) {
      if (_levels[l].items[at].items == null) _press(l, at);
      return;
    }
    _close();
  }

  void _pressedIn(PointerDownEvent e) {
    if (e.kind == PointerDeviceKind.mouse && e.buttons == kPrimaryButton) {
      _mouse = e.pointer;
    }
  }

  // A mouse pressed in a panel lets go: on a row that one is chosen, also another than it was pressed on, and beside the panels the menu closes.
  void _released(PointerUpEvent e) {
    if (!mounted || _closed || e.pointer != _mouse) return;
    _mouse = null;
    final here = (context.findRenderObject()! as RenderBox).globalToLocal(
      e.position,
    );
    final l = _place.rects.lastIndexWhere((panel) => panel.contains(here));
    if (l < 0) {
      if (!(widget.hole?.contains(here) ?? false)) _close();
      return;
    }
    if (!_current(l, _place.levels[l])) return;
    // At an edge that stands for more the rows are hidden.
    final level = _levels[l], panel = _place.rects[l];
    if (level.above && here.dy < panel.top + _edge ||
        level.below && here.dy > panel.bottom - _edge) {
      return;
    }
    for (var i = 0; i < level.items.length; i++) {
      if (_rowRect(level, i)?.contains(here) ?? false) {
        return _press(l, i);
      }
    }
  }

  int get _active {
    for (var l = _levels.length - 1; l >= 0; l--) {
      if (_levels[l].at != null) return l;
    }
    return 0;
  }

  // Presses the row the keys are on, if they are on one.
  bool _enter() {
    final l = _active, at = _levels[l].at;
    if (at != null) _press(l, at, keys: true);
    return at != null;
  }

  // A key on its way to the part that keeps the focus: the menu has it, whether or not it can do anything with it.
  KeyEventResult _before(KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    _key(_focus, event);
    return KeyEventResult.handled;
  }

  KeyEventResult _key(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final key = event.logicalKey,
        l = _active,
        level = _levels[l],
        at = level.at,
        from = at ?? (l == 0 ? _value : null);
    final forward = _rtl
            ? LogicalKeyboardKey.arrowLeft
            : LogicalKeyboardKey.arrowRight,
        back = _rtl
            ? LogicalKeyboardKey.arrowRight
            : LogicalKeyboardKey.arrowLeft;
    void move(int? i) {
      if (i == null) return;
      _grace?.cancel();
      setState(() {
        level.at = i;
        _levels = _levels.sublist(0, l + 1);
      });
      _keyed = true;
      _reveal(level, i);
    }

    if (key == LogicalKeyboardKey.arrowDown) {
      move(level.next(from ?? -1, 1));
    } else if (key == LogicalKeyboardKey.arrowUp) {
      move(level.next(from ?? level.items.length, -1));
    } else if (key == LogicalKeyboardKey.home ||
        key == LogicalKeyboardKey.pageUp) {
      move(level.next(-1, 1));
    } else if (key == LogicalKeyboardKey.end ||
        key == LogicalKeyboardKey.pageDown) {
      move(level.next(level.items.length, -1));
    } else if ((key == forward || key == back) &&
        at != null &&
        level.beside(at, key == forward ? 1 : -1) != null) {
      move(level.beside(at, key == forward ? 1 : -1));
    } else if (key == forward) {
      if (at != null && level.items[at].items != null) {
        _press(l, at, keys: true);
      } else if (widget.onAcross case final across?) {
        across(1);
      }
    } else if (key == back) {
      // Back closes the deepest submenu, the one the keys are in or one the pointer opened; its row stays marked.
      if (_levels.length > 1) {
        _grace?.cancel();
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
      // Still down from the button that opened it, or held on, it presses nothing.
      if (event is KeyDownEvent) _enter();
    } else if (key == LogicalKeyboardKey.escape) {
      _close();
    } else if (key == LogicalKeyboardKey.tab) {
      // The keys stay in the menu.
    } else if (RawTypedLetters.letterOf(event) case final letter?) {
      final to = _letters.next(letter, [
        for (final (i, item) in level.items.indexed)
          level.canPoint(i) ? item.label : null,
      ], at ?? -1);
      if (to != null) move(to);
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  // The panel whose row the keys have marked: the last one with a mark, or the menu itself.
  int get _keysAt {
    final l = _levels.lastIndexWhere((level) => level.at != null);
    return l < 0 ? 0 : l;
  }

  @override
  Widget build(BuildContext context) {
    final pad = MediaQuery.paddingOf(context);
    final menu = Focus(
      focusNode: _focus,
      canRequestFocus: widget.takesFocus,
      onKeyEvent: _key,
      // For a screen reader the keys are on the row they mark, or on the menu itself.
      includeSemantics: false,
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
                    // Once the whole page has heard the press: closed, the menu gives the keyboard back, and a sidebar takes that for a
                    // press of its own while the last press it knows of is the one on its menu's button.
                    onPointerDown: (_) => scheduleMicrotask(() {
                      if (mounted) _close();
                    }),
                  ),
                ),
              ),
              CustomMultiChildLayout(
                delegate: _Place(
                  anchor: widget.anchor,
                  // The middle of the row's words, half a point under its own.
                  over: _topOf(_overRow) + _rowHigh(_overRow) / 2 + .5,
                  levels: _levels,
                  rtl: _rtl,
                  pad: pad,
                  rects: _place,
                ),
                children: [
                  for (final (l, level) in _levels.indexed)
                    LayoutId(
                      id: l,
                      child: Listener(
                        onPointerDown: (e) {
                          if (_current(l, level)) _pressedIn(e);
                        },
                        onPointerUp: _released,
                        onPointerCancel: (e) {
                          if (e.pointer == _mouse) _mouse = null;
                        },
                        child: _Panel(
                          level: level,
                          least: _leastOf(l),
                          scroll: l == 0 ? _scroll : null,
                          ink: ink,
                          brightness: widget.brightness,
                          label: l == 0
                              ? widget.label ??
                                    RawWidgetsLocalizations.of(context)
                                        .popupMenuLabel
                              : _levels[l - 1].items[_levels[l - 1].at!].label,
                          hasKeys: widget.takesFocus && l == _keysAt,
                          open: l + 1 < _levels.length ? level.at : null,
                          onHover: (i, at) {
                            if (_current(l, level)) _hover(l, i, at);
                          },
                          onLeave: () {
                            if (_current(l, level)) _leave(l);
                          },
                          onEdge: () {
                            if (!_current(l, level)) return;
                            _grace?.cancel();
                            _light(l, null);
                          },
                          onPress: (i) {
                            if (_current(l, level)) _press(l, i);
                          },
                        ),
                      ),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
    // Alt with Up on a picker, which asks for the row marked as for any option.
    return Actions(
      actions: {
        ActivateIntent: CallbackAction<ActivateIntent>(
          onInvoke: (_) => _enter() ? null : widget.onClose(),
        ),
      },
      child: menu,
    );
  }
}

// A menu that has closed, on its way out: a picture of it, which takes nothing and is not heard.
class _Going extends StatefulWidget {
  const _Going({
    required this.panels,
    required this.chosen,
    required this.brightness,
    required this.onGone,
  });

  final List<({Rect at, _Level level, double least, double scrolled})> panels;
  final bool chosen; // whether the row marked in the last panel was chosen
  final Brightness? brightness;
  final VoidCallback onGone;

  @override
  State<_Going> createState() => _GoingState();
}

class _GoingState extends State<_Going> with SingleTickerProviderStateMixin {
  late final _wait = widget.chosen ? _chosenFor : Duration.zero;
  late final int? _marked;
  late final _time = AnimationController(vsync: this, duration: _wait + _fades)
    ..addListener(_look)
    ..addStatusListener((s) {
      if (s.isCompleted) widget.onGone();
    });
  late final _shown = _time.drive(
    Tween(begin: 1.0, end: 0.0).chain(
      CurveTween(
        curve: Interval(
          _wait.inMicroseconds / (_wait + _fades).inMicroseconds,
          1,
          curve: Curves.ease,
        ),
      ),
    ),
  );
  late final _scroll = ScrollController(
    initialScrollOffset: widget.panels.first.scrolled,
  );
  late bool _blinking = widget.chosen;

  void _look() {
    if (!_blinking || _time.duration! * _time.value < _blinks) return;
    setState(() => _blinking = false);
  }

  @override
  void initState() {
    super.initState();
    _marked = widget.panels.last.level.at;
    _time.forward();
  }

  @override
  void dispose() {
    _time.dispose();
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    widget.panels.last.level.at = _blinking ? null : _marked;
    return IgnorePointer(
      child: ExcludeSemantics(
        child: ExcludeFocus(
          child: TonesChange(
            brightness: widget.brightness,
            builder: (context, dark, strong) => FadeTransition(
              opacity: _shown,
              child: Stack(
                children: [
                  for (final (l, panel) in widget.panels.indexed)
                    Positioned.fromRect(
                      rect: panel.at,
                      child: _Panel(
                        level: panel.level,
                        least: panel.least,
                        scroll: l == 0 ? _scroll : null,
                        ink: _ink.at(dark, strong),
                        brightness: widget.brightness,
                        label: null,
                        hasKeys: false,
                        open: l + 1 < widget.panels.length
                            ? panel.level.at
                            : null,
                        onHover: (_, _) {},
                        onLeave: () {},
                        onEdge: () {},
                        onPress: (_) {},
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

class _Rects {
  final rects = <Rect>[];
  List<_Level> levels = const [];
}

class _Place extends MultiChildLayoutDelegate {
  _Place({
    required this.anchor,
    required this.over,
    required this.levels,
    required this.rtl,
    required this.pad,
    required this.rects,
  });

  final DeskAnchor anchor;
  final double over; // how far down the middle of the row over the button is
  final List<_Level> levels;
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
    rects.levels = levels;
    rects.rects.clear();
    for (var l = 0; l < levels.length; l++) {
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
        } else if (anchor.words case final words?) {
          final r = anchor.rect!, start = words - _before;
          x = rtl ? r.right - start - s.width : r.left + start;
          y = r.center.dy - over;
        } else {
          final r = anchor.rect!;
          x = rtl ? r.right + _pad - s.width : r.left - _pad;
          y = r.bottom + _below;
          if (y + s.height > b.bottom && r.top - _below - s.height >= b.top) {
            y = r.top - _below - s.height;
          }
        }
      } else {
        final parent = rects.rects[l - 1], from = levels[l].from ?? parent;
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
      old.over != over ||
      !listEquals(old.levels, levels) ||
      old.rtl != rtl ||
      old.pad != pad;
}

class _Panel extends StatelessWidget {
  const _Panel({
    required this.level,
    required this.least,
    required this.scroll,
    required this.ink,
    required this.brightness,
    required this.label,
    required this.hasKeys,
    required this.open,
    required this.onHover,
    required this.onLeave,
    required this.onEdge,
    required this.onPress,
  });

  final _Level level;
  final double least; // how wide it is at the least
  final ScrollController? scroll;
  final Color ink;
  final Brightness? brightness;
  final String? label;
  final bool hasKeys; // whether a screen reader finds the keyboard in it
  final int? open;
  final void Function(int i, Offset at) onHover;
  final VoidCallback onLeave, onEdge;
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
        leadingDistribution: TextLeadingDistribution.even,
      ),
    );
    final items = level.items;
    // What stands in the columns, now or while Option is held: nothing moves as it is pressed.
    final rows = [
      for (final (i, e) in level.plain.indexed)
        if (e.isRow && !level.isIcon(i)) ...[e, ?e.alternate],
    ];
    final checks = rows.any((e) => e.on != null),
        icons = rows.any((e) => e.icon != null);
    Fonts.follow(context);
    final iconSide = scaler.scale(16),
        labelAt = (checks ? _checkedAt : _labelAt) + (icons ? iconSide + 6 : 0);
    double measure(String s, [TextStyle? of]) {
      final p = TextPainter(
        text: TextSpan(text: s, style: of ?? style),
        textDirection: dir,
        textScaler: scaler,
        maxLines: 1,
      )..layout();
      final w = p.width;
      p.dispose();
      return w;
    }

    final platform = RawPlatformScope.of(context);
    List<String>? keysOf(GlassMenuItem e) => e.shortcut == null
        ? null
        : rawShortcutKeys(context, e.shortcut!, platform: platform);
    final keys = [for (final e in items) keysOf(e)];
    final signSide = scaler.scale(11), keyWide = scaler.scale(_keyWide);
    double modsWidth(List<String> k) => [
      for (final m in k.take(k.length - 1))
        _sign(m, platform) != null ? _signSide(m, signSide) : measure(m),
    ].fold(0.0, (a, b) => a + (a > 0 ? _signGap : 0) + b);
    var mods = 0.0, last = 0.0, words = 0.0;
    var chevron = false, wide = least;
    final headed = style.merge(
      TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        color: ink.withValues(
          alpha: GlassScope.highContrastOf(context) ? _strongShortcut : .5,
        ),
      ),
    );
    for (var i = 0; i < items.length; i++) {
      final e = items[i];
      if (level.isIcon(i)) {
        if (level.lastFrom(i) case final last?) {
          wide = math.max(
            wide,
            2 * _pad + (last - i + 1) * _iconWideAt(scaler),
          );
        }
        continue;
      }
      if (e.isHeading) {
        wide = math.max(
          wide,
          (checks ? _checkedAt : _labelAt) + measure(e.label!, headed) + _endAt,
        );
      }
    }
    final second = style.merge(const TextStyle(fontSize: 11));
    for (final e in rows) {
      words = math.max(words, measure(e.label!));
      if (e.subtitle case final line?) {
        words = math.max(words, measure(line, second));
      }
      chevron = chevron || e.items != null;
      if (keysOf(e) case final k? when k.isNotEmpty) {
        mods = math.max(mods, modsWidth(k));
        last = math.max(
          last,
          _isLetter(k.last, platform) ? keyWide : measure(k.last),
        );
      }
    }
    final trailing = math.max(
      mods > 0 || last > 0 ? mods + _keyGap + last : 0.0,
      chevron ? 8.0 : 0.0,
    );
    final width = math.max(
      wide,
      labelAt + words + (trailing > 0 ? _gapAfter + trailing : 0) + _endAt,
    );
    final rowHigh = _rowHighAt(scaler);
    return Semantics(
      role: SemanticsRole.menu,
      container: true,
      explicitChildNodes: true,
      label: label,
      focusable: hasKeys && level.at == null ? true : null,
      focused: hasKeys && level.at == null ? true : null,
      child: ReadGlass(
        child: GlassPanel(
          thin: .75,
          child: Glass(
            shape: const GlassShape.rounded(_radius),
            brightness: brightness,
            child: SizedBox(
              width: width,
              child: MouseRegion(
                onExit: (_) => onLeave(),
                child: _Long(
                  level: level,
                  scroll: scroll,
                  ink: ink,
                  onEdge: onEdge,
                  child: DefaultTextStyle(
                    style: style,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (var i = 0; i < items.length; i++)
                          if (level.isIcon(i)) ...[
                            if (level.lastFrom(i) case final last?)
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: _pad,
                                ),
                                child: Row(
                                  children: [
                                    for (var j = i; j <= last; j++)
                                      _Icon(
                                        key: level.keyOf(j),
                                        entry: items[j],
                                        marked: level.at == j,
                                        hasKeys: hasKeys,
                                        enabled: level.canPoint(j),
                                        ink: ink,
                                        onHover: (at) => onHover(j, at),
                                        onPress: () => onPress(j),
                                      ),
                                  ],
                                ),
                              ),
                          ] else if (items[i].isHeading)
                            Semantics(
                              container: true,
                              header: true,
                              child: Container(
                                height: rowHigh,
                                alignment: AlignmentDirectional.centerStart,
                                padding: EdgeInsetsDirectional.only(
                                  start: checks ? _checkedAt : _labelAt,
                                  end: _endAt,
                                ),
                                child: RawCapCenter(
                                  child: Text(
                                    items[i].label!,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: headed,
                                  ),
                                ),
                              ),
                            )
                          else if (items[i].isDivider)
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
                                  color: ink.withValues(
                                    alpha: .10 + .04 * ink.r,
                                  ),
                                ),
                              ),
                            )
                          else
                            _Row(
                              key: level.keyOf(i),
                              entry: items[i],
                              shortcut: keys[i],
                              marked: level.at == i,
                              hasKeys: hasKeys,
                              open: open == i,
                              enabled: level.canPoint(i),
                              high: _rowHighAt(scaler, items[i]),
                              labelAt: labelAt,
                              checks: checks,
                              iconSide: icons ? iconSide : null,
                              modsWidth: mods,
                              lastWidth: last,
                              keyWide: keyWide,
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
      ),
    );
  }
}

// The rows of a panel. Where there is more than shows, that edge has a sign, and the rows go on for as long as the pointer is there.
class _Long extends StatefulWidget {
  const _Long({
    required this.level,
    required this.scroll,
    required this.ink,
    required this.onEdge,
    required this.child,
  });

  final _Level level;
  final ScrollController? scroll;
  final Color ink;
  final VoidCallback onEdge; // the pointer has come to an edge
  final Widget child;

  @override
  State<_Long> createState() => _LongState();
}

class _LongState extends State<_Long> with SingleTickerProviderStateMixin {
  late final _own = ScrollController();
  ScrollController get _scroll => widget.scroll ?? _own;

  int _way = 0; // where it goes on to: 1 down, -1 up
  Duration _last = Duration.zero;
  late final _goes = createTicker((now) {
    final by = (now - _last).inMicroseconds / 1e6 * _onward * _way,
        all = _scroll.position;
    _last = now;
    all.jumpTo((all.pixels + by).clamp(0, all.maxScrollExtent));
  });

  void _go(int way) {
    widget.onEdge();
    _goes.stop();
    _way = way;
    _last = Duration.zero;
    _goes.start();
  }

  bool _look(ScrollMetrics now) {
    final above = now.extentBefore > .5, below = now.extentAfter > .5;
    final level = widget.level;
    // The edge goes as its end is reached, and with it what would tell that the pointer left.
    if (_way > 0 ? !below : !above) _goes.stop();
    if (above != level.above || below != level.below) {
      setState(() {
        level
          ..above = above
          ..below = below;
      });
    }
    return false;
  }

  // The wheel turns it there too.
  void _wheel(PointerSignalEvent e) {
    if (e is! PointerScrollEvent) return;
    GestureBinding.instance.pointerSignalResolver.register(
      e,
      (_) => _scroll.position.pointerScroll(e.scrollDelta.dy),
    );
  }

  @override
  void dispose() {
    _goes.dispose();
    _own.dispose();
    super.dispose();
  }

  Widget _sign(AxisDirection way) => Positioned(
    top: way == AxisDirection.up ? 0 : null,
    bottom: way == AxisDirection.down ? 0 : null,
    left: 0,
    right: 0,
    height: _edge,
    child: MouseRegion(
      onEnter: (_) => _go(way == AxisDirection.down ? 1 : -1),
      onExit: (_) => _goes.stop(),
      child: Listener(
        behavior: HitTestBehavior.opaque,
        onPointerSignal: _wheel,
        child: Center(
          child: MenuChevron(
            way: way,
            height: 9,
            weight: 1.5,
            color: widget.ink.withValues(alpha: .85),
          ),
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final above = widget.level.above, below = widget.level.below;
    return NotificationListener<ScrollMetricsNotification>(
      onNotification: (n) => _look(n.metrics),
      child: NotificationListener<ScrollUpdateNotification>(
        onNotification: (n) => _look(n.metrics),
        child: Stack(
          children: [
            ClipRect(
              clipper: _Between(above ? _edge : 0, below ? _edge : 0),
              child: ScrollConfiguration(
                behavior: ScrollConfiguration.of(context)
                    .copyWith(scrollbars: false),
                child: SingleChildScrollView(
                  primary: false,
                  controller: _scroll,
                  padding: const EdgeInsets.symmetric(vertical: _pad),
                  child: widget.child,
                ),
              ),
            ),
            if (above) _sign(AxisDirection.up),
            if (below) _sign(AxisDirection.down),
          ],
        ),
      ),
    );
  }
}

class _Between extends CustomClipper<Rect> {
  const _Between(this.top, this.bottom);

  final double top, bottom;

  @override
  Rect getClip(Size size) =>
      Rect.fromLTRB(0, top, size.width, size.height - bottom);

  @override
  bool shouldReclip(_Between old) => top != old.top || bottom != old.bottom;
}

// One of the icons side by side: its name comes as a pointer rests on it.
class _Icon extends StatelessWidget {
  const _Icon({
    super.key,
    required this.entry,
    required this.marked,
    required this.hasKeys,
    required this.enabled,
    required this.ink,
    required this.onHover,
    required this.onPress,
  });

  final GlassMenuItem entry;
  final bool marked, hasKeys, enabled;
  final Color ink;
  final ValueChanged<Offset> onHover;
  final VoidCallback onPress;

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    return Semantics(
      role: entry.on != null
          ? SemanticsRole.menuItemCheckbox
          : SemanticsRole.menuItem,
      container: true,
      button: knowsFlagsAlone && entry.on == null ? true : null,
      focusable: enabled ? true : null,
      focused: enabled ? marked && hasKeys : null,
      enabled: enabled,
      checked: entry.on,
      mixed: entry.mixed ? true : null,
      label: entry.label,
      onTap: enabled ? onPress : null,
      child: ExcludeSemantics(
        child: GlassTooltip.internal(
          message: entry.label!,
          enabled: true,
          child: MouseRegion(
            cursor: enabled
                ? SystemMouseCursors.click
                : SystemMouseCursors.basic,
            onEnter: (e) => onHover(e.position),
            onHover: (e) => onHover(e.position),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              supportedDevices: _taps,
              onTap: enabled ? onPress : null,
              child: Container(
                width: _iconWideAt(scaler),
                height: _iconHighAt(scaler),
                alignment: Alignment.center,
                decoration: _markOf(
                  context,
                  ink,
                  marked: marked,
                  on: entry.checked ?? false,
                ),
                child: IconTheme(
                  data: IconThemeData(
                    size: scaler.scale(16),
                    color: marked
                        ? const Color(0xFFFFFFFF)
                        : ink.withValues(alpha: enabled ? .85 : _off),
                  ),
                  child: RowPicture(child: entry.icon!),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// The accent under what the pointer or the keys mark, and the grey under an icon that is [on].
Decoration _markOf(
  BuildContext context,
  Color ink, {
  required bool marked,
  bool on = false,
}) {
  final strong = GlassScope.highContrastOf(context),
      accent = pageAccent(context);
  return ShapeDecoration(
    color: !marked
        ? (on ? rowMark(ink) : null)
        : (systemBlue(context) ? macBlue.underWhite : accent.chosenRow).at(
            ink.r,
            strong ? 1 : 0,
          ),
    shape: GlassRoundedSuperellipseBorder(
      borderRadius: BorderRadius.circular(6),
    ),
  );
}

class _Row extends StatelessWidget {
  const _Row({
    super.key,
    required this.entry,
    required this.shortcut,
    required this.marked,
    required this.hasKeys,
    required this.open,
    required this.enabled,
    required this.high,
    required this.labelAt,
    required this.checks,
    required this.iconSide,
    required this.modsWidth,
    required this.lastWidth,
    required this.keyWide,
    required this.signSide,
    required this.ink,
    required this.onHover,
    required this.onPress,
  });

  final GlassMenuItem entry;
  final List<String>? shortcut;
  final bool marked, hasKeys, open, enabled, checks;
  final double high, labelAt, modsWidth, lastWidth, keyWide, signSide;
  final double? iconSide;
  final Color ink;
  final ValueChanged<Offset> onHover;
  final VoidCallback onPress;

  @override
  Widget build(BuildContext context) {
    const white = Color(0xFFFFFFFF);
    final main = marked ? white : ink.withValues(alpha: enabled ? .85 : _off);
    final strong = GlassScope.highContrastOf(context);
    final quiet = marked
        ? white
        : ink.withValues(alpha: enabled && strong ? _strongShortcut : _off);
    final more = entry.items != null, keys = shortcut;
    final platform = RawPlatformScope.of(context);
    Widget sign(String k) => IconTheme(
      data: IconThemeData(size: _signSide(k, signSide), color: quiet),
      child:
          _sign(k, platform) ??
          RawCapCenter(
            child: Text(k, style: TextStyle(color: quiet)),
          ),
    );
    final inner = labelAt - _pad, end = _endAt - _pad;
    return Semantics(
      role: entry.on != null
          ? SemanticsRole.menuItemCheckbox
          : SemanticsRole.menuItem,
      container: true,
      button: knowsFlagsAlone && entry.on == null ? true : null,
      focusable: enabled ? true : null,
      focused: enabled ? marked && hasKeys : null,
      enabled: enabled,
      checked: entry.on,
      mixed: entry.mixed ? true : null,
      expanded: more ? open : null,
      label: switch (entry.subtitle) {
        final line? => '${entry.label}, $line',
        null => entry.label,
      },
      hint: keys == null || keys.isEmpty
          ? null
          : rawShortcutKeys(
              context,
              entry.shortcut!,
              platform: platform,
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
            supportedDevices: _taps,
            onTap: enabled ? onPress : null,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: _pad),
              child: DecoratedBox(
                decoration: _markOf(context, ink, marked: marked),
                child: Container(
                  height: high,
                  // The middle of the capitals, of the check and of the keys lies half a point under the row's, as in Apple's.
                  padding: const EdgeInsets.only(top: 1),
                  child: Stack(
                    children: [
                      if (checks && (entry.checked == true || entry.mixed))
                        PositionedDirectional(
                          start: _checkMid - _pad - 4.5,
                          top: 0,
                          bottom: 0,
                          child: Center(
                            child: CustomPaint(
                              size: const Size(9, 8),
                              painter: _Check(main, mixed: entry.mixed),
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
                                    child: Center(
                                      child: switch (entry.icon) {
                                        final icon? => RowPicture(child: icon),
                                        null => null,
                                      },
                                    ),
                                  ),
                                ),
                              ),
                            Expanded(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  RawCapCenter(
                                    child: Text(
                                      entry.label!,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(color: main),
                                    ),
                                  ),
                                  if (entry.subtitle case final line?)
                                    RawCapCenter(
                                      child: Text(
                                        line,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: marked
                                              ? white
                                              : ink.withValues(
                                                  alpha: !enabled
                                                      ? _off
                                                      : strong
                                                      ? _strongShortcut
                                                      : .5,
                                                ),
                                        ),
                                      ),
                                    ),
                                ],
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
                                        spacing: _signGap,
                                        children: [
                                          for (final m in k.take(k.length - 1))
                                            sign(m),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: _keyGap),
                                    SizedBox(
                                      width: lastWidth,
                                      child: Align(
                                        alignment: Alignment.centerLeft,
                                        child: _isLetter(k.last, platform)
                                            ? SizedBox(
                                                width: keyWide,
                                                child: OverflowBox(
                                                  maxWidth: double.infinity,
                                                  child: sign(k.last),
                                                ),
                                              )
                                            : sign(k.last),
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
  const _Check(this.color, {required this.mixed});
  final Color color;

  // A line in its place, a little narrower, as AppKit's own signs are to each other.
  final bool mixed;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPath(
      mixed
          ? (Path()
              ..moveTo(size.width * .07, size.height / 2)
              ..lineTo(size.width * .93, size.height / 2))
          : (Path()
              ..moveTo(size.width * .05, size.height * .55)
              ..lineTo(size.width * .38, size.height * .92)
              ..lineTo(size.width * .95, size.height * .08)),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_Check old) => old.color != color || old.mixed != mixed;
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

// How large a sign is drawn beside words whose signs have the size [side]: ⌘ fills its place, so it is a step smaller than the rest.
double _signSide(String key, double side) => key == '⌘' ? side * .87 : side;

// Whether the key at the end of a shortcut stands in the middle of its column: a letter or a sign. A word (Space, F12) starts there.
bool _isLetter(String key, TargetPlatform platform) =>
    key.characters.length == 1 || _sign(key, platform) != null;

/// One key of a shortcut as a Mac shows it, [side] high, in the words' colour or tone: drawn where the menus draw it (the modifiers, Return, the
/// arrows and the delete keys), for a text face may not have those and a page's fallback for them comes late; otherwise in words.
class ShortcutKeySign extends StatelessWidget {
  /// Shows the key called [name]: a sign such as ⌘ or ⌫, or a letter or word.
  const ShortcutKeySign(
    this.name, {
    super.key,
    required this.side,
    this.platform = TargetPlatform.macOS,
  });

  /// The key's sign or word.
  final String name;

  /// Whose signs: the delete keys have one on Apple's systems only.
  final TargetPlatform platform;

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
      platform,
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

// ⌫ (back) or ⌦: a tag pointing back or forward with a cross in it, in the IconTheme's colour or in [ink], a little wider than its size.
class _Erase extends StatelessWidget {
  const _Erase({required this.back, required this.ink});

  final bool back;
  final Paint? ink;

  @override
  Widget build(BuildContext context) {
    final icon = IconTheme.of(context), side = icon.size ?? 11;
    return CustomPaint(
      size: Size(side * 1.09, side),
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
    final top = h * .114, bottom = h * .886, tip = w * .36;
    final c = Offset(w * .6, h / 2), arm = h * .15;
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
