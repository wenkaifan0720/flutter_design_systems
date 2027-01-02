import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawPlatformScope;

import '../grid/canvas.dart';
import '../grid/dot_origin.dart';
import '../grid/grid.dart';
import '../theme/colors.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

final Win95Bitmap _arrowUp = Win95Bitmap(const [
  '...#...',
  '..###..',
  '.#####.',
  '#######',
]);
final Win95Bitmap _arrowBack = Win95Bitmap(const [
  '...#',
  '..##',
  '.###',
  '####',
  '.###',
  '..##',
  '...#',
]);
final Win95Bitmap _arrowForward = Win95Bitmap(const [
  '#...',
  '##..',
  '###.',
  '####',
  '###.',
  '##..',
  '#...',
]);

/// The width of a bar, in pixels.
const int win95ScrollBarWidth = 16;

/// The least length of a thumb, in pixels.
const int _leastThumb = 8;

/// A scroll bar with a button at each end, for a layout of your own. A
/// [Win95ScrollArea] puts it beside what it scrolls.
///
/// A held button scrolls on. A press on the track scrolls by a page towards the
/// pointer, and the thumb can be dragged; far away from the bar it goes back to
/// where it was. Without anything to scroll the bar is switched off.
///
/// ```dart
/// Row(
///   children: [
///     Expanded(child: ListView(controller: scroll, children: rows)),
///     Win95Scrollbar(controller: scroll),
///   ],
/// )
/// ```
///
/// {@category Containers}
class Win95Scrollbar extends StatefulWidget {
  /// A bar for the scroll view with [controller].
  const Win95Scrollbar({
    super.key,
    required this.controller,
    this.axis = Axis.vertical,
    this.step,
    this.style,
  });

  /// The controller of the scroll view.
  final ScrollController controller;

  /// Whether it scrolls up and down or sideways.
  final Axis axis;

  /// How far a press on a button scrolls; null is 16 pixels. Set it to the
  /// height of a row in a list: the length of the thumb then counts whole rows.
  final double? step;

  /// Its style, over [Win95ThemeData.scrollbarStyle].
  ///
  /// Uses only `backgroundColor`, for the buttons and the thumb, and
  /// `foregroundColor`, for the arrows.
  final Win95Style? style;

  @override
  State<Win95Scrollbar> createState() => _Win95ScrollbarState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<Axis>('axis', axis, defaultValue: Axis.vertical))
      ..add(DoubleProperty('step', step, defaultValue: null))
      ..add(
        DiagnosticsProperty<Win95Style>('style', style, defaultValue: null),
      );
  }
}

// What of a bar is pressed.
enum _Part { back, pageBack, thumb, pageForward, forward }

// Where the parts of a bar are, in pixels from its start.
class _Places {
  const _Places(this.length, this.button, this.thumb, this.thumbLength);

  final int length, button;

  // Where the thumb starts; null when there is nothing to scroll.
  final int? thumb;
  final int thumbLength;

  _Part? partAt(double at) {
    final thumb = this.thumb;
    if (thumb == null || at < 0 || at >= length) return null;
    if (at < button) return _Part.back;
    if (at >= length - button) return _Part.forward;
    if (at < thumb) return _Part.pageBack;
    return at < thumb + thumbLength ? _Part.thumb : _Part.pageForward;
  }
}

class _Win95ScrollbarState extends State<Win95Scrollbar> {
  // As long as a hand needs to let go, then as fast as the eye follows.
  static const Duration _first = Duration(milliseconds: 400),
      _next = Duration(milliseconds: 50);

  // The pressed part, and whether the pointer is over it.
  final ValueNotifier<(_Part, bool)?> _pressed = ValueNotifier(null);
  late Listenable _changes = Listenable.merge([widget.controller, _pressed]);
  Timer? _repeat;
  int? _pointer;
  Offset _at = Offset.zero;
  // Where in the thumb it was taken, in pixels, and the offset at that time.
  double _grip = 0, _from = 0;

