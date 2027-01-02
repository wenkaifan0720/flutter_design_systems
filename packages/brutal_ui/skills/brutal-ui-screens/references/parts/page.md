# Page

## `BrutalApp`

The app itself: theme, dark theme, paper, toasts, page motion.

`BrutalApp(…)`

- `Map<String, Widget Function(BuildContext)> routes = const <String, WidgetBuilder>{}`: The pages of the app by their names.
- `TransitionBuilder? builder`: Builds something around all pages, below the theme and the toasts.
- `String? title`: The title.
- `Color? color`: The colour of the app in the list of open apps; null uses the accent colour of light mode.
- `BrutalThemeData? theme`: The theme for light mode; null uses `palette`.
- `BrutalThemeData? darkTheme`: The theme for dark mode; null uses `palette`.
- `RawNamedPalette? palette`: The colours when `theme` or `darkTheme` is null; null uses Brutalism's own.
- `Brightness? brightness`: Light or dark; null follows the device.
- `BrutalDensity? density`: How close the controls are, for both themes; null keeps that of each theme.
- `BrutalDevice? device`: The device that the components are made for, in both themes: a computer, or a phone and a tablet.
- `Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates`: Your own delegates, which come before Brutalism's.
- `LocaleResolutionCallback? localeResolutionCallback`: Chooses the language from the first one of the device when `localeListResolutionCallback` is null or chooses none, as `WidgetsApp.localeResolutionCallback`.
- `Iterable<Locale> supportedLocales = const <Locale>[Locale('en', 'US')]`: The languages of the app.
- `bool showPerformanceOverlay = false`: Whether Flutter's performance graphs are shown over the app, as with `WidgetsApp.showPerformanceOverlay`.
- `bool showSemanticsDebugger = false`: Whether the app shows what a screen reader gets instead of itself, as with `WidgetsApp.showSemanticsDebugger`.
- `Map<Type, Action<Intent>>? actions`: The actions.
- `ScrollBehavior? scrollBehavior`: How scroll views look and scroll; null uses `BrutalScrollBehavior`.
- As in `WidgetsApp`: `navigatorKey`, `home`, `initialRoute`, `onGenerateRoute`, `onGenerateInitialRoutes`, `onUnknownRoute`, `onNavigationNotification`, `navigatorObservers`, `onGenerateTitle`, `locale`, `localeListResolutionCallback`, `debugShowCheckedModeBanner`, `shortcuts`, `restorationScopeId`.

`BrutalApp.router(…)`: An app with a `Router`, as from go_router: with a `routerConfig`, or a `routerDelegate` and what belongs to it. Also takes `RouteInformationProvider? routeInformationProvider`, `RouteInformationParser<Object>? routeInformationParser`, `RouterDelegate<Object>? routerDelegate`, `BackButtonDispatcher? backButtonDispatcher`, `RouterConfig<Object>? routerConfig`. Without `navigatorKey`, `home`, `routes`, `initialRoute`, `onGenerateRoute`, `onGenerateInitialRoutes`, `onUnknownRoute`, `navigatorObservers`. Has to be true: `routerDelegate != null || routerConfig != null`.

## `BrutalScreen`

Every page: its bar, its scrolling body, its footer with the main act.

`BrutalScreen(…)`

- `required Widget body`: The content.
- `Widget? topBar`: The bar at the top, usually a `BrutalAppBar`; null for none.
- `Widget? footer`: What stays at the bottom below a line, such as the page's main button.
- `bool scroll = true`: Whether the page scrolls.
- `bool fullBleed = false`: Whether `body` goes from side to side without space.
- `ScrollController? scrollController`: The page's scroll controller.

## `BrutalPageRoute`

Pushes a page.

`BrutalPageRoute<T>(…)`

- `required WidgetBuilder builder`: Builds the page.
- `RouteSettings? settings`: The settings for this route.
- `bool fullscreenDialog = false`: Whether this page route is a full-screen dialog.

## `BrutalBrand`

The app's name over its places.

`BrutalBrand(name)`

- `String name`: The name.

## `BrutalAppBarAction`

A cell with an icon at the end of a BrutalAppBar.

`BrutalAppBarAction(…)`

- `required Widget icon`: The icon.
- `required String semanticLabel`: The name for a screen reader.
- `required VoidCallback? onPressed`: Called on a tap; null disables the button.

## `BrutalShellAction`

The app's one act beside its places.

`BrutalShellAction(…)`

- `required Widget icon`: The icon.
- `required void Function(BuildContext) onPressed`: Called on a tap, with a context below the navigator of the app.
- `String? tooltip`: What the button does, such as "New book", for its tooltip and a screen reader; null uses `BrutalLocalizations.newActionTooltip`.
- `bool accent = true`: Whether the button has the accent colour; else it is white.

## Its pieces

`BrutalDevice`: `desktop`, `mobile`

`RawNamedPalette(…)`: A palette of a design system that people can choose in an app, with a name and some colours to show in the list.

- `required String id`: What an app saves to remember the choice, such as 'harbour'.
- `required String label`: The name to show, such as 'Harbour'.
- `required List<Color> swatches`: One to four colours to show in light mode, the most important first.
- `required List<Color> darkSwatches`: The colours to show in dark mode, as many as `swatches`.
