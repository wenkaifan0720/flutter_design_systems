# Page

## `NeumorphicApp`

The app itself: the look in light and dark mode, page motion, toasts.

`NeumorphicApp(…)`

- `GlobalKey<NavigatorState>? navigatorKey`: The key of the app's navigator, to open pages from outside the widget tree.
- `Widget? home`: The first page.
- `Map<String, Widget Function(BuildContext)>? routes = const <String, WidgetBuilder>{}`: The named pages.
- `String? initialRoute`: The name of the first route.
- `RouteFactory? onGenerateRoute`: Builds a route that `routes` doesn't name.
- `InitialRouteListFactory? onGenerateInitialRoutes`: The first routes, as in `WidgetsApp.onGenerateInitialRoutes`.
- `RouteFactory? onUnknownRoute`: Builds the route for a name that nothing else builds.
- `List<NavigatorObserver>? navigatorObservers = const <NavigatorObserver>[]`: The observers of the app's navigator.
- `TransitionBuilder? builder`: Builds what goes between Neumorphism and the pages, such as a provider or a banner.
- `String? title`: The app's name for the platform, such as in the app switcher.
- `GenerateAppTitle? onGenerateTitle`: Builds the `title` in the user's language.
- `NotificationListenerCallback<NavigationNotification>? onNavigationNotification`: Called when a navigator inside the app says whether it can go back.
- `Color? color`: The app's colour in the platform's app switcher; null uses the accent colour of `theme`.
- `NeumorphicThemeData? theme`: The theme in light mode; null uses `NeumorphicThemeData.light`.
- `NeumorphicThemeData? darkTheme`: The theme in dark mode; null uses `NeumorphicThemeData.dark`.
- `Brightness? brightness`: Light or dark; null follows the platform.
- `NeumorphicDensity? density`: How much space the controls take, in light and dark mode; null uses the themes'.
- `NeumorphicDevice? device`: The device that the components are made for, in both themes: a computer, or a phone and a tablet.
- `RawShapeScheme? shapeScheme`: The corners, and how far surfaces are raised, in light and dark mode; null uses the themes'.
- `Locale? locale`: The app's language; null follows the device.
- `Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates`: Your own localizations.
- `LocaleListResolutionCallback? localeListResolutionCallback`: Picks the language from the languages of the device.
- `LocaleResolutionCallback? localeResolutionCallback`: Picks the language from the first language of the device.
- `Iterable<Locale> supportedLocales = const <Locale>[Locale('en', 'US')]`: The languages of the app.
- `bool showPerformanceOverlay = false`: Whether Flutter's performance overlay shows.
- `bool showSemanticsDebugger = false`: Whether to show what a screen reader reads, over the app.
- `bool debugShowCheckedModeBanner = true`: Whether the debug banner shows in a debug build.
- `Map<ShortcutActivator, Intent>? shortcuts`: The app's keyboard shortcuts, in place of Flutter's.
- `Map<Type, Action<Intent>>? actions`: The app's actions for shortcuts, in place of Flutter's.
- `String? restorationScopeId`: The name under which the app's state is saved and restored; null saves nothing.
- `ScrollBehavior? scrollBehavior`: How the app's scroll views scroll; null uses `NeumorphicScrollBehavior`.

`NeumorphicApp.router(…)`: An app whose pages come from a `Router`, with a `routerConfig` or a `routerDelegate`. Also takes `RouteInformationProvider? routeInformationProvider`, `RouteInformationParser<Object>? routeInformationParser`, `RouterDelegate<Object>? routerDelegate`, `BackButtonDispatcher? backButtonDispatcher`, `RouterConfig<Object>? routerConfig`. Without `navigatorKey`, `home`, `routes`, `initialRoute`, `onGenerateRoute`, `onGenerateInitialRoutes`, `onUnknownRoute`, `navigatorObservers`. Has to be true: `routerDelegate != null || routerConfig != null`.

## `NeumorphicScaffold`

Every page: its bar, its scrolling body, its footer with the main act.

`NeumorphicScaffold(…)`

