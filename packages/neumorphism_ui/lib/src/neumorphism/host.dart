// What an app's router and shell draw Neumorphism's pages with: the shell's act and the scope its pages read, its pages
// and sheets. The preview a gallery shows a page in and a generated app's tabs are the example's (preview.dart,
// design.shell).
import 'package:flutter/foundation.dart';
import 'package:ui_core/ui_core.dart';
import 'package:flutter/widgets.dart';

import 'localizations.dart';
import 'theme.dart';
import 'chrome_items.dart';
import 'helpers/veil.dart';
import 'helpers/page_motion.dart';

/// The app-level action beside the tabs: a small round key in the tab bar's middle on a phone, the sidebar's wide act on a desktop.
/// A plain moulded key when [accent] is off. A [NeumorphicChromeScope] carries it to the chrome.
@immutable
class NeumorphicShellAction {
  /// Creates a [NeumorphicShellAction].
  const NeumorphicShellAction({
    required this.icon,
    required this.onPressed,
    this.label,
    this.accent = true,
    this.key,
  });

  /// The glyph the action wears.
  final IconData icon;

  /// What the action does, run with a context under the app's navigator (or router).
  final void Function(BuildContext context) onPressed;

  /// What the action does, announced for an icon-only key, and printed beside the glyph on a desktop's sidebar.
  final String? label;

  /// Whether the action is the app's standing invitation, drawn in the accent rather than as a plain moulded key.
  final bool accent;

  /// A key set on the action's hit target, so a test or a driver can find and tap it; null sets none.
  final Key? key;
}

/// What every page under the shell reads: the app's name and its destinations.
///
/// ```dart
/// NeumorphicChromeScope(brand: NeumorphicBrand(name: Text('Home')), nav: const [], selectedIndex: 0, child: Text('Page content'))
/// ```
class NeumorphicChromeScope extends InheritedWidget {
  /// Creates a [NeumorphicChromeScope].
  const NeumorphicChromeScope({
    super.key,
    required this.brand,
    required this.nav,
    required this.selectedIndex,
    this.action,
    required super.child,
  });

  /// The brand displayed by the surrounding chrome.
  final NeumorphicBrand brand;

  /// The navigation destinations available to descendants.
  final List<NeumorphicNavItem> nav;

  /// The zero-based index of the current destination.
  final int selectedIndex;

  /// The primary action available to the surrounding chrome.
  final NeumorphicShellAction? action;

  /// The nearest chrome configuration, or null outside a chrome scope.
  static NeumorphicChromeScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<NeumorphicChromeScope>();
  @override
  bool updateShouldNotify(NeumorphicChromeScope old) =>
      old.selectedIndex != selectedIndex ||
      old.brand != brand ||
      old.nav != nav ||
      old.action != action;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<NeumorphicBrand>('brand', brand))
      ..add(IterableProperty<NeumorphicNavItem>('nav', nav))
      ..add(IntProperty('selectedIndex', selectedIndex))
      ..add(
        DiagnosticsProperty<NeumorphicShellAction>(
          'action',
          action,
          defaultValue: null,
        ),
      );
  }
}

/// The router's page for a route pushed off a root, on the theme's background.
class NeumorphicPage<T> extends Page<T> {
  /// Creates a [NeumorphicPage].
  const NeumorphicPage({required this.child, super.key, super.name});

  /// The content placed inside this component.
  final Widget child;
  @override
  Route<T> createRoute(BuildContext context) {
    final motion = NeumorphicMotion.of(context);
    return _NeumorphicPageRoute<T>(
      settings: this,
      // The look's page change, as a MaterialPageRoute the app pushes under the theme takes it.
      transitionDuration: motion.travel,
      reverseTransitionDuration: motion.leave,
      pageBuilder: (context, _, _) {
        final settings = ModalRoute.of(context)?.settings;
        return ColoredBox(
          color: NeumorphicTheme.of(context).colors.background,
          child: settings is NeumorphicPage<T> ? settings.child : child,
        );
      },
      // On iOS the swipe back from the screen's edge stands round it.
      transitions: neumorphicPageMotionHere(motion),
    );
  }
}

// A router page's route: its page on the ground, changing as the look's routes do, with the route itself handed to
// the change (iOS's swipe back reads it).
class _NeumorphicPageRoute<T> extends PageRouteBuilder<T> {
  _NeumorphicPageRoute({
    required super.settings,
    required super.transitionDuration,
    required super.reverseTransitionDuration,
    required super.pageBuilder,
    required this.transitions,
  });

