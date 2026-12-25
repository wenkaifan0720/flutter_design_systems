import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/light.dart';
import '../material/surface.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';

/// A page's bar: its name on the room, with a line of light along its foot,
/// a back key when the page was pushed, and the page's keys at the end.
///
/// The back key comes when [leading] is null, [automaticallyImplyLeading] is
/// true and the route can pop.
///
/// ```dart
/// HologramAppBar(title: const Text('Tasks'), actions: [searchKey])
/// ```
///
/// {@category Navigation}
class HologramAppBar extends StatelessWidget {
  /// A bar titled [title].
  const HologramAppBar({
    super.key,
    this.title,
    this.leading,
    this.actions = const [],
    this.automaticallyImplyLeading = true,
    this.style,
  });

  /// The page's name, one line, in [HologramTextTheme.title].
  final Widget? title;

  /// What stands at the start, in place of the back key.
  final Widget? leading;

  /// The page's keys, at the end.
  final List<Widget> actions;

  /// Whether a pushed page gets a back key when [leading] is null.
  final bool automaticallyImplyLeading;

  /// Its style over [HologramThemeData.appBarStyle]: `backgroundColor` (the
  /// bar's ground), `sideColor` (its line), `foregroundColor` and
  /// `textStyle` (the title).
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final c = theme.colors;
    final look = RawStyleOf([style, theme.appBarStyle], const {});
    final back =
        leading ??
        (automaticallyImplyLeading && (ModalRoute.canPopOf(context) ?? false)
            ? HologramIconButton(
                icon: HologramTheme.glyph(context, RawGlyph.back),
                semanticLabel: RawWidgetsLocalizations.of(context)
                    .backButtonTooltip,
                onPressed: () => Navigator.maybePop(context),
              )
            : null);
    final name = title;
    return ColoredBox(
      color: look.backgroundColor ?? c.room,
      child: HologramSurface(
        kind: HologramSurfaceKind.header,
        color: look.sideColor,
        child: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(
            back == null ? 16 : 6,
            6 + MediaQuery.paddingOf(context).top,
            8,
            6,
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: theme.controlHeight + 4),
            child: Row(
              children: [
                if (back != null) ...[back, const SizedBox(width: 6)],
                Expanded(
                  child: name == null
                      ? const SizedBox.shrink()
                      : Semantics(
                          header: true,
                          child: DefaultTextStyle(
                            style: theme.textTheme.title
                                .copyWith(color: look.foregroundColor ?? c.ink)
                                .merge(look.textStyle),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            child: name,
                          ),
                        ),
                ),
                for (final action in actions) ...[
                  const SizedBox(width: 2),
                  action,
                ],
              ],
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
      ..add(IntProperty('actions', actions.length))
      ..add(
        FlagProperty(
          'automaticallyImplyLeading',
          value: automaticallyImplyLeading,
          ifFalse: 'no implied back key',
        ),
      );
  }
}

/// One of an app's places: a glyph and a name.
///
/// {@category Navigation}
@immutable
class HologramDestination {
  /// A place called [label], shown by [icon].
  const HologramDestination({
    required this.icon,
    required this.label,
    this.key,
  });

  /// Its glyph.
  final Widget icon;

  /// Its name, also what a screen reader says.
  final String label;

  /// A key for the place's own widget, to find it in a test or a tour.
  final Key? key;
}

// The words and the glyph of a place in its states.
Color _placeInk(
  HologramThemeData theme,
  RawStyleOf look,
  bool current,
  bool off,
) {
  final c = theme.colors;
  if (off) return c.inkFaint;
  return look.foregroundColor ?? (current ? c.ink : c.inkMuted);
}

// A place in a bar or a rail: its glyph over its name, the current one a
// lit segment.
class _StackedPlace extends StatelessWidget {
  const _StackedPlace({
    required this.place,
    required this.states,
    required this.current,
    required this.layers,
  });

  final HologramDestination place;
  final Set<WidgetState> states;
  final bool current;
  final List<RawStyle?> layers;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final lit = {...states, if (current) WidgetState.selected};
    final look = RawStyleOf(layers, lit);
    final ink = _placeInk(
      theme,
      look,
      current,
      states.contains(WidgetState.disabled),
    );
    return HologramSurface(
      kind: HologramSurfaceKind.segment,
      states: lit,
      color: look.sideColor,
      radius: 12,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 54),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconTheme.merge(
                data: IconThemeData(
                  color: ink,
                  size: hologramGlyphSize(context, 20),
                ),
                child: place.icon,
              ),
              const SizedBox(height: 3),
              Text(
                place.label,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelSmall
                    .copyWith(color: ink)
                    .merge(look.textStyle),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// A place in a sidebar: its glyph beside its name, the current one a lit
// row.
class _RowPlace extends StatelessWidget {
  const _RowPlace({
    required this.place,
    required this.states,
    required this.current,
    required this.layers,
  });

  final HologramDestination place;
  final Set<WidgetState> states;
  final bool current;
  final List<RawStyle?> layers;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final lit = {...states, if (current) WidgetState.selected};
    final look = RawStyleOf(layers, lit);
    final ink = _placeInk(
      theme,
      look,
      current,
      states.contains(WidgetState.disabled),
    );
    return HologramSurface(
      kind: HologramSurfaceKind.segment,
      states: lit,
      color: look.sideColor,
      radius: 10,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: theme.controlHeight),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(12, 8, 12, 8),
          child: Row(
            children: [
              IconTheme.merge(
                data: IconThemeData(
                  color: ink,
                  size: hologramGlyphSize(context, 18),
                ),
                child: place.icon,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  place.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.label
                      .copyWith(color: ink)
                      .merge(look.textStyle),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// The places as keys of their own, for a bar or a rail outside a scaffold.
List<Widget> _ownPlaces(
  List<HologramDestination> places,
  int selectedIndex,
  ValueChanged<int> onSelected,
  List<RawStyle?> layers,
  Widget Function(HologramDestination, Set<WidgetState>, bool) face,
) => [
  for (final (i, d) in places.indexed)
    KeyedSubtree(
      key: d.key,
      child: RawButton(
        mouseCursor: hologramCursor(layers),
        onPressed: () => onSelected(i),
        selected: i == selectedIndex,
        semanticSelected: i == selectedIndex,
        semanticLabel: d.label,
        excludeSemantics: true,
        builder: (context, states, _) => face(d, states, i == selectedIndex),
      ),
    ),
];

void _ignore(int _) {}

// The reader's text scale, or the largest one down to the theme's own at
// which each of [labels] fits [width] on one line.
TextScaler _fitAll(
  BuildContext context,
  List<String> labels,
  TextStyle style,
  double width,
) {
  final reader = MediaQuery.textScalerOf(context);
  final full = reader.scale(1);
  if (full <= 1 || labels.isEmpty || !width.isFinite) return reader;
  final direction = Directionality.of(context);
  double widest(double scale) {
    var most = 0.0;
    for (final label in labels) {
      final painter = TextPainter(
        text: TextSpan(text: label, style: style),
        textDirection: direction,
        textScaler: TextScaler.linear(scale),
        maxLines: 1,
      )..layout();
      most = math.max(most, painter.width);
      painter.dispose();
    }
    return most;
  }

  if (widest(full) <= width) return reader;
  var lo = 1.0;
  var hi = full;
  for (var i = 0; i < 8; i++) {
    final mid = (lo + hi) / 2;
    if (widest(mid) <= width) {
      lo = mid;
    } else {
      hi = mid;
    }
  }
  return TextScaler.linear(lo);
}

/// The widest a bar's place stands, at 100 % text.
const double _placeWidth = 168;

/// A phone's places: a bar of light along the foot of the window, the
/// current place a lit segment.
///
/// {@category Navigation}
class HologramNavigationBar extends StatelessWidget {
  /// A bar of [destinations].
  const HologramNavigationBar({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.style,
  }) : _items = null,
       _labels = null;

  const HologramNavigationBar._shell(
    List<Widget> this._items,
    List<String> this._labels, {
    this.style,
  }) : destinations = const [],
       selectedIndex = 0,
       onDestinationSelected = _ignore;

  final List<Widget>? _items;
  final List<String>? _labels;

  /// The places.
  final List<HologramDestination> destinations;

  /// The current place.
  final int selectedIndex;

  /// Called with the place chosen.
  final ValueChanged<int> onDestinationSelected;

  /// Its style over [HologramThemeData.navigationStyle]: `sideColor` (the
  /// light), `foregroundColor` and `textStyle` (each place's words and
  /// glyph, per state).
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final layers = [style, theme.navigationStyle];
    final look = RawStyleOf(layers, const {});
    final items =
        _items ??
        _ownPlaces(
          destinations,
          selectedIndex,
          onDestinationSelected,
          layers,
          (d, states, current) => RawTapTargetPadding(
            child: _StackedPlace(
              place: d,
              states: states,
              current: current,
              layers: layers,
            ),
          ),
        );
    final Widget bar = ColoredBox(
      color: look.backgroundColor ?? theme.colors.room,
      child: HologramSurface(
        kind: HologramSurfaceKind.bar,
        color: look.sideColor,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            8,
            6,
            8,
            6 + MediaQuery.paddingOf(context).bottom,
          ),
          child: LayoutBuilder(
            builder: (context, box) {
              // On a wide window the places stand together in the middle,
              // none wider than a place on a large phone.
              final count = math.max(items.length, 1);
              final width = math.min(
                box.maxWidth,
                count * _placeWidth * MediaQuery.textScalerOf(context).scale(1),
              );
              return MediaQuery(
                // The names step down together, as one size, before one is
                // cut: never below the theme's own.
                data: MediaQuery.of(context).copyWith(
                  textScaler: _fitAll(
                    context,
                    _labels ?? [for (final d in destinations) d.label],
                    theme.textTheme.labelSmall.merge(look.textStyle),
                    width / count - 8,
                  ),
                ),
                child: Center(
                  heightFactor: 1,
                  child: SizedBox(
                    width: width,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (final item in items) Expanded(child: item),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
    if (_items != null) return bar;
    return Semantics(container: true, explicitChildNodes: true, child: bar);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('destinations', destinations.length))
      ..add(IntProperty('selectedIndex', selectedIndex));
  }
}

/// A wider window's places: a rail of light down its start, the places
/// stacked; or, [extended], a sidebar of rows under a [header], with a
/// [footer].
///
/// {@category Navigation}
class HologramNavigationRail extends StatelessWidget {
  /// A rail of [destinations].
  const HologramNavigationRail({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.extended = false,
    this.header,
    this.action,
    this.footer,
    this.style,
  }) : _items = null;

  const HologramNavigationRail._shell(
    List<Widget> this._items, {
    this.extended = false,
    this.header,
    this.action,
    this.footer,
    this.style,
  }) : destinations = const [],
       selectedIndex = 0,
       onDestinationSelected = _ignore;

  final List<Widget>? _items;

  /// The places.
  final List<HologramDestination> destinations;

  /// The current place.
  final int selectedIndex;

  /// Called with the place chosen.
  final ValueChanged<int> onDestinationSelected;

  /// Whether the places are rows of glyph and name, in a sidebar.
  final bool extended;

  /// The sidebar's header: the app's name, one line.
  final Widget? header;

  /// A key over the places: the main action.
  final Widget? action;

  /// The sidebar's foot.
  final Widget? footer;

  /// Its style over [HologramThemeData.navigationStyle], as
  /// [HologramNavigationBar.style] reads it.
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final c = theme.colors;
    final layers = [style, theme.navigationStyle];
    final look = RawStyleOf(layers, const {});
    final scale = MediaQuery.textScalerOf(context).scale(1);
    final items =
        _items ??
        _ownPlaces(
          destinations,
          selectedIndex,
          onDestinationSelected,
          layers,
          (d, states, current) => extended
              ? _RowPlace(
                  place: d,
                  states: states,
                  current: current,
                  layers: layers,
                )
              : _StackedPlace(
                  place: d,
                  states: states,
                  current: current,
                  layers: layers,
                ),
        );
    final media = MediaQuery.paddingOf(context);
    final Widget rail = ColoredBox(
      color: look.backgroundColor ?? c.room,
      child: HologramSurface(
        kind: HologramSurfaceKind.rail,
        color: look.sideColor,
        child: SizedBox(
          // The rail widens with the reader's text.
          width: extended
              ? 248 * math.min(scale, 1.5)
              : 88 * math.min(scale, 1.6),
          child: Padding(
            padding: EdgeInsetsDirectional.fromSTEB(
              extended ? 12 : 8,
              // A name at the head starts where an app bar's band does.
              (extended && header != null ? 6 : 14) + media.top,
              extended ? 14 : 10,
              14 + media.bottom,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (extended && header != null) ...[
                  Padding(
                    padding: const EdgeInsetsDirectional.only(start: 12),
                    // The app's name in a band as tall as an app bar's, on
                    // its middle as the bar's title is: it reads on one line
                    // with the page's title beside it. A name in larger text
                    // makes it taller.
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: theme.controlHeight + 4,
                      ),
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: DefaultTextStyle(
                          style: theme.textTheme.title.copyWith(color: c.ink),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          child: header!,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                if (action != null) ...[
                  Align(
                    alignment: extended
                        ? AlignmentDirectional.centerStart
                        : Alignment.center,
                    child: action,
                  ),
                  const SizedBox(height: 14),
                ],
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final (i, item) in items.indexed) ...[
                          if (i > 0) const SizedBox(height: 4),
                          item,
                        ],
                      ],
                    ),
                  ),
                ),
                if (footer != null) ...[const SizedBox(height: 10), footer!],
              ],
            ),
          ),
        ),
      ),
    );
    if (_items != null) return rail;
    return Semantics(container: true, explicitChildNodes: true, child: rail);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('destinations', destinations.length))
      ..add(IntProperty('selectedIndex', selectedIndex))
      ..add(FlagProperty('extended', value: extended, ifTrue: 'extended'));
  }
}

/// An app's places round its pages, as its window's width asks: a bar along
/// the foot under 600, a rail to 1024, a sidebar past it. Built on ui_core's
/// `RawAdaptiveShell`, which keeps the places' keyboard order and semantics.
///
/// ```dart
/// HologramScaffold(
///   destinations: const [HologramDestination(icon: Icon(LucideIcons.house), label: 'Today'), ...],
///   selectedIndex: place,
///   onDestinationSelected: (i) => setState(() => place = i),
///   body: pages[place],
/// )
/// ```
///
/// {@category Navigation}
class HologramScaffold extends StatelessWidget {
  /// The app's places round its own [body].
  const HologramScaffold({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required Widget this.body,
    this.header,
    this.action,
    this.wideAction,
    this.footer,
    this.showNavigation = true,
    this.modeForWidth = HologramScaffold.modeFor,
    this.style,
  }) : branches = null,
       navigatorKeys = null,
       backBehavior = RawBranchBackBehavior.firstDestination,
       hideBarOnPush = false;

  /// The app's places, each with a stack of pages of its own, starting on
  /// its [branches] page.
  const HologramScaffold.branches({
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
    this.footer,
    this.showNavigation = true,
    this.modeForWidth = HologramScaffold.modeFor,
    this.style,
  }) : body = null;

  /// The places for a shell [width] wide: the bar under 600, the rail to
  /// 1024, the sidebar past it.
  static RawNavigationMode modeFor(double width) => width < 600
      ? RawNavigationMode.bar
      : width < 1024
      ? RawNavigationMode.rail
      : RawNavigationMode.sidebar;

  /// The places.
  final List<HologramDestination> destinations;

  /// The current place.
  final int selectedIndex;

  /// Called with the place chosen.
  final ValueChanged<int> onDestinationSelected;

  /// The app's own pages; null for [HologramScaffold.branches].
  final Widget? body;

  /// Each place's first page; null round a [body].
  final List<WidgetBuilder>? branches;

  /// The places' navigators, to push onto one from outside it.
  final List<GlobalKey<NavigatorState>>? navigatorKeys;

  /// Where back goes from a place's first page.
  final RawBranchBackBehavior backBehavior;

  /// Whether the phone's bar steps away while a page is pushed over a
  /// place's first page; the rail and the sidebar stay.
  final bool hideBarOnPush;

  /// The sidebar's header (from 1024): the app's name, one line.
  final Widget? header;

  /// The main action: a key over the rail's places, and on a phone (the
  /// bar) a [HologramFloatingButton] at the page's bottom end.
  final Widget? action;

  /// The same action as a key with words, in the sidebar.
  final Widget? wideAction;

  /// The sidebar's foot.
  final Widget? footer;

  /// Whether the places show.
  final bool showNavigation;

  /// How the places show for the shell's width: [modeFor] by default.
  final RawNavigationModeForWidth modeForWidth;

  /// Its style over [HologramThemeData.scaffoldStyle], then
  /// [HologramThemeData.navigationStyle], as [HologramNavigationBar.style]
  /// reads it; `backgroundColor` is the room behind the body.
  final RawStyle? style;

  Widget _destination(
    BuildContext context,
    RawNavigationDestination _,
    RawDestinationDetails details,
  ) {
    final d = destinations[details.index];
    final current = details.index == selectedIndex;
    final theme = HologramTheme.of(context);
    final layers = [style, theme.scaffoldStyle, theme.navigationStyle];
    return KeyedSubtree(
      key: d.key,
      child: switch (details.mode) {
        RawNavigationMode.bar => RawTapTargetPadding(
          child: _StackedPlace(
            place: d,
            states: details.states,
            current: current,
            layers: layers,
          ),
        ),
        RawNavigationMode.rail || RawNavigationMode.top => _StackedPlace(
          place: d,
          states: details.states,
          current: current,
          layers: layers,
        ),
        RawNavigationMode.sidebar => _RowPlace(
          place: d,
          states: details.states,
          current: current,
          layers: layers,
        ),
      },
    );
  }

  Widget _navigation(BuildContext context, RawNavigationDetails details) {
    final theme = HologramTheme.of(context);
    final own = style?.merge(theme.scaffoldStyle) ?? theme.scaffoldStyle;
    return switch (details.mode) {
      RawNavigationMode.bar => HologramNavigationBar._shell(
        details.destinations,
        [for (final d in destinations) d.label],
        style: own,
      ),
      RawNavigationMode.rail ||
      RawNavigationMode.top => HologramNavigationRail._shell(
        details.destinations,
        action: action,
        style: own,
      ),
      RawNavigationMode.sidebar => HologramNavigationRail._shell(
        details.destinations,
        extended: true,
        header: header,
        action: wideAction ?? action,
        footer: footer,
        style: own,
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final look = RawStyleOf([style, theme.scaffoldStyle], const {});
    final places = [
      for (final d in destinations)
        RawNavigationDestination(label: d.label, icon: d.icon),
    ];
    final cursor = hologramCursor([
      style,
      theme.scaffoldStyle,
      theme.navigationStyle,
    ]);
    final main = action;
    // On a phone the main action floats over the page, at its bottom end.
    Widget floated(Widget page) => main == null
        ? page
        : Builder(
            builder: (context) {
              final phone =
                  modeForWidth(MediaQuery.sizeOf(context).width) ==
                  RawNavigationMode.bar;
              if (!phone) return page;
              return Stack(
                children: [
                  Positioned.fill(child: page),
                  PositionedDirectional(end: 16, bottom: 16, child: main),
                ],
              );
            },
          );
    final pages = branches;
    final Widget shell = pages != null
        ? RawAdaptiveShell.branches(
            navigationMotion: theme.motion.travel,
            modeForWidth: modeForWidth,
            showNavigation: showNavigation,
            hideBarOnPush: hideBarOnPush,
            backBehavior: backBehavior,
            navigatorKeys: navigatorKeys,
            destinations: places,
            selectedIndex: selectedIndex,
            onDestinationSelected: onDestinationSelected,
            destinationBuilder: _destination,
            navigationBuilder: _navigation,
            mouseCursor: cursor,
            branches: [
              for (final page in pages) (context) => floated(page(context)),
            ],
          )
        : RawAdaptiveShell(
            navigationMotion: theme.motion.travel,
            modeForWidth: modeForWidth,
            showNavigation: showNavigation,
            destinations: places,
            selectedIndex: selectedIndex,
            onDestinationSelected: onDestinationSelected,
            destinationBuilder: _destination,
            navigationBuilder: _navigation,
            mouseCursor: cursor,
            // The body keeps its children's nodes apart.
            body: Semantics(
              container: true,
              explicitChildNodes: true,
              child: floated(body!),
            ),
          );
    return ColoredBox(
      color: look.backgroundColor ?? theme.colors.room,
      child: shell,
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
