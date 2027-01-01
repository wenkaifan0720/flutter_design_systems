import 'package:flutter/physics.dart' show nearEqual;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show rawReduceMotionOf;

import 'models.dart' show Place;
import 'page_turn.dart' show PlaceOfPage;
import 'studio/studio.dart' show StudioContext;

/// The key of the scroll view that a place's page is read in. With it the place
/// stands where it was left as one comes back to it. What lies in the scroll view
/// goes into an [InsidePage].
extension KeptPlace on BuildContext {
  /// Null in a page that was opened in a place: that one begins at its top.
  Key? get scrollKey => _keyOf(#page);

  Key? _keyOf(Object list) => switch (PlaceOfPage.ownOf(this)) {
    final place? when Place.tabs.contains(place) => PageStorageKey((
      place,
      list,
      host.begun[place],
    )),
    _ => null,
  };

  /// How far down the place's page was left; 0 for a page that begins at its top.
  double get leftAt => host.leftAt[PlaceOfPage.ownOf(this)] ?? 0;
}

/// A page and its bar, which looks another way once the page has gone under it. The
/// page of a place that was left so has done that from its first frame.
class UnderBar extends StatefulWidget {
  /// [builder] is told whether the page is under its bar.
  const UnderBar({super.key, required this.builder});

  /// Builds both.
  final Widget Function(BuildContext context, bool under) builder;

  @override
  State<UnderBar> createState() => _UnderBarState();
}

class _UnderBarState extends State<UnderBar> {
  late bool _under = context.leftAt > 0;

  // What is turned to the side, such as the stages of Tasks, has lists of its own.
  bool _scrolled(ScrollMetrics list, int depth) {
    if (list.axis == Axis.vertical && depth <= 1) {
      final under = list.extentBefore > 0;
      if (under != _under) setState(() => _under = under);
    }
    return false;
  }

  @override
  Widget build(BuildContext context) =>
      NotificationListener<ScrollMetricsNotification>(
        onNotification: (at) => _scrolled(at.metrics, at.depth),
        // Not a start or an end: a layout may bring those about, where nothing can be
        // built, and they move nothing.
        child: NotificationListener<ScrollUpdateNotification>(
          onNotification: (at) => _scrolled(at.metrics, at.depth),
          child: widget.builder(context, _under),
        ),
      );
}

/// One of several lists on a place's page, each of which stands where it was left:
/// the stages of Tasks, the halves of a wide page.
class KeptList extends StatelessWidget {
  /// [child] scrolls, and is the page's only list of that [name].
  KeptList(this.name, {required this.child}) : super(key: ValueKey(name));

  /// What tells it from the others.
  final Object name;

  /// The list.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final list = KeyedSubtree(key: context._keyOf(name), child: child);
    final storage = PlaceOfPage.storageOf(context);
    return storage == null ? list : PageStorage(bucket: storage, child: list);
  }
}

/// What lies in the scroll view of a place's page.
///
/// That scroll view has a [PageStorageKey], and Flutter gives every scroll view in
/// it the same place in the [PageStorage]: a row of chips pulled sideways would
/// say how far the page is scrolled. In here they have a storage of their own.
///
/// It is drawn once and moved, too: a [SingleChildScrollView] would draw all of it
/// anew for every step it scrolls.
class InsidePage extends StatefulWidget {
  /// [child] is what the page scrolls.
  const InsidePage({super.key, required this.child});

  /// What the page scrolls.
  final Widget child;

  @override
  State<InsidePage> createState() => _InsidePageState();
}

class _InsidePageState extends State<InsidePage> {
  final _storage = PageStorageBucket();

  @override
  Widget build(BuildContext context) {
    // A page that scrolls has only moved: it isn't drawn anew for that.
    final page = RepaintBoundary(child: widget.child);
    return PlaceOfPage.ownOf(context) == null
        ? page
        : PageStorage(bucket: _storage, child: page);
  }
}

