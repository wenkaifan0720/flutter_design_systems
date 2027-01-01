/// [BrutalAppBar], [BrutalTabBar], [BrutalNavigationBar],
/// [BrutalNavigationRail] and [BrutalSideNavigation], and [BrutalScaffold] and
/// [BrutalAppShell], which choose one of the last three for the width of the
/// window.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'lists.dart';
import 'localizations.dart';
import 'shared/glyph_slot.dart';
import 'shared/pointer_rule.dart';
import 'shared/ruled_cells.dart';
import 'surface.dart';
import 'theme.dart';
import 'shared/slot.dart';

/// The text size of the labels below the icons: at most 1.3 times the normal
/// one.
TextScaler _labelScaler(BuildContext context) =>
    MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3);

/// The label of a destination below its icon. When the longest one of [among]
/// doesn't fit, all of them get smaller, so that they stay the same size.
Widget _nameUnderGlyph(
  BuildContext context,
  Widget name,
  TextStyle style, {
  required List<BrutalDestination> among,
}) {
  final theme = BrutalTheme.of(context);
  final locale = Localizations.maybeLocaleOf(context);
  final painter = TextPainter(
    textDirection: TextDirection.ltr,
    textScaler: _labelScaler(context),
  );
  var widest = 0.0;
  for (final place in among) {
    painter
      ..text = switch (place.label) {
        Text(:final String data, style: final own) => TextSpan(
          text: theme.letters(data, locale: locale),
          style: style.merge(own),
        ),
        Text(:final InlineSpan textSpan) => TextSpan(
          text: textSpan.toPlainText(includeSemanticsLabels: false),
          style: style,
        ),
        _ => const TextSpan(),
      }
      ..layout();
    widest = math.max(widest, painter.width);
  }
  painter.dispose();
  return FittedBox(
    fit: BoxFit.scaleDown,
    child: ConstrainedBox(
      constraints: BoxConstraints(minWidth: widest),
      child: Center(
        widthFactor: 1,
        heightFactor: 1,
        // A name in spans is drawn as given, and grows no further either.
        child: MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: _labelScaler(context)),
          child: brutalSlot(
            name,
            style,
            (w, s) => Text(
              theme.letters(w, locale: locale),
              semanticsLabel: w,
              maxLines: 1,
              style: s,
            ),
            maxLines: 1,
          ),
        ),
      ),
    ),
  );
}

/// A cell of a navigation bar: its colours are turned over while it is pressed
/// or selected, and it has a bar along its lower edge with the keyboard focus.
class _Cell extends StatelessWidget {
  const _Cell({
    super.key,
    required this.onPressed,
    required this.builder,
    this.layers = const [],
    this.chosen = false,
    this.semanticLabel,
    this.pointer = true,
  });

  /// Whether it gets a border under the pointer.
  final bool pointer;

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
      pointer: pointer,
      builder: builder,
    ),
  );
}

/// The surface of a cell in its [states].
class _CellFace extends StatelessWidget {
  const _CellFace({
    required this.states,
    required this.chosen,
    required this.layers,
    required this.builder,
    required this.pointer,
  });

  /// Whether it gets a border under the pointer.
  final bool pointer;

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
      ground: fill,
      builder: (context, words) => BrutalCellMark(
        states,
        focus: theme.focusColorOn(
          lit ? (layered.backgroundColor ?? c.foreground) : c.surface,
        ),
        ink: words,
        pointer: pointer,
        child: builder(context, words, lit, layered),
      ),
    );
    return reach == EdgeInsets.zero
        ? face
        : BrutalReachingFill(reach: reach, fill: fill, child: face);
  }
}

/// A button at the end of a [BrutalAppBar], with an icon only.
///
/// ```dart
/// BrutalAppBarAction(icon: const Icon(LucideIcons.search), semanticLabel: 'Search', onPressed: () {})
/// ```
class BrutalAppBarAction extends StatelessWidget {
  /// A button with an [icon].
  const BrutalAppBarAction({
    super.key,
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
    this.style,
  });

  /// The icon.
  final Widget icon;

  /// The name for a screen reader.
  final String semanticLabel;

  /// Called on a tap; null disables the button.
  final VoidCallback? onPressed;

