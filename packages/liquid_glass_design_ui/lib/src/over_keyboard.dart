import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart'
    show GestureBinding, PointerPanZoomStartEvent, PointerSignalEvent;
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'under_keyboard.dart' show KeyboardRoom;

// How much further than its own end each list scrolls now, so that its last row can be over the keyboard.
final _further = Expando<double>('further, over the keyboard');
final _lists = <Element>{};

// What stays between the keyboard and a last row that has room under it of its own, as Flutter leaves it under a field.
const _under = 20.0;

/// How much further than its end [list], a [Scrollable], scrolls while an on-screen keyboard covers its foot, as [lookAtFoot] last saw it. Not
/// exported.
double furtherOf(Element? list) => list == null ? 0 : _further[list] ?? 0;

/// Sees how much the keyboard covers of [list], less the room that the page has left at its foot by itself. Not while anything is laid out. Not
/// exported.
double lookAtFoot(Element? list) {
  if (list == null) return 0;
  final more = list.mounted ? _hidden(list) : 0.0;
  if (more > 0) {
    _lists.add(list);
    return _further[list] = more;
  }
  if (_lists.remove(list)) _further[list] = null;
  return 0;
}

double _hidden(Element list) {
  final top = _keyboardTop(list);
  final box = list.findRenderObject();
  if (top == null || box is! RenderBox || !box.hasSize) return 0;
  final covered =
      box.localToGlobal(Offset(0, box.size.height), ancestor: top.$1).dy -
      top.$2;
  return covered <= 0 ? 0 : math.max(0, covered - _ownRoom(box));
}

// The box of the screen and where in it the keyboard begins, as it is told at [context]; null without one. A page or a sheet that ends at the
// keyboard itself tells what is on it of none.
(RenderBox, double)? _keyboardTop(BuildContext context) {
  final high =
      context
          .getInheritedWidgetOfExactType<MediaQuery>()
          ?.data
          .viewInsets
          .bottom ??
      0;
  if (high <= 0) return null;
  final screen = context.findAncestorRenderObjectOfType<_RenderOver>();
  // Glass that fills only a part of the screen can't tell where the keyboard is on it, and one that only a part of the page is told of, as a
  // drawn one in a phone's frame, doesn't cover the screen's foot.
  return screen == null ||
          !screen.hasSize ||
          screen.keyboard <= 0 ||
          (screen.size.height - screen.whole).abs() > 1
      ? null
      : (screen, screen.size.height - math.min(high, screen.keyboard));
}

RenderObject? _viewportIn(RenderObject box) {
  RenderObject? found;
  void look(RenderObject child) {
    if (found != null) return;
    child is RenderAbstractViewport ? found = child : child.visitChildren(look);
  }

  box.visitChildren(look);
  return found;
}

// How far [list] has scrolled since it was laid out: where its rows are is known only as of then.
double _sinceLaid(ScrollableState list) =>
    switch (_viewportIn(list.context.findRenderObject()!)) {
      RenderViewportBase(firstChild: RenderSliver(:final constraints))
          when constraints.growthDirection == GrowthDirection.forward =>
        math.max(0, list.position.pixels) - constraints.scrollOffset,
      _ => 0,
    };

// The room under the last row of what scrolls in [box]: its padding there, but for what stays over the keyboard, and what a short page leaves.
double _ownRoom(RenderBox box) {
  final double end, padding;
  switch (_viewportIn(box)) {
    case RenderViewportBase(
      :final RenderSliver lastChild,
      axisDirection: AxisDirection.down,
    ):
      end =
          lastChild.constraints.precedingScrollExtent +
          (lastChild.geometry?.scrollExtent ?? 0);
      padding = lastChild is RenderSliverEdgeInsetsPadding
          ? lastChild.resolvedPadding?.bottom ?? 0
          : 0;
    case final RenderBox viewport:
      RenderBox? child;
      viewport.visitChildren((only) => child = only as RenderBox);
      end = child?.size.height ?? 0;
      padding = switch (child) {
        RenderPadding(:final padding, :final textDirection) =>
          padding.resolve(textDirection).bottom,
        _ => 0,
      };
    // One that begins at its foot has its newest row there.
    case _:
      return double.infinity;
  }
  return math.max(0, box.size.height - end) + math.max(0, padding - _under);
}

/// Brings the field that is typed in over an on-screen keyboard where that covers it, by scrolling the list it is in, as Apple's pages do; and
/// has every list on [child] with glass's scrolling go on until its last row is over the keyboard. What the app has left of room there by itself
/// counts. Not exported.
class OverKeyboard extends StatefulWidget {
  /// Round all pages of an app.
  const OverKeyboard({super.key, required this.child});

