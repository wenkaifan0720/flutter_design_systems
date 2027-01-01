/// The navigation at the side, tabs, page dots, steps, breadcrumbs and page
/// numbers.
library;

import 'package:flutter/foundation.dart';
import 'package:ui_core/ui_core.dart';

import 'component_themes.dart';
import 'parts/style_guard.dart';

import 'dart:math' as math;

import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/widgets.dart';
import 'package:flutter/services.dart';

import 'chrome.dart';
import 'nav.dart';
import 'parts/track.dart';
import 'localizations.dart';
import 'press.dart';
import 'theme.dart';
import 'styled.dart' show comicBorderSide;
import 'parts/cap_label.dart';
import 'parts/nav_items.dart';
import 'knobs.dart' show ComicSpace;

import 'parts/content.dart';
import 'parts/glyph.dart';

import 'parts/corners.dart';

/// The navigation at the side of a desktop, with an icon and a label for each
/// destination.
///
/// ```dart
/// ComicNavigationDrawer(destinations: destinations, selectedIndex: 0, onDestinationSelected: select)
/// ```
class ComicNavigationDrawer extends StatelessWidget {
  /// A drawer with [destinations].
  const ComicNavigationDrawer({
    super.key,
    this.style,
    required this.destinations,
    this.selectedIndex = 0,
    this.onDestinationSelected,
    this.header,
    this.footer,
    this.semanticLabel,
    this.width = 304,
  });

  /// Its style, over [ComicComponentThemes.navigationDrawerStyle].
  ///
  /// Doesn't use `foregroundColor`, `textStyle` and `depth`. Also uses
  /// `shadows` and `tapTargetSize`.
  final ComicStyle? style;

  /// The width beside a page. It leaves at least 56 of the window free.
  final double width;

  /// The destinations, in order.
  final List<ComicNavItem> destinations;

  /// The index of the selected destination.
  final int selectedIndex;

  /// Called with the index of the pressed destination, in place of its own
  /// `onPressed`.
  final ValueChanged<int>? onDestinationSelected;

  /// Something above the destinations, such as the name of the app.
  final Widget? header;

  /// Something below the destinations, such as an account.
  final Widget? footer;

