import 'dart:async' show unawaited;
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart'
    show GestureBinding, PointerDeviceKind, kSecondaryMouseButton, kTouchSlop;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart' show SystemChannels;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawPlatformScope;

import 'edge_scroll.dart' show MovedList, SelfScroll;
import 'edit_menu.dart' show GlassEditMenu, GlassEditMenuItem;
import 'fields.dart' show fieldKnobs, markedWash;
import 'glass.dart' show GlassScope;
import 'magnifier.dart' show glassMagnifier;

/// Words on a page that can be marked and copied, across all the texts in [child].
///
/// A finger marks the word it is held on and pulls the knobs at its ends to mark more, with the magnifier and the menu of glass that a field has; a
/// double tap marks a word too, and a tap beside the words ends it. A mouse marks as it is pulled, a word with a double click and a paragraph with a
/// third; Command-C copies, or Control-C where that is the key, and a right click opens the menu. On iOS the menu has Look Up and Search Web too,
/// and Share on an iPhone. Scrolling, the swipes of a list and the taps on buttons and links in it stay as they are.
///
/// Where more is marked than the page shows, the page scrolls on while the finger rests near its edge, or the mouse past it.
///
/// What is marked has a wash of the page's accent ([GlassScope.accentOf]). Put it round the words of one page or one sheet, inside what scrolls or
/// round it. Words that shouldn't be marked go in a [SelectionContainer.disabled], as a picture's caption might.
///
/// ```dart
/// GlassSelectionArea(
///   child: Column(
///     crossAxisAlignment: CrossAxisAlignment.start,
///     children: const [Text('Heather moor'), Text('Six miles, two hours.')],
///   ),
/// )
/// ```
class GlassSelectionArea extends StatefulWidget {
  /// Makes the words in [child] ones to mark.
  const GlassSelectionArea({
    super.key,
    this.onSelectionChanged,
    this.focusNode,
    this.brightness,
    required this.child,
  });

  /// Called with what is marked, and with null once nothing is.
  final ValueChanged<SelectedContent?>? onSelectionChanged;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// Light or dark glass for the menu and the magnifier; null: the platform's.
  final Brightness? brightness;

  /// The page's words, and what else is among them.
  final Widget child;

  @override
  State<GlassSelectionArea> createState() => _GlassSelectionAreaState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        ObjectFlagProperty<ValueChanged<SelectedContent?>?>.has(
          'onSelectionChanged',
          onSelectionChanged,
        ),
      )
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(
        EnumProperty<Brightness>('brightness', brightness, defaultValue: null),
      );
  }
}

class _GlassSelectionAreaState extends State<GlassSelectionArea> {
  final _region = GlobalKey<SelectableRegionState>();
  late final _words = _Words(() => context.findRenderObject(), _marking);
  // The Tab key goes past it: words are no control.
  final _focus = FocusNode(
    debugLabel: 'GlassSelectionArea',
    skipTraversal: true,
  );

  @override
  void dispose() {
    GestureBinding.instance.pointerRouter.removeGlobalRoute(_press);
    _page.dispose();
    _magnifier.hide();
    _seen.dispose();
    _words.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    GestureBinding.instance.pointerRouter.addGlobalRoute(_press);
  }

  // What marks words, on them or on a knob over them, and where it marks to. While it rests near an edge of the page round the words, the page goes
  // on and what comes is marked too.
  PointerDownEvent? _marker;
  SelectionEdgeUpdateEvent? _edge;
  late final _page = SelfScroll(_speed, _markOn);

  void _press(PointerEvent event) {
    switch (event) {
      case PointerDownEvent():
        _marker ??= event;
      case PointerUpEvent() || PointerCancelEvent()
          when event.pointer == _marker?.pointer:
        _marker = _edge = null;
        _within = null;
        _looked = false;
        _page.rest();
    }
  }

  void _marking(SelectionEdgeUpdateEvent edge) {
    if (_marker == null || identical(edge, _edge)) return;
    _edge = edge;
    final at = edge.globalPosition, round = _around();
    _inside = round == null;
    if (_inside && !_looked) {
      _looked = true;
      _within = _look();
    }
    _page.follow(
      round ??
          switch (_within) {
            final list? when list.box.attached && list.whole.contains(at) =>
              list,
            _ => null,
          },
      at,
    );
  }

  // Whether the list is in the area, not the area in the list.
  bool _inside = false;

