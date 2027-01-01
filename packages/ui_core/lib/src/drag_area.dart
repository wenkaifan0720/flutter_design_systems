/// Dragging from any widget of a page to any other ([RawDragArea]).
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'haptics.dart';
import 'internal/control_inside.dart';
import 'internal/drag_page.dart';
import 'internal/dragged_tab.dart';
import 'internal/dragging.dart';
import 'internal/key_owner.dart';
import 'list_selection.dart';
import 'localizations.dart';
import 'motion.dart';
import 'pressable.dart';
import 'web_semantics_actions.dart';

/// An edge of a thing, which moves while the other one stays: the thing becomes
/// longer or shorter.
///
/// {@category Controls}
enum RawDragEdge {
  /// The edge where it starts, such as the top of an event on a schedule.
  start,

  /// The edge where it ends.
  end,
}

/// What is dragged, as a [RawDragTarget] and [RawDragPlaces] hear of it.
///
/// {@category Controls}
@immutable
class RawDrag<T extends Object> {
  /// A drag of [items], of which [taken] is under the pointer.
  const RawDrag({
    required this.taken,
    required this.items,
    this.edge,
    this.grab = Offset.zero,
  });

  /// The thing that was taken.
  final T taken;

  /// The things that are dragged: [taken], or all in [RawDragArea.selected] if
  /// it is one of them, in their order there.
  final List<T> items;

  /// The edge that is dragged; null if the thing itself is.
  final RawDragEdge? edge;

  /// From the top start corner of [taken] to where the pointer holds it, or from
  /// its bottom end corner if its end is dragged. Zero with the keyboard.
  ///
  /// Taken from the pointer's place it gives that corner: an event that is held
  /// in its middle starts where its top is, and not where the pointer is.
  final Offset grab;
}

/// A page or a part of one in which things are dragged from one place to
/// another: from each [RawDraggable] in it to each [RawDragTarget] and to the
/// places of each [RawDragPlaces].
///
/// A mouse takes a thing as it moves, and a finger after it has held it. With the
/// keyboard, Space takes it, the arrow keys go to the targets, Space or Enter
/// puts it there, and Escape puts it back. What scrolls in the page does so as a
/// thing comes near its edge.
///
/// ```dart
/// RawDragArea(
///   child: Column(
///     children: [
///       RawDragTarget<String>(
///         label: 'Bills',
///         onAccept: (drag) {},
///         builder: (context, drag) => Text(drag == null ? 'Bills' : 'Here'),
///       ),
///       RawDraggable<String>(
///         data: 'March.pdf',
///         label: 'March',
///         builder: (context, states) => const Text('March'),
///       ),
///     ],
///   ),
/// )
/// ```
///
/// {@category Controls}
class RawDragArea extends StatefulWidget {
  /// An area with the things and the targets in [child].
  const RawDragArea({
    super.key,
    this.selected = const [],
    this.useRootOverlay = false,
    this.motion = dragGoesBack,
    required this.child,
  });

  /// The [RawDraggable.data] of the things that are selected. If one of them is
  /// dragged all of them go along. Another one goes alone, and they stay
  /// selected.
  final Iterable<Object> selected;

  /// Whether what is dragged is shown in the root overlay and not in the nearest
  /// one.
  final bool useRootOverlay;

  /// How a thing that isn't accepted goes back.
  final RawMotion motion;

  /// The widget with the things and the targets.
  final Widget child;

  /// The area round [context], to start a drag of your own.
  static RawDragAreaState of(BuildContext context) {
    final area = maybeOf(context);
    assert(area != null, 'There is no RawDragArea round this widget.');
    return area!;
  }

  /// The area round [context]; null without one.
  static RawDragAreaState? maybeOf(BuildContext context) =>
      context.findAncestorStateOfType<RawDragAreaState>();

  @override
  State<RawDragArea> createState() => RawDragAreaState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        IterableProperty<Object>('selected', selected, defaultValue: const []),
      )
      ..add(
        FlagProperty(
          'useRootOverlay',
          value: useRootOverlay,
          ifTrue: 'useRootOverlay: true',
          defaultValue: false,
        ),
      )
      ..add(DiagnosticsProperty<RawMotion>('motion', motion));
  }
}

