/// The contents of a page: its headings in a list, which shows where one reads
/// and goes there.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'anchored_overlay.dart';
import 'cap_center.dart';
import 'internal/browser_menu.dart';
import 'internal/contents_headings.dart';
import 'internal/heading_level.dart';
import 'localizations.dart';
import 'motion.dart';
import 'pressable.dart';
import 'sliver_list.dart';
import 'typeface.dart';

/// A heading in the contents of a page.
///
/// {@category Navigation}
@immutable
class RawContentsEntry {
  /// A heading that says [label]. Its [id] is the label when null.
  const RawContentsEntry(this.label, {String? id, this.level = 1})
    : id = id ?? label,
      assert(level >= 1);

  /// What the contents call it.
  final String label;

  /// Names it for [RawContentsController.show], such as the end of a link. Give
  /// one where two headings say the same, or where links outlive a language.
  final String id;

  /// How deep it is: 1 for a section of the page, 2 for a part of a section.
  final int level;

  @override
  bool operator ==(Object other) =>
      other is RawContentsEntry &&
      other.label == label &&
      other.id == id &&
      other.level == level;

  @override
  int get hashCode => Object.hash(label, id, level);

  @override
  String toString() => 'RawContentsEntry($label, id: $id, level: $level)';
}

/// Marks a heading of your own, so that the [RawContents] around finds it. The
/// headings of a design system's sections mark themselves.
///
/// ```dart
/// const RawContentsHeading(
///   label: 'From a file',
///   level: 2,
///   child: Text('From a file'),
/// )
/// ```
///
/// {@category Navigation}
class RawContentsHeading extends StatefulWidget {
  /// Marks [child] as the heading [label].
  const RawContentsHeading({
    super.key,
    required this.label,
    this.id,
    this.level = 1,
    this.includeSemantics = true,
    required this.child,
  }) : assert(level >= 1);

  /// See [RawContentsEntry.label].
  final String label;

  /// See [RawContentsEntry.id].
  final String? id;

  /// See [RawContentsEntry.level].
  final int level;

  /// Whether [child] is a heading for a screen reader by this. Set it to false
  /// if it is one already.
  final bool includeSemantics;

  /// What it looks like.
  final Widget child;

  @override
  State<RawContentsHeading> createState() => _RawContentsHeadingState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('label', label))
      ..add(StringProperty('id', id, defaultValue: null))
      ..add(IntProperty('level', level, defaultValue: 1))
      ..add(
        FlagProperty(
          'includeSemantics',
          value: includeSemantics,
          ifFalse: 'no semantics',
        ),
      );
  }
}

class _RawContentsHeadingState extends State<RawContentsHeading> {
  final _node = FocusNode(
    debugLabel: 'RawContentsHeading',
    skipTraversal: true,
  );

  @override
  void dispose() {
    _node.dispose();
    super.dispose();
  }

  // Someone went there by keys, or with a screen reader, which follows.
  void _focused(bool isFocused) {
    setState(() {});
    if (!isFocused) return;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_node.hasPrimaryFocus) return;
      context.findRenderObject()?.sendSemanticsEvent(
        const FocusSemanticEvent(),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    var child = widget.child;
    if (widget.includeSemantics) {
      child = Semantics(
        header: true,
        headingLevel: RawBrowserMenu.inBrowser
            ? math.min(widget.level + 1, 6)
            : rawHeadingLevel,
        child: child,
      );
    }
    final headings = context
        .dependOnInheritedWidgetOfExactType<ContentsScope>()
        ?.headings;
    if (headings == null) return child;
    final isFocused = _node.hasPrimaryFocus ? true : null;
    return ContentsHeadingBox(
      entry: RawContentsEntry(widget.label, id: widget.id, level: widget.level),
      node: _node,
      headings: headings,
      child: Focus(
        focusNode: _node,
        includeSemantics: false,
        onFocusChange: _focused,
        child: Semantics(
          focusable: isFocused,
          focused: isFocused,
          child: child,
        ),
      ),
    );
  }
}

/// Goes to a heading of a [RawContents], and knows which one is read.
///
/// It tells its listeners when [current] changes, also on the way. Keep it in a
/// state, and dispose it.
///
/// {@category Navigation}
class RawContentsController extends ChangeNotifier {
  _RawContentsState? _state;
  String? _wish;

  /// The heading that is read, of any level; null on a page without one.
  RawContentsEntry? get current => _current;
  RawContentsEntry? _current;

  /// Goes to the heading with the [id].
  ///
  /// Before the page is there it opens with that heading, as for a link that
  /// ends with `#install`. If there is no such heading yet, it goes there once
  /// there is, unless someone has scrolled.
  ///
  /// The future completes when it is there, or when someone has touched the page
  /// on its way.
  Future<void> show(String id) {
    final way = _state?._showId(id);
    if (way != null) return way;
    _wish = id;
    return Future.value();
  }

  void _put(RawContentsEntry? entry) {
    if (entry == _current) return;
    _current = entry;
    notifyListeners();
  }

  @override
  String toString() => '${describeIdentity(this)}(${_current?.id})';
}