  /// The pages.
  final Widget child;

  @override
  State<OverKeyboard> createState() => _OverKeyboardState();
}

class _OverKeyboardState extends State<OverKeyboard> {
  // How long after the keyboard has come further the field is seen to: a sheet goes on up for it for a while, and has less room for its rows
  // only then.
  static const _settles = Duration(seconds: 1);

  double _high = 0;
  // Until when; null while nothing is seen to.
  Duration? _until;
  // Where a list is on its way to, in a browser.
  static (ScrollPosition, double)? _going;

  void _follow(Duration now) {
    final until = _until;
    if (until == null) return;
    if (!mounted || now > until) return _stop();
    _reveal(Duration.zero, Curves.easeOut);
    _revealOnSheet();
    SchedulerBinding.instance.addPostFrameCallback(
      _follow,
      debugLabel: 'OverKeyboard',
    );
  }

  // The list of a sheet ends at the keyboard itself. Flutter brings a caret over its end as the keyboard comes further, which is before the sheet
  // is at rest.
  static void _revealOnSheet() {
    final field = FocusManager.instance.primaryFocus?.context
        ?.findAncestorStateOfType<EditableTextState>();
    final list = field == null
        ? null
        : Scrollable.maybeOf(field.context, axis: Axis.vertical);
    final sheet = list?.context.findAncestorRenderObjectOfType<KeyboardRoom>();
    if (field == null || list == null || sheet == null || sheet.under == 0) {
      return;
    }
    final words = field.renderEditable,
        at = field.textEditingValue.selection,
        position = list.position,
        viewport = RenderAbstractViewport.maybeOf(words);
    if (viewport == null ||
        !words.hasSize ||
        !at.isValid ||
        !position.physics.allowImplicitScrolling ||
        position.axisDirection != AxisDirection.down) {
      return;
    }
    final to = math.min(
      viewport
          .getOffsetToReveal(
            words,
            1,
            rect: field.widget.scrollPadding.inflateRect(
              words.getLocalRectForCaret(at.extent),
            ),
          )
          .offset,
      position.maxScrollExtent,
    );
    if (to > position.pixels) {
      _go(position, to, Duration.zero, Curves.easeOut);
    }
  }

  // A finger, a wheel and a trackpad scroll where they like.
  void _touched(PointerEvent event) {
    if (event is PointerDownEvent ||
        event is PointerSignalEvent ||
        event is PointerPanZoomStartEvent) {
      _stop();
    }
  }

  void _stop() {
    if (_until == null) return;
    _until = null;
    GestureBinding.instance.pointerRouter.removeGlobalRoute(_touched);
  }

  @override
  void dispose() {
    _stop();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final high = MediaQuery.viewInsetsOf(context).bottom, was = _high;
    if (high == was) return;
    _high = high;
    SchedulerBinding.instance.addPostFrameCallback((now) {
      if (!mounted) return;
      if (high < was) {
        _stop();
        [..._lists].forEach(_back);
        return;
      }
      final follows = _until != null;
      _until = now + _settles;
      if (follows) return;
      GestureBinding.instance.pointerRouter.addGlobalRoute(_touched);
      _follow(now);
    }, debugLabel: 'OverKeyboard');
  }

  // As the keyboard goes, a list that stood past its end goes back to that.
  static void _back(Element list) {
    if (!list.mounted) {
      lookAtFoot(list);
      return;
    }
    final position =
            ((list as StatefulElement).state as ScrollableState).position,
        end = _lookAt(list, position);
    void settle() {
      final last = position.maxScrollExtent + end;
      if (list.mounted && position.hasPixels && position.pixels > last) {
        _go(position, last, Duration.zero, Curves.easeOut);
      }
    }

    if (!position.isScrollingNotifier.value) return settle();
    late final VoidCallback rested;
    rested = () {
      position.isScrollingNotifier.removeListener(rested);
      scheduleMicrotask(settle);
    };
    position.isScrollingNotifier.addListener(rested);
  }

  // How much further [list] goes now. One that had nothing to scroll may have by now, or no longer: whether a finger can take it is settled as it
  // is laid out.
  static double _lookAt(Element list, ScrollPosition position) {
    if (!_asks(position)) return 0;
    final was = furtherOf(list), further = lookAtFoot(list);
    if ((was > 0) != (further > 0)) {
      position.correctBy(0);
      _viewportIn(list.findRenderObject()!)?.markNeedsLayout();
    }
    return further;
  }

