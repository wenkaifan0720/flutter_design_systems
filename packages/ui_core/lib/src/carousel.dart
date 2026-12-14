/// A carousel, headless: slides on a [PageView] with the controls a design
/// system lays out (previous, next, a dot per slide, play and pause, and
/// where the slides are as they move). One that loops goes round: next on
/// the last slide turns on to the first, as a swipe past it does. The arrows
/// turn it while the keyboard is on it; autoplay pauses under a pointer or
/// the keyboard and stays off under Reduce Motion; a screen reader hears
/// "Slide 2 of 5", and is told it when a turn it did not start by autoplay
/// lands. An app drives it from outside, and builds its own pager, through a
/// [RawCarouselController].
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'focus_shown.dart';
import 'internal/announce.dart';
import 'localizations.dart';
import 'motion.dart';

/// Drives a [RawCarousel] from outside, as a [PageController] drives a
/// [PageView]: an app's own pager turns the carousel with [animateToPage],
/// [jumpToPage], [nextPage] and [previousPage], and follows it through
/// [page], which its listeners hear change, and [position], which moves with
/// a swipe.
///
/// A carousel given one starts on its [page]; given another in its place, it
/// turns at once to the new one's [page]. Before a carousel takes it, and
/// after, [page] holds the slide last shown ([initialPage] at first) and the
/// turns do nothing ([hasClients]). It drives one carousel at a time.
///
/// The caller makes it and disposes it, after the carousel has gone, as a
/// [PageController]; a carousel never disposes the one it is given.
///
/// A carousel with your own pager, a dot per slide between previous and next
/// (for dots that follow a swipe as it moves, read [position] in a
/// [ValueListenableBuilder]):
///
/// ```dart
/// Column(
///   children: [
///     Expanded(
///       child: RawCarousel(
///         controller: controller,
///         itemCount: 3,
///         itemBuilder: (context, index) =>
///             Center(child: Text('Slide $index')),
///       ),
///     ),
///     ListenableBuilder(
///       listenable: controller,
///       builder: (context, _) => Row(
///         mainAxisAlignment: MainAxisAlignment.center,
///         children: [
///           RawButton(
///             onPressed: controller.page > 0 ? controller.previousPage : null,
///             semanticLabel: 'Previous',
///             builder: (context, states, _) => const Text('<'),
///           ),
///           for (var i = 0; i < 3; i++)
///             RawButton(
///               onPressed: () => controller.animateToPage(i),
///               semanticLabel: 'Slide ${i + 1}',
///               builder: (context, states, _) =>
///                   Text(i == controller.page ? '●' : '○'),
///             ),
///           RawButton(
///             onPressed: controller.page < 2 ? controller.nextPage : null,
///             semanticLabel: 'Next',
///             builder: (context, states, _) => const Text('>'),
///           ),
///         ],
///       ),
///     ),
///   ],
/// )
/// ```
///
/// {@category Controls}
class RawCarouselController extends ChangeNotifier {
  /// A controller whose carousel starts on [initialPage].
  RawCarouselController({this.initialPage = 0})
    : assert(initialPage >= 0),
      _page = initialPage,
      _position = ValueNotifier<double>(initialPage.toDouble());

  /// The slide a carousel given this controller first starts on.
  final int initialPage;

  /// The slide shown: the one the carousel's `onPageChanged` last gave, so
  /// it changes as a turn or a swipe passes half way. Its change is told to
  /// the controller's listeners.
  int get page => _page;
  int _page;

  /// Where the slides are, in slides, as they move, as
  /// [RawCarouselDetails.position] gives it: 1.5 is half way from slide 1 to
  /// slide 2.
  ///
  /// It is the fractional page, a double, not a [ScrollPosition].
  ValueListenable<double> get position => _position;
  final ValueNotifier<double> _position;

  final List<_RawCarouselState> _carousels = [];

  /// Whether a carousel has this controller: until one has, the turns do
  /// nothing.
  bool get hasClients => _carousels.isNotEmpty;