  /// Its style, over [BrutalThemeData.iconButtonStyle].
  ///
  /// Uses `backgroundColor` while it is pressed, `foregroundColor`, `iconSize`
  /// and `mouseCursor`. Doesn't use `sideColor`, `padding` and `textStyle`.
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

/// The greatest width of a page's content, as in a [BrutalScreen].
const double _columnWidth = 1200;

/// A bar at the top of a page: a back button with [onBack] or another widget as
/// [leading], the [title], and [actions] at the end. There is a line below it.
///
/// ```dart
/// BrutalAppBar(title: Text('Tickets'), onBack: () => Navigator.pop(context), actions: [BrutalAppBarAction(icon: const Icon(LucideIcons.search), semanticLabel: 'Search', onPressed: () {})])
/// ```
class BrutalAppBar extends StatelessWidget implements PreferredSizeWidget {
  /// A bar with a [title].
  const BrutalAppBar({
    super.key,
    required this.title,
    this.onBack,
    this.leading,
    this.actions = const [],
    this.large = false,
    this.style,
  });

  /// The button that fits the page: a back button on a page that was opened, a
  /// close button in a sheet, and nothing on the first page.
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

  /// The title.
  final Widget title;

  /// Called by the back button; null shows none.
  final VoidCallback? onBack;

  /// What stands at the start instead of the back button, usually
  /// [autoLeading].
  final Widget? leading;

  /// Buttons at the end, usually [BrutalAppBarAction]s.
  final List<Widget> actions;

  /// Whether the title is large, as on a main page. The bar keeps its height,
  /// so the title grows with the user's text size only up to 1.6 times.
  final bool large;

  /// The height without the line.
  static const double height = 56;

  /// Its style, over [BrutalThemeData.appBarStyle].
  ///
  /// Uses `backgroundColor`, `sideColor`, `foregroundColor` for the title and
  /// the back button, `padding`, and `textStyle` for the title. Doesn't use
  /// `shape`, `borderRadius`, `corners`, `depth`, `shadows`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `iconColor`, `motion`, `backgroundBuilder` and
  /// `foregroundBuilder`.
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

/// The styles of the bar, for its back button.
class _BarLayers extends InheritedWidget {
  const _BarLayers({required this.layers, required super.child});

  final List<BrutalStyle?> layers;

  @override
  bool updateShouldNotify(_BarLayers old) => old.layers != layers;
}

/// The back or close button of the bar. Without [onPressed] it closes the page.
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

/// A main page of the app, for the navigation.
///
/// ```dart
/// const BrutalDestination(icon: Icon(LucideIcons.ticket), label: Text('Tickets'))
/// ```
@immutable
class BrutalDestination {
  /// A page with an [icon] and a [label].
  const BrutalDestination({
    required this.icon,
    this.selectedIcon,
    required this.label,
    this.key,
  });

  /// The icon.
  final Widget icon;

  /// The icon while the page is selected; null uses [icon].
  final Widget? selectedIcon;

  /// The name.
  final Widget label;

  /// The key of its button, for a test or a tour.
  final Key? key;
}

/// A navigation bar at the bottom of a phone: a cell with an icon and a name
/// for each main page. The selected one is filled.
///
/// ```dart
/// BrutalNavigationBar(destinations: const [BrutalDestination(icon: Icon(LucideIcons.house), label: Text('Home')), BrutalDestination(icon: Icon(LucideIcons.ticket), label: Text('Tickets'))], selectedIndex: index, onDestinationSelected: (i) => setState(() => index = i))
/// ```
class BrutalNavigationBar extends StatelessWidget {
  /// A bar with [destinations].
  const BrutalNavigationBar({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.style,
  });

  /// Its style, over [BrutalThemeData.navigationBarStyle].
  ///
  /// Uses `backgroundColor` for a selected or pressed cell, `foregroundColor`
  /// for each cell in its state, `sideColor` for the lines, `textStyle` for the
  /// names, `padding`, `iconSize` and `mouseCursor`.
  final BrutalStyle? style;

  /// The main pages, two to five.
  final List<BrutalDestination> destinations;

  /// The index of the selected page.
  final int selectedIndex;

  /// Called with the index of a page when it is chosen.
  final ValueChanged<int> onDestinationSelected;

  @override
  Widget build(BuildContext context) {
    final layers = [style, BrutalTheme.of(context).navigationBarStyle];
    return RawNavigationGroup(
      mode: RawNavigationMode.bar,
      selectedIndex: selectedIndex,
      count: destinations.length,
      child: _barLayout(context, layers, [
        for (final (i, d) in destinations.indexed)
          RawNavigationItem(
            index: i,
            child: _Cell(
              key: d.key,
              pointer: false,
              onPressed: () => onDestinationSelected(i),
              chosen: i == selectedIndex,
              semanticLabel: brutalTextOf(d.label),
              layers: layers,
              builder: (context, words, _, layered) => _barContent(
                context,
                d,
                words,
                layered,
                among: destinations,
                chosen: i == selectedIndex,
              ),
            ),
          ),
      ]),
    );
  }

