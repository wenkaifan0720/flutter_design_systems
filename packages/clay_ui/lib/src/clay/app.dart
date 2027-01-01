/// The app widget, the host for an app that you already have, a page with a bar
/// at the top, and Claymorphism's page routes.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'device.dart';
import 'navigation.dart';
import 'overlays.dart';
import 'page_transitions.dart';
import 'shared/page_column.dart';
import 'theme.dart';

/// Gives an app Claymorphism's theme, background and toasts. [ClayApp] has it
/// already; in a `MaterialApp`, `CupertinoApp` or `WidgetsApp`, return it from
/// the app's `builder`.
///
/// It uses [theme] or [darkTheme], as [brightness] or the platform says.
///
/// ```dart
/// MaterialApp(builder: (context, child) => ClayHost(child: child!))
/// ```
class ClayHost extends StatelessWidget {
  /// Claymorphism's theme for [child].
  const ClayHost({
    super.key,
    this.theme,
    this.darkTheme,
    this.palette,
    this.brightness,
    this.density,
    this.device,
    required this.child,
  });

  /// The theme in light mode; null uses the [palette].
  final ClayThemeData? theme;

  /// The theme in dark mode; null uses the [palette].
  final ClayThemeData? darkTheme;

  /// The palette of the themes you don't give; null uses
  /// [ClayThemeData.defaultPalette].
  final RawNamedPalette? palette;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  /// How much space the controls take, in light and dark mode; null uses the
  /// themes'.
  final ClayDensity? density;

  /// The device that the components are made for, in both themes: a computer, or a
  /// phone and a tablet. `ClayDevice.adaptive(context)` is the one that the app
  /// runs on. When null, it is that of the theme.
  ///
  /// For a part of a page, set `device` in the theme of the [ClayTheme] around it.
  final ClayDevice? device;