  // The list in the area that the finger came down on, looked for once for each. Flutter's goes on only past the list's edge, as for a mouse; on a page
  // that fills the screen a finger never comes there.
  MovedList? _within;
  bool _looked = false;

  MovedList? _look() {
    final down = _marker!;
    if (down.kind != PointerDeviceKind.touch) return null;
    MovedList? found;
    void look(RenderObject it) {
      if (it case RenderViewportBase(offset: final ScrollPosition position)) {
        final list = MovedList(position, it);
        if (!list.whole.contains(down.position)) return;
        if (!list.across && list.moves) found = list;
      }
      it.visitChildrenForSemantics(look);
    }

    look(context.findRenderObject()!);
    return found;
  }

  // The list the words are in, or null where they are round it.
  MovedList? _around() {
    var at = context.findAncestorStateOfType<ScrollableState>();
    while (at != null) {
      if (at.context.findRenderObject() case final RenderBox box
          when box.hasSize && at.position.axis == Axis.vertical) {
        final list = MovedList(at.position, box);
        if (list.moves) return list;
      }
      at = at.context.findAncestorStateOfType<ScrollableState>();
    }
    return null;
  }

  // Apple's for a finger, on an iPhone 874 high under a bar that ends at 116 (iOS 27.2): nothing 56 points from the bar or from the screen's foot, 60 a
  // second at 48, 120 at 40, 240 at 30, 360 at 23, 600 at 6, 740 two points over the bar. A knob counts by its line. For a mouse a Mac's: nothing
  // before the edge, and past it as far as the mouse is from it ten times a second.
  double _speed(MovedList list) {
    final at = _edge!.globalPosition.dy, edges = list.edges;
    if (_marker!.kind != PointerDeviceKind.touch) {
      return 10 *
          (math.max(at - edges.bottom, 0) - math.max(edges.top - at, 0));
    }
    final view = View.of(context),
        safe =
            (view.physicalSize.height - view.viewPadding.bottom) /
            view.devicePixelRatio,
        foot = edges.bottom < safe - 1 ? edges.bottom : list.whole.bottom,
        // Ours: a low list leaves half of itself between its ends.
        reach = math.min(
          56.0,
          (foot - edges.top) / 4,
        );
    double by(double far) =>
        810 * math.pow(clampDouble((reach - far) / 62, 0, 1), 1.4).toDouble();
    return by(foot - at) - by(at - edges.top);
  }

  void _markOn(double way) {
    final edge = _edge;
    if (edge == null) return;
    _inside ? _words.dispatchSelectionEvent(edge) : _words.movedOn(way, edge);
    if (_last case final move?) _pulled(move);
  }

  // Flutter shows the magnifier only while a knob is pulled. Apple's is there as well while a finger that was held on a word pulls on from it.
  final _magnifier = MagnifierController();
  final _seen = ValueNotifier(MagnifierInfo.empty);
  // The finger on the words, and whether it has marked some.
  PointerDownEvent? _finger;
  PointerMoveEvent? _last;
  bool _held = false;

  // Where the other button of a mouse was pressed. Flutter tells it once, and the menu may be built again; what isn't asked for it tells for the
  // next menu.
  Offset? _clicked;

  bool _asked = false;

  TextSelectionToolbarAnchors _anchors(SelectableRegionState region) {
    if (_clicked case final at?) {
      if (!_asked) region.contextMenuAnchors;
      _asked = true;
      return TextSelectionToolbarAnchors(primaryAnchor: at);
    }
    final marked = _words.value, seen = marked.startSelectionPoint;
    if (seen != null && marked.endSelectionPoint != null) {
      return region.contextMenuAnchors;
    }
    // A list in the area doesn't tell an end that has gone out of sight, and Flutter asks for both. What is marked goes on to the edge there.
    final one = seen ?? marked.endSelectionPoint,
        on = one?.localPosition.dy ?? 0,
        size = _words.containerSize,
        to = _words.getTransformTo(null);
    Offset at(double y) =>
        MatrixUtils.transformPoint(to, Offset(size.width / 2, y));
    return TextSelectionToolbarAnchors(
      primaryAnchor: at(
        one?.handleType == TextSelectionHandleType.left
            ? on - one!.lineHeight
            : 0,
      ),
      secondaryAnchor: at(
        one?.handleType == TextSelectionHandleType.right ? on : size.height,
      ),
    );
  }

