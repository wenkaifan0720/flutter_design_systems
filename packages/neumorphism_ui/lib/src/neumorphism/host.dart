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

/// The main action of an app, such as to add something: a round button in the bar of a phone, or a wide one in the
/// sidebar.
@immutable
class NeumorphicShellAction {
  /// An action with [icon] that calls [onPressed].
  const NeumorphicShellAction({
    required this.icon,
    required this.onPressed,
    this.label,
    this.accent = true,
    this.key,
  });

  /// The icon.
  final IconData icon;

  /// Called when it is pressed, with a context below the app's navigator.
  final void Function(BuildContext context) onPressed;

  /// The label. The sidebar shows it, and a screen reader reads it everywhere.
  final String? label;

  /// Whether the button has the accent colour.
  final bool accent;

  /// The key of the button, such as for a test.
  final Key? key;
}

/// Gives the pages inside it the name of the app, its destinations and its main action. Each [NeumorphicScaffold] then
/// shows them in a sidebar, in a window of 1024 or wider.
///
/// For the navigation of an app, a [NeumorphicAppShell] is simpler, and it has a bar for a phone too.
///
/// ```dart
/// NeumorphicChromeScope(brand: NeumorphicBrand(name: Text('Home')), nav: const [], selectedIndex: 0, child: Text('Page content'))
/// ```
class NeumorphicChromeScope extends InheritedWidget {
  /// A scope with [brand] and [nav].
  const NeumorphicChromeScope({
    super.key,
    required this.brand,
    required this.nav,
    required this.selectedIndex,
    this.action,
    required super.child,
  });

  /// The name of the app, with its mark.
  final NeumorphicBrand brand;

  /// The app's destinations.
  final List<NeumorphicNavItem> nav;

  /// The index of the selected destination.
  final int selectedIndex;

  /// The main action of the app.
  final NeumorphicShellAction? action;

  /// The nearest one, or null.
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

/// A page for a router, or for a `Navigator` with a list of pages. It opens with Neumorphism's transition.
class NeumorphicPage<T> extends Page<T> {
  /// A page with [child].
  const NeumorphicPage({required this.child, super.key, super.name});

  /// The page's content.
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

/// A sheet for a router, or for a `Navigator` with a list of pages: at the bottom of a phone, and in the middle of a
/// window of 1024 or wider. A [NeumorphicAppBar] in it has a close button by itself.
class NeumorphicSheetPage<T> extends Page<T> {
  /// A sheet that shows [child].
  const NeumorphicSheetPage({
    required this.child,
    this.drawer = false,
    this.fullScreen = false,
    super.key,
    super.name,
  });

  /// What it shows.
  final Widget child;

  /// Whether it is only as high as its content, and not most of the screen.
  final bool drawer;

  /// Whether it takes the whole screen.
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
      final now = NeumorphicTheme.of(sheetContext);
      // A fifth rounder than a slab: 24 on the look's own 20.
      final corner = now.shapes.slab * 1.2;
      return MediaQuery(
        data: media.copyWith(
          size: Size(
            media.size.width < 560 ? media.size.width : 560,
            media.size.height,
          ),
        ),
        child: RawRoutePresentationScope(
          presentation: RawRoutePresentation.sheet,
          child: ClipRRect(
            borderRadius: desk
                ? BorderRadius.circular(corner)
                : BorderRadius.vertical(top: Radius.circular(corner)),
            child: ColoredBox(
              color: now.colors.background,
              child: current(sheetContext),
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
        pageBuilder: (sheetContext, _, _) => RawPageSemantics(
          child: RawRoutePresentationScope(
            presentation: RawRoutePresentation.sheet,
            child: ColoredBox(
              color: NeumorphicTheme.of(sheetContext).colors.background,
              child: current(sheetContext),
            ),
          ),
        ),
      );
    }
    Widget barrier(BuildContext context, Animation<double> animation) =>
        NeumorphicVeil(animation: animation);
    final stiffness = neumorphicRouteStiffness(t.motion.move);
    final close = NeumorphicLocalizations.of(context).close;
    if (t.desk) {
      return RawModalDialogRoute<T>(
        motion: RawMotion.spring(dampingRatio: 1, stiffness: stiffness),
        settings: this,
        barrierDismissible: true,
        barrierLabel: close,
        barrierBuilder: barrier,
        builder: (sheetContext, details) => FadeTransition(
          opacity: details.animation,
          child: RawAboveKeyboard(
            child: Builder(
              builder: (sheetContext) => Center(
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
          ),
        ),
      );
    }
    return RawBottomSheetRoute<T>(
      // Over the navigation bar, as on every phone.
      coversNavigationBar: true,
      motion: RawMotion.spring(dampingRatio: 1, stiffness: stiffness),
      settings: this,
      barrierBuilder: barrier,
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
