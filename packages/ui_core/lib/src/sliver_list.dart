import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart'
    show
        clampDouble,
        describeIdentity,
        listEquals,
        mapEquals,
        precisionErrorTolerance;
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'contents.dart';
import 'internal/bars_over.dart';
import 'internal/contents_headings.dart';
import 'internal/going.dart';
import 'internal/list_index_lists.dart';
import 'list_index.dart' show RawListIndex;
import 'motion.dart';
import 'scroll_padding.dart' show RawScrollPadding;

/// A list of rows of any height in a [CustomScrollView] that goes to a row by
/// its index, with a [RawListController]. Flutter's [SliverList] would build
/// every row in between, which takes seconds for a thousand.
///
/// ```dart
/// CustomScrollView(
///   slivers: [
///     RawSliverList.builder(
///       controller: rows,
///       itemCount: 5000,
///       itemBuilder: (context, index) => Text('Row $index'),
///     ),
///   ],
/// )
/// ```
///
/// What is read stays where it is when a row above it gets higher, and also when
/// rows come or go there, if they have keys and the delegate has a
/// `findChildIndexCallback`. The delegate has to know how many rows there are.
///
/// In tabs give the scroll view a [PageStorageKey]: a tab that comes back then
/// shows the rows that were read.
///
/// {@category Data display}
class RawSliverList extends SliverMultiBoxAdaptorWidget {
  /// Creates a list with the rows of [delegate].
  const RawSliverList({
    super.key,
    required super.delegate,
    this.controller,
    this.indexLabels = const {},
    this.headings = const {},
  });

  /// Creates a list of [itemCount] rows that are built as they come into sight,
  /// as [SliverList.builder] does.
  ///
  /// [findChildIndexCallback] says at which index the row with a key is now, so
  /// that rows that come in above don't move what is read.
  RawSliverList.builder({
    super.key,
    required int itemCount,
    required NullableIndexedWidgetBuilder itemBuilder,
    ChildIndexGetter? findChildIndexCallback,
    this.controller,
    this.indexLabels = const {},
    this.headings = const {},
  }) : super(
         delegate: SliverChildBuilderDelegate(
           itemBuilder,
           findChildIndexCallback: findChildIndexCallback,
           childCount: itemCount,
         ),
       );

  /// Goes to a row, and knows which rows are in sight.
  final RawListController? controller;

  /// The label of each section in the [RawListIndex] around, by the row it
  /// begins with: `{0: 'A', 12: 'B'}`, or `{0: 'A'}` for a list that is one
  /// section.
  final Map<int, String> indexLabels;

  /// The headings of the page in this list, for the [RawContents] around, by the
  /// row that each is: `{0: RawContentsEntry('Install')}`.
  ///
  /// Rows are built as they come into sight, so they can't be found before. A
  /// [RawContentsHeading] inside a row isn't needed, and does nothing.
  final Map<int, RawContentsEntry> headings;

  static final _marked = Expando<SliverChildDelegate>();

  @override
  SliverChildDelegate get delegate => headings.isEmpty
      ? super.delegate
      : _marked[this] ??= markHeadings(super.delegate, headings);

  @override
  SliverMultiBoxAdaptorElement createElement() =>
      SliverMultiBoxAdaptorElement(this, replaceMovedChildren: true);

  @override
  RenderRawSliverList createRenderObject(BuildContext context) =>
      RenderRawSliverList(childManager: context as SliverMultiBoxAdaptorElement)
        ..controller = controller
        ..join(context, indexLabels)
        ..joinContents(context, headings);

  @override
  void updateRenderObject(
    BuildContext context,
    RenderRawSliverList renderObject,
  ) => renderObject
    ..controller = controller
    ..join(context, indexLabels)
    ..joinContents(context, headings);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<RawListController>(
        'controller',
        controller,
        defaultValue: null,
      ),
    );
  }
}

