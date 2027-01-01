import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/light.dart';
import '../material/surface.dart';
import '../theme/effects.dart';
import '../theme/theme.dart';
import 'actions.dart' show HologramButtonGroup, HologramSplitButton;
import 'button.dart';
import 'overlays.dart' show HologramTooltip;
import 'common.dart';

// Whether [key] is drawn out to its own edge, as a key with words is: at the
// bar's end it stands on the page's margin. A sign alone, and words without a
// ground, keep clear room round themselves, which stands in the margin.
bool _reachesItsEdge(Widget key) => switch (key) {
  HologramButton(:final isDrawnRound) => isDrawnRound,
  HologramButtonGroup() || HologramSplitButton() => true,
  HologramTooltip(:final child) => _reachesItsEdge(child),
  _ => false,
};

/// The bar at the top of a page, with a title, buttons and a line below.
///
/// A page that was opened from another one gets a back button, unless [leading]
/// is given or [automaticallyImplyLeading] is false.
///
/// ```dart
/// HologramAppBar(title: const Text('Tasks'), actions: [searchKey])
/// ```
///
/// {@category Navigation}
class HologramAppBar extends StatelessWidget {
  /// A bar with a [title].
  const HologramAppBar({
    super.key,
    this.title,
    this.leading,
    this.actions = const [],
    this.automaticallyImplyLeading = true,
    this.style,
  });

  /// The title of the page, on one line.
  final Widget? title;

  /// What is at the start instead of the back button.
  final Widget? leading;

  /// The buttons at the end.
  final List<Widget> actions;

  /// Whether there is a back button when the page can be closed and [leading]
  /// is null.
  final bool automaticallyImplyLeading;

  /// Its style, over [HologramThemeData.appBarStyle].
  ///
  /// Uses `backgroundColor` for the bar, `sideColor` for the line, and
  /// `foregroundColor` and `textStyle` for the title.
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
        effects: look.effects,
        child: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(
            back == null ? 16 : 6,
            6 + MediaQuery.paddingOf(context).top,
            actions.isNotEmpty && _reachesItsEdge(actions.last) ? 16 : 8,
            6,
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: theme.density.height(theme.controlHeight + 4),
            ),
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

/// A section of the app in the navigation, with an icon and a name.
///
/// {@category Navigation}
@immutable
class HologramDestination {
  /// A section with an [icon] and a [label].
  const HologramDestination({
    required this.icon,
    required this.label,
    this.semanticLabel,
    this.key,
  });

  /// The icon.
  final Widget icon;

  /// The name.
  final String label;

  /// What a screen reader says instead of the name, as "Today, 3 questions" for
  /// one with a badge.
  final String? semanticLabel;

  /// The key of its widget, to find it in a test.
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

// How wide the widest of [names] is on one line in [style], at the reader's text
// size.
double _widestOf(
  BuildContext context,
  Iterable<String> names,
  TextStyle style,
) {
  final painter = TextPainter(
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
    maxLines: 1,
  );
  var widest = 0.0;
  for (final name in names) {
    painter
      ..text = TextSpan(text: name, style: style)
      ..layout();
    widest = math.max(widest, painter.width);
  }
  painter.dispose();
  return widest;
}

// A place in a bar or a rail: its glyph over its name, the current one a
// lit segment. A mouse lights nothing round it.
class _StackedPlace extends StatelessWidget {
  const _StackedPlace({
    required this.place,
    required this.among,
    required this.states,
    required this.current,
    required this.layers,
  });

  final HologramDestination place;

