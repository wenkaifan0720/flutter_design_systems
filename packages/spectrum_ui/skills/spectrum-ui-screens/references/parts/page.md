# Page

## `SpectrumApp`

The app itself: the look in light and dark mode, page motion, toasts.

`SpectrumApp(…)`

- `Widget? home`: The first page.
- `Map<String, Widget Function(BuildContext)> routes = const {}`: The pages by their name.
- `String? initialRoute`: The name of the first page.
- `TransitionBuilder? builder`: Builds something around every page, inside the theme.
- `String title = ''`: The name of the app, for the system.
- `GenerateAppTitle? onGenerateTitle`: The name of the app in its language, instead of `title`.
- `Color? color`: The app's colour for the system; white when null.
- `SpectrumThemeData? theme`: The light theme; `SpectrumThemeData.light` when null.
- `SpectrumThemeData? darkTheme`: The dark theme; `SpectrumThemeData.dark` when null.
- `SpectrumDevice? device`: The device whose sizes the components have, in both themes: a computer's, or those of a phone and a tablet.
- `Brightness? brightness`: Light or dark; when null, as on the device.
- `Locale? locale`: The language; the device's when null.
- `Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates`: The app's own translations, used before those of ui_core.
- `Iterable<Locale> supportedLocales = const [Locale('en', 'US')]`: The languages of the app.
- `ScrollBehavior scrollBehavior = const SpectrumScrollBehavior()`: How the scroll views in the app scroll.
- As in `WidgetsApp`: `navigatorKey`, `onGenerateRoute`, `onGenerateInitialRoutes`, `onUnknownRoute`, `onNavigationNotification`, `navigatorObservers`, `localeListResolutionCallback`, `localeResolutionCallback`, `showPerformanceOverlay`, `showSemanticsDebugger`, `debugShowCheckedModeBanner`, `shortcuts`, `actions`, `restorationScopeId`.

`SpectrumApp.router(…)`: An app whose pages come from a router: give `routerConfig`, or `routerDelegate` and what it needs. Also takes `RouterConfig<Object>? routerConfig`, `RouteInformationProvider? routeInformationProvider`, `RouteInformationParser<Object>? routeInformationParser`, `RouterDelegate<Object>? routerDelegate`, `BackButtonDispatcher? backButtonDispatcher`. Without `navigatorKey`, `home`, `routes`, `initialRoute`, `onGenerateRoute`, `onGenerateInitialRoutes`, `onUnknownRoute`, `navigatorObservers`. Has to be true: `routerConfig != null || routerDelegate != null`.

## `SpectrumSliverAppBar`

The bar of a page that scrolls, with its large name.

`SpectrumSliverAppBar(…)`

- `required String title`: The title of the page.
- `Widget? leading`: Something before the title, instead of the back button.
- `List<Widget> actions = const []`: Buttons at the end.
- `bool automaticallyImplyLeading = true`: Whether it has a back button when there is a page to go back to.
- `double maxWidth = spectrumPageWidth`: The greatest width of its content, which should be that of the page.

## `SpectrumSliverPage`

What a page holds, in the middle of a wide window.

`SpectrumSliverPage(…)`

- `required Widget sliver`: The content `sliver`.
- `double maxWidth = spectrumPageWidth`: The greatest width of the content, without the space at its sides.
- `EdgeInsetsGeometry? padding`: The space around the content.

## `SpectrumPageRoute`

Pushes a page.

`SpectrumPageRoute<T>(…)`

- `required WidgetBuilder builder`: Builds the page.
- `RouteSettings? settings`: The settings for this route.
- `bool maintainState = true`: Whether the route should remain in memory when it is inactive.
- `bool fullscreenDialog = false`: Whether this page route is a full-screen dialog.
- `bool allowSnapshotting = true`: Whether the route transition will prefer to animate a snapshot of the entering/exiting routes.
- `bool? requestFocus`: When the route state is updated, request focus if the current route is at the top.

## `SpectrumDestination`

One place of the app shell.

`SpectrumDestination(…)`

- `required Widget icon`: The icon.
- `required String label`: The label.
- `String? badge`: A short text such as the number of new messages.

## `SpectrumIcon`

An icon in one colour.

`SpectrumIcon(icon, …)`

- `SpectrumIconData icon`: The icon.
- `double? size`: The width and height; that of the `IconTheme` when null.
- `Color? color`: The colour; that of the `IconTheme` when null.
- `String? semanticLabel`: The name for a screen reader; null when it is decorative.
- `bool? applyTextScaling`: Whether it grows with the user's text size; as the `IconTheme` says when null, which is yes in Spectrum.

## `SpectrumIllustration`

A picture in lines, for an empty page or a drop place.

`SpectrumIllustration(illustration, …)`

- `SpectrumIllustrationData illustration`: The picture.
- `double? size`: The width and height; when null, that of the `IconTheme`.
- `Color? color`: The colour; that of the `IconTheme` when null.
- `String? semanticLabel`: The name for a screen reader; null when it is decorative.

## Its pieces

`SpectrumDevice`: `desktop`, `mobile`

`SpectrumIconData(path, …)`: The shape of an icon, for a `SpectrumIcon`.

- `String path`: The SVG path.
- `bool directional = false`: Whether it points in the reading direction.

`SpectrumIllustrationData(…)`: The shape of a picture, for a `SpectrumIllustration`, in a small and a large version.

- `required String small`: The SVG path of the small version, in a square of 48 by 48.
- `required String medium`: The SVG path of the large version, in a square of 96 by 96.
