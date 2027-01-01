/// Choosing the rows of a list or the cards of a grid with the arrow keys,
/// letters and clicks, and by drawing over them.
///
/// @docImport 'scroll_padding.dart';
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'internal/across.dart';
import 'internal/browser_menu.dart';
import 'internal/cards.dart';
import 'internal/control_click.dart';
import 'internal/double_click.dart';
import 'internal/drags.dart' show controlDragDevices, swipeBackEdge;
import 'internal/draw_over.dart';
import 'internal/edge_scroll.dart';
import 'internal/extend_range.dart';
import 'internal/two_fingers.dart';
import 'roving_focus.dart';
import 'type_to_find.dart' show RawTypedLetters;

/// Lets the user choose rows of a list with the keyboard and the mouse, as in
/// the lists of a desktop.
///
/// Put each row in a [RawListSelectionItem]. Tab reaches the list once, at the
/// row that is chosen. Up and Down choose the row above or below and bring it
/// into view, also one that isn't built yet. On macOS and iOS Option with an
/// arrow goes to the first or the last row, and Home and End scroll without
/// choosing. To choose several with a finger, as on a phone, see [editing]; for
/// cards side by side, [grid] and [frameBuilder].
///
/// ```dart
/// RawListSelection<String>(
///   values: const ['Lima', 'Lisbon', 'Oslo'],
///   selected: const {'Lima'},
///   onChanged: (cities) {},
///   labelOf: (city) => city,
///   child: ListView(
///     children: [
///       for (final city in ['Lima', 'Lisbon', 'Oslo'])
///         RawListSelectionItem<String>(
///           value: city,
///           builder: (context, row) => RawButton(
///             focusNode: row.focusNode,
///             onPressed: row.press,
///             builder: (context, states, _) => Text(city),
///           ),
///         ),
///     ],
///   ),
/// )
/// ```
///
/// {@category Data display}
class RawListSelection<T extends Object> extends StatefulWidget {
  /// Chooses among [values], the rows of [child].
  const RawListSelection({
    super.key,
    required this.values,
    required this.selected,
    required this.onChanged,
    this.multiple = false,
    this.editing = false,
    this.onEditingChanged,
    this.arrowsSelect = true,
    this.grid = false,
    this.frameBuilder,
    this.labelOf,
    this.onActivate,
    required this.child,
  }) : assert(
         multiple || !editing && onEditingChanged == null,
         'Several rows are chosen while editing: set multiple.',
       ),
       assert(
         multiple || frameBuilder == null,
         'A frame chooses several cards: set multiple.',
       );

  /// The rows that can be chosen, from top to bottom, also those that aren't
  /// built yet.
  final List<T> values;

  /// The rows that are chosen.
  final Set<T> selected;

  /// Called with the rows chosen by a key or a click; null when nothing can be
  /// chosen.
  final ValueChanged<Set<T>>? onChanged;

  /// Whether several rows can be chosen.
  ///
  /// Shift and an arrow or a click then chooses all rows from the first one to
  /// there. Cmd and a click, on Windows and Linux Ctrl, adds a row or takes it
  /// away, and Cmd+A or Ctrl+A chooses all. In an app on macOS and iOS
  /// Shift+Cmd+A chooses none; in a browser it stays the browser's.
  final bool multiple;

  /// Whether several rows are being chosen, to do something with them.
  ///
  /// A press or Space then adds a row or takes it away, on all platforms, and
  /// the arrow keys only move the focus. A finger or a mouse that is drawn along
  /// the rows' [RawListSelectionItemDetails.handle]s turns over all rows from
  /// the first to where it is; a row that it leaves again is as it was before.
  /// Near its top and its end the list scrolls, as far as the bars of the page
  /// leave it free ([RawScrollPadding]). In a [grid] a finger draws over the
  /// cards themselves.
  final bool editing;

  /// Called with true when two fingers tap a row or are drawn over some while
  /// [editing] is off. Set [editing] then; the rows are chosen right after.
  ///
  /// When null two fingers scroll the list as one does.
  final ValueChanged<bool>? onEditingChanged;

  /// Whether the arrow keys and letters choose the row that they go to. When
  /// false they only move the focus there, and Space or Enter chooses the row.
  /// With [multiple] Space then adds the row or takes it away.
  ///
  /// Turn it off when it takes time or can't be undone to choose a row.
  final bool arrowsSelect;

  /// Whether the items stand side by side in rows, as the cards of a grid.
  ///
  /// Up and Down then go to the nearest card of the next row, and Left and Right
  /// along a row as far as its ends. Shift with them chooses all cards from the
  /// first one to there, in the order of [values].
  ///
  /// While [editing] a finger that goes sideways turns over all cards from the
  /// first to where it is, in that order too, and up and down it scrolls.
  final bool grid;

