import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../paint/canvas.dart';
import '../paint/gel.dart';
import '../paint/gels.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'window.dart';

/// The thickness of a scroll bar.
const double _thickness = 15;

// The room before its trough, and that of the arrows after it.
const double _start = 6, _arrows = 31;

// The line between the bars and the corner at their ends.
const Color _cornerLine = Color(0xFFD8D8D8),
    _darkCornerLine = Color(0xFF0C0C0E);

// The least length of a thumb.
const double _leastThumb = 20;

/// A scroll bar with its two arrows together at the end, for a layout of your
/// own. A [MacOsXScrollArea] puts it beside what it scrolls.
///
/// A held arrow scrolls on. A press beside the thumb scrolls by a page towards
/// the pointer, and the thumb can be dragged.
///
/// ```dart
/// Row(
///   children: [
///     Expanded(child: ListView(controller: scroll, children: rows)),
///     MacOsXScrollbar(controller: scroll),
///   ],
/// )
/// ```
///
/// {@category Containers}
class MacOsXScrollbar extends StatefulWidget {
  /// A bar for the scroll view with [controller].
  const MacOsXScrollbar({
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

  /// How far a press on an arrow scrolls; null is 16 pixels. Set it to the height
  /// of a row in a list.
  final double? step;

  /// Its style, over [MacOsXThemeData.scrollbarStyle].
  ///
  /// Uses only `foregroundColor`, for the arrows.
  final MacOsXStyle? style;

  @override
  State<MacOsXScrollbar> createState() => _MacOsXScrollbarState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<Axis>('axis', axis, defaultValue: Axis.vertical))
      ..add(DoubleProperty('step', step, defaultValue: null))
      ..add(
        DiagnosticsProperty<MacOsXStyle>('style', style, defaultValue: null),
      );
  }
}

// What of a bar is pressed.
enum _Part { back, pageBack, thumb, pageForward, forward }

// Where the parts of a bar are, from its start.
class _Places {
  const _Places(this.length, this.thumb, this.thumbLength);

  final double length;

  // Where the thumb starts; null when there is nothing to scroll.
  final double? thumb;
  final double thumbLength;

  // Whether there is room for the arrows.
  bool get hasArrows => length >= _start + _arrows + _leastThumb;

  // Where the trough ends.
  double get end => math.max(length - (hasArrows ? _arrows : _start), _start);

  _Part? partAt(double at) {
    final thumb = this.thumb;
    if (thumb == null || at < 0 || at >= length) return null;
    if (hasArrows && at >= length - _arrows) {
      return at < length - 17 ? _Part.back : _Part.forward;
    }
    if (at < thumb) return _Part.pageBack;
    return at < thumb + thumbLength ? _Part.thumb : _Part.pageForward;
  }
}

class _MacOsXScrollbarState extends State<MacOsXScrollbar> {
  // As long as a hand needs to let go, then ten times a second.
  static const Duration _first = Duration(milliseconds: 500),
      _next = Duration(milliseconds: 100);

  // The pressed part, and whether the pointer is over it.
  final ValueNotifier<(_Part, bool)?> _pressed = ValueNotifier(null);
  late Listenable _changes = Listenable.merge([widget.controller, _pressed]);
  Timer? _repeat;
  int? _pointer;
  Offset _at = Offset.zero;
  // Where in the thumb it was taken.
  double _grip = 0;

