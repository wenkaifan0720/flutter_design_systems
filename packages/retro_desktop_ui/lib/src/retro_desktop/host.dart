// What an app's router and shell draw Retro Desktop's pages with: its pages and sheets, and the chrome's scope its
// pages read. The preview a gallery shows a page in, the shell's action and a generated app's tabs are the example's
// (preview.dart, design.shell).

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'parts/face.dart';
import 'parts/modal.dart';

import 'package:ui_core/ui_core.dart';

import 'theme.dart';
import 'desk.dart' show RetroDesktopDesk;
import 'behavior.dart';
import 'places.dart';

/// What every page under the shell reads: the app's name and its places.
///
/// ```dart
/// RetroDesktopChromeScope(brand: 'Workspace', nav: const [RetroDesktopNavItem(label: 'Files', short: 'Files', icon: Icon(RetroDesktopGlyphs.folder))], active: 0, child: const Text('Files'))
/// ```
class RetroDesktopChromeScope extends InheritedWidget {
  /// Creates a [RetroDesktopChromeScope].
  const RetroDesktopChromeScope({
    super.key,
    required this.brand,
    required this.nav,
    required this.active,
    this.action,
    this.utility = const [],
    this.initials,
    this.shellDrawn = false,
    required super.child,
  });

  /// The brand content shown in the desktop chrome.
  final String brand;

  /// The navigation content for this shell.
  final List<RetroDesktopNavItem> nav;

  /// The index of the active place in [nav].
  final int active;

  /// The app's one act, at the menu bar's end on a desk and in the middle of a phone's strip.
  final RetroDesktopAppAction? action;

  /// The shell's facts, at the end of each page's menu bar on a phone.
  final List<RetroDesktopUtility> utility;

  /// The shell's account letters, at the end of each page's menu bar on a phone.
  final String? initials;

  /// Whether a `RetroDesktopAppShell` draws the menu bar on a desk, so each page draws only its own bar under it.
  final bool shellDrawn;

  /// Returns the nearest matching scope, or null when none is installed.
  static RetroDesktopChromeScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<RetroDesktopChromeScope>();
  @override
  bool updateShouldNotify(RetroDesktopChromeScope old) =>
      old.active != active ||
      old.brand != brand ||
      old.nav != nav ||
      old.action != action ||
      old.utility != utility ||
      old.initials != initials ||
      old.shellDrawn != shellDrawn;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('brand', brand))
      ..add(IterableProperty<RetroDesktopNavItem>('nav', nav))
      ..add(IntProperty('active', active))
      ..add(
        DiagnosticsProperty<RetroDesktopAppAction>(
          'action',
          action,
          defaultValue: null,
        ),
      )
      ..add(IterableProperty<RetroDesktopUtility>('utility', utility))
      ..add(StringProperty('initials', initials, defaultValue: null))
      ..add(
        FlagProperty('shellDrawn', value: shellDrawn, ifTrue: 'shell drawn'),
      );
  }
}

/// The router's page for a route pushed off a root, on the desk.
class RetroDesktopPage<T> extends Page<T> {
  /// A page with neutral Flutter navigation data.
  const RetroDesktopPage({super.key, super.name, required this.child});

  /// The page content.
  final Widget child;
  @override
  Route<T> createRoute(BuildContext context) => _RetroDesktopPageRoute<T>(
    settings: this,
    motion: RetroDesktopMotion.of(context),
    pageBuilder: (context, animation, secondaryAnimation) {
      final page = ModalRoute.of(context)?.settings;
      return RetroDesktopDesk(
        child: page is RetroDesktopPage<T> ? page.child : child,
      );
    },
  );
}

class _RetroDesktopPageRoute<T> extends PageRouteBuilder<T> {
  _RetroDesktopPageRoute({
    required this.motion,
    required super.pageBuilder,
    super.settings,
    super.fullscreenDialog,
  }) : super(
         transitionDuration: motion.travel,
         reverseTransitionDuration: motion.leave,
       );
  final RetroDesktopTimings motion;
  CurvedAnimation? _curve;

  // A screen reader hears the page as a new screen, as on a MaterialPageRoute.
  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => Semantics(
    scopesRoute: true,
    explicitChildNodes: true,
    child: super.buildPage(context, animation, secondaryAnimation),
  );

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => FadeTransition(
    opacity: _curve ??= CurvedAnimation(
      parent: animation,
      curve: motion.travelCurve,
      reverseCurve: motion.leaveCurve,
    ),
    child: child,
  );
  @override
  void dispose() {
    _curve?.dispose();
    super.dispose();
  }
}

