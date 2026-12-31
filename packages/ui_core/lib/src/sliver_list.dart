import 'dart:math' as math;

import 'package:flutter/foundation.dart'
    show mapEquals, precisionErrorTolerance;
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'internal/list_index_lists.dart';
import 'list_index.dart' show RawListIndex;

/// A list of rows of any height in a [CustomScrollView] that can be left and
/// entered anywhere without the rows in between being built.
///
/// Flutter's [SliverList] builds every row that it is scrolled past, so that a
/// jump over a thousand of them takes seconds. This one keeps the height it had
/// when it was last on the screen, or a guess from the rows seen so far, and
/// starts with the rows that show. When the real heights are known, it moves
/// the scroll offset along, and what is on the screen stays where it is.
///
/// ```dart
/// CustomScrollView(
///   slivers: [
///     RawSliverList(
///       delegate: SliverChildBuilderDelegate(
///         (context, i) => Text('Row $i'),
///         childCount: 5000,
///       ),
///     ),
///   ],
/// )
/// ```
///
/// It only goes down, in the direction of [AxisDirection.down]. The delegate
/// has to know how many rows there are.
///
/// {@category Data display}
class RawSliverList extends SliverMultiBoxAdaptorWidget {
  /// Creates it.
  const RawSliverList({
    super.key,
    required super.delegate,
    this.indexLabels = const {},
  });

  /// The label of each section in the [RawListIndex] around, by the row it
  /// begins with: `{0: 'A', 12: 'B'}`, or `{0: 'A'}` for a list that is one
  /// section.
  final Map<int, String> indexLabels;

  @override
  SliverMultiBoxAdaptorElement createElement() =>
      SliverMultiBoxAdaptorElement(this, replaceMovedChildren: true);

  @override
  RenderRawSliverList createRenderObject(BuildContext context) =>
      RenderRawSliverList(childManager: context as SliverMultiBoxAdaptorElement)
        ..join(context, indexLabels);

  @override
  void updateRenderObject(
    BuildContext context,
    RenderRawSliverList renderObject,
  ) => renderObject.join(context, indexLabels);
}

/// Where a [RenderRawSliverList] begins when it is laid out anew.
enum _Begin { start, end }

/// The render object of a [RawSliverList], for a list that draws something of
/// its own round the rows.
///
/// {@category Data display}
class RenderRawSliverList extends RenderSliverMultiBoxAdaptor {
  /// Creates it.
  RenderRawSliverList({required super.childManager});

  ListIndexLists? _index;

  /// See [RawSliverList.indexLabels].
  Map<int, String> get indexLabels => _labels;
  Map<int, String> _labels = const {};

  /// Has the [RawListIndex] around [context] show the sections of this list,
  /// [labels] as in [RawSliverList.indexLabels]. The widget calls it whenever
  /// it creates or updates this object.
  void join(BuildContext context, Map<int, String> labels) {
    final index = context
        .dependOnInheritedWidgetOfExactType<ListIndexScope>()
        ?.lists;
    final others = !mapEquals(labels, _labels);
    _labels = labels;
    // With none of its rows built nothing else tells that there are more.
    if (geometry != null && childManager.childCount != _count) {
      markNeedsLayout();
    }
    if (!identical(index, _index)) {
      if (attached) _index?.remove(this);
      _index = index;
      if (attached) index?.add(this);
    } else if (others) {
      index?.changed();
    }
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _index?.add(this);
  }

  @override
  void detach() {
    _index?.remove(this);
    super.detach();
  }

  // The height it last had or was guessed to have, and for how many rows.
  double? _extent;
  int _count = 0;

  // The rows measured so far.
  double _sum = 0;
  int _seen = 0;
  double get _each => _seen == 0 ? 44 : _sum / _seen;

  // Whether the rows that are there are to be dropped, and where to begin then.
  bool _anew = false;
  _Begin? _begin;
  (int, double)? _held;

  /// How far under its top the row [index] begins: exactly for a row on the
  /// screen, else a guess.
  double offsetOf(int index) {
    for (var row = firstChild; row != null; row = childAfter(row)) {
      if (indexOf(row) == index) return childScrollOffset(row) ?? 0;
    }
    return index * _each;
  }

  /// Begins anew at the next layout, for a jump of the scroll view: with the
  /// row [index] where [offsetOf] says; or, as a list that lies before the place
  /// that is jumped to, with its last row at the end it has now; or, with
  /// [after], with its first.
  void land({int? index, bool after = false}) {
    _anew = true;
    _held = index == null ? null : (index, offsetOf(index));
    _begin = after ? _Begin.start : _Begin.end;
    markNeedsLayout();
  }

  /// The jump is over.
  void landed() {
    _held = null;
    _begin = null;
  }

  static SliverMultiBoxAdaptorParentData _data(RenderBox row) =>
      row.parentData! as SliverMultiBoxAdaptorParentData;

  RenderBox _measured(RenderBox row) {
    _sum += paintExtentOf(row);
    _seen++;
    return row;
  }

  // The row after [row], laid out; null after the last.
  RenderBox? _after(RenderBox row, BoxConstraints room) {
    final next = childAfter(row);
    if (next != null && indexOf(next) == indexOf(row) + 1) {
      return next..layout(room, parentUsesSize: true);
    }
    final made = insertAndLayoutChild(room, after: row, parentUsesSize: true);
    return made == null ? null : _measured(made);
  }

