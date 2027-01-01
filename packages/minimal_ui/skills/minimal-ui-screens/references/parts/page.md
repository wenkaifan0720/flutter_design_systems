# Page

## `MinimalApp`

The app itself: Minimal in light and dark mode, page transitions, toasts.

`MinimalApp(…)`

- `GlobalKey<NavigatorState>? navigatorKey`: The key of the navigator, to open a page from anywhere.
- `Widget? home`: The first page.
- `Map<String, Widget Function(BuildContext)>? routes = const <String, WidgetBuilder>{}`: The pages by their names.
- `String? initialRoute`: The name of the route it starts with.
- `RouteFactory? onGenerateRoute`: Builds a route that isn't in `routes`.
- `InitialRouteListFactory? onGenerateInitialRoutes`: Builds the first routes from `initialRoute`.
- `RouteFactory? onUnknownRoute`: Builds a route for a name that nothing else knows.
- `List<NavigatorObserver>? navigatorObservers = const <NavigatorObserver>[]`: Observers of the navigator.
- `TransitionBuilder? builder`: Wraps all pages, below the theme: for a provider or a banner.
- `String? title`: The app's name in the list of open apps.
- `GenerateAppTitle? onGenerateTitle`: The app's name in the reader's language.
- `NotificationListenerCallback<NavigationNotification>? onNavigationNotification`: Called when it changes whether a navigator can go back, as `WidgetsApp.onNavigationNotification`.
- `Color? color`: The app's colour in the list of open apps; the light theme's accent colour when null.
- `MinimalThemeData? light`: The theme in light mode; `MinimalThemeData.standard` when null.
- `MinimalThemeData? dark`: The theme in dark mode; `MinimalThemeData.standard` when null.
- `Brightness? brightness`: Light or dark; null follows the platform.
- `MinimalDensity? density`: The density in both modes; null keeps each theme's own.
- `MinimalDevice? device`: The device that the components are made for, in both themes: a computer, or a phone and a tablet.
- `MinimalThemeData Function(MinimalThemeData)? customize`: Changes both themes: your own corners or typefaces, as `MinimalHost.customize`.
- `Locale? locale`: The language; null follows the device.
- `Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates`: Your app's own texts.
- `LocaleListResolutionCallback? localeListResolutionCallback`: Chooses the language from the device's list, as `WidgetsApp.localeListResolutionCallback`.
- `LocaleResolutionCallback? localeResolutionCallback`: Chooses the language from the device's first one, as `WidgetsApp.localeResolutionCallback`.
- `Iterable<Locale> supportedLocales = const <Locale>[Locale('en', 'US')]`: The languages of the app.
- `bool showPerformanceOverlay = false`: Whether to show Flutter's performance overlay.
- `bool showSemanticsDebugger = false`: Whether to show what a screen reader reads.
- `bool debugShowCheckedModeBanner = true`: Whether a debug build shows the DEBUG banner.
- `Map<ShortcutActivator, Intent>? shortcuts`: The keyboard shortcuts, in place of `WidgetsApp.defaultShortcuts`; null keeps those.
- `Map<Type, Action<Intent>>? actions`: The actions, in place of `WidgetsApp.defaultActions`; null keeps those.
- `String? restorationScopeId`: The id for restoring the app's state; null restores nothing.
- `ScrollBehavior? scrollBehavior`: How scroll views behave; `MinimalScrollBehavior` when null.

`MinimalApp.router(…)`: An app with a `Router`, such as go_router. Also takes `RouteInformationProvider? routeInformationProvider`, `RouteInformationParser<Object>? routeInformationParser`, `RouterDelegate<Object>? routerDelegate`, `BackButtonDispatcher? backButtonDispatcher`, `RouterConfig<Object>? routerConfig`. Without `navigatorKey`, `home`, `routes`, `initialRoute`, `onGenerateRoute`, `onGenerateInitialRoutes`, `onUnknownRoute`, `navigatorObservers`. Has to be true: `routerDelegate != null || routerConfig != null`.

## `MinimalScaffold`

Every page: its top bar, its body, its footer for the page's buttons.

`MinimalScaffold(…)`

- `required Widget body`: What it holds.
- `Widget? topBar`: The bar at the top, usually a `MinimalAppBar`.
- `Widget? footer`: Something at the bottom, such as a `MinimalActionBar`: at the edge of a phone, below the content on a wider window.
- `Widget? floating`: Something over the content in the bottom corner, such as a button.
- `bool scroll = true`: Whether `body` scrolls.
- `EdgeInsetsGeometry? padding`: The padding of a `body` that scrolls; `MinimalInsets.screen` when null, or a sheet's own.
- `bool fullBleed = false`: Whether `body` reaches behind the status bar and the `topBar`, as for a picture.
- `double? maxWidth`: The most the width of its content can be, with the padding; the content then stands in the middle.

Has to be true: `footer == null || floating == null`.

## `MinimalPageRoute`

Pushes a page.

`MinimalPageRoute<T>(…)`

- `required WidgetBuilder builder`: Builds the page.
- `RouteSettings? settings`: The settings for this route.
- `bool? requestFocus`: When the route state is updated, request focus if the current route is at the top.
- `bool maintainState = true`: Whether the route should remain in memory when it is inactive.
- `bool fullscreenDialog = false`: Whether this page route is a full-screen dialog.
- `bool allowSnapshotting = true`: Whether the route transition will prefer to animate a snapshot of the entering/exiting routes.
- `bool barrierDismissible = false`: Whether you can dismiss this route by tapping the modal barrier.

