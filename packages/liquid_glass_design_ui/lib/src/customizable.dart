import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart' show HardwareKeyboard;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawPlatformScope;

import 'bar.dart';
import 'laws.dart' show GlassKind;
import 'menu_item.dart';
import 'run.dart';
import 'sizes.dart';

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
/// With a Mac's sizes an item is dragged along the bar while Command is held (Control on Windows and Linux), and out of it to take it away.
/// Put what should always be there, in its place, into a [GlassButtonGroup] of its own.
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

  final _keys = <String, GlobalKey>{};
  final _glass = GlobalKey();
  final _over = OverlayPortalController(debugLabel: 'GlassCustomizableGroup');
  late final Ticker _ticker = createTicker(_tick);
  Duration _last = Duration.zero;

  // The one that is carried, and the order while it is; where the pointer holds it, from its middle; and whether it has been let go of.
  String? _carried;
  List<String>? _live;
  Offset _grip = Offset.zero;
  bool _letGo = false, _gone = false, _waits = false;

  // The carried one's middle on the screen, its size against the one in the bar, and how much of it is there.
  final _x = Run(points: true), _y = Run(points: true);
  // How much of the way home is left once it has been let go of, and where that began.
  final _way = Run();
  Offset _from = Offset.zero;
  final _size = Run()..put(1), _there = Run()..put(1);
  final _moved = _Told();

  GlassCustomizableItem? _item(String id) =>
      widget.items.where((item) => item.id == id).firstOrNull;

  // The ids in the bar as the app has them.
  List<String> get _saved {
    final order = widget.order;
    if (order == null) {
      return [
        for (final item in widget.items)
          if (item.shownAtFirst || !item.removable) item.id,
      ];
    }
    final known = {for (final item in widget.items) item.id};
    final ids = <String>{...order.where(known.contains)};
    return [
      ...ids,
      for (final item in widget.items)
        if (!item.removable && !ids.contains(item.id)) item.id,
    ];
  }

  GlobalKey _keyOf(String id) =>
      _keys[id] ??= GlobalKey(debugLabel: 'GlassCustomizableItem $id');

  _RenderSlides? _box(String id) {
    final box = _keys[id]?.currentContext?.findRenderObject();
    return box is _RenderSlides && box.attached && box.hasSize ? box : null;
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

  _RenderGives? get _width {
    final box = _glass.currentContext?.findRenderObject();
    return box is _RenderGives && box.attached ? box : null;
  }

  @override
  void dispose() {
    _hand.dispose();
    _ticker.dispose();
    _moved.dispose();
    super.dispose();
  }

  bool _mayCarry() {
    if (widget.onOrderChanged == null || _carried != null) return false;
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
    for (final key in _keys.values) {
      final box = key.currentContext?.findRenderObject();
      if (box is _RenderSlides && box.step(dt)) moves = true;
    }
    if (_width?.step(dt) ?? false) moves = true;
    for (final run in [_size, _there, _way]) {
      if (run.step(dt)) moves = true;
    }
    if (_letGo && !_gone && !_waits) _toPlace();
    _moved.tell();
    if (moves) return;
    _ticker.stop();
    if (_letGo && !_waits) _land();
  }

  // Its place may itself still be on its way, with the glass.
  void _toPlace() {
    final to = _box(_carried!)?.place.center;
    if (to == null) return;
    final at = Offset.lerp(to, _from, _way.x)!;
    _x.put(at.dx);
    _y.put(at.dy);
  }

  void _lift(String id, Offset from, Offset at) {
    final box = _box(id);
    if (box == null) return;
    final middle = box.middle;
    _grip = from - middle;
    _x.put(middle.dx);
    _y.put(middle.dy);
    _size.put(1);
    _there.put(1);
    _way.put(0);
    if (Moves.of(context) == Moves.all) _size.go(_held, _room, null);
    setState(() {
      _carried = id;
      _live = _saved;
      _letGo = _gone = false;
    });
    _over.show();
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
    final own = _box(id)?.place,
        line = own ?? boxes.firstOrNull?.$2,
        out =
            (_item(id)?.removable ?? true) &&
            others.isNotEmpty &&
            line != null &&
            (to.dy - line.center.dy).abs() > line.height / 2 + _out;
    final List<String> next;
    if (out) {
      next = others;
    } else {
      final ahead = Directionality.of(context) == TextDirection.ltr ? 1 : -1;
      final before = boxes
          .where((it) => (to.dx - it.$2.center.dx) * ahead > 0)
          .length;
      next = [...others]..insert(before, id);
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
    _gone = keeps && !live.contains(id);
    if (_gone) {
      _there.go(0, _home, null);
      _size.go(.6, _home, null);
    } else {
      // Its place is known once the bar has been laid out with it.
      _waits = true;
      SchedulerBinding.instance.addPostFrameCallback((_) {
        _waits = false;
        if (!mounted || !_letGo) return;
        if (_box(id) != null && Moves.of(context) == Moves.all) {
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
    _over.hide();
    setState(() {
      _carried = _live = null;
      _letGo = _gone = false;
    });
  }

  Widget _wrap(List<GlassCustomizableItem> shown, int i, Widget button) {
    final id = shown[i].id;
    return Listener(
      key: ValueKey(id),
      onPointerDown: (event) {
        if (!_hand.isPointerAllowed(event)) return;
        _under = id;
        _hand.addPointer(event);
      },
      child: _Slides(key: _keyOf(id), away: id == _carried, child: button),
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
    return OverlayPortal.overlayChildLayoutBuilder(
      controller: _over,
      overlayChildBuilder: (context, _) => _inHand(context),
      child: shown.isEmpty
          ? const SizedBox.shrink()
          : GlassButtonGroup.arranged(
              items: [for (final item in shown) item.item],
              overflow: widget.overflow,
              place: widget.place,
              kind: widget.kind,
              brightness: widget.brightness,
              carries: _carried != null,
              wrap: (i, button) => _wrap(shown, i, button),
              wrapLine: (line) => _Gives(key: _glass, child: line),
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
    resolve(GestureDisposition.accepted);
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
  const _Slides({super.key, required this.away, super.child});

  final bool away;

  @override
  _RenderSlides createRenderObject(BuildContext context) => _RenderSlides(away);

  @override
  void updateRenderObject(BuildContext context, _RenderSlides render) =>
      render.away = away;
}

class _RenderSlides extends RenderProxyBox {
  _RenderSlides(this._away);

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
    if (!_run.step(dt)) return false;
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
    super.paint(context, offset.translate(_run.x, 0));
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
  const _Gives({super.key, super.child});

  @override
  _RenderGives createRenderObject(BuildContext context) =>
      _RenderGives(Directionality.of(context));

  @override
  void updateRenderObject(BuildContext context, _RenderGives render) =>
      render.way = Directionality.of(context);
}

class _RenderGives extends RenderShiftedBox {
  _RenderGives(this._way) : super(null);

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
