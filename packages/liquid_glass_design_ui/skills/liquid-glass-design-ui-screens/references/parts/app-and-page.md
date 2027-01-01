# App and page

## `GlassApp`

The app itself: the page's colour under the glass, page motion, toasts.

`GlassApp(…)`

- `GlobalKey<NavigatorState>? navigatorKey`: The navigator's key.
- `Widget? home`: The first page.
- `Map<String, Widget Function(BuildContext)> routes = const {}`: The named pages.
- `String? initialRoute`: The route to open first.
- `RouteFactory? onGenerateRoute`: Builds a route by name.
- `InitialRouteListFactory? onGenerateInitialRoutes`: Builds the routes the app opens with.
- `RouteFactory? onUnknownRoute`: Builds a route no other way could.
- `NotificationListenerCallback<NavigationNotification>? onNavigationNotification`: Hears whether there is a page to go back to.
- `List<NavigatorObserver> navigatorObservers = const []`: The navigator's observers.
- `TransitionBuilder? builder`: Wraps every page, on the glass's ground.
- `String title = ''`: The app's name for the platform.
- `GenerateAppTitle? onGenerateTitle`: The app's name in the language in force; `title` when null.
- `Brightness? brightness`: Light or dark; null follows the platform.
- `GlassDevice? device`: See `GlassHost.device`.
- `bool? windowActive`: See `GlassHost.windowActive`.
- `GlassAccent? accent`: See `GlassHost.accent`.
- `double? tintAmount`: See `GlassHost.tintAmount`.
- `Color? pageColor`: See `GlassHost.pageColor`.
- `TextStyle? textStyle`: See `GlassHost.textStyle`.
- `Locale? locale`: The locale; the platform's when null.
- `Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates`: The app's own localizations; ui_core's words follow them.
- `LocaleListResolutionCallback? localeListResolutionCallback`: Chooses the locale from those the user prefers.
- `LocaleResolutionCallback? localeResolutionCallback`: Chooses the locale where `localeListResolutionCallback` doesn't.
- `Iterable<Locale> supportedLocales = const [Locale('en', 'US')]`: The locales the app speaks.
- `ScrollBehavior? scrollBehavior`: See `GlassHost.scrollBehavior`; `GlassScrollBehavior` when null.
- `bool showPerformanceOverlay = false`: Whether Flutter's bars of how long the frames take show.
- `bool showSemanticsDebugger = false`: Whether the app shows as a screen reader hears it.
- `bool debugShowCheckedModeBanner = true`: Whether the debug banner shows.
- `Map<ShortcutActivator, Intent>? shortcuts`: The app's own shortcuts.
- `Map<Type, Action<Intent>>? actions`: The app's own actions.
- `String? restorationScopeId`: The restoration scope's id.
- `bool glassWithoutWasm = false`: See `GlassHost.glassWithoutWasm`.

`GlassApp.router(…)`: An app of a router: its `routerConfig`, or its parts, of which it needs at least the `routerDelegate`. Also takes `RouterConfig<Object>? routerConfig`, `RouteInformationProvider? routeInformationProvider`, `RouteInformationParser<Object>? routeInformationParser`, `RouterDelegate<Object>? routerDelegate`, `BackButtonDispatcher? backButtonDispatcher`. Without `navigatorKey`, `home`, `routes`, `initialRoute`, `onGenerateRoute`, `onGenerateInitialRoutes`, `onUnknownRoute`, `navigatorObservers`. Has to be true: `routerConfig != null || routerDelegate != null`.

## `GlassPageRoute`

Pushes a page.

`GlassPageRoute<T>(…)`

- `required WidgetBuilder builder`: Builds the page.
- `Key? from`: The key of what on the page before it this one grows out of and goes back into, as iOS's zoom does: a `GlassButton`, a `GlassButtonGroup`, a `GlassSource` round a card, a picture or a row, or a `GlassTabBar.accessory`.
- `Color? pageColor`: The colour under this page, such as the grey of grouped lists; the app's, `GlassHost.pageColor`, when null.
- `RouteSettings? settings`: The settings for this route.
- `bool maintainState = true`: Whether the route should remain in memory when it is inactive.
- `bool fullscreenDialog = false`: Whether this page route is a full-screen dialog.
- `bool? requestFocus`: When the route state is updated, request focus if the current route is at the top.

## `GlassBarRoom`

A page under a bar, told how far down it starts.

`GlassBarRoom(…)`

- `required GlassNavigationBar bar`: The bar over the page.
- `required Widget Function(BuildContext, double) builder`: Builds the page.

## `GlassTabBar`

The app's places at a phone's foot.

`GlassTabBar(…)`