/// The headings of a page for the builders of a [RawContents].
///
/// {@category Navigation}
@immutable
class RawContentsDetails {
  const RawContentsDetails._(this.entries, this.currentIndex, this._state);

  final _RawContentsState _state;

  /// The headings of the two upper levels that the page has, from its top. At
  /// least two.
  final List<RawContentsEntry> entries;

  /// Which of them is read: the last one at or above the top of what shows. Near
  /// the end of the page that line goes down to the bottom, so that short
  /// sections there have their turn too.
  final int currentIndex;

  /// The one that is read.
  RawContentsEntry get current => entries[currentIndex];

  /// How deep the entry is among [entries]: 0 or 1.
  int depthOf(RawContentsEntry entry) =>
      entry.level == entries.map((entry) => entry.level).reduce(math.min)
      ? 0
      : 1;

  /// Goes to one of [entries].
  Future<void> show(RawContentsEntry entry) => _show(entry);

  Future<void> _show(RawContentsEntry entry, {bool takesFocus = false}) =>
      _state._showShown(entries.indexOf(entry), takesFocus: takesFocus);
}

/// Draws the contents of a page.
typedef RawContentsBuilder = Widget Function(
  BuildContext context,
  RawContentsDetails contents,
);

/// Shows the headings of the page [child] in a list, which marks the one that
/// is read and goes to any of them.
///
/// The list stands at the end side of a page that is wide enough, and above it
/// otherwise. [sideBuilder] and [topBuilder] draw it, mostly with a
/// [RawContentsList]. With fewer than two headings there is none.
///
/// ```dart
/// RawContents(
///   sideBuilder: (context, contents) => RawContentsList(
///     contents: contents,
///     entryBuilder: (context, entry, states) => Text(entry.label),
///   ),
///   topBuilder: (context, contents) => Text(contents.current.label),
///   child: const SingleChildScrollView(
///     child: Column(
///       children: [
///         RawContentsHeading(label: 'Install', child: Text('Install')),
///         RawContentsHeading(label: 'Configure', child: Text('Configure')),
///       ],
///     ),
///   ),
/// )
/// ```
///
/// It finds each [RawContentsHeading] in [child]. A list that builds its rows as
/// they come into sight has to say which ones are headings: use a
/// [RawSliverList] with [RawSliverList.headings], not a [ListView].
///
/// {@category Navigation}
class RawContents extends StatefulWidget {
  /// Shows the headings of [child].
  const RawContents({
    super.key,
    this.controller,
    this.onChanged,
    this.sideBuilder,
    this.topBuilder,
    this.sideWidth = 220,
    this.minPageWidth = 680,
    this.maxPageWidth = double.infinity,
    required this.child,
  });

  /// Goes to a heading, and knows which one is read.
  final RawContentsController? controller;

  /// Called with the heading that is read when people have gone to another one
  /// and rest there, such as to put it in the address of the page.
  final ValueChanged<RawContentsEntry>? onChanged;

  /// Draws the list at the side; null for none there.
  final RawContentsBuilder? sideBuilder;

  /// Draws what stands above the page where there is no room at its side; null
  /// for nothing.
  final RawContentsBuilder? topBuilder;

  /// How wide the list at the side is.
  final double sideWidth;

  /// How wide the page is at least beside that list.
  final double minPageWidth;

  /// How wide the page is at most. In more room it stands in the middle, together
  /// with its list, and a wheel or a finger beside them scrolls it too.
  final double maxPageWidth;

  /// The page, with its scroll view.
  final Widget child;

  @override
  State<RawContents> createState() => _RawContentsState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<RawContentsController>(
          'controller',
          controller,
          defaultValue: null,
        ),
      )
      ..add(ObjectFlagProperty.has('onChanged', onChanged))
      ..add(ObjectFlagProperty.has('sideBuilder', sideBuilder))
      ..add(ObjectFlagProperty.has('topBuilder', topBuilder))
      ..add(DoubleProperty('sideWidth', sideWidth, defaultValue: 220))
      ..add(DoubleProperty('minPageWidth', minPageWidth, defaultValue: 680))
      ..add(
        DoubleProperty(
          'maxPageWidth',
          maxPageWidth,
          defaultValue: double.infinity,
        ),
      );
  }
}

// Tells the list that it is another one.
class _Told extends ChangeNotifier {
  void tell() => notifyListeners();
}

class _RawContentsState extends State<RawContents> {
  final _headings = ContentsHeadings();
  final _told = _Told();

  // All headings, and which of them are shown; for each the one that stands for
  // it.
  List<ContentsPlace> _places = const [];
  List<RawContentsEntry> _shown = const [];
  List<int> _shownFor = const [];
  bool _isStale = true;

  // The one that is read, and the one someone went to, which stays until they
  // scroll themselves.
  int _at = 0;
  RawContentsEntry? _held;

  // Where the text of the page begins, from the edge of the room; null before it
  // is known. It follows the width, the headings and the reading direction.
  double? _textStart;
  (double, int, TextDirection)? _measuredIn;

  // The ways to a heading that are going on.
  int _goings = 0;

