# Page

## `AntApp`

The app itself: theme, dark theme, page motion, messages. AntApp.router takes a router.

`AntApp(…)`

- `GlobalKey<NavigatorState>? navigatorKey`: As `WidgetsApp.navigatorKey`.
- `Widget? home`: The first page.
- `Map<String, Widget Function(BuildContext)> routes = const {}`: The pages by their name.
- `String? initialRoute`: The name of the first page.
- `RouteFactory? onGenerateRoute`: As `WidgetsApp.onGenerateRoute`.
- `InitialRouteListFactory? onGenerateInitialRoutes`: As `WidgetsApp.onGenerateInitialRoutes`.
- `RouteFactory? onUnknownRoute`: As `WidgetsApp.onUnknownRoute`.
- `NotificationListenerCallback<NavigationNotification>? onNavigationNotification`: As `WidgetsApp.onNavigationNotification`.
- `List<NavigatorObserver> navigatorObservers = const []`: As `WidgetsApp.navigatorObservers`.
- `TransitionBuilder? builder`: Builds something around every page, inside the theme.
- `String title = ''`: The name of the app, for the system.
- `GenerateAppTitle? onGenerateTitle`: The name of the app in its language, instead of `title`.
- `Color? color`: The app's colour for the system; white when null.
- `AntThemeData? theme`: The light theme; `AntThemeData.light` when null.
- `AntThemeData? darkTheme`: The dark theme; `AntThemeData.dark` when null.
- `Brightness? brightness`: Light or dark; when null, as on the device.
- `Locale? locale`: The language; the device's when null.
- `Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates`: The app's own translations, used before those of ui_core.
- `LocaleListResolutionCallback? localeListResolutionCallback`: As `WidgetsApp.localeListResolutionCallback`.
- `LocaleResolutionCallback? localeResolutionCallback`: As `WidgetsApp.localeResolutionCallback`.
- `Iterable<Locale> supportedLocales = const [Locale('en', 'US')]`: The languages of the app.
- `bool showPerformanceOverlay = false`: As `WidgetsApp.showPerformanceOverlay`.
- `bool showSemanticsDebugger = false`: As `WidgetsApp.showSemanticsDebugger`.
- `bool debugShowCheckedModeBanner = true`: As `WidgetsApp.debugShowCheckedModeBanner`.
- `Map<ShortcutActivator, Intent>? shortcuts`: As `WidgetsApp.shortcuts`.
- `Map<Type, Action<Intent>>? actions`: As `WidgetsApp.actions`.
- `String? restorationScopeId`: As `WidgetsApp.restorationScopeId`.
- `ScrollBehavior scrollBehavior = const AntScrollBehavior()`: How the scroll views in the app scroll.

`AntApp.router(…)`: An app whose pages come from a router: give `routerConfig`, or `routerDelegate` and what it needs. Also takes `RouterConfig<Object>? routerConfig`, `RouteInformationProvider? routeInformationProvider`, `RouteInformationParser<Object>? routeInformationParser`, `RouterDelegate<Object>? routerDelegate`, `BackButtonDispatcher? backButtonDispatcher`. Without `navigatorKey`, `home`, `routes`, `initialRoute`, `onGenerateRoute`, `onGenerateInitialRoutes`, `onUnknownRoute`, `navigatorObservers`.

## `AntHost`

Round every page of an app that stands on another app widget.

`AntHost(…)`

- `required Widget child`: The app's pages.
- `AntThemeData? theme`: The light theme; `AntThemeData.light` when null.
- `AntThemeData? darkTheme`: The dark theme; `AntThemeData.dark` when null.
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
- `PopInvokedWithResultCallback<T> onPopInvoked = _defaultPopInvokedHandler`: Called after a pop on the associated route was handled.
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

- `required BuildContext context`
- `required Widget title`
- `Widget? content`
- `String? okLabel`
- `String? cancelLabel`
- `AntConfirmType type = AntConfirmType.confirm`
- `bool danger = false`
- `String? semanticLabel`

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

`AntMenuItem<T>(…)`

- `required T? value`: The value it stands for.
- `required String label`: The label.
- `Widget? icon`: An icon before the label.
- `Widget? extra`: What is at the end of the row, usually a number.
- `bool danger = false`: Whether the item is destructive, such as deleting.
- `bool enabled = true`: Whether it can be selected.
- `List<AntMenuItem<T>>? children`: The items in the submenu or the group.

`AntMenuItem<T>.group(…)`: A title above `children`. Without `value`, `icon`, `extra`, `danger`, `enabled`.

`AntMenuMode`: `inline`, `horizontal`
