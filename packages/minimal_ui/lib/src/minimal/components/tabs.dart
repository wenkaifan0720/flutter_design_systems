import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../chrome_metrics.dart';
import '../component_themes.dart';
import '../helpers/cap_label.dart';
import '../helpers/controls.dart';
import '../helpers/edge_fade.dart';
import '../helpers/face.dart';
import '../helpers/kit_paint.dart';
import '../helpers/styled.dart';
import '../helpers/slots.dart';
import '../theme.dart';

/// In-page section tabs — Overview · Activity · Notes on a detail page: a
/// 44 px strip over the page's hairline, 13 px medium labels (the current
/// one in the text colour, the rest quiet) with an optional mono count beside each,
/// and a 2 px colour underline under the current tab. A strip wider than the
/// screen scrolls sideways; a label longer than the strip ends in an
/// ellipsis, its whole words in what a screen reader hears.
///
/// The strip is ONE focus stop, on the current tab: focused, it wears the
/// 2 px focus ring and the arrow keys move the choice to the neighbour
/// (round from the last to the first, Home and End to the ends), scrolling
/// it into view — focus and choice never part, so a following Enter or
/// Space changes nothing. A screen reader meets a tab bar of tabs, each
/// selected or not and its place ("Tab 2 of 3"), its count with its name.
/// The behaviour is ui_core's ([RawTabBar]); Minimal paints it, and
/// keeps its own scroll, its faded ends and the space its ring takes past
/// the strip's ends. [padding] insets the
/// labels (pass `MinimalInsets.gutter` on a full-bleed page: the first
/// label's glyphs sit exactly on the gutter) while the hairline runs edge
/// to edge. A null [onChanged] disables the strip.
///
/// With a [controller] (ui_core's `RawTabController`, as Flutter's `TabBar`
/// takes a `TabController`) the strip and a `RawTabBarView` of the tabs'
/// panels share one choice: a tap, an arrow or a swipe of the panels moves
/// both, and a screen reader hears each tab control its panel. Without one,
/// [selectedIndex] and [onChanged] hold the choice.
///
/// ```dart
/// MinimalTabBar(tabs: [Text('Overview'), Text('Activity'), Text('Notes')], counts: [null, 12, 3], selectedIndex: tab, onChanged: go)
/// ```
class MinimalTabBar extends StatefulWidget {
  /// A strip of [tabs].
  const MinimalTabBar({
    super.key,
    required this.tabs,
    this.selectedIndex,
    this.onChanged,
    this.controller,
    this.icons,
    this.counts,
    this.padding,
    this.style,
  }) : assert(
         controller != null || selectedIndex != null,
         'a tab bar takes a controller or a selectedIndex',
       );

  /// The tabs' names.
  final List<Widget> tabs;

  /// The current tab, when no [controller] holds it.
  final int? selectedIndex;

  /// Called with the tab chosen. Without a [controller], null disables the
  /// strip.
  final ValueChanged<int>? onChanged;

  /// The choice the strip shares with a `RawTabBarView` of the panels; the
  /// caller's, who disposes it.
  ///
  /// ```dart
  /// MinimalTabBar(tabs: const [Text('Overview'), Text('Activity')], controller: tabs)
  /// ```
  final RawTabController? controller;

  /// One glyph per tab (null for a tab without one), before its name.
  final List<Widget?>? icons;

  /// One count per tab (null for a tab without one), printed in mono after
  /// its label.
  final List<int?>? counts;

  /// The strip's inset for its labels, a shortcut for the style's
  /// `padding`; the hairline under them ignores it. Null takes the style's,
  /// else none.
  final EdgeInsetsGeometry? padding;

  /// The strip's style, over `components.tabBar`. Across the strip, `fill`
  /// is its background (none unless given), `side` (or `edge`) the hairline
  /// under it, `depth` and `shadows` lift it, `padding` insets its labels,
  /// and `minimumSize`, `maximumSize` and `fixedSize` hold its 44 px
  /// height. `shape`, `borderRadius` and `corners` outline each tab's
  /// pressed overlay and focus ring, and `tapTargetSize` raises each tab's
  /// target. For each tab's state (`selected`, `disabled`), `foreground`
  /// colours its label and, on the current tab, the underline, `iconColor` and
  /// `iconSize` set its glyph and `textStyle` merges over its label.
  final MinimalStyle? style;

  @override
  State<MinimalTabBar> createState() => _MinimalTabBarState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<Widget>('tabs', tabs))
      ..add(IntProperty('selectedIndex', selectedIndex, defaultValue: null))
      ..add(ObjectFlagProperty<ValueChanged<int>>.has('onChanged', onChanged))
      ..add(
        DiagnosticsProperty<RawTabController>(
          'controller',
          controller,
          defaultValue: null,
        ),
      )
      ..add(IterableProperty<Widget?>('icons', icons, defaultValue: null))
      ..add(IterableProperty<int?>('counts', counts, defaultValue: null))
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'padding',
          padding,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}