  // Whether people moved since onChanged was called last.
  bool _hasMoved = false;
  RawContentsEntry? _last;

  @override
  void initState() {
    super.initState();
    _headings.addListener(_changed);
    widget.controller?._state = this;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _later();
  }

  @override
  void didUpdateWidget(RawContents old) {
    super.didUpdateWidget(old);
    if (identical(old.controller, widget.controller)) return;
    if (identical(old.controller?._state, this)) old.controller!._state = null;
    widget.controller?._state = this;
    _later();
  }

  @override
  void dispose() {
    if (identical(widget.controller?._state, this)) {
      widget.controller!._state = null;
    }
    _headings.dispose();
    _told.dispose();
    super.dispose();
  }

  void _changed() {
    _isStale = true;
    _later();
  }

  // After the frame, once the page is laid out.
  bool _waits = false;
  void _later() {
    if (_waits) return;
    _waits = true;
    SchedulerBinding.instance
      ..addPostFrameCallback((_) {
        _waits = false;
        if (mounted) _look();
      })
      ..ensureVisualUpdate();
  }

  void _find() {
    if (!_isStale) return;
    _isStale = false;
    _places = _headings.find(context.findRenderObject());
    final levels = {for (final place in _places) place.entry.level}.toList()
      ..sort();
    final deepest = levels.length < 2 ? null : levels[1];
    final shown = <RawContentsEntry>[], shownFor = <int>[];
    for (final place in _places) {
      if (deepest == null || place.entry.level <= deepest) {
        shown.add(place.entry);
      }
      shownFor.add(math.max(0, shown.length - 1));
    }
    _shown = shown;
    _shownFor = shownFor;
    _at = math.max(0, math.min(_at, _places.length - 1));
  }

  void _look() {
    final before = _shown, was = _at;
    _find();
    assert(_checkLazy());
    if (widget.controller?._wish case final wish?) {
      if (_places.any((place) => place.entry.id == wish)) {
        widget.controller!._wish = null;
        unawaited(_showId(wish, atOnce: true));
      }
    }
    final startWas = _textStart;
    _findTextStart();
    _at = _passed();
    final now = _places.isEmpty ? null : _places[_at].entry;
    widget.controller?._put(now);
    if (!mounted) return;
    if (was != _at || startWas != _textStart || !listEquals(before, _shown)) {
      _told.tell();
    }
    if (_last == null || now == null) {
      _last = now;
      return;
    }
    if (_goings > 0 || _places.first.home.position.isScrollingNotifier.value) {
      return;
    }
    if (_hasMoved && now != _last) widget.onChanged?.call(now);
    _hasMoved = false;
    _last = now;
  }

  void _findTextStart() {
    final room = context.findRenderObject();
    if (_places.isEmpty || room is! RenderBox || !room.hasSize) return;
    final direction = Directionality.of(context);
    final now = (room.size.width, _places.length, direction);
    if (_measuredIn == now) return;
    _measuredIn = now;
    final isRtl = direction == TextDirection.rtl;
    double? start;
    RenderObject? page;
    void visit(RenderObject object) {
      if (object is RenderOffstage && object.offstage) return;
      // What is in a list inside the page may be scrolled sideways.
      if (object is RenderAbstractViewport && (page ??= object) != object) {
        return;
      }
      if (object is! RenderParagraph) return object.visitChildren(visit);
      if (!object.hasSize || object.size.isEmpty) return;
      final box = MatrixUtils.transformRect(
        object.getTransformTo(room),
        Offset.zero & object.size,
      );
      final at = isRtl ? room.size.width - box.right : box.left;
      start = math.min(start ?? at, math.max(0, at));
    }

    _places.first.home.context.findRenderObject()?.visitChildren(visit);
    _textStart = start;
  }

  // Which one is read.
  int _passed() {
    if (_places.isEmpty) return 0;
    if (_held case final held?) {
      final at = _places.indexWhere((place) => place.entry == held);
      if (at >= 0) return at;
      _held = null;
    }
    final position = _places.first.home.position;
    if (!position.hasPixels || !position.hasContentDimensions) return 0;
    final screen = position.viewportDimension,
        way = math.min(
          screen,
          position.maxScrollExtent - position.minScrollExtent,
        ),
        left = position.maxScrollExtent - position.pixels;
    final under = way <= 0 ? 0.0 : screen * clampDouble(1 - left / way, 0, 1);
    var low = 0, high = _places.length;
    while (low < high) {
      final middle = (low + high) ~/ 2;
      if (_places[middle].isPassed(under)) {
        low = middle + 1;
      } else {
        high = middle;
      }
    }
    return math.max(0, low - 1);
  }

  bool _hasWarned = false;
  bool _checkLazy() {
    if (_hasWarned) return true;
    final lazy = _headings.lazy;
    if (lazy == null) return true;
    _hasWarned = true;
    FlutterError.reportError(
      FlutterErrorDetails(
        library: 'ui_core',
        context: ErrorDescription('while the contents of a page were made'),
        exception: FlutterError.fromParts([
          ErrorSummary(
            'The heading "${lazy.entry.label}" is in a list that builds its rows '
            'as they come into sight.',
          ),
          ErrorDescription(
            'A ListView and a SliverList do so even with children. The contents '
            'of the page would have only the headings in sight.',
          ),
          ErrorHint(
            'Put the sections in a Column in a SingleChildScrollView. For a '
            'page too long for that, use a RawSliverList and name its headings '
            'by their row in RawSliverList.headings.',
          ),
        ]),
      ),
    );
    return true;
  }

