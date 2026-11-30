/// Sketch's way round an app: the places in the hand, the current one with
/// a loop drawn round its glyph (a phone's bar, a tablet's rail) or drawn
/// round in a box, twice (a desktop's side column). A top bar holds the
/// page's name in the hand over a pencil line.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'button.dart';
import 'icons.dart';
import 'parts/page_column.dart';
import 'pencil.dart';
import 'theme.dart';

// A desk's app bar's height (from 600 wide): the side column's header
// stands in a band as tall, so its words sit on the bar title's line.
const double _deskBarHeight = 68;

/// A page's top bar: a back key (or [leading]), the page's [title] in the
/// hand and its [actions], over a pencil line. On a [SketchScreen] its
/// title, its keys and its [bottom] keep to the page's column
/// ([SketchScreen.maxWidth]), so at a desktop's width the keys end where
/// the page's content does; its paper and its line run the page's width.
///
/// ```dart
/// SketchAppBar(title: 'Settings', onBack: () => Navigator.pop(context))
/// ```
///
/// {@category Shell and navigation}
class SketchAppBar extends StatelessWidget {
  /// A top bar.
  const SketchAppBar({
    super.key,
    this.title,
    this.onBack,
    this.leading,
    this.actions = const [],
    this.bottom,
    this.style,
  });

  /// The page's name.
  final String? title;

  /// Called by the back key; shows one when given.
  final VoidCallback? onBack;

  /// A key at the bar's start, when there is no back key.
  final Widget? leading;

  /// Keys at the bar's end.
  final List<Widget> actions;

  /// A row under the bar (tabs, a search field).
  final Widget? bottom;

  /// Overrides, over [SketchThemeData.appBarStyle]: [RawStyle.fill] its
  /// paper, [RawStyle.foreground] the title's colour, [RawStyle.textStyle]
  /// its style, [RawStyle.padding] the bar's.
  final SketchStyle? style;

  /// The bar's height on a phone, under the status bar; 68 from 600 wide.
  static const double height = 60;

  /// A back key: an arrow pointing against the reading direction.
  static Widget backKey(BuildContext context, VoidCallback onBack) =>
      SketchIconButton(
        icon: Transform.flip(
          flipX: Directionality.of(context) == TextDirection.rtl,
          child: const SketchIcon(LucideIcons.arrowLeft),
        ),
        semanticLabel: RawWidgetsLocalizations.of(context).backButtonTooltip,
        onPressed: onBack,
      );

  /// A close key, for a page raised as a sheet.
  static Widget closeKey(BuildContext context, VoidCallback onClose) =>
      SketchIconButton(
        icon: const SketchIcon(LucideIcons.x),
        semanticLabel: RawWidgetsLocalizations.of(context).closeButtonLabel,
        onPressed: onClose,
      );

  /// The key the route at [context] wants at a bar's start: back on a
  /// pushed page, close on a sheet, none on a root page.
  static Widget? autoLeading(BuildContext context) {
    final presentation = RawRoutePresentation.of(context);
    if (presentation == RawRoutePresentation.root) return null;
    void leave() => Navigator.of(context).maybePop();
    return presentation == RawRoutePresentation.sheet
        ? closeKey(context, leave)
        : backKey(context, leave);
  }

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.appBarStyle], const {});
    final media = MediaQuery.of(context);
    final wide = media.size.width >= 600;
    final margin = SketchSpacing.pageMargin(media.size.width);
    final start = onBack != null ? backKey(context, onBack!) : leading;
    final column = SketchPageColumn.maybeOf(context);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: SketchRule(
        color: c.pencil,
        seed: sketchSeed('bar${title ?? ''}'),
        child: ColoredBox(
          color: layered.fill ?? c.paper,
          child: _OnColumn(
            maxWidth: column == null ? null : column + 2 * margin,
            child: Padding(
              padding:
                  layered.padding(Directionality.of(context)) ??
                  EdgeInsetsDirectional.fromSTEB(
                    start == null ? margin : margin - 8,
                    media.padding.top,
                    actions.isEmpty ? margin : margin - 8,
                    0,
                  ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: wide ? _deskBarHeight : height,
                    ),
                    child: Row(
                      children: [
                        if (start != null) ...[
                          start,
                          const SizedBox(width: SketchSpacing.small),
                        ],
                        Expanded(
                          child: title == null
                              ? const SizedBox()
                              : Semantics(
                                  header: true,
                                  child: RawCapCenter(
                                    capHeightFactor:
                                        theme.textTheme.handCapHeightFactor,
                                    child: Text(
                                      title!,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style:
                                          (wide
                                                  ? theme.textTheme.headline
                                                  : theme.textTheme.title)
                                              .merge(layered.textStyle)
                                              .copyWith(
                                                color: layered.foreground,
                                              ),
                                    ),
                                  ),
                                ),
                        ),
                        for (final action in actions) ...[
                          const SizedBox(width: SketchSpacing.tight),
                          action,
                        ],
                      ],
                    ),
                  ),
                  ?bottom,
                ],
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
      ..add(StringProperty('title', title, defaultValue: null))
      ..add(FlagProperty('back', value: onBack != null, ifTrue: 'back'))
      ..add(IntProperty('actions', actions.length));
  }
}

