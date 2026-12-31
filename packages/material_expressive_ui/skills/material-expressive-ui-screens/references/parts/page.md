# Page

## `ExpressiveApp`

The app itself: the look in light and dark mode, page motion, snackbars.

`ExpressiveApp(…)`

- `GlobalKey<NavigatorState>? navigatorKey`: The navigator's key, as `WidgetsApp.navigatorKey`.
- `Widget? home`: The first page, as `WidgetsApp.home`.
- `Map<String, Widget Function(BuildContext)> routes = const <String, WidgetBuilder>{}`: The pages by their name, as `WidgetsApp.routes`.
- `String? initialRoute`: The first route's name, as `WidgetsApp.initialRoute`.
- `RouteFactory? onGenerateRoute`: Builds a route `routes` does not name, as `WidgetsApp.onGenerateRoute`.
- `InitialRouteListFactory? onGenerateInitialRoutes`: The first routes, as `WidgetsApp.onGenerateInitialRoutes`.
- `RouteFactory? onUnknownRoute`: Builds the route for a name that nothing else knows, as `WidgetsApp.onUnknownRoute`.
- `List<NavigatorObserver> navigatorObservers = const <NavigatorObserver>[]`: The navigator's observers, as `WidgetsApp.navigatorObservers`.
- `TransitionBuilder? builder`: Builds something around every page, inside the theme.
- `String title = ''`: The app's name to the platform, as `WidgetsApp.title`.
- `GenerateAppTitle? onGenerateTitle`: Builds `title` in the app's language, as `WidgetsApp.onGenerateTitle`.
- `Color? color`: The colour of the app in the task switcher; `ExpressiveColorScheme.primary` of the light theme when null.
- `ExpressiveThemeData? theme`: The theme in light mode; Material's baseline theme when null.
- `ExpressiveThemeData? darkTheme`: The theme in dark mode; Material's baseline theme when null.
- `ExpressiveThemeData? highContrastTheme`: The theme in light mode while the device asks for high contrast; `theme` when null.
- `ExpressiveThemeData? highContrastDarkTheme`: The theme in dark mode while the device asks for high contrast; `darkTheme` when null.
- `Brightness? brightness`: Light or dark; when null, as on the device.
- `TargetPlatform? platform`: The platform the app behaves like; null takes the device's.
- `ExpressiveDensity? density`: How much space the controls take; null keeps each theme's own.
- `Locale? locale`: The app's language, as `WidgetsApp.locale`; null follows the device.
- `Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates`: The app's own translations, used before those of the package.
- `LocaleResolutionCallback? localeResolutionCallback`: Picks the language, as `WidgetsApp.localeResolutionCallback`.
- `Iterable<Locale> supportedLocales = const <Locale>[Locale('en', 'US')]`: The languages the app speaks, as `WidgetsApp.supportedLocales`.
- `bool showPerformanceOverlay = false`: Shows the performance overlay, as `WidgetsApp.showPerformanceOverlay`.
- `bool showSemanticsDebugger = false`: Shows the semantics tree, as `WidgetsApp.showSemanticsDebugger`.
- `Map<ShortcutActivator, Intent>? shortcuts`: The app's key bindings, as `WidgetsApp.shortcuts`.
- `Map<Type, Action<Intent>>? actions`: The app's actions, as `WidgetsApp.actions`.
- `String? restorationScopeId`: The restoration scope's id, as `WidgetsApp.restorationScopeId`.
- `ScrollBehavior? scrollBehavior`: How the scroll views in the app scroll; null scrolls as Material does.
- As in `WidgetsApp`: `onNavigationNotification`, `localeListResolutionCallback`, `debugShowCheckedModeBanner`.

`ExpressiveApp.router(…)`: An app whose pages come from a router: give `routerConfig`, or `routerDelegate` and what it needs. Also takes `RouteInformationProvider? routeInformationProvider`, `RouteInformationParser<Object>? routeInformationParser`, `RouterDelegate<Object>? routerDelegate`, `BackButtonDispatcher? backButtonDispatcher`, `RouterConfig<Object>? routerConfig`. Without `navigatorKey`, `home`, `routes`, `initialRoute`, `onGenerateRoute`, `onGenerateInitialRoutes`, `onUnknownRoute`, `navigatorObservers`. Has to be true: `routerDelegate != null || routerConfig != null`.

## `ExpressivePageRoute`

Pushes a page.

`ExpressivePageRoute<T>(…)`

- `required WidgetBuilder builder`: Builds the page.
- `RouteSettings? settings`: The settings for this route.
- `bool fullscreenDialog = false`: Whether this page route is a full-screen dialog.

## `ExpressiveNavItem`

One place of the app shell.

`ExpressiveNavItem(icon, label, …)`

- `Widget icon`: The icon.
- `Widget label`: The label.
- `Widget? selectedIcon`: The icon while it is selected; when null, `icon` is drawn filled.
- `Widget? badge`: Something at the corner of the icon, usually an `ExpressiveBadge`.
- `bool enabled = true`: Whether it can be selected.

## `ExpressiveAppBarAction`

One action of an app bar; what has no room goes into its menu.

`ExpressiveAppBarAction(icon, …)`

- `Widget icon`: The icon, such as an `Icon` with one of `ExpressiveSymbols`.
- `required String label`: The name for a screen reader and the tooltip, and the label in the menu.
- `required VoidCallback? onPressed`: Called when pressed; null disables it.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Its pieces

`ExpressiveDensity(…)`: How tight the controls are.

- `double horizontal = 0`: The steps for widths.
- `double vertical = 0`: The steps for heights.
