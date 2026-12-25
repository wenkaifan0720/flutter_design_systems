import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../chrome_metrics.dart';
import '../../localizations.dart';
import '../../parts/bleed.dart';
import '../../parts/cap.dart';
import '../../parts/chosen_plate.dart';
import '../../parts/dim.dart';
import '../../parts/face.dart';
import '../../parts/panel.dart' show frostedRingFor;
import '../../parts/solid.dart';
import '../../parts/styled.dart';
import '../../theme.dart';
import '../../parts/words.dart';
import '../hold/hold.dart' show FrostedBadge;

// How far past a scrolling strip's line its viewport stands.
const double _stripReach = FrostedChromeMetrics.stripReach;

// A name's line: taller than its type's, which is the letters' own height and
// cut the foot of a name that ends in an ellipsis.
const double _line = 20;

/// In-page tabs: peer section labels as a row of pills 40 tall (taller with larger text), the current one
/// on the sidebar's lit pill (white at 80% under the rim and the hairline edge,
/// its word in the 600 text colour), the rest bare in the quieter text colour. A row too long
/// for its width scrolls sideways, the chosen tab kept in view; with [expand]
/// the tabs share the width instead (a few short ones). A null [onChanged] shows the choice inert.
/// ui_core's [RawTabBar] is the behaviour: the row is one Tab stop, on the
/// chosen tab; the arrows move along it (mirrored right to left, wrapping),
/// Home and End to its ends, choosing as they go; a screen reader hears a tab
/// bar named [semanticLabel], each tab its name and its place ("Income, tab 2 of 3").
/// The chosen tab wears the sidebar's current row.
///
/// ```dart
/// FrostedTabBar(tabs: const [Text('Spending'), Text('Income'), Text('Transfers')], selectedIndex: tab, expand: true, onChanged: setTab)
/// ```
class FrostedTabBar extends StatefulWidget {
  /// Creates a [FrostedTabBar].
  const FrostedTabBar({
    required this.tabs,
    this.selectedIndex = 0,
    this.onChanged,
    this.semanticLabel,
    this.expand = false,
    this.badges = const {},
    this.style,
    super.key,
  }) : assert(
         selectedIndex >= 0,
         'A tab bar\'s selected index is not negative.',
       );

  /// The labels, in order.
  final List<Widget> tabs;

  /// The current tab.
  final int selectedIndex;

  /// What choosing a tab does with its index; null makes the row inert.
  final ValueChanged<int>? onChanged;

  /// What a screen reader calls the group.
  final String? semanticLabel;

  /// Whether the tabs share the row's width rather than keeping their own:
  /// evenly, but a longer name takes the room it needs from the others; names
  /// too long for the row together scroll along it.
  final bool expand;

  /// A badge after a tab's name, beside it, by the tab's index: a
  /// [FrostedBadge] counting what is new there, say. The tab keeps the
  /// width it takes chosen with it, so choosing one moves nothing. A screen
  /// reader hears a [FrostedBadge]'s label (else its count) after the tab's
  /// name; any other badge is not heard.
  ///
  /// ```dart
  /// FrostedTabBar(tabs: const [Text('Details'), Text('Comments')], badges: {1: FrostedBadge(2, label: '2 unread')}, selectedIndex: tab, onChanged: setTab)
  /// ```
  final Map<int, Widget> badges;

  /// This bar's own style, over `FrostedThemeData.components.tabBar`: each
  /// tab's fill (selected for the chosen one), words, edge or side, overlay,
  /// shape, padding, size (fixedSize, else minimumSize sets each tab's
  /// height, 40 by default; maximumSize caps it) and shadows, each per
  /// state. A tab's target stays at least 40 tall however short its surface.
  ///
  /// ```dart
  /// FrostedTabBar(
  ///   tabs: const [Text('Overview'), Text('Activity')],
  ///   selectedIndex: tab,
  ///   onChanged: setTab,
  ///   style: FrostedStyle(
  ///     fill: WidgetStateProperty.resolveWith(
  ///       (states) => states.contains(WidgetState.selected)
  ///           ? const Color(0xFFE8E6FF)
  ///           : null,
  ///     ),
  ///   ),
  /// )
  /// ```
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `depth` and `shadows`.
  final FrostedStyle? style;

  @override
  State<FrostedTabBar> createState() => _FrostedTabBarState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<Widget>('tabs', tabs))
      ..add(IntProperty('selectedIndex', selectedIndex, defaultValue: 0))
      ..add(ObjectFlagProperty<ValueChanged<int>>.has('onChanged', onChanged))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(FlagProperty('expand', value: expand, ifTrue: 'expand'))
      ..add(
        DiagnosticsProperty<Map<int, Widget>>(
          'badges',
          badges,
          defaultValue: const <int, Widget>{},
        ),
      )
      ..add(
        DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
      );
  }
}

