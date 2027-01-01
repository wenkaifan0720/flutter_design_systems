# Page

## `Fluent2App`

The app itself: light, dark, density, toasts, page motion.

`Fluent2App(…)`

- `GlobalKey<NavigatorState>? navigatorKey`: The key of the navigator, as `WidgetsApp.navigatorKey`.
- `Widget? home`: The first page, as `WidgetsApp.home`.
- `Map<String, Widget Function(BuildContext)> routes = const <String, WidgetBuilder>{}`: The named pages, as `WidgetsApp.routes`.
- `String? initialRoute`: The name of the first page, as `WidgetsApp.initialRoute`.
- `RouteFactory? onGenerateRoute`: Makes a route that isn't in `routes`, as `WidgetsApp.onGenerateRoute`.
- `InitialRouteListFactory? onGenerateInitialRoutes`: Makes the first routes, as `WidgetsApp.onGenerateInitialRoutes`.
- `RouteFactory? onUnknownRoute`: Makes the route for an unknown name, as `WidgetsApp.onUnknownRoute`.
- `NotificationListenerCallback<NavigationNotification>? onNavigationNotification`: Called with the navigator's notifications, as `WidgetsApp.onNavigationNotification`.
- `List<NavigatorObserver> navigatorObservers = const <NavigatorObserver>[]`: The observers of the navigator, as `WidgetsApp.navigatorObservers`.
- `TransitionBuilder? builder`: Puts a widget around the navigator, as `WidgetsApp.builder`.
- `String title = ''`: The name of the app for the system, as `WidgetsApp.title`.
- `GenerateAppTitle? onGenerateTitle`: Returns the name in the app's language, as `WidgetsApp.onGenerateTitle`.
- `Color? color`: The colour of the app for the system; the theme's brand colour when null.
- `Fluent2ThemeData? light`: The theme in light mode; Fluent's own when null.
- `Fluent2ThemeData? dark`: The theme in dark mode; Fluent's own when null.
- `Brightness? brightness`: Light or dark mode; the system's setting when null.
- `TargetPlatform? platform`: The platform whose behaviour to follow; the device's when null.
- `Fluent2Density? density`: How compact the controls are; when null, each theme's own.
- `Fluent2Device? device`: The design for the web, for Windows or for phones; when null, each theme's own.
- `Fluent2ThemeData Function(Fluent2ThemeData)? customize`: Changes both themes.
- `Locale? locale`: The language, as `WidgetsApp.locale`; the device's when null.
- `Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates`: The translations of the app, as `WidgetsApp.localizationsDelegates`.
- `LocaleListResolutionCallback? localeListResolutionCallback`: Chooses the language from the device's list, as `WidgetsApp.localeListResolutionCallback`.
- `LocaleResolutionCallback? localeResolutionCallback`: Chooses the language, as `WidgetsApp.localeResolutionCallback`.
- `Iterable<Locale> supportedLocales = const <Locale>[Locale('en', 'US')]`: The languages of the app, as `WidgetsApp.supportedLocales`.
- `Map<ShortcutActivator, Intent>? shortcuts`: The keyboard shortcuts, as `WidgetsApp.shortcuts`.
- `Map<Type, Action<Intent>>? actions`: The actions, as `WidgetsApp.actions`.
- `ScrollBehavior? scrollBehavior`: How the scroll views behave; a `Fluent2ScrollBehavior` when null.
- As in `WidgetsApp`: `showPerformanceOverlay`, `showSemanticsDebugger`, `debugShowCheckedModeBanner`, `restorationScopeId`.

`Fluent2App.router(…)`: An app with a `Router`, from `routerConfig` or `routerDelegate`. Also takes `RouteInformationProvider? routeInformationProvider`, `RouteInformationParser<Object>? routeInformationParser`, `RouterDelegate<Object>? routerDelegate`, `BackButtonDispatcher? backButtonDispatcher`, `RouterConfig<Object>? routerConfig`. Without `navigatorKey`, `home`, `routes`, `initialRoute`, `onGenerateRoute`, `onGenerateInitialRoutes`, `onUnknownRoute`, `navigatorObservers`. Has to be true: `routerDelegate != null || routerConfig != null`.

## `Fluent2Scaffold`

Every page: its bar, its scrolling body, its footer.

`Fluent2Scaffold(…)`

