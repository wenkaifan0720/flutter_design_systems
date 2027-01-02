# Page

## `Win95App`

The whole app, with light and dark mode and toasts.

`Win95App(…)`

- `Widget? home`: The first page.
- `Map<String, Widget Function(BuildContext)> routes = const {}`: The pages by their name.
- `String? initialRoute`: The name of the first page.
- `TransitionBuilder? builder`: Builds something around every page, inside the theme.
- `String title = ''`: The name of the app, for the system.
- `GenerateAppTitle? onGenerateTitle`: The name of the app in its language, instead of `title`.
- `Color? color`: The app's colour for the system; that of a window when null.
- `Win95ThemeData? theme`: The theme in light mode; `Win95ThemeData.light` when null.
- `Win95ThemeData? darkTheme`: The theme in dark mode; `theme` with `Win95Colors.dark` when null.
- `Brightness? brightness`: Whether the app is light or dark; null follows the device.
- `Win95Device? device`: The device that the components are made for, in both themes: a computer, or a phone and a tablet.
- `Locale? locale`: The language; the device's when null.
- `Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates`: The app's own translations, used before those of ui_core.
- `Iterable<Locale> supportedLocales = const [Locale('en', 'US')]`: The languages of the app.
- `ScrollBehavior scrollBehavior = const Win95ScrollBehavior()`: How the scroll views in the app scroll.
- As in `WidgetsApp`: `navigatorKey`, `onGenerateRoute`, `onGenerateInitialRoutes`, `onUnknownRoute`, `onNavigationNotification`, `navigatorObservers`, `localeListResolutionCallback`, `localeResolutionCallback`, `showPerformanceOverlay`, `showSemanticsDebugger`, `debugShowCheckedModeBanner`, `shortcuts`, `actions`, `restorationScopeId`.

`Win95App.router(…)`: An app whose pages come from a router: give `routerConfig`, or `routerDelegate` and what it needs. Also takes `RouterConfig<Object>? routerConfig`, `RouteInformationProvider? routeInformationProvider`, `RouteInformationParser<Object>? routeInformationParser`, `RouterDelegate<Object>? routerDelegate`, `BackButtonDispatcher? backButtonDispatcher`. Without `navigatorKey`, `home`, `routes`, `initialRoute`, `onGenerateRoute`, `onGenerateInitialRoutes`, `onUnknownRoute`, `navigatorObservers`. Has to be true: `routerConfig != null || routerDelegate != null`.

## `Win95Host`

Brings the theme and the toasts into an app that stays a `MaterialApp`.

`Win95Host(…)`

- `required Widget child`: The app's pages.
- `Win95ThemeData? theme`: The theme in light mode; `Win95ThemeData.light` when null.
- `Win95ThemeData? darkTheme`: The theme in dark mode; `theme` with `Win95Colors.dark` when null.
- `Brightness? brightness`: Whether it is light or dark; null follows the device.
- `Win95Device? device`: The device that the components are made for, in both themes.
- `ScrollBehavior scrollBehavior = const Win95ScrollBehavior()`: How the scroll views in the app scroll.

## `Win95PageRoute`

Opens a page with the `Navigator`.

`Win95PageRoute<T>(…)`

- `required WidgetBuilder builder`: Builds the page.
- `RouteSettings? settings`: The settings for this route.
- `bool maintainState = true`: Whether the route should remain in memory when it is inactive.
- `bool fullscreenDialog = false`: Whether this page route is a full-screen dialog.
- `bool allowSnapshotting = true`: Whether the route transition will prefer to animate a snapshot of the entering/exiting routes.
- `bool? requestFocus`: When the route state is updated, request focus if the current route is at the top.

## `Win95Destination`

One of the main places of the app.

`Win95Destination(…)`

- `required Widget icon`: The icon, 16 pixels wide and high.
- `required String label`: The label.
- `String? badge`: A short text such as the number of new messages.
- `String? semanticLabel`: What a screen reader says; null for the `label` and the `badge`.

## `Win95Window`

A window that moves and changes its size.

`Win95Window(…)`

- `required Widget title`: The title, usually a `Text`.
- `Widget? icon`: A picture before the title, 16 pixels large.
- `List<Win95TitleButton> buttons = const []`: The buttons at the end of the title bar, in the order minimize, maximize, close.
- `bool? isActive`: Whether the user works in it.
- `Rect? place`: Where it is, the same as in the `Positioned` round it.
- `ValueChanged<Rect>? onPlaceChanged`: Called with the new place when the user has dragged it by its title bar, or by an edge or a corner to change its size; null when it stays where it is, as while it is maximized.
- `bool isResizable = true`: Whether the user can change its size, and not only move it.
- `Size minSize = const Size(160, 120)`: The smallest size that the user can give it, in pixels as large as those of the letters (see `Win95Grid`).
- `Widget? menuBar`: The menus, usually a `Win95MenuBar`.
- `Widget? toolbar`: The commands below the menus, usually a `Win95Toolbar`.
- `Widget? statusBar`: The line at the bottom, usually a `Win95StatusBar`.
- `required Widget child`: The content.

Has to be true: `onPlaceChanged == null || place != null`.

## `Win95StatusBar`

The line at the foot of a window, in panes.

`Win95StatusBar(…)`

- `required List<Win95StatusPane> panes`: Its panes, in order.
- `bool? hasSizeGrip`: Whether its end shows that the window can be made larger there.

## `Win95Icon`

An icon in one colour, drawn in whole pixels.

`Win95Icon(icon, …)`

- `Win95IconData icon`: The drawing, one of `Win95Icons` or your own.
- `Color? color`: Its colour; that of the text when null.

## `Win95Picture`

A picture in several colours, drawn in whole pixels.

`Win95Picture(picture, …)`

- `Win95PictureData picture`: The drawing, one of `Win95Pictures` or your own.
- `String? semanticLabel`: What a screen reader says for it; null when the text beside it says it.

## `Win95Grid`

Turns a size in Windows 95's pixels into logical ones.

`Win95Grid(…)`

- `double pixelSize = 1`: The size of a pixel in logical pixels, before it is rounded to whole device pixels.
- `required double devicePixelRatio`: The device pixels in a logical pixel.

## Its pieces

`Win95Device`: `desktop`, `mobile`

`Win95IconData(rows, …)`: The drawing of a `Win95Icon`.

- `List<String> rows`: The rows, from top to bottom, all of the same length.
- `bool matchTextDirection = false`: Whether it is the other way round where the text runs from right to left, as an arrow is.

`Win95PictureData(rows, …)`: The drawing of a `Win95Picture`.

- `List<String> rows`: The rows, from top to bottom, all of the same length.
- `Map<String, Color> colors = const {}`: The colours of letters.
- `bool matchTextDirection = false`: Whether it is the other way round where the text runs from right to left.

`Win95StatusPane(child, …)`: A part of a `Win95StatusBar`.

- `Widget child`: What it says, usually a short `Text`.
- `double? width`: Its width, in pixels as large as those of the letters (see `Win95Grid`); null shares what the others leave.

`Win95TitleButton.minimize(…)`: A small button at the end of the title bar of a `Win95Window` or a `Win95Dialog`.

- `required VoidCallback? onPressed`: Called when it is pressed; null disables it.
- `String? semanticLabel`: The name for a screen reader; null is "Close", "Minimize" and so on.

`Win95TitleButton.maximize(…)`: Makes the window as large as the screen.

`Win95TitleButton.restore(…)`: Gives a maximized window the size it had.

`Win95TitleButton.help(…)`: Explains what is in the window.

`Win95TitleButton.close(…)`: Closes the window.