  /// Builds the frame that a mouse draws round cards to choose them, as on the
  /// desktop of a Mac; null when it draws none. Needs [multiple].
  ///
  /// It begins on the background between the cards. A press there lets go of what
  /// was chosen, and each card that the frame touches is chosen at once. With
  /// Shift, or Cmd, on Windows and Linux Ctrl, what was chosen stays and the
  /// frame turns each card over; on an iPad it adds them with Shift. Near an edge
  /// the page scrolls.
  ///
  /// Colour the page outside of this list: the frame lies behind [child]. None is
  /// drawn where [ScrollBehavior.dragDevices] lets a mouse scroll the page.
  ///
  /// ```dart
  /// RawListSelection<int>(
  ///   values: [for (var i = 0; i < 20; i++) i],
  ///   selected: const {},
  ///   multiple: true,
  ///   onChanged: (photos) {},
  ///   grid: true,
  ///   frameBuilder: (context) => const ColoredBox(color: Color(0x1A000000)),
  ///   child: GridView.count(
  ///     crossAxisCount: 4,
  ///     mainAxisSpacing: 16,
  ///     crossAxisSpacing: 16,
  ///     children: [
  ///       for (var i = 0; i < 20; i++)
  ///         RawListSelectionItem<int>(
  ///           value: i,
  ///           builder: (context, card) => RawButton(
  ///             focusNode: card.focusNode,
  ///             onPressed: card.press,
  ///             builder: (context, states, _) => Text('Photo $i'),
  ///           ),
  ///         ),
  ///     ],
  ///   ),
  /// )
  /// ```
  final WidgetBuilder? frameBuilder;

  /// The text by which a typed letter finds a row; null when letters do
  /// nothing.
  final String Function(T value)? labelOf;

  /// Called with the row to open: by Enter, and by a double click.
  final ValueChanged<T>? onActivate;

  /// The list, with a [RawListSelectionItem] for each row.
  final Widget child;

  @override
  State<RawListSelection<T>> createState() => _RawListSelectionState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<T>('values', values))
      ..add(IterableProperty<T>('selected', selected))
      ..add(FlagProperty('multiple', value: multiple, ifTrue: 'multiple'))
      ..add(FlagProperty('editing', value: editing, ifTrue: 'editing'))
      ..add(
        ObjectFlagProperty<ValueChanged<bool>?>.has(
          'onEditingChanged',
          onEditingChanged,
        ),
      )
      ..add(
        FlagProperty(
          'arrowsSelect',
          value: arrowsSelect,
          ifFalse: 'the arrow keys only move',
        ),
      )
      ..add(FlagProperty('grid', value: grid, ifTrue: 'grid'))
      ..add(ObjectFlagProperty.has('frameBuilder', frameBuilder))
      ..add(
        FlagProperty(
          'onChanged',
          value: onChanged == null,
          ifTrue: 'nothing can be chosen',
        ),
      )
      ..add(ObjectFlagProperty.has('labelOf', labelOf))
      ..add(ObjectFlagProperty.has('onActivate', onActivate));
  }
}