  @override
  void didUpdateWidget(MacOsXScrollbar old) {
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

  _Places _places(double length) {
    final position = _position;
    final range = position == null
        ? 0.0
        : position.maxScrollExtent - position.minScrollExtent;
    final empty = _Places(length, null, 0);
    // The trough goes on a little at the end of the thumb.
    final trough = empty.end - _start - 1;
    if (position == null || range <= 0.01 || trough < _leastThumb) return empty;
    final viewport = position.viewportDimension;
    final thumb = math.max(
      _leastThumb,
      (trough * viewport / (viewport + range)).roundToDouble(),
    );
    var share = ((position.pixels - position.minScrollExtent) / range).clamp(
      0.0,
      1.0,
    );
    if (_isReversed(position)) share = 1 - share;
    return _Places(length, _start + (trough - thumb) * share, thumb);
  }

  RenderBox get _box => context.findRenderObject()! as RenderBox;

  Size get _size => _box.size;

  // The window it is in.
  MacOsXFrameState? _window;

  // What the grip at the corner of its window takes of its end.
  double get _taken {
    final grip = _window?.gripIn(_box), bar = Offset.zero & _size;
    if (grip == null || !grip.deflate(1).overlaps(bar)) return 0;
    final taken = _isVertical
        ? bar.bottom - grip.top
        : Directionality.of(context) == TextDirection.rtl
        ? grip.right
        : bar.right - grip.left;
    return math.max(0, taken.roundToDouble());
  }

  double get _length => (_isVertical ? _size.height : _size.width) - _taken;

  // How far along the bar [at] is, from its start.
  double _along(Offset at) => _isVertical
      ? at.dy
      : Directionality.of(context) == TextDirection.rtl
      ? _size.width - at.dx
      : at.dx;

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
      return;
    }
    _scroll();
    _repeat = Timer(_first, () {
      _scroll();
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
    final line = widget.step ?? 16;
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
    final places = _places(_length);
    final room = places.end - _start - 1 - places.thumbLength;
    if (room <= 0) return;
    var share = ((_along(_at) - _grip - _start) / room).clamp(0.0, 1.0);
    if (_isReversed(position)) share = 1 - share;
    final range = position.maxScrollExtent - position.minScrollExtent;
    // On whole pixels, so that lines and letters stay sharp.
    final ratio = MediaQuery.devicePixelRatioOf(context);
    final offset = (range * share * ratio).round() / ratio;
    _jump(position, position.minScrollExtent + offset);
  }

  void _jump(ScrollPosition position, double to) {
    final offset = to.clamp(position.minScrollExtent, position.maxScrollExtent);
    if (offset != position.pixels) position.jumpTo(offset);
  }

  // Draws the bar from left to right.
  void _draw(MacOsXCanvas canvas, Color arrow, Color corner) {
    final taken = _taken;
    final places = _places(canvas.size.width - taken);
    final _Places(:length, :thumb, :end) = places;
    final pressed = _pressed.value;
    void line(double x, {bool isPressed = false}) => canvas.shade(
      x,
      0,
      1,
      _thickness,
      isPressed ? MacOsXGels.arrowsLinePressed : MacOsXGels.arrowsLine,
    );

    if (taken > 0) {
      canvas
        ..rect(
          length,
          0,
          taken,
          _thickness,
          canvas.either(_cornerLine, _darkCornerLine),
        )
        ..rect(length + 1, 1, taken - 1, _thickness - 1, corner);
    }
    // With nothing to scroll there is the groove alone.
    if (thumb == null) {
      canvas.shade(0, 0, length, _thickness, MacOsXGels.groove);
      return;
    }
    canvas.shade(0, 0, length, _thickness, MacOsXGels.arrows);
    final back = pressed == (_Part.back, true);
    final forward = pressed == (_Part.forward, true);
    if (back || forward) {
      canvas.shade(
        back ? length - 40 : length - 16,
        0,
        back ? 23 : 15,
        _thickness,
        MacOsXGels.arrowsPressed,
      );
    }
    canvas.gel(
      _start,
      0,
      end - _start,
      _thickness,
      const MacOsXGelLook(MacOsXGels.trough),
    );
    line(0);
    line(length - 1, isPressed: forward);
    canvas.gel(
      thumb,
      1,
      places.thumbLength,
      13,
      const MacOsXGelLook(MacOsXGels.thumb),
    );
    if (!places.hasArrows) return;
    line(length - 17, isPressed: back || forward);
    void triangle(double from, double to, {required bool isPressed}) =>
        canvas.fill(
          Path()
            ..moveTo(to, 7.5)
            ..lineTo(from, 4)
            ..lineTo(from, 11)
            ..close(),
          isPressed
              ? canvas.either(const Color(0xFF080808), const Color(0xFFFFFFFF))
              : arrow,
        );
    triangle(length - 22, length - 27.8, isPressed: back);
    triangle(length - 11, length - 5.3, isPressed: forward);
  }

  @override
  Widget build(BuildContext context) {
    _window = context.findAncestorStateOfType<MacOsXFrameState>();
    final theme = MacOsXTheme.of(context);
    final corner = theme.colors.field;
    final arrow =
        RawStyleOf([
          widget.style,
          theme.scrollbarStyle,
        ], const {}).foregroundColor ??
        (theme.colors.isDark
            ? const Color(0xFFD6D7DB)
            : const Color(0xFF424242));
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
              width: _isVertical ? _thickness : null,
              height: _isVertical ? null : _thickness,
              child: ClipRect(
                child: MacOsXPaint(
                  repaint: _changes,
                  painter: (canvas) => _isVertical
                      ? canvas.transposed(
                          (canvas) => _draw(canvas, arrow, corner),
                        )
                      : _draw(canvas, arrow, corner),
                  child: const SizedBox.expand(),
                ),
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
/// MacOsXScrollArea(child: ListView(children: rows))
/// ```
///
/// {@category Containers}
class MacOsXScrollArea extends StatefulWidget {
  /// Scroll bars for [child].
  const MacOsXScrollArea({
    super.key,
    this.controller,
    this.horizontalController,
    this.alwaysShown = false,
    this.step,
    this.style,
    required this.child,
  });

  /// The controller of the scroll view that goes up and down; null gives it one.
  final ScrollController? controller;

  /// The controller of the scroll view that goes sideways; null for none.
  final ScrollController? horizontalController;

  /// Whether the bars stay, as an empty groove, when there is nothing to scroll.
  final bool alwaysShown;

  /// How far a press on an arrow scrolls up or down ([MacOsXScrollbar.step]).
  final double? step;

  /// The style of its bars, over [MacOsXThemeData.scrollbarStyle].
  ///
  /// Uses only `foregroundColor`, for the arrows.
  final MacOsXStyle? style;

  /// The scroll view.
  final Widget child;

  @override
  State<MacOsXScrollArea> createState() => _MacOsXScrollAreaState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        FlagProperty('alwaysShown', value: alwaysShown, ifTrue: 'always shown'),
      )
      ..add(DoubleProperty('step', step, defaultValue: null))
      ..add(
        DiagnosticsProperty<MacOsXStyle>('style', style, defaultValue: null),
      );
  }
}

class _Changes extends ChangeNotifier {
  void notify() => notifyListeners();
}

class _MacOsXScrollAreaState extends State<MacOsXScrollArea> {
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
        (_own ??= ScrollController(debugLabel: 'MacOsXScrollArea'));
    return MacOsXScrollFrame(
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
          physics: switch (defaultTargetPlatform) {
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
  }
}

/// [child] with the bars that it needs beside it, in the same frame.
class MacOsXScrollFrame extends StatefulWidget {
  /// Bars for the scroll views in [child] that have these controllers.
  const MacOsXScrollFrame({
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

  /// As [MacOsXScrollbar.step].
  final double? step;

  /// As [MacOsXScrollbar.style].
  final MacOsXStyle? style;

  /// The scroll views.
  final Widget child;

  @override
  State<MacOsXScrollFrame> createState() => _MacOsXScrollFrameState();
}

class _MacOsXScrollFrameState extends State<MacOsXScrollFrame> {
  final _Changes _changes = _Changes();

  @override
  void dispose() {
    _changes.dispose();
    super.dispose();
  }

  Widget _bar(ScrollController controller, Axis axis) => MacOsXScrollbar(
    controller: controller,
    axis: axis,
    step: axis == Axis.vertical ? widget.step : null,
    style: widget.style,
  );

  @override
  Widget build(BuildContext context) => _ScrollFrame(
    vertical: widget.controller,
    horizontal: widget.horizontalController,
    alwaysShown: widget.alwaysShown,
    fills: widget.fills,
    thickness: _thickness,
    corner: MacOsXTheme.of(context).colors.field,
    cornerLine: MacOsXTheme.of(context).colors.isDark
        ? _darkCornerLine
        : _cornerLine,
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
    required this.cornerLine,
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
  final Color corner, cornerLine;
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
      'A MacOsXScrollArea needs a width and a height.',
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
      final corner =
          offset + Offset(left, size.height - thickness) &
          Size.square(thickness);
      final paint = Paint()..isAntiAlias = false;
      context.canvas
        ..drawRect(corner, paint..color = _frame.cornerLine)
        ..drawRect(
          Rect.fromLTRB(
            corner.left + (left == 0 ? 0 : 1),
            corner.top + 1,
            corner.right - (left == 0 ? 1 : 0),
            corner.bottom,
          ),
          paint..color = _frame.corner,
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
