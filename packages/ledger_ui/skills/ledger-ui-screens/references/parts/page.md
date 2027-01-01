# Page

## `LedgerApp`

The app itself: currency, light and dark theme, toasts, page transitions.

`LedgerApp(…)`

- `required String currency`: The currency of every amount, as an ISO 4217 code such as 'EUR'.
- `GlobalKey<NavigatorState>? navigatorKey`: The key of the app's navigator.
- `Widget? home`: The first page.
- `Map<String, Widget Function(BuildContext)>? routes = const <String, WidgetBuilder>{}`: The pages by name.
- `String? initialRoute`: The name of the first page to show.
- `RouteFactory? onGenerateRoute`: Builds a route that isn't in `routes`.
- `InitialRouteListFactory? onGenerateInitialRoutes`: Builds the first routes from `initialRoute`.
- `RouteFactory? onUnknownRoute`: Builds the route for a name that nothing else knows.
- `List<NavigatorObserver>? navigatorObservers = const <NavigatorObserver>[]`: What is told about every change of page.
- `TransitionBuilder? builder`: Builds what goes around all pages, such as a provider; it can read the theme.
- `String? title`: The name of the app for the task switcher and the browser's tab.
- `GenerateAppTitle? onGenerateTitle`: The name of the app in its language, in place of `title`.
- `Color? color`: The app's colour in the task switcher; null takes the light theme's accent colour.
- `LedgerThemeData? theme`: The light theme; null takes `LedgerThemeData.light`.
- `LedgerThemeData? darkTheme`: The dark theme; null takes `LedgerThemeData.dark`.
- `Brightness? brightness`: Whether the app is light or dark; null follows the device.
- `TargetPlatform? platform`: The platform the app behaves like; null takes the device's.
- `LedgerDensity? density`: How high buttons, fields and rows are, in both themes; null takes each theme's own.
- `LedgerDevice? device`: The device that the components are made for, in both themes: a computer, or a phone and a tablet.
- `Locale? locale`: The language; null follows the device.
- `Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates`: The texts of the app and of other packages.
- `Iterable<Locale> supportedLocales = const <Locale>[Locale('en', 'US')]`: The languages of the app; the first is used when the device's isn't among them.
- `bool showPerformanceOverlay = false`: Whether to show Flutter's performance overlay.
- `bool showSemanticsDebugger = false`: Whether to show what a screen reader reads.
- `bool debugShowCheckedModeBanner = true`: Whether to show the banner of a debug build.
- `String? restorationScopeId`: The id under which the state of the app is restored; null restores nothing.
- `ScrollBehavior? scrollBehavior`: How the app scrolls; null takes `LedgerScrollBehavior`.
- As in `WidgetsApp`: `onNavigationNotification`, `localeListResolutionCallback`, `localeResolutionCallback`, `shortcuts`, `actions`.

`LedgerApp.router(…)`: An app with a router, such as go_router: `routerConfig`, or `routerDelegate` with its parser and provider. Also takes `RouteInformationProvider? routeInformationProvider`, `RouteInformationParser<Object>? routeInformationParser`, `RouterDelegate<Object>? routerDelegate`, `BackButtonDispatcher? backButtonDispatcher`, `RouterConfig<Object>? routerConfig`. Without `navigatorKey`, `home`, `routes`, `initialRoute`, `onGenerateRoute`, `onGenerateInitialRoutes`, `onUnknownRoute`, `navigatorObservers`. Has to be true: `routerDelegate != null || routerConfig != null`.

## `LedgerScreen`

Every page: its top bar, its scrolling body, its footer.

`LedgerScreen(…)`

- `required Widget body`: What the page shows.
- `Widget? topBar`: The app bar; null shows a `LedgerTopBar` without a title, `LedgerTopBar.none` none.
- `Widget? footer`: The buttons at the bottom, on a page without a tab bar.
- `bool scrollable = true`: Whether the page scrolls the body; false if the body scrolls by itself.
- `EdgeInsetsGeometry? padding`: The space around the body; null takes the page's margins.
- `Widget? backdrop`: What is behind the body, such as a `LedgerWatermark`.

`LedgerScreen.form(…)`: A page with a form or the details of one thing, at most `LedgerLayout.formMeasure` wide.

## `LedgerPageRoute`

Pushes a page.

`LedgerPageRoute<T>(…)`

- `required WidgetBuilder builder`: Builds the page.
- `RouteSettings? settings`: The settings for this route.
- `bool? requestFocus`: When the route state is updated, request focus if the current route is at the top.
- `bool maintainState = true`: Whether the route should remain in memory when it is inactive.
- `bool fullscreenDialog = false`: Whether this page route is a full-screen dialog.
- `bool allowSnapshotting = true`: Whether the route transition will prefer to animate a snapshot of the entering/exiting routes.
- `bool barrierDismissible = false`: Whether you can dismiss this route by tapping the modal barrier.

## `LedgerShellAction`

The main action of an app, in its LedgerAppShell.

`LedgerShellAction(…)`

- `required Widget icon`: Its icon.
- `required void Function(BuildContext) onPressed`: Called when pressed, with a context below the app's navigator.
- `String? label`: Its name for a screen reader, and its label in the sidebar.

## `LedgerFigure`

The large amount of a page.

`LedgerFigure(amount, …)`

- `num amount`: The amount, in the currency of the `LedgerHost`.
- `LedgerFigureSize size = LedgerFigureSize.page`: Its size.
- `LedgerTone tone = LedgerTone.plain`: What it means, which sets its colour.
- `bool showSign = false`: Whether a positive amount has a "+".
- `bool showCents = true`: Whether it has its cents.

## `LedgerAmount`

An amount in a row.

`LedgerAmount(amount, …)`

- `num amount`: The amount, in the currency of the `LedgerHost`.
- `LedgerTone tone = LedgerTone.plain`: What it means, which sets its colour.
- `bool showSign = false`: Whether a positive amount has a "+".
- `LedgerAmountSize size = LedgerAmountSize.row`: Its size.
- `TextAlign? textAlign`: Where it is in a wider space.

`LedgerAmount.entry(…)`: The amount of a payment, with its sign: green when money was received, and grey when it only `moved` between one's own accounts. Also takes `bool moved = false`. Without `tone`, `showSign`.

## `LedgerDateTab`

A day as a small calendar page, before a row.

`LedgerDateTab(date)`

- `DateTime date`: The day.

## Its pieces

`LedgerAmountSize`: `row`, `total`, `small`, `today`

`LedgerDevice`: `desktop`, `mobile`

`LedgerFigureSize`: `page`, `hero`, `receipt`, `card`, `entry`, `section`, `small`

`LedgerTone`: `plain`, `moneyIn`, `over`, `move`

`RawDensity(…)`: How compact controls are, as Material's `VisualDensity`: `vertical` steps change their height and `horizontal` steps their padding.

- `double horizontal = 0`: How many `paddingStep`s are added to the padding at each side; negative takes them away.
- `double vertical = 0`: How many `heightStep`s are added to the height; negative takes them away.
- `double heightStep = 4`: How much one `vertical` step adds to the height.
- `double paddingStep = 2`: How much one `horizontal` step adds to the padding at each side.

Has to be true: `heightStep >= 0 && paddingStep >= 0`.