class _RawListSelectionState<T extends Object>
    extends State<RawListSelection<T>> {
  final Map<T, _RawListSelectionItemState<T>> _rows = {};
  final RawTypedLetters _letters = RawTypedLetters();
  // Where a range starts, and where it ends now.
  T? _anchor, _lead;
  // The row that the focus goes to once it is built.
  T? _wanted;
  final DoubleClick _clicks = DoubleClick();
  // Whether a row was chosen and nothing else was pressed since.
  bool _chose = false, _hears = false;
  // Has the focus on the way to a row that isn't built yet. The row it comes
  // from isn't chosen any more, so it must not show the focus or scroll back.
  final FocusNode _between = FocusNode(
    debugLabel: 'RawListSelection',
    skipTraversal: true,
  );

  @override
  void didUpdateWidget(RawListSelection<T> old) {
    super.didUpdateWidget(old);
    // The app has chosen something else.
    if (_lead case final lead? when !widget.selected.contains(lead)) {
      _anchor = _lead = null;
    }
    if (old.editing && !widget.editing || widget.onChanged == null) _lift();
    if (widget.frameBuilder == null) _dropFrame();
    if (!listEquals(old.values, widget.values)) {
      _framing?.frame.keep(widget.values);
    }
  }

  @override
  void dispose() {
    _lift();
    _handles.dispose();
    _across.dispose();
    _fingers.dispose();
    _mouse.dispose();
    _frame.dispose();
    _hear(false);
    _letters.dispose();
    _between.dispose();
    _clicks.cancel();
    super.dispose();
  }

  // The row the keys go on from: the last one a key or a click went to, else
  // the first that is chosen.
  T? get _current {
    if (_lead case final lead? when widget.selected.contains(lead)) return lead;
    for (final value in widget.values) {
      if (widget.selected.contains(value)) return value;
    }
    return null;
  }

  // The row that a key goes on from.
  T? get _at {
    if (_arrowsSelect) return _current;
    if (_wanted case final wanted?) return wanted;
    final focused = FocusManager.instance.primaryFocus;
    for (final MapEntry(key: value, value: row) in _rows.entries) {
      if (row._node == focused) return value;
    }
    return _current;
  }

  void _add(_RawListSelectionItemState<T> row) {
    _rows[row.widget.value] = row;
    if (row.widget.value == _wanted) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (row.mounted && row.widget.value == _wanted) _focus(row);
      });
    }
  }

  void _remove(_RawListSelectionItemState<T> row, T value) {
    if (_rows[value] == row) _rows.remove(value);
  }

  void _choose(Set<T> selected, {required T lead, T? anchor}) {
    _anchor = anchor ?? lead;
    _lead = lead;
    if (!setEquals(selected, widget.selected)) {
      _chose = true;
      widget.onChanged?.call(selected);
    }
  }

  void _hear(bool on) {
    if (on == _hears) return;
    _hears = on;
    final router = GestureBinding.instance.pointerRouter;
    on ? router.addGlobalRoute(_pointer) : router.removeGlobalRoute(_pointer);
  }

  void _pointer(PointerEvent event) {
    if (event is PointerDownEvent) _chose = false;
  }

  // The page of the row that was chosen may have a navigator of its own, whose
  // first route takes the focus as it comes. On a desktop the list keeps it,
  // unless something in that page asks for it.
  void _focusChanged(bool focused) {
    _hear(focused);
    if (focused || !_chose || !mounted) return;
    _chose = false;
    final now = FocusManager.instance.primaryFocus;
    if (now is! FocusScopeNode) return;
    final page = now.context?.findAncestorStateOfType<NavigatorState>();
    if (page == null) return;
    var over = false;
    context.visitAncestorElements((at) => !(over = at == page.context));
    if (over) return;
    _chose = true;
    (_wanted == null ? _rows[_current]?._node ?? _between : _between)
        .requestFocus();
  }

  // A drag along the handles. It is the list's and not a row's: the row it began
  // on may be gone from the screen before it ends.
  late final _handles =
      VerticalDragGestureRecognizer(
          debugOwner: this,
          supportedDevices: controlDragDevices,
        )
        ..dragStartBehavior = DragStartBehavior.down
        // The row turns over as soon as the finger moves, before the page would
        // scroll.
        ..gestureSettings = const DeviceGestureSettings(touchSlop: 3)
        ..onStart = ((down) {
          _draw(_downOn, mouse: down.kind == PointerDeviceKind.mouse);
        })
        ..onUpdate = ((move) => _drawTo(move.globalPosition))
        ..onEnd = ((_) => _lift())
        ..onCancel = _lift;
  // A finger over the cards of a grid.
  late final _across = AcrossRecognizer(
    debugOwner: this,
    onStart: (from) {
      _comes = true;
      _comeTo(from);
    },
    onUpdate: (at) => _comes ? _comeTo(at) : _drawTo(at),
    onEnd: _lift,
  );
  // Whether that finger began beside the cards and is on its way to the first.
  bool _comes = false;
  late final _fingers = TwoFingersRecognizer(
    debugOwner: this,
    onStart: (between) {
      final row = _under(between) ?? _downOn;
      if (widget.editing) return _draw(row);
      widget.onEditingChanged?.call(true);
      _draw(row, before: {});
    },
    onUpdate: _drawTo,
    onEnd: _lift,
  );
  // The row under the first pointer.
  T? _downOn;
  _Drawing<T>? _drawing;

  void _handleDown(PointerDownEvent down, T row) {
    // A grid hears the finger itself.
    if (!widget.editing || widget.grid || widget.onChanged == null) return;
    if (_drawing == null) _downOn = row;
    _handles.addPointer(down);
  }

  void _cardsDown(PointerDownEvent down) {
    if (!widget.grid || !widget.editing || widget.onChanged == null) return;
    if (!_isOnCards(down) || _swipesBack(down.position)) return;
    _across
      ..page = _scrolls()?.position.axis ?? Axis.vertical
      ..addPointer(down);
  }

  // Whether a press goes to a card or to the background between them, and not to
  // something else there.
  bool _isOnCards(PointerDownEvent down) =>
      down.pointer == _rowPointer || _isOnBackground(down);

  // Whether a finger at [at] is where the page is swiped back.
  bool _swipesBack(Offset at) {
    final route = ModalRoute.of(context);
    if (route == null || !route.popGestureEnabled) return false;
    final inPage = route.subtreeContext, page = inPage?.findRenderObject();
    if (inPage == null || page is! RenderBox || !page.hasSize) return false;
    final x = page.globalToLocal(at).dx,
        room = MediaQuery.maybePaddingOf(inPage) ?? EdgeInsets.zero;
    return switch (Directionality.of(context)) {
      TextDirection.ltr => x < math.max(room.left, swipeBackEdge),
      TextDirection.rtl =>
        page.size.width - x < math.max(room.right, swipeBackEdge),
    };
  }

  void _comeTo(Offset at) {
    final card = _cardAt(at);
    if (card == null) return;
    _draw(card);
    _drawTo(at);
  }

  void _rowDown(PointerDownEvent down, T row) {
    _rowPointer = down.pointer;
    if (widget.onEditingChanged == null || widget.onChanged == null) return;
    if (_drawing == null) _downOn = row;
    _fingers.addPointer(down);
  }

  // Begins to choose with the row [first], where [before] was chosen.
  void _draw(T? first, {Set<T>? before, bool mouse = false}) {
    _lift();
    if (first == null || !widget.values.contains(first)) return;
    before ??= {...widget.selected};
    final list = switch (_rows[first]) {
      _ when widget.grid => _scrolls(),
      final row? => Scrollable.maybeOf(row.context, axis: Axis.vertical),
      null => null,
    };
    _drawing = _Drawing(
      DrawnChoice(before, adds: !before.contains(first)),
      first: first,
      told: widget.selected,
      edges: list == null
          ? null
          : EdgeScroll(
              list,
              pull: EdgePull.chooses,
              held: () => _drawing != null,
              onScrolled: () {
                if (_drawing case final now?) _reach(now.at);
              },
            ),
    );
    _cover(first);
    if (mouse) _rows[first]?._node.requestFocus();
  }

  void _drawTo(Offset at) {
    final drawing = _drawing;
    if (drawing == null) return;
    drawing.at = at;
    _reach(at);
    _drawing?.edges?.follow(at);
  }

  void _reach(Offset at) {
    final to = _under(at, from: _drawing!.first);
    if (to != null && to != _drawing!.last) _cover(to);
  }

  // Chooses all from the first row to [last].
  void _cover(T last) {
    final drawing = _drawing!,
        covered = allBetween(widget.values, drawing.first, last);
    // The app has taken the first row out of the list.
    if (covered == null) return _lift();
    drawing.last = last;
    _anchor = drawing.first;
    _lead = last;
    final now = drawing.choice.over(covered);
    if (setEquals(now, drawing.told)) return;
    _chose = true;
    widget.onChanged?.call(drawing.told = now);
  }

  void _lift() {
    _drawing?.edges?.stop();
    _drawing = null;
    _comes = false;
    _dropFrame();
  }

  // A mouse that draws a frame round cards.
  late final _mouse =
      PanGestureRecognizer(
          debugOwner: this,
          supportedDevices: const {PointerDeviceKind.mouse},
        )
        ..dragStartBehavior = DragStartBehavior.down
        ..onUpdate = ((move) => _frameTo(move.globalPosition))
        ..onEnd = ((_) {
          _dropFrame();
          // The keys go on from the first card.
          if (_rows[_current] case final row? when row._laidOut) {
            row._node.requestFocus();
          }
        })
        ..onCancel = _dropFrame;
  // Hears the presses on the background.
  final GlobalKey _background = GlobalKey();
  // Keeps the child as it is when the app gives a frame or takes it away.
  final GlobalKey _child = GlobalKey();
  // The pointer that pressed a row last.
  int? _rowPointer;
  _Framing<T>? _framing;
  // Where the frame is; null without one.
  final ValueNotifier<Rect?> _frame = ValueNotifier(null);

  void _backgroundDown(PointerDownEvent down) {
    final background =
        _background.currentContext!.findRenderObject()! as RenderBox;
    if (widget.onChanged == null ||
        widget.frameBuilder == null ||
        down.kind != PointerDeviceKind.mouse ||
        down.buttons != kPrimaryButton ||
        ControlClickGestureRecognizer.begins(down) ||
        down.pointer == _rowPointer ||
        !_isOnBackground(down)) {
      return;
    }
    _clicks.cancel();
    _dropFrame();
    final shift = HardwareKeyboard.instance.isShiftPressed,
            // As UIKit's; an NSCollectionView turns them over with Shift too.
            adds =
            shift && defaultTargetPlatform == TargetPlatform.iOS,
        turns = widget.editing || _commandPressed || shift && !adds;
    final list = _scrolls();
    final framing = _framing = _Framing(
      turns
          ? DrawnChoice.turning({...widget.selected})
          : DrawnChoice(adds ? {...widget.selected} : const {}, adds: true),
      told: widget.selected,
      frame: CardFrame(background, list: list, from: down.position),
      position: list?.position,
      onScrolled: _frameScrolled,
    );
    if (list != null) {
      framing.edges = EdgeScroll(
        list,
        pull: EdgePull.frames,
        held: () => _framing == framing,
      );
    }
    _mouse.addPointer(down);
    _tellFrame();
    _between.requestFocus();
  }

  bool _isOnBackground(PointerDownEvent down) => isOnBackground(down, [
    for (final row in _rows.values)
      if (row._laidOut) row.context.findRenderObject()!,
  ]);

  // What scrolls the cards: the nearest list round them that can.
  ScrollableState? _scrolls() {
    final row = _rows.values.where((row) => row._laidOut).firstOrNull;
    final nearest = row == null ? null : Scrollable.maybeOf(row.context);
    for (var at = nearest; at != null; at = Scrollable.maybeOf(at.context)) {
      if (at.position.physics.shouldAcceptUserOffset(at.position)) return at;
    }
    return nearest;
  }

  void _frameTo(Offset at) {
    final framing = _framing;
    if (framing == null) return;
    framing.frame.to(at);
    _frame.value = framing.frame.rect;
    framing.edges?.follow(at);
    _tellFrame();
  }

  void _frameScrolled() {
    if (_frame.value == null) return;
    _frame.value = _framing!.frame.rect;
    // Once the cards lie where they are now.
    WidgetsBinding.instance.addPostFrameCallback((_) => _tellFrame());
  }

  // Chooses what the frame touches now.
  void _tellFrame() {
    final framing = _framing;
    if (framing == null || !mounted) return;
    framing.frame.see(_places(), widget.values);
    final now = framing.choice.over(framing.frame.touched);
    if (setEquals(now, framing.told)) return;
    _anchor = _lead = null;
    _chose = true;
    widget.onChanged?.call(framing.told = now);
  }

  void _dropFrame() {
    _framing?.end();
    _framing = null;
    _frame.value = null;
  }

  // Where the rows lie in the list, those that have a place now.
  Map<T, Rect> _places() {
    final list = context.findRenderObject()!, values = {...widget.values};
    return {
      for (final MapEntry(key: value, value: row) in _rows.entries)
        if (values.contains(value) && row._laidOut)
          value: MatrixUtils.transformRect(
            row.context.findRenderObject()!.getTransformTo(list),
            Offset.zero & (row.context.findRenderObject()! as RenderBox).size,
          ),
    };
  }

  // The card that Down and Right go on from: the last one that a key or a click
  // went to. After a frame it is the first chosen one in the last row with one.
  T _firstInLastRow() {
    if (_lead case final lead? when widget.selected.contains(lead)) return lead;
    final chosen = _places()
      ..removeWhere((card, _) => !widget.selected.contains(card));
    var card = widget.values.lastWhere(widget.selected.contains);
    while (chosen.containsKey(card)) {
      final before = cardNextTo(
        chosen,
        card,
        Directionality.of(context) == TextDirection.ltr
            ? TraversalDirection.left
            : TraversalDirection.right,
      );
      if (before == null) break;
      card = before;
    }
    return card;
  }

  // The card that an arrow key goes to from [at]; [at] itself where none is.
  T _cardNextTo(T at, TraversalDirection way) {
    final places = _places(), values = widget.values;
    if (places.containsKey(at)) {
      if (cardNextTo(places, at, way) case final next?) return next;
    }
    final sideways =
        way == TraversalDirection.left || way == TraversalDirection.right;
    if (sideways && places.containsKey(at)) return at;
    // The next row isn't built: by the number of cards in a row.
    final across = cardsInRow(places.values),
        from = values.indexOf(at),
        last = values.length - 1;
    final to = switch (way) {
      TraversalDirection.up => from - across,
      TraversalDirection.down => from + across,
      _ =>
        (way == TraversalDirection.right) ==
                (Directionality.of(context) == TextDirection.ltr)
            ? from + 1
            : from - 1,
    };
    if (to >= 0 && to <= last) return values[to];
    // Under a card of the last row but one there may be none.
    return to > last && from ~/ across < last ~/ across ? values[last] : at;
  }

  // What a drag from [from] has come to at [at].
  T? _under(Offset at, {T? from}) =>
      widget.grid ? _cardAt(at) : _rowAt(at.dy, from: from);

  // The card at [at] on the screen; null beside the cards.
  T? _cardAt(Offset at) {
    for (final MapEntry(key: value, value: row) in _rows.entries) {
      if (!row._laidOut) continue;
      final box = row.context.findRenderObject()! as RenderBox;
      if (box.size.contains(box.globalToLocal(at))) {
        return widget.values.contains(value) ? value : null;
      }
    }
    return null;
  }

  // The row at [y] on the screen. Between two rows, and past the last one, it is
  // the one that a drag from the row [from] has come over last; null without
  // [from].
  T? _rowAt(double y, {T? from}) {
    final first = from == null ? -1 : widget.values.indexOf(from);
    int? down, up, near;
    for (final MapEntry(key: value, value: row) in _rows.entries) {
      final at = widget.values.indexOf(value);
      if (at < 0 || !row._laidOut) continue;
      final box = row.context.findRenderObject()! as RenderBox,
          top = box.localToGlobal(Offset.zero).dy,
          foot = box.localToGlobal(Offset(0, box.size.height)).dy;
      if (y >= top && y < foot) return value;
      if (at > first && top <= y && at > (down ?? -1)) down = at;
      if (at < first && foot >= y && at < (up ?? first)) up = at;
      if (near == null || (at - first).abs() < (near - first).abs()) near = at;
    }
    if (from == null) return null;
    return switch (down ?? up ?? near) {
      final at? => widget.values[at],
      null => null,
    };
  }

  // Goes to the row [to], and chooses it, or all from the anchor to it with
  // [extend].
  void _moveTo(T to, {bool extend = false}) {
    if (widget.multiple && extend) {
      final from = _anchor ?? _at ?? to;
      _choose(
        extendRange(
              widget.values,
              widget.selected,
              anchor: from,
              lead: _lead ?? from,
              to: to,
            ) ??
            {to},
        lead: to,
        anchor: from,
      );
    } else if (_arrowsSelect) {
      _choose({to}, lead: to);
    }
    _reveal(to);
  }

  void _focus(_RawListSelectionItemState<T> row) {
    _wanted = null;
    row._node.requestFocus();
    for (final policy in [
      ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
      ScrollPositionAlignmentPolicy.keepVisibleAtStart,
    ]) {
      Scrollable.ensureVisible(row.context, alignmentPolicy: policy).ignore();
    }
  }

  // Brings the row [value] into view and gives it the focus.
  void _reveal(T value) {
    if (_rows[value] case final row? when row._laidOut) {
      _focus(row);
      return;
    }
    _wanted = value;
    _between.requestFocus();
    _search(value, 8);
  }

  // Scrolls to about where the row [value] is, told by the rows that are built,
  // until it is built too.
  void _search(T value, int tries) {
    if (!mounted || value != _wanted || tries == 0) return;
    final to = widget.values.indexOf(value);
    final built = <(int, double)>[];
    ScrollPosition? position;
    for (final MapEntry(key: other, value: row) in _rows.entries) {
      final at = widget.values.indexOf(other);
      if (at < 0 || !row._laidOut) continue;
      final box = row.context.findRenderObject()!,
          view = RenderAbstractViewport.maybeOf(box);
      if (view == null) return;
      position ??= Scrollable.maybeOf(row.context)?.position;
      built.add((at, view.getOffsetToReveal(box, 0).offset));
    }
    if (position == null || built.isEmpty || to < 0) return;
    built.sort((a, b) => a.$1.compareTo(b.$1));
    final (first, start) = built.first;
    final (last, end) = built.last;
    final each = last > first
        ? (end - start) / (last - first)
        : position.viewportDimension;
    final (near, offset) = to < first ? built.first : built.last;
    position.jumpTo(
      clampDouble(
        offset + (to - near) * each,
        position.minScrollExtent,
        position.maxScrollExtent,
      ),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_rows[value] case final row? when row._laidOut) {
        if (value == _wanted) _focus(row);
      } else {
        _search(value, tries - 1);
      }
    });
    WidgetsBinding.instance.scheduleFrame();
  }

  bool get _arrowsSelect => widget.arrowsSelect && !widget.editing;

  static bool get _apple => switch (defaultTargetPlatform) {
    TargetPlatform.macOS || TargetPlatform.iOS => true,
    _ => false,
  };

  static bool get _desktop => switch (defaultTargetPlatform) {
    TargetPlatform.macOS ||
    TargetPlatform.windows ||
    TargetPlatform.linux => true,
    _ => false,
  };

  static bool get _commandPressed => _apple
      ? HardwareKeyboard.instance.isMetaPressed
      : HardwareKeyboard.instance.isControlPressed;

  // What a click on the row [value] does.
  void _press(T value, {required PointerDeviceKind? by}) {
    final mouse = by == PointerDeviceKind.mouse;
    final change = widget.onChanged;
    if (change == null) return;
    final adds =
        _commandPressed ||
        by == null && !_arrowsSelect ||
        widget.editing && !HardwareKeyboard.instance.isShiftPressed;
    if (widget.multiple && adds) {
      _clicks.cancel();
      final selected = {...widget.selected};
      if (!selected.remove(value)) selected.add(value);
      _choose(selected, lead: value);
    } else if (widget.multiple && HardwareKeyboard.instance.isShiftPressed) {
      _clicks.cancel();
      _moveTo(value, extend: true);
    } else {
      _anchor = _lead = value;
      _chose = true;
      change({value});
      final open = widget.onActivate;
      if (open != null && _clicks.isSecond(value, mouse: mouse)) {
        _chose = false;
        open(value);
      }
    }
    // A click gives the list the keyboard; a finger doesn't. On a desktop a
    // screen reader's press does too, and in a browser with one on every click
    // is such a press.
    if (mouse || by == null && _desktop) _rows[value]?._node.requestFocus();
  }

  // Whether the focus is on one of the rows or on the way to one, not on
  // something in a row.
  bool get _hasKeys {
    final focused = FocusManager.instance.primaryFocus;
    return focused == _between ||
        _rows.values.any((row) => row._node == focused);
  }

  KeyEventResult _key(FocusNode node, KeyEvent event) {
    final result = _handle(event);
    if (event is KeyDownEvent && result == KeyEventResult.ignored) {
      _chose = false;
    }
    return result;
  }

  KeyEventResult _handle(KeyEvent event) {
    if (event is KeyUpEvent || !_hasKeys || widget.values.isEmpty) {
      return KeyEventResult.ignored;
    }
    final keys = HardwareKeyboard.instance, key = event.logicalKey;
    final command = _commandPressed,
        alt = keys.isAltPressed,
        shift = keys.isShiftPressed,
        other = _apple ? keys.isControlPressed : keys.isMetaPressed;
    if (other) return KeyEventResult.ignored;
    final way = switch (key) {
      LogicalKeyboardKey.arrowUp => TraversalDirection.up,
      LogicalKeyboardKey.arrowDown => TraversalDirection.down,
      LogicalKeyboardKey.arrowLeft when widget.grid => TraversalDirection.left,
      LogicalKeyboardKey.arrowRight when widget.grid =>
        TraversalDirection.right,
      _ => null,
    };
    if (way != null) {
      if (command || alt && !_apple || widget.onChanged == null) {
        return KeyEventResult.ignored;
      }
      final down =
              way == TraversalDirection.down || way == TraversalDirection.right,
          last = widget.values.length - 1;
      final current = _at,
          at = current == null ? -1 : widget.values.indexOf(current);
      if (widget.grid && at >= 0) {
        final from = _arrowsSelect && down ? _firstInLastRow() : current!;
        _moveTo(_cardNextTo(from, way), extend: shift);
        return KeyEventResult.handled;
      }
      final to = alt
          ? (down ? last : 0)
          : at < 0
          ? (down ? 0 : last)
          : (at + (down ? 1 : -1)).clamp(0, last);
      _moveTo(widget.values[to], extend: shift);
      return KeyEventResult.handled;
    }
    if (command &&
        !alt &&
        // Shift+Cmd+A is Chrome's own, to search its tabs.
        (!shift || _apple && !RawBrowserMenu.inBrowser) &&
        key == LogicalKeyboardKey.keyA) {
      if (!widget.multiple || widget.onChanged == null) {
        return KeyEventResult.ignored;
      }
      final now = shift ? <T>{} : {...widget.values};
      if (!setEquals(now, widget.selected)) widget.onChanged!(now);
      return KeyEventResult.handled;
    }
    if (command || alt) return KeyEventResult.ignored;
    if (key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.numpadEnter) {
      final open = widget.onActivate, current = _at;
      // It turns the row over, as a press does.
      if (open == null || current == null || shift || widget.editing) {
        return KeyEventResult.ignored;
      }
      if (event is KeyDownEvent) {
        _chose = false;
        open(current);
      }
      return KeyEventResult.handled;
    }
    final home = key == LogicalKeyboardKey.home;
    if ((home || key == LogicalKeyboardKey.end) && !_arrowsSelect) {
      _moveTo(home ? widget.values.first : widget.values.last, extend: shift);
      return KeyEventResult.handled;
    }
    if (_apple && (home || key == LogicalKeyboardKey.end)) {
      final position = Scrollable.maybeOf(
        FocusManager.instance.primaryFocus!.context!,
      )?.position;
      if (position == null) return KeyEventResult.ignored;
      position.jumpTo(
        home ? position.minScrollExtent : position.maxScrollExtent,
      );
      return KeyEventResult.handled;
    }
    final label = widget.labelOf,
        letter = label == null || widget.onChanged == null
            ? null
            : RawTypedLetters.letterOf(event);
    if (letter == null) return KeyEventResult.ignored;
    final current = _at;
    final to = _letters.next(letter, [
      for (final value in widget.values) label!(value),
    ], current == null ? -1 : widget.values.indexOf(current));
    if (to != null) _moveTo(widget.values[to]);
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) => Focus(
    focusNode: _between,
    includeSemantics: false,
    onKeyEvent: _key,
    onFocusChange: _focusChanged,
    child: RawRovingFocusGroup(
      shortcuts: const {},
      child: _SelectionScope<T>(
        state: this,
        selected: widget.selected,
        editing: widget.editing,
        entry: _current,
        child: _onBackground(KeyedSubtree(key: _child, child: widget.child)),
      ),
    ),
  );

  Widget _onBackground(Widget child) {
    final frame = widget.frameBuilder;
    if (frame == null && !widget.grid) return child;
    return Listener(
      key: _background,
      behavior: HitTestBehavior.translucent,
      onPointerDown: (down) {
        _cardsDown(down);
        _backgroundDown(down);
      },
      child: frame == null
          ? child
          : Stack(
              alignment: Alignment.topLeft,
              fit: StackFit.passthrough,
              children: [
                Positioned.fill(
                  child: IgnorePointer(
                    child: ExcludeSemantics(
                      child: RepaintBoundary(
                        child: _FrameLayer(at: _frame, builder: frame),
                      ),
                    ),
                  ),
                ),
                child,
              ],
            ),
    );
  }
}

