# Page

## `MacOs9App`

The whole app, with light and dark mode and toasts.

`MacOs9App(…)`

- `Widget? home`: The first page.
- `Map<String, Widget Function(BuildContext)> routes = const {}`: The pages by their name.
- `String? initialRoute`: The name of the first page.
- `TransitionBuilder? builder`: Builds something around every page, inside the theme.
- `String title = ''`: The name of the app, for the system.
- `GenerateAppTitle? onGenerateTitle`: The name of the app in its language, instead of `title`.
- `Color? color`: The app's colour for the system; that of a window when null.
- `MacOs9ThemeData? theme`: The theme in light mode; `MacOs9ThemeData.light` when null.
- `MacOs9ThemeData? darkTheme`: The theme in dark mode; `theme` with `MacOs9Colors.dark` and its own accent when null.
- `Brightness? brightness`: Whether the app is light or dark; null follows the device.
- `MacOs9Device? device`: The device that the components are made for, in both themes: a computer, or a phone and a tablet.
- `Locale? locale`: The language; the device's when null.
- `Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates`: The app's own translations, used before those of ui_core.
- `Iterable<Locale> supportedLocales = const [Locale('en', 'US')]`: The languages of the app.
- `ScrollBehavior scrollBehavior = const MacOs9ScrollBehavior()`: How the scroll views in the app scroll.
- As in `WidgetsApp`: `navigatorKey`, `onGenerateRoute`, `onGenerateInitialRoutes`, `onUnknownRoute`, `onNavigationNotification`, `navigatorObservers`, `localeListResolutionCallback`, `localeResolutionCallback`, `showPerformanceOverlay`, `showSemanticsDebugger`, `debugShowCheckedModeBanner`, `shortcuts`, `actions`, `restorationScopeId`.

`MacOs9App.router(…)`: An app whose pages come from a router: give `routerConfig`, or `routerDelegate` and what it needs. Also takes `RouterConfig<Object>? routerConfig`, `RouteInformationProvider? routeInformationProvider`, `RouteInformationParser<Object>? routeInformationParser`, `RouterDelegate<Object>? routerDelegate`, `BackButtonDispatcher? backButtonDispatcher`. Without `navigatorKey`, `home`, `routes`, `initialRoute`, `onGenerateRoute`, `onGenerateInitialRoutes`, `onUnknownRoute`, `navigatorObservers`. Has to be true: `routerConfig != null || routerDelegate != null`.

## `MacOs9PageRoute`

Opens a page with the `Navigator`.

`MacOs9PageRoute<T>(…)`

- `required WidgetBuilder builder`: Builds the page.
- `RouteSettings? settings`: The settings for this route.
- `bool maintainState = true`: Whether the route should remain in memory when it is inactive.
- `bool fullscreenDialog = false`: Whether this page route is a full-screen dialog.
- `bool allowSnapshotting = true`: Whether the route transition will prefer to animate a snapshot of the entering/exiting routes.
- `bool? requestFocus`: When the route state is updated, request focus if the current route is at the top.

## `MacOs9Destination`

One of the main places of the app.

`MacOs9Destination(…)`

- `required Widget icon`: The icon, 16 pixels wide and high.
- `required String label`: The label.
- `String? badge`: A short text such as the number of new messages.
- `String? semanticLabel`: What a screen reader says; null for the `label` and the `badge`.

## `MacOs9Window`

A window that moves, collapses and changes its size.

`MacOs9Window(…)`

- `required Widget title`: The title, usually a `Text`.
- `Widget? icon`: A picture before the title, 16 pixels large.
- `Widget? info`: A line below the title that says something about the content, such as how many things there are, usually a `Text`.
- `bool? isActive`: Whether the user works in it.
- `VoidCallback? onActivate`: Called when the user presses the window while it is at the back, to bring it to the front.
- `VoidCallback? onClose`: Called when the box at the start of the title is pressed; null for no such box.
- `VoidCallback? onZoom`: Called when the user presses the box that gives the window its other size, the one that fits its content or the one it had; null for no such box.
- `String zoomLabel = 'Zoom'`: The name of that box for a screen reader.
- `bool isCollapsed = false`: Whether only its title shows.
- `ValueChanged<bool>? onCollapsedChanged`: Called when the user presses the box at the end of the title, or the title twice, to hide the content or to bring it back; null for no such box.
- `Rect? place`: Where it is, the same as in the `Positioned` round it, with the whole height also while only the title shows.
- `ValueChanged<Rect>? onPlaceChanged`: Called with the new place when the user has dragged it by its title, or by the box in its lower corner to change its size; null when it stays where it is.
- `bool isResizable = true`: Whether the user can change its size, and not only move it.
- `Size minSize = const Size(200, 140)`: How small the user can make it.
- `Rect? opensFrom`: The place of what it opens from, such as a folder, on the screen.
- `required Widget child`: The content.

Has to be true: `onPlaceChanged == null || place != null`.

## `MacOs9Icon`

An icon, drawn in whole pixels.

`MacOs9Icon(icon, …)`

- `MacOs9IconData icon`: The drawing, one of `MacOs9Icons` or your own.
- `Color? color`: Its colour; that of the text around it when null.

## `MacOs9Grid`

Turns a size in Mac OS 9's pixels into logical ones.

`MacOs9Grid(…)`

- `double pixelSize = 1`: The size of a pixel in logical pixels, before it is rounded to whole device pixels.
- `required double devicePixelRatio`: The device pixels in a logical pixel.

## Its pieces

`MacOs9Device`: `desktop`, `mobile`

`MacOs9IconData(rows, …)`: The drawing of a `MacOs9Icon`.

- `List<String> rows`: The rows, from top to bottom, all of the same length.
- `bool matchTextDirection = false`: Whether it is the other way round where the text runs from right to left, as an arrow is.
