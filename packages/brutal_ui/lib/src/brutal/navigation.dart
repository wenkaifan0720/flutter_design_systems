/// Brutal's navigation, all cells on shared rules: [BrutalAppBar] with its
/// [BrutalAppBarAction]s, [BrutalTabBar], and the three ways between an
/// app's places ([BrutalNavigationBar] under 600 px, [BrutalNavigationRail]
/// to 1024, [BrutalSideNavigation] past it), which [BrutalScaffold] picks by
/// width.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'lists.dart';
import 'localizations.dart';
import 'shared/glyph_slot.dart';
import 'shared/ruled_cells.dart';
import 'surface.dart';
import 'theme.dart';
import 'shared/slot.dart';

/// The text under a bar's or a rail's icons grow with the reader's text size
/// only to 1.3, as Flutter's own bottom navigation bar's do, and shrink to
/// their cell where even that would not fit, as a tab bar's do on iOS: never
/// cut off.
TextScaler _labelScaler(BuildContext context) =>
    MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3);

/// A cell that turns over to text colour while pressed or chosen, and shows its
/// keyboard focus as a bar along its lower edge. Every navigation cell is
/// one.
class _Cell extends StatelessWidget {
  const _Cell({
    super.key,
    required this.onPressed,
    required this.builder,
    this.layers = const [],
    this.chosen = false,
    this.semanticLabel,
  });

  final VoidCallback? onPressed;
  final bool chosen;
  final String? semanticLabel;
  final List<BrutalStyle?> layers;
  final Widget Function(
    BuildContext context,
    Color words,
    bool lit,
    RawStyleOf layered,
  )
  builder;

  @override
  Widget build(BuildContext context) => RawButton(
    mouseCursor: brutalCursor(layers),
    onPressed: onPressed,
    selected: chosen,
    semanticSelected: chosen ? true : null,
    semanticLabel: semanticLabel,
    excludeSemantics: true,
    builder: (context, states, _) => _CellFace(
      states: states,
      chosen: chosen,
      layers: layers,
      builder: builder,
    ),
  );
}

/// A navigation cell's paint for its [states]: text colour while pressed or
/// [chosen], a bar inside its lower edge while it has keyboard focus. A
/// [_Cell]'s, and a [BrutalScaffold]'s destinations' in ui_core's shell.
class _CellFace extends StatelessWidget {
  const _CellFace({
    required this.states,
    required this.chosen,
    required this.layers,
    required this.builder,
  });

  final Set<WidgetState> states;
  final bool chosen;
  final List<BrutalStyle?> layers;
  final Widget Function(
    BuildContext context,
    Color words,
    bool lit,
    RawStyleOf layered,
  )
  builder;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf(layers, {
      ...states,
      if (chosen) WidgetState.selected,
    });
    final lit = chosen || states.contains(WidgetState.pressed);
    final disabled = states.contains(WidgetState.disabled);
    final words =
        layered.foregroundColor ??
        (disabled
            ? c.disabled
            : lit
            ? c.onColor(layered.backgroundColor ?? c.foreground)
            : c.foreground);
    final fill = lit
        ? (layered.backgroundColor ?? c.foreground)
        : c.foreground.withValues(alpha: 0);
    // In a ruled row (a bar's) the fill runs on under the rules round the
    // cell, so no light seam shows where the two meet.
    final reach = BrutalCellReach.of(context);
    final face = AnimatedBrutalSurface(
      motion: BrutalTheme.of(context).motion.color,
      decoration: layered.form(
        BrutalSurfaceDecoration(
          fill: reach == EdgeInsets.zero
              ? fill
              : c.foreground.withValues(alpha: 0),
          border: c.foreground.withValues(alpha: 0),
          foreground: words,
          borderWidth: 0,
        ),
      ),
      child: CustomPaint(
        foregroundPainter: states.contains(WidgetState.focused)
            ? BrutalInsetFocusPainter(
                theme.focusColorOn(
                  lit ? (layered.backgroundColor ?? c.foreground) : c.surface,
                ),
              )
            : null,
        child: builder(context, words, lit, layered),
      ),
    );
    return reach == EdgeInsets.zero
        ? face
        : BrutalReachingFill(reach: reach, fill: fill, child: face);
  }
}

/// A square action cell at the end of a [BrutalAppBar]: a glyph, its own
/// rule at its start.
///
/// Reads [style]'s `fill` (while pressed), `foreground` and `iconSize`, then
/// [BrutalThemeData.iconButtonStyle]'s.
///
/// ```dart
/// BrutalAppBarAction(icon: const Icon(LucideIcons.search), semanticLabel: 'Search', onPressed: () {})
/// ```
class BrutalAppBarAction extends StatelessWidget {
  /// An action showing [icon].
  const BrutalAppBarAction({
    super.key,
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
    this.style,
  });

  /// The glyph, 24 px.
  final Widget icon;

  /// What a screen reader calls it.
  final String semanticLabel;

  /// Called when pressed; null disables it.
  final VoidCallback? onPressed;

  /// Its style, over [BrutalThemeData.iconButtonStyle].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `side`, `shape`,
  /// `borderRadius`, `corners`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `iconSize`, `mouseCursor`, `depth`, `shadows`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final BrutalStyle? style;

