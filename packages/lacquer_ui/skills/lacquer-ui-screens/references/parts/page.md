# Page

## `LacquerApp`

The app itself: theme, dark theme, ground, toasts, page motion.

`LacquerApp(…)`

- `GlobalKey<NavigatorState>? navigatorKey`: The key of the app's navigator.
- `Widget? home`: The first page.
- `Map<String, Widget Function(BuildContext)> routes = const <String, WidgetBuilder>{}`: The pages by their name.
- `String? initialRoute`: The name of the first page to show.
- `RouteFactory? onGenerateRoute`: Builds a route that isn't in `routes`.
- `InitialRouteListFactory? onGenerateInitialRoutes`: Builds the first routes from `initialRoute`.
- `RouteFactory? onUnknownRoute`: Builds the route for a name that nothing else knows.
- `List<NavigatorObserver> navigatorObservers = const <NavigatorObserver>[]`: What is told about every change of page.
- `TransitionBuilder? builder`: Builds something around every page, inside the theme.
- `String? title`: The name of the app for the task switcher and the browser's tab.
- `GenerateAppTitle? onGenerateTitle`: The name of the app in its language, in place of `title`.
- `Color? color`: The colour of the app in the task switcher; `LacquerColors.lacquer` when null.
- `LacquerThemeData? theme`: The light theme; null makes it from `palette`.
- `LacquerThemeData? darkTheme`: The dark theme; null makes it from `palette`.
- `RawNamedPalette? palette`: The colours for a theme that is null; `LacquerThemeData.defaultPalette` when null.
- `Brightness? brightness`: Light or dark; when null, as on the device.
- `LacquerOrnament ornament = LacquerOrnament.full`: The decoration of a theme that is made from `palette`.
- `Locale? locale`: The language; null follows the device.
- `Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates`: The app's own translations, used before those of ui_core.
- `Iterable<Locale> supportedLocales = const <Locale>[Locale('en', 'US')]`: The languages of the app; the first is used when the device's isn't among them.
- `bool showPerformanceOverlay = false`: Whether to show Flutter's performance overlay.
- `bool showSemanticsDebugger = false`: Whether to show what a screen reader reads.
- `bool debugShowCheckedModeBanner = true`: Whether to show the banner of a debug build.
- `String? restorationScopeId`: The id under which the state of the app is restored; null restores nothing.
- `ScrollBehavior? scrollBehavior`: How the scroll views in the app scroll; null uses Art Deco's own behaviour.
- As in `WidgetsApp`: `onNavigationNotification`, `localeListResolutionCallback`, `localeResolutionCallback`, `shortcuts`, `actions`.

`LacquerApp.router(…)`: An app with a router, such as go_router: `routerConfig`, or `routerDelegate` with its parser and provider. Also takes `RouteInformationProvider? routeInformationProvider`, `RouteInformationParser<Object>? routeInformationParser`, `RouterDelegate<Object>? routerDelegate`, `BackButtonDispatcher? backButtonDispatcher`, `RouterConfig<Object>? routerConfig`. Without `navigatorKey`, `home`, `routes`, `initialRoute`, `onGenerateRoute`, `onGenerateInitialRoutes`, `onUnknownRoute`, `navigatorObservers`. Has to be true: `routerDelegate != null || routerConfig != null`.

## `LacquerScreen`

Every page: its bar, its scrolling body, its footer.

`LacquerScreen(…)`

- `required Widget body`: The content.
- `Widget? topBar`: The bar at the top, such as a `LacquerAppBar`.
- `Widget? footer`: What stays at the bottom, such as the main button of the page.
- `bool scroll = true`: Whether the page scrolls.
- `bool fullBleed = false`: Whether `body` fills the width, without the margins.
- `double maxWidth = pageWidth`: The largest width of the content; `pageWidth` unless you set it.
- `AlignmentGeometry alignment = Alignment.topCenter`: Where the content is in a window that is wider than it.
- `ScrollController? scrollController`: The controller for scrolling the content.

## `LacquerPageRoute`

Pushes a page.

`LacquerPageRoute<T>(…)`

- `required WidgetBuilder builder`: Builds the page.
- `RouteSettings? settings`: The settings for this route.
- `bool fullscreenDialog = false`: Whether this page route is a full-screen dialog.
- `bool maintainState = true`: Whether the route should remain in memory when it is inactive.

## `LacquerDescription`

One line of a LacquerDescriptionList.

`LacquerDescription(term, description)`

- `Widget term`: What is described.
- `Widget description`: What it is.

## `LacquerFan`

A brass fan over an empty page.

`LacquerFan(…)`

- `double width = 72`: Its width.
- `Color? color`: Its colour; null uses the theme's metal colour.
- `double opacity = 1`: Its opacity, from 0 to 1.

## Its pieces

`LacquerOrnament(…)`: How much decoration the theme has: `full`, `quiet` or `plain`, or each kind set by itself.

- `LacquerFrame frame = LacquerFrame.ribbed`: The frame of cards, dialogs and sheets, and the one below an app bar.
- `LacquerTrim trim = LacquerTrim.restrained`: The details on the border of small components.
- `LacquerRule rule = LacquerRule.speedLines`: What follows the title of a section.
- `double polish = 1`: How much a component shines when pressed: 1 is Art Deco's own, more is brighter, and at 0 it only gets darker.
- `LacquerGrain grain = LacquerGrain.ebonyGaluchat`: The material of a switch.
- `LacquerInlay inlay = LacquerInlay.brass`: The metal of lines, frames and details.
- `LacquerStep step = LacquerStep.setback`: How the corners of cards, dialogs and sheets are cut.
- `LacquerPitch pitch = LacquerPitch.open`: How close together the pattern of `frame` is.
- `LacquerMount mount = LacquerMount.none`: The metal piece at each corner of a card, a dialog or a sheet.
- `LacquerStructure structure = LacquerStructure.standard`: Whether the inner line of a frame is whole or open in the middle.

`RawNamedPalette(…)`: A palette of a design system that people can choose in an app, with a name and some colours to show in the list.

- `required String id`: What an app saves to remember the choice, such as 'harbour'.
- `required String label`: The name to show, such as 'Harbour'.
- `required List<Color> swatches`: One to four colours to show in light mode, the most important first.
- `required List<Color> darkSwatches`: The colours to show in dark mode, as many as `swatches`.
