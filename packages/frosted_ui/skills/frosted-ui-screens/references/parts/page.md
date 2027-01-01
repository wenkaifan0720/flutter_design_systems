# Page

## `FrostedApp`

The app itself: theme, dark theme, background, toasts, page motion.

`FrostedApp(…)`

- `GlobalKey<NavigatorState>? navigatorKey`: The key of the navigator, as `WidgetsApp.navigatorKey`.
- `Widget? home`: The first page, as `WidgetsApp.home`.
- `Map<String, Widget Function(BuildContext)> routes = const <String, WidgetBuilder>{}`: The pages by name, as `WidgetsApp.routes`.
- `String? initialRoute`: The name of the first page, as `WidgetsApp.initialRoute`.
- `RouteFactory? onGenerateRoute`: Builds the pages that `routes` doesn't name, as `WidgetsApp.onGenerateRoute`.
- `InitialRouteListFactory? onGenerateInitialRoutes`: Builds the first pages, as `WidgetsApp.onGenerateInitialRoutes`.
- `RouteFactory? onUnknownRoute`: Builds a page for an unknown name, as `WidgetsApp.onUnknownRoute`.
- `NotificationListenerCallback<NavigationNotification>? onNavigationNotification`: Called with the notifications of the navigator, as `WidgetsApp.onNavigationNotification`.
- `List<NavigatorObserver> navigatorObservers = const <NavigatorObserver>[]`: The observers of the navigator, as `WidgetsApp.navigatorObservers`.
- `TransitionBuilder? builder`: Wraps the navigator or the router, as `WidgetsApp.builder`.
- `String title = ''`: The name of the app for the platform, as `WidgetsApp.title`.
- `GenerateAppTitle? onGenerateTitle`: The name of the app in the reader's language, as `WidgetsApp.onGenerateTitle`.
- `Color? color`: The colour of the app for the platform, as in its list of open apps; null uses the accent colour of the theme.
- `FrostedThemeData? theme`: The theme for light mode; null uses `FrostedThemeData.opal`.
- `FrostedThemeData? darkTheme`: The theme for dark mode; null uses the dark mode of `theme` (`FrostedThemeData.darkTwin`).
- `Brightness? brightness`: Light or dark; null uses that of the platform.
- `TargetPlatform? platform`: The platform whose behaviour the app has, as `FrostedHost.platform`; null uses the real one.
- `FrostedDensity? density`: How close the controls are, as `FrostedHost.density`.
- `FrostedDevice? device`: The device that the components are made for, in both themes: a computer, or a phone and a tablet.
- `Locale? locale`: The language, as `WidgetsApp.locale`; null uses that of the device.
- `Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates`: The texts of your app, which come before those of ui_core and Frosted, as `WidgetsApp.localizationsDelegates`.
- `LocaleListResolutionCallback? localeListResolutionCallback`: Chooses the language from the list of the device, as `WidgetsApp.localeListResolutionCallback`.
- `LocaleResolutionCallback? localeResolutionCallback`: Chooses the language, as `WidgetsApp.localeResolutionCallback`.
- `Iterable<Locale> supportedLocales = const <Locale>[Locale('en', 'US')]`: The languages of the app, as `WidgetsApp.supportedLocales`.
- `bool showPerformanceOverlay = false`: Shows the performance overlay, as `WidgetsApp.showPerformanceOverlay`.
- `bool showSemanticsDebugger = false`: Shows the semantics tree, as `WidgetsApp.showSemanticsDebugger`.
- `bool debugShowCheckedModeBanner = true`: Shows the banner of a debug build, as `WidgetsApp.debugShowCheckedModeBanner`.
- `Map<ShortcutActivator, Intent>? shortcuts`: The keyboard shortcuts, as `WidgetsApp.shortcuts`.
- `Map<Type, Action<Intent>>? actions`: The actions, as `WidgetsApp.actions`.
- `String? restorationScopeId`: The id of the restoration scope, as `WidgetsApp.restorationScopeId`.
- `ScrollBehavior? scrollBehavior`: How lists scroll and with which devices they can be dragged.

`FrostedApp.router(…)`: An app with a `Router`, as `WidgetsApp.router`. Also takes `RouteInformationProvider? routeInformationProvider`, `RouteInformationParser<Object>? routeInformationParser`, `RouterDelegate<Object>? routerDelegate`, `BackButtonDispatcher? backButtonDispatcher`, `RouterConfig<Object>? routerConfig`. Without `navigatorKey`, `home`, `routes`, `initialRoute`, `onGenerateRoute`, `onGenerateInitialRoutes`, `onUnknownRoute`, `navigatorObservers`. Has to be true: `routerDelegate != null || routerConfig != null`.

## `FrostedScaffold`

Every page: its bar, its scrolling body, its footer with the main act.

`FrostedScaffold(…)`

- `required Widget body`: The content.
- `Widget? topBar`: The bar at the top, usually a `FrostedAppBar`; null uses the one that the route needs.
- `Widget? footer`: What stays at the bottom, usually the main button of the page.
- `bool scroll = true`: Whether the page scrolls.
- `EdgeInsetsGeometry? padding`: The padding of the content, when the page scrolls; null uses the default.
- `bool lights = true`: Whether the theme's backdrop is behind the page; false uses its plain background.
- `double? maxWidth`: The greatest width of the content, with its padding, also for the bar and the footer; null uses the whole width.

## `FrostedPageRoute`

Pushes a page.

`FrostedPageRoute<T>(…)`

- `required WidgetBuilder builder`: Builds the page, usually a `FrostedScaffold`.
- `RouteSettings? settings`: The settings for this route.
- `bool maintainState = true`: Whether the route should remain in memory when it is inactive.
- `bool fullscreenDialog = false`: Whether this page route is a full-screen dialog.
- `bool allowSnapshotting = true`: Whether the route transition will prefer to animate a snapshot of the entering/exiting routes.

## `FrostedButtonRow`

Two or three buttons in a page's footer.

`FrostedButtonRow(…)`

- `required List<Widget> children`: The buttons.
- `int? columns`: Into how many shares the width is divided; null for one for each button.

## `FrostedActionBar`

A footer with a sum or a summary beside the one act (a checkout).

`FrostedActionBar(…)`

- `required Widget label`: The label of the button.
- `required VoidCallback? onPressed`: Called when the button is pressed; null disables it.
- `Widget? summary`: A total, a number or a time.
- `Widget? detail`: The text below the summary.
- `bool busy = false`: Whether the action is running.
- `bool floating = false`: Whether it is a floating card instead of a bar.

## `FrostedWordmark`

The app's name at the head of the sidebar.

`FrostedWordmark(name, …)`

- `String name`: The name.
- `FrostedWordmarkForm form = FrostedWordmarkForm.mark`: The layout.
- `Widget glyph = const Icon(FrostedGlyphs.triangle)`: The icon on the mark.
- `Widget? logo`: The logo of your app instead of the mark, 28 wide and high; null draws the mark with `glyph`.

## `FrostedErrorState`

A pane that says what couldn't be loaded, with a button to try again.

`FrostedErrorState(…)`

- `required Widget title`: What went wrong, in short.
- `Widget? message`: A sentence that helps.
- `VoidCallback? onRetry`: Called by the button "Try again"; null leaves it out.

## Its pieces

`FrostedDensity(…)`: How close the controls are, like Material's `VisualDensity`.

- `double horizontal = 0`: The steps for the padding at the sides.
- `double vertical = 0`: The steps for the height.

`FrostedDevice`: `desktop`, `mobile`

`FrostedWordmarkForm`: `mark`, `type`, `badge`
