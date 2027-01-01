# Page

## `GlossApp`

The app: themes, page background, toasts, page transitions.

`GlossApp(…)`

- `GlobalKey<NavigatorState>? navigatorKey`: The navigator's key, as `WidgetsApp.navigatorKey`.
- `Widget? home`: The first page, as `WidgetsApp.home`.
- `Map<String, Widget Function(BuildContext)> routes = const <String, WidgetBuilder>{}`: The named pages, as `WidgetsApp.routes`: each pushed on a `GlossPageRoute`.
- `String? initialRoute`: The first route's name, as `WidgetsApp.initialRoute`.
- `RouteFactory? onGenerateRoute`: Builds a route `routes` does not name, as `WidgetsApp.onGenerateRoute`.
- `InitialRouteListFactory? onGenerateInitialRoutes`: The first routes, as `WidgetsApp.onGenerateInitialRoutes`.
- `RouteFactory? onUnknownRoute`: The route for a name nothing else builds, as `WidgetsApp.onUnknownRoute`.
- `NotificationListenerCallback<NavigationNotification>? onNavigationNotification`: Hears the navigator's notifications, as `WidgetsApp.onNavigationNotification`.
- `List<NavigatorObserver> navigatorObservers = const <NavigatorObserver>[]`: The navigator's observers, as `WidgetsApp.navigatorObservers`.
- `TransitionBuilder? builder`: Builds what goes between Gloss and the pages, such as a provider or a banner.
- `String title = ''`: The app's name to the platform, as `WidgetsApp.title`.
- `GenerateAppTitle? onGenerateTitle`: Builds `title` in the app's language, as `WidgetsApp.onGenerateTitle`.
- `Color? color`: The app's colour for the platform, as in the task switcher; the accent colour when null.
- `GlossThemeData? theme`: The theme in light mode; `GlossThemeData.light` when null.
- `GlossThemeData? darkTheme`: The theme in dark mode; `GlossThemeData.dark` when null.
- `Brightness? brightness`: Light or dark; null follows the platform.
- `GlossDensity? density`: How tall controls are; see `GlossHost.density`.
- `GlossDevice? device`: The device that the components are made for, in both themes: a computer, or a phone and a tablet.
- `Locale? locale`: The app's language, as `WidgetsApp.locale`; null follows the device.
- `Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates`: Your own localizations, in front of ui_core's.
- `LocaleListResolutionCallback? localeListResolutionCallback`: Picks the language from the device's list, as `WidgetsApp.localeListResolutionCallback`.
- `LocaleResolutionCallback? localeResolutionCallback`: Picks the language, as `WidgetsApp.localeResolutionCallback`.
- `Iterable<Locale> supportedLocales = const <Locale>[Locale('en', 'US')]`: The languages the app speaks, as `WidgetsApp.supportedLocales`.
- `bool showPerformanceOverlay = false`: Shows the performance overlay, as `WidgetsApp.showPerformanceOverlay`.
- `bool showSemanticsDebugger = false`: Shows the semantics tree, as `WidgetsApp.showSemanticsDebugger`.
- `bool debugShowCheckedModeBanner = true`: Shows the debug banner in a debug build, as `WidgetsApp.debugShowCheckedModeBanner`.
- `Map<ShortcutActivator, Intent>? shortcuts`: The app's key bindings, as `WidgetsApp.shortcuts`.
- `Map<Type, Action<Intent>>? actions`: The app's actions, as `WidgetsApp.actions`.
- `String? restorationScopeId`: The restoration scope's id, as `WidgetsApp.restorationScopeId`.
- `ScrollBehavior? scrollBehavior`: How scroll views scroll.

`GlossApp.router(…)`: An app with a `Router`, as `WidgetsApp.router`. Also takes `RouteInformationProvider? routeInformationProvider`, `RouteInformationParser<Object>? routeInformationParser`, `RouterDelegate<Object>? routerDelegate`, `BackButtonDispatcher? backButtonDispatcher`, `RouterConfig<Object>? routerConfig`. Without `navigatorKey`, `home`, `routes`, `initialRoute`, `onGenerateRoute`, `onGenerateInitialRoutes`, `onUnknownRoute`, `navigatorObservers`. Has to be true: `routerDelegate != null || routerConfig != null`.

## `GlossScreen`

Every page: its top bar, its content, its footer.

`GlossScreen(…)`

- `required Widget body`: The page's content.
- `Widget? topBar`: The bar at the top, usually a `GlossTopBar`.
- `Widget? footer`: What stays at the bottom: the page's main action.
- `bool scroll = true`: Whether the page scrolls.
- `bool fullBleed = false`: Whether `body` takes the whole width, without the page margins.
- `ScrollController? scrollController`: The page's scroll controller.

## `GlossPageRoute`

Pushes a page.

`GlossPageRoute<T>(…)`

- `required WidgetBuilder builder`: Builds the page.
- `RouteSettings? settings`: The settings for this route.
- `bool fullscreenDialog = false`: Whether this page route is a full-screen dialog.

## `GlossBrand`

The app's name above the navigation.

`GlossBrand(name, …)`

- `String name`: The app's name.
- `double? maxTextScale = 1.5`: The largest text scale for the name; null sets no limit.

## `GlossActKey`

The main action of an app, in its GlossAppShell.

`GlossActKey(…)`

- `required Widget icon`: The icon; an `Icon` takes the button's size and colour.
- `required String label`: The label in a sidebar, elsewhere the tooltip and the name for a screen reader.
- `required VoidCallback? onPressed`: Called when pressed; null disables the button.
- `bool accent = true`: Whether it is in the accent colour.

## Its pieces

`GlossDevice`: `desktop`, `mobile`
