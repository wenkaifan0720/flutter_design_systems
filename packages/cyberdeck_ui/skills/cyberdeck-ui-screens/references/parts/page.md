# Page

## `CyberdeckApp`

The whole app, with light and dark mode and toasts.

`CyberdeckApp(…)`

- `GlobalKey<NavigatorState>? navigatorKey`: The key of the app's `Navigator`, for opening a page from outside.
- `Widget? home`: The first page.
- `Map<String, Widget Function(BuildContext)> routes = const <String, WidgetBuilder>{}`: The pages by their names.
- `String? initialRoute`: The name of the first page.
- `RouteFactory? onGenerateRoute`: Builds a page whose name isn't in `routes`.
- `InitialRouteListFactory? onGenerateInitialRoutes`: Builds the first pages from `initialRoute`.
- `RouteFactory? onUnknownRoute`: Builds a page for a name that nothing else knows.
- `NotificationListenerCallback<NavigationNotification>? onNavigationNotification`: Called when it changes whether the app can go back.
- `List<NavigatorObserver> navigatorObservers = const <NavigatorObserver>[]`: Observers of the app's `Navigator`.
- `TransitionBuilder? builder`: Builds what is around every page.
- `String? title`: The app's name for the system, such as in the list of open apps.
- `GenerateAppTitle? onGenerateTitle`: The app's name in the app's language, in place of `title`.
- `Color? color`: The app's colour for the system; null takes `CyberdeckColors.fill`.
- `CyberdeckThemeData? theme`: The light theme; null takes that of the `palette`.
- `CyberdeckThemeData? darkTheme`: The dark theme; null takes that of the `palette`.
- `RawNamedPalette? palette`: The palette of both themes; null takes `CyberdeckThemeData.defaultPalette`.
- `Brightness? brightness`: Whether the app is light or dark; null follows the device.
- `CyberdeckDevice? device`: The device that the components are made for, in both themes: a computer, or a phone and a tablet.
- `CyberdeckEffects effects = CyberdeckEffects.full`: The decorations of the themes that are made from the `palette`.
- `Locale? locale`: The language; null takes the device's, if it is one of `supportedLocales`.
- `Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates`: The app's texts.
- `LocaleListResolutionCallback? localeListResolutionCallback`: Chooses the language from those of the device.
- `LocaleResolutionCallback? localeResolutionCallback`: Chooses the language from the first one of the device.
- `Iterable<Locale> supportedLocales = const <Locale>[Locale('en', 'US')]`: The languages the app has.
- `bool showPerformanceOverlay = false`: Whether the performance overlay is shown.
- `bool showSemanticsDebugger = false`: Whether the semantics are shown in place of the app.
- `bool debugShowCheckedModeBanner = true`: Whether the debug banner is shown in a debug build.
- `Map<ShortcutActivator, Intent>? shortcuts`: The app's keyboard shortcuts, in place of `WidgetsApp.defaultShortcuts`.
- `Map<Type, Action<Intent>>? actions`: The app's actions, in place of `WidgetsApp.defaultActions`.
- `String? restorationScopeId`: The id for restoring the state of the app.
- `ScrollBehavior? scrollBehavior`: How scroll views scroll; null has a thin scroll bar on a desktop, and stretches at the ends on Android.

`CyberdeckApp.router(…)`: An app whose pages come from a router, given as `routerConfig` or as `routerDelegate`. Also takes `RouteInformationProvider? routeInformationProvider`, `RouteInformationParser<Object>? routeInformationParser`, `RouterDelegate<Object>? routerDelegate`, `BackButtonDispatcher? backButtonDispatcher`, `RouterConfig<Object>? routerConfig`. Without `navigatorKey`, `home`, `routes`, `initialRoute`, `onGenerateRoute`, `onGenerateInitialRoutes`, `onUnknownRoute`, `navigatorObservers`. Has to be true: `routerDelegate != null || routerConfig != null`.

## `CyberdeckScreen`

A page with its bar, its scrolling content and its footer.

`CyberdeckScreen(…)`

- `required Widget body`: The content.
- `Widget? topBar`: The bar at the top.
- `Widget? footer`: Buttons at the bottom.
- `bool scroll = true`: Whether the content scrolls.
- `bool showHudFrame = true`: Whether there is the grid, with a frame around the page.
- `bool? showBus`: Whether there is the line at the start.
- `double maxWidth = pageWidth`: The largest width of the content; `double.infinity` for the whole window.
- `AlignmentGeometry alignment = Alignment.topCenter`: Where the content is in a wider window.
- `ScrollController? scrollController`: The scroll controller of the content.

## `CyberdeckPageRoute`

Opens a page with the `Navigator`.

`CyberdeckPageRoute<T>(…)`

- `required WidgetBuilder builder`: Builds the page.
- `RouteSettings? settings`: The settings for this route.
- `bool fullscreenDialog = false`: Whether this page route is a full-screen dialog.
- `bool maintainState = true`: Whether the route should remain in memory when it is inactive.

## `CyberdeckReadout`

A value with its label, in a CyberdeckAppBar.

`CyberdeckReadout(…)`

- `required Widget label`: The label.
- `required Widget value`: The value.
- `CyberdeckTagTone tone = CyberdeckTagTone.neutral`: What it means; it decides the colour.

## `CyberdeckHazard`

Warning stripes above something dangerous.

`CyberdeckHazard(…)`

- `Color? color`: The colour of the stripes; null takes that of the style, then that of the theme's stripes, then the main colour.

## Its pieces

`CyberdeckDevice`: `desktop`, `mobile`

`CyberdeckEffects(…)`: The decorations of Cyberpunk: all of them with `full`, fewer with `quiet`, and none with `plain`.

- `CyberdeckGrid grid = CyberdeckGrid.on`: The grid behind a `CyberdeckScreen`.
- `bool frameBrackets = true`: The brackets at the corners of pages, cards, dialogs, fields and buttons with an outline.
- `bool connectors = true`: The line at the start of a `CyberdeckScreen` that connects its sections, and the diamonds on it.
- `bool hazardStripes = true`: The warning stripes on cards and dialogs.
- `bool rulerTicks = true`: The marks of a ruler along bars, titles, tabs and sliders.
- `bool sectionIndices = true`: The number of a `CyberdeckSectionHeader`.
- `bool readoutCasing = true`: The boxes around the values of a `CyberdeckStatusStrip`.
- `CyberdeckStripes stripes = CyberdeckStripes.standard`: The pattern of the warning stripes.

`CyberdeckTagTone`: `neutral`, `info`, `success`, `warning`, `danger`, `fill`

`RawNamedPalette(…)`: A palette of a design system that people can choose in an app, with a name and some colours to show in the list.

- `required String id`: What an app saves to remember the choice, such as 'harbour'.
- `required String label`: The name to show, such as 'Harbour'.
- `required List<Color> swatches`: One to four colours to show in light mode, the most important first.
- `required List<Color> darkSwatches`: The colours to show in dark mode, as many as `swatches`.