// [child] held to [maxWidth] at the start of the width it is given; all of
// it with no [maxWidth].
class _OnColumn extends StatelessWidget {
  const _OnColumn({required this.maxWidth, required this.child});

  final double? maxWidth;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final most = maxWidth;
    if (most == null) return child;
    return Align(
      alignment: AlignmentDirectional.topStart,
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: most),
        child: child,
      ),
    );
  }
}

/// One place in an app's navigation.
///
/// ```dart
/// const SketchDestination(icon: SketchIcons.bookOpen, label: 'Books')
/// ```
///
/// {@category Shell and navigation}
@immutable
class SketchDestination {
  /// A place.
  const SketchDestination({required this.icon, required this.label, this.key});

  /// Its glyph.
  final IconData icon;

  /// Its name.
  final String label;

  /// A key for its item, for a test to find it by.
  final Key? key;
}

Color? _placeWash(SketchColors c, Set<WidgetState> states) =>
    states.contains(WidgetState.pressed)
    ? c.pressWash
    : states.contains(WidgetState.hovered)
    ? c.hoverWash
    : null;

// A place's name in a bar or a rail grows a third at most: five names share
// a phone's width, each staying whole, printing smaller past its width.
TextScaler _placeNameScaler(BuildContext context) =>
    MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3);

