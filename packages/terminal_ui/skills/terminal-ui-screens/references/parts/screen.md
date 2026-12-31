# Screen

## `TermApp`

The app itself: light and dark theme, page transitions, toasts.

`TermApp(…)`

- `GlobalKey<NavigatorState>? navigatorKey`: The key of the app's navigator.
- `Widget? home`: The first page.
- `Map<String, Widget Function(BuildContext)> routes = const <String, WidgetBuilder>{}`: The pages by name.
- `String? initialRoute`: The name of the first page to show.
- `RouteFactory? onGenerateRoute`: Builds a route that isn't in `routes`.
- `InitialRouteListFactory? onGenerateInitialRoutes`: Builds the first routes from `initialRoute`.
- `RouteFactory? onUnknownRoute`: Builds the route for a name that nothing else knows.
- `List<NavigatorObserver> navigatorObservers = const <NavigatorObserver>[]`: What is told about every change of page.
- `TransitionBuilder? builder`: Builds what goes around all pages, such as a provider; it can read the theme.
- `String? title`: The name of the app for the task switcher and the browser's tab.
- `GenerateAppTitle? onGenerateTitle`: The name of the app in its language, in place of `title`.
- `Color? color`: The app's colour in the task switcher; null takes the theme's accent colour.
- `TermThemeData? theme`: The light theme; null makes it from `palette`.
- `TermThemeData? darkTheme`: The dark theme; null makes it from `palette`.
- `RawNamedPalette? palette`: The palette of the themes you don't give; null takes Terminal's own.
- `Brightness? brightness`: Whether the app is light or dark; null follows the device.
- `Locale? locale`: The language; null follows the device.
- `Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates`: The texts of the app and of other packages.
- `Iterable<Locale> supportedLocales = const <Locale>[Locale('en', 'US')]`: The languages of the app; the first is used when the device's isn't among them.
- `bool showPerformanceOverlay = false`: Whether to show Flutter's performance overlay.
- `bool showSemanticsDebugger = false`: Whether to show what a screen reader reads.
- `bool debugShowCheckedModeBanner = true`: Whether to show the banner of a debug build.
- `String? restorationScopeId`: The id under which the state of the app is restored; null restores nothing.
- `ScrollBehavior? scrollBehavior`: How the app scrolls; null takes Terminal's behaviour, with its own scroll bar on a desktop.
- As in `WidgetsApp`: `onNavigationNotification`, `localeListResolutionCallback`, `localeResolutionCallback`, `shortcuts`, `actions`.

`TermApp.router(…)`: An app with a router, such as go_router: `routerConfig`, or `routerDelegate` with its parser and provider. Also takes `RouteInformationProvider? routeInformationProvider`, `RouteInformationParser<Object>? routeInformationParser`, `RouterDelegate<Object>? routerDelegate`, `BackButtonDispatcher? backButtonDispatcher`, `RouterConfig<Object>? routerConfig`. Without `navigatorKey`, `home`, `routes`, `initialRoute`, `onGenerateRoute`, `onGenerateInitialRoutes`, `onUnknownRoute`, `navigatorObservers`. Has to be true: `routerDelegate != null || routerConfig != null`.

## `TermScreen`

Every page: its top bar and its scrolling body.

`TermScreen(…)`

- `required Widget title`: The title.
- `Widget? subtitle`: A second text after the title, such as a path.
- `Widget? leading`: What is before the title; null shows a back button where one can go back.
- `bool automaticallyImplyLeading = true`: Whether there is a back button where one can go back.
- `List<Widget> actions = const []`: The buttons at the end of the top bar.
- `int? maxCols`: The greatest width of the page's content, in cells; null takes the whole width.
- `AlignmentGeometry alignment = Alignment.topCenter`: Where the content is on a wider window, for a page with `maxCols`.
- `required Widget body`: The content.

## `TermPageRoute`

Pushes a page.

`TermPageRoute<T>(…)`

- `required WidgetBuilder builder`: Builds the page.
- `RouteSettings? settings`: The settings for this route.
- `bool maintainState = true`: Whether the route should remain in memory when it is inactive.
- `bool fullscreenDialog = false`: Whether this page route is a full-screen dialog.

## `TermNavigationDestination`

A page of the app in a TermScaffold, with its shortcut.

`TermNavigationDestination(…)`

- `required Widget label`: Its label.
- `Widget? glyph`: Its icon in a side bar or a rail; null shows the first letter in a rail.
- `SingleActivator? shortcut`: A shortcut that is shown beside it.
- `String? badge`: A short text after the label, such as a number.
- `String? semanticLabel`: The name for a screen reader; null reads the `label`.

## `TermStatusLine`

The line at the bottom: what is going on, and the shortcuts.

`TermStatusLine(…)`

- `Widget? mode`: A short text on the accent colour at its start, such as the name of the page.
- `List<TermStatusSegment> segments = const []`: What is going on, such as the project and the branch.
- `List<({String keys, String label})> keys = const []`: The shortcuts and what they do, at its end.

## `TermStatusSegment`

A text in the status line.

`TermStatusSegment(text, …)`

- `String text`: Its text.
- `Color? color`: Its colour; null takes that of secondary text.
- `String? semanticLabel`: The name for a screen reader; null reads the `text`.

## `TermGrid`

The size of a cell, for all widths and heights.

`TermGrid(…)`

- `double fontSize = 15`: The font size of all text.
- `double lineHeight = 24`: The height of a line.

Has to be true: `fontSize > 0`.

## Its pieces

`RawNamedPalette(…)`: A palette of a design system that people can choose in an app, with a name and some colours to show in the list.

- `required String id`: What an app saves to remember the choice, such as 'harbour'.
- `required String label`: The name to show, such as 'Harbour'.
- `required List<Color> swatches`: One to four colours to show in light mode, the most important first.
- `required List<Color> darkSwatches`: The colours to show in dark mode, as many as `swatches`.

`TermFont(…)`: A monospace font and the width of its characters.

- `required String family`: The name of the font family in the app.
- `required double advance`: The width of a character, as a share of the font size.
- `String? package`: The package that has the font; null for one of the app's own.
- `List<String> fallback = const []`: The font families for characters it doesn't have.

Has to be true: `advance > 0`.
