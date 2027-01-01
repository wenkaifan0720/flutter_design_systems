# Page

## `ApplianceApp`

The app itself: theme, dark theme, housing, toasts, page motion.

`ApplianceApp(…)`

- `Map<String, Widget Function(BuildContext)> routes = const <String, WidgetBuilder>{}`: The named routes, each with Appliance's page transition.
- `TransitionBuilder? builder`: Builds what stands over the navigator.
- `String? title`: The title.
- `Color? color`: The app's colour in the task switcher; null uses the accent colour.
- `ApplianceThemeData? theme`: The theme in light mode; null makes it from `palette`.
- `ApplianceThemeData? darkTheme`: The theme in dark mode; null makes it from `palette`.
- `RawNamedPalette? palette`: The colours of the app, for both modes, where `theme` or `darkTheme` is null; null uses `ApplianceThemeData.defaultPalette`.
- `Brightness? brightness`: Light or dark; null follows the platform.
- `RawDensity? density`: How close the controls are, in both modes; null keeps that of the theme.
- `ApplianceDevice? device`: The device that the components are made for, in both themes: a computer, or a phone and a tablet.
- `Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates`: The app's own delegates.
- `LocaleResolutionCallback? localeResolutionCallback`: Picks the app's language from the first one of the device, as `WidgetsApp.localeResolutionCallback`.
- `Iterable<Locale> supportedLocales = const <Locale>[Locale('en', 'US')]`: The languages of the app.
- `bool showPerformanceOverlay = false`: Whether Flutter's performance overlay shows, as `WidgetsApp.showPerformanceOverlay`.
- `bool showSemanticsDebugger = false`: Whether the app shows what a screen reader gets, as `WidgetsApp.showSemanticsDebugger`.
- `Map<Type, Action<Intent>>? actions`: The actions.
- `ScrollBehavior? scrollBehavior`: How the app's pages scroll; null uses `ApplianceScrollBehavior`.
- As in `WidgetsApp`: `navigatorKey`, `home`, `initialRoute`, `onGenerateRoute`, `onGenerateInitialRoutes`, `onUnknownRoute`, `onNavigationNotification`, `navigatorObservers`, `onGenerateTitle`, `locale`, `localeListResolutionCallback`, `debugShowCheckedModeBanner`, `shortcuts`, `restorationScopeId`.

`ApplianceApp.router(…)`: An app with a `Router`, as of go_router. Also takes `RouteInformationProvider? routeInformationProvider`, `RouteInformationParser<Object>? routeInformationParser`, `RouterDelegate<Object>? routerDelegate`, `BackButtonDispatcher? backButtonDispatcher`, `RouterConfig<Object>? routerConfig`. Without `navigatorKey`, `home`, `routes`, `initialRoute`, `onGenerateRoute`, `onGenerateInitialRoutes`, `onUnknownRoute`, `navigatorObservers`. Has to be true: `routerDelegate != null || routerConfig != null`.

## `ApplianceScreen`

Every page: its bar, its scrolling body, its footer with the main key.

`ApplianceScreen(…)`

- `required Widget body`: The content.
- `Widget? topBar`: The bar at the top, as an `ApplianceAppBar`.
- `Widget? footer`: A widget that stays at the bottom, as a total with a button.
- `bool scroll = true`: Whether the content scrolls.
- `bool fullBleed = false`: Whether the content takes the whole width, without space at the sides.
- `double maxWidth`: The largest width of the content, 1200 by default.
- `ScrollController? scrollController`: The controller for scrolling the content.

## `AppliancePageRoute`

Pushes a page.

`AppliancePageRoute<T>(…)`

- `required WidgetBuilder builder`: Builds the page.
- `RouteSettings? settings`: The settings for this route.
- `bool fullscreenDialog = false`: Whether this page route is a full-screen dialog.

## `ApplianceHost`

Round every page of an app that stands on another app widget.

`ApplianceHost(…)`

- `required Widget child`: The app.
- `RawNamedPalette? palette`: The colours of the app, for both modes; null uses `ApplianceThemeData.defaultPalette`.
- `ApplianceThemeData? light`: The theme in light mode; null makes it from `palette`.
- `ApplianceThemeData? dark`: The theme in dark mode; null makes it from `palette`.
- `Brightness? brightness`: Light or dark; null follows the platform.
- `RawDensity? density`: How close the controls are, in both modes; null keeps that of the theme, which follows the platform.
- `ApplianceDevice? device`: The device that the components are made for, in both themes: a computer, or a phone and a tablet.

## Its pieces

`ApplianceDevice`: `desktop`, `mobile`

`RawDensity(…)`: How compact controls are, as Material's `VisualDensity`: `vertical` steps change their height and `horizontal` steps their padding.

- `double horizontal = 0`: How many `paddingStep`s are added to the padding at each side; negative takes them away.
- `double vertical = 0`: How many `heightStep`s are added to the height; negative takes them away.
- `double heightStep = 4`: How much one `vertical` step adds to the height.
- `double paddingStep = 2`: How much one `horizontal` step adds to the padding at each side.

Has to be true: `heightStep >= 0 && paddingStep >= 0`.

`RawNamedPalette(…)`: A palette of a design system that people can choose in an app, with a name and some colours to show in the list.

- `required String id`: What an app saves to remember the choice, such as 'harbour'.
- `required String label`: The name to show, such as 'Harbour'.
- `required List<Color> swatches`: One to four colours to show in light mode, the most important first.
- `required List<Color> darkSwatches`: The colours to show in dark mode, as many as `swatches`.
