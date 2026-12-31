# Page

## `CivicApp`

The app itself: theme, dark theme, toasts, page motion.

`CivicApp(…)`

- `Map<String, Widget Function(BuildContext)> routes = const <String, WidgetBuilder>{}`: The named pages.
- `TransitionBuilder? builder`: Puts a widget around the navigator.
- `String? title`: The title.
- `Color? color`: The colour of the app for the system; the action colour of the light theme when null.
- `CivicThemeData? theme`: The theme in light mode; the one of `palette` when null.
- `CivicThemeData? darkTheme`: The theme in dark mode; the one of `palette` when null.
- `RawNamedPalette? palette`: The colours for a theme that is null; Civic's own blue when null.
- `Brightness? brightness`: Light or dark mode; the system's setting when null.
- `TargetPlatform? platform`: The platform whose behaviour to follow; the device's when null.
- `Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates`: The translations of the app.
- `LocaleResolutionCallback? localeResolutionCallback`: Chooses the language, as `WidgetsApp.localeResolutionCallback`.
- `Iterable<Locale> supportedLocales = const <Locale>[Locale('en', 'US')]`: The languages of the app.
- `Map<Type, Action<Intent>>? actions`: The actions.
- `ScrollBehavior? scrollBehavior`: How the scroll views behave; a `CivicScrollBehavior` when null.
- As in `WidgetsApp`: `navigatorKey`, `home`, `initialRoute`, `onGenerateRoute`, `onGenerateInitialRoutes`, `onUnknownRoute`, `onNavigationNotification`, `navigatorObservers`, `onGenerateTitle`, `locale`, `localeListResolutionCallback`, `showPerformanceOverlay`, `showSemanticsDebugger`, `debugShowCheckedModeBanner`, `shortcuts`, `restorationScopeId`.

`CivicApp.router(…)`: An app with a `Router`, from `routerConfig` or `routerDelegate`. Also takes `RouteInformationProvider? routeInformationProvider`, `RouteInformationParser<Object>? routeInformationParser`, `RouterDelegate<Object>? routerDelegate`, `BackButtonDispatcher? backButtonDispatcher`, `RouterConfig<Object>? routerConfig`. Without `navigatorKey`, `home`, `routes`, `initialRoute`, `onGenerateRoute`, `onGenerateInitialRoutes`, `onUnknownRoute`, `navigatorObservers`. Has to be true: `routerDelegate != null || routerConfig != null`.

## `CivicScaffold`

A page's frame: its top bar and its body.

`CivicScaffold(…)`

- `required Widget body`: The page's content.
- `Widget? topBar`: The bar at the top, usually a `CivicTopBar`.
- `Widget? navigationBar`: The navigation below a window width of `CivicLayout.expanded`: a `CivicNavigationBar`.
- `Widget? sideNavigation`: The navigation from a window width of `CivicLayout.expanded`: a `CivicSideNavigation`.
- `String? skipLinkLabel`: The label of a link that jumps over the navigation to the content, for the keyboard and screen readers.
- `double? pageWidth`: The width of the content in a wide window, for the bar and the page; `CivicLayout.pageWidth`, 960, when null.

## `CivicPageBody`

A page that asks or tells one thing.

`CivicPageBody(…)`

- `required List<Widget> children`: The content, from top to bottom.
- `Widget? backLink`: A `CivicBackLink` above everything.
- `Widget? errorSummary`: A `CivicErrorSummary`, above the heading.
- `Widget? caption`: A small text above the heading, such as "Question 2 of 5".
- `Widget? title`: The heading of the page.
- `Widget? action`: The main button of the page.
- `double? maxWidth`: The greatest width of the content; `CivicThemeData.measure` when null.
- `ScrollController? controller`: The scroll controller; null creates one.

## `CivicPageRoute`

Pushes a page.

`CivicPageRoute<T>(…)`

- `required WidgetBuilder builder`: Builds the page.
- `RouteSettings? settings`: The settings for this route.
- `bool fullscreenDialog = false`: Whether this page route is a full-screen dialog.
- `bool maintainState = true`: Whether the route should remain in memory when it is inactive.

## `CivicTopBar`

The service's name over every page.

`CivicTopBar(…)`

- `required Widget title`: The name of the service or the page.
- `Widget? emblem`: A logo before the title.
- `Widget? leading`: Shown before the title, such as the back button from `autoLeading` or a menu button.
- `List<Widget> actions = const []`: Buttons at the end.
- `VoidCallback? onTitlePressed`: Called when the title is pressed, such as to go to the first page; null makes it no link.

## `CivicBackLink`

The way back, above a page's heading.

`CivicBackLink(…)`

- `required VoidCallback? onPressed`: Called when pressed; null disables it.
- `Widget? label`: The text; "Back" in the app's language when null.
- `FocusNode? focusNode`: The focus node; null creates one.

## Its pieces

`RawNamedPalette(…)`: A palette of a design system that people can choose in an app, with a name and some colours to show in the list.

- `required String id`: What an app saves to remember the choice, such as 'harbour'.
- `required String label`: The name to show, such as 'Harbour'.
- `required List<Color> swatches`: One to four colours to show in light mode, the most important first.
- `required List<Color> darkSwatches`: The colours to show in dark mode, as many as `swatches`.