/// Goes to a row of a [RawSliverList] by its index, and knows which rows are in
/// sight.
///
/// A chat that opens at the first unread message, as `rows` is a
/// `RawListController(initialIndex: firstUnread)`, and has a button as long as
/// there are more below:
///
/// ```dart
/// Column(
///   children: [
///     Expanded(
///       child: CustomScrollView(
///         slivers: [
///           RawSliverList.builder(
///             controller: rows,
///             itemCount: messages.length,
///             itemBuilder: (context, index) => Text(messages[index]),
///           ),
///         ],
///       ),
///     ),
///     ListenableBuilder(
///       listenable: rows,
///       builder: (context, _) => (rows.lastVisible ?? 0) < messages.length - 1
///           ? GestureDetector(
///               onTap: () => rows.show(messages.length - 1),
///               child: const Text('Newest'),
///             )
///           : const SizedBox.shrink(),
///     ),
///   ],
/// )
/// ```
///
/// It tells its listeners when [firstVisible] or [lastVisible] changes. It is
/// for one list, and works beside the [ScrollController] of the scroll view.
/// Keep it in a state, and dispose it.
///
/// {@category Scrolling}
class RawListController extends ChangeNotifier {
  /// Creates one for a list that opens with the row [initialIndex] at
  /// [initialAlignment], as in [show]. A scroll view that has kept its place, with
  /// a [PageStorageKey], opens there instead.
  RawListController({this.initialIndex = 0, this.initialAlignment = 0})
    : assert(initialIndex >= 0),
      _wish = initialIndex == 0 && initialAlignment == 0
          ? null
          : (index: initialIndex, alignment: initialAlignment, isFirst: true);

  /// The row that the list opens with.
  final int initialIndex;

  /// Where that row stands then, as in [show].
  final double initialAlignment;

  // Where to go as soon as there is a list that is laid out.
  ({int index, double alignment, bool isFirst})? _wish;

  RenderRawSliverList? _list;

  /// The first row that is in sight, if only in part; null if none is. Rows
  /// under a bar that a [RawScrollPadding] tells of aren't in sight.
  int? get firstVisible => _visible?.$1;

  /// The last row that is in sight, if only in part; null if none is.
  int? get lastVisible => _visible?.$2;

  (int, int)? _visible;

  /// Scrolls to the row [index]; a row behind the last is the last.
  ///
  /// A row that is already in sight stays where it is, and any other goes to the
  /// top, under the bars of the page. With an [alignment] it goes there in any
  /// case: 0 is the top or the side where reading begins, and 1 the bottom, also
  /// in a list that is reversed. Before the list is built, this says where it
  /// opens.
  ///
  /// With a [duration] it moves there, unless Reduce Motion is on. The future
  /// completes when it is there, or when someone has touched the list on its way.
  Future<void> show(
    int index, {
    double? alignment,
    Duration duration = Duration.zero,
    Curve curve = Curves.ease,
  }) {
    assert(index >= 0);
    final list = _list;
    if (list != null && list._isLaidOut) {
      return list.show(
        index,
        alignment: alignment,
        duration: duration,
        curve: curve,
      );
    }
    _wish = (index: index, alignment: alignment ?? 0, isFirst: false);
    return _nextFrame();
  }

  static Future<void> _nextFrame() {
    final done = Completer<void>();
    SchedulerBinding.instance
      ..addPostFrameCallback((_) => done.complete())
      ..ensureVisualUpdate();
    return done.future;
  }

  // The rows of the list were laid out: what is in sight is known after the
  // frame, when all else is too.
  bool _waits = false;
  bool _isDisposed = false;
  void _laidOut() {
    if (_waits) return;
    _waits = true;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _waits = false;
      if (_isDisposed) return;
      final now = _list?._rowsInSight();
      if (now == _visible) return;
      _visible = now;
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }

