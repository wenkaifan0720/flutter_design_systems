import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart'
    show
        RawButton,
        RawControlActions,
        RawPlatformScope,
        RawWidgetsLocalizations;

import 'bar.dart';
import 'built_in_words.dart';
import 'button.dart';
import 'change.dart' show GlassPanel;
import 'dim.dart' show Presented;
import 'float.dart' show GlassContextMenu, MenuToldOutside;
import 'glass.dart';
import 'ground.dart' show Ground;
import 'hover.dart' show hoverShown;
import 'laws.dart' show GlassKind;
import 'lists.dart';
import 'menu_item.dart';
import 'opened_by.dart' show openedByKeys;
import 'over_all.dart' show navigatorOver;
import 'ring.dart';
import 'run.dart';
import 'sizes.dart';
import 'stay_route.dart';
import 'tones.dart';

/// One button of a [GlassCustomizableGroup].
@immutable
class GlassCustomizableItem {
  /// Creates an item that is known by its [id].
  const GlassCustomizableItem({
    required this.id,
    required this.item,
    this.removable = true,
    this.shownAtFirst = true,
  });

  /// What it is known by in the saved order: the same in every version of the app, and another for each item of the group.
  final String id;

  /// The button. Its [GlassBarItem.semanticLabel] is its name where the person arranges the bar.
  final GlassBarItem item;

  /// Whether it may be taken out of the bar. One that may not can still be moved.
  final bool removable;

  /// Whether it is in the bar before the person has arranged it.
  final bool shownAtFirst;
}

/// Buttons on one glass whose order the person chooses, as in the toolbar of a Mac's app.
///
/// With a Mac's sizes a right click on an item offers to take it out and to customize the toolbar, and while Command is held (Control on
/// Windows and Linux) an item is dragged along the bar, or out of it. On an iPad the ··· menu has Customize Toolbar. That opens a palette of
/// all items: they are dragged into the bar, out of it and along it, or chosen with a tap; the palette also has them as a list, for the keys
/// and a screen reader. On an iPhone there is none of this, as there is none on Apple's, and the order that was saved holds.
///
/// Put what should always be there, in its place, into a [GlassButtonGroup] of its own. Have Customize Toolbar in the app's own menus too,
/// with [customize]. The last item can't be taken out.
///
/// The app keeps the order: save what [onOrderChanged] gives, and hand it back as [order] when the app starts.
///
/// ```dart
/// GlassNavigationBar(
///   trailing: [
///     GlassCustomizableGroup(
///       order: order,
///       onOrderChanged: (ids) => setState(() => order = ids),
///       items: [
///         GlassCustomizableItem(id: 'bold', item: bold),
///         GlassCustomizableItem(id: 'list', item: list, removable: false),
///         GlassCustomizableItem(id: 'draw', item: draw, shownAtFirst: false),
///       ],
///     ),
///     GlassButtonGroup(items: [share]),
///   ],
/// )
/// ```
class GlassCustomizableGroup extends StatefulWidget {
  /// Creates a group that shows those of [items] that [order] names.
  const GlassCustomizableGroup({
    super.key,
    required this.items,
    required this.order,
    required this.onOrderChanged,
    this.overflow = const [],
    this.place,
    this.kind = GlassKind.regular,
    this.brightness,
  });

  /// Every item there is, in the bar or not.
  final List<GlassCustomizableItem> items;

  /// The ids of the items in the bar, in reading order; null for those that are [GlassCustomizableItem.shownAtFirst], as [items] has them.
  ///
  /// An id that no item has is passed over. An item that may not be taken out is in the bar even where its id is missing, at the end.
  final List<String>? order;

  /// Called with the new order when the person has let go of an item. Null where nothing may be changed.
  final ValueChanged<List<String>>? onOrderChanged;

  /// See [GlassButtonGroup.overflow].
  final List<GlassMenuItem> overflow;

  /// See [GlassButtonGroup.place].
  final GlassBarPlace? place;

  /// Regular or clear glass.
  final GlassKind kind;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  /// Opens the palette of the [GlassCustomizableGroup] nearest to [context], for a command of the app's own, such as Customize Toolbar… in its
  /// View menu. Whether there was one that may be changed.
  static bool customize(BuildContext context) {
    final round = <Element>[context as Element];
    context.visitAncestorElements((above) {
      round.add(above);
      return true;
    });
    final places = {for (final (i, it) in round.indexed) it: i};
    _GlassCustomizableGroupState? nearest;
    var least = round.length;
    for (final group in _GlassCustomizableGroupState._all) {
      if (group.widget.onOrderChanged == null ||
          !TickerMode.valuesOf(group.context).enabled) {
        continue;
      }
      void look(Element at) {
        final far = places[at];
        if (far != null && far < least) {
          least = far;
          nearest = group;
        }
      }

      look(group.context as Element);
      group.context.visitAncestorElements((above) {
        look(above);
        return !places.containsKey(above);
      });
    }
    nearest?._open();
    return nearest != null;
  }

  @override
  State<GlassCustomizableGroup> createState() => _GlassCustomizableGroupState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('items', items.length))
      ..add(IterableProperty<String>('order', order, defaultValue: null))
      ..add(
        FlagProperty(
          'onOrderChanged',
          value: onOrderChanged != null,
          ifFalse: 'fixed',
        ),
      );
  }
}