  /// The name for a screen reader; "Main" in the app's language when null.
  final String? semanticLabel;
  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    final look = comicStyleOf([
      style,
      t.components.navigationDrawerStyle,
    ], const {});
    final most = math.max(0.0, MediaQuery.widthOf(context) - 56);
    return comicSized(
      look,
      RawNavigationGroup(
        mode: RawNavigationMode.sidebar,
        selectedIndex: selectedIndex,
        count: destinations.length,
        semanticLabel:
            semanticLabel ?? ComicLocalizations.of(context).mainNavigation,
        child: LimitedBox(
          maxWidth:
              math.min(width, most) + RawNavigationSafeArea.widthOf(context),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: most + RawNavigationSafeArea.widthOf(context),
            ),
            child: ComicStateDecoration(
              decoration: comicBarDecoration(
                look,
                t,
                BoxDecoration(
                  color: look.backgroundColor ?? t.colors.card,
                  // The app bar's rule, so the two meet as one line at the corner.
                  border: BorderDirectional(
                    end:
                        look.side ??
                        BorderSide(
                          color: look.sideColor ?? t.colors.darkModeLine,
                          width: t.borderWidth(3),
                        ),
                  ),
                ),
              ),
              child: RawNavigationSafeArea(
                child: SingleChildScrollView(
                  primary: false,
                  child: Padding(
                    padding:
                        look.padding(Directionality.of(context)) ??
                        const EdgeInsets.all(ComicSpace.near),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (header != null) ...[
                          header!,
                          const SizedBox(height: ComicSpace.gap),
                        ],
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Rows stand apart by more than a print's depth, so the print of the row the keyboard pops
                            // never reaches the next row.
                            for (var i = 0; i < destinations.length; i++) ...[
                              if (i > 0)
                                SizedBox(height: t.focus.gap + t.focus.width),
                              RawNavigationItem(
                                index: i,
                                child: ComicPressable(
                                  look: look,
                                  key: destinations[i].key,
                                  semanticLabel: destinations[i].label,
                                  selected: i == selectedIndex,
                                  onPressed: onDestinationSelected == null
                                      ? destinations[i].onPressed
                                      : () => onDestinationSelected!(i),
                                  outline: WidgetStatePropertyAll(
                                    t.shapes.small,
                                  ),
                                  child: comicDrawerItem(
                                    context,
                                    destinations[i],
                                    on: i == selectedIndex,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        if (footer != null) ...[
                          const SizedBox(height: ComicSpace.gap),
                          footer!,
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(IterableProperty<ComicNavItem>('destinations', destinations))
      ..add(IntProperty('selectedIndex', selectedIndex, defaultValue: 0))
      ..add(
        ObjectFlagProperty<ValueChanged<int>>.has(
          'onDestinationSelected',
          onDestinationSelected,
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(DoubleProperty('width', width, defaultValue: 304));
  }
}

/// Tabs, of which one is selected.
///
/// On a phone they share the full width, in a wider window they are as wide as
/// their labels. Tabs that don't fit scroll.
///
/// ```dart
/// ComicTabBar(tabs: ['All', 'Saved'], selectedIndex: 0, onTap: select)
/// ```
class ComicTabBar extends StatefulWidget {
  /// A bar with [tabs].
  const ComicTabBar({
    this.tabWidgets,
    super.key,
    this.style,
    required this.tabs,
    this.selectedIndex = 0,
    this.onTap,
    this.semanticLabel,
    this.semanticLabels,
  }) : assert(semanticLabels == null || semanticLabels.length == tabs.length);

  /// The labels as widgets, one for each of [tabs]. A screen reader still reads
  /// [tabs].
  final List<Widget>? tabWidgets;

  /// The name of each tab for a screen reader, when it says more than [tabs],
  /// such as "Comments, 2 new".
  final List<String>? semanticLabels;

  /// Its style, over [ComicComponentThemes.tabBarStyle].
  final ComicStyle? style;

  /// The tabs, in order.
  final List<String> tabs;

  /// The index of the selected tab.
  final int selectedIndex;

  /// Called with the index of the pressed tab; null disables all of them.
  final ValueChanged<int>? onTap;

  /// The name for a screen reader.
  final String? semanticLabel;
  @override
  State<ComicTabBar> createState() => _ComicTabBarState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(IterableProperty<String>('tabs', tabs))
      ..add(
        IterableProperty<Widget>('tabWidgets', tabWidgets, defaultValue: null),
      )
      ..add(IntProperty('selectedIndex', selectedIndex, defaultValue: 0))
      ..add(ObjectFlagProperty<ValueChanged<int>>.has('onTap', onTap))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        IterableProperty<String>(
          'semanticLabels',
          semanticLabels,
          defaultValue: null,
        ),
      );
  }
}

class _ComicTabBarState extends State<ComicTabBar>
    with TickerProviderStateMixin {
  RawTabController? _controller;
  bool _still = false;

  int get _chosen => widget.tabs.isEmpty
      ? 0
      : widget.selectedIndex.clamp(0, widget.tabs.length - 1);

  // The thumb slides as Comic's states change: a critically damped spring that settles within 150 ms (to 1% of its
  // travel), no overshoot. With still motion (Reduce Motion, a still theme) it lands within a frame: a cut, never a slide.
  void _make() {
    final old = _controller;
    _controller = RawTabController(
      motion: RawMotion.spring(dampingRatio: 1, stiffness: _still ? 1e6 : 2000),
      length: widget.tabs.length,
      initialIndex: _chosen,
      vsync: this,
    )..addListener(_moved);
    if (old != null) {
      old.removeListener(_moved);
      // The bar lets go of it as it builds with the new one.
      WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final still = ComicMotion.of(context).state == Duration.zero;
    if (_controller == null || still != _still) {
      _still = still;
      _make();
    }
  }

  @override
  void didUpdateWidget(ComicTabBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    final controller = _controller!;
    if (controller.length != widget.tabs.length) {
      _make();
    } else if (controller.index != _chosen) {
      controller.animateTo(_chosen);
    }
  }

  // A press or a key moved the bar: the app chooses. Where it keeps its tab, the thumb goes back to it.
  void _moved() {
    final controller = _controller!;
    if (controller.index == _chosen) return;
    widget.onTap?.call(controller.index);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _controller == controller && controller.index != _chosen) {
        controller.animateTo(_chosen);
      }
    });
  }

  @override
  void dispose() {
    _controller!
      ..removeListener(_moved)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context), c = t.colors;
    final look = comicStyleOf(
      [widget.style, t.components.tabBarStyle],
      {if (widget.onTap == null) WidgetState.disabled},
    );
    final thumbInk =
        look.at({WidgetState.selected}).backgroundColor ?? c.caption;
    // The segmented control's trough at the control corner: a tab heads the panel under it and shares its corner.
    // One rim, tabs of one width side by side with no dividers, the chosen tab a thumb that slides.
    final rim = comicBorderSide(t, look, c.darkModeLine);
    final outer = comicShapeOr(look, t.shapes.small, t, RawCorner.small);
    final inner = ComicTrack.cellShape(outer, rim);
    // An app's size slots set the tabs' height, the trough's with them, never under the tap floor.
    final height = comicSideOf(
      look,
      ComicTrack.fieldHeight(context),
      vertical: true,
    ).clamp(comicTargetOf(context), double.infinity);
    // On a phone, across the width it is given, tabs of one width; from 600 up each tab keeps to its words, as a tab
    // bar on a wide screen does (ui_core's checks holds a tab bar to what its tabs take). It scrolls sideways only
    // when they need more.
    final wide = t.width >= 600;
    // A tab's own width: its words at the reader's text size, the face's padding, and the inset each side.
    final scaler = MediaQuery.textScalerOf(context);
    final face =
        (look.padding(Directionality.of(context)) ??
                const EdgeInsets.symmetric(horizontal: ComicSpace.gap))
            .horizontal;
    final owns = <double>[];
    for (final (i, tab) in widget.tabs.indexed) {
      final drawn = widget.tabWidgets?[i];
      final words = TextPainter(
        text: TextSpan(
          text: drawn is Text ? drawn.data ?? tab : tab,
          style: t.type.title.merge(look.textStyle),
        ),
        textDirection: Directionality.of(context),
        maxLines: 1,
        textScaler: scaler,
      )..layout();
      owns.add((words.width + face + 2 * ComicTrack.inset).ceilToDouble());
      words.dispose();
    }
    final widest = owns.fold(0.0, math.max);
    final enabled = widget.onTap != null;
    // Its box: the width an app's size slots ask, its height never under the tabs'.
    return ConstrainedBox(
      constraints: comicAsksSize(look)
          ? comicSizeBox(look, Size(look.minimumSize?.width ?? 0, height))
          : const BoxConstraints(),
      child: LayoutBuilder(
        builder: (context, box) {
          // Tabs that need more than the row (large text on a phone): the trough's rim holds still at the row's ends and
          // the tabs scroll inside it, each at its own width, so the one past the end shows cut by the rim. From 600 up
          // the trough hugs its tabs at the start.
          final scrolls =
              wide ||
              (box.hasBoundedWidth &&
                  widest * widget.tabs.length + 2 * rim.width > box.maxWidth);
          // Where tabs of one width would cut a name but the names fit, each is as wide as its own and an even part of
          // what is left, so that the row still ends with the page.
          final left =
              box.maxWidth - 2 * rim.width - owns.fold(0.0, (a, b) => a + b);
          final more = scrolls && !wide && left > 0 && widget.tabs.isNotEmpty
              ? left / widget.tabs.length
              : null;
          return Align(
            alignment: AlignmentDirectional.centerStart,
            heightFactor: 1,
            child: ComicTrough(
              shape: outer,
              side: rim,
              fill: look.backgroundColor ?? (c.dark ? c.card : c.control),
              thumb: thumbInk,
              clip: scrolls,
              child: RawTabBar(
                controller: _controller!,
                isScrollable: scrolls,
                semanticLabel:
                    widget.semanticLabel ?? ComicLocalizations.of(context).tabs,
                tabs: [
                  for (final (i, tab) in widget.tabs.indexed)
                    RawTab(
                      label: widget.semanticLabels?[i] ?? tab,
                      enabled: enabled,
                    ),
                ],
                tabBuilder: (context, tab, at) {
                  // A disabled face is screened back toward its paper, as every Comic press is; the thumb stays.
                  return ComicScreened(
                    on: at.states.contains(WidgetState.disabled),
                    child: SizedBox(
                      width: more == null ? null : owns[at.index] + more,
                      height: height,
                      child: ComicTrackCell(
                        // A mouse lays nothing under a name; a press does.
                        states: at.states.difference({WidgetState.hovered}),
                        shape: inner,
                        padding:
                            look.padding(Directionality.of(context)) ??
                            const EdgeInsets.symmetric(
                              horizontal: ComicSpace.gap,
                            ),
                        child: ComicCapLabel(
                          child: comicText(
                            widget.tabWidgets?[at.index] ??
                                Text(widget.tabs[at.index]),
                            t.type.title
                                .merge(look.textStyle)
                                .copyWith(
                                  color:
                                      look.foregroundColor ??
                                      (at.selection > .5
                                          ? c.onCaption
                                          : c.dark
                                          ? c.text
                                          : c.onPaper),
                                ),
                            maxLines: 1,
                          ),
                        ),
                      ),
                    ),
                  );
                },
                // The thumb: the trough's outline moved in by its rim and 2 px, under the chosen tab, painted as the
                // trough's own thumb is.
                indicatorBuilder: (context, thumb) => CustomPaint(
                  painter: _Thumb(
                    inner,
                    thumbInk,
                    EdgeInsets.symmetric(
                      horizontal: ComicTrack.inset,
                      vertical: ComicTrack.inset + rim.width,
                    ),
                    Directionality.of(context),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// A dot for each page, the current one filled. With [onPageChanged] each goes
/// to its page.
///
/// ```dart
/// ComicPageDots(pageCount: 4, selectedIndex: 1, semanticLabel: 'Pages', onPageChanged: select)
/// ```
class ComicPageDots extends StatelessWidget {
  /// Dots for [pageCount] pages.
  const ComicPageDots({
    super.key,
    this.style,
    required this.pageCount,
    required this.selectedIndex,
    required this.semanticLabel,
    this.onPageChanged,
  }) : assert(pageCount >= 0);

  /// Its style, over [ComicComponentThemes.paginationStyle].
  ///
  /// Doesn't use `foregroundColor`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle` and `padding`.
  final ComicStyle? style;

  /// The number of pages.
  final int pageCount;

  /// The index of the current page. The first is 0.
  final int selectedIndex;

  /// The name for a screen reader.
  final String semanticLabel;

  /// Called with the page of the pressed dot; when null, the dots only show the
  /// page.
  final ValueChanged<int>? onPageChanged;
  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    final c = t.colors;
    // The current page is a longer mark, not only a filled one: it reads by its shape as well as its colour.
    const round = 18.0;
    double across(int i) => i == selectedIndex ? 32 : round;
    // A round mark's antialiased rim leaves fewer whole pixels of ink than a square's: the rim is 3 px, so the
    // marks still stand apart from the ground by their ink, not only by their fill.
    final look = comicStyleOf([style, t.components.paginationStyle], const {});
    final current = look.at({WidgetState.selected});
    Widget mark(int i) => Container(
      width: across(i),
      height: 18,
      decoration: ShapeDecoration(
        color: i == selectedIndex
            ? current.backgroundColor ?? c.caption
            : look.backgroundColor ?? (c.dark ? c.card : c.control),
        shape: comicShapeOr(look, t.shapes.full, t, RawCorner.full).copyWith(
          side:
              look.side ??
              BorderSide(
                color: look.sideColor ?? c.darkModeLine,
                width: t.borderWidth(3),
              ),
        ),
      ),
    );
    // The marks stand one gap apart face to face, the current page's longer mark too: a round mark's slot is the floor
    // wide, and the longer mark's is as much wider as it is. The row's ends are the marks' own, so the first mark starts
    // on the column's edge.
    final floor = RawTapTargets.of(context).sizeOn().width;
    final half = ((floor - round) / 2).clamp(0.0, floor);
    EdgeInsetsGeometry slot(int i) => EdgeInsetsDirectional.only(
      start: i == 0 ? 0 : half,
      end: i == pageCount - 1 ? 0 : half,
      top: 13,
      bottom: 13,
    );
    Widget dot(int i) => Padding(padding: slot(i), child: mark(i));
    final choose = onPageChanged;
    if (choose != null && pageCount > 0) {
      return _ChoosingDots(
        count: pageCount,
        selectedIndex: selectedIndex,
        label: semanticLabel,
        onChanged: choose,
        dot: (i, states) => Padding(
          key: ValueKey('page-dot/$i'),
          padding: slot(i),
          child: ComicHighlight(
            states: states,
            shape: comicShapeOr(look, t.shapes.full, t, RawCorner.full),
            ring: false,
            child: mark(i),
          ),
        ),
      );
    }
    return RawValueSemantics(
      label: semanticLabel,
      value: RawWidgetsLocalizations.of(context)
          .positionLabel(pageCount == 0 ? 0 : selectedIndex + 1, pageCount),
      child: ExcludeSemantics(
        child: Wrap(children: [for (var i = 0; i < pageCount; i++) dot(i)]),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(IntProperty('pageCount', pageCount))
      ..add(IntProperty('selectedIndex', selectedIndex))
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(
        ObjectFlagProperty<ValueChanged<int>>.has(
          'onPageChanged',
          onPageChanged,
        ),
      );
  }
}

/// The dots of a [ComicPageDots] that can be pressed.
class _ChoosingDots extends StatefulWidget {
  const _ChoosingDots({
    required this.count,
    required this.selectedIndex,
    required this.label,
    required this.onChanged,
    required this.dot,
  });

  final int count, selectedIndex;
  final String label;
  final ValueChanged<int> onChanged;
  final Widget Function(int i, Set<WidgetState> states) dot;

  @override
  State<_ChoosingDots> createState() => _ChoosingDotsState();
}

class _Step extends Intent {
  const _Step(this.to);

  /// [_first], [_last], or how many pages to go forward.
  final int to;
}

const int _first = -1000, _last = 1000;

class _ChoosingDotsState extends State<_ChoosingDots> {
  late List<GlobalKey> _keys = _make();
  int? _hovered, _down;
  var _focused = false;
  // Focus shows after a key, not after a press of a pointer (a click on the web), as a browser's :focus-visible.
  late final RawFocusShown _focusShown = RawFocusShown((shown) {
    if (mounted && shown != _focused) setState(() => _focused = shown);
  });

  @override
  void dispose() {
    _focusShown.dispose();
    super.dispose();
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      FlagProperty('focusShown', value: _focused, ifTrue: 'focus shown'),
    );
  }

  List<GlobalKey> _make() => [
    for (var i = 0; i < widget.count; i++) GlobalKey(),
  ];

  @override
  void didUpdateWidget(_ChoosingDots old) {
    super.didUpdateWidget(old);
    if (old.count != widget.count) {
      _keys = _make();
      _hovered = _down = null;
    }
  }

  void _go(int i) {
    final next = i.clamp(0, widget.count - 1);
    if (next != widget.selectedIndex) widget.onChanged(next);
  }

  // The mark nearest [global] along the row: every press lands on a page, the gaps between marks included.
  int? _at(Offset global) {
    int? best;
    var gap = double.infinity;
    for (var i = 0; i < _keys.length; i++) {
      final box = _keys[i].currentContext?.findRenderObject();
      if (box is! RenderBox || !box.hasSize) continue;
      final centre = box.localToGlobal(box.size.center(Offset.zero));
      final d = (centre.dx - global.dx).abs();
      if (d < gap) {
        gap = d;
        best = i;
      }
    }
    return best;
  }

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final at = widget.selectedIndex, count = widget.count;
    final words = RawWidgetsLocalizations.of(context);
    String value(int i) => words.positionLabel(i + 1, count);
    return Semantics(
      container: true,
      slider: true,
      label: widget.label,
      value: value(at),
      increasedValue: at + 1 < count ? value(at + 1) : null,
      decreasedValue: at > 0 ? value(at - 1) : null,
      onIncrease: at + 1 < count ? () => _go(at + 1) : null,
      onDecrease: at > 0 ? () => _go(at - 1) : null,
      child: FocusableActionDetector(
        mouseCursor: SystemMouseCursors.click,
        onFocusChange: _focusShown.onFocusChange,
        onShowHoverHighlight: (v) {
          if (!v) setState(() => _hovered = null);
        },
        shortcuts: {
          const SingleActivator(LogicalKeyboardKey.arrowLeft): _Step(
            rtl ? 1 : -1,
          ),
          const SingleActivator(LogicalKeyboardKey.arrowRight): _Step(
            rtl ? -1 : 1,
          ),
          const SingleActivator(LogicalKeyboardKey.home): const _Step(_first),
          const SingleActivator(LogicalKeyboardKey.end): const _Step(_last),
        },
        actions: {
          _Step: CallbackAction<_Step>(
            onInvoke: (step) => _go(switch (step.to) {
              _first => 0,
              _last => count - 1,
              final by => at + by,
            }),
          ),
        },
        child: MouseRegion(
          onHover: (e) {
            // Not a finger's hover: the web sends one as a finger lifts, and no
            // exit follows it.
            if (e.kind == PointerDeviceKind.touch) return;
            final i = _at(e.position);
            if (i != _hovered) setState(() => _hovered = i);
          },
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            // A screen reader adjusts the row; a tap at its middle would land on whichever page stood there.
            excludeFromSemantics: true,
            onTapDown: (d) => setState(() => _down = _at(d.globalPosition)),
            onTapCancel: () => setState(() => _down = null),
            onTapUp: (d) {
              final i = _at(d.globalPosition);
              setState(() => _down = null);
              if (i != null) _go(i);
            },
            child: ComicHighlight(
              states: {if (_focused) WidgetState.focused},
              shape: t.shapes.full,
              tint: false,
              child: ExcludeSemantics(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var i = 0; i < count; i++)
                      KeyedSubtree(
                        key: _keys[i],
                        child: widget.dot(i, {
                          if (_hovered == i) WidgetState.hovered,
                          if (_down == i) WidgetState.pressed,
                          if (i == at) WidgetState.selected,
                        }),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Numbered steps along a line: completed ones are checked, the current one is
/// filled.
///
/// ```dart
/// ComicStepProgress(count: 3, currentStep: 1, name: Text('Your order'))
/// ```
class ComicStepProgress extends StatelessWidget {
  /// Steps up to [currentStep].
  const ComicStepProgress({
    super.key,
    this.style,
    required this.count,
    required this.currentStep,
    required this.name,
    this.phase,
  }) : assert(count > 0),
       assert(currentStep >= 0),
       assert(currentStep < count);

  /// Its style, over [ComicComponentThemes.stepProgressStyle].
  final ComicStyle? style;

  /// The number of steps.
  final int count;

  /// The index of the current step. The first is 0.
  final int currentStep;

  /// The name of the whole task, for a screen reader.
  final Widget name;

  /// The name of the current step, shown above the steps; [name] when null.
  final Widget? phase;
  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    final look = comicStyleOf([
      style,
      t.components.stepProgressStyle,
    ], const {});
    final done = look.at({WidgetState.selected});
    return comicSized(
      look,
      RawValueSemantics(
        label: comicTextOf(name),
        value: [
          ?comicTextOf(phase),
          RawWidgetsLocalizations.of(context)
              .positionLabel(currentStep + 1, count),
        ].join(RawWidgetsLocalizations.of(context).listSeparator),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ExcludeSemantics(
              child: comicText(
                phase ?? name,
                comicTextStyle(t.type.title, look),
              ),
            ),
            const SizedBox(height: ComicSpace.close),
            ExcludeSemantics(
              child: Wrap(
                spacing: ComicSpace.close,
                runSpacing: ComicSpace.close,
                children: [
                  for (var i = 0; i < count; i++)
                    Container(
                      padding:
                          look.padding(Directionality.of(context)) ??
                          const EdgeInsets.all(ComicSpace.close),
                      decoration: ShapeDecoration(
                        color: i <= currentStep
                            ? done.backgroundColor ?? t.colors.caption
                            : look.backgroundColor ??
                                  (t.colors.dark
                                      ? t.colors.card
                                      : t.colors.control),
                        shape:
                            (comicShapeOr(
                              look,
                              t.shapes.small,
                              t,
                              RawCorner.small,
                            )).copyWith(
                              side:
                                  look.side ??
                                  BorderSide(
                                    color:
                                        look.sideColor ?? t.colors.darkModeLine,
                                    width: t.borderWidth(2),
                                  ),
                            ),
                      ),
                      child: ComicCapLabel(
                        child: Text(
                          RawWidgetsLocalizations.of(context)
                              .formatDecimal(i + 1),
                          style: t.type.body.copyWith(
                            color: i <= currentStep
                                ? t.colors.onCaption
                                : t.colors.dark
                                ? t.colors.text
                                : t.colors.onPaper,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(IntProperty('count', count))
      ..add(IntProperty('currentStep', currentStep))
      ..add(DiagnosticsProperty<Widget>('name', name))
      ..add(DiagnosticsProperty<Widget>('phase', phase, defaultValue: null));
  }
}

/// The narrow navigation at the side of a tablet, with an icon and a label for
/// each destination.
///
/// On a phone, use a [ComicNavigationBar].
///
/// ```dart
/// ComicNavigationRail(destinations: destinations, selectedIndex: 0, onDestinationSelected: select)
/// ```
class ComicNavigationRail extends StatelessWidget {
  /// A rail with [destinations].
  const ComicNavigationRail({
    super.key,
    this.style,
    required this.destinations,
    this.selectedIndex = 0,
    this.onDestinationSelected,
    this.leading,
    this.trailing,
    this.semanticLabel,
  });

  /// Its style, over [ComicComponentThemes.navigationRailStyle].
  ///
  /// Doesn't use `foregroundColor`, `textStyle` and `depth`. Also uses
  /// `shadows` and `tapTargetSize`.
  final ComicStyle? style;

  /// The destinations, in order.
  final List<ComicNavItem> destinations;

  /// The index of the selected destination.
  final int selectedIndex;

  /// Called with the index of the pressed destination, in place of its own
  /// `onPressed`.
  final ValueChanged<int>? onDestinationSelected;

  /// Something above the destinations, such as a logo.
  final Widget? leading;

  /// Something below the destinations.
  final Widget? trailing;

  /// The name for a screen reader.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    final look = comicStyleOf([
      style,
      t.components.navigationRailStyle,
    ], const {});
    final c = t.colors;
    Widget destination(int i) {
      final on = i == selectedIndex;
      final item = destinations[i];
      return RawNavigationItem(
        index: i,
        child: ComicPressable(
          look: look,
          key: item.key,
          semanticLabel: item.label,
          value: item.badgeLabel,
          selected: on,
          tint: false,
          ring: false,
          onPressed: onDestinationSelected == null
              ? item.onPressed
              : () => onDestinationSelected!(i),
          builder: (context, states) =>
              comicRailItem(context, item, on: on, states: states),
        ),
      );
    }

    return comicSized(
      look,
      RawNavigationGroup(
        mode: RawNavigationMode.rail,
        selectedIndex: selectedIndex,
        count: destinations.length,
        semanticLabel:
            semanticLabel ?? ComicLocalizations.of(context).mainNavigation,
        child: ComicStateDecoration(
          decoration: comicBarDecoration(
            look,
            t,
            BoxDecoration(
              color: look.backgroundColor ?? c.card,
              // The app bar's rule, as the drawer's edge.
              border: BorderDirectional(
                end:
                    look.side ??
                    BorderSide(
                      color: look.sideColor ?? c.darkModeLine,
                      width: t.borderWidth(3),
                    ),
              ),
            ),
          ),
          child: RawNavigationSafeArea(
            child: SizedBox(
              width: 88,
              child: SingleChildScrollView(
                primary: false,
                padding:
                    look.padding(Directionality.of(context)) ??
                    const EdgeInsets.symmetric(vertical: ComicSpace.near),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (leading != null) ...[
                      leading!,
                      const SizedBox(height: ComicSpace.gap),
                    ],
                    for (var i = 0; i < destinations.length; i++)
                      destination(i),
                    if (trailing != null) ...[
                      const SizedBox(height: ComicSpace.gap),
                      trailing!,
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(IterableProperty<ComicNavItem>('destinations', destinations))
      ..add(IntProperty('selectedIndex', selectedIndex, defaultValue: 0))
      ..add(
        ObjectFlagProperty<ValueChanged<int>>.has(
          'onDestinationSelected',
          onDestinationSelected,
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

/// A page in a [ComicBreadcrumb].
@immutable
class ComicCrumb {
  /// A page with [label].
  const ComicCrumb(this.label, {this.labelWidget, this.onPressed});

  /// The label as a widget, shown in place of [label]. A screen reader still
  /// reads [label].
  final Widget? labelWidget;

  /// The page's name.
  final String label;

  /// Called when pressed; null for the current page, which is no link.
  final VoidCallback? onPressed;
}

/// The path from the first page to the current one, with a link to each page.
///
/// ```dart
/// ComicBreadcrumb([ComicCrumb('Shop', onPressed: shop), ComicCrumb('Comics', onPressed: comics), ComicCrumb('Issue 12')])
/// ```
class ComicBreadcrumb extends StatelessWidget {
  /// A breadcrumb with [items].
  const ComicBreadcrumb(
    this.items, {
    super.key,
    this.style,
    this.semanticLabel,
  });

  /// Its style, over [ComicComponentThemes.breadcrumbStyle].
  ///
  /// Doesn't use `backgroundColor`, `sideColor` and `side`. Also uses
  /// `tapTargetSize`.
  final ComicStyle? style;

  /// The pages, the current one last.
  final List<ComicCrumb> items;

  /// The name for a screen reader.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    final look = comicStyleOf([style, t.components.breadcrumbStyle], const {});
    final c = t.colors;
    final words = t.type
        .text(14, 1.3, weight: FontWeight.w700)
        .merge(look.textStyle);
    // A step's room either side of its words; the first step's words start on the trail's keyline, its room after them.
    const side = EdgeInsets.symmetric(horizontal: ComicSpace.close);
    const lead = EdgeInsetsDirectional.only(end: ComicSpace.close);
    // A step: the current page and an inert ancestor are plain words, every
    // other step a link.
    Widget step(int i) => i == items.length - 1 || items[i].onPressed == null
        ? Semantics(
            // The current page is said as such; an inert ancestor is plain words.
            selected: i == items.length - 1 ? true : null,
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: comicTargetOf(context)),
              child: Padding(
                padding:
                    look.padding(Directionality.of(context)) ??
                    (i == 0 ? lead : side),
                child: Center(
                  widthFactor: 1,
                  child: comicText(
                    items[i].labelWidget ?? Text(items[i].label),
                    words.copyWith(color: look.foregroundColor ?? c.text),
                  ),
                ),
              ),
            ),
          )
        : ComicPressable(
            look: look,
            link: true,
            semanticLabel: items[i].label,
            outline: WidgetStatePropertyAll(
              comicShapeOr(look, t.shapes.small, t, RawCorner.small),
            ),
            onPressed: items[i].onPressed,
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: comicTargetOf(context)),
              child: Padding(
                padding:
                    look.padding(Directionality.of(context)) ??
                    (i == 0 ? lead : side),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  widthFactor: 1,
                  child: comicText(
                    items[i].labelWidget ?? Text(items[i].label),
                    words.copyWith(
                      color: c.shadeText,
                      decoration: TextDecoration.underline,
                      decorationColor: c.shadeText,
                    ),
                  ),
                ),
              ),
            ),
          );
    return comicSized(
      look,
      Semantics(
        label: semanticLabel ?? ComicLocalizations.of(context).breadcrumbs,
        container: true,
        explicitChildNodes: true,
        // Each step is as high as the least target with its side room inside: a tap and a screen reader reach the same box.
        // It has no least width, so an arrow stands as far from a short step as from a long one. A step after the first
        // leads with its separator, so a run that wraps starts with the chevron on the trail's keyline and none ends on one.
        child: RawTapTargetScope(
          targets: RawTapTargets.of(context).inLine,
          child: RawChipGroup(
            crossAxisAlignment: WrapCrossAlignment.center,
            runSpacing: 0,
            children: [
              for (var i = 0; i < items.length; i++)
                if (i == 0)
                  step(i)
                else
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IgnorePointer(
                        child: ExcludeSemantics(
                          child: ComicGlyph(
                            RawGlyph.chevronEnd,
                            size: 16,
                            color: c.textSecondary,
                          ),
                        ),
                      ),
                      step(i),
                    ],
                  ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(IterableProperty<ComicCrumb>('items', items))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

/// Buttons for the pages of a long list, and for the previous and the next one.
///
/// Without space for all pages it leaves some out.
///
/// ```dart
/// ComicPagination(pageCount: 12, page: 2, onPageChanged: (i) => setState(() => page = i))
/// ```
class ComicPagination extends StatelessWidget {
  /// Buttons for [pageCount] pages.
  const ComicPagination({
    super.key,
    this.style,
    required this.pageCount,
    required this.page,
    this.onPageChanged,
    this.window = 1,
    this.semanticLabel,
  }) : assert(pageCount >= 1),
       assert(page >= 0 && page < pageCount);

  /// Its style, over [ComicComponentThemes.paginationStyle].
  ///
  /// Also uses `tapTargetSize`.
  final ComicStyle? style;

  /// The number of pages.
  final int pageCount;

  /// The current page; the first is 0.
  final int page;

  /// Called with the page to go to; null disables it.
  final ValueChanged<int>? onPageChanged;

  /// How many page numbers show on each side of the current one. Fewer show
  /// when there is no space.
  final int window;

  /// The name for a screen reader.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    final look = comicStyleOf(
      [style, t.components.paginationStyle],
      {if (onPageChanged == null) WidgetState.disabled},
    );
    final c = t.colors;
    final words = ComicLocalizations.of(context);
    // The tabs' trough: the arrows and the numbers are cells of one width in it, with no dividers, and the current
    // page is the thumb, moved in by the rim and 2 px from the trough's outline.
    final rim = comicBorderSide(t, look, c.darkModeLine);
    final outer = comicShapeOr(look, t.shapes.small, t, RawCorner.small);
    final inner = ComicTrack.cellShape(outer, rim);
    final ink = look.foregroundColor ?? (c.dark ? c.text : c.onPaper);
    final target = comicTargetOf(context);
    Widget cell({
      Key? key,
      required String label,
      required VoidCallback? onPressed,
      required Widget child,
      bool on = false,
    }) => ComicPressable(
      key: key,
      look: look,
      semanticLabel: label,
      selected: on ? true : null,
      tint: false,
      ring: false,
      sink: false,
      onPressed: onPressed,
      builder: (context, states) => ComicTrackCell(
        states: states,
        shape: inner,
        padding:
            look.padding(Directionality.of(context)) ??
            const EdgeInsets.symmetric(horizontal: ComicSpace.tight),
        // Every cell is at least the floor wide (comicTargetOf).
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: target - 2 * ComicTrack.inset - 8,
          ),
          child: Center(widthFactor: 1, heightFactor: 1, child: child),
        ),
      ),
    );
    // [place] is the cell's own among them all.
    Widget number(int i, int place) {
      final on = i == page;
      return cell(
        key: ValueKey(i),
        label: words.page(i + 1, pageCount),
        on: on,
        // The current page stays at full ink: a press on it keeps the page where it is.
        onPressed: onPageChanged == null
            ? null
            : () => on ? null : onPageChanged!(i),
        // Its capitals on the cell's middle, as the arrows' glyphs are (ui_core's checks read them 0.2 px apart).
        child: Builder(
          builder: (context) => ComicCapLabel(
            child: Text(
              RawWidgetsLocalizations.of(context).formatDecimal(i + 1),
              style: t.type
                  .text(
                    15,
                    1.2,
                    weight: FontWeight.w700,
                    color: ComicTrack.hasThumb(context, place)
                        ? c.onCaption
                        : ink,
                  )
                  .merge(look.textStyle),
            ),
          ),
        ),
      );
    }

    Widget step(bool back) => cell(
      label: back
          ? RawWidgetsLocalizations.of(context).previousPageTooltip
          : RawWidgetsLocalizations.of(context).nextPageTooltip,
      onPressed:
          onPageChanged == null || (back ? page == 0 : page == pageCount - 1)
          ? null
          : () => onPageChanged!(page + (back ? -1 : 1)),
      child: ComicGlyph(
        back ? RawGlyph.chevronStart : RawGlyph.chevronEnd,
        size: 20,
        color: ink,
      ),
    );
    Widget gap() => ExcludeSemantics(
      child: Center(
        child: Text(
          '…',
          textAlign: TextAlign.center,
          style: t.type.body
              .merge(look.textStyle)
              .copyWith(color: c.dark ? c.textSecondary : c.onPaperSecondary),
        ),
      ),
    );
    return comicSized(
      look,
      Semantics(
        label: semanticLabel,
        container: true,
        explicitChildNodes: true,
        child: LayoutBuilder(
          builder: (context, box) {
            // The first and last pages, the current one and [window] either side of it; where that row is too wide,
            // fewer neighbours (down to none: 1 … 4 … 8) before the numbers give way to words.
            (List<Widget>, int?) row(int window) {
              final shown = <int>{
                0,
                pageCount - 1,
                for (var i = page - window; i <= page + window; i++)
                  if (i >= 0 && i < pageCount) i,
              }.toList()..sort();
              final cells = <Widget>[step(true)];
              int? lit;
              for (var k = 0; k < shown.length; k++) {
                if (k > 0 && shown[k] - shown[k - 1] > 1) cells.add(gap());
                if (shown[k] == page) lit = cells.length;
                cells.add(number(shown[k], cells.length));
              }
              cells.add(step(false));
              return (cells, lit);
            }

            for (var w = window; w >= 0; w--) {
              final (cells, lit) = row(w);
              if (box.maxWidth < cells.length * target + 2 * rim.width) {
                continue;
              }
              return Align(
                alignment: AlignmentDirectional.centerStart,
                widthFactor: 1,
                heightFactor: 1,
                child: ComicTrack(
                  shape: outer,
                  side: rim,
                  fill: look.backgroundColor ?? (c.dark ? c.card : c.control),
                  thumb: c.caption,
                  selectedIndex: lit,
                  cellWidth: target,
                  cells: cells,
                ),
              );
            }
            // Too narrow for the numbers: the arrows either side of "Page x of y", which takes what they leave.
            return ComicTrack(
              shape: outer,
              side: rim,
              fill: look.backgroundColor ?? (c.dark ? c.card : c.control),
              equal: false,
              grow: const {1},
              cells: [
                step(true),
                Semantics(
                  liveRegion: true,
                  child: Center(
                    child: ComicCapLabel(
                      child: Text(
                        words.page(page + 1, pageCount),
                        textAlign: TextAlign.center,
                        style: t.type
                            .text(15, 1.2, weight: FontWeight.w700, color: ink)
                            .merge(look.textStyle),
                      ),
                    ),
                  ),
                ),
                step(false),
              ],
            );
          },
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(IntProperty('pageCount', pageCount))
      ..add(IntProperty('page', page))
      ..add(
        ObjectFlagProperty<ValueChanged<int>>.has(
          'onPageChanged',
          onPageChanged,
        ),
      )
      ..add(IntProperty('window', window, defaultValue: 1))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

class _Thumb extends CustomPainter {
  const _Thumb(this.shape, this.color, this.inset, this.direction);
  final OutlinedBorder shape;
  final Color color;
  final EdgeInsets inset;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawPath(
    shape.getOuterPath(
      inset.deflateRect(Offset.zero & size),
      textDirection: direction,
    ),
    Paint()..color = color,
  );

  @override
  bool shouldRepaint(_Thumb old) =>
      old.shape != shape ||
      old.color != color ||
      old.inset != inset ||
      old.direction != direction;
}
