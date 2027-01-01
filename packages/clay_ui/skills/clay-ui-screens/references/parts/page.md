# Page

## `ClayApp`

The app itself: theme, dark theme, ground, toasts, page motion.

`ClayApp(…)`

- `Map<String, Widget Function(BuildContext)> routes = const <String, WidgetBuilder>{}`: The named pages.
- `TransitionBuilder? builder`: Builds what goes between Claymorphism and the pages, such as a provider or a banner.
- `String? title`: The title.
- `Color? color`: The app's colour in the platform's app switcher; null uses the accent colour of light mode.
- `ClayThemeData? theme`: The theme in light mode; null uses the `palette`.
- `ClayThemeData? darkTheme`: The theme in dark mode; null uses the `palette`.
- `RawNamedPalette? palette`: The palette of the themes you don't give; null uses `ClayThemeData.defaultPalette`.
- `Brightness? brightness`: Light or dark; null follows the platform.
- `ClayDensity? density`: How much space the controls take, in light and dark mode; null uses the themes'.
- `ClayDevice? device`: The device that the components are made for, in both themes: a computer, or a phone and a tablet.
- `Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates`: Your own localizations.
- `LocaleResolutionCallback? localeResolutionCallback`: Picks the language from the first language of the device.
- `Iterable<Locale> supportedLocales = const <Locale>[Locale('en', 'US')]`: The languages of the app.
- `bool showPerformanceOverlay = false`: Whether Flutter's performance overlay shows.
- `bool showSemanticsDebugger = false`: Whether to show what a screen reader reads, over the app.
- `Map<Type, Action<Intent>>? actions`: The actions.
- `ScrollBehavior? scrollBehavior`: How the app's scroll views scroll; null uses `ClayScrollBehavior`.
- As in `WidgetsApp`: `navigatorKey`, `home`, `initialRoute`, `onGenerateRoute`, `onGenerateInitialRoutes`, `onUnknownRoute`, `onNavigationNotification`, `navigatorObservers`, `onGenerateTitle`, `locale`, `localeListResolutionCallback`, `debugShowCheckedModeBanner`, `shortcuts`, `restorationScopeId`.

`ClayApp.router(…)`: An app whose pages come from a `Router`, with a `routerConfig` or a `routerDelegate`. Also takes `RouteInformationProvider? routeInformationProvider`, `RouteInformationParser<Object>? routeInformationParser`, `RouterDelegate<Object>? routerDelegate`, `BackButtonDispatcher? backButtonDispatcher`, `RouterConfig<Object>? routerConfig`. Without `navigatorKey`, `home`, `routes`, `initialRoute`, `onGenerateRoute`, `onGenerateInitialRoutes`, `onUnknownRoute`, `navigatorObservers`. Has to be true: `routerDelegate != null || routerConfig != null`.

## `ClayScreen`

Every page: its bar, its scrolling body, its footer with the coral key.

`ClayScreen(…)`

- `required Widget body`: The page's content.
- `Widget? topBar`: The bar at the top, usually a `ClayTopBar`.
- `Widget? footer`: The main button of the page, usually a `ClayButton.filled`.
- `bool scroll = true`: Whether the page scrolls.
- `bool fullBleed = false`: Whether `body` fills the width, without the margins of the page.
- `ScrollController? scrollController`: The scroll controller of the page.
- `double? maxWidth`: The largest width of the content; null uses `ClayMetrics.pageWidth`.

Has to be true: `maxWidth == null || maxWidth > 0`.

## `ClayPageRoute`

Pushes a page.

`ClayPageRoute<T>(…)`

- `required WidgetBuilder builder`: Builds the page.
- `RouteSettings? settings`: The settings for this route.
- `bool fullscreenDialog = false`: Whether this page route is a full-screen dialog.

## `ClayIconTile`

An icon on a small piece of coloured clay.

`ClayIconTile(…)`

- `required Widget child`: The icon.
- `ClayTint? tint`: The pastel colour of the circle.
- `Color? color`: A colour of your own in place of `tint`.
- `double size = 36`: The width and height.

## Its pieces

`ClayDevice`: `desktop`, `mobile`

`ClayTint`: `peach`, `butter`, `mint`, `sky`, `lilac`, `rose`

`RawNamedPalette(…)`: A palette of a design system that people can choose in an app, with a name and some colours to show in the list.

- `required String id`: What an app saves to remember the choice, such as 'harbour'.
- `required String label`: The name to show, such as 'Harbour'.
- `required List<Color> swatches`: One to four colours to show in light mode, the most important first.
- `required List<Color> darkSwatches`: The colours to show in dark mode, as many as `swatches`.