  _RawCarouselState? get _carousel {
    assert(ChangeNotifier.debugAssertNotDisposed(this));
    assert(
      _carousels.length < 2,
      'A RawCarouselController drives one RawCarousel at a time; '
      '${_carousels.length} have this one.',
    );
    return _carousels.isEmpty ? null : _carousels.first;
  }

  /// Turns the carousel to [page] on [motion], or on the carousel's own
  /// [RawCarousel.motion] when null; under reduced motion it lands at once.
  /// A carousel that loops goes round the nearer way. A page past either end
  /// is that end. The future ends when the turn does: landed, taken over by
  /// another turn or a swipe, or gone with the carousel.
  Future<void> animateToPage(int page, {RawMotion? motion}) =>
      _carousel?._goTo(page, motion: motion) ?? Future<void>.value();

  /// Shows [page] at once, with no motion.
  void jumpToPage(int page) {
    final carousel = _carousel;
    if (carousel != null) {
      unawaited(carousel._goTo(page, motion: RawMotion.none));
    }
  }

  /// Turns on one slide, as the carousel's next control does: at the last
  /// slide, round to the first when the carousel loops, else nothing.
  Future<void> nextPage({RawMotion? motion}) =>
      _carousel?._turn(1, motion: motion) ?? Future<void>.value();

  /// Turns back one slide, as the carousel's previous control does: at the
  /// first slide, round to the last when the carousel loops, else nothing.
  Future<void> previousPage({RawMotion? motion}) =>
      _carousel?._turn(-1, motion: motion) ?? Future<void>.value();

  // Told by the carousel: the slide shown, and where the slides are.
  void _show(int page) {
    if (page == _page) return;
    _page = page;
    notifyListeners();
  }

  @override
  void dispose() {
    _position.dispose();
    super.dispose();
  }

  @override
  String toString() => '${describeIdentity(this)}(page: $_page)';
}

/// What a carousel's controls act on.
///
/// {@category Controls}
@immutable
class RawCarouselDetails {
  /// The controls; the carousel makes them.
  const RawCarouselDetails({
    required this.page,
    required this.count,
    required this.position,
    required this.previous,
    required this.next,
    required this.goToPage,
    required this.playing,
    required this.togglePlay,
    required this.focused,
  });

  /// The slide shown.
  final int page;

  /// How many slides there are.
  final int count;

  /// Where the slides are, in slides, as they move: 1.5 is half way from
  /// slide 1 to slide 2, so a design system's dots can follow a swipe. A
  /// carousel that loops runs from 0 up to [count] and wraps: 2.5 of 3 is
  /// half way from the last slide to the first.
  final ValueListenable<double> position;

  /// Turns back; null at the first slide of a carousel that does not loop.
  final VoidCallback? previous;

  /// Turns on; null at the last slide of a carousel that does not loop.
  final VoidCallback? next;

  /// Shows a slide (a dot's press).
  final ValueChanged<int> goToPage;

  /// Whether autoplay is running now.
  final bool playing;

  /// Plays or pauses; null when it has no autoplay.
  final VoidCallback? togglePlay;

  /// Whether the keyboard is on the slides (their focus ring).
  final bool focused;
}

/// Slides [itemBuilder] builds, [itemCount] of them.
///
/// The frame's shape is the design system's to hold. The slides are cut at
/// the viewport's edge as [clipBehavior] says, square by default, so a slide
/// whose corners are rounded shows square ones mid-swipe where it crosses
/// that edge. A design system with a rounded frame clips the `viewport` it
/// gets in [layoutBuilder] to that shape (a `ClipRRect` around it).
///
/// ```dart
/// RawCarousel(
///   itemCount: 3,
///   itemBuilder: (context, index) => Text('Slide $index'),
/// )
/// ```
///
/// {@category Controls}
class RawCarousel extends StatefulWidget {
  /// A carousel of [itemCount] slides.
  const RawCarousel({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.layoutBuilder,
    this.controller,
    this.initialPage = 0,
    this.viewportFraction = 1,
    this.loop = false,
    this.autoplayInterval,
    this.onPageChanged,
    this.focusable = true,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
    this.slideLabel,
    this.motion = _turnMotion,
    this.clipBehavior = Clip.hardEdge,
    this.mouseCursor,
    this.slidePadding = EdgeInsets.zero,
  }) : assert(itemCount >= 0),
       assert(initialPage >= 0),
       assert(
         controller == null || initialPage == 0,
         'Give the controller its initialPage: '
         'RawCarouselController(initialPage: ...).',
       ),
       assert(viewportFraction > 0);