/// The state of a [RawDragArea], which starts a drag that comes from somewhere
/// else, such as from another app.
///
/// {@category Controls}
class RawDragAreaState extends State<RawDragArea>
    with TickerProviderStateMixin {
  late final DragPage _page = DragPage(this, vsync: this);

  /// Starts a drag of [items] at [position] on the screen. Tell the [Drag] how the
  /// pointer moves and ends; the targets hear of it as of any other.
  ///
  /// With [edge] only that edge of the first one moves. So a new event is drawn
  /// on a schedule: it starts where the pointer went down, and its end goes along.
  ///
  /// Nothing is drawn under the pointer. What was dragged before goes back.
  Drag startDrag(List<Object> items, Offset position, {RawDragEdge? edge}) {
    if (_page.dragging.held != null) _page.dragging.letGo();
    return _page.takeAt(
      _FromElsewhere(List.unmodifiable(items), _page, edge),
      corner: position,
      pointer: position,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _page.dragging.letGoIfHidden();
  }

  @override
  void dispose() {
    _page.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _page.selected = widget.selected;
    return DragPageLayer(
      page: _page,
      useRootOverlay: widget.useRootOverlay,
      child: widget.child,
    );
  }
}

// A thing of which an edge may be dragged. That stays in the places in which it
// began, also beside them.
abstract class _Edged extends DraggedThing implements NearSpot {
  _Edged(this.edge, {required super.byKeys});

  final RawDragEdge? edge;
  _RawDragPlacesState? places;

  // What moves as the keyboard makes it longer or shorter.
  RawDragEdge? get stretches => edge;

  @override
  DragSpot? spotNear(Offset at) => switch (places) {
    final places? when edge != null && places.mounted && places.takes(this) =>
      places,
    _ => null,
  };
}

// What an app drags by itself.
class _FromElsewhere extends _Edged {
  _FromElsewhere(this.items, this.page, super.edge) : super(byKeys: false);

  @override
  final List<Object> items;
  final DragPage page;

  @override
  RawMotion get motion => RawMotion.none;

  @override
  RenderBox? get home => null;

  @override
  Widget build(BuildContext context, Animation<double> lift) =>
      const SizedBox.shrink();

  @override
  void changed() {}

  @override
  void putBack() => page.end(this);

  @override
  bool settle({required bool putBack}) => false;

  @override
  void reveal() {}

  @override
  void released() => page.end(this);
}

// What was taken from a RawDraggable.
class _Taken extends _Edged {
  _Taken(
    this.page,
    this.from,
    this.items,
    super.edge, {
    required this.label,
    required this.edges,
    required this.themes,
    required this.feedback,
    required this.face,
    required super.byKeys,
    this.edgeCursor,
    this.reach = 0,
  });

  final DragPage page;
  final Object from;
  final String label;
  final Set<RawDragEdge> edges;

  // What the app builds for it, if anything, and the thing itself.
  final CapturedThemes themes;
  final Widget? Function(BuildContext context) feedback;
  final WidgetBuilder face;
  final MouseCursor? edgeCursor;

  // How far beside the places it comes from it still has one there.
  final double reach;

  @override
  DragSpot? spotNear(Offset at) {
    if (edge != null || reach == 0) return super.spotNear(at);
    final places = this.places;
    return places != null &&
            places.mounted &&
            places.takes(this) &&
            (rectInView(places._box)?.inflate(reach).contains(at) ?? false)
        ? places
        : null;
  }

  @override
  final List<Object> items;

  @override
  Object get taken => from;

  @override
  MouseCursor get cursor => edgeCursor ?? super.cursor;

  @override
  RawDragEdge? get stretches =>
      edge ??
      (edges.contains(RawDragEdge.end) ? RawDragEdge.end : edges.firstOrNull);

  // Where it was as the keyboard put it down.
  Offset? _stood;

  @override
  RawMotion get motion => switch (page.state) {
    RawDragAreaState(:final widget) => widget.motion,
    _ => RawMotion.none,
  };

  // From places it is over its widget while it is in them, else over the thing.
  @override
  bool get isInside => switch (places) {
    final places? => page.isOver(places),
    null => rectInView(home)?.contains(pointer) ?? false,
  };

  @override
  RenderBox? get home => page.sourceOf(from)?.box;

  @override
  Widget build(BuildContext context, Animation<double> lift) => edge != null
      ? const SizedBox.shrink()
      : themes.wrap(
          Builder(
            builder: (context) =>
                carried(feedback(context), () => face(context)),
          ),
        );

  @override
  void changed() => page.changed(items);

  @override
  void putBack() => page.end(this);

  @override
  void released() => page.end(this);

  @override
  bool settle({required bool putBack}) {
    final words = RawWidgetsLocalizations.of(page.state.context);
    page.dragging.say(switch (page.placedAt) {
      final place? when !putBack => [
        words.boardPutDownLabel,
        place,
      ].join(words.listSeparator),
      _ => words.boardPutBackLabel,
    });
    if (!putBack && byKeys) _focusNearest();
    // An edge is where the thing is now.
    return putBack && edge == null && home != null;
  }

  // The thing went with the focus: on to it in its new place, or to the one that
  // stands there now.
  void _focusNearest() {
    if (page.sourceOf(from) case final there?) {
      final now = FocusManager.instance.primaryFocus;
      if (now == null || now is FocusScopeNode) there.focusNode.requestFocus();
      return;
    }
    final stood = _stood;
    if (stood == null) return;
    DragSource? nearest;
    var least = double.infinity;
    for (final source in page.sources) {
      final box = source.box;
      if (box == null) continue;
      final away = (box.localToGlobal(Offset.zero) - stood).distance;
      if (away < least) {
        least = away;
        nearest = source;
      }
    }
    nearest?.focusNode.requestFocus();
  }

  @override
  void reveal() {}
}

/// A thing that can be dragged to a [RawDragTarget] of the [RawDragArea] round
/// it.
///
/// It is a button too: Tab reaches it, and [onPressed] is called for a click, a
/// tap or Enter. With the keyboard, Space takes it. In a list whose rows Space
/// selects ([RawListSelectionItem]) Alt+Enter does, on a Mac Option+Return, and
/// that works everywhere.
///
/// A [RawDragHandle] in it is a grip, which a finger drags without holding first.
/// A [RawTooltip] in it opens for a mouse and the keyboard, not for a finger.
///
/// ```dart
/// RawDraggable<String>(
///   data: 'March.pdf',
///   label: 'March',
///   builder: (context, states) => Opacity(
///     opacity: states.contains(WidgetState.dragged) ? 0.4 : 1,
///     child: const Text('March'),
///   ),
/// )
/// ```
///
/// {@category Controls}
class RawDraggable<T extends Object> extends StatefulWidget {
  /// A thing that stands for [data].
  const RawDraggable({
    super.key,
    required this.data,
    required this.label,
    required this.builder,
    this.feedbackBuilder,
    this.edges = const {},
    this.onPressed,
    this.focusNode,
  });

  /// What the targets get, different for each thing in the area.
  final T data;

  /// The name of the thing, which a screen reader says as it is moved.
  final String label;

  /// Builds the thing for its states: [WidgetState.dragged] in its place while it
  /// is dragged, and not only an edge of it, and those of a [RawButton].
  final Widget Function(BuildContext context, Set<WidgetState> states) builder;

  /// Builds what goes along, at most as large as the thing, such as a smaller card
  /// with the number of [RawDrag.items]. Without it, or where it returns null, the
  /// thing itself goes along.
  ///
  /// Away from its place it stands beside a mouse and above a finger, so that a
  /// folder there can be read. The thing itself is no wider than 240 then. Over the
  /// [RawDragPlaces] it comes from it stays in the hand.
  final Widget? Function(BuildContext context, RawDrag<T> drag)?
  feedbackBuilder;

  /// The edges that can be moved by themselves in a [RawDragPlaces]. A pointer
  /// drags one by a [RawDragHandle].
  ///
  /// With the keyboard, Shift with an arrow key moves the end of a thing that is
  /// picked up, or the start if it has only that. A screen reader has an action
  /// for each edge.
  final Set<RawDragEdge> edges;

  /// Called when the thing is pressed; null does nothing.
  final VoidCallback? onPressed;

  /// The focus node of the thing. You create it and dispose it; null creates one.
  final FocusNode? focusNode;

  @override
  State<RawDraggable<T>> createState() => _RawDraggableState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<T>('data', data))
      ..add(StringProperty('label', label))
      ..add(ObjectFlagProperty.has('builder', builder))
      ..add(ObjectFlagProperty.has('feedbackBuilder', feedbackBuilder))
      ..add(
        IterableProperty<RawDragEdge>('edges', edges, defaultValue: const {}),
      )
      ..add(ObjectFlagProperty.has('onPressed', onPressed))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      );
  }
}