- `required List<GlassTab> tabs`: The tabs, at least two.
- `required int index`: The chosen tab.
- `required ValueChanged<int>? onChanged`: Called when a finger, a key or a screen reader chooses another tab.
- `VoidCallback? onChosenAgain`: Called when the chosen tab is pressed once more, by a finger, a key or a screen reader: bring its page back to the top, or to its first page.
- `GlassKind kind = GlassKind.regular`: Regular or clear glass.
- `Brightness? brightness`: Light or dark; the platform's when null.
- `Color? color`: The colour of the chosen tab: the page's accent when null, and on a `tint` of at least half its strength the names' colour.
- `Color? tint`: The colour of the glass; plain glass when null.
- `String? semanticLabel`: The name for a screen reader.
- `ScrollController? controller`: The page over which the bar lies, for `shrinksOnScroll`.
- `bool shrinksOnScroll = false`: Whether a bar along the bottom gets small as the page of `controller` scrolls down, as `GlassNavigationBar.hidesOnScroll` lets the bar at the top go.
- `bool backOnScrollUp = false`: Whether a bar that `shrinksOnScroll` comes back whole as soon as its page is scrolled back up 16 points, as Apple's documentation has it, and not only at the top.
- `Widget? accessory`: What stands on glass of its own over a bar along the bottom, as wide as it, as a player of what is playing: 48 points high, 8 over the bar.
- `GlassSearchTab? search`: A search tab at the end of a bar along the bottom.
- `GlassMoreTab? more`: The last tab of a bar along the bottom that has more than five places, `search` counted: the bar shows the first four tabs and More, or the first three, search and More.

Has to be true: `!shrinksOnScroll || controller != null`.

`GlassTabBar.strip(…)`: A strip of names along the top of a wide screen, as on an iPad: each tab as wide as its name, the chosen one in bold. Also takes `VoidCallback? onShowSidebar`, `String? showSidebarLabel`. Without `controller`, `shrinksOnScroll`, `backOnScrollUp`, `accessory`, `more`.

`GlassTabBar.rail(…)`: A bar that stands upright at the side of a tablet's or a desktop's window, its tabs one under another: an icon above each name, all of one height. Also takes `Widget? leading`, `Widget? trailing`, `GlassShape? shape`. Without `controller`, `shrinksOnScroll`, `backOnScrollUp`, `accessory`, `search`, `more`.

`GlassTabBar.shownOf(tabs, …)` gives `int`: How many of `tabs`, from the first, a bar along the bottom with a `more` shows, `search` or not: the rest are for the page behind More.

- `List<GlassTab> tabs`: The tabs, at least two.
- `bool search = false`: A search tab at the end of a bar along the bottom.

## `GlassSplitView`

A sidebar, a list and a page beside each other, for a wide window.

`GlassSplitView(…)`

- `required Widget sidebar`: The first column, mostly a `GlassSidebar`, or one that builds it.
- `Widget? content`: The list between the sidebar and the page; two columns when null.
- `required Widget detail`: The page.
- `GlassSplitColumns columns = GlassSplitColumns.automatic`: Which columns show.
- `ValueChanged<GlassSplitColumns>? onColumnsChanged`: Called when Show Sidebar or Hide Sidebar change the columns; the split view follows them on its own as well.
- `String? showSidebarLabel`: What a screen reader says for Show Sidebar; the words of the app's language when null.
- `String? hideSidebarLabel`: What a screen reader says for Hide Sidebar; the words of the app's language when null.
- `String? backLabel`: What a screen reader says for Back, which goes back a column where the columns are a stack; the word of the app's language when null.
- `double sidebarWidth`: How wide the sidebar is with a Mac's sizes (`GlassDevice`) until its edge is dragged, and again after a double click on the edge.
- `double minSidebarWidth`: The least width the sidebar can be dragged to with a Mac's sizes.
- `double maxSidebarWidth`: The largest width the sidebar can be dragged to with a Mac's sizes.
- `ValueChanged<double>? onSidebarWidthChanged`: Called with the sidebar's new width as its edge is dragged or moved by a key.

Has to be true: `minSidebarWidth > 0 && minSidebarWidth <= maxSidebarWidth`.

`GlassSplitView.tabs(…)`: Creates the split view of an app's tabs: `sidebar`, a `GlassSidebar.tabs` or a widget of the app's own that builds one, beside `detail`, the page of the tab chosen. Without `content`, `backLabel`.

`GlassSplitView.showNext(context)` gives `void`: Where the columns are a stack, on a narrow screen, brings up the column after the one at `context`: the list after the sidebar, the page after the list.

- `BuildContext context`: A context inside the app.

## `GlassSidebar`

The app's places down the side of a wide window.

`GlassSidebar<T>(…)`