  @override
  String toString() =>
      '${describeIdentity(this)}(${switch (_visible) {
        (final first, final last) => '$first to $last in sight',
        null => 'no rows in sight',
      }})';
}

/// Where a [RenderRawSliverList] begins when it is laid out anew.
enum _Begin { start, end }

// How far a row that is [extent] high is to begin from the edge that the list
// is scrolled from, when [pinned] of it is under a bar that is a sliver.
typedef _Lead = double Function(double extent, double pinned);

// A jump to a row, on its way through the layout of its scroll view.
class _Landing {
  _Landing(this.list, this.index, this.lead, {required this.last, this.tail});

  final RenderRawSliverList list;
  final int index;
  final _Lead lead;

  // The last list with rows in the scroll view, and how much room what follows
  // it takes; null when that isn't laid out yet.
  final RenderRawSliverList last;
  final double? tail;

  // Whether the scroll view ends before the row gets to its place.
  bool isAtEnd = false;
}

// The page storage's name for what a scroll view keeps of its lists.
@immutable
class _StorageKey {
  const _StorageKey(this.keys);

  final List<PageStorageKey<Object?>> keys;

  @override
  bool operator ==(Object other) =>
      other is _StorageKey && listEquals(other.keys, keys);

  @override
  int get hashCode => Object.hashAll(keys);
}

/// The render object of a [RawSliverList], for a list that draws something of
/// its own round the rows.
///
/// {@category Data display}
class RenderRawSliverList extends RenderSliverMultiBoxAdaptor {
  /// Creates it.
  RenderRawSliverList({required super.childManager});

  /// See [RawSliverList.controller].
  RawListController? get controller => _controller;
  RawListController? _controller;
  set controller(RawListController? value) {
    if (identical(value, _controller)) return;
    if (attached) _leave();
    _controller = value;
    if (attached) _enter();
    if (value?._wish != null) markNeedsLayout();
  }

  void _enter() => _controller?._list = this;

  void _leave() {
    final controller = _controller;
    if (identical(controller?._list, this)) {
      controller!
        .._list = null
        .._laidOut();
    }
  }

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

  ContentsHeadings? _contents;

  /// See [RawSliverList.headings].
  Map<int, RawContentsEntry> get headings => _headings;
  Map<int, RawContentsEntry> _headings = const {};

  /// Has the [RawContents] around [context] show the [headings] of this list, as
  /// [join] does for an index.
  void joinContents(BuildContext context, Map<int, RawContentsEntry> headings) {
    final contents = context
        .dependOnInheritedWidgetOfExactType<ContentsScope>()
        ?.headings;
    final others = !mapEquals(headings, _headings);
    _headings = headings;
    if (!identical(contents, _contents)) {
      if (attached) _contents?.removeList(this);
      _contents = contents;
      if (attached) contents?.addList(this, _context);
    } else if (others) {
      contents?.changed();
    }
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _index?.add(this);
    _contents?.addList(this, _context);
    _enter();
  }

  @override
  void detach() {
    _keepForLater();
    _index?.remove(this);
    _contents?.removeList(this);
    _leave();
    _kept = const [];
    _isNew = true;
    super.detach();
  }

  // Whether it wasn't laid out yet since it came in.
  bool _isNew = true;

  // Where the page storage has what this scroll view keeps, if it has a
  // PageStorageKey.
  (PageStorageBucket, _StorageKey)? _storage;

  (PageStorageBucket, _StorageKey)? _findStorage() {
    final keys = <PageStorageKey<Object?>>[];
    PageStorageBucket? bucket;
    _context.visitAncestorElements((element) {
      final widget = element.widget;
      if (widget.key case final PageStorageKey<Object?> key) keys.add(key);
      if (widget is PageStorage) bucket = widget.bucket;
      return bucket == null;
    });
    return bucket == null || keys.isEmpty ? null : (bucket!, _StorageKey(keys));
  }

