import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/theme.dart';
import 'relief.dart';
import 'resting.dart';
import 'stress.dart';
import 'surface.dart';
import 'merge.dart';

export 'stress.dart' show kPolariscopeHover, kPolariscopePress;

/// How the theme above [context] shows the material.
MouldOptics opticsOf(BuildContext context) {
  final theme = PolariscopeTheme.of(context);
  final e = theme.effects;
  return MouldOptics(
    lightField: theme.colors.isDay,
    orders: e.orders,
    press: e.press,
    silhouette: e.silhouette,
    devicePixelRatio: MediaQuery.maybeDevicePixelRatioOf(context) ?? 1,
    dye: theme.dye.color,
    key: theme.colors.key,
    onKey: theme.colors.onKey,
    danger: theme.colors.danger,
    onDanger: theme.colors.onDanger,
    bands: e.bands,
    bandCap: bandCapOf(theme.colors),
  );
}

/// The pointers a part has taken, so a press loads only the innermost part
/// under it (a button, not also the card it rests on).
final Map<int, Object> _taken = <int, Object>{};

/// The last mouse movement and the part it loaded: the innermost part under
/// the mouse hears it first, and the parts it rests on leave it be.
PointerEvent? _hoverEvent;
Object? _hoverOwner;

/// A part's plastic: its outline and moulding, loaded where it is touched,
/// tinted while it shows keyboard focus.
///
/// Wherever a mouse rests on plastic it loads it lightly
/// ([kPolariscopeHover]), and the load follows it; a press or a drag raises
/// the same load to a press's ([kPolariscopePress]), and a release eases it
/// back. Only the innermost part under the pointer takes it (a button, not
/// also the card it rests on). [pressed] null: a plate, which a pointer that
/// lands on it presses, its field no wider than a fingertip's. Otherwise a
/// key, pressed while
/// [pressed] is true, where the pointer went down, or at the centre (ui_core's
/// pressable decides when a touch in a scroll view becomes a press). A
/// disabled part ([enabled] false) takes no load.
class Moulding extends StatefulWidget {
  /// A part moulded as [mould].
  const Moulding({
    super.key,
    required this.mould,
    this.pressed,
    this.focused = false,
    this.typing = false,
    this.focusBox,
    this.enabled = true,
    this.relieve = true,
    this.core,
    this.followsPointer = false,
    this.inset = 0,
    this.insets,
    this.inside,
    this.hovered = false,
    this.hoverAt,
    this.kind,
    this.merge,
    this.child,
  });

  /// Whether the part's control hears a mouse resting where the plastic
  /// does not (on a checkbox's label beside it, or on a thumb or a drum
  /// lying over it): the resting load goes to [hoverAt], or the plastic's
  /// centre. A mouse over the plastic itself loads it where it is.
  final bool hovered;

  /// Where a mouse the control hears ([hovered]) loads the plastic, in its
  /// own coordinates: a range slider's hovered thumb. The centre when null.
  final Offset? hoverAt;

  /// How far inside its box the plastic keeps, while the pointer is heard
  /// over the whole box: an item in a part, its face over it ([child]) and
  /// round it.
  final double inset;

  /// How far inside its box the plastic keeps on each side, where the sides
  /// differ (a wheel's lens across the middle of its drum), while the
  /// pointer is heard over the whole box. [inset] on every side when null.
  final EdgeInsets? insets;

  /// What is printed on the plastic itself, inside [inset] (a selection's
  /// print), under [child].
  final Widget? inside;

  /// Whether the part is held by a pointer that went down elsewhere (a row
  /// lifted off a list and carried): while any pointer is down and moving,
  /// it is pressed where that pointer is.
  final bool followsPointer;

  /// The outline and moulding.
  final Mould mould;

  /// Whether the part is pressed, or null for a plate a pointer loads.
  final bool? pressed;

  /// Whether the part has the focus. The tint plate slides in only while
  /// focus is shown (it came from a key, not a touch or a click), or while
  /// a part that takes typing has it ([typing]).
  final bool focused;

  /// Whether the part takes typed text (a field): its focus shows however it
  /// came, a click or a touch too, as its caret does.
  final bool typing;