/// The router's page for a sheet, raised on the root navigator over the shell: from a phone's foot, as a window in the
/// middle of a desktop. [drawer] stands it as tall as its content. The screen inside derives its close.
class RetroDesktopSheetPage<T> extends Page<T> {
  /// Creates a [RetroDesktopSheetPage].
  const RetroDesktopSheetPage({
    required this.child,
    this.drawer = false,
    this.fullScreen = false,
    super.key,
    super.name,
  });

  /// The widget displayed inside this part.
  final Widget child;

  /// Whether the sheet stands only as tall as its content, rather than most of the screen.
  final bool drawer;

  /// Whether this surface occupies the full screen.
  final bool fullScreen;
  @override
  Route<T> createRoute(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    // Read as it builds: a window that grows takes the sheet with it.
    double most(BuildContext sheetContext) =>
        MediaQuery.heightOf(sheetContext) * .9;
    Widget current(BuildContext sheetContext) {
      final page = ModalRoute.of(sheetContext)?.settings;
      return page is RetroDesktopSheetPage ? page.child : child;
    }

    // A sheet on a desktop is a phone-wide panel, so its parts lay out as they do on a phone: one column, phone type.
    Widget card(BuildContext sheetContext) {
      final media = MediaQuery.of(sheetContext);
      final currentTheme = RetroDesktopTheme.of(sheetContext);
      return MediaQuery(
        data: media.copyWith(
          size: Size(
            media.size.width < 560 ? media.size.width : 560,
            media.size.height,
          ),
        ),
        child: RetroDesktopTheme(
          data: currentTheme,
          child: RawRoutePresentationScope(
            presentation: RawRoutePresentation.sheet,
            child: retroDesktopSurface(
              states: const {},
              component: currentTheme.sheetTheme,
              scale: RetroDesktopSurfaceScale.window,
              padding: EdgeInsets.zero,
              child: current(sheetContext),
            ),
          ),
        ),
      );
    }

    if (fullScreen) {
      return _RetroDesktopPageRoute<T>(
        settings: this,
        fullscreenDialog: true,
        motion: RetroDesktopMotion.of(context),
        pageBuilder: (sheetContext, _, _) => RawRoutePresentationScope(
          presentation: RawRoutePresentation.sheet,
          child: ColoredBox(
            color: RetroDesktopTheme.of(sheetContext).colors.platinum,
            child: current(sheetContext),
          ),
        ),
      );
    }
    final motion = RetroDesktopMotion.of(context);
    if (t.desk) {
      return _SheetWindowRoute<T>(
        settings: this,
        barrierLabel: RawWidgetsLocalizations.of(context).closeButtonLabel,
        time: motion.raise,
        builder: (sheetContext, _) => Center(
          child: SizedBox(
            width: 560,
            height: drawer ? null : most(sheetContext),
            child: ConstrainedBox(
              constraints: BoxConstraints(maxHeight: most(sheetContext)),
              child: card(sheetContext),
            ),
          ),
        ),
      );
    }
    // ui_core's sheet keeps the panel above the on-screen keyboard and follows a finger that drags it closed.
    return _SheetFootRoute<T>(
      settings: this,
      barrierLabel: RawWidgetsLocalizations.of(context).closeButtonLabel,
      time: motion.travel,
      builder: (sheetContext, _) => ConstrainedBox(
        constraints: BoxConstraints(maxHeight: most(sheetContext)),
        child: SizedBox(
          height: drawer ? null : most(sheetContext),
          child: card(sheetContext),
        ),
      ),
    );
  }
}

// A sheet page's window on a desk and its panel on a phone take the front from the window under them, on ui_core's
// routes: focus taken and given back, Tab kept inside, Escape and a press outside closing it. Each stands at once while
// the theme's time is zero (the default and Reduce Motion), else moves on ui_core's spring within it. Nothing behind
// is dimmed (the look's stacking law).
class _SheetWindowRoute<T> extends RawModalDialogRoute<T>
    with RetroDesktopModalRoute<T>, RetroDesktopRouteStill<T> {
  _SheetWindowRoute({
    required super.builder,
    required Duration time,
    super.settings,
    super.barrierLabel,
  }) : retroDesktopTime = time,
       super(
         barrierDismissible: true,
         barrierColor: const Color(0x00000000),
         motion: RawMotion.spring(
           dampingRatio: 1,
           stiffness: retroDesktopRouteStiffness(time),
         ),
       );

  @override
  final Duration retroDesktopTime;
}

class _SheetFootRoute<T> extends RawBottomSheetRoute<T>
    with RetroDesktopModalRoute<T>, RetroDesktopRouteStill<T> {
  _SheetFootRoute({
    required super.builder,
    required Duration time,
    super.settings,
    super.barrierLabel,
  }) : retroDesktopTime = time,
       super(
         barrierColor: const Color(0x00000000),
         motion: RawMotion.spring(
           dampingRatio: 1,
           stiffness: retroDesktopRouteStiffness(time),
         ),
       );

  @override
  final Duration retroDesktopTime;
}
