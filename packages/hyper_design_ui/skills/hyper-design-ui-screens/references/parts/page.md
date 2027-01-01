# Page

## `HyperApp`

The whole app, with light and dark mode and toasts.

`HyperApp(…)`

- `Widget? home`: The first page.
- `Map<String, Widget Function(BuildContext)> routes = const {}`: The pages by name.
- `String? initialRoute`: The name of the first page.
- `TransitionBuilder? builder`: Builds what is around every page, inside the theme.
- `String title = ''`: The app's name for the system, such as in the list of open apps.
- `GenerateAppTitle? onGenerateTitle`: The app's name in the app's language, in place of `title`.
- `Color? color`: The app's colour for the system; null takes the blue of HyperOS.
- `HyperThemeData? theme`: The light theme; null takes `HyperThemeData.light`.
- `HyperThemeData? darkTheme`: The dark theme; null takes `HyperThemeData.dark`.
- `HyperDevice? device`: The device that the components are made for, in both themes: a computer, or a phone and a tablet.
- `Brightness? brightness`: Whether the app is light or dark; null follows the device.
- `HyperFeel? feel`: The corners, the glass and the other values of `HyperFeel` for both themes, in place of their own.
- `Locale? locale`: The language; null takes the device's.
- `Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates`: The texts of the app, before ui_core's.
- `Iterable<Locale> supportedLocales = const [Locale('en', 'US')]`: The languages the app has.
- `ScrollBehavior scrollBehavior = const HyperScrollBehavior()`: How the app's scroll views scroll.
- As in `WidgetsApp`: `navigatorKey`, `onGenerateRoute`, `onGenerateInitialRoutes`, `onUnknownRoute`, `onNavigationNotification`, `navigatorObservers`, `localeListResolutionCallback`, `localeResolutionCallback`, `showPerformanceOverlay`, `showSemanticsDebugger`, `debugShowCheckedModeBanner`, `shortcuts`, `actions`, `restorationScopeId`.

`HyperApp.router(…)`: An app whose pages a router chooses: `routerConfig`, or a `routerDelegate` with what it needs. Also takes `RouterConfig<Object>? routerConfig`, `RouteInformationProvider? routeInformationProvider`, `RouteInformationParser<Object>? routeInformationParser`, `RouterDelegate<Object>? routerDelegate`, `BackButtonDispatcher? backButtonDispatcher`. Without `navigatorKey`, `home`, `routes`, `initialRoute`, `onGenerateRoute`, `onGenerateInitialRoutes`, `onUnknownRoute`, `navigatorObservers`. Has to be true: `routerConfig != null || routerDelegate != null`.

## `HyperSliverPage`

The content below that bar: one column in the middle, with the margins of the page.

`HyperSliverPage(…)`

- `required Widget sliver`: The content of the column.
- `double maxWidth = hyperPageWidth`: The largest width of the column, without its margins.
- `EdgeInsetsGeometry? padding`: The space around it; null takes the page's margins and the space at its bottom.

## `HyperPageRoute`

Opens a page with the `Navigator`.

`HyperPageRoute<T>(…)`

- `required WidgetBuilder builder`: Builds the page.
- `RouteSettings? settings`: The settings for this route.
- `bool fullscreenDialog = false`: Whether this page route is a full-screen dialog.
- `bool allowSnapshotting = true`: Whether the route transition will prefer to animate a snapshot of the entering/exiting routes.
- `bool? requestFocus`: When the route state is updated, request focus if the current route is at the top.
- `bool maintainState = true`: Whether the route should remain in memory when it is inactive.

## `HyperPage`

A page in a router's list.

`HyperPage<T>(…)`

- `required Widget child`: The content.
- `bool canPop = true`: When false, blocks the associated route from being popped.
- `PopInvokedWithResultCallback<T> onPopInvoked`: Called after a pop on the associated route was handled.
- `String? name`: The name of the route (e.g., "/settings").
- `Object? arguments`: The arguments passed to this route.
- As in `ModalRoute`: `maintainState`.
- As in `PageRoute`: `fullscreenDialog`.
- As in `TransitionRoute`: `allowSnapshotting`.

## `HyperHost`

HyperOS in a MaterialApp or another app widget, in its builder.

`HyperHost(…)`

- `required Widget child`: The app's pages.
- `HyperThemeData? theme`: The light theme; null takes `HyperThemeData.light`.
- `HyperThemeData? darkTheme`: The dark theme; null takes `HyperThemeData.dark`.
- `HyperDevice? device`: The device that the components are made for, in both themes: a computer, or a phone and a tablet.
- `Brightness? brightness`: Whether it is light or dark; null follows the device.
- `HyperFeel? feel`: The corners, the glass and the other values of `HyperFeel` for both themes, in place of their own.
- `ScrollBehavior scrollBehavior = const HyperScrollBehavior()`: How the scroll views in it scroll.

## `HyperScene`

A page with a picture behind it; all components on it are of glass.

`HyperScene(…)`

- `required HyperBackdrop? backdrop`: What is behind the page; null for a plain one.
- `required Widget child`: The page.

## `HyperBackdrop`

The picture and the deep colour of a HyperScene.

`HyperBackdrop(…)`

- `Color? shade`: A deep colour from the picture, on which white text can be read.
- `Widget? picture`: What fills the page: an image, a gradient or a drawing of your own.

Has to be true: `shade != null || picture != null`.

## `HyperFeel`

The accent colour, the corners, the press, the shadows and the glass, for the app or for one component.

`HyperFeel(…)`

- `Color? accent`: The accent colour: what is on, what is chosen, and the main button.
- `Color? onAccent`: Text and icons on `accent`.
- `double? corners`: The corners, as a multiple of HyperOS's own: 0 is square.
- `double? smooth`: How smoothly the corners of buttons, fields and dialogs go into their sides: 1 as in HyperOS, 0 for quarter circles.
- `HyperGive? give`: What a card does when it is pressed.
- `double? press`: How much a component changes its colour when it is hovered or pressed, as a multiple of HyperOS's own; 0 for not at all.
- `double? lift`: How strong the shadows are, as a multiple of HyperOS's own; 0 for none.
- `HyperGlass? glass`: The glass of bars, menus and dialogs; `HyperGlass.off` is for none.

Has to be true: `corners == null || corners >= 0`; `smooth == null || smooth >= 0`; `press == null || press >= 0`; `lift == null || lift >= 0`.

## Its pieces

`HyperDevice`: `desktop`, `mobile`

`HyperGive`: `both`, `sink`, `tilt`, `none`

`HyperGlass(…)`: The glass of bars, menus, dialogs and round buttons above a page, and of the cards on a page with a `HyperBackdrop`.

- `Color? color`: The colour of the glass; null takes that of each component.
- `double? tint`: How much of what is behind it that colour covers: 0 is clear, and from about 2 on nothing shows through.
- `double? blur`: How strongly what is behind it is blurred.
- `double? vividness`: How strong the colours behind it are; with 0 they are grey.
- `double? rim`: How bright its thin edge is.
- `double? light`: How bright the light under a finger is.
- `double? bend`: How strongly the edge of a card bends the picture behind it; 0 for a flat edge.
- `double? bendDepth`: How wide that edge is.

Has to be true: `tint == null || tint >= 0`; `blur == null || blur >= 0`; `vividness == null || vividness >= 0`; `rim == null || rim >= 0`; `light == null || light >= 0`; `bend == null || bend >= 0`; `bendDepth == null || bendDepth >= 0`.