class _GlassCustomizableGroupState extends State<GlassCustomizableGroup>
    with SingleTickerProviderStateMixin {
  // How the others make room, how the lifted one goes to its place, and how large it is in the hand.
  static final _room = spring(300, 0), _home = spring(280, 0);
  static const _held = 1.12;

  // How far above or under its bar an item is out of it.
  static const _out = 28.0;

  static final _all = <_GlassCustomizableGroupState>{};

  // The palette, while it is open; whether it shows its items as a list; and where each of them lies in it.
  StayRoute<void>? _palette;
  bool _list = false;
  final _tiles = <String, GlobalKey>{};
  // Told when what the palette shows is another.
  final _changed = _Told();

  // Whom a right click, or the menu key, is about.
  String? _asked;

  // The items that have no room and are in the ··· menu.
  Set<String> _folded = const {};

  // What is laid out of each, and of the line: first what stands in the bar, then what a menu that opens from it draws once more.
  final _boxes = <String, List<_RenderSlides>>{};
  final _lines = <_RenderGives>[];
  final _over = OverlayPortalController(debugLabel: 'GlassCustomizableGroup');
  late final Ticker _ticker = createTicker(_tick);
  Duration _last = Duration.zero;

  // The one that is carried, and the order while it is; where the pointer holds it, from its middle; and whether it has been let go of.
  String? _carried;
  List<String>? _live;
  Offset _grip = Offset.zero;
  bool _letGo = false, _gone = false, _waits = false;

  // Whether it comes out of the palette.
  bool _taken = false;

  // The carried one's middle on the screen, its size against the one in the bar, and how much of it is there.
  final _x = Run(points: true), _y = Run(points: true);
  // How much of the way home is left once it has been let go of, and where that began.
  final _way = Run();
  Offset _from = Offset.zero;
  final _size = Run()..put(1), _there = Run()..put(1);
  final _moved = _Told();

  GlassCustomizableItem? _item(String id) =>
      widget.items.where((item) => item.id == id).firstOrNull;

  List<String> get _first => [
    for (final item in widget.items)
      if (item.shownAtFirst || !item.removable) item.id,
  ];

  // The ids in the bar as the app has them.
  List<String> get _saved {
    final order = widget.order;
    if (order == null) return _first;
    final known = {for (final item in widget.items) item.id};
    final ids = <String>{...order.where(known.contains)};
    final all = [
      ...ids,
      for (final item in widget.items)
        if (!item.removable && !ids.contains(item.id)) item.id,
    ];
    // None of them is left: an empty bar would have no way back.
    return all.isEmpty ? _first : all;
  }

  _RenderSlides? _box(String id) {
    if (_folded.contains(id)) return null;
    final box = _boxes[id]?.firstOrNull;
    return box != null && box.hasSize ? box : null;
  }

  Offset? _tileAt(String id) {
    final box = _tiles[id]?.currentContext?.findRenderObject();
    return box is RenderBox && box.attached && box.hasSize
        ? box.localToGlobal(box.size.center(Offset.zero))
        : null;
  }

  // The bar's glass on the screen; null while nothing is in it.
  Rect? get _bar {
    final box = _width;
    return box == null || !box.hasSize
        ? null
        : MatrixUtils.transformRect(
            box.getTransformTo(null),
            Offset.zero & box.size,
          );
  }

  String _nameOf(GlassCustomizableItem item) {
    final words = item.item.label;
    return item.item.semanticLabel ?? (words is Text ? words.data : null) ?? '';
  }

  bool _mayGo(String id) =>
      (_item(id)?.removable ?? false) && _saved.length > 1;

  @override
  void initState() {
    super.initState();
    _all.add(this);
  }

  @override
  void didUpdateWidget(GlassCustomizableGroup old) {
    super.didUpdateWidget(old);
    if (_palette == null) return;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      widget.onOrderChanged == null ? _close() : _changed.tell();
    });
  }

  void _open() {
    if (_palette != null || widget.onOrderChanged == null) return;
    final (navigator, look) = navigatorOver(context);
    _list = openedByKeys(context) || MediaQuery.accessibleNavigationOf(context);
    final route = StayRoute<void>(
      look: look,
      bars: false,
      goes: const Duration(milliseconds: 300),
      builder: (open, onOpenChanged) =>
          _Palette(of: this, open: open, onClose: () => onOpenChanged(false)),
    );
    setState(() => _palette = route);
    navigator.push(route).whenComplete(() {
      if (mounted) setState(() => _palette = null);
    });
  }

  void _close() {
    final palette = _palette;
    if (palette != null && palette.isActive) {
      palette.navigator?.removeRoute(palette);
    }
  }

  // Gives the app [next]; those that are in the bar go to their new places from where they are.
  void _save(List<String> next) {
    if (_carried != null || listEquals(next, _saved)) return;
    if (Moves.of(context) == Moves.all) {
      for (final id in next) {
        _box(id)?.leave(_room);
      }
      _width?.leave(_room);
      _start();
    }
    widget.onOrderChanged?.call(next);
  }

  void _remove(String id) => _save([
    for (final other in _saved)
      if (other != id) other,
  ]);

  void _add(String id) => _save([..._saved, id]);

  void _useDefault() => _save(_first);

  // The menu is the group's, as it outlives a button that it takes out.
  void _ask(String id) {
    if (_asked != id) setState(() => _asked = id);
  }

  void _turn() {
    _list = !_list;
    _changed.tell();
  }

  // Escape puts what is carried back where it was.
  bool _key(KeyEvent event) {
    if (event is! KeyDownEvent ||
        event.logicalKey != LogicalKeyboardKey.escape ||
        _carried == null) {
      return false;
    }
    _drop(keeps: false);
    return true;
  }

  // It goes on while the item that was pressed is out of the bar.
  late final _hand = _CarryRecognizer(
    debugOwner: this,
    may: _mayCarry,
    onLift: (from, at) => _lift(_under, from, at),
    onCarry: _carry,
    onDrop: (keeps) => _drop(keeps: keeps),
  );
  String _under = '';

  _RenderGives? get _width => _lines.firstOrNull;

  @override
  void dispose() {
    _all.remove(this);
    HardwareKeyboard.instance.removeHandler(_key);
    if (_palette != null) {
      SchedulerBinding.instance.addPostFrameCallback((_) => _close());
    }
    _changed.dispose();
    _hand.dispose();
    _ticker.dispose();
    _moved.dispose();
    super.dispose();
  }

  bool _mayCarry() {
    if (widget.onOrderChanged == null || _carried != null) return false;
    if (_palette != null) return true;
    final keys = HardwareKeyboard.instance;
    return macSizesAt(context) &&
        (RawPlatformScope.of(context) == TargetPlatform.macOS
            ? keys.isMetaPressed
            : keys.isControlPressed);
  }

  void _start() {
    if (_ticker.isActive) return;
    _last = Duration.zero;
    _ticker.start();
  }

  void _tick(Duration now) {
    final dt = (now - _last).inMicroseconds / 1e6;
    _last = now;
    var moves = false;
    for (final boxes in _boxes.values) {
      for (final box in boxes) {
        if (box.step(dt)) moves = true;
      }
    }
    for (final line in _lines) {
      if (line.step(dt)) moves = true;
    }
    for (final run in [_size, _there, _way]) {
      if (run.step(dt)) moves = true;
    }
    if (_letGo && !_gone && !_waits) _toPlace();
    _moved.tell();
    if (moves) return;
    _ticker.stop();
    if (_letGo && !_waits) _land();
  }

  // Where the carried one belongs: its place in the bar, or in the palette.
  Offset? get _homeAt => switch (_carried) {
    null => null,
    final id => _box(id)?.place.center ?? (_taken ? _tileAt(id) : null),
  };

  // Its place may itself still be on its way, with the glass.
  void _toPlace() {
    final to = _homeAt;
    if (to == null) return;
    final at = Offset.lerp(to, _from, _way.x)!;
    _x.put(at.dx);
    _y.put(at.dy);
  }

  void _lift(String id, Offset from, Offset at) {
    final saved = _saved, taken = !saved.contains(id);
    final middle = taken ? _tileAt(id) : _box(id)?.middle;
    if (middle == null) return;
    _grip = from - middle;
    _x.put(middle.dx);
    _y.put(middle.dy);
    _size.put(1);
    _there.put(1);
    _way.put(0);
    if (Moves.of(context) == Moves.all) _size.go(_held, _room, null);
    setState(() {
      _carried = id;
      _live = saved;
      _taken = taken;
      _letGo = _gone = _waits = false;
    });
    _changed.tell();
    HardwareKeyboard.instance.addHandler(_key);
    if (_palette == null) _over.show();
    _start();
    _carry(at);
  }

  // The pointer is at [at]: the carried one goes along, and the others make room for it, all in the frame that is drawn next.
  void _carry(Offset at) {
    final id = _carried, live = _live;
    if (id == null || live == null || _letGo) return;
    final to = at - _grip;
    _x.put(to.dx);
    _y.put(to.dy);
    _moved.tell();
    final others = [
      for (final other in live)
        if (other != id) other,
    ];
    final boxes = [
      for (final other in others)
        if (_box(other) case final box?) (other, box.place),
    ];
    final line = _bar,
        out =
            line == null ||
            (_taken || (_item(id)?.removable ?? true) && others.isNotEmpty) &&
                (to.dy - line.center.dy).abs() > line.height / 2 + _out;
    final List<String> next;
    if (out) {
      next = others;
    } else {
      final ahead = Directionality.of(context) == TextDirection.ltr ? 1 : -1;
      final before = boxes
          .where((it) => (to.dx - it.$2.center.dx) * ahead > 0)
          .lastOrNull;
      // Those without room stay behind it.
      next = [...others]
        ..insert(before == null ? 0 : others.indexOf(before.$1) + 1, id);
    }
    if (listEquals(next, live)) return;
    _order(next);
  }

  // Shows [next]: every one that stands goes from where it is seen to its new place.
  void _order(List<String> next) {
    final still = Moves.of(context) != Moves.all;
    for (final id in next) {
      if (id != _carried) _box(id)?.leave(still ? null : _room);
    }
    if (!still) _width?.leave(_room);
    setState(() => _live = next);
    _start();
  }

  void _drop({required bool keeps}) {
    final id = _carried, live = _live;
    if (id == null || live == null || _letGo) return;
    final saved = _saved;
    if (!keeps && !listEquals(live, saved)) _order(saved);
    setState(() => _letGo = true);
    _gone = keeps && !_taken && !live.contains(id);
    if (_gone) {
      _there.go(0, _home, null);
      _size.go(.6, _home, null);
    } else {
      // Its place is known once the bar has been laid out with it.
      _waits = true;
      SchedulerBinding.instance.addPostFrameCallback((_) {
        _waits = false;
        if (!mounted || !_letGo) return;
        if (_homeAt != null && Moves.of(context) == Moves.all) {
          _from = Offset(_x.x, _y.x);
          _way
            ..put(1)
            ..go(0, _home, null);
          _size.go(1, _home, null);
          _start();
        } else {
          _land();
        }
      });
    }
    _start();
    if (keeps && !listEquals(live, saved)) widget.onOrderChanged?.call(live);
  }

  void _land() {
    if (!mounted || _carried == null) return;
    HardwareKeyboard.instance.removeHandler(_key);
    if (_over.isShowing) _over.hide();
    setState(() {
      _carried = _live = null;
      _letGo = _gone = _taken = false;
    });
    _changed.tell();
  }

  Widget _menued(Widget group) {
    if (widget.onOrderChanged == null || !macSizesAt(context)) return group;
    final words = BuiltInWords.of(context), id = _asked;
    // Each button tells a screen reader what the menu does.
    return MenuToldOutside(
      child: GlassContextMenu(
        previewShape: const StadiumBorder(),
        items: [
          if (id != null && _saved.contains(id) && _mayGo(id))
            GlassMenuItem(
              label: words.removeFromToolbar,
              onPressed: () => _remove(id),
            ),
          GlassMenuItem(label: words.customizeToolbar, onPressed: _open),
        ],
        child: group,
      ),
    );
  }

  Widget _wrap(List<GlassCustomizableItem> shown, int i, Widget button) {
    final id = shown[i].id, words = BuiltInWords.of(context);
    final asks = widget.onOrderChanged != null && macSizesAt(context),
        slides = _Slides(
          all: _boxes[id] ??= [],
          away: id == _carried,
          comes: _palette != null && id != _carried,
          child: button,
        );
    return Listener(
      key: ValueKey(id),
      onPointerDown: (event) {
        _ask(id);
        if (!_hand.isPointerAllowed(event)) return;
        _under = id;
        _hand
          ..atOnce = true
          ..addPointer(event);
      },
      child: asks
          ? RawControlActions(
              actions: {
                if (_mayGo(id))
                  CustomSemanticsAction(label: words.removeFromToolbar): () =>
                      _remove(id),
                CustomSemanticsAction(label: words.customizeTitle): _open,
              },
              child: Focus(
                canRequestFocus: false,
                skipTraversal: true,
                includeSemantics: false,
                onFocusChange: (on) {
                  if (on) _ask(id);
                },
                child: slides,
              ),
            )
          : slides,
    );
  }

  // What is in the hand: the button on a glass of its own, over everything.
  Widget _inHand(BuildContext context) {
    final item = _carried == null ? null : _item(_carried!);
    if (item == null) return const SizedBox.shrink();
    final overlay =
        Overlay.of(context).context.findRenderObject()! as RenderBox;
    final hand = ListenableBuilder(
      listenable: _moved,
      builder: (context, child) {
        final at = overlay.globalToLocal(Offset(_x.x, _y.x));
        return Positioned(
          left: at.dx,
          top: at.dy,
          child: FractionalTranslation(
            translation: const Offset(-.5, -.5),
            child: Transform.scale(
              scale: _size.x,
              child: Opacity(opacity: _there.x.clamp(0, 1), child: child),
            ),
          ),
        );
      },
      child: IgnorePointer(
        child: ExcludeSemantics(
          child: ExcludeFocus(
            child: GlassButtonGroup(
              items: [item.item],
              place: widget.place,
              kind: widget.kind,
              brightness: widget.brightness,
            ),
          ),
        ),
      ),
    );
    // Nothing under it takes note of the pointer meanwhile.
    return Stack(
      children: [
        const Positioned.fill(
          child: MouseRegion(cursor: SystemMouseCursors.grabbing),
        ),
        hand,
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    assert(
      {for (final item in widget.items) item.id}.length == widget.items.length,
      'Each item has an id of its own.',
    );
    final shown = [for (final id in _live ?? _saved) ?_item(id)];
    // An iPad's ··· menu has the command, after Apple's documentation.
    final asks =
        widget.onOrderChanged != null &&
        !macSizesAt(context) &&
        MediaQuery.sizeOf(context).shortestSide >= 600;
    return OverlayPortal.overlayChildLayoutBuilder(
      controller: _over,
      overlayChildBuilder: (context, _) => _inHand(context),
      child: shown.isEmpty
          ? const SizedBox.shrink()
          : _menued(
              GlassButtonGroup.arranged(
                items: [for (final item in shown) item.item],
                overflow: [
                  ...widget.overflow,
                  if (asks)
                    GlassMenuItem(
                      label: BuiltInWords.of(context).customizeTitle,
                      onPressed: _open,
                    ),
                ],
                onFolded: (places) => _folded = {
                  for (final i in places)
                    if (i < shown.length) shown[i].id,
                },
                place: widget.place,
                kind: widget.kind,
                brightness: widget.brightness,
                carries: _carried != null,
                wrap: (i, button) => _wrap(shown, i, button),
                wrapLine: (line) => _Gives(all: _lines, child: line),
              ),
            ),
    );
  }
}

class _Told extends ChangeNotifier {
  void tell() => notifyListeners();
}

// Takes a pointer at once where its item may be carried, so that the button under it doesn't answer, and lifts once it has moved a little.
class _CarryRecognizer extends OneSequenceGestureRecognizer {
  _CarryRecognizer({
    super.debugOwner,
    required this.may,
    required this.onLift,
    required this.onCarry,
    required this.onDrop,
  });

  final bool Function() may;
  final void Function(Offset from, Offset at) onLift;
  final ValueChanged<Offset> onCarry;
  // Whether what was done is kept.
  final ValueChanged<bool> onDrop;

  /// Whether the next pointer is taken as it comes down, or only once it moves: a tap is the button's then.
  bool atOnce = true;

  Offset? _from;
  bool _lifted = false;

  @override
  bool isPointerAllowed(PointerDownEvent event) =>
      event.buttons == kPrimaryButton && _from == null && may();

  @override
  void addAllowedPointer(PointerDownEvent event) {
    super.addAllowedPointer(event);
    _from = event.position;
    _lifted = false;
    if (atOnce) resolve(GestureDisposition.accepted);
  }

  // Something else has the pointer, as a list that scrolls.
  @override
  void rejectGesture(int pointer) {
    super.rejectGesture(pointer);
    if (!_lifted) _from = null;
  }

  @override
  void handleEvent(PointerEvent event) {
    final from = _from;
    if (from == null) return;
    if (event is PointerMoveEvent) {
      if (_lifted) {
        onCarry(event.position);
      } else if ((event.position - from).distance >
          computeHitSlop(event.kind, gestureSettings)) {
        _lifted = true;
        resolve(GestureDisposition.accepted);
        onLift(from, event.position);
      }
    } else if (event is PointerUpEvent || event is PointerCancelEvent) {
      final lifted = _lifted;
      _from = null;
      _lifted = false;
      if (lifted) onDrop(event is PointerUpEvent);
      stopTrackingPointer(event.pointer);
    }
  }

  @override
  void didStopTrackingLastPointer(int pointer) => _from = null;

  @override
  String get debugDescription => 'carry a bar item';
}

// Draws [child] on its way from where it was to where it is laid out; nothing of it, but its room, while it is [away].
class _Slides extends SingleChildRenderObjectWidget {
  const _Slides({
    required this.all,
    required this.away,
    this.comes = false,
    super.child,
  });

  /// Where it puts itself while it is there.
  final List<_RenderSlides> all;
  final bool away;

  /// Whether it fades in, as one that the palette has put into the bar.
  final bool comes;

  @override
  _RenderSlides createRenderObject(BuildContext context) =>
      _RenderSlides(all, away, comes: comes && Moves.of(context) == Moves.all);

  @override
  void updateRenderObject(BuildContext context, _RenderSlides render) =>
      render.away = away;
}

class _RenderSlides extends RenderProxyBox {
  _RenderSlides(this._all, this._away, {required bool comes}) {
    _there.put(comes ? 0 : 1);
    if (comes) _there.go(1, _GlassCustomizableGroupState._room, null);
  }

  final List<_RenderSlides> _all;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _all.add(this);
  }

  @override
  void detach() {
    _all.remove(this);
    super.detach();
  }

  // How much of it is there.
  final _there = Run();

  @override
  bool get alwaysNeedsCompositing => child != null && _there.x < 1;

  bool _away;
  set away(bool value) {
    if (value == _away) return;
    _away = value;
    if (value) _run.put(0);
    markNeedsPaint();
  }

  // How far from its place it is drawn. And where it was on the screen when its place was changed, until it is painted in the new one: then
  // the way is known, in the very frame that lays the bar out anew.
  final _run = Run(points: true);
  double? _from;
  SpringDescription? _spring;

  /// Its place on the screen.
  Rect get place =>
      MatrixUtils.transformRect(getTransformTo(null), Offset.zero & size);

  /// Where its middle is seen on the screen.
  Offset get middle => place.center.translate(_run.x, 0);

  /// Its place is about to change: it goes there on [spring], or at once.
  void leave(SpringDescription? spring) {
    _from = spring == null ? null : _from ?? middle.dx;
    _spring = spring;
    if (spring == null) _run.put(0);
    markNeedsPaint();
  }

  /// Goes on for [dt] seconds. Whether it moved.
  bool step(double dt) {
    if (_from != null) return true;
    final was = alwaysNeedsCompositing;
    final comes = _there.step(dt), moves = _run.step(dt);
    if (!comes && !moves) return false;
    if (was != alwaysNeedsCompositing) markNeedsCompositingBitsUpdate();
    markNeedsPaint();
    return true;
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (_from case final from?) {
      _from = null;
      final v = _run.v;
      _run
        ..put(from - place.center.dx)
        ..v = v
        ..go(0, _spring!, null);
    }
    if (_away) return;
    final at = offset.translate(_run.x, 0);
    if (_there.x >= 1) {
      layer = null;
      return super.paint(context, at);
    }
    layer = context.pushOpacity(
      at,
      (_there.x.clamp(0, 1) * 255).round(),
      super.paint,
      oldLayer: layer as OpacityLayer?,
    );
  }

  @override
  void applyPaintTransform(RenderObject child, Matrix4 transform) =>
      transform.translateByDouble(_run.x, 0, 0, 1);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      result.addWithPaintOffset(
        offset: Offset(_run.x, 0),
        position: position,
        hitTest: (result, position) =>
            super.hitTestChildren(result, position: position),
      );
}