  /// The cursor over the slides (hovered); a [WidgetStateMouseCursor] resolves per state.
  /// Null: the one under it.
  final MouseCursor? mouseCursor;

  /// How many slides there are.
  final int itemCount;

  /// Builds slide `index`.
  final IndexedWidgetBuilder itemBuilder;

  /// Lays out the slides (`viewport`) with the controls; null: the slides
  /// alone (a swipe, the arrow keys and a screen reader still turn them).
  final Widget Function(
    BuildContext context,
    Widget viewport,
    RawCarouselDetails controls,
  )?
  layoutBuilder;

  /// Turns the carousel from outside and follows it, for an app's own pager;
  /// null: the carousel keeps its own. Given one, the carousel starts on the
  /// controller's page, and [initialPage] stays 0.
  final RawCarouselController? controller;

  /// The slide it starts on, without a [controller].
  final int initialPage;

  /// Each slide's share of the view (under 1 shows the neighbours).
  final double viewportFraction;

  /// Whether it goes round: next at the last slide turns on to the first
  /// (and a swipe past it does), previous at the first back to the last.
  final bool loop;

  /// How long each slide shows while it plays; null: it does not play.
  final Duration? autoplayInterval;

  /// Called when the slide shown changes.
  final ValueChanged<int>? onPageChanged;

  /// Whether the slides are a tab stop the arrows turn.
  final bool focusable;

  /// The node that holds the slides' keyboard focus.
  ///
  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// Whether the slides take focus when they first appear (with
  /// [focusable]).
  final bool autofocus;

  /// What a screen reader calls the carousel; null:
  /// [RawWidgetsLocalizations.carouselLabel].
  final String? semanticLabel;

  /// What a screen reader calls slide `index` of `count`; null:
  /// [RawWidgetsLocalizations.carouselSlideLabel]. `index` counts from 0,
  /// as the carousel's pages do: the first slide is index 0, which reads
  /// "Slide 1".
  final String Function(int index, int count)? slideLabel;

  /// How a turn moves (an arrow, a dot, a key, autoplay): a duration on a
  /// curve, by default 350 ms on [Curves.easeInOutCubic], a spring
  /// ([RawMotion.spring]), or [RawMotion.none], which lands at once. A turn
  /// either way runs on the same duration and curve. A swipe settles on the
  /// page physics, as a [PageView]'s does. Under reduced motion
  /// (when [RawMotionScope.of] is not [RawMotionMode.full]) a turn lands at
  /// once.
  final RawMotion motion;

  static const RawMotion _turnMotion = RawMotion.timed(
    duration: Duration(milliseconds: 350),
    curve: Curves.easeInOutCubic,
  );

  /// How the slides are cut at the viewport's edge, as
  /// [PageView.clipBehavior]: [Clip.hardEdge], a square cut, by default.
  /// [Clip.none] lets a moving slide paint past the edge, for slides that
  /// run to the screen's edge, or inside a frame the design system clips
  /// itself.
  final Clip clipBehavior;

  /// Room round each slide inside its page, as for a slide's shadow that the
  /// page must hold. A swipe turns at half the slide, not half the page: let
  /// go past half the slide and the next one comes, as on a carousel whose
  /// slide fills its page. Nothing by default.
  final EdgeInsetsGeometry slidePadding;