  void _empty(double extent) {
    collectGarbage(childCount, 0);
    geometry = extent == 0
        ? SliverGeometry.zero
        : SliverGeometry(scrollExtent: extent, maxPaintExtent: extent);
    childManager.didFinishLayout();
  }

  @override
  void performLayout() {
    childManager
      ..didStartLayout()
      ..setDidUnderflow(false);
    final constraints = this.constraints,
        room = constraints.asBoxConstraints(),
        count = childManager.childCount,
        from = constraints.scrollOffset + constraints.cacheOrigin,
        to = from + constraints.remainingCacheExtent;
    if (count == 0) {
      _extent = null;
      _count = 0;
      return _empty(0);
    }
    var extent = _extent ?? count * _each;
    if (_extent != null && count != _count) {
      final more = (count - _count) * _each;
      final passed = constraints.scrollOffset >= extent;
      extent = math.max(0, extent + more);
      if (passed) {
        // Rows that came or went above the screen move nothing on it.
        geometry = SliverGeometry(scrollOffsetCorrection: extent - _extent!);
        _extent = extent;
        _count = count;
        return;
      }
    }
    _extent = extent;
    _count = count;
    if (_anew) {
      _anew = false;
      collectGarbage(childCount, 0);
    }
    // Scrolled past, or not reached.
    if (from >= extent || constraints.remainingCacheExtent <= 0) {
      return _empty(extent);
    }

    // Rows whose place isn't known, as others were put in between.
    var lost = 0;
    for (
      var row = firstChild;
      row != null && childScrollOffset(row) == null;
      row = childAfter(row)
    ) {
      lost++;
    }
    collectGarbage(lost, 0);
    // Rows that are so far away that it is less to begin anew.
    if (firstChild case final first?) {
      var end = childScrollOffset(first)!;
      for (RenderBox? row = first; row != null; row = childAfter(row)) {
        if (!row.hasSize || childScrollOffset(row) == null) break;
        end = childScrollOffset(row)! + paintExtentOf(row);
      }
      final far = constraints.viewportMainAxisExtent;
      if (childScrollOffset(first)! > to + far || end < from - far) {
        collectGarbage(childCount, 0);
      }
    }

    if (firstChild == null) {
      final (index, at) = switch (_held) {
        final held? => held,
        _ when _begin == _Begin.end && to >= extent => (count - 1, null),
        _ when _begin == _Begin.start || from <= 0 => (0, 0.0),
        _ when to >= extent => (count - 1, null),
        _ => (
          math.min(count - 1, from ~/ _each),
          math.min(count - 1, from ~/ _each) * _each,
        ),
      };
      if (!addInitialChild(index: index, layoutOffset: at ?? 0)) {
        return _empty(0);
      }
      _measured(firstChild!..layout(room, parentUsesSize: true));
      if (at == null) {
        _data(firstChild!).layoutOffset = extent - paintExtentOf(firstChild!);
      }
    } else {
      firstChild!.layout(room, parentUsesSize: true);
    }

    while (childScrollOffset(firstChild!)! > from && indexOf(firstChild!) > 0) {
      final under = childScrollOffset(firstChild!)!,
          row = insertAndLayoutLeadingChild(room, parentUsesSize: true);
      if (row == null) break;
      _measured(row);
      _data(row).layoutOffset = under - paintExtentOf(row);
    }

    // The rows before the first were guessed. Now that it is seen, or that
    // there is no room for them, all rows move to their place, and the scroll
    // offset with them.
    final first = indexOf(firstChild!), at = childScrollOffset(firstChild!)!;
    final off = first == 0
        ? -at
        : at <= 0
        ? first * _each - at
        : 0.0;
    if (off.abs() > precisionErrorTolerance) {
      for (var row = firstChild; row != null; row = childAfter(row)) {
        final data = _data(row);
        if (data.layoutOffset case final at?) data.layoutOffset = at + off;
      }
      _extent = extent + off;
      geometry = SliverGeometry(scrollOffsetCorrection: off);
      return;
    }

    var row = firstChild!,
        end = childScrollOffset(row)! + paintExtentOf(row),
        before = 0;
    while (end < to) {
      if (end < from) before++;
      final next = _after(row, room);
      if (next == null) break;
      _data(next).layoutOffset = end;
      end += paintExtentOf(next);
      row = next;
    }
    final left = count - 1 - indexOf(row);
    var after = 0;
    for (var next = childAfter(row); next != null; next = childAfter(next)) {
      after++;
    }
    collectGarbage(math.min(before, childCount - after - 1), after);

    final now = end + left * _each;
    _extent = now;
    if (constraints.scrollOffset >= extent &&
        (now - extent).abs() > precisionErrorTolerance) {
      // It is above the screen as a whole and higher or lower than it was:
      // what follows stays where it is.
      geometry = SliverGeometry(scrollOffsetCorrection: now - extent);
      return;
    }
    extent = now;
    final start = childScrollOffset(firstChild!)!,
        shown = calculatePaintOffset(constraints, from: start, to: end);
    geometry = SliverGeometry(
      scrollExtent: extent,
      paintExtent: shown,
      cacheExtent: calculateCacheOffset(constraints, from: start, to: end),
      maxPaintExtent: extent,
      hasVisualOverflow:
          end > constraints.scrollOffset + constraints.remainingPaintExtent ||
          constraints.scrollOffset > 0,
    );
    if (left == 0) childManager.setDidUnderflow(true);
    childManager.didFinishLayout();
  }
}
