# Page

## `StreamlineApp`

The app itself: the look in light and dark mode, page motion, toasts.

`StreamlineApp(…)`

- `GlobalKey<NavigatorState>? navigatorKey`: The key of the `Navigator`.
- `Widget? home`: The first page.
- `Map<String, Widget Function(BuildContext)> routes = const {}`: The named routes.
- `String? initialRoute`: The name of the first route.
- `RouteFactory? onGenerateRoute`: Builds a route that isn't in `routes`.
- `RouteFactory? onUnknownRoute`: Builds a route when nothing else does.
- `List<NavigatorObserver> navigatorObservers = const []`: The observers of the `Navigator`.
- `TransitionBuilder? builder`: Builds what stands round the pages, inside the `StreamlineHost`.
- `String title = ''`: The app's name, which the platform shows.
- `StreamlineThemeData? theme`: The theme in light mode; null uses `StreamlineThemeData.light`.
- `StreamlineThemeData? darkTheme`: The theme in dark mode; null uses `StreamlineThemeData.dark`.
- `Brightness? brightness`: Light or dark mode; null follows the platform.
- `StreamlineDevice? device`: The device that the components are made for, in both themes: a computer, or a phone and a tablet.
- `StreamlineEffects? effects`: How strongly the materials shine, in place of the themes'; null keeps the themes'.
- `Locale? locale`: The app's language; null follows the platform.
- `Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates`: The app's localizations, before those of ui_core.
- `Iterable<Locale> supportedLocales = const [Locale('en', 'US')]`: The languages the app supports.
- `bool debugShowCheckedModeBanner = true`: Whether debug builds show a banner.
- `Map<ShortcutActivator, Intent>? shortcuts`: The app's keyboard shortcuts; null uses Flutter's.
- `Map<Type, Action<Intent>>? actions`: The app's actions; null uses Flutter's.
- `String? restorationScopeId`: The id under which the app's state is restored; null doesn't restore it.

`StreamlineApp.router(…)`: An app that navigates with a `routerConfig`. Also takes `required RouterConfig<Object> routerConfig`. Without `navigatorKey`, `home`, `routes`, `initialRoute`, `onGenerateRoute`, `onUnknownRoute`, `navigatorObservers`.

## `StreamlinePageRoute`

Pushes a page.

`StreamlinePageRoute<T>(…)`

- `required WidgetBuilder builder`: Builds the page.
- `RouteSettings? settings`: The settings for this route.
- `bool maintainState = true`: Whether the route should remain in memory when it is inactive.

## `StreamlineDestination`

One place of the app shell.

`StreamlineDestination(…)`

- `required Widget icon`: Its icon, usually a `StreamlineIcon`.
- `required String label`: Its name.
- `String? semanticLabel`: The name for a screen reader, when its `icon` says more than its name, as "Today, 3 questions"; null uses `label`.

## `StreamlineEffects`

How much the chrome shines, for the whole app.

`StreamlineEffects(…)`

- `StreamlineFinish finish = StreamlineFinish.mirror`: How the chrome is polished.
- `double reflection = 0.5`: How strongly chrome reflects the lamp under a mouse, 0 to 1; 0 shows no reflection.
- `double glossReflection = 1 / 6`: How strongly glossy plastic, enamel and glass reflect the lamp under a mouse, 0 to 1; 0 shows no reflection.
- `bool ornament = true`: Whether large surfaces, as pages, cards and bars, have ornament: lines, dots and sparkles.
- `double lampGlow = 1`: How far the light of the focus and of a lit label reaches past its edge, 0 to 1.

Has to be true: `reflection >= 0 && reflection <= 1`; `glossReflection >= 0 && glossReflection <= 1`; `lampGlow >= 0 && lampGlow <= 1`.

## `StreamlineSeat`

Tells the parts on a panel of your own that they sit in the enamel.

`StreamlineSeat(…)`

- `bool seated = true`: Whether the components below stand in recesses.
- `required Widget child`: The widget below this widget in the tree.

## Its pieces

`StreamlineDevice`: `desktop`, `mobile`

`StreamlineFinish`: `mirror`, `satin`, `brushed`
