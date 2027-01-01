# Page

## `AuroraApp`

The whole app, with light and dark mode, page transitions and toasts.

`AuroraApp(…)`

- `Widget? home`: The first page.
- `Map<String, Widget Function(BuildContext)> routes = const {}`: The pages by name.
- `String? initialRoute`: The name of the first page.
- `TransitionBuilder? builder`: Builds what is around every page, inside the theme.
- `String title = ''`: The app's name for the system, such as in the list of open apps.
- `GenerateAppTitle? onGenerateTitle`: The app's name in the app's language, in place of `title`.
- `Color? color`: The app's colour for the system; null takes the page's in dark mode.
- `AuroraThemeData? theme`: The light theme; null takes `AuroraThemeData.light`.
- `AuroraThemeData? darkTheme`: The dark theme; null takes `AuroraThemeData.dark`.
- `Brightness? brightness`: Whether the app is light or dark; null follows the device.
- `AuroraDevice? device`: The device that the components are made for, in both themes: a computer, or a phone and a tablet.
- `AuroraEffects? effects`: The settings of the light in both themes, in place of their own.
- `Locale? locale`: The language; null takes the device's.
- `Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates`: The texts of the app, before ui_core's.
- `Iterable<Locale> supportedLocales = const [Locale('en', 'US')]`: The languages the app has.
- `ScrollBehavior scrollBehavior = const AuroraScrollBehavior()`: How the app's scroll views scroll.
- As in `WidgetsApp`: `navigatorKey`, `onGenerateRoute`, `onGenerateInitialRoutes`, `onUnknownRoute`, `onNavigationNotification`, `navigatorObservers`, `localeListResolutionCallback`, `localeResolutionCallback`, `showPerformanceOverlay`, `showSemanticsDebugger`, `debugShowCheckedModeBanner`, `shortcuts`, `actions`, `restorationScopeId`.

`AuroraApp.router(…)`: An app whose pages a router chooses: `routerConfig`, or a `routerDelegate` with what it needs. Also takes `RouterConfig<Object>? routerConfig`, `RouteInformationProvider? routeInformationProvider`, `RouteInformationParser<Object>? routeInformationParser`, `RouterDelegate<Object>? routerDelegate`, `BackButtonDispatcher? backButtonDispatcher`. Without `navigatorKey`, `home`, `routes`, `initialRoute`, `onGenerateRoute`, `onGenerateInitialRoutes`, `onUnknownRoute`, `navigatorObservers`. Has to be true: `routerConfig != null || routerDelegate != null`.

## `AuroraPageRoute`

Opens a page with the `Navigator`.

`AuroraPageRoute<T>(…)`

- `required WidgetBuilder builder`: Builds the page.
- `RouteSettings? settings`: The settings for this route.
- `bool maintainState = true`: Whether the route should remain in memory when it is inactive.
- `bool fullscreenDialog = false`: Whether this page route is a full-screen dialog.
- `bool allowSnapshotting = true`: Whether the route transition will prefer to animate a snapshot of the entering/exiting routes.
- `bool? requestFocus`: When the route state is updated, request focus if the current route is at the top.

## `AuroraDestination`

A page of the app's navigation.

`AuroraDestination(…)`

- `required Widget icon`: The icon.
- `required String label`: The label.
- `String? badge`: A short number after the label.

## Its pieces

`AuroraDevice`: `desktop`, `mobile`

Used with it: [`AuroraEffects`](light.md).