/// Round what a page scrolls in ([SingleChildScrollView], [CustomScrollView]),
/// which scrolls by a [PageScroll] then, on a computer too.
///
/// One that has a controller of its own makes that a [PageScroll]. The list in a
/// [NestedScrollView] is left to that one, which scrolls it with its head.
class StandsAtItsEnd extends StatefulWidget {
  /// [child] scrolls by the [PrimaryScrollController].
  const StandsAtItsEnd({super.key, required this.child});

  /// The page.
  final Widget child;

  @override
  State<StandsAtItsEnd> createState() => _StandsAtItsEndState();
}

class _StandsAtItsEndState extends State<StandsAtItsEnd> {
  final _scroll = PageScroll();
  late bool _isNested;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _isNested =
        context.findAncestorWidgetOfExactType<NestedScrollView>() != null;
    if (!_isNested) _scroll.standIn(context);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _isNested
      ? widget.child
      : PrimaryScrollController(
          controller: _scroll,
          automaticallyInheritForPlatforms: TargetPlatform.values.toSet(),
          child: widget.child,
        );
}

/// Scrolls a page whose layout never moves it: one that got shorter while it was
/// away stands at its end from the first frame, where Flutter would pull it back to
/// there, and one that a finger holds past its end, or that springs back from
/// there, goes on as if nothing had been laid out. Flutter sets a
/// [SingleChildScrollView] to its end then, and lets it run on from there, back into
/// the page.
class PageScroll extends ScrollController with StandsIn {
  @override
  ScrollPosition createScrollPosition(
    ScrollPhysics physics,
    ScrollContext context,
    ScrollPosition? oldPosition,
  ) => _PagePosition(
    physics: physics,
    context: context,
    oldPosition: oldPosition,
    initialPixels: initialScrollOffset,
    keepScrollOffset: keepScrollOffset,
    debugLabel: debugLabel,
  );
}

/// What scrolls a page by itself, and goes to its top with it ([standIn]).
mixin StandsIn on ScrollController {
  ScrollController? _around;

  /// Makes the [PrimaryScrollController] that [context] is under scroll what this
  /// one does: a tap on an iPhone's status bar leads that one to its top. A page
  /// asks for it in [State.didChangeDependencies].
  void standIn(BuildContext context) {
    final around = PrimaryScrollController.shouldInherit(context, Axis.vertical)
        ? PrimaryScrollController.maybeOf(context)
        : null;
    if (around == _around) return;
    for (final list in positions) {
      _around?.detach(list);
      around?.attach(list);
    }
    _around = around;
  }

  @override
  void attach(ScrollPosition position) {
    super.attach(position);
    _around?.attach(position);
  }

  @override
  void detach(ScrollPosition position) {
    _around?.detach(position);
    super.detach(position);
  }
}

class _PagePosition extends ScrollPositionWithSingleContext {
  _PagePosition({
    required super.physics,
    required super.context,
    super.oldPosition,
    super.initialPixels,
    super.keepScrollOffset,
    super.debugLabel,
  });

  /// Whether it stays at its end as the room for it changes, as a chat does over
  /// a keyboard that comes up.
  bool keepsEnd = false;

  /// Whether what it scrolls got longer or shorter in this layout: it slides to
  /// what is added.
  bool changed = false;
  bool _wasAtEnd = false;

  // What is in it is laid out before this in a [SingleChildScrollView], and after
  // it in a [ListView]: whether that [changed] is known at the end alone.
  @override
  bool applyViewportDimension(double viewportDimension) {
    _wasAtEnd = keepsEnd && _isAtEnd(this);
    return super.applyViewportDimension(viewportDimension);
  }