// As wide as the line in it, and after that has become another one on its way to the new width: the glass round it goes along.
class _Gives extends SingleChildRenderObjectWidget {
  const _Gives({required this.all, super.child});

  /// Where it puts itself while it is there.
  final List<_RenderGives> all;

  @override
  _RenderGives createRenderObject(BuildContext context) =>
      _RenderGives(all, Directionality.of(context));

  @override
  void updateRenderObject(BuildContext context, _RenderGives render) =>
      render.way = Directionality.of(context);
}

class _RenderGives extends RenderShiftedBox {
  _RenderGives(this._all, this._way) : super(null);

  final List<_RenderGives> _all;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _all.add(this);
  }

  @override
  void detach() {
    _all.remove(this);
    super.detach();
  }

  TextDirection _way;
  set way(TextDirection value) {
    if (value == _way) return;
    _way = value;
    markNeedsLayout();
  }

  // By how much it is wider than its line; and how wide it was, until the new line has been laid out.
  final _run = Run(points: true);
  double? _from;
  SpringDescription? _spring;

  /// Its line is about to change.
  void leave(SpringDescription spring) {
    _from ??= size.width;
    _spring = spring;
    markNeedsLayout();
  }

  /// Goes on for [dt] seconds. Whether it moved.
  bool step(double dt) {
    if (_from != null) return true;
    if (!_run.step(dt)) return false;
    markNeedsLayout();
    return true;
  }

  double _extra(double line) => _from == null ? _run.x : _from! - line;

  @override
  double computeMaxIntrinsicWidth(double height) {
    final line = super.computeMaxIntrinsicWidth(height);
    return line + _extra(line);
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final line = child?.getDryLayout(constraints) ?? Size.zero;
    return constraints.constrain(
      Size(line.width + _extra(line.width), line.height),
    );
  }

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    child.layout(constraints, parentUsesSize: true);
    final line = child.size;
    if (_from case final from?) {
      _from = null;
      final v = _run.v;
      _run
        ..put(from - line.width)
        ..v = v
        ..go(0, _spring!, null);
    }
    size = constraints.constrain(Size(line.width + _run.x, line.height));
    (child.parentData! as BoxParentData).offset = Offset(
      _way == TextDirection.ltr ? 0 : size.width - line.width,
      0,
    );
  }
}