  @override
  void didUpdateWidget(Win95Scrollbar old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller) {
      _letGo();
      _changes = Listenable.merge([widget.controller, _pressed]);
    }
  }

  @override
  void dispose() {
    _repeat?.cancel();
    _pressed.dispose();
    super.dispose();
  }

  bool get _isVertical => widget.axis == Axis.vertical;

  ScrollPosition? get _position {
    final controller = widget.controller;
    if (controller.positions.length != 1) return null;
    final position = controller.position;
    return position.hasContentDimensions && position.hasViewportDimension
        ? position
        : null;
  }

  // Whether the offset grows towards the start of the bar.
  bool _isReversed(ScrollPosition position) => switch (position.axisDirection) {
    AxisDirection.down => false,
    AxisDirection.up => true,
    AxisDirection.right => Directionality.of(context) == TextDirection.rtl,
    AxisDirection.left => Directionality.of(context) == TextDirection.ltr,
  };

  _Places _places(int length) {
    final button = math.min(win95ScrollBarWidth, length ~/ 2);
    final track = length - 2 * button;
    final position = _position;
    final range = position == null
        ? 0.0
        : position.maxScrollExtent - position.minScrollExtent;
    if (position == null || range <= 0.01) {
      return _Places(length, button, null, 0);
    }
    final viewport = position.viewportDimension, step = widget.step;
    // A list counts only the rows that can be seen whole.
    final page = step == null || step > viewport
        ? viewport
        : (viewport / step + 0.01).floor() * step;
    final thumb = math.max(
      _leastThumb,
      (track * page / (viewport + range)).round(),
    );
    if (thumb > track) return _Places(length, button, button, 0);
    var share = ((position.pixels - position.minScrollExtent) / range).clamp(
      0.0,
      1.0,
    );
    if (_isReversed(position)) share = 1 - share;
    return _Places(
      length,
      button,
      button + ((track - thumb) * share).round(),
      thumb,
    );
  }

  Size get _size => (context.findRenderObject()! as RenderBox).size;

  int get _length =>
      Win95Grid.of(context).round(_isVertical ? _size.height : _size.width);

  // How far along the bar [at] is, in pixels from its start.
  double _along(Offset at) {
    final unit = Win95Grid.of(context).unit;
    if (_isVertical) return at.dy / unit;
    return (Directionality.of(context) == TextDirection.rtl
            ? _size.width - at.dx
            : at.dx) /
        unit;
  }

  void _down(PointerDownEvent event) {
    if (_pointer != null || event.buttons != kPrimaryButton) return;
    final places = _places(_length);
    final along = _along(event.localPosition);
    final part = places.partAt(along);
    if (part == null) return;
    _pointer = event.pointer;
    _at = event.localPosition;
    _pressed.value = (part, true);
    if (part == _Part.thumb) {
      _grip = along - places.thumb!;
      _from = _position!.pixels;
      return;
    }
    _scroll();
    _repeat = Timer(_first, () {
      _repeat = Timer.periodic(_next, (_) => _scroll());
    });
  }

  void _move(PointerMoveEvent event) {
    if (event.pointer != _pointer) return;
    _at = event.localPosition;
    final part = _pressed.value!.$1;
    if (part == _Part.thumb) {
      _drag();
    } else {
      _pressed.value = (part, _isOver(part));
    }
  }

  // Whether the pointer is over the pressed [part].
  bool _isOver(_Part part) =>
      _size.contains(_at) && _places(_length).partAt(_along(_at)) == part;

  void _up(PointerEvent event) {
    if (event.pointer == _pointer) _letGo();
  }

  void _letGo() {
    _repeat?.cancel();
    _pointer = null;
    _pressed.value = null;
  }

  // Scrolls by a line or a page, unless the pointer has left the button, or the
  // thumb has come to it.
  void _scroll() {
    final part = _pressed.value?.$1, position = _position;
    if (part == null || position == null) return;
    final over = _isOver(part);
    _pressed.value = (part, over);
    if (!over) return;
    final line = widget.step ?? Win95Grid.of(context).size(16);
    final page = math.max(line, position.viewportDimension - line);
    final by = switch (part) {
      _Part.back => -line,
      _Part.pageBack => -page,
      _Part.thumb => 0.0,
      _Part.pageForward => page,
      _Part.forward => line,
    };
    _jump(position, position.pixels + (_isReversed(position) ? -by : by));
  }

  void _drag() {
    final position = _position;
    if (position == null) return;
    final grid = Win95Grid.of(context);
    final size = _size;
    // Beside the bar the thumb follows for three times its width, past its ends
    // for twice.
    final bounds = Offset.zero & size;
    final near = _isVertical
        ? EdgeInsets.symmetric(
            horizontal: size.width * 3,
            vertical: size.width * 2,
          )
        : EdgeInsets.symmetric(
            horizontal: size.height * 2,
            vertical: size.height * 3,
          );
    if (!near.inflateRect(bounds).contains(_at)) {
      _jump(position, _from);
      return;
    }
    final places = _places(_length);
    final room = places.length - 2 * places.button - places.thumbLength;
    if (room <= 0) return;
    var share = ((_along(_at) - _grip - places.button) / room).clamp(0.0, 1.0);
    if (_isReversed(position)) share = 1 - share;
    final range = position.maxScrollExtent - position.minScrollExtent;
    // On whole pixels, so that lines and letters stay sharp.
    final offset = grid.size(grid.round(range * share));
    _jump(position, position.minScrollExtent + offset);
  }

  void _jump(ScrollPosition position, double to) {
    final offset = to.clamp(position.minScrollExtent, position.maxScrollExtent);
    if (offset != position.pixels) position.jumpTo(offset);
  }

  void _draw(Win95Canvas canvas, Win95Colors c, Win95StyleOf look) {
    final vertical = _isVertical;
    final length = vertical ? canvas.height : canvas.width;
    final places = _places(length);
    final pressed = _pressed.value;
    final face = look.backgroundColor ?? c.face;
    Win95Area area(int from, int extent) => vertical
        ? (x: 0, y: from, w: canvas.width, h: extent)
        : (x: from, y: 0, w: extent, h: canvas.height);
    void track(int from, int to, {bool dark = false}) {
      if (to <= from) return;
      final (:x, :y, :w, :h) = area(from, to - from);
      canvas.chequer(
        x,
        y,
        w,
        h,
        switch (dark) {
          false => c.pattern,
          true => c.isDark ? c.darkShadow : win95Opposite(c.light),
        },
        switch (dark) {
          false => face,
          true => c.isDark ? c.shadow : win95Opposite(face),
        },
      );
    }

    void button(_Part part, int from, Win95Bitmap arrow, int x, int y) {
      final at = area(from, places.button);
      final down = pressed == (part, true);
      canvas.rect(at.x, at.y, at.w, at.h, face);
      if (down) {
        canvas.outline(at.x, at.y, at.w, at.h, c.shadow);
      } else {
        canvas.edge(Win95Edge.window, c, area: at);
      }
      if (places.button < win95ScrollBarWidth) return;
      final by = down ? 1 : 0;
      final off = places.thumb == null;
      if (off) {
        canvas.bitmap(
          arrow,
          at.x + x + 1,
          at.y + y + 1,
          c.cut,
          directional: true,
        );
      }
      canvas.bitmap(
        arrow,
        at.x + x + by,
        at.y + y + by,
        off ? c.disabledText : look.foregroundColor ?? c.text,
        directional: true,
      );
    }

    final end = length - places.button;
    if (places.thumb case final thumb? when places.thumbLength > 0) {
      final after = thumb + places.thumbLength;
      track(places.button, thumb, dark: pressed == (_Part.pageBack, true));
      track(after, end, dark: pressed == (_Part.pageForward, true));
      final at = area(thumb, places.thumbLength);
      canvas
        ..rect(at.x, at.y, at.w, at.h, face)
        ..edge(Win95Edge.window, c, area: at);
    } else {
      track(places.button, end);
    }
    if (vertical) {
      button(_Part.back, 0, _arrowUp, 4, 6);
      button(_Part.forward, end, win95ArrowDown, 4, 6);
    } else {
      button(_Part.back, 0, _arrowBack, 5, 4);
      button(_Part.forward, end, _arrowForward, 6, 4);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Win95Theme.of(context);
    final look = Win95StyleOf([widget.style, theme.scrollbarStyle], const {});
    final extent = Win95Grid.of(context).size(win95ScrollBarWidth);
    // A text field keeps the focus while its page is scrolled. The view itself
    // tells a screen reader that it scrolls.
    return TextFieldTapRegion(
      child: ExcludeSemantics(
        child: RawGestureDetector(
          gestures: {
            EagerGestureRecognizer:
                GestureRecognizerFactoryWithHandlers<EagerGestureRecognizer>(
                  EagerGestureRecognizer.new,
                  (_) {},
                ),
          },
          child: Listener(
            behavior: HitTestBehavior.opaque,
            onPointerDown: _down,
            onPointerMove: _move,
            onPointerUp: _up,
            onPointerCancel: _up,
            child: SizedBox(
              width: _isVertical ? extent : null,
              height: _isVertical ? null : extent,
              child: Win95Paint(
                repaint: _changes,
                painter: (canvas) => _draw(canvas, theme.colors, look),
                child: const SizedBox.expand(),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A scroll view with scroll bars beside it, which are there while there is
/// something to scroll.
///
/// A [ListView] or another scroll view in it needs no controller of its own. To
/// scroll sideways too, give [horizontalController] to a second scroll view
/// round the first one.
///
/// ```dart
/// Win95ScrollArea(child: ListView(children: rows))
/// ```
///
/// {@category Containers}
class Win95ScrollArea extends StatefulWidget {
  /// Scroll bars for [child].
  const Win95ScrollArea({
    super.key,
    this.controller,
    this.horizontalController,
    this.alwaysShown = false,
    this.step,
    this.semanticLabel,
    this.style,
    required this.child,
  });

  /// The controller of the scroll view that goes up and down; null gives it one.
  final ScrollController? controller;

  /// The controller of the scroll view that goes sideways; null for none.
  final ScrollController? horizontalController;

  /// Whether the bars stay, switched off, when there is nothing to scroll.
  final bool alwaysShown;

  /// How far a press on a button scrolls up or down ([Win95Scrollbar.step]).
  final double? step;

  /// What screen readers call it; null for no name.
  final String? semanticLabel;

  /// The style of its bars, over [Win95ThemeData.scrollbarStyle].
  ///
  /// Uses only `backgroundColor` and `foregroundColor`.
  final Win95Style? style;

  /// The scroll view.
  final Widget child;

  @override
  State<Win95ScrollArea> createState() => _Win95ScrollAreaState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        FlagProperty('alwaysShown', value: alwaysShown, ifTrue: 'always shown'),
      )
      ..add(DoubleProperty('step', step, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<Win95Style>('style', style, defaultValue: null),
      );
  }
}

class _Changes extends ChangeNotifier {
  void notify() => notifyListeners();
}

class _Win95ScrollAreaState extends State<Win95ScrollArea> {
  ScrollController? _own;

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vertical =
        widget.controller ??
        (_own ??= ScrollController(debugLabel: 'Win95ScrollArea'));
    final name = widget.semanticLabel;
    final frame = Win95ScrollFrame(
      controller: vertical,
      horizontalController: widget.horizontalController,
      alwaysShown: widget.alwaysShown,
      fills: true,
      step: widget.step,
      style: widget.style,
      child: ScrollConfiguration(
        behavior: ScrollConfiguration.of(context).copyWith(
          scrollbars: false,
          overscroll: false,
          physics: switch (RawPlatformScope.of(context)) {
            TargetPlatform.iOS => null,
            _ => const ClampingScrollPhysics(),
          },
        ),
        child: widget.controller != null
            ? widget.child
            : PrimaryScrollController(
                controller: vertical,
                automaticallyInheritForPlatforms: TargetPlatform.values.toSet(),
                child: widget.child,
              ),
      ),
    );
    return name == null
        ? frame
        : Semantics(container: true, label: name, child: frame);
  }
}

/// [child] with the bars that it needs beside it, in the same frame.
class Win95ScrollFrame extends StatefulWidget {
  /// Bars for the scroll views in [child] that have these controllers.
  const Win95ScrollFrame({
    super.key,
    required this.controller,
    this.horizontalController,
    this.alwaysShown = false,
    this.fills = false,
    this.step,
    this.style,
    required this.child,
  });

  /// The controller of the scroll view that goes up and down.
  final ScrollController controller;

  /// The controller of the one that goes sideways; null for none.
  final ScrollController? horizontalController;

  /// Whether the bars stay when there is nothing to scroll.
  final bool alwaysShown;

  /// Whether it takes all the room there is, or as much as [child] does.
  final bool fills;

  /// As [Win95Scrollbar.step].
  final double? step;

  /// As [Win95Scrollbar.style].
  final Win95Style? style;

  /// The scroll views.
  final Widget child;

  @override
  State<Win95ScrollFrame> createState() => _Win95ScrollFrameState();
}

class _Win95ScrollFrameState extends State<Win95ScrollFrame> {
  final _Changes _changes = _Changes();

  @override
  void dispose() {
    _changes.dispose();
    super.dispose();
  }

  Widget _bar(ScrollController controller, Axis axis) => Win95DotOrigin(
    control: context,
    child: Win95Scrollbar(
      controller: controller,
      axis: axis,
      step: axis == Axis.vertical ? widget.step : null,
      style: widget.style,
    ),
  );

  @override
  Widget build(BuildContext context) => _ScrollFrame(
    vertical: widget.controller,
    horizontal: widget.horizontalController,
    alwaysShown: widget.alwaysShown,
    fills: widget.fills,
    thickness: Win95Grid.of(context).size(win95ScrollBarWidth),
    corner: Win95Theme.of(context).colors.face,
    textDirection: Directionality.of(context),
    changes: _changes,
    content: NotificationListener<ScrollMetricsNotification>(
      onNotification: (_) {
        _changes.notify();
        return false;
      },
      child: widget.child,
    ),
    verticalBar: _bar(widget.controller, Axis.vertical),
    horizontalBar: switch (widget.horizontalController) {
      final controller? => _bar(controller, Axis.horizontal),
      null => null,
    },
  );
}

enum _Slot { content, verticalBar, horizontalBar }

// Lays out the content, looks whether it scrolls, and lays it out again with
// room for the bars that it needs, all in one frame.
class _ScrollFrame
    extends SlottedMultiChildRenderObjectWidget<_Slot, RenderBox> {
  const _ScrollFrame({
    required this.vertical,
    required this.horizontal,
    required this.alwaysShown,
    required this.fills,
    required this.thickness,
    required this.corner,
    required this.textDirection,
    required this.changes,
    required this.content,
    required this.verticalBar,
    required this.horizontalBar,
  });

  final ScrollController vertical;
  final ScrollController? horizontal;
  final bool alwaysShown, fills;
  final double thickness;
  final Color corner;
  final TextDirection textDirection;
  final Listenable changes;
  final Widget content, verticalBar;
  final Widget? horizontalBar;

  @override
  Iterable<_Slot> get slots => _Slot.values;

  @override
  Widget? childForSlot(_Slot slot) => switch (slot) {
    _Slot.content => content,
    _Slot.verticalBar => verticalBar,
    _Slot.horizontalBar => horizontalBar,
  };

  @override
  _RenderScrollFrame createRenderObject(BuildContext context) =>
      _RenderScrollFrame(this);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderScrollFrame renderObject,
  ) => renderObject.frame = this;
}

class _RenderScrollFrame extends RenderBox
    with SlottedContainerRenderObjectMixin<_Slot, RenderBox> {
  _RenderScrollFrame(this._frame);

  _ScrollFrame _frame;
  set frame(_ScrollFrame value) {
    if (attached && value.changes != _frame.changes) {
      _frame.changes.removeListener(markNeedsLayout);
      value.changes.addListener(markNeedsLayout);
    }
    _frame = value;
    markNeedsLayout();
  }

  // Which bars are shown.
  bool _down = false, _across = false;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _frame.changes.addListener(markNeedsLayout);
  }

  @override
  void detach() {
    _frame.changes.removeListener(markNeedsLayout);
    super.detach();
  }

  // Whether there is more to see than [room] more would show.
  static bool _scrolls(ScrollController? controller, [double room = 0]) {
    if (controller == null || controller.positions.length != 1) return false;
    final position = controller.position;
    return position.hasContentDimensions &&
        position.maxScrollExtent - position.minScrollExtent > room + 0.01;
  }

  RenderBox get _content => childForSlot(_Slot.content)!;

  @override
  double computeMinIntrinsicWidth(double height) =>
      _frame.fills ? 0 : _content.getMinIntrinsicWidth(height);

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _frame.fills ? 0 : _content.getMaxIntrinsicWidth(height);

  @override
  double computeMinIntrinsicHeight(double width) =>
      _frame.fills ? 0 : _content.getMinIntrinsicHeight(width);

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _frame.fills ? 0 : _content.getMaxIntrinsicHeight(width);

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) =>
      _frame.fills ? null : _content.getDistanceToActualBaseline(baseline);

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _frame.fills ? constraints.biggest : _content.getDryLayout(constraints);

  @override
  void performLayout() {
    final fills = _frame.fills;
    assert(
      !fills || constraints.hasBoundedWidth && constraints.hasBoundedHeight,
      'A Win95ScrollArea needs a width and a height.',
    );
    final box = fills ? BoxConstraints.tight(constraints.biggest) : constraints;
    final always = _frame.alwaysShown;
    final content = _content;
    Size bars() =>
        Size(_down ? _frame.thickness : 0, _across ? _frame.thickness : 0);
    void lay() {
      final taken = bars();
      content.layout(
        box.deflate(EdgeInsets.only(right: taken.width, bottom: taken.height)),
        parentUsesSize: !fills,
      );
    }

    if (always) {
      _down = true;
      _across = _frame.horizontal != null;
      lay();
    } else {
      // First with the bars of the last time, which are mostly right.
      lay();
      // Two bars can need each other alone: each takes the other's room.
      if (_down &&
          _across &&
          !_scrolls(_frame.vertical, _frame.thickness) &&
          !_scrolls(_frame.horizontal, _frame.thickness)) {
        _down = _across = false;
        lay();
      }
      for (var turn = 0; turn < 3; turn++) {
        final down = _scrolls(_frame.vertical),
            across = _scrolls(_frame.horizontal);
        if (down == _down && across == _across) break;
        // After the first turn a bar only comes, so that it ends.
        _down = down || turn > 0 && _down;
        _across = across || turn > 0 && _across;
        lay();
      }
    }
    size = fills
        ? box.biggest
        : box.constrain(content.size + bars().bottomRight(Offset.zero));
    final thickness = _frame.thickness;
    final rtl = _frame.textDirection == TextDirection.rtl;
    final width = size.width - (_down ? thickness : 0),
        height = size.height - (_across ? thickness : 0);
    void place(_Slot slot, Offset at, Size? box) {
      final child = childForSlot(slot);
      if (child == null) return;
      if (box != null) child.layout(BoxConstraints.tight(box));
      (child.parentData! as BoxParentData).offset = at;
    }

    place(_Slot.content, Offset(rtl && _down ? thickness : 0, 0), null);
    place(
      _Slot.verticalBar,
      Offset(rtl ? 0 : width, 0),
      _down ? Size(thickness, height) : Size.zero,
    );
    place(
      _Slot.horizontalBar,
      Offset(rtl && _down ? thickness : 0, height),
      _across ? Size(width, thickness) : Size.zero,
    );
    // The thumb may be another one with the same bar.
    markNeedsPaint();
  }

  Iterable<RenderBox> get _shown => [
    childForSlot(_Slot.content)!,
    if (_down) childForSlot(_Slot.verticalBar)!,
    if (_across) childForSlot(_Slot.horizontalBar)!,
  ];

  static Offset _offsetOf(RenderBox child) =>
      (child.parentData! as BoxParentData).offset;

  @override
  void paint(PaintingContext context, Offset offset) {
    for (final child in _shown) {
      context.paintChild(child, offset + _offsetOf(child));
    }
    if (_down && _across) {
      final thickness = _frame.thickness;
      final left = _frame.textDirection == TextDirection.rtl
          ? 0.0
          : size.width - thickness;
      context.canvas.drawRect(
        offset + Offset(left, size.height - thickness) & Size.square(thickness),
        Paint()
          ..color = _frame.corner
          ..isAntiAlias = false,
      );
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    for (final child in _shown.toList().reversed) {
      final hit = result.addWithPaintOffset(
        offset: _offsetOf(child),
        position: position,
        hitTest: (result, at) => child.hitTest(result, position: at),
      );
      if (hit) return true;
    }
    return false;
  }

  @override
  void visitChildrenForSemantics(RenderObjectVisitor visitor) =>
      _shown.forEach(visitor);
}