class _RawDraggableState<T extends Object> extends State<RawDraggable<T>>
    with AutomaticKeepAliveClientMixin
    implements DragSource {
  DragPage? _page;
  FocusNode? _own;
  FocusNode? _heard;

  @override
  Object get item => widget.data;

  @override
  FocusNode get focusNode =>
      widget.focusNode ?? (_own ??= FocusNode(debugLabel: 'RawDraggable'));

  // One that is only kept alive has no place in its list.
  @override
  RenderBox? get box {
    if (!mounted) return null;
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return null;
    for (RenderObject? at = box; at != null; at = at.parent) {
      if (at.parentData case KeepAliveParentDataMixin(keptAlive: true)) {
        return null;
      }
      if (at is RenderAbstractViewport) break;
    }
    return box;
  }

  // In a list that scrolls on, the thing stays: it is brought back here.
  @override
  bool get wantKeepAlive => _isHeld;

  bool get _isHeld => _page?.holds(widget.data) ?? false;

  bool get _isEdgeHeld => switch (_page?.dragging.held) {
    _Edged(edge: _?) => true,
    _ => false,
  };

  // What it is in a row of tabs; null elsewhere.
  DraggedTab? _tab;

  // Whether something in it has the focus for itself, such as the button of a
  // menu. Then a screen reader has to reach both, so it isn't read as one.
  bool _hasControl = false;

  void _lookInside() {
    if (!mounted) return;
    final has =
        _tab == null &&
        focusNode.descendants.any((node) => node.canRequestFocus);
    if (has != _hasControl) setState(() => _hasControl = has);
  }

  // The thing if the keyboard holds it, and took it here.
  _Taken? get _byKeys => switch (_page?.dragging.held) {
    final _Taken held
        when held.byKeys && !held.landing && held.from == widget.data =>
      held,
    _ => null,
  };

  @override
  void initState() {
    super.initState();
    _hear();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _tab = DraggedTab.maybeOf(context);
    final page = DragPageScope.maybeOf(context);
    assert(page != null, 'A RawDraggable belongs in a RawDragArea.');
    if (identical(page, _page)) return;
    _page?.sources.remove(this);
    _page = page?..sources.add(this);
  }

  @override
  void didUpdateWidget(RawDraggable<T> old) {
    super.didUpdateWidget(old);
    if (old.focusNode != widget.focusNode) _hear();
  }

  @override
  void dispose() {
    _heard?.removeListener(_focusChanged);
    final page = _page, held = _byKeys;
    page?.sources.remove(this);
    if (held != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!page!.state.mounted || !identical(page.dragging.held, held)) {
          return;
        }
        // Drawn by another widget now, such as on the next page, it goes on
        // there. Else nothing hears the keys any more.
        if (page.sourceOf(held.from) case final there?) {
          there.focusNode.requestFocus();
        } else {
          page.dragging.put(held, commit: false);
        }
      });
    }
    _own?.dispose();
    super.dispose();
  }

  void _hear() {
    _heard?.removeListener(_focusChanged);
    _heard = focusNode..addListener(_focusChanged);
  }

  // The focus left it while the keyboard held it: it is put down.
  void _focusChanged() {
    if (_byKeys == null || focusNode.hasFocus) return;
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        if (!mounted || focusNode.hasFocus) return;
        if (_byKeys case final held?) _put(held);
      })
      ..ensureVisualUpdate();
  }

  @override
  void changed() {
    if (!mounted) return;
    setState(() {});
    updateKeepAlive();
  }

  _Taken _take({required bool byKeys, RawDragEdge? edge, MouseCursor? cursor}) {
    final page = _page!;
    final items = edge == null
        ? page.takenWith<Object>(widget.data)
        : List<Object>.unmodifiable([widget.data]);
    final drag = RawDrag(taken: widget.data, items: _typed<T>(items));
    final feedback = widget.feedbackBuilder, face = widget.builder;
    return _Taken(
      page,
      widget.data,
      items,
      edge,
      label: widget.label,
      edges: widget.edges,
      byKeys: byKeys,
      edgeCursor: cursor,
      reach: _tab == null ? 0 : DraggedTab.reach,
      themes: InheritedTheme.capture(from: context, to: page.state.context),
      feedback: (context) => feedback?.call(context, drag),
      face: (context) => face(context, const {}),
    )..places = context.findAncestorStateOfType<_RawDragPlacesState>();
  }

  // The pointer that a handle has.
  int? _handled;

  void _pointerOn(RawDragHandle handle, PointerDownEvent event) {
    assert(
      handle.edge == null || widget.edges.contains(handle.edge),
      'RawDraggable.edges has no ${handle.edge}, which its handle drags.',
    );
    _handled = event.pointer;
    _press(
      event,
      rest: Duration.zero,
      edge: handle.edge,
      cursor: handle.edge == null ? null : handle._cursor,
    );
  }

  void _pointerDown(PointerDownEvent event) {
    if (event.pointer == _handled) return;
    if (_tab case final tab? when !tab.canMove || !tab.startsDrag(event)) {
      return;
    }
    _press(event, rest: kLongPressTimeout);
  }

  void _press(
    PointerDownEvent event, {
    required Duration rest,
    RawDragEdge? edge,
    MouseCursor? cursor,
  }) {
    final page = _page;
    if (page == null || event.buttons != kPrimaryButton || _isBusy) return;
    page.dragging.pointerDown(
      event,
      context: context,
      key: this,
      rest: rest,
      take: (position) {
        final box = this.box;
        if (box == null || _isBusy) return null;
        page.dragging.land();
        return page.takeAt(
          _take(byKeys: false, edge: edge, cursor: cursor)..size = box.size,
          corner: box.localToGlobal(Offset.zero),
          pointer: position,
        );
      },
    );
  }

  // Something else is in hand. What only glides home doesn't count.
  bool get _isBusy => !(_page?.dragging.held?.landing ?? true);

  void _pickUp({RawDragEdge? edge, String? said}) {
    final page = _page;
    if (page == null || _isBusy || !(_tab?.canMove ?? true)) return;
    page.dragging.land();
    focusNode.requestFocus();
    final thing = _take(byKeys: true, edge: edge), places = thing.places;
    page.take(
      thing,
      label: widget.label,
      at: places != null && places.takes(thing) && places._begin(thing)
          ? places
          : null,
      said: said,
    );
  }

  void _put(_Taken held) {
    held._stood = box?.localToGlobal(Offset.zero);
    _page!.dragging.put(held, commit: true);
  }

  // Space selects the rows of such a list, and a tab.
  bool get _spaceSelects =>
      _tab != null || RawListSelectionItem.maybeOf(context) != null;

  KeyEventResult _key(KeyEvent event) {
    final page = _page;
    // Not a key for something in it.
    if (page == null || !focusNode.hasPrimaryFocus) {
      return KeyEventResult.ignored;
    }
    if (_byKeys case final held?) {
      held._stood = box?.localToGlobal(Offset.zero);
      return page.key(held, event);
    }
    if (event is! KeyDownEvent || _isBusy) return KeyEventResult.ignored;
    final takes =
        takesWithAltEnter(event) ||
        event.logicalKey == LogicalKeyboardKey.space &&
            !_spaceSelects &&
            !isShortcutHeld &&
            !HardwareKeyboard.instance.isShiftPressed;
    if (!takes) return KeyEventResult.ignored;
    _pickUp();
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final words = RawWidgetsLocalizations.of(context);
    final held = _byKeys, press = widget.onPressed, tab = _tab;
    WidgetsBinding.instance.addPostFrameCallback((_) => _lookInside());
    final actions = {
      if (held == null && (tab?.canMove ?? true))
        CustomSemanticsAction(label: words.boardPickUpLabel): _pickUp,
      if (held == null)
        for (final edge in RawDragEdge.values)
          if (widget.edges.contains(edge))
            if (switch (edge) {
                  RawDragEdge.start => words.dragStartLabel,
                  RawDragEdge.end => words.dragEndLabel,
                }
                case final name)
              CustomSemanticsAction(label: name): () =>
                  _pickUp(edge: edge, said: name),
      if (held == null) ...?tab?.actions,
    };
    return RawWebSemanticsActions(
      actions: actions,
      child: Listener(
        onPointerDown: _pointerDown,
        child: ControlInside(
          isThere: tab == null ? _hasControl : null,
          child: RawButton(
            focusNode: focusNode,
            enabled: tab?.enabled ?? true,
            selected: tab?.selected ?? false,
            onPressed: held != null ? () => _put(held) : press,
            role: tab != null
                ? RawButtonRole.tab
                : press == null && held == null
                ? RawButtonRole.none
                : RawButtonRole.button,
            mouseCursor:
                tab?.mouseCursor ??
                (press == null && tab == null ? SystemMouseCursors.grab : null),
            semanticHint: tab?.canMove ?? true
                ? words.boardItemHint(
                    _spaceSelects
                        ? altEnterLabel(context)
                        : words.keyboardKeySpace,
                  )
                : null,
            onKeyEvent: (_, event) => _key(event),
            // In the button, so that the actions are its own.
            builder: (context, states, _) => HeldSemantics(
              page: held == null ? null : _page,
              actions: actions,
              child: ControlInside(
                isThere: null,
                child: widget.builder(context, {
                  ...tab == null
                      ? states.difference(const {WidgetState.disabled})
                      : states,
                  if (_isHeld && !_isEdgeHeld) WidgetState.dragged,
                }),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A grip in a [RawDraggable], which a finger drags without holding first.
///
/// With [edge] only that edge of the thing moves, in the [RawDragPlaces] round
/// it. The rest of the thing is dragged as without a grip.
///
/// ```dart
/// RawDraggable<String>(
///   data: 'Lunch',
///   label: 'Lunch',
///   edges: const {RawDragEdge.end},
///   builder: (context, states) => const Column(
///     mainAxisAlignment: MainAxisAlignment.spaceBetween,
///     children: [
///       Text('Lunch'),
///       RawDragHandle(
///         edge: RawDragEdge.end,
///         child: SizedBox(height: 12, width: 40),
///       ),
///     ],
///   ),
/// )
/// ```
///
/// {@category Controls}
class RawDragHandle extends StatelessWidget {
  /// A grip that [child] draws.
  const RawDragHandle({
    super.key,
    this.edge,
    this.mouseCursor,
    required this.child,
  });

  /// The edge that it moves, one of [RawDraggable.edges]; null moves the thing
  /// itself.
  final RawDragEdge? edge;

  /// The cursor on it, and for an [edge] also while that is dragged. Null shows
  /// the one of a thing that can be held, or for an [edge] an arrow up and down.
  final MouseCursor? mouseCursor;

  /// The grip. All of it can be dragged, also where nothing is drawn.
  final Widget child;

  MouseCursor get _cursor =>
      mouseCursor ??
      (edge == null
          ? SystemMouseCursors.grab
          : SystemMouseCursors.resizeUpDown);

  @override
  Widget build(BuildContext context) => MouseRegion(
    cursor: _cursor,
    child: Listener(
      behavior: HitTestBehavior.opaque,
      // There is no thing round the grip of a copy under the pointer.
      onPointerDown: (event) => context
          .findAncestorStateOfType<_RawDraggableState>()
          ?._pointerOn(this, event),
      child: child,
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<RawDragEdge>('edge', edge, defaultValue: null))
      ..add(
        DiagnosticsProperty<MouseCursor>(
          'mouseCursor',
          mouseCursor,
          defaultValue: null,
        ),
      );
  }
}

List<T> _typed<T extends Object>(List<Object> items) =>
    List.unmodifiable(items.whereType<T>());

// What the widget at [context] hears of [thing]; null if it isn't of its type.
RawDrag<T>? _dragOf<T extends Object>(
  DraggedThing thing,
  BuildContext context,
) {
  final taken = thing.taken, items = thing.items;
  if (taken is! T || items.any((item) => item is! T)) return null;
  final edge = thing is _Edged ? thing.edge : null;
  final isEnd = edge == RawDragEdge.end;
  final isLeft = isEnd == (Directionality.of(context) == TextDirection.rtl);
  final size = thing.size;
  final grab =
      thing.grab - Offset(isLeft ? 0 : size.width, isEnd ? size.height : 0);
  return RawDrag(
    taken: taken,
    items: _typed(items),
    edge: edge,
    grab: switch (context.findRenderObject()) {
      final RenderBox box when grab != Offset.zero && box.hasSize =>
        box.globalToLocal(thing.pointer) -
            box.globalToLocal(thing.pointer - grab),
      _ => grab,
    },
  );
}

/// A place where a [RawDraggable] can be put, such as a folder or a bin.
///
/// It accepts the things whose data are of its type [T], if [onWillAccept] lets
/// it. Of one target in another the inner one comes first.
///
/// ```dart
/// RawDragTarget<String>(
///   label: 'Invoices',
///   onAccept: (drag) {},
///   builder: (context, drag) => ColoredBox(
///     color: Color(drag == null ? 0xFFEEEEEE : 0xFFBBDDFF),
///     child: const Text('Invoices'),
///   ),
/// )
/// ```
///
/// {@category Controls}
class RawDragTarget<T extends Object> extends StatefulWidget {
  /// A target with the name [label].
  const RawDragTarget({
    super.key,
    required this.label,
    this.onWillAccept,
    required this.onAccept,
    this.onOpen,
    required this.builder,
  });

  /// The name of the target, which a screen reader says as something comes there.
  final String label;

  /// Returns whether it accepts a drag; null accepts each one with data of the
  /// type [T].
  final bool Function(RawDrag<T> drag)? onWillAccept;

  /// Called once with everything that was put here.
  final ValueChanged<RawDrag<T>> onAccept;

  /// Opens a closed folder: called when something has rested on the target for
  /// half a second, and with the keyboard for the arrow key into it. Null when
  /// there is nothing to open.
  ///
  /// A node of a `RawTree` that was opened by resting on it closes again if the
  /// thing isn't put there.
  final VoidCallback? onOpen;

  /// Builds the target. Its `drag` is what would be put here if it were let go of
  /// now; null while there is nothing.
  final Widget Function(BuildContext context, RawDrag<T>? drag) builder;

  @override
  State<RawDragTarget<T>> createState() => _RawDragTargetState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('label', label))
      ..add(ObjectFlagProperty.has('onWillAccept', onWillAccept))
      ..add(ObjectFlagProperty.has('onAccept', onAccept))
      ..add(ObjectFlagProperty.has('onOpen', onOpen))
      ..add(ObjectFlagProperty.has('builder', builder));
  }
}

class _RawDragTargetState<T extends Object> extends State<RawDragTarget<T>>
    implements DragSpot {
  DragPage? _page;
  RawDrag<T>? _drag;
  Timer? _rest;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final page = DragPageScope.maybeOf(context);
    assert(page != null, 'A RawDragTarget belongs in a RawDragArea.');
    if (identical(page, _page)) return;
    _page?.removeSpot(this);
    _page = page?..spots.add(this);
  }

  @override
  void dispose() {
    _rest?.cancel();
    _page?.removeSpot(this);
    super.dispose();
  }

  @override
  String get placeLabel => widget.label;

  @override
  Rect? get placeRect => rectInView(_box);

  RenderBox? get _box =>
      mounted ? context.findRenderObject() as RenderBox? : null;

  @override
  void reveal() => bringIntoView(_box);

  @override
  bool? get hasScrolled => null;

  @override
  bool takes(DraggedThing thing) {
    // An edge stays in its places.
    final drag = thing is _Edged && thing.edge != null
        ? null
        : _dragOf<T>(thing, context);
    return drag != null && (widget.onWillAccept?.call(drag) ?? true);
  }

  @override
  void aim(DraggedThing thing, double seconds) {
    if (_drag != null) return;
    setState(() => _drag = _dragOf(thing, context));
    _rest = Timer(dragOpensAfter, () {
      if (!mounted || _drag == null) return;
      widget.onOpen?.call();
      // Something else may lie under the pointer now.
      _page?.dragging.follow();
    });
  }

  @override
  void enter(DraggedThing thing, DragStep step) =>
      setState(() => _drag = _dragOf(thing, context));

  @override
  bool step(DraggedThing thing, DragStep step) {
    final open = widget.onOpen;
    final into = Directionality.of(context) == TextDirection.ltr
        ? DragStep.right
        : DragStep.left;
    if (open == null || step != into) return false;
    open();
    return true;
  }

  @override
  String? labelAfter(
    DraggedThing thing,
    DragStep step, {
    required bool enters,
  }) => enters ? widget.label : null;

  @override
  void leave(DraggedThing thing) {
    _rest?.cancel();
    if (mounted && _drag != null) setState(() => _drag = null);
  }

  @override
  bool put(DraggedThing thing) {
    final drag = _dragOf<T>(thing, context);
    if (drag == null) return false;
    widget.onAccept(drag);
    return true;
  }

  @override
  Widget build(BuildContext context) => MetaData(
    metaData: this,
    behavior: HitTestBehavior.translucent,
    child: widget.builder(context, _drag),
  );
}

/// Many places in one widget where a [RawDraggable] can be put, such as the times
/// of a schedule or the gaps between rows.
///
/// A place is a value of your type [P], with an `==` of its own: you say which one
/// is at a point, which one comes next, and where it is. All that is drawn is
/// yours, in [builder]. The widget finds the place, goes on with the arrow keys
/// and a screen reader, and scrolls.
///
/// ```dart
/// RawDragPlaces<String, int>(
///   label: 'Shelf',
///   placeAt: (drag, at) => (at.dx - drag.grab.dx + 30) ~/ 60,
///   nextPlace: (drag, from, way) => switch (way) {
///     AxisDirection.right when from != 4 => (from ?? -1) + 1,
///     AxisDirection.left when from != null && from > 0 => from - 1,
///     _ => null,
///   },
///   rectOf: (place) => Rect.fromLTWH(place * 60, 0, 60, 80),
///   placeLabel: (place) => '${place + 1} of 5',
///   onAccept: (drag, place) {},
///   builder: (context, drag, place) => Text('${place ?? 'Empty'}'),
/// )
/// ```
///
/// {@category Controls}
class RawDragPlaces<T extends Object, P extends Object> extends StatefulWidget {
  /// Places with the name [label] together.
  const RawDragPlaces({
    super.key,
    required this.label,
    required this.placeAt,
    required this.nextPlace,
    required this.rectOf,
    required this.placeLabel,
    this.onWillAccept,
    required this.onAccept,
    this.onReveal,
    this.onTurnPage,
    required this.builder,
  });

  /// The name of all of it, which a screen reader says as something comes there.
  final String label;

  /// Returns the place for a drag whose pointer is at `at` in this widget; null
  /// if there is none.
  ///
  /// The corner of the thing is at `at - drag.grab`. Asked again after each move,
  /// and when this widget is rebuilt or scrolls under a pointer that rests.
  final P? Function(RawDrag<T> drag, Offset at) placeAt;

  /// Returns the place an arrow key leads to from `from`; null if there is none
  /// that way, and the thing goes on to another target.
  ///
  /// `from` is null for a thing that comes from outside, and for one of this
  /// widget that hasn't moved yet: go from where it is then. With [RawDrag.edge]
  /// only that edge moves.
  final P? Function(RawDrag<T> drag, P? from, AxisDirection way) nextPlace;

  /// Returns where a place is in this widget, to scroll there; null if it isn't
  /// on the page that is shown.
  final Rect? Function(P place) rectOf;

  /// Returns the name of a place, such as "Tuesday, 10:15 to 11:30".
  final String Function(P place) placeLabel;

  /// Returns whether a drag can come here at all; null accepts each one with data
  /// of the type [T]. One that can't goes on to other targets.
  final bool Function(RawDrag<T> drag)? onWillAccept;

  /// Called once when something is put in a place. Move it there: [RawDrag.items]
  /// has all of it, and the place is for [RawDrag.taken].
  final void Function(RawDrag<T> drag, P place) onAccept;

  /// Brings a place into view that the keyboard has gone to; null scrolls to its
  /// [rectOf]. Set it if what scrolls is inside this widget, such as the hours
  /// under a row of whole days.
  final ValueChanged<P>? onReveal;

  /// Turns to the page before or after, such as the next week; null without
  /// pages.
  ///
  /// Called when something rests at an edge and nothing scrolls on there: after
  /// half a second, and then each second. With the keyboard it is called when
  /// [rectOf] doesn't know the next place. Keep drawing [RawDrag.taken] then, at
  /// least where the place is, so that the keyboard goes on with it.
  final ValueChanged<AxisDirection>? onTurnPage;

  /// Builds the places and the things in them.
  ///
  /// `drag` is null while nothing is there. `place` is where it would be put if it
  /// were let go of now; null if it can't be put there, or hasn't moved yet.
  final Widget Function(BuildContext context, RawDrag<T>? drag, P? place)
  builder;

  @override
  State<RawDragPlaces<T, P>> createState() => _RawDragPlacesState<T, P>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('label', label))
      ..add(ObjectFlagProperty.has('placeAt', placeAt))
      ..add(ObjectFlagProperty.has('nextPlace', nextPlace))
      ..add(ObjectFlagProperty.has('rectOf', rectOf))
      ..add(ObjectFlagProperty.has('placeLabel', placeLabel))
      ..add(ObjectFlagProperty.has('onWillAccept', onWillAccept))
      ..add(ObjectFlagProperty.has('onAccept', onAccept))
      ..add(ObjectFlagProperty.has('onReveal', onReveal))
      ..add(ObjectFlagProperty.has('onTurnPage', onTurnPage))
      ..add(ObjectFlagProperty.has('builder', builder));
  }
}

// How near an edge something rests to turn the page, and how often it turns. The
// last column of a week on a phone is hardly wider than twice that.
const double _turnReach = 24;
const Duration _turnsAgain = Duration(seconds: 1);

class _RawDragPlacesState<T extends Object, P extends Object>
    extends State<RawDragPlaces<T, P>>
    implements StretchSpot {
  DragPage? _page;
  DraggedThing? _thing;
  RawDrag<T>? _drag;
  P? _place;

  // It has just come from outside, by the keyboard.
  bool _hasEntered = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final page = DragPageScope.maybeOf(context);
    assert(page != null, 'RawDragPlaces belongs in a RawDragArea.');
    if (identical(page, _page)) return;
    _page?.removeSpot(this);
    _page = page?..spots.add(this);
  }

  @override
  void didUpdateWidget(RawDragPlaces<T, P> oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Another place may lie under a pointer that rests.
    final dragging = _page?.dragging;
    if (_thing != null && dragging != null && dragging.follows) {
      dragging.follow();
    }
  }

  @override
  void dispose() {
    _turn?.cancel();
    _page?.removeSpot(this);
    super.dispose();
  }

  RenderBox? get _box => switch (mounted ? context.findRenderObject() : null) {
    final RenderBox box when box.attached && box.hasSize => box,
    _ => null,
  };

  @override
  bool takes(DraggedThing thing) {
    if (thing case _Edged(edge: _?, :final places?)
        when !identical(places, this)) {
      return false;
    }
    final drag = _dragOf<T>(thing, context);
    return drag != null && (widget.onWillAccept?.call(drag) ?? true);
  }

  // [thing] is here from now on. Returns whether it can be.
  bool _begin(DraggedThing thing) {
    if (identical(_thing, thing)) return true;
    final drag = _dragOf<T>(thing, context);
    if (drag == null) return false;
    if (thing case final _Edged thing when thing.edge != null) {
      thing.places = this;
    }
    setState(() {
      _thing = thing;
      _drag = drag;
      _place = null;
    });
    return true;
  }

  @override
  void leave(DraggedThing thing) {
    _stopsTurning();
    _canTurn = _hasEntered = false;
    if (_thing == null) return;
    _thing = null;
    _drag = null;
    _place = null;
    if (mounted) setState(() {});
  }

  @override
  bool put(DraggedThing thing) {
    final drag = _drag, place = _place;
    if (drag == null || place == null) return false;
    widget.onAccept(drag, place);
    return true;
  }

  // -- With a pointer ----------------------------------------------------

  @override
  void aim(DraggedThing thing, double seconds) {
    final box = _box, isNew = !identical(_thing, thing);
    if (box == null || !_begin(thing)) return;
    final to = widget.placeAt(_drag!, box.globalToLocal(thing.pointer));
    if (to != _place) {
      if (!isNew) RawHaptics.of(context).selectionChanged?.call();
      setState(() => _place = to);
    }
    _restsAt(thing.pointer, box);
  }

  // The edge at which something rests, and where. It turns the page only once it
  // has been away from the edges: it may be taken there, or come in there.
  AxisDirection? _way;
  Offset _restedAt = Offset.zero;
  bool _canTurn = false;
  Timer? _turn;

  void _restsAt(Offset pointer, RenderBox box) {
    final way = widget.onTurnPage == null ? null : _edgeAt(pointer, box);
    if (way == null) {
      _canTurn = true;
    } else if (way == _way && (pointer - _restedAt).distance < kTouchSlop) {
      return;
    }
    _stopsTurning();
    _way = way;
    _restedAt = pointer;
    if (way != null && _canTurn) _turn = Timer(dragOpensAfter, _turns);
  }

  void _turns() {
    final way = _way, page = _page;
    if (!mounted || way == null || page == null || !page.dragging.follows) {
      return;
    }
    _turn = Timer(_turnsAgain, _turns);
    if (!page.scrollsAlong(axisDirectionToAxis(way))) {
      widget.onTurnPage?.call(way);
    }
  }

  void _stopsTurning() {
    _turn?.cancel();
    _turn = null;
    _way = null;
  }

  // The edge of what is seen of this widget near which [at] is.
  AxisDirection? _edgeAt(Offset at, RenderBox box) {
    var seen = rectInView(box)!;
    for (var around = box.parent; around != null; around = around.parent) {
      if (around case final RenderBox list
          when list is RenderAbstractViewport) {
        seen = seen.intersect(rectInView(list) ?? seen);
      }
    }
    if (seen.isEmpty) return null;
    final reachX = math.min(_turnReach, seen.width / 4);
    final reachY = math.min(_turnReach, seen.height / 4);
    AxisDirection? nearest;
    var least = double.infinity;
    for (final (way, away, reach) in [
      (AxisDirection.left, at.dx - seen.left, reachX),
      (AxisDirection.right, seen.right - at.dx, reachX),
      (AxisDirection.up, at.dy - seen.top, reachY),
      (AxisDirection.down, seen.bottom - at.dy, reachY),
    ]) {
      if (away >= reach || away >= least) continue;
      least = away;
      nearest = way;
    }
    return nearest;
  }

  @override
  bool? get hasScrolled => null;

  // -- With keys and a screen reader -------------------------------------

  // The place [step] leads to, and the way there.
  (P, AxisDirection)? _next(RawDrag<T> drag, P? from, DragStep step) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final ways = switch (step) {
      DragStep.up => const [AxisDirection.up],
      DragStep.down => const [AxisDirection.down],
      DragStep.left => const [AxisDirection.left],
      DragStep.right => const [AxisDirection.right],
      DragStep.next => [
        AxisDirection.down,
        rtl ? AxisDirection.left : AxisDirection.right,
      ],
      DragStep.last => [
        AxisDirection.up,
        rtl ? AxisDirection.right : AxisDirection.left,
      ],
    };
    for (final way in ways) {
      if (widget.nextPlace(drag, from, way) case final place?) {
        return (place, way);
      }
    }
    return null;
  }

  bool _goes(RawDrag<T> drag, DragStep step) {
    final next = _next(drag, _place, step);
    if (next == null) return false;
    final (place, way) = next;
    setState(() => _place = place);
    if (widget.rectOf(place) == null) widget.onTurnPage?.call(way);
    return true;
  }

  @override
  void enter(DraggedThing thing, DragStep step) {
    if (!_begin(thing)) return;
    _hasEntered = true;
    _goes(_drag!, step);
  }

  @override
  bool step(DraggedThing thing, DragStep step) {
    final drag = _drag;
    if (drag == null || !_goes(drag, step)) return false;
    _hasEntered = false;
    return true;
  }

  @override
  bool stretch(DraggedThing thing, DragStep step) {
    final drag = _drag, edge = thing is _Edged ? thing.stretches : null;
    if (drag == null || edge == null) return false;
    final only = RawDrag(taken: drag.taken, items: [drag.taken], edge: edge);
    if (!_goes(only, step)) return false;
    _hasEntered = false;
    return true;
  }

  @override
  String? labelAfter(
    DraggedThing thing,
    DragStep step, {
    required bool enters,
  }) {
    final drag = enters ? _dragOf<T>(thing, context) : _drag;
    if (drag == null) return null;
    final next = _next(drag, enters ? null : _place, step);
    return enters
        ? _named(next?.$1, entered: true)
        : next == null
        ? null
        : widget.placeLabel(next.$1);
  }

  String _named(P? place, {required bool entered}) => [
    if (entered || place == null) widget.label,
    if (place != null) widget.placeLabel(place),
  ].join(RawWidgetsLocalizations.of(context).listSeparator);

  @override
  String get placeLabel => _named(_place, entered: _hasEntered);

  Rect? get _rect => switch (_place) {
    final place? => widget.rectOf(place),
    null => null,
  };

  @override
  Rect? get placeRect => switch (_rect) {
    final rect? => rectInView(_box, rect),
    null => null,
  };

  @override
  void reveal() {
    final place = _place, reveal = widget.onReveal;
    if (place != null && reveal != null) return reveal(place);
    if (_rect case final rect?) _box?.showOnScreen(rect: rect);
  }

  @override
  Widget build(BuildContext context) => MetaData(
    metaData: this,
    behavior: HitTestBehavior.translucent,
    child: widget.builder(context, _drag, _place),
  );
}