  @override
  State<RawCarousel> createState() => _RawCarouselState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<MouseCursor>(
        'mouseCursor',
        mouseCursor,
        defaultValue: null,
      ),
    );
    properties
      ..add(IntProperty('itemCount', itemCount))
      ..add(
        ObjectFlagProperty<IndexedWidgetBuilder>.has(
          'itemBuilder',
          itemBuilder,
        ),
      )
      ..add(
        ObjectFlagProperty<
          Widget Function(
            BuildContext context,
            Widget viewport,
            RawCarouselDetails controls,
          )
        >.has('layoutBuilder', layoutBuilder),
      )
      ..add(
        DiagnosticsProperty<RawCarouselController>(
          'controller',
          controller,
          defaultValue: null,
        ),
      )
      ..add(IntProperty('initialPage', initialPage, defaultValue: 0))
      ..add(
        DoubleProperty('viewportFraction', viewportFraction, defaultValue: 1),
      )
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'slidePadding',
          slidePadding,
          defaultValue: EdgeInsets.zero,
        ),
      )
      ..add(
        FlagProperty('loop', value: loop, ifTrue: 'loop', defaultValue: false),
      )
      ..add(
        DiagnosticsProperty<Duration>(
          'autoplayInterval',
          autoplayInterval,
          defaultValue: null,
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<int>>.has(
          'onPageChanged',
          onPageChanged,
        ),
      )
      ..add(
        FlagProperty(
          'focusable',
          value: focusable,
          ifFalse: 'focusable: false',
          defaultValue: true,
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
        FlagProperty(
          'autofocus',
          value: autofocus,
          ifTrue: 'autofocus',
          defaultValue: false,
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        ObjectFlagProperty<String Function(int index, int count)>.has(
          'slideLabel',
          slideLabel,
        ),
      )
      ..add(
        DiagnosticsProperty<RawMotion>(
          'motion',
          motion,
          defaultValue: _turnMotion,
        ),
      )
      ..add(
        EnumProperty<Clip>(
          'clipBehavior',
          clipBehavior,
          defaultValue: Clip.hardEdge,
        ),
      );
  }
}

class _RawCarouselState extends State<RawCarousel> {
  String _slideLabel(int index, int count) =>
      (widget.slideLabel ??
      RawWidgetsLocalizations.of(context).carouselSlideLabel)(index, count);

  // A carousel that loops runs on pages without end: page p shows slide
  // p mod count, starting this many rounds in so it can go back as far.
  static const _rounds = 10000;

  bool get _looping => widget.loop && widget.itemCount > 1;

  int _pageFor(int slide) =>
      _looping ? _rounds * widget.itemCount + slide : slide;

  int _slideOf(int page) => _looping ? page % widget.itemCount : page;

  late final PageController _pages = PageController(
    initialPage: _pageFor(_page),
    viewportFraction: widget.viewportFraction,
  )..addListener(_moved);
  // The slide shown: the controller's, or initialPage, to start.
  late int _page = widget.controller?.page ?? widget.initialPage;
  late final ValueNotifier<double> _position = ValueNotifier(_page.toDouble());
  FocusNode? _ownSlides;
  FocusNode get _slides =>
      widget.focusNode ??
      (_ownSlides ??= FocusNode(debugLabel: 'RawCarousel slides'));
  bool _slidesFocused = false;
  bool _playing = true;
  bool _playChosen = false;
  bool _hovered = false;
  bool _dragging = false;
  // The page at rest as the drag under way began.
  double? _dragFrom;
  bool _focusWithin = false;
  // The slides' focus, shown as a browser's :focus-visible shows it. Made
  // with the carousel, not at its first focus: it hears which input came
  // last from then on, the key that brings the focus too.
  bool _focused = false;
  late final RawFocusShown _focus;
  Timer? _timer;

  bool get _still => rawReduceMotionOf(context);

  bool get _running =>
      widget.autoplayInterval != null &&
      _playing &&
      !_hovered &&
      !_dragging &&
      !_focusWithin &&
      widget.itemCount > 1;

  @override
  void initState() {
    super.initState();
    _focus = RawFocusShown((on) => setState(() => _focused = on));
    widget.controller?._carousels.add(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _followStill();
    _schedule();
  }

  bool? _wasStill;

  // Reduce Motion: no autoplay unless the reader presses play. Followed in
  // build as well: iOS's Reduce Motion changing comes as a build alone.
  void _followStill() {
    final still = _still;
    if (still == _wasStill) return;
    _wasStill = still;
    if (!_playChosen) _playing = !still;
    _schedule();
  }

  @override
  void didUpdateWidget(RawCarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    final controller = widget.controller;
    if (oldWidget.controller != controller) {
      oldWidget.controller?._carousels.remove(this);
      controller?._carousels.add(this);
      // A controller in another's place: show its page, after this frame,
      // as its own listeners may build in it.
      if (controller != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted || widget.controller != controller) return;
          controller._position.value = _position.value;
          if (controller.page != _page) {
            _goTo(controller.page, motion: RawMotion.none);
          }
        });
      }
    }
    if (oldWidget.loop != widget.loop ||
        oldWidget.itemCount != widget.itemCount) {
      // Pages and slides now pair differently: stay on the slide shown.
      _page = widget.itemCount == 0 ? 0 : _page.clamp(0, widget.itemCount - 1);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _pages.hasClients) _pages.jumpToPage(_pageFor(_page));
      });
    }
    _schedule();
  }

  @override
  void dispose() {
    widget.controller?._carousels.remove(this);
    _timer?.cancel();
    _focus.dispose();
    _pages.dispose();
    _position.dispose();
    _ownSlides?.dispose();
    super.dispose();
  }

  void _schedule() {
    _timer?.cancel();
    _timer = null;
    final every = widget.autoplayInterval;
    if (every == null || !_running) return;
    _timer = Timer.periodic(every, (_) => _turn(1, wrap: true, autoplay: true));
  }

  void _update(VoidCallback change) {
    setState(change);
    _schedule();
  }

  void _moved() {
    if (!_pages.hasClients || !_pages.position.haveDimensions) return;
    final p = _pages.page;
    if (p == null) return;
    _position.value = _looping ? p % widget.itemCount : p;
    widget.controller?._position.value = _position.value;
  }

  // The page shown, or the one it is nearest while it moves.
  int get _at => _pages.hasClients && _pages.position.haveDimensions
      ? _pages.page!.round()
      : _pageFor(_page);

  // Whether the turn under way is autoplay's, which a screen reader is not
  // told, as a live region turns off while a carousel rotates. A turn from a
  // key, a control, a swipe or the app is told.
  bool _autoplayTurn = false;

  // Turns to [page] on [motion] (null: the carousel's); the future ends when
  // the turn does.
  Future<void> _show(int page, {RawMotion? motion, bool autoplay = false}) {
    if (!_pages.hasClients) return Future<void>.value();
    _autoplayTurn = autoplay;
    switch (motion ?? widget.motion) {
      case _ when _still:
      case RawNoMotion():
      case RawTimedMotion(duration: Duration.zero):
        _pages.jumpToPage(page);
        return Future<void>.value();
      case RawTimedMotion(:final duration, :final curve):
        return _pages.animateToPage(page, duration: duration, curve: curve);
      case final RawSpringMotion spring:
        return _springTo(page, spring.spring);
    }
  }

  // Turns to [page] on [spring], keeping a turn's momentum: page by page as
  // a PageView lays them, so the target is the page's pixels.
  Future<void> _springTo(int page, SpringDescription spring) {
    final position = _pages.position;
    final at = _pages.page;
    if (position is! ScrollPositionWithSingleContext || at == null) {
      _pages.jumpToPage(page);
      return Future<void>.value();
    }
    final pixels =
        position.pixels +
        (page - at) * position.viewportDimension * widget.viewportFraction;
    final turn = _turning = _SpringTurn(
      position,
      rawSpringSimulation(
        spring,
        from: position.pixels,
        to: pixels,
        velocity: _turning?.velocity ?? 0,
      ),
      position.context.vsync,
      false,
    );
    position.beginActivity(turn);
    return turn.ended;
  }

  // The last spring turn, so a turn retargeted mid-way keeps its momentum
  // (none once it has settled or a swipe took over).
  _SpringTurn? _turning;

  Future<void> _goTo(int slide, {RawMotion? motion}) {
    final n = widget.itemCount;
    if (n == 0) return Future<void>.value();
    final to = slide.clamp(0, n - 1);
    if (!_looping) return _show(to, motion: motion);
    // Round the nearer way.
    final at = _at;
    var by = to - at % n;
    if (by > n / 2) by -= n;
    if (by < -n / 2) by += n;
    return _show(at + by, motion: motion);
  }

  Future<void> _turn(
    int by, {
    bool wrap = false,
    RawMotion? motion,
    bool autoplay = false,
  }) {
    if (_looping) return _show(_at + by, motion: motion, autoplay: autoplay);
    final n = widget.itemCount;
    var to = _page + by;
    if (to < 0 || to >= n) {
      if (!(widget.loop || wrap) || n == 0) return Future<void>.value();
      to = to % n;
    }
    return _show(to, motion: motion, autoplay: autoplay);
  }

  KeyEventResult _key(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.arrowRight) {
      _turn(rtl ? -1 : 1);
    } else if (key == LogicalKeyboardKey.arrowLeft) {
      _turn(rtl ? 1 : -1);
    } else if (key == LogicalKeyboardKey.home) {
      _goTo(0);
    } else if (key == LogicalKeyboardKey.end) {
      _goTo(widget.itemCount - 1);
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    _followStill();
    final n = widget.itemCount;
    // The room round a slide along the way it turns, both sides.
    final room = widget.slidePadding
        .resolve(Directionality.maybeOf(context))
        .horizontal;
    final viewport = Focus(
      focusNode: _slides,
      autofocus: widget.autofocus && widget.focusable,
      canRequestFocus: widget.focusable,
      skipTraversal: !widget.focusable,
      includeSemantics: false,
      onKeyEvent: _key,
      onFocusChange: (on) {
        setState(() => _slidesFocused = on);
        _focus.onFocusChange(on);
      },
      child: NotificationListener<ScrollNotification>(
        onNotification: (n) {
          if (n is ScrollStartNotification && n.dragDetails != null) {
            _autoplayTurn = false;
            _dragFrom = _pages.page?.roundToDouble();
            _update(() => _dragging = true);
          } else if (n is ScrollEndNotification && _dragging) {
            _dragFrom = null;
            _update(() => _dragging = false);
          }
          return false;
        },
        child: PageView.builder(
          controller: _pages,
          itemCount: _looping ? null : n,
          clipBehavior: widget.clipBehavior,
          // Room round a slide: a swipe turns at half the slide.
          pageSnapping: room == 0,
          physics: room == 0
              ? null
              : _SlidePhysics(
                  fraction: widget.viewportFraction,
                  room: room,
                  from: () => _dragFrom,
                ).applyTo(
                  ScrollConfiguration.of(context).getScrollPhysics(context),
                ),
          onPageChanged: (page) {
            final p = _slideOf(page);
            if (!_autoplayTurn) rawAnnounce(context, _slideLabel(p, n));
            setState(() => _page = p);
            widget.controller?._show(p);
            widget.onPageChanged?.call(p);
          },
          itemBuilder: (context, page) {
            final i = _slideOf(page);
            final slide = widget.itemBuilder(context, i);
            return Semantics(
              container: true,
              label: _slideLabel(i, n),
              child: room == 0 && widget.slidePadding == EdgeInsets.zero
                  ? slide
                  : Padding(padding: widget.slidePadding, child: slide),
            );
          },
        ),
      ),
    );
    final controls = RawCarouselDetails(
      page: _page,
      count: n,
      position: _position,
      previous: widget.loop || _page > 0 ? () => unawaited(_turn(-1)) : null,
      next: widget.loop || _page < n - 1 ? () => unawaited(_turn(1)) : null,
      goToPage: (slide) => unawaited(_goTo(slide)),
      playing: _playing && widget.autoplayInterval != null,
      togglePlay: widget.autoplayInterval == null
          ? null
          : () => _update(() {
              _playChosen = true;
              _playing = !_playing;
            }),
      focused: _focused,
    );
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label:
          widget.semanticLabel ??
          RawWidgetsLocalizations.of(context).carouselLabel,
      // The named carousel is the tab stop a screen reader hears, and says
      // when the keyboard is on its slides.
      focusable: widget.focusable,
      focused: widget.focusable ? _slidesFocused : null,
      onFocus: widget.focusable ? _slides.requestFocus : null,
      child: MouseRegion(
        cursor: switch (widget.mouseCursor) {
          null => MouseCursor.defer,
          final cursor => WidgetStateProperty.resolveAs<MouseCursor>(cursor, {
            if (_hovered) WidgetState.hovered,
          }),
        },
        onEnter: (_) => _update(() => _hovered = true),
        onExit: (_) => _update(() => _hovered = false),
        child: Focus(
          canRequestFocus: false,
          skipTraversal: true,
          includeSemantics: false,
          onFocusChange: (on) => _update(() => _focusWithin = on),
          child:
              widget.layoutBuilder?.call(context, viewport, controls) ??
              viewport,
        ),
      ),
    );
  }
}