  void _came(PointerDownEvent down) {
    _clicked = down.buttons & kSecondaryMouseButton == 0 ? null : down.position;
    _asked = false;
    if (_finger != null || down.kind != PointerDeviceKind.touch) return;
    _finger = down;
    _held = false;
  }

  void _pulled(PointerMoveEvent move) {
    final down = _finger;
    if (!_held || move.pointer != down?.pointer) return;
    _last = move;
    // The end that goes with the finger.
    final end = _words.value.endSelectionPoint;
    if (end == null) return;
    final to = _words.getTransformTo(null),
        foot = MatrixUtils.transformPoint(to, end.localPosition),
        room = MatrixUtils.transformRect(
          to,
          Offset.zero & _words.containerSize,
        );
    _seen.value = MagnifierInfo(
      globalGesturePosition: move.position,
      caretRect: Rect.fromLTWH(
        foot.dx,
        foot.dy - end.lineHeight,
        0,
        end.lineHeight,
      ),
      fieldBounds: room,
      currentLineBoundaries: room,
    );
    // A finger at rest trembles.
    if (_magnifier.overlayEntry != null ||
        (move.position - down!.position).distance < 2) {
      return;
    }
    final lens = glassMagnifier(widget.brightness)
        .magnifierBuilder(context, _magnifier, _seen);
    if (lens == null) return;
    unawaited(_magnifier.show(context: context, builder: (_) => lens));
  }

  void _left(PointerEvent event) {
    if (event.pointer != _finger?.pointer) return;
    _finger = _last = null;
    _held = false;
    _magnifier.hide();
  }

  void _changed(SelectedContent? now) {
    if (_finger != null && now != null) _held = true;
    widget.onSelectionChanged?.call(now);
  }

  // Where a finger came down beside the words.
  PointerDownEvent? _beside;

  // A tap beside the words, not a scroll that begins there. A mouse's systems keep what is marked.
  void _lifted(PointerUpEvent up) {
    final down = _beside;
    _beside = null;
    if (down == null ||
        down.pointer != up.pointer ||
        (up.position - down.position).distance > kTouchSlop) {
      return;
    }
    _region.currentState
      ?..hideToolbar()
      ..clearSelection();
  }

  // What iOS does with marked words, as in its own texts' menu: Flutter offers it in fields alone. Its Translate isn't open to Flutter. An iPad's
  // share sheet needs a place to point at, which Flutter takes from a field.
  List<ContextMenuButtonItem> _ofSystem(SelectableRegionState region) {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.iOS) return const [];
    final words = _words.getSelectedContent()?.plainText ?? '';
    if (words.trim().isEmpty) return const [];
    final display = View.of(context).display,
        phone = display.size.shortestSide / display.devicePixelRatio < 600;
    return [
      for (final (type, method) in [
        (ContextMenuButtonType.lookUp, 'LookUp.invoke'),
        (ContextMenuButtonType.searchWeb, 'SearchWeb.invoke'),
        if (phone) (ContextMenuButtonType.share, 'Share.invoke'),
      ])
        ContextMenuButtonItem(
          type: type,
          onPressed: () {
            region.hideToolbar(false);
            unawaited(
              SystemChannels.platform.invokeMethod<void>(method, words),
            );
          },
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final accent = GlassScope.accentOf(context);
    final touch = switch (RawPlatformScope.of(context)) {
      TargetPlatform.iOS ||
      TargetPlatform.android ||
      TargetPlatform.fuchsia => true,
      _ => false,
    };
    return TapRegion(
      // Flutter's own for the region's knobs and its menu.
      groupId: SelectableRegion,
      onTapOutside: touch ? (down) => _beside = down : null,
      onTapUpOutside: touch ? _lifted : null,
      child: Listener(
        onPointerDown: _came,
        onPointerMove: _pulled,
        onPointerUp: _left,
        onPointerCancel: _left,
        child: DefaultSelectionStyle.merge(
          selectionColor: markedWash(
            context,
            accent,
            MediaQuery.platformBrightnessOf(context) == Brightness.dark ? 1 : 0,
          ),
          child: SelectableRegion(
            key: _region,
            focusNode: widget.focusNode ?? _focus,
            onSelectionChanged: _changed,
            selectionControls: fieldKnobs(context, accent),
            magnifierConfiguration: glassMagnifier(widget.brightness),
            contextMenuBuilder: (context, region) => GlassEditMenu.region(
              region: region,
              anchors: _anchors(region),
              items: [
                for (final b in [
                  ...region.contextMenuButtonItems,
                  ..._ofSystem(region),
                ])
                  GlassEditMenuItem.button(b),
              ],
              brightness: widget.brightness,
            ),
            child: SelectionContainer(delegate: _words, child: widget.child),
          ),
        ),
      ),
    );
  }
}

// What is marked in one text, and where on the screen its first and its last line are.
typedef _Part = ({String text, Rect start, Rect end});

// The marked words of several texts as one, each text on a line of its own as it is on the page: Flutter's own puts the next one right behind the
// last letter.
class _Words extends StaticSelectionContainerDelegate {
  _Words(this.page, this.marking);