  // A phone moves its keyboard from frame to frame, and the page goes with it at once. A browser says only where it ends.
  static void _go(
    ScrollPosition position,
    double to,
    Duration time,
    Curve curve,
  ) {
    if (time == Duration.zero && !kIsWeb) return position.jumpTo(to);
    // On its way there already.
    if (_going case (final list, final end)
        when list == position &&
            (end - to).abs() < .5 &&
            position.isScrollingNotifier.value) {
      return;
    }
    _going = (position, to);
    unawaited(
      position
          .animateTo(
            to,
            duration: time == Duration.zero
                ? const Duration(milliseconds: 250)
                : time,
            curve: curve,
          )
          .whenComplete(() {
            if (_going?.$1 == position && _going?.$2 == to) _going = null;
          }),
    );
  }

  // Scrolls what the field typed in lies in, the innermost first, until its caret is over the keyboard.
  void _reveal(Duration time, Curve curve) {
    final focused = FocusManager.instance.primaryFocus?.context;
    if (focused == null || !focused.mounted) return;
    final field = focused.findAncestorStateOfType<EditableTextState>();
    final top = field == null ? null : _keyboardTop(field.context);
    if (top == null || top.$1 != context.findRenderObject()) return;
    final words = field!.renderEditable, at = field.textEditingValue.selection;
    if (!words.hasSize || !at.isValid) return;
    final caret = words
        .getLocalRectForCaret(at.extent)
        .bottom
        .clamp(0.0, words.size.height);
    var past =
        words.localToGlobal(Offset(0, caret), ancestor: top.$1).dy +
        field.widget.scrollPadding.bottom -
        top.$2;
    // Those on this screen: where that is drawn in a page, as a phone in its frame, the page round it stays.
    final lists = [
      for (
        var list = Scrollable.maybeOf(field.context, axis: Axis.vertical);
        list != null &&
            list.context.findAncestorRenderObjectOfType<_RenderOver>() ==
                top.$1;
        list = Scrollable.maybeOf(list.context, axis: Axis.vertical)
      )
        list,
    ];
    for (final list in lists) {
      past -= _sinceLaid(list);
    }
    for (final list in lists) {
      final position = list.position;
      if (!position.physics.allowImplicitScrolling ||
          position.axisDirection != AxisDirection.down) {
        continue;
      }
      final further = _lookAt(list.context as Element, position),
          to = math.min(
            position.pixels + past,
            position.maxScrollExtent + further,
          );
      if (past <= 0 || to <= position.pixels) continue;
      past -= to - position.pixels;
      _go(position, to, time, curve);
    }
  }

  @override
  Widget build(BuildContext context) => _Over(
    reveal: _reveal,
    whole: MediaQuery.heightOf(context),
    keyboard: MediaQuery.viewInsetsOf(context).bottom,
    child: widget.child,
  );
}

// Whether [position]'s list has glass's scrolling, which knows that it goes further.
bool _asks(ScrollPosition position) {
  for (ScrollPhysics? p = position.physics; p != null; p = p.parent) {
    if (p is GoesFurther) return true;
  }
  return false;
}

/// Physics that ask [furtherOf] where their list ends. Not exported.
abstract interface class GoesFurther {}

class _Over extends SingleChildRenderObjectWidget {
  const _Over({
    required this.reveal,
    required this.whole,
    required this.keyboard,
    super.child,
  });

  final void Function(Duration time, Curve curve) reveal;
  final double whole, keyboard;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderOver(reveal, whole, keyboard);

  @override
  void updateRenderObject(BuildContext context, _RenderOver renderObject) =>
      renderObject
        ..reveal = reveal
        ..whole = whole
        ..keyboard = keyboard;
}

class _RenderOver extends RenderProxyBox {
  _RenderOver(this.reveal, this.whole, this.keyboard);

  void Function(Duration time, Curve curve) reveal;

  // How high the screen is, and how much of it the keyboard covers.
  double whole, keyboard;

  // A field asks for it as it gets the focus and as it is typed in. The lists it is in have done what they know of by now; they don't know of
  // the keyboard.
  @override
  void showOnScreen({
    RenderObject? descendant,
    Rect? rect,
    Duration duration = Duration.zero,
    Curve curve = Curves.ease,
  }) {
    reveal(duration, curve);
    super.showOnScreen(
      descendant: descendant,
      rect: rect,
      duration: duration,
      curve: curve,
    );
  }
}