  @override
  Widget build(BuildContext context) => SizedBox(
    // Its sizes set its width; its height is the bar's.
    width: RawStyleOf([
      style,
      BrutalTheme.of(context).iconButtonStyle,
    ], const {}).sizeOf(const Size.square(BrutalAppBar.height)).width,
    child: _Cell(
      onPressed: onPressed,
      semanticLabel: semanticLabel,
      layers: [style, BrutalTheme.of(context).iconButtonStyle],
      builder: (context, words, _, layered) => Center(
        child: IconTheme.merge(
          data: IconThemeData(size: layered.iconSize ?? 24, color: words),
          child: icon,
        ),
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(
        DiagnosticsProperty<BrutalStyle>('style', style, defaultValue: null),
      );
  }
}

/// The widest a page's content stands, inside its margins, as
/// [BrutalScreen] lays it.
const double _columnWidth = 1200;

/// The bar over a screen: a back cell at the start when [onBack] is set
/// (or the [leading] cell given, usually [autoLeading]'s), the [title] in
/// the title type on the page's column, and square [actions] at the end,
/// each on a full-height rule. A rule runs under the whole bar.
///
/// Reads [style]'s `fill` (the bar), `edge` (its rules), `foreground` (the
/// title and the back glyph) and `textStyle` (the title), then
/// [BrutalThemeData.appBarStyle]'s.
///
/// ```dart
/// BrutalAppBar(title: Text('Tickets'), onBack: () => Navigator.pop(context), actions: [BrutalAppBarAction(icon: const Icon(LucideIcons.search), semanticLabel: 'Search', onPressed: () {})])
/// ```
class BrutalAppBar extends StatelessWidget implements PreferredSizeWidget {
  /// A bar titled [title].
  const BrutalAppBar({
    super.key,
    required this.title,
    this.onBack,
    this.leading,
    this.actions = const [],
    this.large = false,
    this.style,
  });

  /// The way out the route implies, for [leading]: a back cell on a pushed
  /// page, a close cell in a sheet ([RawRoutePresentation.sheet]), nothing at
  /// a root. Either pops the route. [key] goes on the cell.
  ///
  /// ```dart
  /// BrutalAppBar(title: Text('Event'), leading: BrutalAppBar.autoLeading(context))
  /// ```
  static Widget? autoLeading(BuildContext context, {Key? key}) =>
      switch (RawRoutePresentation.of(context)) {
        RawRoutePresentation.root => null,
        RawRoutePresentation.pushed => _ExitCell(key: key, close: false),
        RawRoutePresentation.sheet => _ExitCell(key: key, close: true),
      };

  /// The screen's name.
  final Widget title;

  /// Called by the back cell; null: no back cell.
  final VoidCallback? onBack;

  /// The start cell in place of the back cell, usually [autoLeading]'s;
  /// it stands in a square cell on the bar's rule.
  final Widget? leading;

  /// Action cells at the end, usually [BrutalAppBarAction]s.
  final List<Widget> actions;

  /// Whether the title stands in the headline type: a top-level screen's.
  /// The bar keeps its one row, so its rule meets the rule under the head of
  /// a rail or a side list beside it; the headline grows with the reader's
  /// text to 1.6 times, the most the row holds (a Cupertino navigation bar's
  /// title stops growing too), and a longer title ends in an ellipsis.
  final bool large;

  /// The bar's row's height, without the rule.
  static const double height = 56;

  /// Its style, over [BrutalThemeData.appBarStyle].
  ///
  /// `shape`, `borderRadius`, `corners`, `depth` and `shadows` don't apply: the
  /// bar runs flat from edge to edge under the status bar. `minimumSize`,
  /// `maximumSize` and `fixedSize` don't apply: its height is its
  /// [preferredSize], which the page lays out.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `padding` and
  /// `textStyle`.
  final BrutalStyle? style;

  // The room the bar keeps below its row for its rule: a rule up to 4 px.
  static const double _ruleRoom = 4;

  @override
  Size get preferredSize => const Size.fromHeight(height + _ruleRoom);

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.appBarStyle], const {});
    final rule = layered.side?.color ?? layered.sideColor;
    final words = layered.foregroundColor ?? c.foreground;
    final top = MediaQuery.paddingOf(context).top;
    final margin = BrutalSpacing.pageMargin(MediaQuery.sizeOf(context).width);
    final back = onBack;
    final start = leading ?? (back == null ? null : _ExitCell(onPressed: back));
    // The title stands on the page's column: past the column's widest, the
    // page centres it, and the title keeps to its start edge.
    Widget row(double width) {
      final column =
          margin +
          (width - (_columnWidth + 2 * margin)).clamp(0.0, double.infinity) / 2;
      final lead = start == null
          ? column
          : (column - height - theme.borderWidth).clamp(
              BrutalSpacing.regular,
              double.infinity,
            );
      return SizedBox(
        height: height,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (start != null) ...[
              SizedBox(width: height, child: start),
              BrutalRule(vertical: true, color: rule),
            ],
            Expanded(
              child: Padding(
                padding:
                    layered.padding(Directionality.of(context)) ??
                    EdgeInsetsDirectional.only(
                      start: lead,
                      end: BrutalSpacing.regular,
                    ),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Semantics(
                    header: true,
                    child: brutalSlot(
                      title,
                      layered.text(
                        (large
                                ? theme.textTheme.headline
                                : theme.textTheme.title)
                            .copyWith(color: words),
                      ),
                      (w, s) => RawCapCenter(
                        capHeightFactor: theme.capHeightFactor,
                        child: Text(
                          w,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textScaler: large
                              ? MediaQuery.textScalerOf(context)
                                    .clamp(maxScaleFactor: 1.6)
                              : null,
                          style: s,
                        ),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ),
            ),
            for (final action in actions) ...[
              BrutalRule(vertical: true, color: rule),
              action,
            ],
          ],
        ),
      );
    }

    return _BarLayers(
      layers: [style, theme.appBarStyle],
      child: ColoredBox(
        color: layered.backgroundColor ?? c.paper,
        child: Padding(
          padding: EdgeInsets.only(top: top),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              LayoutBuilder(
                builder: (context, constraints) => row(constraints.maxWidth),
              ),
              BrutalRule(color: rule),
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
      ..add(DiagnosticsProperty<Widget>('title', title))
      ..add(ObjectFlagProperty<VoidCallback>.has('onBack', onBack))
      ..add(FlagProperty('large', value: large, ifTrue: 'large'))
      ..add(
        DiagnosticsProperty<BrutalStyle>('style', style, defaultValue: null),
      );
  }
}

/// The bar's style layers, for its exit cell.
class _BarLayers extends InheritedWidget {
  const _BarLayers({required this.layers, required super.child});

  final List<BrutalStyle?> layers;

  @override
  bool updateShouldNotify(_BarLayers old) => old.layers != layers;
}

/// The bar's back or close cell: the arrow (or the cross) in the bar's
/// words, turning over to text colour while pressed. Given no [onPressed], it pops
/// the route it stands in.
class _ExitCell extends StatelessWidget {
  const _ExitCell({super.key, this.close = false, this.onPressed});

  final bool close;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final layers =
        context.getInheritedWidgetOfExactType<_BarLayers>()?.layers ??
        [theme.appBarStyle];
    final bar = RawStyleOf(layers, const {});
    final words = RawWidgetsLocalizations.of(context);
    return _Cell(
      onPressed: onPressed ?? () => Navigator.maybePop(context),
      semanticLabel: close ? words.closeButtonLabel : words.backButtonTooltip,
      layers: [
        BrutalStyle(
          foregroundColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.pressed) ? null : bar.foregroundColor,
          ),
        ),
      ],
      builder: (context, words, _, _) => Center(
        child: brutalGlyph(
          context,
          close ? RawGlyph.close : RawGlyph.back,
          size: 24,
          color: words,
        ),
      ),
    );
  }
}

/// One of an app's places, for [BrutalNavigationBar], [BrutalNavigationRail],
/// [BrutalSideNavigation], [BrutalScaffold] and [BrutalAppShell].
///
/// ```dart
/// const BrutalDestination(icon: Icon(LucideIcons.ticket), label: Text('Tickets'))
/// ```
@immutable
class BrutalDestination {
  /// A place called [label], shown by [icon] ([selectedIcon] while chosen).
  const BrutalDestination({
    required this.icon,
    this.selectedIcon,
    required this.label,
    this.key,
  });

  /// Its glyph (usually an `Icon`), drawn at the cell's icon size in its
  /// text colour, as Flutter's `NavigationDestination.icon` is.
  final Widget icon;

  /// Its glyph while chosen; null, [icon].
  final Widget? selectedIcon;

  /// Its name.
  final Widget label;

  /// The key on its cell, the target a test or a walkthrough taps.
  final Key? key;
}