  // All the places beside it, for one size of name.
  final List<HologramDestination> among;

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
    final name = theme.textTheme.labelSmall
        .copyWith(color: ink)
        .merge(look.textStyle);
    return HologramSurface(
      kind: HologramSurfaceKind.segment,
      states: lit.difference(const {WidgetState.hovered}),
      color: look.sideColor,
      effects: look.effects,
      radius: hologramCorner(theme, 12),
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
              // Where a name is longer than its place they are all set smaller,
              // as much as the longest of them needs.
              FittedBox(
                fit: BoxFit.scaleDown,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minWidth: _widestOf(context, [
                      for (final d in among) d.label,
                    ], name),
                  ),
                  child: Text(
                    place.label,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    style: name,
                  ),
                ),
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
      effects: look.effects,
      radius: theme.controlRadius,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: theme.density.height(theme.controlHeight),
        ),
        child: Padding(
          padding: theme.density.padding(
            const EdgeInsets.fromLTRB(12, 8, 12, 8),
          ),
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
      child: RawNavigationItem(
        index: i,
        child: RawButton(
          mouseCursor: hologramCursor(layers),
          onPressed: () => onSelected(i),
          selected: i == selectedIndex,
          semanticSelected: i == selectedIndex,
          semanticLabel: d.semanticLabel ?? d.label,
          excludeSemantics: true,
          builder: (context, states, _) => face(d, states, i == selectedIndex),
        ),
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

/// The greatest width of an item in the bar, with a normal text size.
const double _placeWidth = 168;

/// The navigation at the bottom of a phone's screen.
///
/// {@category Navigation}
class HologramNavigationBar extends StatelessWidget {
  /// A bar with [destinations].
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

  /// The sections.
  final List<HologramDestination> destinations;

  /// The index of the current section.
  final int selectedIndex;

  /// Called with the index of the chosen section.
  final ValueChanged<int> onDestinationSelected;

  /// Its style, over [HologramThemeData.navigationStyle].
  ///
  /// Uses `backgroundColor` for the bar, `sideColor` for the line and the
  /// current item, and `foregroundColor` and `textStyle` for the names and
  /// icons.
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
              among: destinations,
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
        effects: look.effects,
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
    return RawNavigationGroup(
      mode: RawNavigationMode.bar,
      selectedIndex: selectedIndex,
      count: destinations.length,
      child: bar,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('destinations', destinations.length))
      ..add(IntProperty('selectedIndex', selectedIndex));
  }
}

/// The navigation at the start of a wider window: icons with names below them,
/// or with [extended] a sidebar of rows, with a [header] and a [footer].
///
/// The sidebar is 248 wide, and up to 372 with a larger text size of the user,
/// but always leaves 56 of the window.
///
/// {@category Navigation}
class HologramNavigationRail extends StatelessWidget {
  /// A rail with [destinations].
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

  /// The sections.
  final List<HologramDestination> destinations;

  /// The index of the current section.
  final int selectedIndex;

  /// Called with the index of the chosen section.
  final ValueChanged<int> onDestinationSelected;

  /// Whether it is a sidebar.
  final bool extended;

  /// What is at the top of the sidebar, such as the name of the app.
  final Widget? header;

  /// A button above the sections, for the main action.
  final Widget? action;

  /// What is at the bottom.
  final Widget? footer;

  /// Its style, over [HologramThemeData.navigationStyle], as in
  /// [HologramNavigationBar.style].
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
                  among: destinations,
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
        effects: look.effects,
        child: RawNavigationSafeArea(
          child: SizedBox(
            // The rail widens with the reader's text; the sidebar never past
            // the screen less a strip of the page to press on.
            width: extended
                ? math.min(
                    248 * math.min(scale, 1.5),
                    math.max(0, MediaQuery.widthOf(context) - 56),
                  )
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
                          minHeight: theme.density.height(
                            theme.controlHeight + 4,
                          ),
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
                      primary: false,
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
      ),
    );
    if (_items != null) return rail;
    return RawNavigationGroup(
      mode: extended ? RawNavigationMode.sidebar : RawNavigationMode.rail,
      selectedIndex: selectedIndex,
      count: destinations.length,
      child: rail,
    );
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

/// The navigation of an app round its pages.
///
/// It is a bar at the bottom in a window up to 600 wide, a rail up to 1024, and
/// a sidebar above that. When the keyboard of a phone opens, the page gets
/// shorter, and the bar stays behind the keyboard.
///
/// ```dart
/// HologramScaffold(
///   destinations: const [
///     HologramDestination(icon: Icon(LucideIcons.house), label: 'Today'),
///     HologramDestination(icon: Icon(LucideIcons.folder), label: 'Projects'),
///   ],
///   selectedIndex: place,
///   onDestinationSelected: (i) => setState(() => place = i),
///   body: pages[place],
/// )
/// ```
///
/// {@category Navigation}
class HologramScaffold extends StatelessWidget {
  /// The navigation round [body].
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

  /// The navigation with pages of its own for each section, which start with
  /// one of [branches].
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

  /// The kind of navigation for a [width]: a bar below 600, a rail below 1024,
  /// and a sidebar from there.
  static RawNavigationMode modeFor(double width) => width < 600
      ? RawNavigationMode.bar
      : width < 1024
      ? RawNavigationMode.rail
      : RawNavigationMode.sidebar;

  /// The sections.
  final List<HologramDestination> destinations;

  /// The index of the current section.
  final int selectedIndex;

  /// Called with the index of the chosen section.
  final ValueChanged<int> onDestinationSelected;

  /// The page; null for [HologramScaffold.branches].
  final Widget? body;

  /// The first page of each section; null with a [body].
  final List<WidgetBuilder>? branches;

  /// The keys of the sections' navigators, to open a page in one from outside.
  final List<GlobalKey<NavigatorState>>? navigatorKeys;

  /// Where back goes from the first page of a section.
  final RawBranchBackBehavior backBehavior;

  /// Whether the bar on a phone is hidden while a page is open over the first
  /// one of a section. The rail and the sidebar stay.
  final bool hideBarOnPush;

  /// What is at the top of the sidebar, such as the name of the app.
  final Widget? header;

  /// A button for the main action: above the sections in the rail, and on a
  /// phone at the bottom end of the page, as a [HologramFloatingButton].
  final Widget? action;

  /// The same action as a button with a label, for the sidebar; null uses
  /// [action].
  final Widget? wideAction;

  /// What is at the bottom of the sidebar.
  final Widget? footer;

  /// Whether the navigation is shown.
  final bool showNavigation;

  /// Chooses the kind of navigation for a width.
  final RawNavigationModeForWidth modeForWidth;

  /// Its style, over [HologramThemeData.scaffoldStyle] and then
  /// [HologramThemeData.navigationStyle].
  ///
  /// Uses `backgroundColor` for the page and the navigation, and the rest as
  /// [HologramNavigationBar.style].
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
            among: destinations,
            states: details.states,
            current: current,
            layers: layers,
          ),
        ),
        RawNavigationMode.rail || RawNavigationMode.top => _StackedPlace(
          place: d,
          among: destinations,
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
        RawNavigationDestination(
          label: d.semanticLabel ?? d.label,
          icon: d.icon,
        ),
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
            resizeToAvoidBottomInset: true,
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
            resizeToAvoidBottomInset: true,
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
