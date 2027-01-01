# Page

## `AntApp`

The app itself: theme, dark theme, page motion, messages. AntApp.router takes a router.

`AntApp(…)`

- `Widget? home`: The first page.
- `Map<String, Widget Function(BuildContext)> routes = const {}`: The pages by their name.
- `String? initialRoute`: The name of the first page.
- `TransitionBuilder? builder`: Builds something around every page, inside the theme.
- `String title = ''`: The name of the app, for the system.
- `GenerateAppTitle? onGenerateTitle`: The name of the app in its language, instead of `title`.
- `Color? color`: The app's colour for the system; white when null.
- `AntThemeData? theme`: The light theme; `AntThemeData.light` when null.
- `AntThemeData? darkTheme`: The dark theme; `AntThemeData.dark` when null.
- `AntDevice? device`: The device whose components are shown, in both themes: a desktop's, a tablet's or a phone's.
- `Brightness? brightness`: Light or dark; when null, as on the device.
- `Locale? locale`: The language; the device's when null.
- `Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates`: The app's own translations, used before those of ui_core.
- `Iterable<Locale> supportedLocales = const [Locale('en', 'US')]`: The languages of the app.
- `ScrollBehavior scrollBehavior = const AntScrollBehavior()`: How the scroll views in the app scroll.
- As in `WidgetsApp`: `navigatorKey`, `onGenerateRoute`, `onGenerateInitialRoutes`, `onUnknownRoute`, `onNavigationNotification`, `navigatorObservers`, `localeListResolutionCallback`, `localeResolutionCallback`, `showPerformanceOverlay`, `showSemanticsDebugger`, `debugShowCheckedModeBanner`, `shortcuts`, `actions`, `restorationScopeId`.

`AntApp.router(…)`: An app whose pages come from a router: give `routerConfig`, or `routerDelegate` and what it needs. Also takes `RouterConfig<Object>? routerConfig`, `RouteInformationProvider? routeInformationProvider`, `RouteInformationParser<Object>? routeInformationParser`, `RouterDelegate<Object>? routerDelegate`, `BackButtonDispatcher? backButtonDispatcher`. Without `navigatorKey`, `home`, `routes`, `initialRoute`, `onGenerateRoute`, `onGenerateInitialRoutes`, `onUnknownRoute`, `navigatorObservers`. Has to be true: `routerConfig != null || routerDelegate != null`.

## `AntHost`

Round every page of an app that stands on another app widget.

`AntHost(…)`

- `required Widget child`: The app's pages.
- `AntThemeData? theme`: The light theme; `AntThemeData.light` when null.
- `AntThemeData? darkTheme`: The dark theme; `AntThemeData.dark` when null.
- `AntDevice? device`: The device whose components are shown, in both themes: a desktop's, a tablet's or a phone's.
- `Brightness? brightness`: Light or dark; when null, as on the device.
- `ScrollBehavior scrollBehavior = const AntScrollBehavior()`: How the scroll views in the app scroll.

## `AntPageRoute`

Pushes a page.

`AntPageRoute<T>(…)`

- `required WidgetBuilder builder`: Builds the page.
- `RouteSettings? settings`: The settings for this route.
- `bool maintainState = true`: Whether the route should remain in memory when it is inactive.
- `bool fullscreenDialog = false`: Whether this page route is a full-screen dialog.
- `bool allowSnapshotting = true`: Whether the route transition will prefer to animate a snapshot of the entering/exiting routes.
- `bool? requestFocus`: When the route state is updated, request focus if the current route is at the top.

## `AntPage`

A page in a router's list of pages.

`AntPage<T>(…)`

- `required Widget child`: The content.
- `bool maintainState = true`: Whether the page keeps its state while another one covers it.
- `bool fullscreenDialog = false`: Whether it is a full-screen dialog: it has no swipe back, and the page below doesn't move when it opens.
- `bool allowSnapshotting = true`: Whether it may be drawn from a snapshot during a transition (`ModalRoute.allowSnapshotting`).
- `bool canPop = true`: When false, blocks the associated route from being popped.
- `PopInvokedWithResultCallback<T> onPopInvoked`: Called after a pop on the associated route was handled.
- `String? name`: The name of the route (e.g., "/settings").
- `Object? arguments`: The arguments passed to this route.

## `AntMenu`

The app's places in an AntSider, or along the top.

`AntMenu<T>(…)`

- `required List<AntMenuItem<T>> items`: The items, in order.
- `required T? value`: The value of the selected item; null for none.
- `required ValueChanged<T>? onChanged`: Called with the value of the pressed item; null disables the items.
- `AntMenuMode mode = AntMenuMode.inline`: Whether it is at the side or at the top.
- `bool? collapsed`: Whether only the icons are shown, in a column 80 wide.
- `bool? dark`: Whether it has white text on a dark background.
- `Set<T>? initiallyOpen`: The values of the submenus that are open at first; when null, those with `value` in them.
- `String? semanticLabel`: The name for a screen reader.

## `AntNavBarAction`

An icon to press in an AntNavBar.

`AntNavBarAction(…)`

- `required Widget icon`: The icon.
- `Widget? label`: A text beside the icon.
- `required String semanticLabel`: The name for a screen reader.
- `required VoidCallback? onPressed`: Called when pressed; null disables it.
- `FocusNode? focusNode`: The focus node; null creates one.

## `showAntConfirm`

Asks before something is done that can't be undone; gives true, false or null.

`showAntConfirm(…)` gives `Future<bool?>`: Opens a question that must be answered.

- `required BuildContext context`: A context inside the app.
- `required Widget title`: The title.
- `Widget? content`: `content` is the text below the title.
- `String? okLabel`: `okLabel` is the label of the main button; null takes a text in the app's language.
- `String? cancelLabel`: The label of the button that cancels.
- `AntConfirmType type = AntConfirmType.confirm`: `type` says what it is about, which gives it its icon and its colour.
- `bool danger = false`: With `danger` the main button is red.
- `String? semanticLabel`: The name for a screen reader.

## `AntActionBar`

What can be done with the rows that are chosen, at the foot of a table.

`AntActionBar(…)`

- `required int count`: How many rows are selected; 0 hides the bar.
- `required String Function(int) label`: Writes the text with the number.
- `required VoidCallback onClear`: Called to select nothing.
- `List<Widget> actions = const []`: Buttons at the end.
- `String? clearLabel`: The name of the close button for a screen reader; "Close" in the app's language when null.
- `required Widget child`: The table or the list.

## Its pieces

`AntConfirmType`: `confirm`, `info`, `success`, `warning`, `error`

`AntDevice`: `desktop`, `tablet`, `mobile`

`AntMenuItem<T>(…)`: An item of an `AntMenu`: a page, a submenu or a group with a title.

- `required T? value`: The value it stands for.
- `required String label`: The label.
- `Widget? icon`: An icon before the label.
- `Widget? extra`: What is at the end of the row, usually a number.
- `bool danger = false`: Whether the item is destructive, such as deleting.
- `bool enabled = true`: Whether it can be selected.
- `List<AntMenuItem<T>>? children`: The items in the submenu or the group.

`AntMenuItem<T>.group(…)`: A title above `children`. Needs `children`. Without `value`, `icon`, `extra`, `danger`, `enabled`.

`AntMenuMode`: `inline`, `horizontal`