/// The bar of an app's places along a phone's bottom: a cell for each, all
/// the same width, on full-height rules, under a rule across the screen.
/// The chosen cell is filled with text colour.
///
/// Reads [style]'s `fill` (a chosen or pressed cell's), `foreground` (in
/// each cell's states), `edge` (the rules), `textStyle` (the names) and
/// `iconSize`, then [BrutalThemeData.navigationBarStyle]'s.
///
/// ```dart
/// BrutalNavigationBar(destinations: const [BrutalDestination(icon: Icon(LucideIcons.house), label: Text('Home')), BrutalDestination(icon: Icon(LucideIcons.ticket), label: Text('Tickets'))], selectedIndex: index, onDestinationSelected: (i) => setState(() => index = i))
/// ```
class BrutalNavigationBar extends StatelessWidget {
  /// A bar over [destinations].
  const BrutalNavigationBar({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.style,
  });

  /// Its style, over [BrutalThemeData.navigationBarStyle].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `mouseCursor`, `depth`, `shadows`,
  /// `motion`, `backgroundBuilder` and `foregroundBuilder`.
  final BrutalStyle? style;

  /// The places, two to five.
  final List<BrutalDestination> destinations;

  /// The chosen place.
  final int selectedIndex;

  /// Called with the place chosen.
  final ValueChanged<int> onDestinationSelected;

  @override
  Widget build(BuildContext context) {
    final layers = [style, BrutalTheme.of(context).navigationBarStyle];
    return _barLayout(context, layers, [
      for (final (i, d) in destinations.indexed)
        _Cell(
          key: d.key,
          onPressed: () => onDestinationSelected(i),
          chosen: i == selectedIndex,
          semanticLabel: brutalTextOf(d.label),
          layers: layers,
          builder: (context, words, _, layered) => _barContent(
            context,
            d,
            words,
            layered,
            chosen: i == selectedIndex,
          ),
        ),
    ]);
  }

  // A bar's cell's glyph over its name in capitals.
  static Widget _barContent(
    BuildContext context,
    BrutalDestination d,
    Color words,
    RawStyleOf layered, {
    bool chosen = false,
  }) => Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      BrutalGlyphSlot(
        chosen ? d.selectedIcon ?? d.icon : d.icon,
        size: layered.iconSize ?? 24,
        color: words,
      ),
      const SizedBox(height: BrutalSpacing.tight),
      // A long name shrinks to its cell, a tight step clear of its sides.
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: BrutalSpacing.tight),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: brutalSlot(
            d.label,
            layered.text(
              BrutalTheme.of(context).textTheme.caption.copyWith(color: words),
            ),
            (w, s) => Text(
              BrutalTheme.of(context).letters(w),
              textScaler: _labelScaler(context),
              maxLines: 1,
              style: s,
            ),
            maxLines: 1,
          ),
        ),
      ),
    ],
  );

  // The bar round its [cells]: all the same width on full-height rules,
  // under a rule across, over the safe area's foot. The rules are drawn over
  // the cells, a chosen cell's ink running on under them.
  static Widget _barLayout(
    BuildContext context,
    List<BrutalStyle?> layers,
    List<Widget> cells,
  ) {
    final theme = BrutalTheme.of(context);
    final bottom = MediaQuery.paddingOf(context).bottom;
    final bar = RawStyleOf(layers, const {});
    final rule = bar.side?.color ?? bar.sideColor;
    final half = theme.borderWidth / 2;
    return ColoredBox(
      color: theme.colors.paper,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Stack(
            children: [
              Padding(
                padding: EdgeInsets.only(top: theme.borderWidth),
                // Its sizes set the bar's height.
                child: SizedBox(
                  height: bar.sizeOf(const Size(0, 64)).height,
                  child: Padding(
                    padding:
                        bar.padding(Directionality.of(context)) ??
                        EdgeInsets.zero,
                    child: brutalRuledCells(
                      cells: cells,
                      gap: theme.borderWidth,
                      rule: () => BrutalRule(vertical: true, color: rule),
                      reach: (i) => EdgeInsetsDirectional.fromSTEB(
                        i > 0 ? half : 0,
                        half,
                        i < cells.length - 1 ? half : 0,
                        0,
                      ),
                      ruleRise: half,
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 0,
                top: 0,
                right: 0,
                child: IgnorePointer(child: BrutalRule(color: rule)),
              ),
            ],
          ),
          SizedBox(height: bottom),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<BrutalStyle>('style', style, defaultValue: null),
      )
      ..add(IterableProperty<BrutalDestination>('destinations', destinations))
      ..add(IntProperty('selectedIndex', selectedIndex))
      ..add(
        ObjectFlagProperty<ValueChanged<int>>.has(
          'onDestinationSelected',
          onDestinationSelected,
        ),
      );
  }
}

/// The column of an app's places at a tablet's side: square cells stacked
/// on shared rules, a rule down its end. The chosen cell is filled with
/// text colour.
///
/// Reads [style]'s `fill` (a chosen or pressed cell's), `foreground` (in
/// each cell's states), `edge` (the rules), `textStyle` (the names) and
/// `iconSize`, then [BrutalThemeData.navigationRailStyle]'s.
///
/// ```dart
/// BrutalNavigationRail(destinations: places, selectedIndex: index, onDestinationSelected: (i) => setState(() => index = i))
/// ```
class BrutalNavigationRail extends StatelessWidget {
  /// A rail over [destinations].
  const BrutalNavigationRail({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.leading,
    this.style,
  });

  /// Its style, over [BrutalThemeData.navigationRailStyle].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `mouseCursor`, `depth`, `shadows`,
  /// `motion`, `backgroundBuilder` and `foregroundBuilder`.
  final BrutalStyle? style;

  /// The places.
  final List<BrutalDestination> destinations;

  /// The chosen place.
  final int selectedIndex;

  /// Called with the place chosen.
  final ValueChanged<int> onDestinationSelected;

  /// What stands over the cells: the app's mark.
  final Widget? leading;

  /// The rail's width, without its rule.
  static const double width = 88;

  @override
  Widget build(BuildContext context) {
    final layers = [style, BrutalTheme.of(context).navigationRailStyle];
    return _railLayout(context, layers, leading, [
      for (final (i, d) in destinations.indexed)
        _Cell(
          key: d.key,
          onPressed: () => onDestinationSelected(i),
          chosen: i == selectedIndex,
          semanticLabel: brutalTextOf(d.label),
          layers: layers,
          builder: (context, words, _, layered) => _railContent(
            context,
            d,
            words,
            layered,
            chosen: i == selectedIndex,
          ),
        ),
    ]);
  }

  // A rail's cell's glyph over its name in capitals.
  static Widget _railContent(
    BuildContext context,
    BrutalDestination d,
    Color words,
    RawStyleOf layered, {
    bool chosen = false,
  }) => Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      BrutalGlyphSlot(
        chosen ? d.selectedIcon ?? d.icon : d.icon,
        size: layered.iconSize ?? 24,
        color: words,
      ),
      const SizedBox(height: BrutalSpacing.tight),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: BrutalSpacing.tight),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: brutalSlot(
            d.label,
            layered.text(
              BrutalTheme.of(context).textTheme.caption.copyWith(color: words),
            ),
            (w, s) => Text(
              BrutalTheme.of(context).letters(w),
              textScaler: _labelScaler(context),
              maxLines: 1,
              style: s,
            ),
            maxLines: 1,
          ),
        ),
      ),
    ],
  );

  // The rail round its [cells]: [leading] over them, each 72 tall on a
  // shared rule, a rule down its end.
  static Widget _railLayout(
    BuildContext context,
    List<BrutalStyle?> layers,
    Widget? leading,
    List<Widget> cells,
  ) {
    final theme = BrutalTheme.of(context);
    final pad = MediaQuery.paddingOf(context);
    final frame = RawStyleOf(layers, const {});
    final rule = frame.side?.color ?? frame.sideColor;
    return ColoredBox(
      color: theme.colors.paper,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            // Its sizes set the rail's width.
            width: frame.sizeOf(const Size(width, 0)).width,
            // Places that outgrow a short window scroll, never spill.
            child: SingleChildScrollView(
              primary: false,
              padding:
                  (frame.padding(Directionality.of(context)) ??
                      EdgeInsets.zero) +
                  EdgeInsets.only(top: pad.top, bottom: pad.bottom),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    height: BrutalAppBar.height,
                    child: Center(child: leading),
                  ),
                  BrutalRule(color: rule),
                  for (final cell in cells) ...[
                    SizedBox(height: 72, child: cell),
                    BrutalRule(color: rule),
                  ],
                ],
              ),
            ),
          ),
          BrutalRule(vertical: true, color: rule),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<BrutalStyle>('style', style, defaultValue: null),
      )
      ..add(IterableProperty<BrutalDestination>('destinations', destinations))
      ..add(IntProperty('selectedIndex', selectedIndex))
      ..add(
        ObjectFlagProperty<ValueChanged<int>>.has(
          'onDestinationSelected',
          onDestinationSelected,
        ),
      );
  }
}

