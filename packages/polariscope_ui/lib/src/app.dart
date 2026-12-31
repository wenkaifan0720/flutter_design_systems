import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'first_use.dart';
import 'material/resting.dart';
import 'material/program.dart';
import 'parts/toast.dart';
import 'theme/effects.dart';
import 'theme/theme.dart';

/// Sets up Polariscope around [child]: the theme for light or dark mode, the
/// background, the text style, and a place for toasts.
///
/// [PolariscopeApp] has one. An app with another `WidgetsApp` puts one into its
/// `builder`.
///
/// {@category Theme}
class PolariscopeHost extends StatelessWidget {
  /// Shows [child] with [theme] in light mode and [darkTheme] in dark mode.
  const PolariscopeHost({
    super.key,
    required this.child,
    this.theme,
    this.darkTheme,
    this.brightness,
    this.effects,
  });

  /// The app.
  final Widget child;

  /// The theme in light mode; Polariscope's own when null.
  final PolariscopeThemeData? theme;

  /// The theme in dark mode; Polariscope's own when null.
  final PolariscopeThemeData? darkTheme;

  /// Light or dark; when null, as on the device.
  final Brightness? brightness;

  /// How strongly the materials shine, in place of the theme's; null keeps the
  /// theme's.
  final PolariscopeEffects? effects;