  // Keeps the row that is read, for when the scroll view comes back, such as
  // with its tab. Its scroll offset alone would name another one then, as the
  // rows above are guessed anew.
  void _keepForLater() {
    final storage = _storage;
    _storage = null;
    if (storage == null || !_isLaidOut) return;
    final (bucket, key) = storage;
    final at = _all().indexOf(this),
        edge = constraints.scrollOffset + math.max(0, constraints.overlap);
    var row = constraints.scrollOffset > 0 ? firstChild : null;
    while (row != null &&
        childScrollOffset(row)! + paintExtentOf(row) <= edge) {
      row = childAfter(row);
    }
    if (row != null) {
      final index = indexOf(row);
      Key? name;
      (childManager as SliverMultiBoxAdaptorElement).visitChildren((element) {
        if (element.slot == index) name = element.widget.key;
      });
      bucket.writeState(_context, (
        list: at,
        index: index,
        key: name,
        place:
            constraints.precedingScrollExtent +
            childScrollOffset(row)! -
            _position!.pixels,
      ), identifier: key);
    } else if (bucket.readState(_context, identifier: key)
        case (list: final int list, index: _, key: _, place: _)
        when list == at) {
      bucket.writeState(_context, null, identifier: key);
    }
  }

  // Goes back to that row.
  void _reopen() {
    final (bucket, key) = _storage ?? (null, null);
    final position =
        (RenderAbstractViewport.of(this) as RenderViewportBase).offset;
    if (bucket == null ||
        firstChild != null ||
        position is! ScrollPosition ||
        !position.keepScrollOffset ||
        position.pixels == 0) {
      return;
    }
    if (bucket.readState(_context, identifier: key)
        case (
          list: final int list,
          index: final int index,
          key: final Key? name,
          place: final double place,
        )
        when list == _all().indexOf(this)) {
      final delegate =
          ((childManager as SliverMultiBoxAdaptorElement).widget
                  as SliverMultiBoxAdaptorWidget)
              .delegate;
      _flyTo(
        name == null ? index : delegate.findIndexByKey(name) ?? index,
        (_, _) => place,
      );
    }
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

  /// The row that is [offset] under its top: exactly for one on the screen, else
  /// a guess. -1 above the first row, and the last below it.
  int rowAt(double offset) {
    final count = childManager.childCount;
    if (offset < 0 || count == 0) return -1;
    var found = -1;
    for (var row = firstChild; row != null; row = childAfter(row)) {
      final start = childScrollOffset(row);
      if (start == null) continue;
      if (start > offset) {
        // Above the rows that are there.
        return found >= 0
            ? found
            : math.max(0, math.min(indexOf(row) - 1, offset ~/ _each));
      }
      found = indexOf(row);
      if (offset < start + paintExtentOf(row)) return found;
    }
    return math.min(count - 1, math.max(found, offset ~/ _each));
  }

  /// Begins anew at the next layout, for a jump of the scroll view: with the
  /// row [index] where [offsetOf] says; or, as a list that lies before the place
  /// that is jumped to, with its last row at the end it has now; or, with
  /// [after], with its first.
  void land({int? index, bool after = false}) {
    _land(index: index, after: after);
    markNeedsLayout();
  }

  void _land({int? index, bool after = false, _Landing? landing}) {
    // The rows that are there stay if the row is one of them.
    _anew = index == null || landing == null || _rowAt(index) == null;
    _held = index == null ? null : (index, offsetOf(index));
    _begin = after ? _Begin.start : _Begin.end;
    _landing = landing;
    _kept = const [];
  }

  /// The jump is over.
  void landed() {
    _held = null;
    _begin = null;
    _landing = null;
  }

  _Landing? _landing;

  // The row up to which all rows from those in sight are built, as the scroll
  // view moves there.
  int? _reach;

  // The rows that were in sight, and where each began and ended. What is read
  // stays at its place by them.
  List<(RenderBox, double, double)> _kept = const [];

  BuildContext get _context => childManager as BuildContext;

  ScrollPosition? get _position =>
      switch (RenderAbstractViewport.maybeOf(this)) {
        RenderViewportBase(:final ScrollPosition offset) => offset,
        _ => null,
      };

  bool get _isLaidOut =>
      attached &&
      geometry != null &&
      (_position?.hasContentDimensions ?? false);

  RenderBox? _rowAt(int index) {
    for (var row = firstChild; row != null; row = childAfter(row)) {
      if (indexOf(row) == index) return row;
    }
    return null;
  }

  // Whether it runs against the reading: up, or to the side where reading begins.
  bool get _isReversed => switch (constraints.axisDirection) {
    AxisDirection.up => true,
    AxisDirection.down => false,
    AxisDirection.left => !_isRtl,
    AxisDirection.right => _isRtl,
  };

  bool get _isRtl =>
      _context.getInheritedWidgetOfExactType<Directionality>()?.textDirection ==
      TextDirection.rtl;

  // What bars cover at the edge that the list is scrolled from, and at the other.
  (double, double) _barsOver({bool now = false, bool laidOut = true}) {
    final bars = barsOver(
      _context,
      view: laidOut ? RenderAbstractViewport.of(this) as RenderBox : null,
      now: now,
    );
    return switch (constraints.axisDirection) {
      AxisDirection.up => (bars.bottom, bars.top),
      AxisDirection.down => (bars.top, bars.bottom),
      AxisDirection.left => (bars.right, bars.left),
      AxisDirection.right => (bars.left, bars.right),
    };
  }

  _Lead _leadFor(double alignment, {bool laidOut = true}) {
    final (near, far) = _barsOver(laidOut: laidOut);
    final part = _isReversed ? 1 - alignment : alignment;
    return (extent, pinned) {
      final from = math.max(near, pinned),
          screen = constraints.viewportMainAxisExtent;
      return from + part * (screen - from - far - extent);
    };
  }

  // The scroll offset that brings the row [index], or the last, to its [lead].
  double _offsetFor(int index, _Lead lead) {
    index = math.min(index, childManager.childCount - 1);
    final row = _rowAt(index);
    return constraints.precedingScrollExtent +
        offsetOf(index) -
        lead(row == null ? _each : paintExtentOf(row), _pinned);
  }

  // The rows in sight, if only in part.
  (int, int)? _rowsInSight() {
    if (!_isLaidOut || constraints.remainingPaintExtent <= 0) return null;
    final (near, far) = _barsOver(now: true);
    final top = constraints.precedingScrollExtent - _position!.pixels,
        from = math.max(near, _pinned) - top,
        to = constraints.viewportMainAxisExtent - far - top;
    int? first, last;
    for (var row = firstChild; row != null; row = childAfter(row)) {
      final start = childScrollOffset(row)!;
      final end = start + paintExtentOf(row);
      if (end <= from + precisionErrorTolerance) continue;
      if (start >= to - precisionErrorTolerance) break;
      first ??= indexOf(row);
      last = indexOf(row);
    }
    return first == null ? null : (first, last!);
  }

  // Whether the row [index] is in sight as a whole, or fills what is in sight.
  bool _isInSight(int index) {
    final row = _rowAt(index);
    if (row == null) return false;
    final (near, far) = _barsOver(now: true);
    final from = math.max(near, _pinned),
        to = constraints.viewportMainAxisExtent - far,
        start =
            constraints.precedingScrollExtent +
            childScrollOffset(row)! -
            _position!.pixels,
        end = start + paintExtentOf(row);
    return start >= from - precisionErrorTolerance &&
            end <= to + precisionErrorTolerance ||
        start <= from && end >= to;
  }

  /// Goes to the row [index], as [RawListController.show] does, once the list is
  /// laid out.
  Future<void> show(
    int index, {
    double? alignment,
    Duration duration = Duration.zero,
    Curve curve = Curves.ease,
  }) {
    if (!_isLaidOut) return Future.value();
    if (alignment == null && _isInSight(index)) return Future.value();
    final position = _position!, lead = _leadFor(alignment ?? 0);
    if (duration <= Duration.zero ||
        position is! ScrollActivityDelegate ||
        rawReduceMotionOf(_context)) {
      _jump(index, lead);
      return RawListController._nextFrame();
    }
    final way = _offsetFor(index, lead) - position.pixels,
        screen = position.viewportDimension;
    if (way.abs() > 2 * screen) {
      _jump(
        index,
        (extent, pinned) => lead(extent, pinned) + way.sign * screen,
      );
    }
    _reach = index;
    markNeedsLayout();
    final going = Going(
      position,
      target: () => _isLaidOut ? _offsetFor(index, lead) : null,
      duration: duration,
      curve: curve,
      onArrived: () {
        if (position is ScrollPositionWithSingleContext) return;
        // The head of a NestedScrollView has just folded, and the list is
        // higher than it was for this step.
        scheduleMicrotask(() {
          if (_isLaidOut) _jump(index, lead);
        });
      },
      onOver: () => _reach = null,
    );
    if (position is! ScrollPositionWithSingleContext) {
      // In a NestedScrollView this folds the head on the way, as a jump does.
      // Flutter takes the list to be at its beginning while the head is open.
      unawaited(
        position.animateTo(position.pixels, duration: duration, curve: curve),
      );
    }
    position.beginActivity(going);
    return going.done;
  }

  /// Scrolls at once so that the row [index] begins [under] the edge that the
  /// list is scrolled from, and under what is pinned there.
  void jumpTo(int index, {double under = 0}) {
    if (!_isLaidOut) return;
    final pinned =
        constraints.precedingScrollExtent -
        RenderAbstractViewport.of(this).getOffsetToReveal(this, 0).offset;
    _jump(index, (_, _) => pinned + under);
  }

  // All lists of the scroll view, from its beginning. In the order of its
  // children, which stands before any of them is laid out.
  List<RenderRawSliverList> _all() {
    final found = <RenderRawSliverList>[];
    void look(RenderObject object) {
      if (object is RenderRawSliverList) {
        found.add(object);
      } else if (object is RenderSliver) {
        object.visitChildren(look);
      }
    }

    RenderAbstractViewport.of(this).visitChildren(look);
    return found;
  }

  void _jump(int index, _Lead lead) {
    final position = _position!, all = _all();
    final last = all.lastWhere(
      (list) => list.childManager.childCount > 0,
      orElse: () => this,
    );
    final end = last._isLaidOut
        ? last.constraints.precedingScrollExtent + (last._extent ?? 0)
        : null;
    _fly(
      all,
      _Landing(
        this,
        index,
        lead,
        last: last,
        tail: end == null
            ? null
            : math.max(
                0,
                position.maxScrollExtent + position.viewportDimension - end,
              ),
      ),
    );
    for (final list in all) {
      list.markNeedsLayout();
    }
    final to = math.max(position.minScrollExtent, _offsetFor(index, lead)),
        near = clampDouble(
          to,
          position.minScrollExtent,
          position.maxScrollExtent,
        );
    position
      ..jumpTo(near)
      // Only with the rows there is it known how far it can go: this has it
      // asked again then. Not back to where a listener moved it from.
      ..correctBy(to - near);
    SchedulerBinding.instance.ensureVisualUpdate();
  }

  void _fly(List<RenderRawSliverList> all, _Landing landing) {
    var after = false;
    for (final list in all) {
      final isHere = identical(list, this);
      list._land(
        index: isHere ? landing.index : null,
        after: after,
        landing: landing,
      );
      after |= isHere;
    }
    SchedulerBinding.instance.addPostFrameCallback((_) {
      for (final list in all) {
        list.landed();
      }
      if (!_isLaidOut) return;
      final position = _position!;
      if (landing.isAtEnd && landing.tail == null) {
        // It wasn't known yet what comes after the lists.
        _jump(landing.index, landing.lead);
      } else if (position.outOfRange && !position.isScrollingNotifier.value) {
        position.jumpTo(
          clampDouble(
            position.pixels,
            position.minScrollExtent,
            position.maxScrollExtent,
          ),
        );
      }
    });
  }

  // How far the scroll view is from where [_landing] wants it, as far as this
  // list knows; [end] is where its last row ends, null if it isn't there.
  double _wayToLand(double? end) {
    final landing = _landing;
    if (landing == null) return 0;
    final offset =
            (RenderAbstractViewport.of(this) as RenderViewportBase).offset
                as ScrollPosition,
        pixels = offset.pixels,
        least = offset.hasContentDimensions ? offset.minScrollExtent : 0.0;
    var way = 0.0;
    if (identical(landing.list, this) && !landing.isAtEnd) {
      way = _offsetFor(landing.index, landing.lead) - pixels;
      if (indexOf(firstChild!) == 0) way = math.max(way, least - pixels);
    }
    if (way.abs() > precisionErrorTolerance) return way;
    if (end == null || !identical(landing.last, this)) return 0;
    final most = math.max(
      least,
      constraints.precedingScrollExtent +
          end +
          (landing.tail ?? _paddingAfter()) -
          constraints.viewportMainAxisExtent,
    );
    if (pixels - most <= precisionErrorTolerance) return 0;
    landing.isAtEnd = true;
    return most - pixels;
  }

  double _paddingAfter() {
    var room = 0.0;
    for (var up = parent; up is RenderSliver; up = up.parent) {
      if (up is RenderSliverEdgeInsetsPadding) room += up.afterPadding;
    }
    return room;
  }

  // Puts the row that was the first in sight back to where it was, and those
  // that are built before it on top of it.
  void _keepPlace(BoxConstraints room) {
    for (final (row, start, end) in _kept) {
      if (row.parent != this || _data(row).keptAlive) continue;
      var first = row;
      for (
        var before = childBefore(first);
        before != null && indexOf(before) == indexOf(first) - 1;
        before = childBefore(first)
      ) {
        first = before;
      }
      var lost = 0;
      for (var above = childBefore(first); above != null; lost++) {
        above = childBefore(above);
      }
      collectGarbage(lost, 0);
      row.layout(room, parentUsesSize: true);
      // A row that is in sight in part stays where its first line is.
      var at =
          _isReversed &&
              start <
                  constraints.scrollOffset + math.max(0, constraints.overlap) &&
              end > constraints.scrollOffset
          ? end - paintExtentOf(row)
          : start;
      _data(row).layoutOffset = at;
      for (
        var above = childBefore(row);
        above != null;
        above = childBefore(above)
      ) {
        above.layout(room, parentUsesSize: true);
        at -= paintExtentOf(above);
        _data(above).layoutOffset = at;
      }
      return;
    }
  }

  // How much of the scroll view is under a bar that is a sliver before this one.
  double get _pinned {
    var pinned = 0.0;
    RenderObject here = this;
    for (var up = parent; up != null; here = up, up = up.parent) {
      var isBefore = true;
      up.visitChildren((child) {
        if (identical(child, here)) isBefore = false;
        if (isBefore && child is RenderSliver) {
          // In a NestedScrollView the bar is in the scroll view outside.
          pinned += child is RenderSliverOverlapInjector
              ? child.handle.layoutExtent ?? 0
              : child.geometry?.maxScrollObstructionExtent ?? 0;
        }
      });
      if (up is RenderAbstractViewport) break;
    }
    // One that came back as it was scrolled up is there only for now.
    final startsAbove =
        constraints.remainingPaintExtent >= constraints.viewportMainAxisExtent;
    return startsAbove ? math.max(pinned, constraints.overlap) : pinned;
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
    _kept = const [];
    geometry = extent == 0
        ? SliverGeometry.zero
        : SliverGeometry(scrollExtent: extent, maxPaintExtent: extent);
    childManager.didFinishLayout();
    _controller?._laidOut();
  }

  // Goes where the controller wants the list to open.
  void _open(({int index, double alignment, bool isFirst}) wish) {
    _controller!._wish = null;
    final offset =
        (RenderAbstractViewport.of(this) as RenderViewportBase).offset;
    if (offset is! ScrollPosition) return;
    if (wish.isFirst && offset.pixels != 0) return _reopen();
    _flyTo(wish.index, _leadFor(wish.alignment, laidOut: false));
  }

  void _flyTo(int index, _Lead lead) {
    final all = _all();
    _fly(
      all,
      _Landing(
        this,
        index,
        lead,
        last: all.lastWhere(
          (list) => list.childManager.childCount > 0,
          orElse: () => this,
        ),
      ),
    );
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
    final isNew = _isNew;
    if (isNew) {
      _isNew = false;
      _storage = _findStorage();
    }
    if (_controller?._wish case final wish?) {
      _open(wish);
    } else if (isNew) {
      _reopen();
    }
    if (_anew) {
      _anew = false;
      collectGarbage(childCount, 0);
    }
    // Scrolled past, or not reached.
    final isGoal = identical(_landing?.list, this);
    if (!isGoal && (from >= extent || constraints.remainingCacheExtent <= 0)) {
      return _empty(extent);
    }
    _keepPlace(room);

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
        (final index, final at) => (math.min(index, count - 1), at),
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
      if (_landing case final landing? when isGoal) {
        // First there, and only then the rows round it.
        final way =
            _offsetFor(landing.index, landing.lead) -
            (RenderAbstractViewport.of(
              this,
            ) as RenderViewportBase).offset.pixels;
        if (way.abs() > constraints.viewportMainAxisExtent) {
          geometry = SliverGeometry(scrollOffsetCorrection: way);
          return;
        }
      }
    } else {
      firstChild!.layout(room, parentUsesSize: true);
    }

    final reach = _reach == null ? null : math.min(_reach!, count - 1);
    while (indexOf(firstChild!) > 0 &&
        (childScrollOffset(firstChild!)! > from ||
            reach != null && indexOf(firstChild!) > reach)) {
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
      // All rows know their place now.
      _kept = const [];
      geometry = SliverGeometry(scrollOffsetCorrection: off);
      return;
    }

    var row = firstChild!,
        end = childScrollOffset(row)! + paintExtentOf(row),
        before = 0;
    while (end < to || reach != null && indexOf(row) < reach) {
      if (end < from && (reach == null || indexOf(row) < reach)) before++;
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
      _kept = const [];
      geometry = SliverGeometry(scrollOffsetCorrection: now - extent);
      return;
    }
    extent = now;
    final way = _wayToLand(left == 0 ? end : null);
    if (way.abs() > precisionErrorTolerance) {
      geometry = SliverGeometry(scrollOffsetCorrection: way);
      return;
    }
    _keepRows(
      constraints.scrollOffset + math.max(0, constraints.overlap),
      constraints,
    );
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
    _controller?._laidOut();
  }

  // Remembers the rows in sight, [from] on. At the beginning of the list none:
  // what is new there is to be seen.
  void _keepRows(double from, SliverConstraints constraints) {
    if (constraints.scrollOffset <= 0) {
      _kept = const [];
      return;
    }
    final to = constraints.scrollOffset + constraints.remainingPaintExtent;
    _kept = [
      for (var row = firstChild; row != null; row = childAfter(row))
        if ((childScrollOffset(row)!, paintExtentOf(row))
            case (final start, final extent)
            when start + extent > from && start < to)
          (row, start, start + extent),
    ];
  }
}