/// The list of an app's places down a desktop's side: a header cell, then a
/// row for each place on a shared rule, a rule down its end. The chosen row
/// is filled with text colour.
///
/// Reads [style]'s `fill` (a chosen or pressed cell's), `foreground` (in
/// each cell's states), `edge` (the rules), `textStyle` (the names) and
/// `iconSize`, then [BrutalThemeData.sideNavigationStyle]'s.
///
/// ```dart
/// BrutalSideNavigation(header: const Text('ADMIT'), destinations: places, selectedIndex: index, onDestinationSelected: (i) => setState(() => index = i))
/// ```
class BrutalSideNavigation extends StatelessWidget {
  /// A side list over [destinations].
  const BrutalSideNavigation({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.header,
    this.footer,
    this.style,
  });

  /// Its style, over [BrutalThemeData.sideNavigationStyle].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `mouseCursor`, `depth`, `shadows`,
  /// `motion`, `backgroundBuilder` and `foregroundBuilder`.
  final BrutalStyle? style;

  /// The places.
  final List<BrutalDestination> destinations;

  /// The chosen place.
  final int selectedIndex;

  /// Called with the place chosen.
  final ValueChanged<int> onDestinationSelected;

  /// What stands in the top cell: the app's name.
  final Widget? header;

  /// What stands at the foot: the account.
  final Widget? footer;

  /// The list's width, without its rule.
  static const double width = 240;

  @override
  Widget build(BuildContext context) {
    final layers = [style, BrutalTheme.of(context).sideNavigationStyle];
    return _sideLayout(context, layers, header, footer, [
      for (final (i, d) in destinations.indexed)
        _Cell(
          key: d.key,
          onPressed: () => onDestinationSelected(i),
          chosen: i == selectedIndex,
          semanticLabel: brutalTextOf(d.label),
          layers: layers,
          builder: (context, words, _, layered) => _sideContent(
            context,
            d,
            words,
            layered,
            chosen: i == selectedIndex,
          ),
        ),
    ]);
  }

  // A side row's glyph beside its name.
  static Widget _sideContent(
    BuildContext context,
    BrutalDestination d,
    Color words,
    RawStyleOf layered, {
    bool chosen = false,
  }) {
    final theme = BrutalTheme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: BrutalSpacing.regular),
      child: Row(
        children: [
          BrutalGlyphSlot(
            chosen ? d.selectedIcon ?? d.icon : d.icon,
            size: layered.iconSize ?? 20,
            color: words,
          ),
          const SizedBox(width: BrutalSpacing.medium),
          Expanded(
            child: brutalSlot(
              d.label,
              layered.text(theme.textTheme.label.copyWith(color: words)),
              (w, s) => RawCapCenter(
                capHeightFactor: theme.capHeightFactor,
                child: Text(
                  w,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: s,
                ),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  // The side list round its [cells]: [header]'s cell, the rows 52 tall on
  // shared rules, [footer] at the foot, a rule down its end.
  static Widget _sideLayout(
    BuildContext context,
    List<BrutalStyle?> layers,
    Widget? header,
    Widget? footer,
    List<Widget> cells,
  ) {
    final theme = BrutalTheme.of(context);
    final pad = MediaQuery.paddingOf(context);
    final frame = RawStyleOf(layers, const {});
    final rule = frame.side?.color ?? frame.sideColor;
    final inset = frame.padding(Directionality.of(context)) ?? EdgeInsets.zero;
    return ColoredBox(
      color: theme.colors.paper,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            // Its sizes set the column's width.
            width: frame.sizeOf(const Size(width, 0)).width,
            // Places that outgrow a short window scroll, never spill; the
            // footer keeps the foot while there is room.
            child: CustomScrollView(
              primary: false,
              slivers: [
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                    inset.left,
                    pad.top + inset.top,
                    inset.right,
                    0,
                  ),
                  sliver: SliverList.list(
                    addSemanticIndexes: false,
                    children: [
                      SizedBox(
                        height: BrutalAppBar.height,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: BrutalSpacing.regular,
                          ),
                          child: Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: DefaultTextStyle.merge(
                              style: theme.textTheme.title,
                              child: header ?? const SizedBox.shrink(),
                            ),
                          ),
                        ),
                      ),
                      BrutalRule(color: rule),
                      for (final cell in cells) ...[
                        SizedBox(height: 52, child: cell),
                        BrutalRule(color: rule),
                      ],
                    ],
                  ),
                ),
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      inset.left,
                      0,
                      inset.right,
                      pad.bottom + inset.bottom,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (footer != null) ...[
                          BrutalRule(color: rule),
                          footer,
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          BrutalRule(vertical: true, color: rule),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<BrutalStyle>('style', style, defaultValue: null),
      )
      ..add(IterableProperty<BrutalDestination>('destinations', destinations))
      ..add(IntProperty('selectedIndex', selectedIndex))
      ..add(
        ObjectFlagProperty<ValueChanged<int>>.has(
          'onDestinationSelected',
          onDestinationSelected,
        ),
      );
  }
}

/// A screen with its places: under 600 px wide a [BrutalNavigationBar]
/// along the bottom, to 1024 a [BrutalNavigationRail], past it a
/// [BrutalSideNavigation]; [appBar] over [body] beside or above them, and
/// the screen's one [floatingButton] over the body's bottom end.
///
/// The frame is ui_core's ([RawAdaptiveShell]): the places are one tab
/// stop, on the chosen one; the arrows along them move the keyboard
/// (wrapping, Home and End to the ends) and Enter or Space chooses; F6 moves
/// between the places and the body. A screen reader hears each place as a
/// tab ("Tickets, tab 2 of 3"), the bar as a tab bar and the side list as
/// the navigation menu. With [showNavigation] false the phone's bar springs
/// away and the body takes its space.
///
/// ```dart
/// BrutalScaffold(appBar: const BrutalAppBar(title: Text('Home')), destinations: places, selectedIndex: 0, onDestinationSelected: (i) {}, body: const SizedBox.expand())
/// ```
class BrutalScaffold extends StatelessWidget {
  /// A screen of [body].
  const BrutalScaffold({
    super.key,
    required this.body,
    this.appBar,
    this.destinations = const [],
    this.selectedIndex = 0,
    this.onDestinationSelected,
    this.brand,
    this.sideFooter,
    this.floatingButton,
    this.showNavigation = true,
  });

  /// The screen's content.
  final Widget body;

  /// Whether a phone's bar stands; false springs it away (a page pushed over
  /// the root covers it). A rail or a side list stays.
  final bool showNavigation;

  /// The screen's one act, held over [body] at its bottom end the page's
  /// margin in (above the bar on a phone): usually a [BrutalFloatingButton].
  final Widget? floatingButton;

  /// The bar over it.
  final Widget? appBar;

  /// The app's places; none: no navigation.
  final List<BrutalDestination> destinations;

  /// The chosen place.
  final int selectedIndex;

  /// Called with the place chosen.
  final ValueChanged<int>? onDestinationSelected;

  /// The app's name, at the head of the rail and the side list.
  final Widget? brand;

  /// What stands at the foot of the side list.
  final Widget? sideFooter;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final width = MediaQuery.sizeOf(context).width;
    final places = destinations.isNotEmpty && onDestinationSelected != null;
    // The bar stands under the body, which leaves it the safe area's foot.
    final under = places && width < 600 && showNavigation;
    // The body is a semantics container of its own, so a navigator in it (a
    // router's shell) hides only what lies under its page, never the places
    // beside it or the bar over it. Its children keep nodes of their own: a
    // route's node there forms only when a list opens over it otherwise, and
    // on the web that moves the field's input and blurs the tap's focus.
    final content0 = MediaQuery.removePadding(
      context: context,
      removeTop: appBar != null,
      removeBottom: under,
      child: Semantics(container: true, explicitChildNodes: true, child: body),
    );
    final fab = floatingButton;
    final margin = BrutalSpacing.pageMargin(width);
    final column = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ?appBar,
        Expanded(
          child: fab == null
              ? content0
              : Stack(
                  fit: StackFit.expand,
                  children: [
                    content0,
                    PositionedDirectional(
                      end: margin,
                      bottom:
                          margin +
                          (under ? 0 : MediaQuery.paddingOf(context).bottom),
                      child: fab,
                    ),
                  ],
                ),
        ),
      ],
    );
    if (!places) return ColoredBox(color: theme.colors.paper, child: column);
    // Brutal's widths, by the window's: the bar under 600, the rail to 1024,
    // the side list past it.
    final content = RawAdaptiveShell(
      navigationMotion: RawMotion.spring(
        dampingRatio: BrutalTheme.of(context).motion.overlaySpring.dampingRatio,
        stiffness: BrutalTheme.of(context).motion.overlaySpring.stiffness,
      ),
      mode: BrutalAppShell.modeFor(width),
      showNavigation: showNavigation,
      destinations: [
        for (final d in destinations)
          RawNavigationDestination(
            label: brutalTextOf(d.label) ?? '',
            icon: d.icon,
            selectedIcon: d.selectedIcon,
            labelWidget: d.label,
            data: d,
          ),
      ],
      selectedIndex: selectedIndex,
      onDestinationSelected: onDestinationSelected!,
      destinationBuilder: _destination,
      navigationBuilder: _navigation(brand, sideFooter),
      body: column,
    );
    return ColoredBox(color: theme.colors.paper, child: content);
  }