// The palette of a [GlassCustomizableGroup]: every item there is, to be dragged into the bar, which stays within reach above it. Apple's is a
// sheet under a Mac's toolbar; how macOS 27 draws it hasn't been seen, so the look is ours.
class _Palette extends StatelessWidget {
  const _Palette({required this.of, required this.open, required this.onClose});

  final _GlassCustomizableGroupState of;
  final bool open;
  final VoidCallback onClose;

  KeyEventResult _key(FocusNode _, KeyEvent event) {
    if (event is! KeyDownEvent ||
        event.logicalKey != LogicalKeyboardKey.escape) {
      return KeyEventResult.ignored;
    }
    // While something is carried, Escape puts that back.
    if (of._carried == null) onClose();
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: of._changed,
    builder: (context, _) {
      if (!of.mounted) return const SizedBox.shrink();
      final bar = of._bar, screen = MediaQuery.paddingOf(context);
      return Focus(
        autofocus: true,
        skipTraversal: true,
        includeSemantics: false,
        onKeyEvent: _key,
        child: Stack(
          children: [
            // The page waits, but for the bar.
            Positioned.fill(
              child: BlockSemantics(
                child: IgnorePointer(ignoring: !open, child: _Cover(of)),
              ),
            ),
            Positioned.fill(
              child: CustomSingleChildLayout(
                delegate: _Middle(
                  insets: screen + const EdgeInsets.all(16),
                  below: bar,
                ),
                child: Semantics(
                  scopesRoute: true,
                  namesRoute: true,
                  explicitChildNodes: true,
                  label: BuiltInWords.of(context).customizeTitle,
                  child: ExcludeFocus(
                    excluding: !open,
                    child: GlassPanel(
                      child: Glass(
                        shown: open,
                        shape: GlassShape.rounded(
                          macSizesAt(context) ? 20 : 34,
                        ),
                        child: Listener(
                          behavior: HitTestBehavior.opaque,
                          child: Presented(
                            child: outOfGlassBar(
                              Ground.glass(
                                child: _Board(of: of, onDone: onClose),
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
            if (of._carried != null)
              Positioned.fill(child: of._inHand(context)),
          ],
        ),
      );
    },
  );
}

// In the middle of the window, or as far under the bar as it has to be.
class _Middle extends SingleChildLayoutDelegate {
  const _Middle({required this.insets, required this.below});

  final EdgeInsets insets;
  final Rect? below;

  static const _gap = 12.0;

  // The top of the room there is. A bar along the foot of the window leaves the room over it.
  Rect _room(Size size) {
    final all = insets.deflateRect(Offset.zero & size), bar = below;
    if (bar == null) return all;
    return bar.center.dy < size.height / 2
        ? Rect.fromLTRB(all.left, bar.bottom + _gap, all.right, all.bottom)
        : Rect.fromLTRB(all.left, all.top, all.right, bar.top - _gap);
  }

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    final room = _room(constraints.biggest);
    return BoxConstraints(
      maxWidth: clampDouble(room.width, 0, 540),
      maxHeight: clampDouble(room.height, 0, double.infinity),
    );
  }

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final room = _room(size);
    return Offset(
      (size.width - childSize.width) / 2,
      clampDouble(
        (size.height - childSize.height) / 2,
        room.top,
        room.bottom - childSize.height < room.top
            ? room.top
            : room.bottom - childSize.height,
      ),
    );
  }

  @override
  bool shouldRelayout(_Middle old) =>
      old.insets != insets || old.below != below;
}

// Takes what is pressed on the page, but lets the bar have its own, and draws a line round that.
class _Cover extends LeafRenderObjectWidget {
  const _Cover(this.of);

  final _GlassCustomizableGroupState of;

  @override
  _RenderCover createRenderObject(BuildContext context) =>
      _RenderCover(of, GlassScope.accentOf(context));

  @override
  void updateRenderObject(BuildContext context, _RenderCover render) =>
      render.accent = GlassScope.accentOf(context);
}

class _RenderCover extends RenderBox {
  _RenderCover(this.of, this._accent);

  final _GlassCustomizableGroupState of;

  Color _accent;
  set accent(Color value) {
    if (value == _accent) return;
    _accent = value;
    markNeedsPaint();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    of._moved.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    of._moved.removeListener(markNeedsPaint);
    super.detach();
  }

  @override
  bool get sizedByParent => true;

  @override
  Size computeDryLayout(BoxConstraints constraints) => constraints.biggest;

  // The glass reaches a little beyond its line of buttons.
  Rect? get _hole {
    final bar = of._bar;
    return bar?.shift(-localToGlobal(Offset.zero)).inflate(8);
  }

  @override
  bool hitTestSelf(Offset position) => !(_hole?.contains(position) ?? false);

  @override
  void paint(PaintingContext context, Offset offset) {
    final hole = _hole;
    if (hole == null) return;
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          hole.shift(offset),
          Radius.circular(hole.height / 2),
        ),
      );
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = _accent.withValues(alpha: .8);
    for (final part in path.computeMetrics()) {
      final count = (part.length / 9).round(), step = part.length / count;
      for (var i = 0; i < count; i++) {
        context.canvas.drawPath(
          part.extractPath(i * step, (i + .55) * step),
          line,
        );
      }
    }
  }
}

class _Board extends StatelessWidget {
  const _Board({required this.of, required this.onDone});

  final _GlassCustomizableGroupState of;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) => TonesChange(
    brightness: null,
    builder: (context, dark, strong) {
      final words = BuiltInWords.of(context),
          desk = macSizesAt(context),
          edge = desk ? 20.0 : 24.0,
          ink = pageInk(context).at(dark, strong);
      final style = TextStyle(
        fontSize: desk ? 13 : 17,
        height: 1.3,
        leadingDistribution: TextLeadingDistribution.even,
        color: ink,
        decoration: TextDecoration.none,
      );
      return DefaultTextStyle.merge(
        style: style,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(edge, edge, edge, 12),
              child: of._list
                  ? Semantics(
                      header: true,
                      child: Text(
                        words.customizeTitle,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    )
                  : Text(words.dragToToolbar),
            ),
            Flexible(
              child: SingleChildScrollView(
                primary: false,
                child: of._list
                    ? _Rows(of: of, ink: ink, dark: dark, strong: strong)
                    : Padding(
                        padding: EdgeInsets.fromLTRB(edge - 8, 8, edge - 8, 16),
                        child: LayoutBuilder(
                          builder: (context, room) {
                            // As many in a line as have room, over all of its width.
                            final least = MediaQuery.textScalerOf(context)
                                    .scale(desk ? 76 : 92),
                                count = math.max(room.maxWidth ~/ least, 1);
                            return Wrap(
                              runSpacing: 12,
                              children: [
                                for (final item in of.widget.items)
                                  _Tile(
                                    of: of,
                                    item: item,
                                    ink: ink,
                                    wide: (room.maxWidth / count)
                                        .floorToDouble(),
                                  ),
                              ],
                            );
                          },
                        ),
                      ),
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: edge),
              child: SizedBox(
                height: 1,
                child: ColoredBox(color: ink.withValues(alpha: .12)),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(edge, 12, edge, edge - 4),
              child: Row(
                children: [
                  Expanded(
                    child: Wrap(
                      spacing: desk ? 16 : 20,
                      runSpacing: 4,
                      children: [
                        GlassButton.plain(
                          size: GlassButtonSize.small,
                          onPressed: of._useDefault,
                          child: Text(words.useDefaultSet),
                        ),
                        GlassButton.plain(
                          size: GlassButtonSize.small,
                          onPressed: of._turn,
                          child: Text(
                            of._list ? words.showAsIcons : words.showAsList,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  GlassButton(
                    size: desk ? GlassButtonSize.small : GlassButtonSize.medium,
                    tint: GlassScope.accentOf(context),
                    isDefaultAction: true,
                    onPressed: onDone,
                    child: Text(
                      RawWidgetsLocalizations.of(context).doneButtonLabel,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    },
  );
}

// An item in the palette, faint while it is in the bar. A tap puts it there, or takes it out.
class _Tile extends StatelessWidget {
  const _Tile({
    required this.of,
    required this.item,
    required this.ink,
    required this.wide,
  });

  final _GlassCustomizableGroupState of;
  final GlassCustomizableItem item;
  final Color ink;
  final double wide;

  @override
  Widget build(BuildContext context) {
    final id = item.id,
        desk = macSizesAt(context),
        // The signs grow with the words under them, as in the list.
        text = MediaQuery.textScalerOf(context)
            .clamp(maxScaleFactor: 1.6),
        side = text.scale(desk ? 36 : 44),
        carried = id == of._carried && of._taken,
        shown = (of._live ?? of._saved).contains(id),
        name = of._nameOf(item),
        words = item.item.icon == null;
    return Listener(
      onPointerDown: (event) {
        if (shown || !of._hand.isPointerAllowed(event)) return;
        of._under = id;
        of._hand
          ..atOnce = false
          ..addPointer(event);
      },
      child: RawButton(
        onPressed: !shown
            ? () => of._add(id)
            : of._mayGo(id)
            ? () => of._remove(id)
            : null,
        semanticLabel: name,
        semanticSelected: shown,
        builder: (context, states, _) => SizedBox(
          width: wide,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 5,
            children: [
              Ring(
                shown: states.contains(WidgetState.focused),
                child: Opacity(
                  opacity: carried
                      ? 0
                      : shown
                      ? .35
                      : 1,
                  child: DecoratedBox(
                    decoration: ShapeDecoration(
                      shape: const StadiumBorder(),
                      color: ink.withValues(
                        alpha: states.contains(WidgetState.pressed)
                            ? .16
                            : hoverShown(context, states)
                            ? .11
                            : .07,
                      ),
                    ),
                    child: ConstrainedBox(
                      key: of._tiles[id] ??= GlobalKey(
                        debugLabel: 'palette $id',
                      ),
                      constraints: BoxConstraints(
                        minWidth: side,
                        minHeight: side,
                      ),
                      child: Center(
                        widthFactor: 1,
                        heightFactor: 1,
                        child: IconTheme.merge(
                          data: IconThemeData(
                            size: text.scale(desk ? 20 : 26),
                            color: ink,
                          ),
                          child: words
                              ? Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                  ),
                                  child: item.item.label,
                                )
                              // One that grows with the text by itself would do so twice.
                              : MediaQuery.withNoTextScaling(
                                  child: item.item.icon!,
                                ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              if (!words)
                Opacity(
                  opacity: shown || carried ? .5 : 1,
                  child: Text(
                    name,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: desk ? 11 : 13,
                      height: 1.2,
                      leadingDistribution: TextLeadingDistribution.even,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// The same as a list, in which the keys and a screen reader do all that dragging does.
class _Rows extends StatelessWidget {
  const _Rows({
    required this.of,
    required this.ink,
    required this.dark,
    required this.strong,
  });

  final _GlassCustomizableGroupState of;
  final Color ink;
  final double dark, strong;

  static const _red = Tones(
        Color(0xFFFF383C),
        Color(0xFFFF4245),
        Color(0xFFE9152D),
        Color(0xFFFF6165),
      ),
      _green = Tones(
        Color(0xFF34C759),
        Color(0xFF30D158),
        Color(0xFF008932),
        Color(0xFF4AD968),
      );

  Widget _title(BuildContext context, GlassCustomizableItem item) {
    final side = MediaQuery.textScalerOf(context)
        .clamp(maxScaleFactor: 1.6)
        .scale(macSizesAt(context) ? 18 : 26);
    return Row(
      spacing: 10,
      children: [
        // One without a sign stands under the others' names.
        if (of.widget.items.any((item) => item.item.icon != null))
          IconTheme.merge(
            data: IconThemeData(size: side, color: ink),
            child: ExcludeSemantics(
              child: SizedBox(
                width: side * 1.3,
                // As high as the rows that can't be moved.
                height: macSizesAt(context) ? math.max(side, 22) : side,
                child: Center(
                  heightFactor: 1,
                  child: switch (item.item.icon) {
                    final icon? => MediaQuery.withNoTextScaling(child: icon),
                    null => null,
                  },
                ),
              ),
            ),
          ),
        Expanded(child: Text(of._nameOf(item))),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final words = BuiltInWords.of(context), saved = of._saved;
    final others = [
      for (final item in of.widget.items)
        if (!saved.contains(item.id)) item,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (saved.isNotEmpty)
          GlassReorderableSection<String>(
            header: Text(words.inToolbar),
            items: saved,
            labelOf: (id) => of._nameOf(of._item(id)!),
            onReorder: (from, to) {
              final next = [...saved];
              next.insert(to, next.removeAt(from));
              of._save(next);
            },
            itemBuilder: (context, id, grabber) {
              final item = of._item(id)!;
              return GlassListRow(
                leading: _Mark(
                  adds: false,
                  color: _red.at(dark, strong),
                  label: '${words.removeFromToolbar}, ${of._nameOf(item)}',
                  onPressed: of._mayGo(id) ? () => of._remove(id) : null,
                ),
                title: _title(context, item),
                trailing: grabber,
              );
            },
          ),
        if (others.isNotEmpty)
          GlassListSection(
            header: Text(RawWidgetsLocalizations.of(context).moreButtonTooltip),
            children: [
              for (final item in others)
                GlassListRow(
                  key: ValueKey(item.id),
                  leading: _Mark(
                    adds: true,
                    color: _green.at(dark, strong),
                    label: '${words.add}, ${of._nameOf(item)}',
                    onPressed: () => of._add(item.id),
                  ),
                  title: _title(context, item),
                ),
            ],
          ),
      ],
    );
  }
}

// A minus or a plus on a disc, as before the rows of a list that is edited.
class _Mark extends StatelessWidget {
  const _Mark({
    required this.adds,
    required this.color,
    required this.label,
    required this.onPressed,
  });

  final bool adds;
  final Color color;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final side = MediaQuery.textScalerOf(context)
        .clamp(maxScaleFactor: 1.6)
        .scale(macSizesAt(context) ? 16 : 22);
    return RawButton(
      onPressed: onPressed,
      semanticLabel: label,
      // Room for a finger round it, in the column before the words.
      minimumSize: macSizesAt(context)
          ? const Size.square(24)
          : const Size(38, 44),
      builder: (context, states, _) => Align(
        alignment: AlignmentDirectional.centerStart,
        widthFactor: 1,
        heightFactor: 1,
        child: Ring(
          shown: states.contains(WidgetState.focused),
          child: Opacity(
            opacity: onPressed == null
                ? .25
                : states.contains(WidgetState.pressed)
                ? .6
                : 1,
            child: CustomPaint(
              size: Size.square(side),
              painter: _MarkPainter(color, adds: adds),
            ),
          ),
        ),
      ),
    );
  }
}

class _MarkPainter extends CustomPainter {
  const _MarkPainter(this.color, {required this.adds});

  final Color color;
  final bool adds;

  @override
  void paint(Canvas canvas, Size size) {
    final middle = size.center(Offset.zero),
        arm = size.width * .25,
        line = Paint()
          ..color = const Color(0xFFFFFFFF)
          ..strokeWidth = size.width * .09
          ..strokeCap = StrokeCap.round;
    canvas
      ..drawCircle(middle, size.width / 2, Paint()..color = color)
      ..drawLine(middle.translate(-arm, 0), middle.translate(arm, 0), line);
    if (adds) {
      canvas.drawLine(
        middle.translate(0, -arm),
        middle.translate(0, arm),
        line,
      );
    }
  }

  @override
  bool shouldRepaint(_MarkPainter old) =>
      old.color != color || old.adds != adds;
}