const double _underline = 2;

/// How far a tab's pressed overlay and focus ring stand past its text.
const double _halo = MinimalSpacing.s8;

class _MinimalTabBarState extends State<MinimalTabBar>
    with TickerProviderStateMixin {
  // The strip's own choice, when the caller holds no controller.
  RawTabController? _own;
  late RawTabController _controller;
  late int _shown;
  List<GlobalKey> _keys = const [];
  final ScrollController _scroll = ScrollController();
  double? _room;

  @override
  void initState() {
    super.initState();
    _controller = _take();
    _shown = _controller.index;
  }

  RawTabController _take() =>
      (widget.controller ?? (_own = _make()))..addListener(_chosen);

  RawTabController _make() => RawTabController(
    length: widget.tabs.length,
    initialIndex: widget.selectedIndex ?? 0,
    vsync: this,
  );

  List<GlobalKey> _keysFor(int n) {
    if (_keys.length != n) _keys = [for (var i = 0; i < n; i++) GlobalKey()];
    return _keys;
  }

  @override
  void didUpdateWidget(MinimalTabBar old) {
    super.didUpdateWidget(old);
    final caller = widget.controller;
    if (caller != old.controller ||
        (caller == null && widget.tabs.length != _controller.length)) {
      _controller.removeListener(_chosen);
      final gone = _own;
      _own = null;
      _controller = _take();
      _shown = _controller.index;
      if (gone != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) => gone.dispose());
      }
    } else if (caller == null) {
      final index = widget.selectedIndex!;
      if (_controller.index != index) _controller.index = index;
    }
  }

  // Brings the chosen tab into view. The strip alone scrolls, the least way
  // that shows the tab clear of the faded ends; a tab wider than that shows
  // its start.
  void _reveal({bool jump = false}) {
    if (!mounted || !_scroll.hasClients || _shown >= _keys.length) return;
    final tab = _keys[_shown].currentContext?.findRenderObject();
    if (tab is! RenderBox) return;
    final rect = const EdgeInsets.symmetric(horizontal: MinimalEdgeFade.extent)
        .inflateRect(Offset.zero & tab.size);
    final viewport = RenderAbstractViewport.of(tab);
    final start = viewport.getOffsetToReveal(tab, 0, rect: rect).offset;
    final end = viewport.getOffsetToReveal(tab, 1, rect: rect).offset;
    final position = _scroll.position;
    final to = (end <= start ? position.pixels.clamp(end, start) : start).clamp(
      position.minScrollExtent,
      position.maxScrollExtent,
    );
    final motion = MinimalMotion.of(context);
    if (jump || motion.base == Duration.zero) {
      position.jumpTo(to);
    } else {
      position.animateTo(to, duration: motion.base, curve: motion.curve);
    }
  }

  // The strip opened, or was given another width: at once.
  bool _measured(ScrollMetricsNotification note) {
    final room = note.metrics.viewportDimension;
    if (room != _room) {
      _room = room;
      _reveal(jump: true);
    }
    return false;
  }

  @override
  void dispose() {
    _controller.removeListener(_chosen);
    _own?.dispose();
    _scroll.dispose();
    super.dispose();
  }

  // The choice moved (a tap, an arrow, the panels, the parent): the strip
  // shows it and scrolls to it, and the page hears a choice it didn't make.
  // Without a controller, a page that keeps its own choice puts the bar
  // back.
  void _chosen() {
    final i = _controller.index;
    if (i == _shown) return;
    setState(() => _shown = i);
    WidgetsBinding.instance.addPostFrameCallback((_) => _reveal());
    final onChanged = widget.onChanged;
    final kept = widget.selectedIndex;
    if (widget.controller == null && i == kept) return;
    if (onChanged != null) {
      RawHaptics.of(context).selectionChanged?.call();
      onChanged(i);
    }
    if (widget.controller != null || kept == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final kept = widget.selectedIndex;
      if (mounted && kept != null && _controller.index != kept) {
        _controller.index = kept;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final tabs = widget.tabs;
    final counts = widget.counts;
    final icons = widget.icons;
    final index = _controller.index;
    assert(counts == null || counts.length == tabs.length, 'a count per tab');
    assert(icons == null || icons.length == tabs.length, 'a glyph per tab');
    assert(index >= 0 && index < tabs.length, 'index out of range');
    final t = context.minimalTheme;
    final enabled = widget.controller != null || widget.onChanged != null;
    final keys = _keysFor(tabs.length);
    final current = _controller.index;
    final styles = [widget.style, t.components.tabBar];
    final strip = RawStyleOf(styles, const {});
    final mark =
        strip.shape != null ||
            strip.borderRadius != null ||
            strip.corners != null
        ? strip.outline(t, RawCorner.none)
        : t.shapes.mark;
    final inset = widget.padding ?? strip.paddingIn(context) ?? EdgeInsets.zero;
    final height = strip
        .boxSize(const Size(0, MinimalChromeMetrics.row))
        .height;
    // The most a tab's label takes: the strip's width less the tab's halo at
    // either side, set below once the strip knows its width. A longer label
    // ends in an ellipsis, its whole words in what a screen reader hears.
    var labelMax = double.infinity;

    Widget tab(RawTab design, RawTabDetails details) {
      final i = details.index;
      final selected = i == current;
      final count = counts?[i];
      final states = details.states;
      // Under the pointer an idle tab's words take the text colour, as
      // shadcn/ui's tab does (hover:text-foreground).
      final hovered = enabled && states.contains(WidgetState.hovered);
      final so = RawStyleOf(styles, {
        if (selected) WidgetState.selected,
        if (hovered) WidgetState.hovered,
        if (!enabled) WidgetState.disabled,
      });
      final quiet = so.foregroundColor ?? t.mutedForeground;
      final inkTo =
          so.foregroundColor ??
          (selected || hovered ? t.foreground : t.mutedForeground);
      Widget face = SizedBox(
        height: height,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // The press wash covers the tab's whole tap target and [_halo]
            // past it, so the cell a tap reaches is the cell that shows it.
            Positioned.fill(
              child: IgnorePointer(
                child: _TargetWash(
                  color: states.down
                      ? minimalPressColor(t).withValues(alpha: 0.08)
                      : null,
                  shape: mark,
                ),
              ),
            ),
            // The focus ring stands [_halo] past the words on either side,
            // so it never hugs a glyph; the tab's width, and so the strip's
            // layout, stay the words'.
            Positioned(
              left: -_halo,
              right: -_halo,
              top: 0,
              bottom: 0,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: minimalFrame(
                    mark,
                    side: states.ring
                        ? minimalLineSide(
                            t.ring,
                            t.focusWidth,
                          ).copyWith(strokeAlign: BorderSide.strokeAlignOutside)
                        : BorderSide.none,
                  ),
                ),
              ),
            ),
            // The label and count ARE the tab's width, so the first label's
            // glyphs start exactly at the strip's inset.
            Center(
              widthFactor: 1,
              // The label and its count each by their capitals, on the
              // tab's middle.
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: labelMax),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (icons?[i] case final glyph?) ...[
                      MinimalAnimatedBox(
                        foregroundColor: so.iconColor ?? inkTo,
                        builder: (context, ink) => IconTheme.merge(
                          data: IconThemeData(
                            size: MediaQuery.textScalerOf(context)
                                .scale(so.iconSize ?? 16),
                            color: ink ?? so.iconColor ?? quiet,
                          ),
                          child: glyph,
                        ),
                      ),
                      const SizedBox.square(dimension: MinimalSpacing.s8),
                    ],
                    // The label's ink lerps as the tab is chosen.
                    Flexible(
                      child: MinimalAnimatedBox(
                        foregroundColor: inkTo,
                        builder: (context, ink) => minimalCapLabel(
                          minimalText(
                            tabs[i],
                            style: so.text(t.bodySmall.medium, ink ?? quiet),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ),
                    if (count != null) ...[
                      const SizedBox.square(
                        dimension: MinimalControlMetrics.countGap,
                      ),
                      minimalCapLabel(
                        Text(
                          RawWidgetsLocalizations.of(context)
                              .formatDecimal(count),
                          style: t.countFigure.c(t.mutedForeground),
                          maxLines: 1,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: AnimatedContainer(
                duration: MinimalMotion.of(context).fast,
                curve: MinimalMotion.of(context).curve,
                height: _underline,
                decoration: BoxDecoration(
                  color: selected
                      ? inkTo
                      : (so.foregroundColor ?? t.foreground).withValues(
                          alpha: 0,
                        ),
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(_underline / 2),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
      // The first tab's words start on the strip's inset, its target
      // reaching on past them.
      face = RawTapTargetPadding(
        alignment: i == 0
            ? AlignmentDirectional.centerStart
            : AlignmentDirectional.center,
        minSize: minimalRaisedTarget(context, so.tapTargetSize),
        child: face,
      );
      // The gutter between two tabs, half on each.
      face = Padding(
        padding: EdgeInsetsDirectional.only(
          start: i == 0 ? 0 : MinimalChromeMetrics.gutter / 2,
          end: i == tabs.length - 1 ? 0 : MinimalChromeMetrics.gutter / 2,
        ),
        child: KeyedSubtree(key: keys[i], child: face),
      );
      return AnimatedOpacity(
        opacity: enabled ? 1 : t.disabledOpacity,
        duration: MinimalMotion.of(context).fast,
        child: face,
      );
    }

    // The page's rule paints first, so the current tab's underline lies
    // over it rather than under it.
    return LayoutBuilder(
      builder: (context, box) {
        if (box.hasBoundedWidth) {
          labelMax = math.max(0.0, box.maxWidth - inset.horizontal - 2 * _halo);
        }
        return DecoratedBox(
          decoration: BoxDecoration(
            color: strip.backgroundColor,
            border: Border(bottom: strip.rule(t.rule)),
            boxShadow: strip.lift(t, null),
          ),
          // The strip, and so its hairline, takes the width it is given (its
          // labels' alone where the width is unbounded).
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            heightFactor: 1,
            // Scrolled labels stop at the strip's ends (the fade cuts a faded
            // end); the halo and the focus ring, which stand past a tab's words,
            // keep their room at an unfaded end and above and below.
            child: ClipRect(
              clipper: const _StripClip(),
              child: MinimalEdgeFade(
                reach: _reach,
                // No scrollbar over the labels, as Material's TabBar.
                child: ScrollConfiguration(
                  behavior: ScrollConfiguration.of(context)
                      .copyWith(scrollbars: false),
                  child: NotificationListener<ScrollMetricsNotification>(
                    onNotification: _measured,
                    child: SingleChildScrollView(
                      controller: _scroll,
                      scrollDirection: Axis.horizontal,
                      padding: inset,
                      clipBehavior: Clip.none,
                      // The tabs keep their own widths: in the scroll's unbounded
                      // width, ui_core's bar shares none out.
                      child: RawTabBar(
                        // The arrow, as over every Minimal control but a link.
                        mouseCursor: SystemMouseCursors.basic,
                        controller: _controller,
                        tabs: [
                          for (var i = 0; i < tabs.length; i++)
                            RawTab(
                              // A count is heard with its name, as it is seen.
                              label: counts?[i] == null
                                  ? minimalSlotText(tabs[i]) ?? ''
                                  : '${minimalSlotText(tabs[i]) ?? ''}\n${RawWidgetsLocalizations.of(context).formatDecimal(counts![i]!)}',
                              enabled: enabled,
                            ),
                        ],
                        tabBuilder: (context, design, details) =>
                            tab(design, details),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// How far past the strip's ends a tab's halo and its ring reach.
const double _reach = _halo + MinimalChromeMetrics.focusRing;

/// The strip's scroll clip: its own width, give or take a tab's halo and
/// the focus ring round it, and generous space above and below for the ring.
class _StripClip extends CustomClipper<Rect> {
  const _StripClip();

  @override
  Rect getClip(Size size) => Rect.fromLTRB(
    -_reach,
    -MinimalChromeMetrics.gutter,
    size.width + _reach,
    size.height + MinimalChromeMetrics.gutter,
  );

  @override
  bool shouldReclip(_StripClip oldClipper) => false;
}

/// A tab's pressed overlay: over the tap target the tab stands in, [_halo] past
/// it at either side, as tall as the tab.
class _TargetWash extends LeafRenderObjectWidget {
  const _TargetWash({required this.color, required this.shape});

  final Color? color;
  final ShapeBorder shape;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderTargetWash(color, shape);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderTargetWash)
        ..color = color
        ..shape = shape;
}

class _RenderTargetWash extends RenderBox {
  _RenderTargetWash(this._color, this._shape);

  Color? _color;
  set color(Color? v) {
    if (v == _color) return;
    _color = v;
    markNeedsPaint();
  }

  ShapeBorder _shape;
  set shape(ShapeBorder v) {
    if (v == _shape) return;
    _shape = v;
    markNeedsPaint();
  }

  @override
  bool get sizedByParent => true;

  @override
  Size computeDryLayout(BoxConstraints constraints) => constraints.biggest;

  @override
  void paint(PaintingContext context, Offset offset) {
    final color = _color;
    if (color == null || color.a == 0) return;
    var rect = Rect.fromLTRB(-_halo, 0, size.width + _halo, size.height);
    RenderObject? up = parent;
    while (up != null && up is! RenderTapTargetPadding) {
      up = up.parent;
    }
    if (up is RenderTapTargetPadding && up.hasSize) {
      final back = Matrix4.tryInvert(getTransformTo(up));
      if (back != null) {
        final target = MatrixUtils.transformRect(back, Offset.zero & up.size);
        rect = Rect.fromLTRB(
          target.left - _halo,
          0,
          target.right + _halo,
          size.height,
        );
      }
    }
    context.canvas.drawPath(
      _shape.getOuterPath(rect.shift(offset)),
      Paint()..color = color,
    );
  }
}