  @override
  Widget build(BuildContext context) {
    final wanted = brightness ?? MediaQuery.platformBrightnessOf(context);
    var data = wanted == Brightness.dark
        ? darkTheme ?? PolariscopeThemeData.dark()
        : theme ?? PolariscopeThemeData.light();
    final dial = effects;
    if (dial != null) data = data.copyWith(effects: dial);
    final themed = PolariscopeTheme(
      data: data,
      child: RestingScope(
        child: Builder(
          builder: (context) => AnnotatedRegion<SystemUiOverlayStyle>(
            value: _statusBarOver(data.colors.stage),
            child: ColoredBox(
              color: data.colors.stage,
              child: PolariscopeOpening(
                enabled: polariscopeHoldsFirstFrame,
                child: PolariscopeFirstUse(
                  child: DefaultTextStyle(
                    style: data.textTheme.body,
                    child: IconTheme(
                      // A mark beside words grows with the reader's text, as
                      // they do.
                      data: IconThemeData(
                        color: data.colors.ink,
                        size: 20,
                        applyTextScaling: true,
                      ),
                      child: PolariscopeToaster(child: child),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    // Polariscope's floors, unless the app declared its own.
    return RawTapTargets.maybeOf(context) == null
        ? RawTapTargetScope(targets: PolariscopeTheme.tapTargets, child: themed)
        : themed;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      EnumProperty<Brightness>('brightness', brightness, defaultValue: null),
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

/// An app in Polariscope: a [WidgetsApp] with the theme, toasts, page
/// transitions and localizations.
///
/// On the web it shows nothing until the material is ready, for at most three
/// seconds. The page's own loading screen stays until then.
///
/// ```dart
/// void main() => runApp(
///   PolariscopeApp(
///     title: 'Stint',
///     theme: PolariscopeThemeData.light(),
///     darkTheme: PolariscopeThemeData.dark(),
///     home: const Today(),
///   ),
/// );
/// ```
///
/// {@category Theme}
class PolariscopeApp extends StatefulWidget {
  /// An app that navigates with a [Navigator].
  const PolariscopeApp({
    super.key,
    this.navigatorKey,
    this.home,
    this.routes = const {},
    this.initialRoute,
    this.onGenerateRoute,
    this.onUnknownRoute,
    this.navigatorObservers = const [],
    this.builder,
    this.title = '',
    this.theme,
    this.darkTheme,
    this.brightness,
    this.effects,
    this.locale,
    this.localizationsDelegates,
    this.supportedLocales = const [Locale('en', 'US')],
    this.debugShowCheckedModeBanner = true,
    this.shortcuts,
    this.actions,
    this.restorationScopeId,
  }) : routerConfig = null;

  /// An app that navigates with a [routerConfig].
  const PolariscopeApp.router({
    super.key,
    required RouterConfig<Object> this.routerConfig,
    this.builder,
    this.title = '',
    this.theme,
    this.darkTheme,
    this.brightness,
    this.effects,
    this.locale,
    this.localizationsDelegates,
    this.supportedLocales = const [Locale('en', 'US')],
    this.debugShowCheckedModeBanner = true,
    this.shortcuts,
    this.actions,
    this.restorationScopeId,
  }) : navigatorKey = null,
       home = null,
       routes = const {},
       initialRoute = null,
       onGenerateRoute = null,
       onUnknownRoute = null,
       navigatorObservers = const [];

  /// The key of the [Navigator].
  final GlobalKey<NavigatorState>? navigatorKey;

  /// The first page.
  final Widget? home;

  /// The named routes.
  final Map<String, WidgetBuilder> routes;

  /// The name of the first route.
  final String? initialRoute;

  /// Builds a route that isn't in [routes].
  final RouteFactory? onGenerateRoute;

  /// Builds a route when nothing else does.
  final RouteFactory? onUnknownRoute;

  /// The observers of the [Navigator].
  final List<NavigatorObserver> navigatorObservers;

  /// The router, for [PolariscopeApp.router].
  final RouterConfig<Object>? routerConfig;

  /// Builds something around every page, inside the theme.
  final TransitionBuilder? builder;

  /// The app's name, which the platform shows.
  final String title;

  /// The theme in light mode; Polariscope's own when null.
  final PolariscopeThemeData? theme;

  /// The theme in dark mode; Polariscope's own when null.
  final PolariscopeThemeData? darkTheme;

  /// Light or dark; when null, as on the device.
  final Brightness? brightness;

  /// How strongly the materials shine, in place of the themes'; null keeps the
  /// themes'.
  final PolariscopeEffects? effects;

  /// The app's language; null follows the platform.
  final Locale? locale;

  /// The app's localizations, before those of ui_core.
  final Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates;

  /// The languages the app supports.
  final Iterable<Locale> supportedLocales;

  /// Whether debug builds show a banner.
  final bool debugShowCheckedModeBanner;

  /// The app's keyboard shortcuts; null uses Flutter's.
  final Map<ShortcutActivator, Intent>? shortcuts;

  /// The app's actions; null uses Flutter's.
  final Map<Type, Action<Intent>>? actions;

  /// The id under which the app's state is restored; null doesn't restore it.
  final String? restorationScopeId;

  @override
  State<PolariscopeApp> createState() => _PolariscopeAppState();
}

class _PolariscopeAppState extends State<PolariscopeApp> {
  // Tab brings the control it goes to into view, whichever way that is.
  final FocusTraversalPolicy _order = ReadingOrderTraversalPolicy(
    requestFocusCallback: rawFocusInView,
  );

  final RestingWindows _windows = RestingWindows();

  @override
  void initState() {
    super.initState();
    holdFirstFrameUntilPolariscopeIsWarm();
    // A widget test in a browser does without: the material would never come.
    if (!kIsWeb || polariscopeHoldsFirstFrame) {
      unawaited(PolariscopeMaterial.warmUp());
    }
  }

  List<LocalizationsDelegate<dynamic>> get _delegates => [
    ...?widget.localizationsDelegates,
    ...RawWidgetsLocalizations.delegates,
  ];

  Widget _host(BuildContext context, Widget? child) {
    final builder = widget.builder;
    return PolariscopeHost(
      theme: widget.theme,
      darkTheme: widget.darkTheme,
      brightness: widget.brightness,
      effects: widget.effects,
      child: FocusTraversalGroup(
        policy: _order,
        child: builder == null
            ? child ?? const SizedBox()
            : builder(context, child),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final wanted =
        widget.brightness ?? MediaQuery.platformBrightnessOf(context);
    final data =
        (wanted == Brightness.dark ? widget.darkTheme : widget.theme) ??
        (wanted == Brightness.dark
            ? PolariscopeThemeData.dark()
            : PolariscopeThemeData.light());
    final color = data.colors.key;
    final config = widget.routerConfig;
    return config != null
        ? WidgetsApp.router(
            key: GlobalObjectKey(this),
            routerConfig: config,
            builder: _host,
            title: widget.title,
            color: color,
            locale: widget.locale,
            localizationsDelegates: _delegates,
            supportedLocales: widget.supportedLocales,
            debugShowCheckedModeBanner: widget.debugShowCheckedModeBanner,
            shortcuts: widget.shortcuts,
            actions: widget.actions,
            restorationScopeId: widget.restorationScopeId,
          )
        : WidgetsApp(
            key: GlobalObjectKey(this),
            navigatorKey: widget.navigatorKey,
            navigatorObservers: [...widget.navigatorObservers, _windows],
            pageRouteBuilder: <T>(
              RouteSettings settings,
              WidgetBuilder builder,
            ) => PolariscopePageRoute<T>(settings: settings, builder: builder),
            home: widget.home,
            routes: widget.routes,
            initialRoute: widget.initialRoute,
            onGenerateRoute: widget.onGenerateRoute,
            onUnknownRoute: widget.onUnknownRoute,
            builder: _host,
            title: widget.title,
            color: color,
            locale: widget.locale,
            localizationsDelegates: _delegates,
            supportedLocales: widget.supportedLocales,
            debugShowCheckedModeBanner: widget.debugShowCheckedModeBanner,
            shortcuts: widget.shortcuts,
            actions: widget.actions,
            restorationScopeId: widget.restorationScopeId,
          );
  }
}

/// A page that slides in from the end, over the page before it.
///
/// With Reduce Motion on it appears at once. On iOS a swipe from the edge goes
/// back.
///
/// {@category Navigation}
class PolariscopePageRoute<T> extends PageRoute<T> with RawPageRouteTimes<T> {
  /// A route showing [builder]'s page.
  PolariscopePageRoute({
    required this.builder,
    super.settings,
    this.maintainState = true,
  });

  /// Builds the page.
  final WidgetBuilder builder;

  @override
  final bool maintainState;

  @override
  Color? get barrierColor => null;

  @override
  String? get barrierLabel => null;

  @override
  bool get opaque => true;

  @override
  Duration get motionDuration => const Duration(milliseconds: 320);

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => RawStatusBarScrollToTop(child: builder(context));

  // An iPhone's swipe back from the start edge round it.
  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    const change = _PolariscopePageTransitions();
    final builder = RawPlatformScope.of(context) == TargetPlatform.iOS
        ? const SwipeBackPageTransitionsBuilder(change)
        : change;
    return builder.buildTransitions<T>(
      this,
      context,
      animation,
      secondaryAnimation,
      child,
    );
  }
}

class _PolariscopePageTransitions extends PageTransitionsBuilder {
  const _PolariscopePageTransitions();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final page = ColoredBox(
      color: PolariscopeTheme.of(context).colors.stage,
      child: child,
    );
    if (rawReduceMotionOf(context)) return page;
    const ease = Cubic(0.2, 0.7, 0.25, 1);
    final direction = Directionality.of(context);
    return SlideTransition(
      position: Tween<Offset>(
        begin: const Offset(1, 0),
        end: Offset.zero,
      ).animate(animation.drive(CurveTween(curve: ease))),
      textDirection: direction,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: Offset.zero,
          end: const Offset(-0.25, 0),
        ).animate(secondaryAnimation.drive(CurveTween(curve: ease))),
        textDirection: direction,
        child: page,
      ),
    );
  }
}

/// Whether the app shows nothing until the material is ready, which only a
/// browser needs. A widget test doesn't wait, as time stands still there.
@visibleForTesting
bool polariscopeHoldsFirstFrame =
    kIsWeb && WidgetsBinding.instance is WidgetsFlutterBinding;

bool _heldFirstFrame = false;

/// Shows nothing until the material is ready, once, for at most three seconds.
/// [PolariscopeApp] calls it.
@visibleForTesting
void holdFirstFrameUntilPolariscopeIsWarm() {
  if (!polariscopeHoldsFirstFrame ||
      _heldFirstFrame ||
      PolariscopeMaterial.isWarm) {
    return;
  }
  _heldFirstFrame = true;
  final binding = RendererBinding.instance..deferFirstFrame();
  var held = true;
  void allow() {
    if (!held) return;
    held = false;
    binding.allowFirstFrame();
  }

  final limit = Timer(const Duration(seconds: 3), allow);
  PolariscopeMaterial.warmUp().whenComplete(() {
    limit.cancel();
    allow();
  });
}
