# Page

## `SketchApp`

The app itself: Sketch in light and dark mode, page motion, toasts.

`SketchApp(…)`

- `SketchThemeData? theme`: The theme in light mode; null uses `SketchThemeData.light`.
- `SketchThemeData? darkTheme`: The theme in dark mode; null uses `SketchThemeData.dark`.
- `Brightness? brightness`: Light or dark; null follows the platform.
- `SketchDevice? device`: The device that the components are made for, in both themes: a computer, or a phone and a tablet.
- `SketchEffects? effects`: The effects in place of those of the themes, such as `SketchEffects.quiet`; null keeps the themes'.
- `TransitionBuilder? builder`: Builds a widget round all pages, inside `SketchTheme`.
- `String? title`: The title.
- `Color? color`: The app's colour in the platform's app switcher; null uses the accent colour of `theme`.
- `Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates`: If you use Material or Cupertino widgets inside it, add their localizations to `localizationsDelegates`.
- `bool showPerformanceOverlay = false`: Turns on a performance overlay.
- `bool showSemanticsDebugger = false`: Turns on an overlay that shows the accessibility information the framework reports.
- `Map<Type, Action<Intent>>? actions`: The actions.
- `ScrollBehavior? scrollBehavior`: How the app's scroll views scroll; null uses `SketchScrollBehavior`.
- As in `WidgetsApp`: `navigatorKey`, `home`, `routes`, `initialRoute`, `onGenerateRoute`, `onGenerateInitialRoutes`, `onUnknownRoute`, `onNavigationNotification`, `navigatorObservers`, `onGenerateTitle`, `locale`, `localeListResolutionCallback`, `localeResolutionCallback`, `supportedLocales`, `debugShowCheckedModeBanner`, `shortcuts`, `restorationScopeId`.

`SketchApp.router(…)`: An app whose pages come from a `Router`, with a `routerConfig` or a `routerDelegate`. Also takes `RouteInformationProvider? routeInformationProvider`, `RouteInformationParser<Object>? routeInformationParser`, `RouterDelegate<Object>? routerDelegate`, `BackButtonDispatcher? backButtonDispatcher`, `RouterConfig<Object>? routerConfig`. Without `navigatorKey`, `home`, `routes`, `initialRoute`, `onGenerateRoute`, `onGenerateInitialRoutes`, `onUnknownRoute`, `navigatorObservers`. Has to be true: `routerDelegate != null || routerConfig != null`.

## `SketchScreen`

Every page: its top bar, its scrolling body, its footer for a form's Save.

`SketchScreen(…)`

- `required Widget body`: The page's content.
- `Widget? topBar`: The bar at the top, usually a `SketchAppBar`.
- `Widget? footer`: Buttons at the bottom, such as Save.
- `bool scroll = true`: Whether the page scrolls.
- `bool fullBleed = false`: Whether `body` fills the width, without the margins of the page.
- `double? maxWidth`: The largest width of the content; null uses the style's, or else `pageWidth`.
- `AlignmentGeometry alignment = Alignment.topCenter`: Where the content is in a window that is wider than it; in the middle by default.
- `ScrollController? scrollController`: The scroll controller of the page.

## `SketchPageRoute`

Pushes a page.

`SketchPageRoute<T>(…)`

- `required WidgetBuilder builder`: Builds the page.
- `bool maintainState = true`: Whether the route should remain in memory when it is inactive.
- `RouteSettings? settings`: The settings for this route.
- `bool fullscreenDialog = false`: Whether this page route is a full-screen dialog.
- `bool allowSnapshotting = true`: Whether the route transition will prefer to animate a snapshot of the entering/exiting routes.
- `bool? requestFocus`: When the route state is updated, request focus if the current route is at the top.
- `bool barrierDismissible = false`: Whether you can dismiss this route by tapping the modal barrier.

## `SketchDestination`

One place of the app shell.

`SketchDestination(…)`

- `required Widget icon`: The icon.
- `required String label`: Its name.

## `SketchPaper`

The sheet a page is drawn on: plain, ruled, squared, dotted or a picture.

`SketchPaper.ruled(…)`

- `double gap = 28`: The distance between two lines or dots.
- `double? margin = 64`: How far the margin line is from the start; null shows none.
- `double lineWidth = 1`: The width of the lines.
- `Color? color`: The colour of the paper; null uses `SketchColors.paper`.
- `Color? lineColor`: The colour of the lines and dots; null uses `SketchColors.hairline`.
- `Color? marginColor`: The colour of the margin line; null uses `SketchColors.danger` at half its opacity.

`SketchPaper.grid(…)`: Squares with a width of `gap`. Without `margin`, `marginColor`.

`SketchPaper.dots(…)`: Dots, `gap` apart. Without `margin`, `marginColor`.

`SketchPaper.image(…)`: An `image` over the `color`. Also takes `DecorationImage image`. Without `gap`, `margin`, `lineWidth`, `lineColor`, `marginColor`.

## Its pieces

`SketchDevice`: `desktop`, `mobile`

`SketchEffects(…)`: How strongly Sketch looks drawn by hand: how much its lines wobble, how it fills surfaces with lines, and some of its movements.

- `double wobble = 1`: How much the lines, circles and icons wobble: 0 is not at all, 1 is the default, and 2 is twice as much.
- `double bowing = 0`: How much a line curves along its length: 0, the default, is not at all, and 1 is about a hundredth of its length.
- `double overshoot = 1`: How far a line runs past a corner: 0 is not at all, 1 is the default, and 2 is twice as far.
- `SketchSecondPass secondPass = SketchSecondPass.apart`: How a stronger outline is drawn.
- `SketchHatch hatch = SketchHatch.dense`: The lines that fill a surface.
- `bool drawOn = true`: Whether check marks and the line for the keyboard focus are drawn from their start.
- `bool pageTravel = true`: Whether a new page moves up as it opens.
- `bool tilt = true`: Whether a dialog turns a little as it opens.
