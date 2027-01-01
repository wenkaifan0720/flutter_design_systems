# Page

## `OneApp`

The whole app, with light and dark mode and toasts.

`OneApp(…)`

- `Widget? home`: The first page.
- `Map<String, Widget Function(BuildContext)> routes = const {}`: The pages by name.
- `String? initialRoute`: The name of the first page.
- `TransitionBuilder? builder`: Builds what is around every page, inside the theme.
- `String title = ''`: The app's name for the system, such as in the list of open apps.
- `GenerateAppTitle? onGenerateTitle`: The app's name in the app's language, in place of `title`.
- `Color? color`: The app's colour for the system; null takes the blue of One UI.
- `OneThemeData? theme`: The light theme; null takes `OneThemeData.light`.
- `OneThemeData? darkTheme`: The dark theme; null takes `OneThemeData.dark`.
- `OneDevice? device`: The device that the components are made for, in both themes: a computer, or a phone and a tablet.
- `Brightness? brightness`: Whether the app is light or dark; null follows the device.
- `OneFeel? feel`: The corners, the glass and the other values of `OneFeel` for both themes, in place of their own.
- `Locale? locale`: The language; null takes the device's.
- `Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates`: The texts of the app, before ui_core's.
- `Iterable<Locale> supportedLocales = const [Locale('en', 'US')]`: The languages the app has.
- `ScrollBehavior scrollBehavior = const OneScrollBehavior()`: How the app's scroll views scroll.
- As in `WidgetsApp`: `navigatorKey`, `onGenerateRoute`, `onGenerateInitialRoutes`, `onUnknownRoute`, `onNavigationNotification`, `navigatorObservers`, `localeListResolutionCallback`, `localeResolutionCallback`, `showPerformanceOverlay`, `showSemanticsDebugger`, `debugShowCheckedModeBanner`, `shortcuts`, `actions`, `restorationScopeId`.

`OneApp.router(…)`: An app whose pages a router chooses: `routerConfig`, or a `routerDelegate` with what it needs. Also takes `RouterConfig<Object>? routerConfig`, `RouteInformationProvider? routeInformationProvider`, `RouteInformationParser<Object>? routeInformationParser`, `RouterDelegate<Object>? routerDelegate`, `BackButtonDispatcher? backButtonDispatcher`. Without `navigatorKey`, `home`, `routes`, `initialRoute`, `onGenerateRoute`, `onGenerateInitialRoutes`, `onUnknownRoute`, `navigatorObservers`. Has to be true: `routerConfig != null || routerDelegate != null`.

## `OneScreen`

A page: its bar, its content, and what is above its bottom.

`OneScreen(…)`

- `Widget? appBar`: The bar of the page, a `OneSliverAppBar`.
- `required List<Widget> slivers`: The content of the page, from the top.
- `Widget? foot`: What is above the bottom of the page, in the middle: a search field, a field for a message (`OneTextField.isFloating`), a `OneToolbar` or `OneFootButtons`.
- `OneGlow? glow`: The soft colour behind the page; null for none.
- `double maxWidth = cards`: The largest width of the content, without the space beside it; `double.infinity` for the whole width.
- `EdgeInsetsGeometry? padding`: The space around the content.
- `ScrollController? controller`: The scroll controller; null creates one.

`OneScreen.custom(…)`: A page around a scroll view of your own, which has to set the width of its content by itself. Also takes `required Widget child`. Without `appBar`, `slivers`, `padding`, `controller`.

## `OneSliverAppBar`

The large title in an empty space at the top, which goes away when the page scrolls.

`OneSliverAppBar(…)`

- `required Widget title`: The title.
- `Widget? largeTitle`: The large title, if it differs from `title`.
- `Widget? subtitle`: A line below the large title.
- `Widget? leading`: What is before the small title, in place of the back button.
- `List<Widget> actions = const []`: The buttons at the end.
- `bool automaticallyImplyLeading = true`: Whether it has a back button on a page that was opened from another one.
- `bool? isLarge`: Whether the page has the empty space with the large title; null gives it to a page that wasn't opened from another one.
- As in `OneAppBar`: `maxWidth`.

## `OneFootButtons`

One or two buttons above the bottom of a page.

`OneFootButtons(…)`

- `required List<Widget> children`: The buttons, the main one last.

## `OneSliverListGroup`

A group for hundreds of rows.

`OneSliverListGroup(…)`

- `required int itemCount`: How many rows there are.
- `required IndexedWidgetBuilder itemBuilder`: Builds the row at an index.
- `ChildIndexGetter? findChildIndexCallback`: The index of the row with a key, so that it keeps its state when the rows change places: the key of what `itemBuilder` builds.
- As in `OneListGroup`: `framed`.

## `OnePageRoute`

Opens a page with the `Navigator`.

`OnePageRoute<T>(…)`

- `required WidgetBuilder builder`: Builds the page.
- `RouteSettings? settings`: The settings for this route.
- `bool fullscreenDialog = false`: Whether this page route is a full-screen dialog.
- `bool allowSnapshotting = true`: Whether the route transition will prefer to animate a snapshot of the entering/exiting routes.
- `bool? requestFocus`: When the route state is updated, request focus if the current route is at the top.
- `bool maintainState = true`: Whether the route should remain in memory when it is inactive.