  // The style layers of the places in [mode].
  static List<BrutalStyle?> _layers(
    BrutalThemeData theme,
    RawNavigationMode mode,
  ) => [
    switch (mode) {
      RawNavigationMode.bar ||
      RawNavigationMode.top => theme.navigationBarStyle,
      RawNavigationMode.rail => theme.navigationRailStyle,
      RawNavigationMode.sidebar => theme.sideNavigationStyle,
    },
  ];

  // A place's cell, as the bar, the rail or the side list draws it.
  static Widget _destination(
    BuildContext context,
    RawNavigationDestination destination,
    RawDestinationDetails details,
  ) {
    final d = destination.data! as BrutalDestination;
    return KeyedSubtree(
      key: d.key,
      child: _CellFace(
        states: details.states,
        chosen: details.states.contains(WidgetState.selected),
        layers: _layers(BrutalTheme.of(context), details.mode),
        builder: (context, words, _, layered) => switch (details.mode) {
          RawNavigationMode.bar ||
          RawNavigationMode.top => BrutalNavigationBar._barContent(
            context,
            d,
            words,
            layered,
            chosen: details.states.contains(WidgetState.selected),
          ),
          RawNavigationMode.rail => BrutalNavigationRail._railContent(
            context,
            d,
            words,
            layered,
            chosen: details.states.contains(WidgetState.selected),
          ),
          RawNavigationMode.sidebar => BrutalSideNavigation._sideContent(
            context,
            d,
            words,
            layered,
            chosen: details.states.contains(WidgetState.selected),
          ),
        },
      ),
    );
  }

  // The places laid out for their mode, [brand] at the head of a rail, a
  // side list or a header, [sideFooter] at the side list's foot.
  static RawNavigationBuilder _navigation(Widget? brand, Widget? sideFooter) =>
      (context, details) {
        final layers = _layers(BrutalTheme.of(context), details.mode);
        return switch (details.mode) {
          RawNavigationMode.bar => BrutalNavigationBar._barLayout(
            context,
            layers,
            details.destinations,
          ),
          RawNavigationMode.top => _topLayout(context, layers, brand, details),
          RawNavigationMode.rail => BrutalNavigationRail._railLayout(
            context,
            layers,
            brand,
            details.destinations,
          ),
          RawNavigationMode.sidebar => BrutalSideNavigation._sideLayout(
            context,
            layers,
            brand,
            sideFooter,
            details.destinations,
          ),
        };
      };