## `MinimalNavItem`

One of the main pages in the app shell.

`MinimalNavItem(icon, label)`

- `Widget icon`: The icon.
- `String? label`: The label; null only with `MinimalNavItem.iconOnly`.

Has to be true: `label != null`.

`MinimalNavItem.iconOnly(…)`: A page that shows only its icon; a screen reader reads `semanticLabel`. Also takes `required String semanticLabel`, `MinimalBackground background = MinimalBackground.surface`. Without `label`.

`MinimalNavItem.media(…)`: A page on a dark background, such as one with videos.

## `MinimalSection`

A section of a page with its small heading, for what isn't a list.

`MinimalSection(…)`

- `required String title`: The heading, shown in capitals.
- `required Widget child`: Its content.
- `Widget? count`: A number at the end of the heading, such as `2/3`.
- `Widget? actionLabel`: The label of a button at the end of the heading, such as "View all".
- `VoidCallback? onAction`: Called when that button is pressed; null disables it.
- `bool gutter = false`: Whether the heading gets the side padding of the page (`MinimalChromeMetrics.gutter`) or the card, to line up with the rows of a `MinimalListSection`.

## `RawDragArea`

The part of a page in which rows, cards and folders are dragged from one place to another.

`RawDragArea(…)`

- `Iterable<Object> selected = const []`: The `RawDraggable.data` of the things that are selected.
- `bool useRootOverlay = false`: Whether what is dragged is shown in the root overlay and not in the nearest one.
- `RawMotion motion = dragGoesBack`: How a thing that isn't accepted goes back.
- `required Widget child`: The widget with the things and the targets.

## `RawDraggable`

Something of your own that can be dragged in a RawDragArea.

`RawDraggable<T>(…)`

- `required T data`: What the targets get, different for each thing in the area.
- `required String label`: The name of the thing, which a screen reader says as it is moved.
- `required Widget Function(BuildContext, Set<WidgetState>) builder`: Builds the thing for its states: `WidgetState.dragged` in its place while it is dragged, and not only an edge of it, and those of a `RawButton`.
- `Widget? Function(BuildContext, RawDrag<T>)? feedbackBuilder`: Builds what goes along, at most as large as the thing, such as a smaller card with the number of `RawDrag.items`.
- `Set<RawDragEdge> edges = const {}`: The edges that can be moved by themselves in a `RawDragPlaces`.
- `VoidCallback? onPressed`: Called when the thing is pressed; null does nothing.
- `FocusNode? focusNode`: The focus node of the thing.

## `RawDragTarget`

A place of your own that takes what is dragged, such as a bin.

`RawDragTarget<T>(…)`

- `required String label`: The name of the target, which a screen reader says as something comes there.
- `bool Function(RawDrag<T>)? onWillAccept`: Returns whether it accepts a drag; null accepts each one with data of the type `T`.
- `required ValueChanged<RawDrag<T>> onAccept`: Called once with everything that was put here.
- `VoidCallback? onOpen`: Opens a closed folder: called when something has rested on the target for half a second, and with the keyboard for the arrow key into it.
- `required Widget Function(BuildContext, RawDrag<T>?) builder`: Builds the target.

## `MinimalActionBar`

A bar at the bottom of a page, with a total or a count beside the main action.

`MinimalActionBar(…)`

- `Widget? label`: The label of the button.
- `Widget? summary`: The number or text beside the button, such as a total.
- `Widget? detail`: A second line under `summary`.
- `Widget? summaryContent`: Your own content in place of `summary` and `detail`.
- `Widget? action`: Your own button in place of the built-in one.
- `VoidCallback? onPressed`: Called when the button is pressed; null disables it.
- `bool busy = false`: Whether the action is running: the button shows a spinner and can't be pressed.
- `Widget? busyLabel`: The label of the button while it is `busy`; `MinimalLocalizations.working` when null.
- `bool floating = false`: Whether it stands on a card of its own, over the page.

Has to be true: `action != null || label != null`.

## `MinimalLayout`

The widths the layout changes at, and how wide a page's content gets.

## Its pieces

`MinimalBackground`: `surface`, `media`

`MinimalDensity(…)`: How tall and wide controls are, in steps like Flutter's `VisualDensity`: each `vertical` step adds 2 to a control's height, each `horizontal` step 1 to its padding at both sides.

- `double horizontal = 0`: The steps for padding at the sides.
- `double vertical = 0`: The steps for height.

`MinimalDevice`: `desktop`, `mobile`

`RawDrag<T>(…)`: What is dragged, as a `RawDragTarget` and `RawDragPlaces` hear of it.

- `required T taken`: The thing that was taken.
- `required List<T> items`: The things that are dragged: `taken`, or all in `RawDragArea.selected` if it is one of them, in their order there.
- `RawDragEdge? edge`: The edge that is dragged; null if the thing itself is.
- `Offset grab = Offset.zero`: From the top start corner of `taken` to where the pointer holds it, or from its bottom end corner if its end is dragged.

`RawDragEdge`: `start`, `end`