// Draws the frame where it is, as much of it as is in the list.
class _FrameLayer extends StatelessWidget {
  const _FrameLayer({required this.at, required this.builder});

  final ValueListenable<Rect?> at;
  final WidgetBuilder builder;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: at,
    child: Builder(builder: builder),
    builder: (context, at, frame) => Stack(
      alignment: Alignment.topLeft,
      children: [
        if (at != null)
          Positioned.fromRect(rect: _snapped(at, context), child: frame!),
      ],
    ),
  );

  // To whole pixels of the screen, so that its lines are sharp.
  static Rect _snapped(Rect at, BuildContext context) {
    final ratio = MediaQuery.maybeDevicePixelRatioOf(context) ?? 1;
    double snap(double to) => (to * ratio).roundToDouble() / ratio;
    return Rect.fromLTRB(
      snap(at.left),
      snap(at.top),
      snap(at.right),
      snap(at.bottom),
    );
  }
}

// A frame that a mouse draws.
class _Framing<T extends Object> {
  _Framing(
    this.choice, {
    required this.told,
    required this.frame,
    required this.position,
    required this.onScrolled,
  }) {
    position?.addListener(onScrolled);
  }

  final DrawnChoice<T> choice;
  final CardFrame<T> frame;
  final ScrollPosition? position;
  final VoidCallback onScrolled;
  EdgeScroll? edges;