  // The places across the top, when an app asks for them there: [brand] at
  // the start, the bar's cells on shared rules, a rule under them.
  static Widget _topLayout(
    BuildContext context,
    List<BrutalStyle?> layers,
    Widget? brand,
    RawNavigationDetails details,
  ) {
    final theme = BrutalTheme.of(context);
    final frame = RawStyleOf(layers, const {});
    final rule = frame.side?.color ?? frame.sideColor;
    return ColoredBox(
      color: theme.colors.paper,
      child: Padding(
        padding: EdgeInsets.only(top: MediaQuery.paddingOf(context).top),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: 64,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (brand != null) ...[
                    SizedBox(
                      width: BrutalSideNavigation.width,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: BrutalSpacing.regular,
                        ),
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: DefaultTextStyle.merge(
                            style: theme.textTheme.title,
                            child: brand,
                          ),
                        ),
                      ),
                    ),
                    BrutalRule(vertical: true, color: rule),
                  ],
                  Expanded(
                    child: details.group(
                      brutalRuledCells(
                        cells: details.destinations,
                        gap: theme.borderWidth,
                        rule: () => BrutalRule(vertical: true, color: rule),
                        reach: (i) => EdgeInsetsDirectional.fromSTEB(
                          i > 0 ? theme.borderWidth / 2 : 0,
                          0,
                          i < details.destinations.length - 1
                              ? theme.borderWidth / 2
                              : 0,
                          theme.borderWidth / 2,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            BrutalRule(color: rule),
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<BrutalDestination>('destinations', destinations))
      ..add(IntProperty('selectedIndex', selectedIndex))
      ..add(
        ObjectFlagProperty<ValueChanged<int>>.has(
          'onDestinationSelected',
          onDestinationSelected,
        ),
      )
      ..add(
        FlagProperty(
          'showNavigation',
          value: showNavigation,
          ifFalse: 'navigation hidden',
        ),
      );
  }
}

/// A row of tabs over a view: cells on full-height rules over a rule across.
/// The chosen tab stands on a heavy text colour bar and reads in bold text colour; the
/// others are muted. Below 600 px the cells span the row; wider, each takes
/// its text's width and the rule runs on, scrolling sideways when more tabs
/// than fit.
///
/// The bar is ui_core's ([RawTabBar]): one tab stop, on the chosen tab;
/// the arrows move the choice along it (mirrored right to left), wrapping
/// round, Home and End to the ends. A screen reader hears a tab bar, "Past,
/// tab 2 of 2". The chosen tab's bar grows from the rule on the tabs' spring.
///
/// Reads [style]'s `fill` (a pressed tab's), `foreground` (in each tab's
/// states: selected while chosen), `edge` (the rules and the chosen tab's
/// bar), `padding` and `textStyle`, then [BrutalThemeData.tabBarStyle]'s.
///
/// ```dart
/// BrutalTabBar(tabs: const [Text('Upcoming'), Text('Past')], selectedIndex: index, onTap: (i) => setState(() => index = i))
/// ```
class BrutalTabBar extends StatefulWidget {
  /// Tabs reading [tabs].
  const BrutalTabBar({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onTap,
    this.expand,
    this.style,
  });

  /// Its style, over [BrutalThemeData.tabBarStyle].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `depth`, `shadows`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final BrutalStyle? style;

  /// The tabs' names.
  final List<Widget> tabs;

  /// The chosen tab.
  final int selectedIndex;

  /// Called with the tab chosen.
  final ValueChanged<int> onTap;

  /// Whether the cells span the row; null: below 600 px they do.
  final bool? expand;

  /// The chosen tab's bar's height.
  static const double barHeight = 6;

  @override
  State<BrutalTabBar> createState() => _BrutalTabBarState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<BrutalStyle>('style', style, defaultValue: null),
      )
      ..add(IterableProperty<Widget>('tabs', tabs))
      ..add(IntProperty('selectedIndex', selectedIndex))
      ..add(ObjectFlagProperty<ValueChanged<int>>.has('onTap', onTap))
      ..add(DiagnosticsProperty<bool>('expand', expand, defaultValue: null));
  }
}