// A place in a bar or a rail: its glyph (a loop drawn round it when it is
// the current place) over its name.
Widget _stackedPlace(
  BuildContext context,
  SketchDestination d,
  Set<WidgetState> states,
  bool current,
  double height,
) {
  final theme = SketchTheme.of(context);
  final c = theme.colors;
  final tone = current ? c.accent : c.inkMuted;
  return SizedBox(
    height: height,
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(
          width: 52,
          height: 32,
          child: SketchFrame(
            seed: sketchSeed('place${d.label}'),
            ink: SketchInk(
              round: true,
              edge: current ? c.accent : c.accent.withValues(alpha: 0),
              stroke: 1.6,
              wash: _placeWash(c, states),
            ),
            child: Center(child: SketchIcon(d.icon, size: 22, color: tone)),
          ),
        ),
        const SizedBox(height: 2),
        Flexible(
          child: SketchScribble(
            shown: states.contains(WidgetState.focused),
            seed: sketchSeed(d.label),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                d.label,
                maxLines: 1,
                textAlign: TextAlign.center,
                textScaler: _placeNameScaler(context),
                style: theme.textTheme.labelSmall.copyWith(color: tone),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

// A place in the side column: its glyph and its name in a row, drawn round
// in a box, twice, when it is the current place.
Widget _rowPlace(
  BuildContext context,
  SketchDestination d,
  Set<WidgetState> states,
  bool current,
) {
  final theme = SketchTheme.of(context);
  final c = theme.colors;
  return ConstrainedBox(
    constraints: const BoxConstraints(
      minHeight: SketchSideNavigation.itemHeight,
    ),
    child: SketchFrame(
      seed: sketchSeed('side${d.label}'),
      ink: SketchInk(
        fill: current ? SketchColors.mix(c.accent, 0.09, c.surface) : null,
        edge: current ? c.pencil : null,
        emphasis: current ? 1 : 0,
        stroke: theme.stroke,
        wash: _placeWash(c, states),
        radii: theme.radiiFor(
          const RawCorners.all(RawCorner.small),
          const Size(232, 42),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: SketchSpacing.medium),
        child: Row(
          children: [
            SketchIcon(
              d.icon,
              size: 20,
              color: current ? c.accent : c.inkMuted,
            ),
            const SizedBox(width: SketchSpacing.medium),
            Flexible(
              child: SketchScribble(
                shown: states.contains(WidgetState.focused),
                seed: sketchSeed(d.label),
                child: RawCapCenter(
                  capHeightFactor: theme.textTheme.handCapHeightFactor,
                  child: Text(
                    d.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.label.copyWith(
                      color: current ? c.ink : c.inkMuted,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

List<Widget> _ownItems(
  List<SketchDestination> destinations,
  int selectedIndex,
  ValueChanged<int> onSelected,
  Widget Function(BuildContext, SketchDestination, Set<WidgetState>, bool) face,
) => [
  for (final (i, d) in destinations.indexed)
    KeyedSubtree(
      key: d.key,
      child: RawButton(
        onPressed: () => onSelected(i),
        selected: i == selectedIndex,
        semanticSelected: i == selectedIndex,
        semanticLabel: d.label,
        excludeSemantics: true,
        builder: (context, states, _) =>
            face(context, d, states, i == selectedIndex),
      ),
    ),
];

void _ignore(int _) {}

/// A phone's navigation: the places in a row at the screen's foot, under a
/// pencil line. Most apps want [SketchScaffold], which chooses it by width.
///
/// ```dart
/// SketchNavigationBar(destinations: places, selectedIndex: at, onDestinationSelected: go)
/// ```
///
/// {@category Shell and navigation}
class SketchNavigationBar extends StatelessWidget {
  /// A row of places.
  const SketchNavigationBar({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.style,
  }) : _items = null;

  const SketchNavigationBar._shell(List<Widget> this._items)
    : destinations = const [],
      selectedIndex = 0,
      onDestinationSelected = _ignore,
      style = null;

  final List<Widget>? _items;

  /// The places.
  final List<SketchDestination> destinations;

  /// The current place.
  final int selectedIndex;

  /// Called with the place chosen.
  final ValueChanged<int> onDestinationSelected;

  /// Overrides, over [SketchThemeData.navigationStyle]: [RawStyle.fill] the
  /// bar's paper.
  final SketchStyle? style;

  /// A place's height.
  static const double itemHeight = 64;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final layered = RawStyleOf([style, theme.navigationStyle], const {});
    final media = MediaQuery.of(context);
    final items =
        _items ??
        _ownItems(
          destinations,
          selectedIndex,
          onDestinationSelected,
          (context, d, states, current) => RawTapTargetPadding(
            child: _stackedPlace(context, d, states, current, itemHeight),
          ),
        );
    final Widget strip = SketchRule(
      color: theme.colors.pencil,
      side: AxisDirection.up,
      seed: 0x6261,
      child: ColoredBox(
        color: layered.fill ?? theme.colors.paper,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            SketchSpacing.small,
            SketchSpacing.small,
            SketchSpacing.small,
            SketchSpacing.small + media.padding.bottom,
          ),
          child: Row(children: [for (final k in items) Expanded(child: k)]),
        ),
      ),
    );
    if (_items != null) return strip;
    return Semantics(container: true, explicitChildNodes: true, child: strip);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('destinations', destinations.length))
      ..add(IntProperty('selectedIndex', selectedIndex));
  }
}

/// A tablet's navigation: the places down a rail at the screen's start, a
/// pencil line at its end, an [action] key over them.
///
/// ```dart
/// SketchNavigationRail(destinations: places, selectedIndex: at, onDestinationSelected: go)
/// ```
///
/// {@category Shell and navigation}
class SketchNavigationRail extends StatelessWidget {
  /// A rail of places.
  const SketchNavigationRail({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.action,
  }) : _items = null;

  const SketchNavigationRail._shell(List<Widget> this._items, {this.action})
    : destinations = const [],
      selectedIndex = 0,
      onDestinationSelected = _ignore;

  /// The places.
  final List<SketchDestination> destinations;

  /// The current place.
  final int selectedIndex;

  /// Called with the place chosen.
  final ValueChanged<int> onDestinationSelected;

  /// A key over the places (a screen's main action).
  final Widget? action;

  final List<Widget>? _items;

  /// The rail's width.
  static const double width = 88;

  /// A place's height.
  static const double itemHeight = 64;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final media = MediaQuery.of(context);
    final items =
        _items ??
        _ownItems(
          destinations,
          selectedIndex,
          onDestinationSelected,
          (context, d, states, current) =>
              _stackedPlace(context, d, states, current, itemHeight),
        );
    return SketchRule(
      color: theme.colors.pencil,
      side: AxisDirection.right,
      seed: 0x7261,
      child: ColoredBox(
        color: theme.colors.paper,
        child: SizedBox(
          width: width,
          child: Padding(
            padding: EdgeInsets.only(
              top: media.padding.top + SketchSpacing.regular,
              bottom: media.padding.bottom + SketchSpacing.regular,
            ),
            child: Column(
              children: [
                if (action != null) ...[
                  action!,
                  const SizedBox(height: SketchSpacing.large),
                ],
                for (final (i, k) in items.indexed) ...[
                  if (i > 0) const SizedBox(height: SketchSpacing.tight),
                  SizedBox(width: width - 12, child: k),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A desktop's navigation: a column at the screen's start, a pencil line
/// at its end, a [header] over the places and a [footer] under them; the
/// current place drawn round in a box, twice.
///
/// ```dart
/// SketchSideNavigation(destinations: places, selectedIndex: at, onDestinationSelected: go, header: const Text('Shelf'))
/// ```
///
/// {@category Shell and navigation}
class SketchSideNavigation extends StatelessWidget {
  /// A column of places.
  const SketchSideNavigation({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.header,
    this.action,
    this.footer,
  }) : _items = null;

  const SketchSideNavigation._shell(
    List<Widget> this._items, {
    this.header,
    this.action,
    this.footer,
  }) : destinations = const [],
       selectedIndex = 0,
       onDestinationSelected = _ignore;

  /// The places.
  final List<SketchDestination> destinations;

  /// The current place.
  final int selectedIndex;

  /// Called with the place chosen.
  final ValueChanged<int> onDestinationSelected;

  /// What stands over the places: the app's name, one line. Its words stand
  /// in [SketchTextTheme.headline] unless they say otherwise, in a band as
  /// tall as a desk's [SketchAppBar] with their capitals on its middle, so
  /// the name's baseline is the page title's beside it and `Text('Shelf')`
  /// is enough.
  final Widget? header;

  /// A key under the header (a screen's main action).
  final Widget? action;

  /// What stands at the column's foot.
  final Widget? footer;

  final List<Widget>? _items;

  /// The column's width.
  static const double width = 256;

  /// A place's height.
  static const double itemHeight = 42;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final media = MediaQuery.of(context);
    final items =
        _items ??
        _ownItems(
          destinations,
          selectedIndex,
          onDestinationSelected,
          _rowPlace,
        );
    return SketchRule(
      color: theme.colors.pencil,
      side: AxisDirection.right,
      seed: 0x7369,
      child: ColoredBox(
        color: theme.colors.paper,
        child: SizedBox(
          width: width,
          // A column too short for its places (twice the text, a short
          // window) scrolls; a tall one keeps its footer at the foot. The
          // foot takes the room the places leave, read from the scroll view
          // with no intrinsic sizes, so a footer may lay out on a
          // LayoutBuilder (a list row does).
          child: LayoutBuilder(
            builder: (context, box) {
              final places = Padding(
                padding: EdgeInsets.fromLTRB(
                  SketchSpacing.medium,
                  media.padding.top +
                      (header == null ? SketchSpacing.large : 0),
                  SketchSpacing.medium,
                  0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (header != null)
                      Padding(
                        padding: const EdgeInsetsDirectional.only(
                          start: SketchSpacing.medium,
                          bottom: SketchSpacing.regular,
                        ),
                        // The app's name in the bar title's face, in a band
                        // as tall as a desk's app bar with its capitals on
                        // the band's middle, as the title's are: its
                        // baseline is the page title's beside it.
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            minHeight: _deskBarHeight,
                          ),
                          child: Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: DefaultTextStyle(
                              style: theme.textTheme.headline,
                              child: RawCapCenter(
                                capHeightFactor:
                                    theme.textTheme.handCapHeightFactor,
                                child: header!,
                              ),
                            ),
                          ),
                        ),
                      ),
                    if (action != null) ...[
                      action!,
                      const SizedBox(height: SketchSpacing.large),
                    ],
                    for (final (i, k) in items.indexed) ...[
                      if (i > 0)
                        const SizedBox(height: SketchSpacing.tight + 2),
                      k,
                    ],
                  ],
                ),
              );
              final foot = Padding(
                padding: EdgeInsets.fromLTRB(
                  SketchSpacing.medium,
                  0,
                  SketchSpacing.medium,
                  media.padding.bottom + SketchSpacing.regular,
                ),
                child: footer,
              );
              if (!box.hasBoundedHeight) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [places, foot],
                );
              }
              return CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(child: places),
                  SliverLayoutBuilder(
                    builder: (context, rest) => SliverToBoxAdapter(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: math.max(
                            0,
                            rest.viewportMainAxisExtent -
                                rest.precedingScrollExtent,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [foot],
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

/// An app's frame: its places in a bar at a phone's foot below 600 wide,
/// down a rail to 1024, in a side column wider ([modeForWidth] moves those
/// widths), and its pages beside them, on ui_core's `RawAdaptiveShell`. A
/// screen reader hears the places as tabs, the chosen one selected; the
/// arrows move along them and F6 moves between them and the page. A toast
/// stands above the phone's bar.
///
/// [SketchScaffold.branches] keeps a stack of pages for each place: a page
/// pushed on one keeps the rail or the side column beside it while the
/// phone's bar steps away, and back pops it. [SketchScaffold] stands round
/// the app's own [body] (an `IndexedStack`, a router's shell).
///
/// ```dart
/// SketchScaffold.branches(destinations: const [SketchDestination(icon: SketchIcons.house, label: 'Today'), SketchDestination(icon: SketchIcons.bookOpen, label: 'Books')], selectedIndex: place, onDestinationSelected: (i) => setState(() => place = i), header: const Text('Shelf'), branches: [(context) => const TodayPage(), (context) => const BooksPage()])
/// ```
///
/// {@category Shell and navigation}
class SketchScaffold extends StatelessWidget {
  /// The app's places round its own [body].
  const SketchScaffold({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required Widget this.body,
    this.header,
    this.action,
    this.wideAction,
    this.sideFooter,
    this.showNavigation = true,
    this.modeForWidth = SketchScaffold.modeFor,
  }) : branches = null,
       navigatorKeys = null,
       backBehavior = RawBranchBackBehavior.firstDestination,
       hideBarOnPush = false;

  /// The app's places, each with a stack of pages of its own, starting on
  /// its [branches] page.
  const SketchScaffold.branches({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required List<WidgetBuilder> this.branches,
    this.navigatorKeys,
    this.backBehavior = RawBranchBackBehavior.firstDestination,
    this.hideBarOnPush = true,
    this.header,
    this.action,
    this.wideAction,
    this.sideFooter,
    this.showNavigation = true,
    this.modeForWidth = SketchScaffold.modeFor,
  }) : body = null;

  /// Sketch's places for a shell [width] wide: the bar under 600, the rail
  /// to 1024, the side column past it.
  static RawNavigationMode modeFor(double width) => width < 600
      ? RawNavigationMode.bar
      : width < 1024
      ? RawNavigationMode.rail
      : RawNavigationMode.sidebar;

  /// The places.
  final List<SketchDestination> destinations;

  /// The current place.
  final int selectedIndex;

  /// Called with the place chosen.
  final ValueChanged<int> onDestinationSelected;

  /// The app's own pages ([SketchScaffold]); null for
  /// [SketchScaffold.branches].
  final Widget? body;

  /// Each place's first page ([SketchScaffold.branches]); null round a
  /// [body].
  final List<WidgetBuilder>? branches;

  /// The places' navigators, to push onto one from outside it.
  final List<GlobalKey<NavigatorState>>? navigatorKeys;

  /// Where back goes from a place's first page.
  final RawBranchBackBehavior backBehavior;

  /// Whether the phone's bar steps away while a page is pushed over a
  /// place's first page; the rail and the side column stay.
  final bool hideBarOnPush;

  /// The side column's header (from 1024): the app's name, one line, such as
  /// `const Text('Shelf')`. Its words stand in [SketchTextTheme.headline]
  /// unless they say otherwise, their baseline on the page's [SketchAppBar]
  /// title beside it ([SketchSideNavigation.header]).
  final Widget? header;

  /// A key over the rail's places (600 to 1024): the main action.
  final Widget? action;

  /// The same action as a key with words, under the side column's header.
  final Widget? wideAction;

  /// The side column's foot.
  final Widget? sideFooter;

  /// Whether a phone's bar stands.
  final bool showNavigation;

  /// How the places show for the shell's width: [modeFor] by default.
  final RawNavigationModeForWidth modeForWidth;

  Widget _destination(
    BuildContext context,
    RawNavigationDestination _,
    RawDestinationDetails details,
  ) {
    final d = destinations[details.index];
    final current = details.index == selectedIndex;
    return KeyedSubtree(
      key: d.key,
      child: switch (details.mode) {
        RawNavigationMode.bar => RawTapTargetPadding(
          child: _stackedPlace(
            context,
            d,
            details.states,
            current,
            SketchNavigationBar.itemHeight,
          ),
        ),
        RawNavigationMode.rail || RawNavigationMode.top => SizedBox(
          width: SketchNavigationRail.width - 12,
          child: _stackedPlace(
            context,
            d,
            details.states,
            current,
            SketchNavigationRail.itemHeight,
          ),
        ),
        RawNavigationMode.sidebar => _rowPlace(
          context,
          d,
          details.states,
          current,
        ),
      },
    );
  }

  Widget _navigation(BuildContext context, RawNavigationDetails details) =>
      switch (details.mode) {
        RawNavigationMode.bar => SketchNavigationBar._shell(
          details.destinations,
        ),
        RawNavigationMode.rail || RawNavigationMode.top =>
          SketchNavigationRail._shell(details.destinations, action: action),
        RawNavigationMode.sidebar => SketchSideNavigation._shell(
          details.destinations,
          header: header,
          action: wideAction ?? action,
          footer: sideFooter,
        ),
      };

  @override
  Widget build(BuildContext context) {
    final destinations = [
      for (final d in this.destinations)
        RawNavigationDestination(label: d.label, icon: d.icon),
    ];
    final branches = this.branches;
    if (branches != null) {
      return RawAdaptiveShell.branches(
        modeForWidth: modeForWidth,
        showNavigation: showNavigation,
        hideBarOnPush: hideBarOnPush,
        backBehavior: backBehavior,
        navigatorKeys: navigatorKeys,
        dampingRatio: SketchMotion.panel.dampingRatio,
        stiffness: SketchMotion.panel.stiffness,
        destinations: destinations,
        selectedIndex: selectedIndex,
        onDestinationSelected: onDestinationSelected,
        destinationBuilder: _destination,
        navigationBuilder: _navigation,
        branches: branches,
      );
    }
    return RawAdaptiveShell(
      modeForWidth: modeForWidth,
      showNavigation: showNavigation,
      dampingRatio: SketchMotion.panel.dampingRatio,
      stiffness: SketchMotion.panel.stiffness,
      destinations: destinations,
      selectedIndex: selectedIndex,
      onDestinationSelected: onDestinationSelected,
      destinationBuilder: _destination,
      navigationBuilder: _navigation,
      // The body keeps its children's nodes apart (a Navigator here would
      // hang its route's node off this one; on the web a list opening over
      // the route would blur the focused field).
      body: Semantics(container: true, explicitChildNodes: true, child: body),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('destinations', destinations.length))
      ..add(IntProperty('selectedIndex', selectedIndex))
      ..add(IntProperty('branches', branches?.length, defaultValue: null))
      ..add(
        FlagProperty(
          'showNavigation',
          value: showNavigation,
          ifFalse: 'navigation hidden',
        ),
      );
  }
}

/// A page on the notebook: its [topBar], its [body] inside the page margin
/// (16 on a phone, 24 on a tablet, 32 on a desktop) and at most [maxWidth]
/// wide on its start edge, scrolling, and a [footer] of keys under a pencil
/// line. A [SketchAppBar] in [topBar] keeps its title and its keys to the
/// same column.
///
/// On a phone (under 600 wide) the footer stands fixed at the window's foot,
/// in the thumb's reach, the page scrolling under its line. From 600 wide,
/// beside a rail or a side column, its keys stand at the column's end, as
/// Material's persistent footer buttons stand at the end, and follow the
/// body, as a form's Save follows its fields: right under the body's end
/// while the body is shorter than the window, at the window's foot once it
/// is taller. With [scroll] false the body takes the height left, so the
/// footer stands at the foot at every width. A toast stands above a footer
/// at the window's foot, as a Scaffold keeps a snackbar above its footer
/// buttons.
///
/// ```dart
/// SketchScreen(topBar: const SketchAppBar(title: 'Settings'), body: settings)
/// ```
///
/// {@category Shell and navigation}
class SketchScreen extends StatelessWidget {
  /// A page.
  const SketchScreen({
    super.key,
    required this.body,
    this.topBar,
    this.footer,
    this.scroll = true,
    this.fullBleed = false,
    this.maxWidth = pageWidth,
    this.scrollController,
  });

  /// The page's content.
  final Widget body;

  /// Its top bar.
  final Widget? topBar;

  /// Keys at its foot (a form's Save): fixed at the window's foot on a
  /// phone; from 600 wide at the column's end, right under the body (at the
  /// window's foot once the body is taller than the window).
  ///
  /// Two keys or more go in a [Wrap] that ends them, [SketchSpacing.medium]
  /// apart, and wraps them onto a second line on a narrow window, the main
  /// action last:
  ///
  /// ```dart
  /// SketchScreen(
  ///   body: settings,
  ///   footer: Wrap(
  ///     alignment: WrapAlignment.end,
  ///     spacing: SketchSpacing.medium,
  ///     runSpacing: SketchSpacing.small,
  ///     children: [
  ///       SketchButton(isDestructiveAction: true, onPressed: remove, child: const Text('Delete')),
  ///       SketchButton.primary(onPressed: edit, child: const Text('Edit')),
  ///     ],
  ///   ),
  /// )
  /// ```
  final Widget? footer;

  /// Whether the body scrolls.
  final bool scroll;

  /// Whether the body runs edge to edge, with no margin.
  final bool fullBleed;

  /// The widest the body stands.
  final double maxWidth;

  /// The body's scroll controller.
  final ScrollController? scrollController;

  /// The widest a page's content stands by default.
  static const double pageWidth = 1040;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final media = MediaQuery.of(context);
    final margin = SketchSpacing.pageMargin(media.size.width);
    final topBar = this.topBar;
    final bar = topBar == null || fullBleed
        ? topBar
        : SketchPageColumn(maxWidth: maxWidth, child: topBar);
    final foot = footer;
    // From 600 wide a scrolling page's footer follows its body: right under
    // it while the body is shorter than the window, at the window's foot
    // once it is taller.
    final follows = foot != null && scroll && media.size.width >= 600;
    final top = bar == null ? media.padding.top : 0.0;
    final bottom = foot == null ? media.padding.bottom : 0.0;
    final Widget page = fullBleed
        ? body
        : Padding(
            padding: EdgeInsets.fromLTRB(
              margin,
              SketchSpacing.large + top,
              margin,
              (scroll ? SketchSpacing.huge : SketchSpacing.large) + bottom,
            ),
            child: body,
          );
    final Widget column = fullBleed
        ? page
        : Align(
            alignment: AlignmentDirectional.topStart,
            heightFactor: scroll ? 1 : null,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxWidth + 2 * margin),
              child: page,
            ),
          );
    final Widget content = scroll
        ? SingleChildScrollView(
            controller: scrollController,
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: column,
          )
        : column;
    return ColoredBox(
      color: theme.colors.paper,
      child: Padding(
        padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ?bar,
            if (follows) Flexible(child: content) else Expanded(child: content),
            // The foot, a pencil line along its top. A toast stands above
            // it, as a Scaffold keeps a snackbar above its footer buttons.
            if (foot != null)
              RawToasterKeepClear(
                child: SketchRule(
                  color: theme.colors.pencil,
                  side: AxisDirection.up,
                  seed: 0x666f,
                  child: ColoredBox(
                    color: theme.colors.paper,
                    child: Align(
                      alignment: AlignmentDirectional.topStart,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: fullBleed
                              ? double.infinity
                              : maxWidth + 2 * margin,
                        ),
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(
                            margin,
                            SketchSpacing.regular,
                            margin,
                            SketchSpacing.regular + media.padding.bottom,
                          ),
                          child: Align(
                            alignment: AlignmentDirectional.centerEnd,
                            child: foot,
                          ),
                        ),
                      ),
                    ),
                  ),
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
      ..add(FlagProperty('scroll', value: scroll, ifTrue: 'scroll'))
      ..add(FlagProperty('fullBleed', value: fullBleed, ifTrue: 'fullBleed'));
  }
}