  // What the app was told last. It may not have built with that yet.
  Set<T> told;

  void end() {
    edges?.stop();
    position?.removeListener(onScrolled);
  }
}

// A drag over the rows.
class _Drawing<T extends Object> {
  _Drawing(
    this.choice, {
    required this.first,
    required this.told,
    required this.edges,
  });

  final DrawnChoice<T> choice;
  final T first;
  final EdgeScroll? edges;

  // The row it has come to, and where its pointer is.
  T? last;
  Offset at = Offset.zero;

  // What the app was told last. It may not have built with that yet.
  Set<T> told;
}

class _ItemScope extends InheritedWidget {
  const _ItemScope({required this.details, required super.child});

  final RawListSelectionItemDetails details;

  @override
  bool updateShouldNotify(_ItemScope old) =>
      details.selected != old.details.selected ||
      details.editing != old.details.editing ||
      details.focusNode != old.details.focusNode;
}

class _SelectionScope<T extends Object> extends InheritedWidget {
  const _SelectionScope({
    required this.state,
    required this.selected,
    required this.editing,
    required this.entry,
    required super.child,
  });

  final _RawListSelectionState<T> state;
  final Set<T> selected;
  final bool editing;
  final T? entry;

  @override
  bool updateShouldNotify(_SelectionScope<T> old) =>
      state != old.state ||
      editing != old.editing ||
      entry != old.entry ||
      !setEquals(selected, old.selected);
}