// A spring turn, and when it ends: landed, taken over by another turn or a
// swipe, or gone with the carousel.
// A PageView's page physics for slides with room round them: a slow swipe
// turns once it passes half the slide (the page less its room), not half the
// page; a fling turns as a page's does.
class _SlidePhysics extends ScrollPhysics {
  const _SlidePhysics({
    required this.fraction,
    required this.room,
    required this.from,
    super.parent,
  });

  final double fraction;
  final double room;
  final double? Function() from;

  @override
  _SlidePhysics applyTo(ScrollPhysics? ancestor) => _SlidePhysics(
    fraction: fraction,
    room: room,
    from: from,
    parent: buildParent(ancestor),
  );

  @override
  Simulation? createBallisticSimulation(
    ScrollMetrics position,
    double velocity,
  ) {
    if ((velocity <= 0 && position.pixels <= position.minScrollExtent) ||
        (velocity >= 0 && position.pixels >= position.maxScrollExtent)) {
      return super.createBallisticSimulation(position, velocity);
    }
    final tolerance = toleranceFor(position);
    final extent = position.viewportDimension * fraction;
    if (extent <= 0) return super.createBallisticSimulation(position, velocity);
    final page = position.pixels / extent;
    final double target;
    if (velocity.abs() > tolerance.velocity) {
      target = (page + 0.5 * velocity.sign).roundToDouble();
    } else {
      final start = from() ?? page.roundToDouble();
      final by = page - start;
      final half = ((extent - room) / 2 / extent).clamp(0.0, 0.5);
      target = start + by.sign * (by.abs() + 1 - half).floorToDouble();
    }
    final pixels = (target * extent).clamp(
      position.minScrollExtent,
      position.maxScrollExtent,
    );
    if (pixels == position.pixels) return null;
    return ScrollSpringSimulation(
      spring,
      position.pixels,
      pixels,
      velocity,
      tolerance: tolerance,
    );
  }

  @override
  bool get allowImplicitScrolling => false;
}

class _SpringTurn extends BallisticScrollActivity {
  _SpringTurn(
    super.delegate,
    super.simulation,
    super.vsync,
    super.shouldIgnorePointer,
  );

  final Completer<void> _ended = Completer<void>();

  Future<void> get ended => _ended.future;

  @override
  void dispose() {
    if (!_ended.isCompleted) _ended.complete();
    super.dispose();
  }
}
