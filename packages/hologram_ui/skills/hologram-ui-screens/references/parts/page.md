# Page

## `HologramApp`

The app itself: theme, dark theme, the room, toasts, page motion.

`HologramApp(…)`

- `GlobalKey<NavigatorState>? navigatorKey`: The key of the navigator.
- `Widget? home`: The first page.
- `Map<String, Widget Function(BuildContext)> routes = const {}`: The pages by name.
- `String? initialRoute`: The name of the first page.
- `RouteFactory? onGenerateRoute`: Builds a page by its name.
- `RouteFactory? onUnknownRoute`: Builds a page for a name that nothing else knows.
- `List<NavigatorObserver> navigatorObservers = const []`: The observers of the navigator.
- `TransitionBuilder? builder`: Wraps all pages, inside Hologram's theme and background.
- `String title = ''`: The name of the app for the platform.
- `HologramThemeData? theme`: The theme in light mode; null uses `HologramThemeData.light`.
- `HologramThemeData? darkTheme`: The theme in dark mode; null uses `HologramThemeData.dark`.
- `Brightness? brightness`: Light or dark; null follows the platform.
- `HologramEffects? effects`: The effects, over those of the themes.
- `Locale? locale`: The language; null uses the platform's.
- `Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates`: The app's own delegates, which come before those of ui_core.
- `Iterable<Locale> supportedLocales = const [Locale('en', 'US')]`: The languages of the app.
- `bool debugShowCheckedModeBanner = true`: Whether the debug banner is shown.
- `Map<ShortcutActivator, Intent>? shortcuts`: The app's own shortcuts.
- `Map<Type, Action<Intent>>? actions`: The app's own actions.
- `String? restorationScopeId`: The id for state restoration.

`HologramApp.router(…)`: An app with a router. Also takes `required RouterConfig<Object> routerConfig`. Without `navigatorKey`, `home`, `routes`, `initialRoute`, `onGenerateRoute`, `onUnknownRoute`, `navigatorObservers`.

## `HologramPageRoute`

Pushes a page.

`HologramPageRoute<T>(…)`

- `required WidgetBuilder builder`: Builds the page.
- `RouteSettings? settings`: The settings for this route.
- `bool maintainState = true`: Whether the route should remain in memory when it is inactive.

## `HologramFloatingButton`

The one act of an app on a phone, in its HologramScaffold.

`HologramFloatingButton(…)`

- `required Widget icon`: The icon.
- `required String? semanticLabel`: The name for a screen reader, for a button without a label.
- `required VoidCallback? onPressed`: Called on a tap; null disables the button.
- `FocusNode? focusNode`: The focus node; null creates one.

`HologramFloatingButton.extended(…)`: A button with an `icon` and a `label`. Also takes `required Widget label`. Without `semanticLabel`.

## `HologramEffects`

How much of the light shows, for the app, for one kind of part or for one part.

`HologramEffects(…)`

- `double raster = 1`: How strong the scan lines and the wide bands are.
- `double bloom = 1`: How strong the glow round borders is, and how bright surfaces are.
- `double rise = 1`: How much brighter surfaces get at the bottom; above 1 there is also light below cards, menus and dialogs.
- `double instability = 1`: How strongly an error shakes; above 1 each edge has a faint copy a little above it, and a press dims one line for a moment.
- `double depth = 1`: How far a dialog moves with the mouse; 1 is up to 4 pixels.
- `double pitch = 3`: The distance between the scan lines, in logical pixels: 3 is fine and 6 coarse.
- `double fill = 1`: How much of a surface is filled: 0 leaves only the border.
- `double outline = 1`: How much of the border is drawn between the corners, 0 to 1: with 0 only a bracket at each corner is left.

Has to be true: `raster >= 0`; `bloom >= 0`; `rise >= 0`; `instability >= 0`; `depth >= 0`; `pitch > 0`; `fill >= 0`; `outline >= 0 && outline <= 1`.