  /// The box focus holds inside a one-piece part, or null for the whole part.
  final Rect? focusBox;

  /// Whether touches load the part (a disabled part takes none).
  final bool enabled;

  /// Whether labels and icons inside are relieved.
  final bool relieve;

  /// A touch's core radius; from the part's size when null.
  final double? core;

  /// The kind of part, as the theme's [PolariscopeThemeData.merges]
  /// names it: the part's widget type.
  final Object? kind;

  /// Whether the part is cut from the piece it lies in, or is a piece of its
  /// own; null leaves it to the nearest [PolariscopeMergeScope] and the theme.
  final PolariscopeMerge? merge;

  /// The part's content.
  final Widget? child;

  /// How far the focus tint has slid over the part round [context]: 0 with
  /// none, or when it covers one item's box rather than the whole part.
  static double focusOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_FocusTint>()?.amount ?? 0;

  /// The face of [ground] under the focus tint of one item's box, for the
  /// focused item of a part focused that way (a segment, a place on a bar)
  /// to relieve its words to: [ground] itself where the tint covers the
  /// whole part or none.
  static Color focusedItemGround(BuildContext context, Color ground) =>
      polariscopeTintedFace(
        ground,
        opticsOf(context),
        context.dependOnInheritedWidgetOfExactType<_FocusTint>()?.item ?? 0,
        item: true,
      );

  @override
  State<Moulding> createState() => _MouldingState();
}

class _FocusTint extends InheritedWidget {
  const _FocusTint({
    required this.amount,
    required this.item,
    required this.part,
    required this.box,
    required super.child,
  });

  /// The tint over the whole part.
  final double amount;

  /// The tint over one item's box.
  final double item;

  /// The part's state: its box, and the prints in the focused item's box.
  final _MouldingState part;

  /// The focused item's box, while the tint covers one.
  final Rect? box;

  @override
  bool updateShouldNotify(_FocusTint oldWidget) =>
      amount != oldWidget.amount ||
      item != oldWidget.item ||
      box != oldWidget.box;
}

/// Builds a print inside a part with how far the focus tint has slid over
/// it: the whole part's tint, or its item's when the print lies in the
/// focused item's box. A print there tells the part, whose box then takes a
/// small part's share of the tint: the item's words are on the ink.
class MouldPrintTint extends StatefulWidget {
  /// A print built by [builder] with the tint over it.
  const MouldPrintTint({super.key, required this.builder});

  /// Builds the print for the tint over it, 0 to 1.
  final Widget Function(BuildContext context, double tint) builder;

  @override
  State<MouldPrintTint> createState() => _MouldPrintTintState();
}

class _MouldPrintTintState extends State<MouldPrintTint> {
  bool _inBox = false;
  _MouldingState? _part;

  @override
  Widget build(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<_FocusTint>();
    _part = scope?.part;
    if (scope == null) return widget.builder(context, 0);
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
    return widget.builder(context, scope.amount + (_inBox ? scope.item : 0));
  }

  void _check() {
    final part = _part;
    if (!mounted || part == null || !part.mounted) return;
    final scope = context.getInheritedWidgetOfExactType<_FocusTint>();
    final box = scope?.box;
    final mine = context.findRenderObject() as RenderBox?;
    final whole = part.context.findRenderObject() as RenderBox?;
    var inBox = false;
    var inked = false;
    if (mine != null &&
        whole != null &&
        mine.attached &&
        whole.attached &&
        mine.hasSize &&
        whole.hasSize) {
      final at = MatrixUtils.transformRect(
        mine.getTransformTo(whole),
        Offset.zero & mine.size,
      );
      if (box != null) {
        inBox = box.contains(at.center);
        inked = inBox;
      } else {
        // Under the whole part's tint: a print over most of the part (a
        // chosen chip, a printed row) holds its words.
        final area = whole.size.width * whole.size.height;
        inked = area > 0 && at.width * at.height >= area / 2;
      }
    }
    part._inked(this, inked);
    if (inBox != _inBox) setState(() => _inBox = inBox);
  }