  @override
  bool applyContentDimensions(double minScrollExtent, double maxScrollExtent) {
    final stays = _wasAtEnd && !changed && !_isPastAnEnd;
    _wasAtEnd = changed = false;
    // A list lays its rows out again where it stands now.
    if (stays && pixels != maxScrollExtent) {
      correctPixels(maxScrollExtent);
      super.applyContentDimensions(minScrollExtent, maxScrollExtent);
      return false;
    }
    // It is laid out for the first time, at the place that was kept.
    if (!haveDimensions && pixels > maxScrollExtent) {
      correctPixels(maxScrollExtent);
      return false;
    }
    return super.applyContentDimensions(minScrollExtent, maxScrollExtent);
  }

  @override
  void correctBy(double correction) {
    if (!_isPastAnEnd || !_leadsToThatEnd(pixels + correction)) {
      super.correctBy(correction);
    }
  }

  // Whether a finger holds it past an end, or it springs back from there.
  bool get _isPastAnEnd =>
      haveDimensions &&
      outOfRange &&
      switch (activity) {
        DragScrollActivity() ||
        HoldScrollActivity() ||
        BallisticScrollActivity() => true,
        _ => false,
      };

  // Whether [to] is the end it is past, or that end now that the page has grown. A
  // page that got shorter is set to its end.
  bool _leadsToThatEnd(double to) => pixels < minScrollExtent
      ? nearEqual(to, minScrollExtent, .01)
      : to >= maxScrollExtent - .01;
}

bool _isAtEnd(ScrollPosition page) =>
    page.haveDimensions && page.pixels >= page.maxScrollExtent - 1;

/// What was written, on a page under other things: the page opens at its end, as
/// a chat does, follows to what is added there, and stands where it was once
/// this has gone.
class OpensAtEnd extends StatefulWidget {
  /// [child], with [count] things written in it.
  const OpensAtEnd({
    super.key,
    required this.count,
    required this.own,
    required this.child,
  });

  /// How much there is in it.
  final int count;

  /// Whether the last one is the reader's own.
  final bool own;

  /// What was written.
  final Widget child;

  @override
  State<OpensAtEnd> createState() => _OpensAtEndState();
}

class _OpensAtEndState extends State<OpensAtEnd> {
  ScrollPosition? page;

  /// Where the page stood before.
  double before = 0;

  /// Whether it goes to its end however far that is.
  bool follows = false;
  int runs = 0;

  @override
  void initState() {
    super.initState();
    final position = context
        .findAncestorStateOfType<ScrollableState>()
        ?.position;
    if (position == null || position.axis != Axis.vertical) return;
    page = position;
    if (position is _PagePosition) position.keepsEnd = true;
    if (position.hasPixels) before = position.pixels;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) position.jumpTo(position.maxScrollExtent);
    });
  }

  @override
  void didUpdateWidget(OpensAtEnd oldWidget) {
    super.didUpdateWidget(oldWidget);
    // To what the reader adds, from wherever they are.
    if (widget.own && widget.count > oldWidget.count) follows = true;
  }

  Future<void> _follow({required bool wasAtEnd}) async {
    final page = this.page;
    if (!mounted || page == null || !follows && !wasAtEnd) return;
    final end = page.maxScrollExtent;
    if (page.pixels >= end - .5) return;
    if (rawReduceMotionOf(context)) return page.jumpTo(end);
    follows = true;
    final run = ++runs;
    await page.animateTo(
      end,
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
    );
    if (run == runs) follows = false;
  }

  @override
  void dispose() {
    // The page stays, with something else on it.
    if (page case final _PagePosition page) page.keepsEnd = false;
    if (page case final page? when page.hasPixels) page.correctPixels(before);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      NotificationListener<SizeChangedLayoutNotification>(
        onNotification: (_) {
          // The page has the length that it had before.
          final page = this.page, wasAtEnd = page != null && _isAtEnd(page);
          if (page is _PagePosition) page.changed = true;
          WidgetsBinding.instance.addPostFrameCallback(
            (_) => _follow(wasAtEnd: wasAtEnd),
          );
          return true;
        },
        child: SizeChangedLayoutNotifier(child: widget.child),
      );
}