class _BrutalTabBarState extends State<BrutalTabBar>
    with TickerProviderStateMixin {
  late RawTabController _controller = _make();

  RawTabController _make() => RawTabController(
    motion: RawMotion.spring(
      dampingRatio: BrutalTheme.of(context).motion.moveSpring.dampingRatio,
      stiffness: BrutalTheme.of(context).motion.moveSpring.stiffness,
    ),
    length: widget.tabs.length,
    initialIndex: widget.tabs.isEmpty
        ? 0
        : widget.selectedIndex.clamp(0, widget.tabs.length - 1),
    vsync: this,
  )..addListener(_chosen);

  // A tab the person chose: the caller's to take.
  void _chosen() {
    final at = _controller.index;
    if (at != widget.selectedIndex) widget.onTap(at);
  }

  @override
  void didUpdateWidget(BrutalTabBar old) {
    super.didUpdateWidget(old);
    if (old.tabs.length != widget.tabs.length) {
      _controller.dispose();
      _controller = _make();
    } else if (widget.selectedIndex != _controller.index &&
        widget.selectedIndex >= 0 &&
        widget.selectedIndex < widget.tabs.length) {
      _controller.animateTo(widget.selectedIndex);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // It measures its words as it builds: it builds again when the
  // platform's fonts change (a face or a script's fallback arriving on
  // the web), so its widths follow the words drawn.
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: PaintingBinding.instance.systemFonts,
    builder: (context, _) => _measured(context),
  );

  Widget _measured(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final tabs = widget.tabs;
    final wide = widget.expand ?? MediaQuery.sizeOf(context).width < 600;
    final layers = [widget.style, theme.tabBarStyle];
    final frame = RawStyleOf(layers, const {});
    final rule = frame.side?.color ?? frame.sideColor;
    final boldLayer = RawStyleOf(layers, const {WidgetState.selected});
    final textScaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);
    final base = DefaultTextStyle.of(context).style;
    // The width of tab [i]'s words chosen (in bold), to the whole pixel.
    double boldRoom(int i) {
      final painter = TextPainter(
        text: TextSpan(
          text: brutalTextOf(tabs[i]) ?? '',
          style: base.merge(
            boldLayer.text(
              theme.textTheme.label.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
        ),
        textDirection: direction,
        textScaler: textScaler,
        maxLines: 1,
      )..layout();
      final room = painter.width.ceilToDouble();
      painter.dispose();
      return room;
    }

    Widget cell(RawTabDetails details) {
      final i = details.index;
      final chosen = details.selection >= 0.5;
      final states = details.states;
      final layered = RawStyleOf(layers, {
        ...states,
        if (chosen) WidgetState.selected,
      });
      final pressed = states.contains(WidgetState.pressed);
      final words =
          layered.foregroundColor ??
          (pressed
              ? c.onColor(layered.backgroundColor ?? c.foreground)
              : chosen
              ? c.foreground
              : c.textMuted);
      final bar =
          theme.borderWidth +
          (BrutalTabBar.barHeight - theme.borderWidth) *
              details.selection.clamp(0.0, 1.0);
      final padding =
          layered.padding(Directionality.of(context)) ??
          const EdgeInsets.symmetric(horizontal: BrutalSpacing.regular);
      final face = AnimatedBrutalSurface(
        motion: BrutalTheme.of(context).motion.color,
        decoration: layered.form(
          BrutalSurfaceDecoration(
            fill: pressed
                ? (layered.backgroundColor ?? c.foreground)
                : c.foreground.withValues(alpha: 0),
            border: c.foreground.withValues(alpha: 0),
            foreground: words,
            borderWidth: 0,
          ),
        ),
        child: CustomPaint(
          foregroundPainter: states.contains(WidgetState.focused)
              ? BrutalInsetFocusPainter(
                  theme.focusColorOn(
                    details.selection > 0 ? c.foreground : c.surface,
                  ),
                )
              : null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Padding(
                  padding: padding,
                  child: Center(
                    widthFactor: 1,
                    // Every tab keeps the room of its words in bold, so
                    // choosing one moves nothing: ui_core measures a tab
                    // once and holds it to that width.
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minWidth: boldRoom(i)),
                      child: Center(
                        widthFactor: 1,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: brutalSlot(
                            tabs[i],
                            layered.text(
                              theme.textTheme.label.copyWith(
                                color: words,
                                fontWeight: chosen
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                            ),
                            (w, s) => RawCapCenter(
                              capHeightFactor: theme.capHeightFactor,
                              child: Text(
                                w,
                                maxLines: 1,
                                softWrap: false,
                                style: s,
                              ),
                            ),
                            maxLines: 1,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              // Every tab keeps the bar's room, so the labels share a line
              // whichever is chosen; the chosen tab's grows from the rule.
              SizedBox(
                height: BrutalTabBar.barHeight,
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: SizedBox(
                    height: bar,
                    width: double.infinity,
                    child: ColoredBox(color: rule ?? c.foreground),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
      // A tab that hugs its words is as wide as they are in bold (a
      // scrolling bar gives it no width of its own). Measured here, not read
      // from the words' intrinsic width, which Flutter keeps from the face
      // they were first set in after another face arrives.
      final sized = wide
          ? face
          : SizedBox(width: boldRoom(i) + padding.horizontal, child: face);
      if (i == 0) return sized;
      // The rule it shares with the tab before, on its start side. Not a
      // row: ui_core sizes a tab to its words to the fraction of a pixel.
      return Stack(
        children: [
          Padding(
            padding: EdgeInsetsDirectional.only(start: theme.borderWidth),
            child: sized,
          ),
          PositionedDirectional(
            start: 0,
            top: 0,
            bottom: 0,
            child: BrutalRule(vertical: true, color: rule),
          ),
        ],
      );
    }

    // Its sizes set the tabs' height.
    return SizedBox(
      height: frame.sizeOf(const Size(0, 48)).height + theme.borderWidth,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: BrutalRule(color: rule),
          ),
          // Tabs that hug their words scroll sideways when more of them
          // than fit; tabs that fill share the width.
          Positioned.fill(
            child: RawTabBar(
              controller: _controller,
              isScrollable: !wide,
              tabs: [
                for (final tab in tabs)
                  RawTab(label: brutalTextOf(tab) ?? '', labelWidget: tab),
              ],
              tabBuilder: (context, tab, details) => cell(details),
            ),
          ),
        ],
      ),
    );
  }
}

/// The app's frame: its places and its pages, at every width, through
/// ui_core's `RawAdaptiveShell`. On a phone (under 600 wide) the places
/// stand in [BrutalNavigationBar]'s bar along the bottom; to 1024 in
/// [BrutalNavigationRail]'s rail down the start; past it in
/// [BrutalSideNavigation]'s side list, the app's [brand] at the head of the
/// rail or the list. [modeForWidth] moves those widths. The app's one
/// [action] is a [BrutalFloatingButton] over a root page's bottom end,
/// which the page's [BrutalScreen] keeps clear.
///
/// A screen reader hears the places as tabs ("Tickets, tab 2 of 3"); the
/// arrows move along them, Enter or Space chooses one, and F6 moves between
/// them and the page. A toast stands above the phone's bar.
///
/// [BrutalAppShell.branches] keeps a stack of pages for each place: a page
/// pushed on one (`Navigator.of(context).push`) keeps the rail or the side
/// list beside it while the phone's bar steps away, and back pops it.
/// [BrutalAppShell] stands round the app's own [child] (an `IndexedStack`,
/// a router's shell), and [showPlaces] hides the phone's bar.
///
/// ```dart
/// BrutalAppShell.branches(destinations: const [BrutalDestination(icon: Icon(LucideIcons.house), label: Text('Home')), BrutalDestination(icon: Icon(LucideIcons.ticket), label: Text('Tickets'))], selectedIndex: place, onDestinationSelected: (i) => setState(() => place = i), branches: [(context) => const Text('Home'), (context) => const Text('Tickets')])
/// ```
class BrutalAppShell extends StatelessWidget {
  /// The app's places round its own [child].
  const BrutalAppShell({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required Widget this.child,
    this.action,
    this.brand,
    this.showPlaces = true,
    this.modeForWidth = BrutalAppShell.modeFor,
  }) : branches = null,
       navigatorKeys = null,
       backBehavior = RawBranchBackBehavior.firstDestination,
       hideBarOnPush = false;

  /// The app's places, each with a stack of pages of its own, starting on
  /// its [branches] page.
  const BrutalAppShell.branches({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required List<WidgetBuilder> this.branches,
    this.navigatorKeys,
    this.backBehavior = RawBranchBackBehavior.firstDestination,
    this.hideBarOnPush = true,
    this.action,
    this.brand,
    this.showPlaces = true,
    this.modeForWidth = BrutalAppShell.modeFor,
  }) : child = null;

  /// Brutal's places for a shell [width] wide: the bar under 600, the rail
  /// to 1024, the side list past it.
  static RawNavigationMode modeFor(double width) => width < 600
      ? RawNavigationMode.bar
      : width < 1024
      ? RawNavigationMode.rail
      : RawNavigationMode.sidebar;

  /// The app's places, as [BrutalScaffold] takes them.
  final List<BrutalDestination> destinations;

  /// The place shown.
  final int selectedIndex;

  /// Called with the place chosen.
  final ValueChanged<int> onDestinationSelected;

  /// The app's own pages ([BrutalAppShell]); null for
  /// [BrutalAppShell.branches].
  final Widget? child;

  /// Each place's first page ([BrutalAppShell.branches]); null round a
  /// [child].
  final List<WidgetBuilder>? branches;

  /// The places' navigators, to push onto one from outside it (a
  /// notification opening a page).
  final List<GlobalKey<NavigatorState>>? navigatorKeys;

  /// Where back goes from a place's first page.
  final RawBranchBackBehavior backBehavior;

  /// Whether the phone's bar steps away while a page is pushed over a
  /// place's first page; the rail and the side list stay.
  final bool hideBarOnPush;

  /// The app's one act, over a root page.
  final BrutalShellAction? action;

  /// The app's name, at the head of the rail or the side list: usually a
  /// [BrutalBrand], or the app's mark.
  final Widget? brand;

  /// Whether a phone's bar stands: false while a page of the app's own
  /// covers a root (a rail or a side list stays).
  final bool showPlaces;

  /// How the places show for the shell's width: [modeFor] by default.
  final RawNavigationModeForWidth modeForWidth;

  @override
  Widget build(BuildContext context) {
    final act = action;
    final head = brand;
    final places = destinations;
    final raw = [
      for (final d in places)
        RawNavigationDestination(
          label: brutalTextOf(d.label) ?? '',
          icon: d.icon,
          selectedIcon: d.selectedIcon,
          labelWidget: d.label,
          data: d,
        ),
    ];
    const destination = BrutalScaffold._destination;
    final navigation = BrutalScaffold._navigation(head, null);
    final branches = this.branches;
    final Widget shell;
    if (branches == null) {
      // Over the app's own pages the act stands while the places do: a page
      // of the app's own pushed over a root on a phone covers both.
      final phone = MediaQuery.sizeOf(context).width < 600;
      shell = RawAdaptiveShell(
        navigationMotion: RawMotion.spring(
          dampingRatio: BrutalTheme.of(context)
              .motion
              .overlaySpring
              .dampingRatio,
          stiffness: BrutalTheme.of(context).motion.overlaySpring.stiffness,
        ),
        modeForWidth: modeForWidth,
        showNavigation: showPlaces,
        destinations: raw,
        selectedIndex: selectedIndex,
        onDestinationSelected: onDestinationSelected,
        destinationBuilder: destination,
        navigationBuilder: navigation,
        body: Semantics(
          container: true,
          explicitChildNodes: true,
          child: act == null || (phone && !showPlaces)
              ? child!
              : _ActOver(action: act, child: child!),
        ),
      );
    } else {
      // Each place's first page wears the act; a page pushed over it covers
      // it, as it covers the page.
      shell = RawAdaptiveShell.branches(
        navigationMotion: RawMotion.spring(
          dampingRatio: BrutalTheme.of(context)
              .motion
              .overlaySpring
              .dampingRatio,
          stiffness: BrutalTheme.of(context).motion.overlaySpring.stiffness,
        ),
        modeForWidth: modeForWidth,
        showNavigation: showPlaces,
        hideBarOnPush: hideBarOnPush,
        backBehavior: backBehavior,
        navigatorKeys: navigatorKeys,
        destinations: raw,
        selectedIndex: selectedIndex,
        onDestinationSelected: onDestinationSelected,
        destinationBuilder: destination,
        navigationBuilder: navigation,
        branches: [
          for (final root in branches)
            act == null
                ? root
                : (context) => _ActOver(action: act, child: root(context)),
        ],
      );
    }
    return ColoredBox(
      color: BrutalTheme.of(context).colors.paper,
      child: shell,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<BrutalDestination>('destinations', destinations))
      ..add(IntProperty('selectedIndex', selectedIndex))
      ..add(
        ObjectFlagProperty<ValueChanged<int>>.has(
          'onDestinationSelected',
          onDestinationSelected,
        ),
      )
      ..add(IntProperty('branches', branches?.length, defaultValue: null))
      ..add(
        IterableProperty<GlobalKey<NavigatorState>>(
          'navigatorKeys',
          navigatorKeys,
          defaultValue: null,
        ),
      )
      ..add(
        EnumProperty<RawBranchBackBehavior>(
          'backBehavior',
          backBehavior,
          defaultValue: RawBranchBackBehavior.firstDestination,
        ),
      )
      ..add(
        FlagProperty(
          'hideBarOnPush',
          value: hideBarOnPush,
          ifTrue: 'bar hidden on push',
        ),
      )
      ..add(
        DiagnosticsProperty<BrutalShellAction>(
          'action',
          action,
          defaultValue: null,
        ),
      )
      ..add(DiagnosticsProperty<Widget>('brand', brand, defaultValue: null))
      ..add(FlagProperty('showPlaces', value: showPlaces, ifTrue: 'showPlaces'))
      ..add(
        ObjectFlagProperty<RawNavigationModeForWidth>(
          'modeForWidth',
          modeForWidth,
          ifPresent: modeForWidth == BrutalAppShell.modeFor ? null : 'custom',
        ),
      );
  }
}

/// A root page with the shell's act over its bottom end, the page's margin
/// in, and the space the act takes for the page's [BrutalScreen] to keep
/// clear.
class _ActOver extends StatelessWidget {
  const _ActOver({required this.action, required this.child});

  final BrutalShellAction action;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final margin = BrutalSpacing.pageMargin(MediaQuery.sizeOf(context).width);
    return Stack(
      fit: StackFit.expand,
      children: [
        RawShellInsets(bottomInset: _ActButton.side + margin, child: child),
        PositionedDirectional(
          end: margin,
          bottom: margin + MediaQuery.paddingOf(context).bottom,
          child: _ActButton(action),
        ),
      ],
    );
  }
}

/// The app's name at the head of its places ([BrutalScaffold.brand],
/// [BrutalAppShell.brand]): in the title type where it fits, its first
/// letter, centred, where it does not (a rail). A screen reader hears it as
/// a heading.
///
/// ```dart
/// const BrutalBrand('Admit')
/// ```
class BrutalBrand extends StatelessWidget {
  /// The app's [name].
  const BrutalBrand(this.name, {super.key, this.style});

  /// The app's name.
  final String name;

  /// Its style, over [BrutalThemeData.brandStyle]: `foreground`,
  /// `padding` and `textStyle`.
  ///
  /// Reads only `foreground`, `padding` and `textStyle`.
  final BrutalStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('name', name))
      ..add(
        DiagnosticsProperty<BrutalStyle>('style', style, defaultValue: null),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final layered = RawStyleOf([style, theme.brandStyle], const {});
    return LayoutBuilder(
      builder: (context, constraints) {
        final narrow = constraints.maxWidth < 120;
        return Semantics(
          header: true,
          label: name,
          child: ExcludeSemantics(
            // Its height's room only: the side list and the top bar set it on
            // their cells' start edge, the rail centres its letter.
            child: Padding(
              padding:
                  layered.padding(Directionality.of(context)) ??
                  const EdgeInsets.symmetric(vertical: BrutalSpacing.regular),
              child: Text(
                narrow ? name.characters.first.toUpperCase() : name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: narrow ? TextAlign.center : TextAlign.start,
                style: layered
                    .text(theme.textTheme.title)
                    .copyWith(
                      color: layered.foregroundColor ?? theme.colors.foreground,
                    ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// The shell's act: the signal square when it is the app's standing
/// invitation ([BrutalShellAction.accent]), else a white one.
class _ActButton extends StatelessWidget {
  const _ActButton(this.action);

  final BrutalShellAction action;

  /// The square's side.
  static const double side = 64;

  @override
  Widget build(BuildContext context) {
    final c = BrutalTheme.of(context).colors;
    return KeyedSubtree(
      key: action.key,
      child: BrutalFloatingButton(
        icon: action.icon,
        tooltip:
            action.tooltip ?? BrutalLocalizations.of(context).newActionTooltip,
        onPressed: () => action.onPressed(context),
        style: action.accent
            ? null
            : BrutalStyle(
                backgroundColor: WidgetStatePropertyAll(c.surface),
                foregroundColor: WidgetStatePropertyAll(c.foreground),
              ),
      ),
    );
  }
}

/// The app's one act beside its places (add, write, capture): the signal
/// square over a root page's bottom end when [accent], a white one when
/// not.
///
/// ```dart
/// BrutalShellAction(icon: const Icon(LucideIcons.plus), tooltip: 'New event', onPressed: (context) => openNewEvent(context))
/// ```
@immutable
class BrutalShellAction {
  /// An act wearing [icon].
  const BrutalShellAction({
    required this.icon,
    required this.onPressed,
    this.tooltip,
    this.accent = true,
    this.key,
  });

  /// Its glyph, usually an `Icon`.
  final Widget icon;

  /// Called with a context under the app's navigator when it is pressed.
  final void Function(BuildContext context) onPressed;

  /// What it does ("New book"), shown in its tooltip and said by a screen
  /// reader, its only name; null says [BrutalLocalizations.newActionTooltip]
  /// ("New").
  final String? tooltip;

  /// Whether it is the app's standing invitation, the signal square; else
  /// a white one.
  final bool accent;

  /// The key on its button.
  final Key? key;
}
