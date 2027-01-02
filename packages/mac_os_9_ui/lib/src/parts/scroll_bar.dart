import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawPlatformScope;

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/colors.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'window_scope.dart';

/// The thickness of a scroll bar, in pixels. Its arrows are as long.
const int macOs9BarWidth = 16;

// The least length of a thumb with its two lines, in pixels.
const int _leastThumb = 17;

/// A scroll bar with both arrows at its end, for a layout of your own. A
/// [MacOs9ScrollArea] puts it beside what it scrolls.
///
/// A held arrow scrolls on. A press on the track scrolls by a page towards the
/// pointer, and the thumb can be dragged; far away from the bar it goes back to
/// where it was. Without anything to scroll the bar is empty.
///
/// ```dart
/// Row(
///   children: [
///     Expanded(child: ListView(controller: scroll, children: rows)),
///     MacOs9Scrollbar(controller: scroll),
///   ],
/// )
/// ```
///
/// {@category Containers}
class MacOs9Scrollbar extends StatefulWidget {
  /// A bar for the scroll view with [controller].
  const MacOs9Scrollbar({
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

  /// How far a press on an arrow scrolls; null is 16 pixels. Set it to the
  /// height of a row in a list.
  final double? step;

  /// Its style, over [MacOs9ThemeData.scrollbarStyle].
  ///
  /// Uses only `backgroundColor`, for the thumb, and `foregroundColor`, for the
  /// arrows.
  final MacOs9Style? style;

  @override
  State<MacOs9Scrollbar> createState() => _MacOs9ScrollbarState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<Axis>('axis', axis, defaultValue: Axis.vertical))
      ..add(DoubleProperty('step', step, defaultValue: null))
      ..add(
        DiagnosticsProperty<MacOs9Style>('style', style, defaultValue: null),
      );
  }
}

// What of a bar is pressed.
enum _Part { pageBack, thumb, pageForward, back, forward }

// Where the parts of a bar are, in pixels from its start. Neighbours share the
// line between them.
class _Places {
  const _Places(this.length, this.thumb, this.thumbLength);

  final int length;

  // Where the thumb starts; null when there is nothing to scroll.
  final int? thumb;
  final int thumbLength;

  // Whether there is room for the arrows.
  bool get hasArrows => length >= 3 * macOs9BarWidth;

  // Where the first arrow starts.
  int get back => hasArrows ? length - 2 * macOs9BarWidth + 1 : length - 1;

  int get forward => length - macOs9BarWidth;

  // The thumb goes from here to there.
  int get track => back + 1;

  _Part? partAt(double at) {
    final thumb = this.thumb;
    if (thumb == null || at < 0 || at >= length) return null;
    if (at < thumb) return _Part.pageBack;
    if (at < thumb + thumbLength) return _Part.thumb;
    if (at <= back) return _Part.pageForward;
    return at < forward ? _Part.back : _Part.forward;
  }
}

class _MacOs9ScrollbarState extends State<MacOs9Scrollbar> {
  // A pause after the first step, then as fast as the eye follows.
  static const Duration _first = Duration(milliseconds: 250),
      _next = Duration(milliseconds: 33);

  // How far beside the bar the thumb still follows, in pixels.
  static const int _near = 108;

  // The pressed part, and whether the pointer is over it.
  final ValueNotifier<(_Part, bool)?> _pressed = ValueNotifier(null);
  late Listenable _changes = Listenable.merge([widget.controller, _pressed]);
  Timer? _repeat;
  int? _pointer;
  Offset _at = Offset.zero;
  // Where in the thumb it was taken, in pixels, and the offset at that time.
  double _grip = 0, _from = 0;

  @override
  void didUpdateWidget(MacOs9Scrollbar old) {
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
    final position = _position;
    final range = position == null
        ? 0.0
        : position.maxScrollExtent - position.minScrollExtent;
    if (position == null || range <= 0.01) return _Places(length, null, 0);
    final track = _Places(length, null, 0).track;
    final view = position.viewportDimension;
    final thumb = math.max(
      _leastThumb,
      (track * view / (view + range)).floor(),
    );
    // Without room for a thumb only the arrows scroll.
    if (thumb > track) return _Places(length, 0, 0);
    var share = ((position.pixels - position.minScrollExtent) / range).clamp(
      0.0,
      1.0,
    );
    if (_isReversed(position)) share = 1 - share;
    return _Places(length, ((track - thumb) * share).round(), thumb);
  }