class _FrostedTabBarState extends State<FrostedTabBar>
    with TickerProviderStateMixin {
  late RawTabController _controller = _made();
  final ScrollController _scroll = ScrollController();
  List<GlobalKey> _keys = const [];

  double? _room;

  int get _shown => widget.tabs.isEmpty
      ? 0
      : widget.selectedIndex.clamp(0, widget.tabs.length - 1);

  RawTabController _made() => RawTabController(
    length: widget.tabs.length,
    initialIndex: _shown,
    vsync: this,
  )..addListener(_chosen);

  // A tab chosen in the bar (a press, an arrow): told to the caller, whose
  // selectedIndex comes back on the next build.
  void _chosen() {
    final i = _controller.index;
    if (i != _shown) widget.onChanged?.call(i);
  }

  // Brings the chosen tab into view. The row alone scrolls, the least way
  // that shows the tab within its gutters; a tab wider than that shows its
  // start.
  void _reveal({bool jump = false}) {
    if (!mounted || !_scroll.hasClients || _shown >= _keys.length) return;
    final tab = _keys[_shown].currentContext?.findRenderObject();
    if (tab is! RenderBox) return;
    final rect = EdgeInsets.symmetric(horizontal: _across)
        .inflateRect(Offset.zero & tab.size);
    final viewport = RenderAbstractViewport.of(tab);
    final start = viewport.getOffsetToReveal(tab, 0, rect: rect).offset;
    final end = viewport.getOffsetToReveal(tab, 1, rect: rect).offset;
    final position = _scroll.position;
    final to = (end <= start ? position.pixels.clamp(end, start) : start).clamp(
      position.minScrollExtent,
      position.maxScrollExtent,
    );
    final motion = FrostedMotion.of(context);
    if (jump || !motion.moves) {
      position.jumpTo(to);
    } else {
      position.animateTo(to, duration: motion.base, curve: motion.curve);
    }
  }

  // The row opened, or was given another width: at once.
  bool _measured(ScrollMetricsNotification note) {
    final room = note.metrics.viewportDimension;
    if (room != _room) {
      _room = room;
      _reveal(jump: true);
    }
    return false;
  }

  // The gutters the row scrolls under: the page's on a phone.
  double get _across => FrostedBreakpoints.isWide(context)
      ? _stripReach
      : math.max(_stripReach, FrostedBreakpoints.gutter(context));

  @override
  void didUpdateWidget(FrostedTabBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.tabs.length != oldWidget.tabs.length) {
      _controller.dispose();
      _controller = _made();
    } else if (_controller.index != _shown) {
      _controller.index = _shown;
    }
    if (widget.selectedIndex != oldWidget.selectedIndex) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _reveal());
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_keys.length != widget.tabs.length) {
      _keys = [for (final _ in widget.tabs) GlobalKey()];
    }
    final label =
        widget.semanticLabel ?? FrostedLocalizations.of(context).sections;
    final t = context.frostedTheme;
    final layers = FrostedStyleLayers(
      widget.style,
      t.components.tabBar,
      const <WidgetState>{},
      t,
    );
    final cut = layers.cut(FrostedCorners.full);
    final height = frostedGrownHeight(
      context,
      layers.heightOr(FrostedChromeMetrics.tabHeight),
      t.textTheme.link.line(_line),
    );
    final corner = FrostedStyleLayers.radiusOf(cut, height, height / 2);
    final inert = widget.onChanged == null;

    // How wide [name]'s words stand chosen, to the whole pixel.
    double chosenWords(String name) {
      final s = layers.at(const {WidgetState.selected});
      var words = DefaultTextStyle.of(context).style
          .merge(s.resolveTextStyle(t.textTheme.labelLarge.line(_line)));
      if (MediaQuery.boldTextOf(context)) {
        words = words.copyWith(fontWeight: FontWeight.bold);
      }
      final painter = TextPainter(
        text: TextSpan(text: name, style: words),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
        locale: Localizations.maybeLocaleOf(context),
        maxLines: 1,
      )..layout();
      final width = painter.width.ceilToDouble();
      painter.dispose();
      return width;
    }

    // The chosen tab's edge, which a badged tab keeps room for unchosen.
    EdgeInsets chosenEdges() {
      final (edge, edges) = layers
          .at(const {WidgetState.selected})
          .edgeOf(t.glass.edge, FrostedStrokes.regular);
      return edge == null ? EdgeInsets.zero : edges;
    }

    // How wide [name]'s tab stands chosen: its words, the room round them
    // and its edge.
    double chosenWidth(String name) {
      final s = layers.at(const {WidgetState.selected});
      return chosenWords(name) +
          (s.padding?.horizontal ?? 2 * FrostedChromeMetrics.tabInset) +
          chosenEdges().horizontal;
    }

    // [words] with [badge] after them: the words at least as wide as they
    // stand chosen, and unchosen the chosen edge's room kept, so the tab is
    // as wide either way.
    Widget badged(String name, bool on, Widget? badge, Widget words) {
      if (badge == null) return words;
      final row = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: ConstrainedBox(
              constraints: BoxConstraints(minWidth: chosenWords(name)),
              child: words,
            ),
          ),
          const SizedBox(width: FrostedSpacing.s6),
          badge,
        ],
      );
      if (on) return row;
      final edges = chosenEdges();
      return Padding(
        padding: EdgeInsets.only(left: edges.left, right: edges.right),
        child: row,
      );
    }

    Widget draw(String name, Set<WidgetState> states, Widget? badge) {
      final on = states.contains(WidgetState.selected);
      final s = layers.at(states);
      final (edge, edges) = s.edgeOf(
        on ? t.glass.edge : null,
        FrostedStrokes.regular,
      );
      return s.sized(
        SizedBox(
          height: height,
          child: FrostedGlass(
            material: FrostedMaterial.paint,
            radius: BorderRadius.circular(corner),
            shape: cut,
            // The chosen tab is the row's own glass lit under it, level
            // with the row: no rim, no shadow of its own.
            color:
                s.fill ??
                (on
                    ? frostedWash(context, FrostedChosenPlate.fillOf(t))
                    : null),
            overlayColor: s.overlay,
            edge: edge,
            edges: edges,
            shadows: s.lift(const <BoxShadow>[]),
            padding:
                s.padding?.resolve(Directionality.of(context)) ??
                const EdgeInsets.symmetric(
                  horizontal: FrostedChromeMetrics.tabInset,
                ),
            child: Center(
              child: badged(
                name,
                on,
                badge,
                FrostedEase<TextStyle>(
                  value: s.resolveTextStyle(
                    on
                        ? t.textTheme.labelLarge
                              .line(_line)
                              .c(FrostedChosenPlate.foregroundOf(t))
                        : t.textTheme.link.line(_line),
                  ),
                  lerp: FrostedEase.textStyle,
                  // In the ink of where the word stands: the page's off the
                  // plate (FrostedPageForeground), the plate's own on it.
                  builder: (context, words) => frostedCapCentred(
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: FrostedPageForegroundScope.reink(context, words),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    final names = [for (final tab in widget.tabs) frostedPlainText(tab) ?? ''];
    final digits = RawWidgetsLocalizations.of(context);
    // A tab's name, and after it what its badge says (its label, else its
    // count), as the badge reads elsewhere.
    String spoken(int i, String name) {
      final said = switch (widget.badges[i]) {
        FrostedBadge(:final label?) => label,
        FrostedBadge(:final count?) when count > 0 => digits.formatDecimal(
          count,
        ),
        _ => null,
      };
      return said == null ? name : '$name, $said';
    }

    final bar = RawTabBar(
      controller: _controller,
      semanticLabel: label,
      tabs: [
        for (final (i, name) in names.indexed)
          RawTab(label: spoken(i, name), enabled: !inert),
      ],
      // The face is 40 tall; the tab stands in a row a target tall (the
      // floor, 40, or an app's higher one), so its tap reaches the box a
      // screen reader outlines rather than being cut at the face's 40. In a
      // shared row it keeps the width it takes chosen, so choosing one neither
      // cuts its name nor moves the others.
      tabBuilder: (context, tab, details) => ConstrainedBox(
        key: _keys[details.index],
        constraints:
            BoxConstraints.tightFor(
              height: math.max(height, FrostedBreakpoints.hitTargetOf(context)),
            ).copyWith(
              minWidth: widget.expand ? chosenWidth(names[details.index]) : 0,
            ),
        child: Center(
          widthFactor: 1,
          child: frostedRingFor(
            details.states,
            // Held, the glass fades as a pressable's does under a finger.
            FrostedFade(
              opacity: details.states.contains(WidgetState.pressed) ? 0.7 : 1,
              // An inert row shows its choice as it stands, undimmed.
              child: draw(
                names[details.index],
                {...details.states}..remove(WidgetState.disabled),
                widget.badges[details.index],
              ),
            ),
            radius: corner,
            shape: cut,
          ),
        ),
      ),
    );
    final across = _across;
    // The strip scrolls within its line, but the chosen plate's lift and rim
    // and a tab's focus ring reach past the line: its viewport stands that
    // far out on every side, so it clips only what scrolls away, never the
    // plate (cut flat at the strip's start and foot). On a phone the strip
    // runs on under the page's gutters to the screen's edges, the gutter its
    // own padding: the first tab stands on the keyline at rest, and one
    // scrolled under a gutter is drawn, tapped and outlined there.
    Widget strip(double least) => FrostedBleed(
      reach: _stripReach,
      across: across,
      // No scrollbar over the labels, as Material's TabBar.
      child: ScrollConfiguration(
        behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
        child: NotificationListener<ScrollMetricsNotification>(
          onNotification: _measured,
          child: SingleChildScrollView(
            controller: _scroll,
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(
              horizontal: across,
              vertical: _stripReach,
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(minWidth: least),
              child: bar,
            ),
          ),
        ),
      ),
    );
    if (!widget.expand) return strip(0);
    // Tabs that share the line each have at least their words' width; names
    // too long for the line together scroll.
    return LayoutBuilder(
      builder: (context, line) =>
          strip(line.hasBoundedWidth ? line.maxWidth : 0),
    );
  }
}