- `required Widget body`: The content of the page.
- `Widget? topBar`: The bar at the top, usually a `NeumorphicAppBar`.
- `Widget? footer`: What stays at the bottom of the page, such as a Save button.
- `bool scroll = true`: Whether the page scrolls; if false, `body` fills the height and scrolls itself.
- `bool fullBleed = false`: Whether `body` takes the whole width, without margins.
- `ScrollController? scrollController`: The controller for the scrolling of the page; null creates one.
- `List<Widget> rail = const []`: Sections in the sidebar for this page, below the destinations, such as `NeumorphicRailSet`s.
- `List<Widget> railFoot = const []`: Widgets at the bottom of the sidebar; see `rail`.
- `Widget? railAction`: A wide button in the sidebar, in place of the app's main action; see `rail`.
- `Widget? lead`: A widget at the top of the first page on a phone or a tablet, in place of the brand, such as a back button.
- `List<Widget> actions = const []`: Buttons at the end of the top of the first page on a phone or a tablet.
- `double maxWidth = neumorphicPageMaxWidth`: The largest width of the page, with its margins.

Has to be true: `maxWidth > 0`.

## `NeumorphicPageRoute`

Pushes a page.

`NeumorphicPageRoute<T>(…)`

- `required WidgetBuilder builder`: Builds the page.
- `RouteSettings? settings`: The settings for this route.
- `bool? requestFocus`: When the route state is updated, request focus if the current route is at the top.
- `bool maintainState = true`: Whether the route should remain in memory when it is inactive.
- `bool fullscreenDialog = false`: Whether this page route is a full-screen dialog.
- `bool allowSnapshotting = true`: Whether the route transition will prefer to animate a snapshot of the entering/exiting routes.
- `bool barrierDismissible = false`: Whether you can dismiss this route by tapping the modal barrier.

## `NeumorphicDestination`

One place of the app shell.

`NeumorphicDestination(…)`

- `required Widget label`: Its name.
- `required Widget icon`: The icon.
- `Widget? selectedIcon`: The icon while its page shows; null uses `icon`.
- `bool enabled = true`: Whether it can be used.

## `NeumorphicSections`

The parts of a page under each other, at the distance their shadows need.

`NeumorphicSections(…)`

- `required List<Widget> children`: The sections, from top to bottom.
- `double gap = 28`: The space between them.

Has to be true: `gap >= 0`.

## `NeumorphicRow`

Parts beside each other on 12 columns; under each other on a phone.

`NeumorphicRow(…)`

- `required List<int> spans`: The share of each child, in columns if they add up to 12.
- `required List<Widget> children`: The widgets.
- `NeumorphicWindow? from`: The size class from which the children are beside each other, measured on the row itself.

## `NeumorphicPageHead`

A page's title with a small line over and under it.

`NeumorphicPageHead(…)`

- `required Widget title`: The title.
- `Widget? overline`: A small text above the title.
- `Widget? subtitle`: The text below the title.
- `Widget? trailing`: A widget at the end, such as a button.
- `List<Widget> chips = const []`: Short facts below the title, such as `NeumorphicTag`s.

## `NeumorphicWallSet`

A heading and its parts set straight on the wall, with no slab behind them.

`NeumorphicWallSet(…)`

- `Widget? title`: The title.
- `Widget? subtitle`: A second text at the end of the line, or below the title if there is no space.
- `Widget? trailing`: A widget at the end of the title's line, such as a button.
- `required Widget child`: The content.
- `double gap = 14`: The space between the title and `child`.

Has to be true: `gap >= 0`.

## Its pieces

`NeumorphicDensity(…)`: How much space the controls take, as `VisualDensity` is in Material.

- `double horizontal = 0`: The steps for the space at the sides.
- `double vertical = 0`: The steps for the height.

`NeumorphicDevice`: `desktop`, `mobile`

`NeumorphicWindow`: `compact`, `medium`, `expanded`, `large`

`RawShapeScheme(…)`: The shapes of a design system's theme: its `corners`, the width of its lines and the strength of its shadows.

- `RawCornerScale corners = const RawCornerScale()`: The corner sizes.
- `double? stroke`: The width of lines and borders; null if the design system has no setting for it.
- `double? depth`: The strength of shadows and raised edges, where 1 is the design system's own; null if it has no setting for it.
