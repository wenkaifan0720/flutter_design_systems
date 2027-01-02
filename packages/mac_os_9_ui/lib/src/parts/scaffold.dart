import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'app_bar.dart';
import 'navigation_bar.dart';
import 'navigation_places.dart';
import 'window_scope.dart';

/// A page with a title bar above it and the main places of the app below it.
///
/// The page keeps above the on-screen keyboard, and the places go while it is
/// open.
///
/// ```dart
/// MacOs9Scaffold(
///   appBar: const MacOs9AppBar(title: Text('Tasks')),
///   body: TaskList(onOpen: open),
/// )
/// ```
///
/// {@category Navigation}
class MacOs9Scaffold extends StatelessWidget {
  /// A page of [body].
  const MacOs9Scaffold({
    super.key,
    this.appBar,
    required this.body,
    this.navigationBar,
    this.style,
  }) : destinations = const [],
       selectedIndex = 0,
       onDestinationSelected = null,
       branches = null,
       navigatorKeys = null,
       backBehavior = RawBranchBackBehavior.firstDestination,
       hideBarOnPush = true,
       showNavigation = true,
       header = null,
       footer = null,
       modeForWidth = modeFor;

  /// An app with a place for each of [destinations], which keeps its own pages.
  ///
  /// The places are tabs at the bottom of a phone, buttons at the side of a tablet
  /// and a list at the side of a wide window. Selecting the current one again
  /// goes back to its first page.
  ///
  /// ```dart
  /// MacOs9Scaffold.branches(
  ///   destinations: places,
  ///   selectedIndex: place,
  ///   onDestinationSelected: (next) => setState(() => place = next),
  ///   branches: [
  ///     (context) => const TodayPage(),
  ///     (context) => const ChatsPage(),
  ///   ],
  /// )
  /// ```
  const MacOs9Scaffold.branches({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required ValueChanged<int> this.onDestinationSelected,
    required List<WidgetBuilder> this.branches,
    this.navigatorKeys,
    this.backBehavior = RawBranchBackBehavior.firstDestination,
    this.hideBarOnPush = true,
    this.showNavigation = true,
    this.header,
    this.footer,
    this.modeForWidth = modeFor,
    this.style,
  }) : appBar = null,
       body = const SizedBox.shrink(),
       navigationBar = null;

  /// The bar above the page, often a [MacOs9AppBar].
  final Widget? appBar;

  /// The page; unused with [branches].
  final Widget body;

  /// The bar below the page, often a [MacOs9NavigationBar].
  final Widget? navigationBar;

  /// The places of the app.
  final List<MacOs9Destination> destinations;

  /// The index of the current place.
  final int selectedIndex;

  /// Called with the index of the place that the user selects.
  final ValueChanged<int>? onDestinationSelected;

  /// The first page of each place, often a [MacOs9Scaffold]; null for a page with a [body].
  final List<WidgetBuilder>? branches;

  /// Keys for the navigators of the places, to open a page from outside.
  final List<GlobalKey<NavigatorState>>? navigatorKeys;

  /// Where the back button goes from the first page of a place.
  final RawBranchBackBehavior backBehavior;

  /// Whether the tabs at the bottom go while a page is open over the first one.
  final bool hideBarOnPush;

  /// Whether the places show.
  final bool showNavigation;

  /// Something above the list at the side of a wide window, such as the name of
  /// the app.
  final Widget? header;

  /// Something below that list, such as the account.
  final Widget? footer;

  /// Whether the places are tabs, buttons at the side or a list, for the width of
  /// the window.
  final RawNavigationModeForWidth modeForWidth;

  /// Tabs below 600, buttons at the side below 1000, and a list from there.
  static RawNavigationMode modeFor(double width) => width < 600
      ? RawNavigationMode.bar
      : width < 1000
      ? RawNavigationMode.rail
      : RawNavigationMode.sidebar;

  /// Its style, over [MacOs9ThemeData.scaffoldStyle]. Uses only
  /// `backgroundColor`.
  final MacOs9Style? style;

  @override
  Widget build(BuildContext context) {
    final theme = MacOs9Theme.of(context);
    final look = MacOs9StyleOf([style, theme.scaffoldStyle], const {});
    if (branches case final pages?) {
      return ColoredBox(
        color: look.backgroundColor ?? theme.colors.face,
        child: _shell(theme, pages),
      );
    }
    final places = MediaQuery.viewInsetsOf(context).bottom > 0
        ? null
        : navigationBar;
    return ColoredBox(
      color: look.backgroundColor ?? theme.colors.face,
      child: RawAboveKeyboard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ?appBar,
            Expanded(
              child: MediaQuery.removePadding(
                context: context,
                removeTop: appBar != null,
                removeBottom: places != null,
                child: body,
              ),
            ),
            ?places,
          ],
        ),
      ),
    );
  }

  Widget _shell(MacOs9ThemeData theme, List<WidgetBuilder> pages) {
    List<MacOs9Style?> layersOf(RawNavigationMode mode) => [
      switch (mode) {
        RawNavigationMode.bar => theme.navigationStyle,
        RawNavigationMode.rail => theme.navigationRailStyle,
        _ => theme.navigationDrawerStyle,
      },
    ];
    return RawAdaptiveShell.branches(
      resizeToAvoidBottomInset: true,
      modeForWidth: modeForWidth,
      showNavigation: showNavigation,
      navigatorKeys: navigatorKeys,
      backBehavior: backBehavior,
      hideBarOnPush: hideBarOnPush,
      destinations: [
        for (final place in destinations)
          RawNavigationDestination(
            label: macOs9PlaceLabel(place),
            icon: place.icon,
          ),
      ],
      selectedIndex: selectedIndex,
      onDestinationSelected: onDestinationSelected,
      destinationBuilder: (context, _, details) {
        final place = destinations[details.index];
        final layers = layersOf(details.mode);
        return switch (details.mode) {
          RawNavigationMode.bar => MacOs9BarPlace(
            destination: place,
            states: details.states,
            layers: layers,
          ),
          RawNavigationMode.rail => MacOs9RailPlace(
            place: place,
            states: macOs9Shown(context, details.states),
            layers: layers,
          ),
          _ => MacOs9DrawerPlace(
            place: place,
            states: macOs9Shown(context, details.states),
            layers: layers,
          ),
        };
      },
      navigationBuilder: (context, details) => switch (details.mode) {
        RawNavigationMode.bar => MacOs9BarFrame(
          destinations: destinations,
          layers: layersOf(details.mode),
          group: details.group,
          places: details.destinations,
        ),
        RawNavigationMode.rail => MacOs9RailFrame(
          width: macOs9RailWidth(context, 84, destinations),
          leading: null,
          trailing: null,
          group: details.group,
          places: details.destinations,
        ),
        _ => MacOs9DrawerFrame(
          width: 190,
          layers: layersOf(details.mode),
          header: header,
          footer: footer,
          group: details.group,
          rows: details.destinations,
        ),
      },
      branches: pages,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('destinations', destinations.length, defaultValue: 0))
      ..add(IntProperty('selectedIndex', selectedIndex, defaultValue: 0))
      ..add(
        DiagnosticsProperty<MacOs9Style>('style', style, defaultValue: null),
      );
  }
}