  bool _isHome(ScrollNotification notification) =>
      _places.isNotEmpty &&
      identical(
        notification.context?.findAncestorStateOfType<ScrollableState>(),
        _places.first.home,
      );

  bool _scrolled(ScrollNotification notification) {
    if (_places.isEmpty) return false;
    final isTaken = switch (notification) {
      ScrollUpdateNotification(:final scrollDelta) =>
        _goings == 0 && scrollDelta != 0,
      UserScrollNotification(:final direction) =>
        direction != ScrollDirection.idle,
      _ => false,
    };
    if (isTaken && _isHome(notification)) {
      _held = null;
      _hasMoved = true;
      widget.controller?._wish = null;
    }
    _later();
    return false;
  }

  bool _measured(ScrollMetricsNotification notification) {
    _changed();
    return false;
  }

  Future<void>? _showId(String id, {bool atOnce = false}) {
    _find();
    final at = _places.indexWhere((place) => place.entry.id == id);
    if (at < 0) return null;
    final position = _places[at].home.position;
    if (!position.hasPixels || !position.hasContentDimensions) return null;
    return _show(_places[at], atOnce: atOnce);
  }

  Future<void> _showShown(int shown, {required bool takesFocus}) {
    final at = _shownFor.indexOf(shown);
    if (at < 0) return Future.value();
    return _show(_places[at], takesFocus: takesFocus);
  }

  Future<void> _show(
    ContentsPlace place, {
    bool takesFocus = false,
    bool atOnce = false,
  }) async {
    _held = place.entry;
    _hasMoved = true;
    _goings++;
    _later();
    await place.show(atOnce: atOnce || rawReduceMotionOf(context));
    // A row is at its place a frame later.
    SchedulerBinding.instance.ensureVisualUpdate();
    await SchedulerBinding.instance.endOfFrame;
    if (!mounted) return;
    _goings--;
    _later();
    if (takesFocus && _held == place.entry) {
      _headings.builtFor(place)?.node.requestFocus();
    }
  }

  // The page, if it can be scrolled.
  ScrollPosition? get _scrollable {
    if (_places.isEmpty) return null;
    final position = _places.first.home.position;
    return position.physics.shouldAcceptUserOffset(position) ? position : null;
  }

  // A wheel over the list or beside the page, which moved nothing there.
  void _wheel(PointerSignalEvent event) {
    final position = _scrollable;
    if (position == null || event is! PointerScrollEvent) return;
    final delta = axisDirectionIsReversed(position.axisDirection)
        ? -event.scrollDelta.dy
        : event.scrollDelta.dy;
    final to = clampDouble(
      position.pixels + delta,
      position.minScrollExtent,
      position.maxScrollExtent,
    );
    if (to == position.pixels) return;
    GestureBinding.instance.pointerSignalResolver.register(
      event,
      (_) => position.pointerScroll(delta),
    );
  }

  Drag? _drag;

  // A finger or a trackpad there does the same.
  Widget _scrollsBeside({required Widget child}) {
    final behavior = ScrollConfiguration.of(context);
    return Listener(
      onPointerSignal: _wheel,
      behavior: HitTestBehavior.translucent,
      child: RawGestureDetector(
        excludeFromSemantics: true,
        behavior: HitTestBehavior.translucent,
        gestures: {
          _DragBeside: GestureRecognizerFactoryWithHandlers<_DragBeside>(
            () => _DragBeside(() => _scrollable != null),
            (drag) => drag
              ..onStart = (details) {
                _drag = _scrollable?.drag(details, () => _drag = null);
              }
              ..onUpdate = (details) {
                _drag?.update(details);
              }
              ..onEnd = (details) {
                _drag?.end(details);
              }
              ..onCancel = () {
                _drag?.cancel();
              }
              ..gestureSettings = MediaQuery.maybeGestureSettingsOf(context)
              ..velocityTrackerBuilder = behavior.velocityTrackerBuilder(
                context,
              )
              ..supportedDevices = behavior.dragDevices,
          ),
        },
        child: child,
      ),
    );
  }