  final RenderObject? Function() page;

  // Told where the words are marked to.
  final ValueChanged<SelectionEdgeUpdateEvent> marking;

  // Where the two ends were last on the screen, by whether it is the second.
  final _ends = <bool, Offset>{};

  @override
  void updateLastSelectionEdgeLocation({
    required Offset globalSelectionEdgeLocation,
    required bool forEnd,
  }) {
    _ends[forEnd] = globalSelectionEdgeLocation;
    super.updateLastSelectionEdgeLocation(
      globalSelectionEdgeLocation: globalSelectionEdgeLocation,
      forEnd: forEnd,
    );
  }

  // What the finger or the mouse does comes here. Flutter tells new texts of the same ends by itself, past this.
  @override
  SelectionResult dispatchSelectionEvent(SelectionEvent event) {
    final result = super.dispatchSelectionEvent(event);
    if (event is SelectionEdgeUpdateEvent) marking(event);
    return result;
  }

  // The page has gone on by [way] under [edge]. The other end went with the page.
  void movedOn(double way, SelectionEdgeUpdateEvent edge) {
    final other = edge.type == SelectionEventType.startEdgeUpdate;
    if (_ends[other] case final was?) {
      updateLastSelectionEdgeLocation(
        globalSelectionEdgeLocation: was - Offset(0, way),
        forEnd: other,
      );
    }
    dispatchSelectionEvent(edge);
  }

  @override
  SelectedContent? getSelectedContent() {
    final parts = <_Part>[];
    _collect(selectables, parts);
    if (parts.isEmpty) return null;
    final all = StringBuffer(parts.first.text);
    List<Rect>? sentences;
    for (var i = 1; i < parts.length; i++) {
      final last = parts[i - 1], next = parts[i];
      // A link in a sentence is a text of its own to Flutter.
      sentences ??= _sentences();
      final together = sentences.any(
        (it) => it.contains(last.end.center) && it.contains(next.start.center),
      );
      if (!together) {
        final high = math.min(last.end.height, next.start.height);
        final level =
            math.min(last.end.bottom, next.start.bottom) -
                math.max(last.end.top, next.start.top) >
            high / 2;
        all.write(level ? ' ' : '\n');
      }
      all.write(next.text);
    }
    return SelectedContent(plainText: all.toString());
  }

  // Where the texts are that have others in them.
  List<Rect> _sentences() {
    final found = <Rect>[];
    void look(RenderObject at) {
      if (at is RenderParagraph && at.hasSize && at.firstChild != null) {
        found.add(
          MatrixUtils.transformRect(
            at.getTransformTo(null),
            Offset.zero & at.size,
          ),
        );
      } else {
        at.visitChildren(look);
      }
    }

    page()?.visitChildren(look);
    return found;
  }

  // What is marked in [from], text by text. A list has a container of its own, in which its texts are.
  static void _collect(List<Selectable> from, List<_Part> into) {
    for (final one in from) {
      if (one case State<SelectionContainer>(
        widget: SelectionContainer(
          delegate: final MultiSelectableSelectionContainerDelegate inner,
        ),
      )) {
        _collect(inner.selectables, into);
      } else if (one.getSelectedContent()?.plainText case final text?
          when text.isNotEmpty) {
        final boxes = one.value.selectionRects, to = one.getTransformTo(null);
        if (boxes.isEmpty) continue;
        into.add((
          text: text,
          start: MatrixUtils.transformRect(to, boxes.first),
          end: MatrixUtils.transformRect(to, boxes.last),
        ));
      }
    }
  }
}