  // A bar's cell's glyph over its name in capitals.
  static Widget _barContent(
    BuildContext context,
    BrutalDestination d,
    Color words,
    RawStyleOf layered, {
    required List<BrutalDestination> among,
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
        child: _nameUnderGlyph(
          context,
          d.label,
          layered.text(
            BrutalTheme.of(context).textTheme.caption.copyWith(color: words),
          ),
          among: among,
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

/// A narrow navigation at the side of a tablet, with an icon and a name for
/// each main page. The selected one is filled.
///
/// ```dart
/// BrutalNavigationRail(destinations: places, selectedIndex: index, onDestinationSelected: (i) => setState(() => index = i))
/// ```
class BrutalNavigationRail extends StatelessWidget {
  /// A rail with [destinations].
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
  /// Uses `backgroundColor` for a selected or pressed cell, `foregroundColor`
  /// for each cell in its state, `sideColor` for the lines, `textStyle` for the
  /// names, `padding`, `iconSize` and `mouseCursor`.
  final BrutalStyle? style;

  /// The main pages.
  final List<BrutalDestination> destinations;

  /// The index of the selected page.
  final int selectedIndex;

  /// Called with the index of a page when it is chosen.
  final ValueChanged<int> onDestinationSelected;

  /// What stands above the cells, such as the logo of the app.
  final Widget? leading;

  /// The width without the line.
  static const double width = 88;

  @override
  Widget build(BuildContext context) {
    final layers = [style, BrutalTheme.of(context).navigationRailStyle];
    return RawNavigationGroup(
      mode: RawNavigationMode.rail,
      selectedIndex: selectedIndex,
      count: destinations.length,
      child: _railLayout(context, layers, leading, [
        for (final (i, d) in destinations.indexed)
          RawNavigationItem(
            index: i,
            child: _Cell(
              key: d.key,
              pointer: false,
              onPressed: () => onDestinationSelected(i),
              chosen: i == selectedIndex,
              semanticLabel: brutalTextOf(d.label),
              layers: layers,
              builder: (context, words, _, layered) => _railContent(
                context,
                d,
                words,
                layered,
                among: destinations,
                chosen: i == selectedIndex,
              ),
            ),
          ),
      ]),
    );
  }

  // A rail's cell's glyph over its name in capitals.
  static Widget _railContent(
    BuildContext context,
    BrutalDestination d,
    Color words,
    RawStyleOf layered, {
    required List<BrutalDestination> among,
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
        child: _nameUnderGlyph(
          context,
          d.label,
          layered.text(
            BrutalTheme.of(context).textTheme.caption.copyWith(color: words),
          ),
          among: among,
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
          RawNavigationSafeArea(
            child: SizedBox(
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

/// A sidebar for a desktop, with a row for each main page. The selected one is
/// filled.
///
/// ```dart
/// BrutalSideNavigation(header: const Text('ADMIT'), destinations: places, selectedIndex: index, onDestinationSelected: (i) => setState(() => index = i))
/// ```
class BrutalSideNavigation extends StatelessWidget {
  /// A sidebar with [destinations].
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
  /// Uses `backgroundColor` for a selected or pressed row, `foregroundColor`
  /// for each row in its state, `sideColor` for the lines, `textStyle` for the
  /// names, `padding`, `iconSize` and `mouseCursor`.
  final BrutalStyle? style;

  /// The main pages.
  final List<BrutalDestination> destinations;

  /// The index of the selected page.
  final int selectedIndex;

  /// Called with the index of a page when it is chosen.
  final ValueChanged<int> onDestinationSelected;

  /// What stands at the top, such as the name of the app.
  final Widget? header;

  /// What stands at the bottom, such as the user's account.
  final Widget? footer;

  /// The width without the line.
  static const double width = 240;

  @override
  Widget build(BuildContext context) {
    final layers = [style, BrutalTheme.of(context).sideNavigationStyle];
    return RawNavigationGroup(
      mode: RawNavigationMode.sidebar,
      selectedIndex: selectedIndex,
      count: destinations.length,
      child: _sideLayout(context, layers, header, footer, [
        for (final (i, d) in destinations.indexed)
          RawNavigationItem(
            index: i,
            child: _Cell(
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
          ),
      ]),
    );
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
          RawNavigationSafeArea(
            child: SizedBox(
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

/// A page with the navigation of the app: a [BrutalNavigationBar] in a window
/// below 600, a [BrutalNavigationRail] below 1024, and a [BrutalSideNavigation]
/// in a wider one.
///
/// The arrow keys, Home and End move along the navigation, and F6 goes between
/// it and the page. With [showNavigation] false the bar of a phone moves away.
///
/// ```dart
/// BrutalScaffold(appBar: const BrutalAppBar(title: Text('Home')), destinations: places, selectedIndex: 0, onDestinationSelected: (i) {}, body: const SizedBox.expand())
/// ```
class BrutalScaffold extends StatelessWidget {
  /// A page with [body].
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

  /// The content.
  final Widget body;

  /// Whether the bar of a phone is shown. A rail or a sidebar always is.
  final bool showNavigation;

  /// The main button of the page, over the end of its bottom, usually a
  /// [BrutalFloatingButton].
  final Widget? floatingButton;

  /// The bar at the top.
  final Widget? appBar;

  /// The main pages; without any there is no navigation.
  final List<BrutalDestination> destinations;

  /// The index of the selected page.
  final int selectedIndex;

  /// Called with the index of a page when it is chosen.
  final ValueChanged<int>? onDestinationSelected;

  /// The name of the app, at the top of the rail and the sidebar.
  final Widget? brand;

  /// What stands at the bottom of the sidebar.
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
    // Read under the shell, which tells the body what the keyboard takes of it.
    final content0 = Builder(
      builder: (context) => MediaQuery.removePadding(
        context: context,
        removeTop: appBar != null,
        removeBottom: under,
        child: Semantics(
          container: true,
          explicitChildNodes: true,
          child: body,
        ),
      ),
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
      destinationBuilder: _destination(destinations),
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

  // The cell of a place [among] others, as the bar, the rail or the side list
  // draws it.
  static RawDestinationBuilder _destination(List<BrutalDestination> among) =>
      (context, destination, details) {
        final d = destination.data! as BrutalDestination;
        return KeyedSubtree(
          key: d.key,
          child: _CellFace(
            states: details.states,
            pointer: switch (details.mode) {
              RawNavigationMode.sidebar => true,
              _ => false,
            },
            chosen: details.states.contains(WidgetState.selected),
            layers: _layers(BrutalTheme.of(context), details.mode),
            builder: (context, words, _, layered) => switch (details.mode) {
              RawNavigationMode.bar ||
              RawNavigationMode.top => BrutalNavigationBar._barContent(
                context,
                d,
                words,
                layered,
                among: among,
                chosen: details.states.contains(WidgetState.selected),
              ),
              RawNavigationMode.rail => BrutalNavigationRail._railContent(
                context,
                d,
                words,
                layered,
                among: among,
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
      };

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

/// Tabs over a view, with a line below them and a heavy bar on the selected
/// one.
///
/// In a window below 600 they fill the width. In a wider one each is as wide as
/// its text, and they scroll when not all fit. The arrow keys, Home and End
/// change the tab.
///
/// ```dart
/// BrutalTabBar(tabs: const [Text('Upcoming'), Text('Past')], selectedIndex: index, onTap: (i) => setState(() => index = i))
/// ```
class BrutalTabBar extends StatefulWidget {
  /// Tabs with the names [tabs].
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
  /// Uses `backgroundColor` for a pressed tab, `foregroundColor` and
  /// `textStyle` for each tab in its state, `sideColor` for the lines and the
  /// bar, and `padding`.
  final BrutalStyle? style;

  /// The names of the tabs.
  final List<Widget> tabs;

  /// The index of the selected tab.
  final int selectedIndex;

  /// Called with the index of a tab when it is chosen.
  final ValueChanged<int> onTap;

  /// Whether the tabs fill the width; null does so in a window below 600.
  final bool? expand;

  /// The height of the bar on the selected tab.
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

  @override
  Widget build(BuildContext context) {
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
          text: switch (tabs[i]) {
            // As it is drawn, not as it is heard.
            Text(:final InlineSpan textSpan) => textSpan.toPlainText(
              includeSemanticsLabels: false,
            ),
            final tab => brutalTextOf(tab) ?? '',
          },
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

    final boldest = [for (var i = 0; i < tabs.length; i++) boldRoom(i)]
        .fold(0.0, math.max);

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
        builder: (context, words) => BrutalCellMark(
          states,
          focus: theme.focusColorOn(
            details.selection > 0 ? c.foreground : c.surface,
          ),
          ink: words,
          pointer: false,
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
                          // Tabs that share the bar are all set as small as
                          // the longest needs, each being as wide as it.
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              minWidth: wide ? boldest : 0,
                            ),
                            child: Center(
                              widthFactor: 1,
                              heightFactor: 1,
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

/// The navigation of a whole app, which stays while its pages change: a
/// [BrutalNavigationBar], a [BrutalNavigationRail] or a [BrutalSideNavigation],
/// by the width of the window ([modeForWidth]).
///
/// [BrutalAppShell.branches] keeps the open pages of each main page: one opened
/// with `Navigator.push` keeps the rail or the sidebar beside it, while the bar
/// of a phone moves away. [BrutalAppShell] is for pages of your own, such as an
/// `IndexedStack` or a router.
///
/// ```dart
/// BrutalAppShell.branches(destinations: const [BrutalDestination(icon: Icon(LucideIcons.house), label: Text('Home')), BrutalDestination(icon: Icon(LucideIcons.ticket), label: Text('Tickets'))], selectedIndex: place, onDestinationSelected: (i) => setState(() => place = i), branches: [(context) => const Text('Home'), (context) => const Text('Tickets')])
/// ```
class BrutalAppShell extends StatelessWidget {
  /// The navigation around your own [child].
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

  /// The navigation with the open pages of each main page, starting with its
  /// page in [branches].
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

  /// The navigation for a [width]: a bar below 600, a rail below 1024, and a
  /// sidebar above.
  static RawNavigationMode modeFor(double width) => width < 600
      ? RawNavigationMode.bar
      : width < 1024
      ? RawNavigationMode.rail
      : RawNavigationMode.sidebar;

  /// The main pages, as in a [BrutalScaffold].
  final List<BrutalDestination> destinations;

  /// The index of the page shown.
  final int selectedIndex;

  /// Called with the index of a page when it is chosen.
  final ValueChanged<int> onDestinationSelected;

  /// Your own pages; null with [BrutalAppShell.branches].
  final Widget? child;

  /// Builds the first page of each main page, with [BrutalAppShell.branches];
  /// else null.
  final List<WidgetBuilder>? branches;

  /// The keys of the navigators of the main pages, to open a page from outside,
  /// as for a notification.
  final List<GlobalKey<NavigatorState>>? navigatorKeys;

  /// Where the back button goes from the first page of a main page.
  final RawBranchBackBehavior backBehavior;

  /// Whether the bar of a phone moves away while another page is open over a
  /// main page.
  final bool hideBarOnPush;

  /// The main button of the app, over its main pages.
  final BrutalShellAction? action;

  /// The name of the app at the top of the rail or the sidebar, usually a
  /// [BrutalBrand] or a logo.
  final Widget? brand;

  /// Whether the bar of a phone is shown, as when a page of your own covers a
  /// main page. A rail or a sidebar always is.
  final bool showPlaces;

  /// Chooses the navigation for a width; [modeFor] by default.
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
    final destination = BrutalScaffold._destination(places);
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

/// A main page with the main button of the app over it, and the space at the
/// bottom that the button takes.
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

/// The name of the app at the top of its navigation ([BrutalScaffold.brand],
/// [BrutalAppShell.brand]). Where there is no room for it, as in a rail, only
/// the first letter is shown.
///
/// ```dart
/// const BrutalBrand('Admit')
/// ```
class BrutalBrand extends StatelessWidget {
  /// The [name] of the app.
  const BrutalBrand(this.name, {super.key, this.style});

  /// The name.
  final String name;

  /// Its style, over [BrutalThemeData.brandStyle].
  ///
  /// Uses only `foregroundColor`, `padding` and `textStyle`.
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
                narrow
                    ? upperCaseFor(
                        name.characters.first,
                        Localizations.maybeLocaleOf(context),
                      )
                    : name,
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

/// The main button of the app, in the accent colour with
/// [BrutalShellAction.accent], or else white.
class _ActButton extends StatelessWidget {
  const _ActButton(this.action);

  final BrutalShellAction action;

  /// The width and height.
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

/// The main button of an app beside its navigation, such as one that adds
/// something.
///
/// ```dart
/// BrutalShellAction(icon: const Icon(LucideIcons.plus), tooltip: 'New event', onPressed: (context) => openNewEvent(context))
/// ```
@immutable
class BrutalShellAction {
  /// A button with an [icon].
  const BrutalShellAction({
    required this.icon,
    required this.onPressed,
    this.tooltip,
    this.accent = true,
    this.key,
  });

  /// The icon.
  final Widget icon;

  /// Called on a tap, with a context below the navigator of the app.
  final void Function(BuildContext context) onPressed;

  /// What the button does, such as "New book", for its tooltip and a screen
  /// reader; null uses [BrutalLocalizations.newActionTooltip].
  final String? tooltip;

  /// Whether the button has the accent colour; else it is white.
  final bool accent;

  /// The key of the button.
  final Key? key;
}