  Size get _size => (context.findRenderObject()! as RenderBox).size;

  int get _length =>
      MacOs9Grid.of(context).round(_isVertical ? _size.height : _size.width);

  // How far along the bar [at] is, in pixels from its start.
  double _along(Offset at) {
    final unit = MacOs9Grid.of(context).unit;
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

  // Scrolls by a line or a page, unless the pointer has left the arrow, or the
  // thumb has come to it.
  void _scroll() {
    final part = _pressed.value?.$1, position = _position;
    if (part == null || position == null) return;
    final over = _isOver(part);
    _pressed.value = (part, over);
    if (!over) return;
    final line = widget.step ?? MacOs9Grid.of(context).size(16);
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
    final grid = MacOs9Grid.of(context);
    final near = (Offset.zero & _size).inflate(grid.size(_near));
    if (!near.contains(_at)) {
      _jump(position, _from);
      return;
    }
    final places = _places(_length);
    final room = places.track - places.thumbLength;
    if (room <= 0) return;
    var share = ((_along(_at) - _grip) / room).clamp(0.0, 1.0);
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

  void _draw(
    MacOs9Canvas canvas,
    MacOs9Colors c,
    MacOs9StyleOf look, {
    required bool isActive,
  }) {
    if (canvas.width == 0 || canvas.height == 0) return;
    final s = c.shades, a = c.accent;
    final vertical = _isVertical;
    final places = _places(vertical ? canvas.height : canvas.width);
    final pressed = _pressed.value;
    // [x] and [w] are across the bar, [y] and [h] along it: a bar that goes
    // sideways is the same one with the two exchanged.
    void rect(int x, int y, int w, int h, Color color) => vertical
        ? canvas.rect(x, y, w, h, color)
        : canvas.rect(y, x, h, w, color);
    const across = macOs9BarWidth;
    void frame(int y, int h, Color color) {
      rect(0, y, across, h, isActive ? s[0] : s[5]);
      rect(1, y + 1, across - 2, h - 2, color);
    }

    void track(int from, int to) {
      final h = to - from - 1;
      if (h <= 0) return;
      final y = from + 1;
      rect(1, y, 13, h, s[7]);
      rect(2, y + 1, 11, h - 1, s[8]);
      rect(3, y + 2, 10, h - 2, s[10]);
      rect(13, y + 1, 1, h - 1, s[11]);
      rect(14, y, 1, h, s[12]);
    }

    void arrow(_Part part, int y) {
      final dark = pressed == (part, true);
      frame(y, across, dark ? s[7] : c.face);
      final light = dark ? s[5] : s[15], shade = dark ? s[9] : s[11];
      rect(1, y + 1, 13, 1, light);
      rect(1, y + 1, 1, 13, light);
      rect(2, y + 14, 13, 1, shade);
      rect(14, y + 2, 1, 13, shade);
      final ink = look.foregroundColor ?? c.text;
      for (var row = 0; row < 4; row++) {
        final half = part == _Part.back ? row + 1 : 4 - row;
        rect(8 - half, y + 6 + row, 2 * half, 1, ink);
      }
    }

    final length = places.length;
    final thumb = places.thumb;
    if (thumb == null || !isActive) {
      frame(0, length, c.page);
      return;
    }
    frame(0, length, s[10]);
    final end = thumb + places.thumbLength;
    if (places.thumbLength == 0) {
      track(0, places.back);
    } else {
      track(0, thumb);
      track(end - 1, places.back);
      final held = pressed?.$1 == _Part.thumb;
      final face = look.backgroundColor ?? (held ? a.dark : a.base);
      frame(thumb, places.thumbLength, face);
      final y = thumb + 1, h = places.thumbLength - 2;
      final light = held ? a.base : a.light, shade = held ? a.deep : a.dark;
      rect(1, y, 13, 1, light);
      rect(1, y, 1, h - 1, light);
      rect(1, y, 1, 1, held || c.isDark ? a.light : s[14]);
      rect(14, y, 1, 1, held ? a.dark : a.base);
      rect(1, y + h - 1, 1, 1, held ? a.dark : a.base);
      rect(2, y + h - 1, 13, 1, shade);
      rect(14, y + 1, 1, h - 2, shade);
      // Four ridges in its middle.
      final first = y + (h - 8) ~/ 2;
      for (var ridge = first; ridge < first + 8; ridge += 2) {
        rect(4, ridge, 1, 1, held || c.isDark ? a.light : s[14]);
        rect(5, ridge, 6, 1, light);
        rect(5, ridge + 1, 7, 1, held ? a.deepest : a.deep);
      }
    }
    if (places.hasArrows) {
      arrow(_Part.back, places.back);
      arrow(_Part.forward, places.forward);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = MacOs9Theme.of(context);
    final look = MacOs9StyleOf([widget.style, theme.scrollbarStyle], const {});
    final isActive = MacOs9WindowScope.isActiveOf(context);
    final extent = MacOs9Grid.of(context).size(macOs9BarWidth);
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
              child: MacOs9Paint(
                repaint: _changes,
                painter: (canvas) =>
                    _draw(canvas, theme.colors, look, isActive: isActive),
                child: const SizedBox.expand(),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The scroll views in [child], without bars of their own.
Widget macOs9WithoutBars(BuildContext context, Widget child) =>
    ScrollConfiguration(
      behavior: ScrollConfiguration.of(context).copyWith(
        scrollbars: false,
        overscroll: false,
        // At its end a page stands still, except on iOS, where it gives.
        physics: switch (RawPlatformScope.of(context)) {
          TargetPlatform.iOS => null,
          _ => const ClampingScrollPhysics(),
        },
      ),
      child: child,
    );

/// A scroll view with scroll bars beside it. They stay there, empty, when there
/// is nothing to scroll.
///
/// A [ListView] or another scroll view in it needs no controller of its own. To
/// scroll sideways too, give [horizontalController] to a second scroll view
/// round the first one.
///
/// ```dart
/// MacOs9ScrollArea(child: ListView(children: rows))
/// ```
///
/// {@category Containers}
class MacOs9ScrollArea extends StatefulWidget {
  /// Scroll bars for [child].
  const MacOs9ScrollArea({
    super.key,
    this.controller,
    this.horizontalController,
    this.alwaysShown = true,
    this.step,
    this.semanticLabel,
    this.style,
    required this.child,
  });

  /// The controller of the scroll view that goes up and down; null gives it one.
  final ScrollController? controller;

  /// The controller of the scroll view that goes sideways; null for none.
  final ScrollController? horizontalController;

  /// Whether the bars stay, empty, when there is nothing to scroll. With a
  /// finger they never do.
  final bool alwaysShown;

  /// How far a press on an arrow scrolls up or down ([MacOs9Scrollbar.step]).
  final double? step;

  /// What screen readers call it; null for no name.
  final String? semanticLabel;

  /// The style of its bars, over [MacOs9ThemeData.scrollbarStyle].
  ///
  /// Uses only `backgroundColor` and `foregroundColor`.
  final MacOs9Style? style;

  /// The scroll view.
  final Widget child;

  @override
  State<MacOs9ScrollArea> createState() => _MacOs9ScrollAreaState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        FlagProperty(
          'alwaysShown',
          value: alwaysShown,
          ifFalse: 'shown when needed',
        ),
      )
      ..add(DoubleProperty('step', step, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<MacOs9Style>('style', style, defaultValue: null),
      );
  }
}

class _Changes extends ChangeNotifier {
  void notify() => notifyListeners();
}

class _MacOs9ScrollAreaState extends State<MacOs9ScrollArea> {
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
        (_own ??= ScrollController(debugLabel: 'MacOs9ScrollArea'));
    final frame = MacOs9ScrollFrame(
      controller: vertical,
      horizontalController: widget.horizontalController,
      alwaysShown: widget.alwaysShown,
      fills: true,
      step: widget.step,
      style: widget.style,
      child: macOs9WithoutBars(
        context,
        widget.controller != null
            ? widget.child
            : PrimaryScrollController(
                controller: vertical,
                automaticallyInheritForPlatforms: TargetPlatform.values.toSet(),
                child: widget.child,
              ),
      ),
    );
    final name = widget.semanticLabel;
    return name == null
        ? frame
        : Semantics(container: true, label: name, child: frame);
  }
}

/// [child] with the bars that it needs beside it, in the same frame.
class MacOs9ScrollFrame extends StatefulWidget {
  /// Bars for the scroll views in [child] that have these controllers.
  const MacOs9ScrollFrame({
    super.key,
    required this.controller,
    this.horizontalController,
    this.alwaysShown = false,
    this.fills = false,
    this.step,
    this.style,
    this.above = 0,
    this.aboveBar,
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

  /// As [MacOs9Scrollbar.step].
  final double? step;

  /// As [MacOs9Scrollbar.style].
  final MacOs9Style? style;

  /// How far below the top the bar at the side begins, such as under the head of
  /// a table.
  final double above;

  /// What is over that bar.
  final Widget? aboveBar;

  /// The scroll views.
  final Widget child;

  @override
  State<MacOs9ScrollFrame> createState() => _MacOs9ScrollFrameState();
}

class _MacOs9ScrollFrameState extends State<MacOs9ScrollFrame> {
  final _Changes _changes = _Changes();

  @override
  void dispose() {
    _changes.dispose();
    super.dispose();
  }

  Widget _bar(ScrollController controller, Axis axis) => MacOs9Scrollbar(
    controller: controller,
    axis: axis,
    step: axis == Axis.vertical ? widget.step : null,
    style: widget.style,
  );

  @override
  Widget build(BuildContext context) => _ScrollFrame(
    vertical: widget.controller,
    horizontal: widget.horizontalController,
    alwaysShown: widget.alwaysShown && !MacOs9Theme.isTouched(context),
    fills: widget.fills,
    above: widget.above,
    thickness: MacOs9Grid.of(context).size(macOs9BarWidth),
    corner: MacOs9Theme.of(context).colors.face,
    growBox: MacOs9WindowScope.hasGrowBoxOf(context)
        ? MacOs9Grid.of(context).size(macOs9BarWidth - 1)
        : 0,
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
    aboveBar: widget.aboveBar,
    horizontalBar: switch (widget.horizontalController) {
      final controller? => _bar(controller, Axis.horizontal),
      null => null,
    },
  );
}

enum _Slot { content, aboveBar, verticalBar, horizontalBar }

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
    required this.growBox,
    required this.textDirection,
    required this.changes,
    required this.content,
    required this.verticalBar,
    required this.aboveBar,
    required this.above,
    required this.horizontalBar,
  });

  final ScrollController vertical;
  final ScrollController? horizontal;
  final bool alwaysShown, fills;
  final double thickness;
  final Color corner;

  // The room for the box of a window's corner.
  final double growBox;
  final TextDirection textDirection;
  final Listenable changes;
  final double above;
  final Widget content, verticalBar;
  final Widget? aboveBar, horizontalBar;

  @override
  Iterable<_Slot> get slots => _Slot.values;

  @override
  Widget? childForSlot(_Slot slot) => switch (slot) {
    _Slot.content => content,
    _Slot.verticalBar => verticalBar,
    _Slot.aboveBar => aboveBar,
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
      'A MacOs9ScrollArea needs a width and a height.',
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
    final above = _frame.above;
    place(
      _Slot.aboveBar,
      Offset(rtl ? 0 : width, 0),
      _down ? Size(thickness, above) : Size.zero,
    );
    place(
      _Slot.verticalBar,
      Offset(rtl ? 0 : width, above),
      _down
          ? Size(
              thickness,
              math.max(0, height - above - (_across ? 0 : _frame.growBox)),
            )
          : Size.zero,
    );
    place(
      _Slot.horizontalBar,
      Offset(rtl && _down ? thickness : 0, height),
      _across
          ? Size(math.max(0, _down ? width : width - _frame.growBox), thickness)
          : Size.zero,
    );
    // The thumb may be another one with the same bar.
    markNeedsPaint();
  }

  Iterable<RenderBox> get _shown => [
    childForSlot(_Slot.content)!,
    if (_down) ...[
      ?childForSlot(_Slot.aboveBar),
      childForSlot(_Slot.verticalBar)!,
    ],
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