- `Widget? title`: Its title, in the middle of its head.
- `required List<GlassSidebarSection<T>> sections`: Its places, in sections.
- `required T? value`: The place chosen; none when null.
- `ValueChanged<T>? onChanged`: Called with the place a finger, a click or a key chooses, also for every arrow; nothing can be chosen when null.
- `List<GlassBarItem> actions = const []`: Buttons at the end of its head, on one capsule of glass; a `GlassSplitView` adds the one that hides the sidebar, except on a desktop, where its own stands at the head's start.
- `Brightness? brightness`: Light or dark; null follows the platform.
- `String? semanticLabel`: What a screen reader calls the list of places.

`GlassSidebar<T>.tabs(…)`: Creates the sidebar of an app's tabs, as a tab view's on an iPad: denser than a split view's, 280 points wide, its places 44 apart. Also takes `Widget? header`, `List<Widget> buttons = const []`. Without `title`, `actions`.

## `GlassList`

Groups one under another, scrolling, on the grouped page colour.

`GlassList(…)`

- `required List<Widget> children`: The sections.
- `GlassListStyle style = GlassListStyle.grouped`: Sections on cards, or rows from one side of the page to the other.
- `bool background = true`: Whether it paints the page's colour, the grouped one under cards.
- `ScrollController? controller`: Scrolls it from outside.
- `EdgeInsetsGeometry? padding`: Room round the sections; the system bars' when null.
- `bool shrinkWrap = false`: Whether it is as high as its sections, up to the room there is, as a `ListView.shrinkWrap`: for a `GlassSheet` that is no higher than the form on it.
- `Brightness? brightness`: Light or dark; null follows the platform.

## `GlassDeviceScope`

A phone's design or a Mac's, for a part of the app; `device:` of `GlassApp` is for all of it.

`GlassDeviceScope(…)`

- `required GlassDevice? device`: Whose design the parts have; as without this scope when null.
- `required Widget child`: What has those parts.

## `GlassSource`

Marks a card, a picture or a row that a page or a sheet grows out of.

`GlassSource(…)`

- `required Key key`: Controls how one widget replaces another widget in the tree.
- `GlassShape shape = const GlassShape.rounded(0)`: The outline of `child`, whose corners what grows out of it starts with.
- `required Widget child`: What is marked.

## Its pieces

`GlassDevice`: `mobile`, `desktop`

`GlassKind`: `regular`, `clear`

`GlassListStyle`: `grouped`, `plain`

`GlassMoreTab(…)`: The More tab of a `GlassTabBar` along the bottom, where an app has more places than a phone's bar has room for: five, search counted.

- `required bool open`: Whether the page behind More shows.
- `required VoidCallback onPressed`: Called when More is pressed, chosen or not, and when a search opened from it closes.

`GlassSearchTab(…)`: The search tab of a `GlassTabBar` along the bottom, chosen as the tab after the last of its tabs.

- `String? label`: What the tab is called, and what a screen reader calls its button; "Search", in the app's language, when null.

`GlassSearchTab.field(…)`: Search in the bar: a round button of its own at the bar's end, which opens into a search field with the keyboard when chosen, the tabs folding into the circle of the tab chosen before. Also takes `TextEditingController? controller`, `FocusNode? focusNode`, `String? hintText`, `ValueChanged<String>? onChanged`, `ValueChanged<String>? onSubmitted`.

`GlassShape.capsule()`: The outline of a `Glass`.

`GlassShape.rounded(…)`: A rectangle with corners of `radius` that ease into its sides. Also takes `double radius`, `double? bottom`.

`GlassShape.concentric(…)`: Corners that follow those of what holds the part, as a button in the corner of a card has them: each is as round as the container's there less the distance to the container's sides, the larger of the two. Also takes `double? minimum`, `bool uniform = false`.

`GlassSidebarSection<T>(…)`: Places of a `GlassSidebar` that belong together, under a heading.

- `Widget? title`: Its heading; none when null.
- `required List<GlassSidebarItem<T>> items`: Its places, in reading order.
- `bool expanded = true`: Whether its places show, where `onExpansionChanged` lets a person fold them.
- `ValueChanged<bool>? onExpansionChanged`: Called with the new state when a person folds the section or opens it: by a press anywhere on its heading, by the arrow keys on it or by a screen reader.

Has to be true: `expanded || onExpansionChanged != null`; `onExpansionChanged == null || title != null`.

`GlassSplitColumns`: `automatic`, `all`, `doubleColumn`, `detailOnly`

`GlassTab(…)`: One tab of a `GlassTabBar`.

- `required String label`: Its name, which a screen reader says too.
- `Widget? icon`: Shown above the `label` in a bar along the bottom and on a rail; a strip leaves it out.

Used with it: [`GlassAccent`](glass.md), [`GlassBarItem`](bars.md), [`GlassNavigationBar`](app-bar.md).
