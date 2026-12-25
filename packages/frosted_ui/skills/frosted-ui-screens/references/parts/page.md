# Page

## `FrostedApp`

The app itself: theme, dark theme, background, toasts, page motion.

`FrostedApp(…)`

- `GlobalKey<NavigatorState>? navigatorKey`: The navigator's key, as `WidgetsApp.navigatorKey`.
- `Widget? home`: The first page, as `WidgetsApp.home`.
- `Map<String, Widget Function(BuildContext)> routes = const <String, WidgetBuilder>{}`: The named pages, as `WidgetsApp.routes`: each pushed on a `FrostedPageRoute`.
- `String? initialRoute`: The first route's name, as `WidgetsApp.initialRoute`.
- `RouteFactory? onGenerateRoute`: Builds a route `routes` does not name, as `WidgetsApp.onGenerateRoute`.
- `InitialRouteListFactory? onGenerateInitialRoutes`: The first routes, as `WidgetsApp.onGenerateInitialRoutes`.
- `RouteFactory? onUnknownRoute`: The route for a name nothing else builds, as `WidgetsApp.onUnknownRoute`.
- `NotificationListenerCallback<NavigationNotification>? onNavigationNotification`: Hears the navigator's notifications, as `WidgetsApp.onNavigationNotification`.
- `List<NavigatorObserver> navigatorObservers = const <NavigatorObserver>[]`: The navigator's observers, as `WidgetsApp.navigatorObservers`.
- `TransitionBuilder? builder`: What stands between Frosted and the app's navigator or router (a provider, a banner), as `WidgetsApp.builder`: built under the `FrostedHost`, so it reads the theme.
- `String title = ''`: The app's name to the platform, as `WidgetsApp.title`.
- `GenerateAppTitle? onGenerateTitle`: Builds `title` in the app's language, as `WidgetsApp.onGenerateTitle`.
- `Color? color`: The app's colour to the platform (its task switcher); null is the theme's brand colour.
- `FrostedThemeData? theme`: The theme in light mode; null is Frosted's own, Opal (`FrostedThemeData.opal`).
- `FrostedThemeData? darkTheme`: The theme in dark mode; null is `theme`'s night (`FrostedThemeData.darkTwin`), else Opal's.
- `Brightness? brightness`: Pins the appearance; null follows the platform's.
- `TargetPlatform? platform`: The platform whose behaviour the app follows, as `FrostedHost.platform`; null follows the ambient one.
- `FrostedDensity? density`: How compact the controls stand, as `FrostedHost.density`.
- `Locale? locale`: The app's language, as `WidgetsApp.locale`; null follows the device.
- `Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates`: The app's own words, before the ones the app adds itself (ui_core's, Frosted's), as `WidgetsApp.localizationsDelegates`.
- `LocaleListResolutionCallback? localeListResolutionCallback`: Picks the language from the device's list, as `WidgetsApp.localeListResolutionCallback`.
- `LocaleResolutionCallback? localeResolutionCallback`: Picks the language, as `WidgetsApp.localeResolutionCallback`.
- `Iterable<Locale> supportedLocales = const <Locale>[Locale('en', 'US')]`: The languages the app speaks, as `WidgetsApp.supportedLocales`.
- `bool showPerformanceOverlay = false`: Shows the performance overlay, as `WidgetsApp.showPerformanceOverlay`.
- `bool showSemanticsDebugger = false`: Shows the semantics tree, as `WidgetsApp.showSemanticsDebugger`.
- `bool debugShowCheckedModeBanner = true`: Shows the debug banner in a debug build, as `WidgetsApp.debugShowCheckedModeBanner`.
- `Map<ShortcutActivator, Intent>? shortcuts`: The app's key bindings, as `WidgetsApp.shortcuts`.
- `Map<Type, Action<Intent>>? actions`: The app's actions, as `WidgetsApp.actions`.
- `String? restorationScopeId`: The restoration scope's id, as `WidgetsApp.restorationScopeId`.
- `ScrollBehavior? scrollBehavior`: How the app's scroll views scroll (their physics, the devices that drag them); the bar stays Frosted's (`FrostedScrollBehavior`).

`FrostedApp.router(…)`: A Frosted app on a `Router` (`routerConfig`, or `routerDelegate` with its parser and provider), as `WidgetsApp.router` is. Also takes `RouteInformationProvider? routeInformationProvider`, `RouteInformationParser<Object>? routeInformationParser`, `RouterDelegate<Object>? routerDelegate`, `BackButtonDispatcher? backButtonDispatcher`, `RouterConfig<Object>? routerConfig`. Without `navigatorKey`, `home`, `routes`, `initialRoute`, `onGenerateRoute`, `onGenerateInitialRoutes`, `onUnknownRoute`, `navigatorObservers`.

## `FrostedScaffold`

Every page: its bar, its scrolling body, its footer with the main act.

`FrostedScaffold(…)`

- `required Widget body`: The page's content.
- `Widget? topBar`: Usually a `FrostedAppBar`; unset derives the route's own (see above).
- `Widget? footer`: Pinned above the bottom edge: a page's one act.
- `bool scroll = true`: Wrap the page in a scroll view.
- `EdgeInsetsGeometry? padding`: Override the page's space round its content (scroll mode only).
- `bool lights = true`: Whether the theme's backdrop (`FrostedThemeData.backdrop`) stands still behind the page for its glass to show; false leaves the plain background.
- `double? maxWidth`: The widest the page's column grows, its padding included, on its start edge: the bar, the body and the footer hold to it, the rest of a wide window left to the backdrop.

## `FrostedPageRoute`

Pushes a page.

`FrostedPageRoute<T>(…)`

- `required WidgetBuilder builder`: Builds the page, under its scaffold.
- `RouteSettings? settings`
- `bool maintainState = true`
- `bool fullscreenDialog = false`: {@template flutter.widgets.PageRoute.fullscreenDialog} Whether this page route is a full-screen dialog.
- `bool allowSnapshotting = true`

## `FrostedButtonRow`

Two or three buttons in a page's footer.

`FrostedButtonRow(…)`

- `required List<Widget> children`: The buttons, in reading order.
- `int? columns`: How many shares the line is cut into; null, one a button.

## `FrostedActionBar`

A footer with a sum or a summary beside the one act (a checkout).

`FrostedActionBar(…)`

- `required Widget label`: The act's word.
- `required VoidCallback? onPressed`: What the act does; null draws it disabled.
- `Widget? summary`: A total, a count or a time, in the figure type.
- `Widget? detail`: A quiet line under the summary.
- `bool busy = false`: Whether the act is under way.
- `bool floating = false`: Whether the bar stands off the edges on a tile.

## `FrostedWordmark`

The app's name at the head of the sidebar.

`FrostedWordmark(name, …)`

- `String name`: The app's name, drawn as it is given.
- `FrostedWordmarkForm form = FrostedWordmarkForm.mark`: How it sets the name.
- `Widget glyph = const Icon(FrostedGlyphs.triangle)`: The glyph on the mark, from the Lucide set.
- `Widget? logo`: The app's own logo, standing in the mark's place in a 28 square (its words beside it); null draws the ink mark with `glyph`.

## Its pieces

`FrostedDensity(…)`

- `double horizontal = 0`: The horizontal step.
- `double vertical = 0`: The vertical step.

`FrostedWordmarkForm`: `mark`, `type`, `badge`