  @override
  void dispose() {
    final part = _part;
    if (part != null && part.mounted) part._inked(this, false, later: true);
    super.dispose();
  }
}

class _MouldingState extends State<Moulding>
    with SingleTickerProviderStateMixin {
  late final PolariscopeStress _stress = PolariscopeStress(vsync: this)
    ..addListener(_pressed);

  /// How hard the part is pressed, for its prints' halos: 0 up to a hover's
  /// soft load, 1 at a press.
  final ValueNotifier<double> _press = ValueNotifier<double>(0);

  /// Ties the words of a part laid out over its plastic to that plastic.
  final PlasticLink _link = PlasticLink();

  void _pressed() {
    final loads = _stress.loads;
    final force = loads.isEmpty ? 0.0 : loads.first.force;
    _press.value =
        ((force - kPolariscopeHover) / (kPolariscopePress - kPolariscopeHover))
            .clamp(0.0, 1.0);
  }

  late final RawFocusShown _shown = RawFocusShown(
    (_) => _stress.setFocus(_showsFocus, box: widget.focusBox),
  );

  bool get _showsFocus => widget.typing ? widget.focused : _shown.value;
  final Object _id = Object();
  int? _pointer;
  Offset? _down;

  /// Where the pointer holding the part is on screen, while it is down (or
  /// carries the part): its load is placed from it as the part paints.
  Offset? _held;
  Object? _heldId;
  final Set<Object> _inkedPrints = <Object>{};

  /// A print inside reports whether it lies in the focused item's box;
  /// [later] when it goes away, as the tree is locked then, so the part
  /// hears after the frame.
  void _inked(Object print, bool inBox, {bool later = false}) {
    if (inBox) {
      _inkedPrints.add(print);
    } else {
      _inkedPrints.remove(print);
    }
    if (!later) {
      _stress.focusInked = _inkedPrints.isNotEmpty;
    } else if (_stress.focusInked != _inkedPrints.isNotEmpty) {
      WidgetsBinding.instance
        ..addPostFrameCallback((_) {
          if (mounted) _stress.focusInked = _inkedPrints.isNotEmpty;
        })
        ..ensureVisualUpdate();
    }
  }

  static const Object _key = #key;

  // The pointer's load: light while a mouse rests on the plastic, risen to a
  // press's where it presses, and back.
  static const Object _point = #point;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _stress.reduceMotion =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
  }

  static const Object _carried = #carried;

  @override
  void initState() {
    super.initState();
    _stress.beforePaint = _place;
    _shown.onFocusChange(widget.focused);
    if (widget.followsPointer) {
      GestureBinding.instance.pointerRouter.addGlobalRoute(_onCarried);
    }
  }

  // Places the held pointer's load where the pointer is over the part as it
  // paints: a list scrolled under the finger, a sheet or a lifted row carried
  // by it, has moved since the pointer's event.
  void _place() {
    final at = _held;
    final id = _heldId;
    if (at == null || id == null || !mounted) return;
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.attached || !box.hasSize) return;
    final local = _local(box.globalToLocal(at));
    _stress.place(id, local);
  }

  // A pointer that went down elsewhere and carries the part: the load goes
  // where it is, every move, and relaxes when it lifts.
  void _onCarried(PointerEvent e) {
    if (!mounted) return;
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.attached || !box.hasSize) return;
    if (e is PointerMoveEvent || e is PointerDownEvent) {
      final at = _local(box.globalToLocal(e.position));
      _held = e.position;
      _heldId = _carried;
      if (_stress.holds(_carried)) {
        _stress.move(_carried, at);
      } else {
        _stress
          ..press(_carried, at, force: kPolariscopePress, core: _pointCore)
          ..release(_point);
      }
    } else if (e is PointerUpEvent || e is PointerCancelEvent) {
      _held = null;
      _stress.release(_carried);
    }
  }

  @override
  void didUpdateWidget(Moulding old) {
    super.didUpdateWidget(old);
    if (widget.focused != old.focused) {
      _shown.onFocusChange(widget.focused);
    } else if (widget.focusBox != old.focusBox || widget.typing != old.typing) {
      _stress.setFocus(_showsFocus, box: widget.focusBox);
    }
    if (widget.hovered != old.hovered || widget.hoverAt != old.hoverAt) {
      _rest();
    }
    if (widget.pressed != old.pressed) {
      _syncPress();
      // Turned plate mid-press (a ruler, a dial, once a drag is under way):
      // the load goes where the pointer is, and follows it.
      if (widget.pressed == null && _pointer != null && widget.enabled) {
        _pointPress(_down ?? _centre);
      }
    }
    if (!widget.enabled && old.enabled) _stress.releaseAll();
  }

  @override
  void dispose() {
    if (widget.followsPointer) {
      GestureBinding.instance.pointerRouter.removeGlobalRoute(_onCarried);
    }
    _taken.removeWhere((_, owner) => owner == _id);
    _shown.dispose();
    _stress.dispose();
    _press.dispose();
    super.dispose();
  }

  EdgeInsets get _insets => widget.insets ?? EdgeInsets.all(widget.inset);

  Size get _size {
    final s = (context.findRenderObject() as RenderBox?)?.size ?? Size.zero;
    final i = _insets;
    return Size(
      math.max(0, s.width - i.horizontal),
      math.max(0, s.height - i.vertical),
    );
  }

  Offset get _centre => _size.center(Offset.zero);

  /// A pointer's place in the box, in the plastic's own coordinates, kept to
  /// the plastic: a drag that leaves the part sideways (off a slider's
  /// track, a wheel's drum past its lens) keeps its load on the plastic
  /// nearest the pointer.
  Offset _local(Offset inBox) {
    final s = _size;
    final p = inBox - _insets.topLeft;
    return Offset(p.dx.clamp(0.0, s.width), p.dy.clamp(0.0, s.height));
  }

  double get _core {
    final given = widget.core;
    if (given != null) return given;
    final s = _size;
    final m = math.min(s.width, s.height);
    final c = math.max(9.0, math.min(20.0, m * 0.42));
    return s.width * s.height > 60000 ? c * 1.25 : c;
  }

  // The pointer's load at a press's force: the resting load's field, risen.
  void _pointPress(Offset at) {
    _stress.press(_point, at, force: kPolariscopePress, core: _pointCore);
  }

  void _syncPress() {
    final pressed = widget.pressed;
    if (pressed == null) return;
    if (pressed && widget.enabled) {
      final down = _down;
      if (down != null) {
        _pointPress(down);
      } else {
        // A press the part gives without a pointer (the keys): the same
        // field at the centre.
        _stress.press(
          _key,
          widget.focusBox?.center ?? _centre,
          force: kPolariscopePress,
          core: _pointCore,
        );
        _stress.release(_point);
      }
    } else {
      _stress.release(_key);
      _rest();
    }
  }

  void _onDown(PointerDownEvent e) {
    if (!mounted || !widget.enabled || _taken.containsKey(e.pointer)) return;
    _taken[e.pointer] = _id;
    _pointer = e.pointer;
    _down = _local(e.localPosition);
    _held = e.position;
    _heldId = _point;
    if (widget.pressed == null) {
      _pointPress(_down!);
    } else if (widget.pressed!) {
      _syncPress();
    }
  }

  void _onMove(PointerMoveEvent e) {
    if (!mounted || e.pointer != _pointer) return;
    _held = e.position;
    // Where the box is now: a move's own local position keeps the box's
    // place at the press, and a list scrolled under the finger, or a sheet
    // carried by it, has moved since.
    final box = context.findRenderObject() as RenderBox?;
    final at = _local(
      box != null && box.attached
          ? box.globalToLocal(e.position)
          : e.localPosition,
    );
    _down = at;
    if (e.kind == PointerDeviceKind.mouse) _mouseAt = at;
    // A drag carries the pointer's load with it, every frame.
    _stress.move(_point, at);
  }

  void _onUp(PointerEvent e) {
    if (!mounted || e.pointer != _pointer) return;
    _held = null;
    _taken.remove(e.pointer);
    _pointer = null;
    _down = null;
    // Back to the resting load while the mouse stays; a touch lets go.
    if (widget.pressed == null || !widget.pressed!) _rest();
  }

  // The pointer's load's core, resting or pressing: a little narrower than
  // the part's own, and on a plate no wider than a fingertip's (14).
  double get _pointCore =>
      0.85 *
      (widget.pressed == null && widget.core == null
          ? math.min(_core, 14.0)
          : _core);

  // Whether a press holds the pointer's load: a plate under a pointer, a key
  // pressed by one.
  bool get _pressing =>
      _pointer != null && (widget.pressed ?? true) && widget.enabled;

  // Whether the mouse is over the plastic itself, and where.
  bool _over = false;
  Offset? _mouseAt;

  // The pointer's load when no press holds it: light under a mouse on the
  // plastic; where the control hears the mouse and the plastic does not, at
  // [Moulding.hoverAt] or the centre; else none.
  void _rest() {
    if (!mounted || _pressing) return;
    final at = _over
        ? _mouseAt
        : (widget.hovered ? (widget.hoverAt ?? _centre) : null);
    if (at != null && widget.enabled && !_stress.holds(_carried)) {
      _stress.press(_point, at, force: kPolariscopeHover, core: _pointCore);
    } else {
      _stress.release(_point);
    }
  }

  void _onHover(PointerHoverEvent e) {
    if (!mounted || e.kind != PointerDeviceKind.mouse) return;
    final event = e.original ?? e;
    if (identical(event, _hoverEvent) && _hoverOwner != _id) {
      // An inner part took it.
      _over = false;
      _mouseAt = null;
      _rest();
      return;
    }
    _hoverEvent = event;
    _hoverOwner = _id;
    _over = true;
    _mouseAt = _local(e.localPosition);
    _rest();
  }

  void _onExit(PointerExitEvent e) {
    if (!mounted) return;
    _over = false;
    _mouseAt = null;
    _rest();
  }

  @override
  Widget build(BuildContext context) {
    final optics = opticsOf(context);
    // Labels keep a halo of the plastic behind them: under the focus tint
    // of the whole part, the tinted face. A tint over one item's box
    // leaves the other items' halos alone; the focused item relieves its
    // own words to its box (focusedItemGround). A selection print inside
    // pulls back by the whole part's tint.
    Widget? scoped(Widget? content, {required bool relieve}) {
      if (content == null) return null;
      return ListenableBuilder(
        listenable: _stress,
        builder: (context, _) {
          final focus = widget.mould.annealed ? 0.0 : _stress.focus;
          final whole = widget.focusBox == null ? focus : 0.0;
          return _FocusTint(
            amount: whole,
            item: focus - whole,
            part: this,
            box: _stress.focusBox,
            child: relieve
                ? Relief(
                    ground: polariscopeTintedFace(
                      widget.mould.ground,
                      optics,
                      whole,
                    ),
                    child: content,
                  )
                : content,
          );
        },
      );
    }

    final child = scoped(widget.child, relieve: widget.relieve);
    final apart =
        widget.inset > 0 || widget.insets != null || widget.inside != null;
    final inside = apart ? scoped(widget.inside, relieve: false) : child;
    Widget body = PolariscopeSurface(
      mould: widget.mould,
      optics: optics,
      stress: _stress,
      link: apart ? _link : null,
      kind: widget.kind,
      merge: widget.merge,
      child: inside,
    );
    if (apart) {
      body = Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            child: Padding(padding: _insets, child: body),
          ),
          if (child != null) PlasticScope(link: _link, child: child),
        ],
      );
    }
    return Listener(
      onPointerDown: _onDown,
      onPointerMove: _onMove,
      onPointerUp: _onUp,
      onPointerCancel: _onUp,
      behavior: HitTestBehavior.translucent,
      child: MouseRegion(
        onHover: _onHover,
        onExit: _onExit,
        // A part is solid: a press on it is never a press on what lies
        // behind (an overlay's barrier, a page). An opaque: false region
        // reports its subtree as missed, so a tap inside a popover read as
        // outside it.
        child: ReliefPress(level: _press, child: body),
      ),
    );
  }
}