/// What a [RawListSelectionItem] gives its row.
///
/// {@category Data display}
@immutable
class RawListSelectionItemDetails {
  /// The state of a row.
  const RawListSelectionItemDetails({
    required this.selected,
    required this.focusNode,
    required this.press,
    this.editing = false,
    this.handle = _noHandle,
  });

  static Widget _noHandle(Widget child) => child;

  /// Whether the row is chosen.
  final bool selected;

  /// The focus node for the control of the row. You don't dispose it.
  final FocusNode focusNode;

  /// Chooses the row as a click does, with Shift, Cmd and Ctrl. Call it when the
  /// row is pressed.
  final VoidCallback press;

  /// Whether several rows are being chosen ([RawListSelection.editing]). Show
  /// then on each row whether it is chosen, as with a circle and a check mark.
  final bool editing;

  /// Makes a widget what a finger or a mouse draws along to choose rows while
  /// [editing]. A press on it still goes to the row.
  ///
  /// Give it to the side of the row where the circle is, wide enough for a
  /// finger: over the rest of the row a finger scrolls. The cards of a
  /// [RawListSelection.grid] need none.
  ///
  /// ```dart
  /// RawListSelectionItem<String>(
  ///   value: 'Lima',
  ///   builder: (context, row) => RawButton(
  ///     focusNode: row.focusNode,
  ///     onPressed: row.press,
  ///     builder: (context, states, _) => Row(
  ///       children: [
  ///         if (row.editing)
  ///           row.handle(
  ///             SizedBox(width: 48, child: Text(row.selected ? '●' : '○')),
  ///           ),
  ///         const Text('Lima'),
  ///       ],
  ///     ),
  ///   ),
  /// )
  /// ```
  final Widget Function(Widget child) handle;
}