  /// The app.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final wanted = brightness ?? MediaQuery.platformBrightnessOf(context);
    final chosen =
        (wanted == Brightness.dark ? darkTheme : theme) ??
        ClayThemeData.fromPalette(
          palette ?? ClayThemeData.defaultPalette,
          wanted,
        );
    final tight = density;
    final data = tight == null && device == null
        ? chosen
        : chosen.copyWith(density: tight, device: device);
    return RawGradientHost(
      child: AnimatedClayTheme(
        data: data,
        child: ClayToaster(
          child: Builder(
            builder: (context) => AnnotatedRegion<SystemUiOverlayStyle>(
              value: _statusBarOver(ClayTheme.of(context).colors.background),
              child: ColoredBox(
                color: ClayTheme.of(context).colors.background,
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<ClayThemeData>('theme', theme, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<ClayThemeData>(
          'darkTheme',
          darkTheme,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<RawNamedPalette>(
          'palette',
          palette,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<Brightness>(
          'brightness',
          brightness,
          defaultValue: null,
        ),
      )
      ..add(EnumProperty<ClayDevice>('device', device, defaultValue: null))
      ..add(
        DiagnosticsProperty<ClayDensity>(
          'density',
          density,
          defaultValue: null,
        ),
      );
  }
}

// The phone's status bar over [ground]: light signs over a dark page, dark
// ones over a light page.
SystemUiOverlayStyle _statusBarOver(Color ground) {
  final light = ground.computeLuminance() > .18;
  return SystemUiOverlayStyle(
    statusBarColor: const Color(0x00000000),
    statusBarBrightness: light ? Brightness.light : Brightness.dark,
    statusBarIconBrightness: light ? Brightness.dark : Brightness.light,
  );
}

/// An app in Claymorphism, as `CupertinoApp` is one in Cupertino. It brings the
/// theme, the background, the toasts, the page transitions, the scroll bars and
/// the texts of the components in the user's language.
///
/// It uses [theme] or [darkTheme], as [brightness] or the platform says. For
/// Material's or Cupertino's widgets, add their delegates to
/// [localizationsDelegates].
///
/// ```dart
/// ClayApp(home: const ClayScreen(topBar: ClayTopBar(title: Text('Books')), body: ClayGroup(children: [ClayListTile(title: Text('Stoner'))])))
/// ```
class ClayApp extends StatefulWidget {
  /// An app that opens with [home], or with [initialRoute] from [routes].
  const ClayApp({
    super.key,
    this.navigatorKey,
    this.home,
    Map<String, WidgetBuilder> this.routes = const <String, WidgetBuilder>{},
    this.initialRoute,
    this.onGenerateRoute,
    this.onGenerateInitialRoutes,
    this.onUnknownRoute,
    this.onNavigationNotification,
    List<NavigatorObserver> this.navigatorObservers =
        const <NavigatorObserver>[],
    this.builder,
    this.title,
    this.onGenerateTitle,
    this.color,
    this.theme,
    this.darkTheme,
    this.palette,
    this.brightness,
    this.density,
    this.device,
    this.locale,
    this.localizationsDelegates,
    this.localeListResolutionCallback,
    this.localeResolutionCallback,
    this.supportedLocales = const <Locale>[Locale('en', 'US')],
    this.showPerformanceOverlay = false,
    this.showSemanticsDebugger = false,
    this.debugShowCheckedModeBanner = true,
    this.shortcuts,
    this.actions,
    this.restorationScopeId,
    this.scrollBehavior,
  }) : routeInformationProvider = null,
       routeInformationParser = null,
       routerDelegate = null,
       backButtonDispatcher = null,
       routerConfig = null;

  /// An app whose pages come from a [Router], with a [routerConfig] or a
  /// [routerDelegate].
  const ClayApp.router({
    super.key,
    this.routeInformationProvider,
    this.routeInformationParser,
    this.routerDelegate,
    this.backButtonDispatcher,
    this.routerConfig,
    this.onNavigationNotification,
    this.builder,
    this.title,
    this.onGenerateTitle,
    this.color,
    this.theme,
    this.darkTheme,
    this.palette,
    this.brightness,
    this.density,
    this.device,
    this.locale,
    this.localizationsDelegates,
    this.localeListResolutionCallback,
    this.localeResolutionCallback,
    this.supportedLocales = const <Locale>[Locale('en', 'US')],
    this.showPerformanceOverlay = false,
    this.showSemanticsDebugger = false,
    this.debugShowCheckedModeBanner = true,
    this.shortcuts,
    this.actions,
    this.restorationScopeId,
    this.scrollBehavior,
  }) : assert(routerDelegate != null || routerConfig != null),
       navigatorKey = null,
       home = null,
       routes = null,
       initialRoute = null,
       onGenerateRoute = null,
       onGenerateInitialRoutes = null,
       onUnknownRoute = null,
       navigatorObservers = null;

  /// {@macro flutter.widgets.widgetsApp.navigatorKey}
  final GlobalKey<NavigatorState>? navigatorKey;

  /// {@macro flutter.widgets.widgetsApp.home}
  final Widget? home;

  /// The named pages. Each opens with Claymorphism's page transition.
  ///
  /// {@macro flutter.widgets.widgetsApp.routes}
  final Map<String, WidgetBuilder>? routes;

  /// {@macro flutter.widgets.widgetsApp.initialRoute}
  final String? initialRoute;

  /// {@macro flutter.widgets.widgetsApp.onGenerateRoute}
  final RouteFactory? onGenerateRoute;

  /// {@macro flutter.widgets.widgetsApp.onGenerateInitialRoutes}
  final InitialRouteListFactory? onGenerateInitialRoutes;

  /// {@macro flutter.widgets.widgetsApp.onUnknownRoute}
  final RouteFactory? onUnknownRoute;

  /// {@macro flutter.widgets.widgetsApp.onNavigationNotification}
  final NotificationListenerCallback<NavigationNotification>?
  onNavigationNotification;

  /// {@macro flutter.widgets.widgetsApp.navigatorObservers}
  final List<NavigatorObserver>? navigatorObservers;

  /// {@macro flutter.widgets.widgetsApp.routeInformationProvider}
  final RouteInformationProvider? routeInformationProvider;

  /// {@macro flutter.widgets.widgetsApp.routeInformationParser}
  final RouteInformationParser<Object>? routeInformationParser;

  /// {@macro flutter.widgets.widgetsApp.routerDelegate}
  final RouterDelegate<Object>? routerDelegate;

  /// {@macro flutter.widgets.widgetsApp.backButtonDispatcher}
  final BackButtonDispatcher? backButtonDispatcher;

  /// {@macro flutter.widgets.widgetsApp.routerConfig}
  final RouterConfig<Object>? routerConfig;

  /// Builds what goes between Claymorphism and the pages, such as a provider or
  /// a banner. The theme can be read there.
  ///
  /// {@macro flutter.widgets.widgetsApp.builder}
  final TransitionBuilder? builder;

  /// {@macro flutter.widgets.widgetsApp.title}
  final String? title;

  /// {@macro flutter.widgets.widgetsApp.onGenerateTitle}
  final GenerateAppTitle? onGenerateTitle;

  /// The app's colour in the platform's app switcher; null uses the accent
  /// colour of light mode.
  final Color? color;

  /// The theme in light mode; null uses the [palette].
  final ClayThemeData? theme;

  /// The theme in dark mode; null uses the [palette].
  final ClayThemeData? darkTheme;

  /// The palette of the themes you don't give; null uses
  /// [ClayThemeData.defaultPalette].
  final RawNamedPalette? palette;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  /// How much space the controls take, in light and dark mode; null uses the
  /// themes'.
  final ClayDensity? density;

  /// The device that the components are made for, in both themes: a computer, or a
  /// phone and a tablet. `ClayDevice.adaptive(context)` is the one that the app
  /// runs on. When null, it is that of the theme.
  ///
  /// For a part of a page, set `device` in the theme of the [ClayTheme] around it.
  final ClayDevice? device;

  /// {@macro flutter.widgets.widgetsApp.locale}
  final Locale? locale;

  /// Your own localizations. They come before those of ui_core and
  /// Claymorphism.
  ///
  /// {@macro flutter.widgets.widgetsApp.localizationsDelegates}
  final Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates;

  /// {@macro flutter.widgets.widgetsApp.localeListResolutionCallback}
  final LocaleListResolutionCallback? localeListResolutionCallback;

  /// Picks the language from the first language of the device.
  /// [localeListResolutionCallback] comes first.
  final LocaleResolutionCallback? localeResolutionCallback;

  /// The languages of the app. For all languages of ui_core, use
  /// `RawWidgetsLocalizations.supportedLocales`.
  ///
  /// {@macro flutter.widgets.widgetsApp.supportedLocales}
  final Iterable<Locale> supportedLocales;

  /// Whether Flutter's performance overlay shows.
  final bool showPerformanceOverlay;

  /// Whether to show what a screen reader reads, over the app.
  final bool showSemanticsDebugger;

  /// {@macro flutter.widgets.widgetsApp.debugShowCheckedModeBanner}
  final bool debugShowCheckedModeBanner;

  /// {@macro flutter.widgets.widgetsApp.shortcuts}
  final Map<ShortcutActivator, Intent>? shortcuts;

  /// {@macro flutter.widgets.widgetsApp.actions}
  final Map<Type, Action<Intent>>? actions;

  /// {@macro flutter.widgets.widgetsApp.restorationScopeId}
  final String? restorationScopeId;

  /// How the app's scroll views scroll; null uses [ClayScrollBehavior].
  final ScrollBehavior? scrollBehavior;

  @override
  State<ClayApp> createState() => _ClayAppState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<ClayThemeData>('theme', theme, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<ClayThemeData>(
          'darkTheme',
          darkTheme,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<RawNamedPalette>(
          'palette',
          palette,
          defaultValue: null,
        ),
      )
      ..add(
        EnumProperty<Brightness>('brightness', brightness, defaultValue: null),
      )
      ..add(EnumProperty<ClayDevice>('device', device, defaultValue: null))
      ..add(
        DiagnosticsProperty<ClayDensity>(
          'density',
          density,
          defaultValue: null,
        ),
      );
  }
}

class _ClayAppState extends State<ClayApp> {
  // Tab goes through a page to its end before its footer, and brings each
  // control into view.
  final FocusTraversalPolicy _order = RawReadingOrderTraversalPolicy();

  final HeroController _heroes = HeroController();

  @override
  void dispose() {
    _heroes.dispose();
    super.dispose();
  }

  bool get _usesRouter =>
      widget.routerDelegate != null || widget.routerConfig != null;

  // The app's delegates first (the first of a type is the one loaded), then
  // ui_core's words and Flutter's widget words, both in ui_core's languages.
  List<LocalizationsDelegate<dynamic>> get _delegates => [
    ...?widget.localizationsDelegates,
    ...RawWidgetsLocalizations.delegates,
  ];

  Color get _color =>
      widget.color ??
      (widget.theme ??
              (widget.palette == null
                  ? ClayThemeData.clay(Brightness.light)
                  : ClayThemeData.fromPalette(
                      widget.palette!,
                      Brightness.light,
                    )))
          .colors
          .accent;

  Widget _host(BuildContext context, Widget? child) {
    final page = child ?? const SizedBox.shrink();
    final behavior = widget.scrollBehavior;
    // An app's own behaviour stands under the theme's, which would hide it.
    final app = behavior == null
        ? page
        : ScrollConfiguration(behavior: behavior, child: page);
    final own = widget.builder;
    return ClayHost(
      theme: widget.theme,
      darkTheme: widget.darkTheme,
      palette: widget.palette,
      brightness: widget.brightness,
      density: widget.density,
      device: widget.device,
      child: FocusTraversalGroup(
        policy: _order,
        child: own == null
            ? app
            : Builder(builder: (context) => own(context, app)),
      ),
    );
  }

  // A route the navigator builds (home, a named route): a Clay page.
  PageRoute<T> _route<T>(RouteSettings settings, WidgetBuilder builder) =>
      ClayPageRoute<T>(settings: settings, builder: builder);

  @override
  Widget build(BuildContext context) {
    final Widget app = _usesRouter
        ? WidgetsApp.router(
            key: GlobalObjectKey(this),
            routeInformationProvider: widget.routeInformationProvider,
            routeInformationParser: widget.routeInformationParser,
            routerDelegate: widget.routerDelegate,
            routerConfig: widget.routerConfig,
            backButtonDispatcher: widget.backButtonDispatcher,
            onNavigationNotification: widget.onNavigationNotification,
            builder: _host,
            title: widget.title,
            onGenerateTitle: widget.onGenerateTitle,
            color: _color,
            locale: widget.locale,
            localizationsDelegates: _delegates,
            localeListResolutionCallback: widget.localeListResolutionCallback,
            localeResolutionCallback: widget.localeResolutionCallback,
            supportedLocales: widget.supportedLocales,
            showPerformanceOverlay: widget.showPerformanceOverlay,
            showSemanticsDebugger: widget.showSemanticsDebugger,
            debugShowCheckedModeBanner: widget.debugShowCheckedModeBanner,
            shortcuts: widget.shortcuts,
            actions: widget.actions,
            restorationScopeId: widget.restorationScopeId,
          )
        : WidgetsApp(
            key: GlobalObjectKey(this),
            navigatorKey: widget.navigatorKey,
            navigatorObservers: widget.navigatorObservers!,
            pageRouteBuilder: _route,
            home: widget.home,
            routes: widget.routes!,
            initialRoute: widget.initialRoute,
            onGenerateRoute: widget.onGenerateRoute,
            onGenerateInitialRoutes: widget.onGenerateInitialRoutes,
            onUnknownRoute: widget.onUnknownRoute,
            onNavigationNotification: widget.onNavigationNotification,
            builder: _host,
            title: widget.title,
            onGenerateTitle: widget.onGenerateTitle,
            color: _color,
            locale: widget.locale,
            localizationsDelegates: _delegates,
            localeListResolutionCallback: widget.localeListResolutionCallback,
            localeResolutionCallback: widget.localeResolutionCallback,
            supportedLocales: widget.supportedLocales,
            showPerformanceOverlay: widget.showPerformanceOverlay,
            showSemanticsDebugger: widget.showSemanticsDebugger,
            debugShowCheckedModeBanner: widget.debugShowCheckedModeBanner,
            shortcuts: widget.shortcuts,
            actions: widget.actions,
            restorationScopeId: widget.restorationScopeId,
          );
    return ScrollConfiguration(
      behavior:
          widget.scrollBehavior ??
          ClayScrollBehavior(
            (widget.theme ?? ClayThemeData.clay(Brightness.light))
                .colors
                .textSecondary,
          ),
      child: HeroControllerScope(controller: _heroes, child: app),
    );
  }
}

/// A page with a [topBar], a [body] that scrolls and a [footer] for its main
/// button. In a wide window the content is at most 1080 wide, or [maxWidth].
///
/// On a phone the footer is fixed at the bottom. From a width of 600 it follows
/// the body.
///
/// ```dart
/// ClayScreen(topBar: ClayTopBar(title: const Text('Drink water'), leading: ClayTopBar.autoLeading(context)), body: const Text('Eight glasses a day.'))
/// ```
class ClayScreen extends StatelessWidget {
  /// A page with [body].
  const ClayScreen({
    super.key,
    required this.body,
    this.topBar,
    this.footer,
    this.scroll = true,
    this.fullBleed = false,
    this.scrollController,
    this.maxWidth,
  }) : assert(maxWidth == null || maxWidth > 0);

  /// The page's content.
  final Widget body;

  /// The bar at the top, usually a [ClayTopBar].
  final Widget? topBar;

  /// The main button of the page, usually a [ClayButton.filled]. On a phone it
  /// is as wide as the page.
  final Widget? footer;

  /// Whether the page scrolls. If false, [body] gets the height that is left
  /// and can scroll by itself.
  final bool scroll;

  /// Whether [body] fills the width, without the margins of the page.
  final bool fullBleed;

  /// The scroll controller of the page.
  final ScrollController? scrollController;

  /// The largest width of the content; null uses [ClayMetrics.pageWidth]. For a
  /// list or a form, [ClayMetrics.readingWidth] is easier to read. The [topBar]
  /// and the [footer] get the same width. It does nothing for the [body] with
  /// [fullBleed].
  ///
  /// ```dart
  /// ClayScreen(maxWidth: ClayMetrics.readingWidth, topBar: const ClayTopBar(title: Text('Add a book')), body: const Text('Title, author, format.'))
  /// ```
  final double? maxWidth;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final ground = theme.colors.background;
    final own =
        fullBleed || maxWidth == null || maxWidth! >= ClayMetrics.pageWidth
        ? null
        : maxWidth;
    final media = MediaQuery.of(context);
    final width = media.size.width;
    final margin = ClaySpacing.pageMargin(width);
    final sheet =
        RawRoutePresentation.of(context) == RawRoutePresentation.sheet;
    final bar = topBar;
    final foot = footer;
    // What the page keeps clear: the status bar with no bar over it, the
    // home indicator with no footer under it.
    final top = bar == null ? media.padding.top : 0.0;
    final bottom = foot == null ? media.padding.bottom : 0.0;
    final Widget page = fullBleed
        ? body
        : Padding(
            padding: EdgeInsets.fromLTRB(
              margin,
              (bar == null ? ClaySpacing.large : ClaySpacing.small) + top,
              margin,
              ClaySpacing.extraLarge + RawShellInsets.of(context) + bottom,
            ),
            child: body,
          );
    final Widget column = fullBleed
        ? page
        : Align(
            alignment: Alignment.topCenter,
            heightFactor: scroll ? 1 : null,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: ClayMetrics.pageWidth + 2 * margin,
              ),
              child: clayOwnColumn(
                margin: margin,
                maxWidth: own,
                heightFactor: scroll ? 1 : null,
                child: page,
              ),
            ),
          );
    final Widget content = scroll
        ? SingleChildScrollView(
            controller: scrollController,
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: column,
          )
        : column;
    final framed = width >= ClayMetrics.railBreakpoint && !sheet;
    // Beside a rail or a sidebar a scrolling page's footer follows its body,
    // as in a sheet: right under it while the body is shorter than the
    // window, at the window's foot once it is taller.
    final follows = framed && scroll && foot != null;
    // Over a footer the page fades into the ground rather than stopping at
    // a line, as it does above the dock.
    // The body stands in the same place in the tree with a footer and
    // without one: it keeps its scroll and its focus as a footer comes or
    // goes.
    final Widget above = sheet
        ? content
        : Stack(
            fit: follows ? StackFit.loose : StackFit.passthrough,
            children: [
              content,
              if (foot != null)
                PositionedDirectional(
                  start: 0,
                  end: 0,
                  bottom: 0,
                  height: ClaySpacing.large,
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: RawLinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [ground.withValues(alpha: 0), ground],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          );
    // Under the bar the page fades into the ground once it scrolls, as it
    // does over a footer, rather than stopping at an unseen line.
    final Widget under = bar == null || !scroll || sheet
        ? above
        : _FadeUnderBar(ground: ground, child: above);
    final Widget laid = Padding(
      padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
      child: Column(
        mainAxisSize: sheet ? MainAxisSize.min : MainAxisSize.max,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (bar != null) ClayPageColumn(maxWidth: own, child: bar),
          Flexible(
            fit: sheet || follows ? FlexFit.loose : FlexFit.tight,
            child: under,
          ),
          if (foot != null)
            // Toasts stand above the foot, as above the dock, which is kept
            // clear on the page's column (its own, when it has one). On a
            // phone page its key takes the page's width; beside a rail or a
            // sidebar its keys start where the page's column does, under the
            // fields of a form however wide it is.
            Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: ClayMetrics.pageWidth + 2 * margin,
                ),
                child: clayOwnColumn(
                  margin: margin,
                  maxWidth: own,
                  child: RawToasterKeepClear(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        margin,
                        ClaySpacing.medium,
                        margin,
                        ClaySpacing.medium + media.padding.bottom,
                      ),
                      child: framed
                          ? Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: IntrinsicWidth(child: foot),
                            )
                          : sheet
                          ? foot
                          : SizedBox(width: double.infinity, child: foot),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
    // A sheet's clay is its route's; a page stands on the ground.
    return RawStatusBarScrollToTop(
      child: sheet ? laid : ColoredBox(color: ground, child: laid),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('scroll', value: scroll, ifTrue: 'scroll'))
      ..add(FlagProperty('fullBleed', value: fullBleed, ifTrue: 'fullBleed'))
      ..add(DoubleProperty('maxWidth', maxWidth, defaultValue: null))
      ..add(
        DiagnosticsProperty<ScrollController>(
          'scrollController',
          scrollController,
          defaultValue: null,
        ),
      );
  }
}

// The page's fade under its bar: none at the top of the page, the full
// fade once the page has scrolled its height.
class _FadeUnderBar extends StatefulWidget {
  const _FadeUnderBar({required this.ground, required this.child});

  final Color ground;
  final Widget child;

  @override
  State<_FadeUnderBar> createState() => _FadeUnderBarState();
}

class _FadeUnderBarState extends State<_FadeUnderBar> {
  final GlobalKey _page = GlobalKey();
  double _shade = 0;

  // Whether the page has told where it is. It does so after its first frame, and
  // it may come back as far down as it was left: that frame asks it.
  bool _hasTold = false;

  static double _shadeAt(double pixels) =>
      (pixels / ClaySpacing.large).clamp(0.0, 1.0);

  double _opensAt() {
    var shade = 0.0;
    void look(Element element) {
      if (shade > 0 || element.widget is EditableText) return;
      if (element case StatefulElement(
        state: ScrollableState(:final position),
      )) {
        if (position.axis == Axis.vertical && position.hasPixels) {
          shade = _shadeAt(position.pixels);
        }
        return;
      }
      element.visitChildren(look);
    }

    look(_page.currentContext! as Element);
    return shade;
  }

  bool _read(ScrollMetrics metrics, int depth) {
    if (depth != 0 || metrics.axis != Axis.vertical) return false;
    _hasTold = true;
    final shade = _shadeAt(metrics.pixels);
    if (shade != _shade) setState(() => _shade = shade);
    return false;
  }

  @override
  Widget build(BuildContext context) =>
      NotificationListener<ScrollMetricsNotification>(
        onNotification: (n) => _read(n.metrics, n.depth),
        child: NotificationListener<ScrollUpdateNotification>(
          onNotification: (n) => _read(n.metrics, n.depth),
          child: Stack(
            children: [
              KeyedSubtree(key: _page, child: widget.child),
              PositionedDirectional(
                start: 0,
                end: 0,
                top: 0,
                height: ClaySpacing.large,
                child: IgnorePointer(
                  // It is built after the page.
                  child: Builder(
                    builder: (context) {
                      if (!_hasTold) _shade = _opensAt();
                      return DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: RawLinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              widget.ground.withValues(alpha: _shade),
                              widget.ground.withValues(alpha: 0),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      );
}

/// A page for a router, such as go_router, or for a `Navigator` with a list of
/// pages. It opens with Claymorphism's transition, and on iOS a swipe from the
/// edge goes back.
///
/// ```dart
/// ClayPage<void>(key: state.pageKey, child: const HabitPage())
/// ```
class ClayPage<T> extends Page<T> {
  /// A page with [child].
  const ClayPage({
    required this.child,
    this.fullscreenDialog = false,
    super.key,
    super.name,
    super.arguments,
    super.restorationId,
  });

  /// The content, usually a [ClayScreen].
  final Widget child;

  /// Whether it opens as a full-screen dialog, with a close button in place of
  /// back.
  final bool fullscreenDialog;

  @override
  Route<T> createRoute(BuildContext context) {
    Widget current(BuildContext context) {
      // The page as it stands now: a router that updates it in place hands
      // the route the new one.
      final page = ModalRoute.of(context)?.settings;
      return page is ClayPage ? page.child : child;
    }

    return ClayPageRoute<T>(
      settings: this,
      fullscreenDialog: fullscreenDialog,
      builder: current,
    );
  }
}

/// A route that opens a page with Claymorphism's transition. On iOS a swipe
/// from the edge goes back. [ClayApp] uses it for its routes; for a router, use
/// [ClayPage].
///
/// ```dart
/// Navigator.of(context).push(ClayPageRoute<void>(builder: (context) => const ClayScreen(topBar: ClayTopBar(title: Text('Stoner')), body: Text('John Williams'))))
/// ```
class ClayPageRoute<T> extends PageRoute<T> with RawPageRouteTimes<T> {
  /// A route to the page that [builder] builds.
  ClayPageRoute({
    required this.builder,
    super.settings,
    super.fullscreenDialog,
  });

  /// Builds the page.
  final WidgetBuilder builder;

  static const _change = ClayPageTransitionsBuilder();

  // On iOS, the swipe back from the leading edge round it.
  static const _swipe = SwipeBackPageTransitionsBuilder(_change);

  @override
  Duration get motionDuration => _change.transitionDuration;

  @override
  Duration get reverseMotionDuration => _change.reverseTransitionDuration;

  @override
  Color? get barrierColor => null;

  @override
  String? get barrierLabel => null;

  @override
  bool get maintainState => true;

  @override
  bool canTransitionTo(TransitionRoute<dynamic> nextRoute) =>
      nextRoute is PageRoute && !nextRoute.fullscreenDialog;

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => Semantics(
    scopesRoute: true,
    explicitChildNodes: true,
    child: ColoredBox(
      color: ClayTheme.of(context).colors.background,
      child: builder(context),
    ),
  );

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => (RawPlatformScope.of(context) == TargetPlatform.iOS ? _swipe : _change)
      .buildTransitions<T>(this, context, animation, secondaryAnimation, child);
}
