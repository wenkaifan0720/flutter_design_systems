# Page

## `KeycapApp`

The app itself: theme, dark theme, the case, toasts, page motion.

`KeycapApp(…)`

- `GlobalKey<NavigatorState>? navigatorKey`: The key of the app's navigator, to open pages from outside the widget tree.
- `Widget? home`: The first page.
- `Map<String, Widget Function(BuildContext)> routes = const <String, WidgetBuilder>{}`: The named pages.
- `String? initialRoute`: The name of the first route.
- `RouteFactory? onGenerateRoute`: Builds a route that `routes` doesn't name.
- `InitialRouteListFactory? onGenerateInitialRoutes`: The first routes, as in `WidgetsApp.onGenerateInitialRoutes`.
- `RouteFactory? onUnknownRoute`: Builds the route for a name that nothing else builds.
- `NotificationListenerCallback<NavigationNotification>? onNavigationNotification`: Called when a navigator inside the app says whether it can go back.
- `List<NavigatorObserver> navigatorObservers = const <NavigatorObserver>[]`: The observers of the app's navigator.
- `TransitionBuilder? builder`: Builds what goes between Keycap and the pages, such as a provider or a banner.
- `String title = ''`: The app's name for the platform, such as in the app switcher.
- `GenerateAppTitle? onGenerateTitle`: Builds the `title` in the user's language.
- `Color? color`: The app's colour in the platform's app switcher; null uses the accent colour of `theme`.
- `KeycapThemeData? theme`: The theme in light mode; null uses `KeycapThemeData.light`.
- `KeycapThemeData? darkTheme`: The theme in dark mode; null uses `KeycapThemeData.dark`.
- `Brightness? brightness`: Light or dark; null follows the platform.
- `KeycapDensity? density`: How much space the controls take in Keycap's own themes; null follows the platform.
- `KeycapDevice? device`: The device that the components are made for, in both themes: a computer, or a phone and a tablet.
- `Locale? locale`: The app's language; null follows the device.
- `Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates`: Your own localizations.
- `LocaleListResolutionCallback? localeListResolutionCallback`: Picks the language from the languages of the device.
- `LocaleResolutionCallback? localeResolutionCallback`: Picks the language from the first language of the device.
- `Iterable<Locale> supportedLocales = const <Locale>[Locale('en', 'US')]`: The languages of the app.
- `bool showPerformanceOverlay = false`: Whether Flutter's performance overlay shows.
- `bool showSemanticsDebugger = false`: Whether to show what a screen reader reads, over the app.
- `bool debugShowCheckedModeBanner = true`: Whether the debug banner shows in a debug build.
- `Map<ShortcutActivator, Intent>? shortcuts`: The app's keyboard shortcuts, in place of Flutter's.
- `Map<Type, Action<Intent>>? actions`: The app's actions for shortcuts, in place of Flutter's.
- `String? restorationScopeId`: The name under which the app's state is saved and restored; null saves nothing.
- `ScrollBehavior? scrollBehavior`: How the app's scroll views scroll.

`KeycapApp.router(…)`: An app whose pages come from a `Router`, with a `routerConfig` or a `routerDelegate`. Also takes `RouteInformationProvider? routeInformationProvider`, `RouteInformationParser<Object>? routeInformationParser`, `RouterDelegate<Object>? routerDelegate`, `BackButtonDispatcher? backButtonDispatcher`, `RouterConfig<Object>? routerConfig`. Without `navigatorKey`, `home`, `routes`, `initialRoute`, `onGenerateRoute`, `onGenerateInitialRoutes`, `onUnknownRoute`, `navigatorObservers`. Has to be true: `routerDelegate != null || routerConfig != null`.

## `KeycapScreen`

Every page: its bar, its scrolling body, its footer.

`KeycapScreen(…)`

- `required Widget body`: The page's content.
- `Widget? topBar`: The bar at the top, usually a `KeycapAppBar`.
- `Widget? footer`: The buttons at the bottom, such as Save.
- `bool scroll = true`: Whether the page scrolls.
- `bool fullBleed = false`: Whether `body` fills the width, without the margins of the page.
- `double maxWidth = pageWidth`: The largest width of the content; `pageWidth` by default.
- `AlignmentGeometry alignment = Alignment.topCenter`: Where the content is in a window that is wider than it; in the middle by default.
- `ScrollController? scrollController`: The scroll controller of the page.

## `KeycapPageRoute`

Pushes a page.

`KeycapPageRoute<T>(…)`

- `required WidgetBuilder builder`: Builds the page.
- `RouteSettings? settings`: The settings for this route.
- `bool fullscreenDialog = false`: Whether this page route is a full-screen dialog.

## `KeycapLegendKey`

A tall key that leads into a place, with a name and a count.

`KeycapLegendKey(…)`

- `required Widget legend`: The main text, usually a `Text`.
- `required VoidCallback? onPressed`: Called when it is pressed; null disables it.
- `Widget? icon`: An icon before the main text.
- `Widget? subLegend`: A second text, at the bottom.
- `String? semanticLabel`: The name for a screen reader; null reads both texts.
- `bool modifier = false`: Whether it is as dark as a `KeycapButton.modifier`.
- `FocusNode? focusNode`: The focus node; null creates one.

## `KeycapWell`

A hollow of your own in the case.

`KeycapWell(…)`

- `Widget? child`: The content.
- `BorderRadiusGeometry? radius`: The corners; null uses `RawCorner.medium` of the theme.
- `Color? backgroundColor`: The colour; null uses that of the theme.
- `Color? borderColor`: The colour of a line inside its edge, such as for a field with the focus; null shows none.
- `double borderWidth = 2`: The width of the line in `borderColor`.
- `RawStyleOf? outlineStyle`: The style and the states of the control round it, which give it its outline.
- `EdgeInsetsGeometry padding = EdgeInsets.zero`: The space round `child`.
- `bool clip = true`: Whether `child` is clipped at the corners.
- `bool page = false`: Whether it is a light card, for something to read or to write in.

## Its pieces

`KeycapDevice`: `desktop`, `mobile`

`RawDensity(…)`: How compact controls are, as Material's `VisualDensity`: `vertical` steps change their height and `horizontal` steps their padding.

- `double horizontal = 0`: How many `paddingStep`s are added to the padding at each side; negative takes them away.
- `double vertical = 0`: How many `heightStep`s are added to the height; negative takes them away.
- `double heightStep = 4`: How much one `vertical` step adds to the height.
- `double paddingStep = 2`: How much one `horizontal` step adds to the padding at each side.

Has to be true: `heightStep >= 0 && paddingStep >= 0`.

`RawStyleOf(layers, states)`: Reads a component's styles for its current states: its own `style` first, then its component theme.

- `List<RawStyle?> layers`: The styles; the first with a value wins.
- `Set<WidgetState> states`: The component's states.
