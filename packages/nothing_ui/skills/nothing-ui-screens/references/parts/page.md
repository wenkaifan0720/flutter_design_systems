# Page

## `NothingApp`

The whole app, with light and dark mode and toasts.

`NothingApp(…)`

- `Widget? home`: The first page.
- `Map<String, Widget Function(BuildContext)> routes = const {}`: The pages by name.
- `String? initialRoute`: The name of the first page.
- `TransitionBuilder? builder`: Builds what is around every page, inside the theme.
- `String title = ''`: The app's name for the system, such as in the list of open apps.
- `GenerateAppTitle? onGenerateTitle`: The app's name in the app's language, in place of `title`.
- `Color? color`: The app's colour for the system; null takes the page's in light mode.
- `NothingThemeData? theme`: The light theme; null takes `NothingThemeData.light`.
- `NothingThemeData? darkTheme`: The dark theme; null takes `NothingThemeData.dark`.
- `NothingDevice? device`: The device that the components are made for, in both themes: a computer, or a phone and a tablet.
- `Brightness? brightness`: Whether the app is light or dark; null follows the device.
- `Locale? locale`: The language; null takes the device's.
- `Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates`: The texts of the app, before ui_core's.
- `Iterable<Locale> supportedLocales = const [Locale('en', 'US')]`: The languages the app has.
- `ScrollBehavior scrollBehavior = const NothingScrollBehavior()`: How the app's scroll views scroll.
- As in `WidgetsApp`: `navigatorKey`, `onGenerateRoute`, `onGenerateInitialRoutes`, `onUnknownRoute`, `onNavigationNotification`, `navigatorObservers`, `localeListResolutionCallback`, `localeResolutionCallback`, `showPerformanceOverlay`, `showSemanticsDebugger`, `debugShowCheckedModeBanner`, `shortcuts`, `actions`, `restorationScopeId`.

`NothingApp.router(…)`: An app whose pages a router chooses: `routerConfig`, or a `routerDelegate` with what it needs. Also takes `RouterConfig<Object>? routerConfig`, `RouteInformationProvider? routeInformationProvider`, `RouteInformationParser<Object>? routeInformationParser`, `RouterDelegate<Object>? routerDelegate`, `BackButtonDispatcher? backButtonDispatcher`. Without `navigatorKey`, `home`, `routes`, `initialRoute`, `onGenerateRoute`, `onGenerateInitialRoutes`, `onUnknownRoute`, `navigatorObservers`. Has to be true: `routerConfig != null || routerDelegate != null`.

## `NothingSliverAppBar`

The bar of a page that scrolls, with a large title that moves into it.

`NothingSliverAppBar(…)`

- `required String title`: The title.
- `Widget? leading`: What is before the title, in place of the back button.
- `List<Widget> actions = const []`: The buttons at the end.
- `bool automaticallyImplyLeading = true`: Whether it has a back button on a page that was opened from another one.
- `double maxWidth = nothingPageWidth`: The largest distance between the title and the buttons: give it the width of the page's content.

## `NothingSliverPage`

The content below that bar: one column in the middle, at most 1200 wide.

`NothingSliverPage(…)`

- `required Widget sliver`: A column with `sliver`.
- `double maxWidth = nothingPageWidth`: The largest width of the column, without its margins.
- `EdgeInsetsGeometry? padding`: The space around it; null takes the page's margins and the space at its bottom.

## `NothingSliverListGroup`

A group of hundreds of rows in a page that scrolls.

`NothingSliverListGroup(…)`

- `required int itemCount`: How many rows there are.
- `required IndexedWidgetBuilder itemBuilder`: Builds the row at an index.
- `int? Function(Key)? findChildIndexCallback`: The index of the row with a key, so that a row keeps its state when the list changes.

## `NothingPageRoute`

Opens a page with the `Navigator`.

`NothingPageRoute<T>(…)`

- `required WidgetBuilder builder`: Builds the page.
- `RouteSettings? settings`: The settings for this route.
- `bool maintainState = true`: Whether the route should remain in memory when it is inactive.
- `bool fullscreenDialog = false`: Whether this page route is a full-screen dialog.
- `bool allowSnapshotting = true`: Whether the route transition will prefer to animate a snapshot of the entering/exiting routes.
- `bool? requestFocus`: When the route state is updated, request focus if the current route is at the top.

## `NothingDestination`

A page of the app's navigation.

`NothingDestination(…)`

- `required Widget icon`: The icon.
- `required String label`: The label.
- `String? badge`: A short number after the label in the sidebar.

## Its pieces

`NothingDevice`: `desktop`, `mobile`