- `required Widget body`: The page's content.
- `Widget? topBar`: The bar at the top, usually a `Fluent2AppBar` with a title.
- `Widget? footer`: Shown at the bottom, above the device's inset, usually the page's main buttons.
- `bool scroll = true`: Whether the page scrolls its `body`.
- `EdgeInsetsGeometry? padding`: The space around the content; `insetsOf` when null.

## `Fluent2PageRoute`

Pushes a page.

`Fluent2PageRoute<T>(…)`

- `required WidgetBuilder builder`: Builds the page.
- `RouteSettings? settings`: The settings for this route.
- `bool maintainState = true`: Whether the route should remain in memory when it is inactive.
- `bool fullscreenDialog = false`: Whether this page route is a full-screen dialog.
- `bool allowSnapshotting = true`: Whether the route transition will prefer to animate a snapshot of the entering/exiting routes.
- `bool barrierDismissible = false`: Whether you can dismiss this route by tapping the modal barrier.

## `Fluent2ShellAction`

The one act of an app, in its Fluent2AppShell.

`Fluent2ShellAction(…)`

- `Widget? labelWidget`: Shown instead of `label`, which still names it for a screen reader.
- `required Widget icon`: The icon.
- `required void Function(BuildContext) onPressed`: Called when pressed, with a context below the app's navigator.
- `String? label`: The label; "Create" in the app's language when null, and then the floating button on a phone shows only its icon.
- `bool accent = false`: Whether the button in the rail or the pane is a primary button.

## `Fluent2IconTile`

An icon on a small coloured square.

`Fluent2IconTile(icon, …)`

- `Widget icon`: The icon.
- `Fluent2Hue hue = Fluent2Hue.brand`: The colour.
- `double size = 40`: The width and height, from 24 to 48.
- `String? semanticLabel`: The name for a screen reader; when null, it isn't read.

## `Fluent2CardHeader`

The head of a Fluent2Card: a picture, a name, a line, an act.

`Fluent2CardHeader(…)`

- `required Widget header`: The title.
- `Widget? description`: The second line.
- `Widget? image`: Shown before the title, such as an avatar or a file icon.
- `Widget? action`: Shown at the end, such as a button for more options.

## `Fluent2LabelBadge`

A word that says how something stands.

`Fluent2LabelBadge(…)`

- `Widget? label`: The text.
- `Widget? icon`: An icon beside the text.
- `Fluent2IconPosition iconPosition = Fluent2IconPosition.before`: Whether `icon` is before or after the text.
- `Fluent2BadgeAppearance appearance = Fluent2BadgeAppearance.filled`: How strongly it stands out.
- `Fluent2BadgeColor color = Fluent2BadgeColor.brand`: The colour.
- `Fluent2BadgeSize size = Fluent2BadgeSize.medium`: The size.
- `Fluent2BadgeShape shape = Fluent2BadgeShape.circular`: The corners.
- `String? semanticLabel`: The name for a screen reader; `label` when null.

## Its pieces

`Fluent2BadgeAppearance`: `filled`, `ghost`, `outline`, `tint`

`Fluent2BadgeColor`: `brand`, `danger`, `important`, `informative`, `severe`, `subtle`, `success`, `warning`

`Fluent2BadgeShape`: `circular`, `rounded`, `square`

`Fluent2BadgeSize`: `tiny`, `extraSmall`, `small`, `medium`, `large`, `extraLarge`

`Fluent2Density(…)`: How compact the controls are, like Material's `VisualDensity`.

- `double horizontal = 0`: The horizontal steps.
- `double vertical = 0`: The vertical steps.

Has to be true: `horizontal >= -4 && horizontal <= 4`; `vertical >= -4 && vertical <= 4`.

`Fluent2Device`: `web`, `windows`, `mobile`

`Fluent2Hue`: `brand`, `neutral`, `darkRed`, `cranberry`, `red`, `pumpkin`, `peach`, `marigold`, `gold`, `brass`, `brown`, `forest`, `seafoam`, `darkGreen`, `lightTeal`, `teal`, `steel`, `blue`, `royalBlue`, `cornflower`, `navy`, `lavender`, `purple`, `grape`, `lilac`, `pink`, `magenta`, `plum`, `beige`, `mink`, `platinum`, `anchor`

`Fluent2IconPosition`: `before`, `after`