  // The list, if there are two headings. The page is built before it, so its
  // headings are known from the first frame on.
  Widget _list(RawContentsBuilder builder, {required bool isSide}) =>
      ListenableBuilder(
        listenable: _told,
        builder: (context, _) {
          _find();
          if (_shown.length < 2) return const SizedBox.shrink();
          final list = builder(
            context,
            RawContentsDetails._(_shown, _shownFor[_at], this),
          );
          return isSide ? SizedBox(width: widget.sideWidth, child: list) : list;
        },
      );

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final side = widget.sideBuilder,
          isWide =
              side != null &&
              box.maxWidth >= widget.sideWidth + widget.minPageWidth,
          builder = isWide ? side : widget.topBuilder;
      final requestFocus = FocusTraversalGroup.maybeOf(context)
          ?.requestFocusCallback;
      // Who goes by keys or with a screen reader comes to the list first.
      return FocusTraversalGroup(
        policy: OrderedTraversalPolicy(requestFocusCallback: requestFocus),
        child: _scrollsBeside(
          child: CustomMultiChildLayout(
            delegate: _Layout(
              isWide: isWide,
              maxPageWidth: widget.maxPageWidth,
              textDirection: Directionality.of(context),
            ),
            children: [
              LayoutId(
                id: _Slot.page,
                child: Semantics(
                  sortKey: const OrdinalSortKey(1),
                  child: FocusTraversalOrder(
                    order: const NumericFocusOrder(1),
                    child: FocusTraversalGroup(
                      policy: ReadingOrderTraversalPolicy(
                        requestFocusCallback: requestFocus,
                      ),
                      child: NotificationListener<ScrollMetricsNotification>(
                        onNotification: _measured,
                        child: NotificationListener<ScrollNotification>(
                          onNotification: _scrolled,
                          child: ContentsScope(
                            headings: _headings,
                            child: widget.child,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              if (builder != null)
                LayoutId(
                  id: _Slot.list,
                  child: Semantics(
                    sortKey: const OrdinalSortKey(0),
                    child: FocusTraversalOrder(
                      order: const NumericFocusOrder(0),
                      child: FocusTraversalGroup(
                        policy: ReadingOrderTraversalPolicy(
                          requestFocusCallback: requestFocus,
                        ),
                        child: _list(builder, isSide: isWide),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
    },
  );
}

// Scrolls a page from beside it, if the page scrolls.
class _DragBeside extends VerticalDragGestureRecognizer {
  _DragBeside(this.canDrag);

  final ValueGetter<bool> canDrag;

  @override
  bool isPointerAllowed(PointerEvent event) =>
      canDrag() && super.isPointerAllowed(event);

  @override
  bool isPointerPanZoomAllowed(PointerPanZoomStartEvent event) =>
      canDrag() && super.isPointerPanZoomAllowed(event);
}

enum _Slot { page, list }

class _Layout extends MultiChildLayoutDelegate {
  _Layout({
    required this.isWide,
    required this.maxPageWidth,
    required this.textDirection,
  });

  final bool isWide;
  final double maxPageWidth;
  final TextDirection textDirection;

  @override
  void performLayout(Size size) {
    var taken = Size.zero;
    if (hasChild(_Slot.list)) {
      taken = layoutChild(
        _Slot.list,
        isWide
            ? BoxConstraints(
                maxWidth: size.width,
                minHeight: size.height,
                maxHeight: size.height,
              )
            : BoxConstraints(
                minWidth: size.width,
                maxWidth: size.width,
                maxHeight: size.height,
              ),
      );
    }
    final beside = isWide ? taken.width : 0.0,
        top = isWide ? 0.0 : taken.height;
    final page = Size(
          math.min(size.width - beside, maxPageWidth),
          size.height - top,
        ),
        left = (size.width - page.width - beside) / 2,
        isRtl = textDirection == TextDirection.rtl;
    layoutChild(_Slot.page, BoxConstraints.tight(page));
    positionChild(_Slot.page, Offset(isRtl ? left + beside : left, top));
    if (!hasChild(_Slot.list)) return;
    positionChild(
      _Slot.list,
      !isWide
          ? Offset.zero
          : isRtl
          ? Offset(left, 0)
          : Offset(left + page.width, 0),
    );
  }

  @override
  bool shouldRelayout(_Layout old) =>
      old.isWide != isWide ||
      old.maxPageWidth != maxPageWidth ||
      old.textDirection != textDirection;
}

/// Builds the button of a [RawContentsMenu]. It goes from edge to edge of the
/// page's room; `margin` is how much is left at each side of the text in it.
///
/// {@category Navigation}
typedef RawContentsButtonBuilder = Widget Function(
  BuildContext context,
  RawOverlayAnchor anchor,
  double margin,
);

/// A button above a page that opens its contents, for
/// [RawContents.topBuilder].
///
/// The button and what opens have the edges of the page's text: on a phone the
/// list is as wide as the text, and 360 wide in a window of 600 or more.
///
/// ```dart
/// RawContentsMenu(
///   contents: contents,
///   pagePadding: 16,
///   buttonBuilder: (context, anchor, margin) => RawButton(
///     onPressed: anchor.toggle,
///     expanded: anchor.isOpen,
///     builder: (context, states, _) => Padding(
///       padding: EdgeInsets.symmetric(horizontal: margin, vertical: 12),
///       child: Text(contents.current.label),
///     ),
///   ),
///   overlayBuilder: (context, info) => ColoredBox(
///     color: const Color(0xFFFFFFFF),
///     child: RawContentsList(
///       contents: contents,
///       onShown: (_) => info.close(),
///       entryBuilder: (context, entry, states) => Text(entry.label),
///     ),
///   ),
/// )
/// ```
///
/// {@category Navigation}
class RawContentsMenu extends StatelessWidget {
  /// Opens a list of [contents].
  const RawContentsMenu({
    super.key,
    required this.contents,
    required this.pagePadding,
    this.gap = 4,
    required this.buttonBuilder,
    required this.overlayBuilder,
  });

  /// The headings, from the builder of a [RawContents].
  final RawContentsDetails contents;

  /// The space that the design system's pages leave at each side of their text.
  ///
  /// A page with less has that here too. A scaffold may also leave the space,
  /// beside the whole [RawContents]; the button still goes from edge to edge.
  final double pagePadding;

  /// The space between the button and what opens.
  final double gap;

  /// Draws the button.
  final RawContentsButtonBuilder buttonBuilder;

  /// Draws what opens. It gets its width, and its greatest height.
  final RawPopoverOverlayBuilder overlayBuilder;

  static const double _below = 8;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final page = math.min(box.maxWidth, contents._state.widget.maxPageWidth),
          most = (box.maxWidth - page) / 2 + pagePadding,
          beside = (MediaQuery.widthOf(context) - box.maxWidth) / 2,
          text = math.min(most, contents._state._textStart ?? most),
          // Text at the very edge of the window says nothing about the page.
          start = text < 1 && beside < 1
              ? most
              : text,
          // A scaffold that leaves the space beside its body has done it for
          // the page; the button goes over that space, to the window's edges.
          bleed = text < 1 && (beside - pagePadding).abs() < 1
              ? pagePadding
              : 0.0,
          room = box.maxWidth + 2 * bleed,
          margin = start + bleed,
          width = room - 2 * margin;
      final popover = RawPopover(
        placement: RawPopoverPlacement(
          gap: gap,
          // Its own padding keeps it off the edges.
          margin: 0,
          matchAnchorWidth: false,
          maxWidth: math.max(1, room),
        ),
        semanticLabel: RawWidgetsLocalizations.of(context).contentsLabel,
        anchorBuilder: (context, anchor) =>
            buttonBuilder(context, anchor, margin),
        overlayBuilder: (context, info) => Padding(
          padding: EdgeInsets.fromLTRB(margin, 0, margin, _below),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: math.max(0, info.maxSize.height - _below),
            ).tighten(width: room < 600 ? width : math.min(360, width)),
            child: overlayBuilder(context, info),
          ),
        ),
      );
      if (bleed == 0) return popover;
      return OverflowBox(
        minWidth: room,
        maxWidth: room,
        fit: OverflowBoxFit.deferToChild,
        child: popover,
      );
    },
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        IterableProperty<String>('contents', [
          for (final entry in contents.entries) entry.label,
        ]),
      )
      ..add(DoubleProperty('pagePadding', pagePadding))
      ..add(DoubleProperty('gap', gap, defaultValue: 4))
      ..add(ObjectFlagProperty.has('buttonBuilder', buttonBuilder))
      ..add(ObjectFlagProperty.has('overlayBuilder', overlayBuilder));
  }
}

/// The text in the button of a [RawContentsMenu]: "On this page" and the name of
/// the section that is read, in one line.
///
/// In a short line the name of the section has half of it at least. In a font
/// of a [RawTypefaceScope] both are centred by their capital letters.
///
/// ```dart
/// RawContentsTitle(
///   contents: contents,
///   style: const TextStyle(color: Color(0xFF666666)),
///   sectionStyle: const TextStyle(fontWeight: FontWeight.w600),
/// )
/// ```
///
/// {@category Navigation}
class RawContentsTitle extends StatelessWidget {
  /// Shows the section of [contents] that is read.
  const RawContentsTitle({
    super.key,
    required this.contents,
    this.spacing = 8,
    this.style,
    this.sectionStyle,
  });

  /// The headings, from the builder of a [RawContents].
  final RawContentsDetails contents;

  /// The space between the two.
  final double spacing;

  /// The style of "On this page".
  final TextStyle? style;

  /// The style of the section's name.
  final TextStyle? sectionStyle;

  Widget _line(BuildContext context, String text, TextStyle? style) {
    final line = Text(
      text,
      style: style,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
    final family = DefaultTextStyle.of(context).style.merge(style).fontFamily;
    return RawTypefaceScope.capHeightOf(context, family) == null
        ? line
        : RawCapCenter(child: line);
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final name = TextPainter(
        text: TextSpan(
          text: contents.current.label,
          style: DefaultTextStyle.of(context).style.merge(sectionStyle),
        ),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
        maxLines: 1,
      )..layout();
      final room = math.max(0.0, box.maxWidth - spacing),
          left = room - name.width.ceilToDouble();
      name.dispose();
      return Row(
        spacing: spacing,
        children: [
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: math.max(room / 2, left)),
            child: _line(
              context,
              RawWidgetsLocalizations.of(context).contentsLabel,
              style,
            ),
          ),
          Flexible(child: _line(context, contents.current.label, sectionStyle)),
        ],
      );
    },
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('contents', contents.current.label))
      ..add(DoubleProperty('spacing', spacing, defaultValue: 8))
      ..add(DiagnosticsProperty<TextStyle>('style', style, defaultValue: null))
      ..add(
        DiagnosticsProperty<TextStyle>(
          'sectionStyle',
          sectionStyle,
          defaultValue: null,
        ),
      );
  }
}

/// Draws one entry of a [RawContentsList]. `states` has [WidgetState.selected]
/// for the one that is read.
typedef RawContentsEntryBuilder = Widget Function(
  BuildContext context,
  RawContentsEntry entry,
  Set<WidgetState> states,
);

/// The entries of a [RawContents] under each other, as links. It scrolls by
/// itself to the one that is read.
///
/// Enter goes to a heading and takes the focus along, so that the next Tab is in
/// its section, and a screen reader follows too. A click leaves the focus where
/// it is.
///
/// ```dart
/// RawContentsList(
///   contents: contents,
///   markBuilder: (context) => const ColoredBox(color: Color(0x1F3366FF)),
///   entryBuilder: (context, entry, states) => Padding(
///     padding: EdgeInsetsDirectional.only(
///       start: 16.0 * contents.depthOf(entry),
///     ),
///     child: Text(entry.label),
///   ),
/// )
/// ```
///
/// {@category Navigation}
class RawContentsList extends StatefulWidget {
  /// Lists the entries of [contents].
  const RawContentsList({
    super.key,
    required this.contents,
    required this.entryBuilder,
    this.markBuilder,
    this.markDuration = const Duration(milliseconds: 200),
    this.markCurve = Curves.ease,
    this.padding = EdgeInsets.zero,
    this.onShown,
    this.mouseCursor,
    this.semanticLabel,
  });

  /// What the builder of the [RawContents] got.
  final RawContentsDetails contents;

  /// Draws an entry, as wide as the list.
  final RawContentsEntryBuilder entryBuilder;

  /// Draws the mark behind the entry that is read, as large as that entry. It
  /// slides from one to the next. Null for none.
  final WidgetBuilder? markBuilder;

  /// How long the mark takes to another entry. With Reduce Motion it is there at
  /// once.
  final Duration markDuration;

  /// How its speed changes.
  final Curve markCurve;

  /// The room round the entries, which scrolls with them.
  final EdgeInsetsGeometry padding;

  /// Called when people went to an entry, such as to close the popover that the
  /// list is in.
  final ValueChanged<RawContentsEntry>? onShown;

  /// The mouse cursor over an entry; null is the one for links.
  final MouseCursor? mouseCursor;

  /// What a screen reader calls the list;
  /// [RawWidgetsLocalizations.contentsLabel] when null.
  final String? semanticLabel;

  @override
  State<RawContentsList> createState() => _RawContentsListState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        IterableProperty<String>('contents', [
          for (final entry in contents.entries) entry.label,
        ]),
      )
      ..add(ObjectFlagProperty.has('entryBuilder', entryBuilder))
      ..add(ObjectFlagProperty.has('markBuilder', markBuilder))
      ..add(
        DiagnosticsProperty<Duration>(
          'markDuration',
          markDuration,
          defaultValue: const Duration(milliseconds: 200),
        ),
      )
      ..add(
        DiagnosticsProperty<Curve>(
          'markCurve',
          markCurve,
          defaultValue: Curves.ease,
        ),
      )
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'padding',
          padding,
          defaultValue: EdgeInsets.zero,
        ),
      )
      ..add(ObjectFlagProperty.has('onShown', onShown))
      ..add(
        DiagnosticsProperty<MouseCursor>(
          'mouseCursor',
          mouseCursor,
          defaultValue: null,
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

class _RawContentsListState extends State<RawContentsList> {
  final _scroll = ScrollController();
  final _column = GlobalKey();

  // Whether a mouse or a finger is on an entry: then the focus stays.
  bool _isPointed = false;

  @override
  void initState() {
    super.initState();
    _follow(atOnce: true);
  }

  @override
  void didUpdateWidget(RawContentsList old) {
    super.didUpdateWidget(old);
    if (old.contents.currentIndex != widget.contents.currentIndex) _follow();
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  // Brings the one that is read into sight, and half an entry round it.
  void _follow({bool atOnce = false}) {
    SchedulerBinding.instance.addPostFrameCallback((_) {
      final column = _column.currentContext?.findRenderObject();
      if (!mounted || !_scroll.hasClients || column is! _RenderColumn) return;
      final place = column.rectOf(widget.contents.currentIndex),
          position = _scroll.position,
          air = place.height / 2,
          top = widget.padding.resolve(Directionality.of(context)).top;
      final to = clampDouble(
        clampDouble(
          position.pixels,
          place.bottom + top + air - position.viewportDimension,
          math.max(
            place.bottom + top + air - position.viewportDimension,
            place.top + top - air,
          ),
        ),
        position.minScrollExtent,
        position.maxScrollExtent,
      );
      if ((to - position.pixels).abs() < .5) return;
      if (atOnce || rawReduceMotionOf(context)) return position.jumpTo(to);
      unawaited(
        position.animateTo(
          to,
          duration: widget.markDuration,
          curve: widget.markCurve,
        ),
      );
    });
  }

  void _show(RawContentsEntry entry) {
    final takesFocus = !_isPointed;
    _isPointed = false;
    unawaited(widget.contents._show(entry, takesFocus: takesFocus));
    widget.onShown?.call(entry);
  }

  @override
  Widget build(BuildContext context) {
    final contents = widget.contents, mark = widget.markBuilder;
    return Semantics(
      container: true,
      role: SemanticsRole.navigation,
      label:
          widget.semanticLabel ??
          RawWidgetsLocalizations.of(context).contentsLabel,
      child: Listener(
        onPointerDown: (_) => _isPointed = true,
        onPointerCancel: (_) => _isPointed = false,
        // The press is told of in the same breath.
        onPointerUp: (_) => scheduleMicrotask(() => _isPointed = false),
        child: SingleChildScrollView(
          controller: _scroll,
          primary: false,
          padding: widget.padding,
          child: TweenAnimationBuilder<double>(
            tween: Tween(end: contents.currentIndex.toDouble()),
            duration: rawReduceMotionOf(context)
                ? Duration.zero
                : widget.markDuration,
            curve: widget.markCurve,
            builder: (context, at, child) => _Column(
              key: _column,
              at: at,
              hasMark: mark != null,
              children: [
                if (mark != null) ExcludeSemantics(child: mark(context)),
                for (final (index, entry) in contents.entries.indexed)
                  RawButton(
                    key: ValueKey((entry, index)),
                    role: RawButtonRole.link,
                    selected: index == contents.currentIndex,
                    semanticSelected: index == contents.currentIndex,
                    mouseCursor: widget.mouseCursor,
                    onPressed: () => _show(entry),
                    builder: (context, states, _) =>
                        widget.entryBuilder(context, entry, states),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Entries under each other, as wide as there is room, with a mark behind them at
// the one that is at [at], or between two.
class _Column extends MultiChildRenderObjectWidget {
  const _Column({
    super.key,
    required this.at,
    required this.hasMark,
    required super.children,
  });

  final double at;
  final bool hasMark;

  @override
  _RenderColumn createRenderObject(BuildContext context) =>
      _RenderColumn(at, hasMark);

  @override
  void updateRenderObject(BuildContext context, _RenderColumn renderObject) =>
      renderObject
        ..at = at
        ..hasMark = hasMark;
}

class _ColumnData extends ContainerBoxParentData<RenderBox> {}

class _RenderColumn extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _ColumnData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _ColumnData> {
  _RenderColumn(this._at, this._hasMark);

  double _at;
  set at(double value) {
    if (value == _at) return;
    _at = value;
    if (_hasMark) markNeedsLayout();
  }

  bool _hasMark;
  set hasMark(bool value) {
    if (value == _hasMark) return;
    _hasMark = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _ColumnData) child.parentData = _ColumnData();
  }

  Iterable<RenderBox> get _entries =>
      _hasMark ? getChildrenAsList().skip(1) : getChildrenAsList();

  // Where the entry [index] is.
  Rect rectOf(int index) {
    final entry = _entries.elementAt(index);
    return (entry.parentData! as _ColumnData).offset & entry.size;
  }

  @override
  double computeMinIntrinsicWidth(double height) => _entries.fold(
    0,
    (most, entry) => math.max(most, entry.getMinIntrinsicWidth(height)),
  );

  @override
  double computeMaxIntrinsicWidth(double height) => _entries.fold(
    0,
    (most, entry) => math.max(most, entry.getMaxIntrinsicWidth(height)),
  );

  @override
  double computeMinIntrinsicHeight(double width) => _entries.fold(
    0,
    (sum, entry) => sum + entry.getMinIntrinsicHeight(width),
  );

  @override
  double computeMaxIntrinsicHeight(double width) => _entries.fold(
    0,
    (sum, entry) => sum + entry.getMaxIntrinsicHeight(width),
  );

  double _widthIn(BoxConstraints constraints) => constraints.hasBoundedWidth
      ? constraints.maxWidth
      : constraints.constrainWidth(getMaxIntrinsicWidth(double.infinity));

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final width = _widthIn(constraints),
        room = BoxConstraints.tightFor(width: width);
    return constraints.constrain(
      Size(
        width,
        _entries.fold(0, (sum, entry) => sum + entry.getDryLayout(room).height),
      ),
    );
  }

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) =>
      defaultComputeDistanceToFirstActualBaseline(baseline);

  @override
  void performLayout() {
    final width = _widthIn(constraints),
        room = BoxConstraints.tightFor(width: width),
        entries = _entries.toList();
    var top = 0.0;
    for (final entry in entries) {
      entry.layout(room, parentUsesSize: true);
      (entry.parentData! as _ColumnData).offset = Offset(0, top);
      top += entry.size.height;
    }
    size = constraints.constrain(Size(width, top));
    if (!_hasMark || entries.isEmpty) return;
    final at = clampDouble(_at, 0, entries.length - 1),
        place = Rect.lerp(
          rectOf(at.floor()),
          rectOf(at.ceil()),
          at - at.floor(),
        )!;
    firstChild!.layout(BoxConstraints.tight(place.size));
    (firstChild!.parentData! as _ColumnData).offset = place.topLeft;
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
