# Page

## `CarbonApp`

The app itself: light and dark theme, toasts, page transitions.

`CarbonApp(…)`

- `CarbonThemeData? theme`: The theme in light mode; `CarbonThemeData.light` when null.
- `CarbonThemeData? darkTheme`: The theme in dark mode; `CarbonThemeData.dark` when null.
- `Brightness? brightness`: Light or dark; null follows the platform.
- `CarbonDevice? device`: The device that the components are made for, in both themes: a computer, or a phone and a tablet.
- `TransitionBuilder? builder`: Wraps all pages, below the theme.
- `String? title`: The title.
- `Color? color`: The app's colour in the list of open apps; the light theme's `CarbonColors.interactive` when null.
- `Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates`: Material or Cupertino widgets in a `CarbonApp` need their delegates in `localizationsDelegates`.
- `bool showPerformanceOverlay = false`: Turns on a performance overlay.
- `bool showSemanticsDebugger = false`: Turns on an overlay that shows the accessibility information the framework reports.
- `Map<Type, Action<Intent>>? actions`: The actions.
- `ScrollBehavior? scrollBehavior`: How scroll views behave; `CarbonScrollBehavior` when null.
- As in `WidgetsApp`: `navigatorKey`, `home`, `routes`, `initialRoute`, `onGenerateRoute`, `onGenerateInitialRoutes`, `onUnknownRoute`, `onNavigationNotification`, `navigatorObservers`, `onGenerateTitle`, `locale`, `localeListResolutionCallback`, `localeResolutionCallback`, `supportedLocales`, `debugShowCheckedModeBanner`, `shortcuts`, `restorationScopeId`.

`CarbonApp.router(…)`: An app with a `Router`, such as go_router. Also takes `RouteInformationProvider? routeInformationProvider`, `RouteInformationParser<Object>? routeInformationParser`, `RouterDelegate<Object>? routerDelegate`, `BackButtonDispatcher? backButtonDispatcher`, `RouterConfig<Object>? routerConfig`. Without `navigatorKey`, `home`, `routes`, `initialRoute`, `onGenerateRoute`, `onGenerateInitialRoutes`, `onUnknownRoute`, `navigatorObservers`. Has to be true: `routerDelegate != null || routerConfig != null`.

## `CarbonScreen`

Every page: its bar, its scrolling body, its footer.

`CarbonScreen(…)`

- `required Widget body`: The content.
- `Widget? topBar`: The bar at the top, usually a `CarbonAppBar`.
- `Widget? footer`: The buttons of the page, such as "Save".
- `bool scroll = true`: Whether the body scrolls.
- `bool fullBleed = false`: Whether the body goes to the edges of the page, without margins.
- `double? maxWidth`: The greatest width of the body; null uses the style's, or `pageWidth`.
- `ScrollController? scrollController`: The scroll controller of the body.

## `CarbonPageRoute`

Pushes a page.

`CarbonPageRoute<T>(…)`

- `required WidgetBuilder builder`: Builds the page.
- `bool maintainState = true`: Whether the route should remain in memory when it is inactive.
- `RouteSettings? settings`: The settings for this route.
- `bool fullscreenDialog = false`: Whether this page route is a full-screen dialog.
- `bool allowSnapshotting = true`: Whether the route transition will prefer to animate a snapshot of the entering/exiting routes.
- `bool? requestFocus`: When the route state is updated, request focus if the current route is at the top.
- `bool barrierDismissible = false`: Whether you can dismiss this route by tapping the modal barrier.

## `CarbonLayer`

One step of grey for a section of your own; the components on it follow.

`CarbonLayer(…)`

- `required int level`: The number of layers above the page, which is 0.
- `required Widget child`: The widget below this widget in the tree.

## Its pieces

`CarbonDevice`: `desktop`, `mobile`