  final PageTransitionsBuilder transitions;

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
  ) => transitions.buildTransitions<T>(
    this,
    context,
    animation,
    secondaryAnimation,
    child,
  );
}

/// The router's page for a sheet, raised on the root navigator over the shell: from a phone's foot, as a slab in the middle of a desktop.
/// [drawer] stands it as tall as its content. The screen inside derives its close.
/// Its routes are ui_core's, on springs as long as the theme's move: on a phone a [RawBottomSheetRoute] (a finger
/// drags it down and away, the screen's scroll view handing the drag over at its top), on a desktop a
/// [RawModalDialogRoute]; both close on Escape and back, and give the focus back as they close.
class NeumorphicSheetPage<T> extends Page<T> {
  /// Creates a [NeumorphicSheetPage].
  const NeumorphicSheetPage({
    required this.child,
    this.drawer = false,
    this.fullScreen = false,
    super.key,
    super.name,
  });

  /// The content placed inside this component.
  final Widget child;

  /// Whether to present the page as a side drawer.
  final bool drawer;

  /// Whether the sheet occupies the full available height.
  final bool fullScreen;
  @override
  Route<T> createRoute(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final motion = NeumorphicMotion.of(context);
    // Read as it builds: a window that grows takes the sheet with it.
    double most(BuildContext sheetContext) =>
        MediaQuery.heightOf(sheetContext) * .9;
    Widget current(BuildContext sheetContext) {
      final page = ModalRoute.of(sheetContext)?.settings;
      return page is NeumorphicSheetPage ? page.child : child;
    }

    // A sheet on a desktop is a phone-wide panel, so its parts lay out as they do on a phone: one column, phone type.
    Widget card(BuildContext sheetContext, {required bool desk}) {
      final media = MediaQuery.of(sheetContext);
      return MediaQuery(
        data: media.copyWith(
          size: Size(
            media.size.width < 560 ? media.size.width : 560,
            media.size.height,
          ),
        ),
        child: NeumorphicTheme(
          data: t,
          child: RawRoutePresentationScope(
            presentation: RawRoutePresentation.sheet,
            child: ClipRRect(
              borderRadius: desk
                  ? BorderRadius.circular(t.shapes.corner(24).radius)
                  : BorderRadius.vertical(
                      top: Radius.circular(t.shapes.corner(24).radius),
                    ),
              child: ColoredBox(
                color: t.colors.background,
                child: current(sheetContext),
              ),
            ),
          ),
        ),
      );
    }

    if (fullScreen) {
      return PageRouteBuilder<T>(
        settings: this,
        fullscreenDialog: true,
        transitionDuration: motion.move,
        reverseTransitionDuration: motion.leave,
        transitionsBuilder: (context, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
        pageBuilder: (sheetContext, _, _) => Semantics(
          scopesRoute: true,
          explicitChildNodes: true,
          child: RawRoutePresentationScope(
            presentation: RawRoutePresentation.sheet,
            child: ColoredBox(
              color: t.colors.background,
              child: current(sheetContext),
            ),
          ),
        ),
      );
    }
    final barrier = neumorphicVeil(t.colors);
    final stiffness = neumorphicRouteStiffness(t.motion.move);
    final close = NeumorphicLocalizations.of(context).close;
    if (t.desk) {
      return RawModalDialogRoute<T>(
        motion: RawMotion.spring(dampingRatio: 1, stiffness: stiffness),
        settings: this,
        barrierDismissible: true,
        barrierLabel: close,
        barrierColor: barrier,
        builder: (sheetContext, details) => FadeTransition(
          opacity: details.animation,
          child: Center(
            child: SizedBox(
              width: 560,
              height: drawer ? null : most(sheetContext),
              child: ConstrainedBox(
                constraints: BoxConstraints(maxHeight: most(sheetContext)),
                child: card(sheetContext, desk: true),
              ),
            ),
          ),
        ),
      );
    }
    return RawBottomSheetRoute<T>(
      motion: RawMotion.spring(dampingRatio: 1, stiffness: stiffness),
      settings: this,
      barrierColor: barrier,
      barrierLabel: close,
      builder: (sheetContext, details) => PrimaryScrollController(
        controller: details.scrollController,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: most(sheetContext)),
          child: SizedBox(
            height: drawer ? null : most(sheetContext),
            child: card(sheetContext, desk: false),
          ),
        ),
      ),
    );
  }
}