`OnePageRoute<T>.fade(…)`: A page that fades in above the one before, which doesn't move. Without `fullscreenDialog`.

## `OnePage`

A page in a router's list.

`OnePage<T>(…)`

- `required Widget child`: The content.
- `bool canPop = true`: When false, blocks the associated route from being popped.
- `PopInvokedWithResultCallback<T> onPopInvoked`: Called after a pop on the associated route was handled.
- `String? name`: The name of the route (e.g., "/settings").
- `Object? arguments`: The arguments passed to this route.
- As in `ModalRoute`: `maintainState`.
- As in `PageRoute`: `fullscreenDialog`.
- As in `TransitionRoute`: `allowSnapshotting`.

## `OneHost`

One UI in a MaterialApp or another app widget, in its builder.

`OneHost(…)`

- `required Widget child`: The app's pages.
- `OneThemeData? theme`: The light theme; null takes `OneThemeData.light`.
- `OneThemeData? darkTheme`: The dark theme; null takes `OneThemeData.dark`.
- `OneDevice? device`: The device that the components are made for, in both themes: a computer, or a phone and a tablet.
- `Brightness? brightness`: Whether it is light or dark; null follows the device.
- `OneFeel? feel`: The corners, the glass and the other values of `OneFeel` for both themes, in place of their own.
- `ScrollBehavior scrollBehavior = const OneScrollBehavior()`: How the scroll views in it scroll.

## `OneDestination`

A page of the app's navigation.

`OneDestination(…)`

- `required Widget icon`: The icon, one as an outline.
- `required String label`: The label.
- `Widget? selectedIcon`: The icon in the bar while the destination is open, a filled one; null takes `icon`.
- `String? badge`: A short number: on the icon in the bar of a phone, and after the label in the sidebar.
- `String? badgeLabel`: What a screen reader says for `badge`, such as "3 unread"; null reads the badge.

## `OneFeel`

The accent colour, the corners, the empty space at the top and the shadows, for the app or for one component.

`OneFeel(…)`

- `Color? accent`: The accent colour: what is on, what is chosen, and the main button.
- `Color? onAccent`: Text and icons on `accent`.
- `double? corners`: The corners, as a multiple of One UI's own: 0 is square.
- `double? smooth`: How smoothly the corners of groups, cards and menus go into their sides: 1 as in One UI, 0 for quarter circles.
- `bool? lines`: Whether there are lines between the rows of a group.
- `double? headroom`: The height of the empty space above a page with its large title, as a share of the window's height; 0 for none.
- `double? glow`: How strong a `OneGlow` is, as a multiple of One UI's own; 0 for none.
- `OneGlass? glass`: How much of what is behind them shows through dialogs, menus, bars and round buttons above a page; nothing with `OneGlass.solid`.
- `double? track`: The height of a slider's bar.
- `double? press`: How much a component changes its colour when it is hovered or pressed, and how much smaller a button gets, as a multiple of One UI's own; 0 for not at all.
- `double? lift`: How strong the shadows are, as a multiple of One UI's own; 0 for none.

Has to be true: `corners == null || corners >= 0`; `smooth == null || smooth >= 0`; `headroom == null || (headroom >= 0 && headroom <= 1)`; `glow == null || glow >= 0`; `track == null || track > 0`; `press == null || press >= 0`; `lift == null || lift >= 0`.

## `OneIcon`

An icon with rounded lines.

`OneIcon(icon, …)`

- `OneIconData icon`: The icon.
- `double? size`: Its size; null takes that of the `IconTheme`.
- `Color? color`: Its colour; null takes that of the `IconTheme`.
- `double? weight`: The width of its lines, in the units of its box; null takes 1.75, or less where a component shows it large.
- `String? semanticLabel`: The name for a screen reader.
- `bool? applyTextScaling`: Whether it grows with the text size; null takes the setting of the `IconTheme`, which is yes in One UI.

## Its pieces

`OneDevice`: `desktop`, `mobile`

`OneGlass(…)`: How much of what is behind them shows through dialogs, menus, bars and round buttons above a page.

- `Color? tint`: The colour of these surfaces; null takes that of each component.
- `double? through`: How much of what is behind them shows through; 0 for nothing.
- `double? blur`: How strongly what is behind it is blurred.
- `double? vividness`: How strong the colours behind it are; with 0 they stay as they are.
- `double? edge`: How bright their thin outline is; 0 for none.

Has to be true: `through == null || through >= 0`; `blur == null || blur >= 0`; `vividness == null || vividness >= 0`; `edge == null || edge >= 0`.

`OneGlow(…)`: A soft colour behind a page that is about a person, such as their day or their health.

- `Color? color`: The colour where it is strongest; null makes it from the accent colour.
- `Color? page`: The colour of the page behind it; null takes the theme's.
- `Alignment place = const Alignment(0, 0.54)`: Where on the page it is strongest.

`OneIconData(path, …)`: An icon of One UI: rounded lines or a filled shape, in a box of 24 by 24 unless `box` says otherwise.

- `String path`: The path, as in the `d` of an SVG path.
- `Size box = const Size(24, 24)`: The box that the path is in.
- `bool directional = false`: Whether it is mirrored where the text runs from right to left.
- `bool filled = false`: Whether it is a filled shape and not lines.
