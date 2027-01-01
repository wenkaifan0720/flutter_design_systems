/// Dragging from any widget of a page to any other ([RawDragArea]).
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'internal/drag_page.dart';
import 'internal/dragging.dart';
import 'internal/key_owner.dart';
import 'list_selection.dart';
import 'localizations.dart';
import 'motion.dart';
import 'pressable.dart';
import 'web_semantics_actions.dart';

/// What is dragged, as a [RawDragTarget] hears of it.
///
/// {@category Controls}
@immutable
class RawDrag<T extends Object> {
  /// A drag of [items].
  const RawDrag({required this.items});

  /// The things that are dragged: the one that was taken, or all in
  /// [RawDragArea.selected] if it is one of them, in their order there.
  final List<T> items;
}

/// A page or a part of one in which things are dragged from one place to
/// another: from each [RawDraggable] in it to each [RawDragTarget].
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
  /// Nothing is drawn under the pointer. What was dragged before goes back.
  Drag startDrag(List<Object> items, Offset position) {
    if (_page.dragging.held != null) _page.dragging.letGo();
    return _page.takeAt(
      _FromElsewhere(List.unmodifiable(items), _page),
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

// What an app drags by itself.
class _FromElsewhere extends DraggedThing {
  _FromElsewhere(this.items, this.page) : super(byKeys: false);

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
class _Taken extends DraggedThing {
  _Taken(
    this.page,
    this.from,
    this.items, {
    required this.label,
    required this.feedback,
    required super.byKeys,
  });

  final DragPage page;
  final Object from;
  final String label;
  final Widget Function(BuildContext context) feedback;

  @override
  final List<Object> items;

  // Where it was as the keyboard put it down.
  Offset? _stood;

  @override
  RawMotion get motion => switch (page.state) {
    RawDragAreaState(:final widget) => widget.motion,
    _ => RawMotion.none,
  };

  @override
  RenderBox? get home => page.sourceOf(from)?.box;

  @override
  Widget build(BuildContext context, Animation<double> lift) =>
      feedback(context);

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
    return putBack && home != null;
  }

  // The thing went with the focus: on to the one that stands there now.
  void _focusNearest() {
    final stood = _stood;
    if (stood == null || home != null) return;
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
    this.onPressed,
    this.focusNode,
  });

  /// What the targets get, different for each thing in the area.
  final T data;

  /// The name of the thing, which a screen reader says as it is moved.
  final String label;

  /// Builds the thing for its states: [WidgetState.dragged] in its place while it
  /// is dragged, and those of a [RawButton].
  final Widget Function(BuildContext context, Set<WidgetState> states) builder;

  /// Builds what goes along under the pointer, at most as large as the thing, such
  /// as a smaller card with the number of [RawDrag.items]. Null shows the thing
  /// itself.
  final Widget Function(BuildContext context, RawDrag<T> drag)? feedbackBuilder;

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
      // Nothing hears the keys any more.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (page!.state.mounted) page.dragging.put(held, commit: false);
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

  _Taken _take({required bool byKeys}) {
    final page = _page!;
    final items = page.takenWith<Object>(widget.data);
    final build = widget.feedbackBuilder, face = widget.builder;
    final themes = InheritedTheme.capture(
      from: context,
      to: page.state.context,
    );
    return _Taken(
      page,
      widget.data,
      items,
      label: widget.label,
      byKeys: byKeys,
      feedback: (context) {
        final held = page.dragging.held;
        final box = held?.size ?? Size.zero, grab = held?.grab ?? Offset.zero;
        return themes.wrap(
          build == null
              ? Builder(builder: (context) => face(context, const {}))
              : Align(
                  // A smaller one is held where the pointer held the thing.
                  alignment: FractionalOffset(
                    box.width > 0 ? grab.dx / box.width : 0,
                    box.height > 0 ? grab.dy / box.height : 0,
                  ),
                  child: Builder(
                    builder: (context) =>
                        build(context, RawDrag(items: _typed<T>(items))),
                  ),
                ),
        );
      },
    );
  }

  void _pointerDown(PointerDownEvent event) {
    final page = _page;
    if (page == null ||
        event.buttons != kPrimaryButton ||
        page.dragging.held != null) {
      return;
    }
    page.dragging.pointerDown(
      event,
      key: this,
      rest: kLongPressTimeout,
      take: (position) {
        final box = this.box;
        if (box == null || page.dragging.held != null) return null;
        return page.takeAt(
          _take(byKeys: false)..size = box.size,
          corner: box.localToGlobal(Offset.zero),
          pointer: position,
        );
      },
    );
  }

  void _pickUp() {
    final page = _page;
    if (page == null || page.dragging.held != null) return;
    focusNode.requestFocus();
    page.take(_take(byKeys: true), label: widget.label);
  }

  void _put(_Taken held) {
    held._stood = box?.localToGlobal(Offset.zero);
    _page!.dragging.put(held, commit: true);
  }

  // Space selects the rows of such a list.
  bool get _spaceSelects => RawListSelectionItem.maybeOf(context) != null;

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
    if (event is! KeyDownEvent || page.dragging.held != null) {
      return KeyEventResult.ignored;
    }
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
    final held = _byKeys, press = widget.onPressed;
    final actions = {
      if (held == null)
        CustomSemanticsAction(label: words.boardPickUpLabel): _pickUp,
    };
    return RawWebSemanticsActions(
      actions: actions,
      child: Listener(
        onPointerDown: _pointerDown,
        child: RawButton(
          focusNode: focusNode,
          enabled: true,
          onPressed: held != null ? () => _put(held) : press,
          role: press == null && held == null
              ? RawButtonRole.none
              : RawButtonRole.button,
          mouseCursor: press == null ? SystemMouseCursors.grab : null,
          semanticHint: words.boardItemHint(
            _spaceSelects ? altEnterLabel(context) : words.keyboardKeySpace,
          ),
          onKeyEvent: (_, event) => _key(event),
          // In the button, so that the actions are its own.
          builder: (context, states, _) => HeldSemantics(
            page: held == null ? null : _page,
            actions: actions,
            child: widget.builder(context, {
              ...states.difference(const {WidgetState.disabled}),
              if (_isHeld) WidgetState.dragged,
            }),
          ),
        ),
      ),
    );
  }
}

List<T> _typed<T extends Object>(List<Object> items) =>
    List.unmodifiable(items.whereType<T>());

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

  RawDrag<T>? _dragOf(DraggedThing thing) =>
      thing.items.isNotEmpty && thing.items.every((item) => item is T)
      ? RawDrag(items: _typed<T>(thing.items))
      : null;

  @override
  String get placeLabel => widget.label;

  @override
  RenderBox? get placeBox =>
      mounted ? context.findRenderObject() as RenderBox? : null;

  @override
  void reveal() => bringIntoView(placeBox);

  @override
  bool? get hasScrolled => null;

  @override
  bool takes(DraggedThing thing) {
    final drag = _dragOf(thing);
    return drag != null && (widget.onWillAccept?.call(drag) ?? true);
  }

  @override
  void aim(DraggedThing thing, double seconds) {
    if (_drag != null) return;
    setState(() => _drag = _dragOf(thing));
    _rest = Timer(dragOpensAfter, () {
      if (!mounted || _drag == null) return;
      widget.onOpen?.call();
      // Something else may lie under the pointer now.
      _page?.dragging.follow();
    });
  }

  @override
  void enter(DraggedThing thing, DragStep step) =>
      setState(() => _drag = _dragOf(thing));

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
    final drag = _dragOf(thing);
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