/// A row of a [RawListSelection].
///
/// ```dart
/// RawListSelectionItem<String>(
///   value: 'Lima',
///   builder: (context, row) => RawButton(
///     focusNode: row.focusNode,
///     onPressed: row.press,
///     builder: (context, states, _) => const Text('Lima'),
///   ),
/// )
/// ```
///
/// {@category Data display}
class RawListSelectionItem<T extends Object> extends StatefulWidget {
  /// The row of [value].
  const RawListSelectionItem({
    super.key,
    required this.value,
    required this.builder,
  });

  /// The value of the row in [RawListSelection.values]. A row whose value isn't
  /// there can't be chosen by a key.
  final T value;

  /// Builds the row.
  final Widget Function(BuildContext context, RawListSelectionItemDetails row)
  builder;

  /// What the row round [context] was given, for a widget that draws a row of
  /// any list; null outside of one.
  static RawListSelectionItemDetails? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_ItemScope>()?.details;

  @override
  State<RawListSelectionItem<T>> createState() =>
      _RawListSelectionItemState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<T>('value', value));
  }
}

class _RawListSelectionItemState<T extends Object>
    extends State<RawListSelectionItem<T>>
    with AutomaticKeepAliveClientMixin {
  final FocusNode _node = FocusNode(debugLabel: 'RawListSelectionItem');
  _RawListSelectionState<T>? _list;

  // What pointer pressed it; null once a press is through, so a press without
  // one is a key's or a screen reader's.
  PointerDeviceKind? _by;

  // The row with the focus stays built as the list scrolls on, so that the keys
  // go on from it.
  @override
  bool get wantKeepAlive => _node.hasFocus;

  // Whether it has a place in the list; one that is only kept alive has none.
  bool get _laidOut {
    final box = context.findRenderObject();
    for (var at = box; at != null; at = at.parent) {
      if (at.parentData case KeepAliveParentDataMixin(keptAlive: true)) {
        return false;
      }
      if (at is RenderAbstractViewport) break;
    }
    return box != null && box.attached;
  }

  @override
  void initState() {
    super.initState();
    _node.addListener(updateKeepAlive);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final list = context
        .dependOnInheritedWidgetOfExactType<_SelectionScope<T>>()
        ?.state;
    assert(
      list != null,
      'A RawListSelectionItem<$T> belongs in a RawListSelection<$T>.',
    );
    if (list != _list) {
      _list?._remove(this, widget.value);
      _list = list?.._add(this);
    }
  }

  @override
  void didUpdateWidget(RawListSelectionItem<T> old) {
    super.didUpdateWidget(old);
    if (old.value != widget.value) {
      _list
        ?.._remove(this, old.value)
        .._add(this);
    }
  }

  @override
  void dispose() {
    _list?._remove(this, widget.value);
    _node.dispose();
    super.dispose();
  }

  void _press() {
    final by = _by;
    _by = null;
    _list?._press(widget.value, by: by);
  }

  Widget _handle(Widget child) => Listener(
    behavior: HitTestBehavior.translucent,
    onPointerDown: (down) => _list?._handleDown(down, widget.value),
    child: child,
  );

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final scope = context
        .dependOnInheritedWidgetOfExactType<_SelectionScope<T>>();
    final details = RawListSelectionItemDetails(
      selected: scope?.selected.contains(widget.value) ?? false,
      focusNode: _node,
      press: _press,
      editing: scope?.editing ?? false,
      handle: _handle,
    );
    return Listener(
      onPointerDown: (down) {
        _by = down.kind;
        _list?._rowDown(down, widget.value);
      },
      // The press comes right after this, or not at all after a scroll.
      onPointerUp: (_) => scheduleMicrotask(() => _by = null),
      onPointerCancel: (_) => _by = null,
      child: RawRovingFocusItem(
        focusNode: _node,
        selected: scope?.entry == widget.value,
        child: _ItemScope(
          details: details,
          child: widget.builder(context, details),
        ),
      ),
    );
  }
}
