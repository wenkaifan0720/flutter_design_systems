// The host layer: what an app's router and shell draw a look's pages with (the host, its pages and sheets, the
// preview a gallery shows a page in, the shell's action and the chrome its pages read). The package exports it
// from its host library, not its main one.

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import 'parts/face.dart';
import 'parts/modal.dart';

import 'package:ui_core/ui_core.dart';
import 'package:ui_core_host/ui_core_host.dart';

import 'theme.dart';
import 'desk.dart' show RetroDesktopDesk;
import 'behavior.dart';
import 'app.dart';
import 'chrome.dart';
import 'places.dart';
import 'localizations.dart';

/// One tab of a generated app's router shell and of a page's [RetroDesktopPreview]: its glyph, its label and a key on
/// its hit target, for a test to find and press it. An app's own shell takes [RetroDesktopNavItem]s.
///
/// ```dart
/// RetroDesktopTab(Icon(RetroDesktopGlyphs.calendarDays), 'Today', ValueKey('open-today'))
/// ```
@immutable
class RetroDesktopTab {
  /// Creates a [RetroDesktopTab].
  const RetroDesktopTab(this.icon, this.label, [this.key]);

  /// The glyph shown with the label: an [Icon] takes the look's size and ink.
  final Widget icon;

  /// The visible or accessible name of this part.
  final String label;

  /// The stable identity of this item.
  final Key? key;
}

/// The app-level act beside the tabs: a square in the middle of a phone's strip, an icon in the menu bar on a desktop.
/// Lit when [accent] is on.
class RetroDesktopShellAction extends ShellAction {
  /// Creates a [RetroDesktopShellAction].
  const RetroDesktopShellAction({
    required super.icon,
    required super.onPressed,
    super.label,
    super.accent,
    super.key,
  });
}

/// [action], a host's [ShellAction], as the main library's [RetroDesktopAppAction], pressed with [context].
RetroDesktopAppAction? retroDesktopAppAction(
  ShellAction? action,
  BuildContext context,
) => action == null
    ? null
    : RetroDesktopAppAction(
        icon: Icon(action.icon),
        label: action.label ?? RetroDesktopLocalizations.of(context).choose,
        onPressed: () => action.onPressed(context),
        accent: action.accent,
        key: action.key,
      );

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
        MediaQuery.sizeOf(sheetContext).height * .9;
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
            child: retroDesktopFace(
              states: const {},
              component: currentTheme.sheetTheme,
              scale: RetroDesktopFaceScale.window,
              padding: EdgeInsets.zero,
              child: Material(
                type: MaterialType.transparency,
                child: current(sheetContext),
              ),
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
         stiffness: retroDesktopRouteStiffness(time),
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
         stiffness: retroDesktopRouteStiffness(time),
       );

  @override
  final Duration retroDesktopTime;
}

/// How a page stands in its preview.
enum RetroDesktopPresentation {
  /// The root page presentation.
  root,

  /// Whether the page is pushed above the root page.
  pushed,

  /// The sheet presentation.
  sheet,
}

/// One page's isolated preview: the same host, strip, route and sheet the app gives it live, without the router.
///
/// ```dart
/// RetroDesktopPreview(child: const Text('A page preview'))
/// ```
class RetroDesktopPreview extends StatelessWidget {
  /// Creates a [RetroDesktopPreview].
  const RetroDesktopPreview({
    super.key,
    required this.child,
    this.theme,
    this.darkTheme,
    this.presentation = RetroDesktopPresentation.root,
    this.tabs = const [],
    this.activeIndex = 0,
    this.action,
    this.brand,
    this.drawer = false,
    this.platform = PreviewPlatform.android,
    this.brightness = Brightness.light,
  });

  /// The widget displayed inside this part.
  final Widget child;

  /// The theme by day; the default's by day when null.
  final RetroDesktopThemeData? theme;

  /// The theme by night; the default's by night when null.
  final RetroDesktopThemeData? darkTheme;

  /// The requested shell or page presentation.
  final RetroDesktopPresentation presentation;

  /// The tabs in reading order.
  final List<RetroDesktopTab> tabs;

  /// The index of the active item.
  final int activeIndex;

  /// An optional action shown beside the content.
  final ShellAction? action;

  /// The brand content shown in the desktop chrome.
  final String? brand;

  /// Whether the sheet stands only as tall as its content, rather than most of the screen.
  final bool drawer;

  /// An optional platform override for interaction conventions.
  final PreviewPlatform platform;

  /// The requested light or dark appearance.
  final Brightness brightness;
  @override
  Widget build(BuildContext context) {
    final direction = Directionality.maybeOf(context) ?? TextDirection.ltr;
    final act = retroDesktopAppAction(action, context);
    final nav = [
      for (final tab in tabs)
        RetroDesktopNavItem(
          label: tab.label,
          short: tab.label,
          icon: tab.icon,
          key: tab.key,
          onPressed: () {},
        ),
    ];
    Widget scoped(Widget page) => tabs.isEmpty
        ? page
        : RetroDesktopChromeScope(
            brand: brand ?? '',
            nav: nav,
            active: activeIndex,
            action: act,
            child: page,
          );
    return PreviewFrame(
      platform: platform,
      brightness: brightness,
      // Its own semantics container: a nested app's modal barrier hides what was painted before it in the same
      // container (material_ui's MaterialApp draws none of its own), so the page round a preview went silent.
      child: Semantics(
        container: true,
        child: MaterialApp(
          key: ValueKey<Object>((presentation, drawer)),
          debugShowCheckedModeBanner: false,
          // The page reads in the direction of the screen it is shown on: the nested app's own locale turned a
          // right-to-left gallery's preview back to left to right.
          builder: (context, app) => Directionality(
            textDirection: direction,
            child: RetroDesktopHost(
              theme: theme,
              darkTheme: darkTheme,
              brightness: brightness,
              child: app ?? const SizedBox.shrink(),
            ),
          ),
          home: switch (presentation) {
            RetroDesktopPresentation.root => Builder(
              builder: (context) => tabs.isEmpty
                  ? child
                  : Column(
                      children: [
                        Expanded(child: scoped(child)),
                        if (!RetroDesktopTheme.of(context).desk)
                          RetroDesktopNavigationBar(
                            items: nav,
                            selectedIndex: activeIndex,
                            action: act,
                          ),
                      ],
                    ),
            ),
            RetroDesktopPresentation.pushed => PreviewStage(
              route: (context, page) => RetroDesktopPage<void>(
                key: const ValueKey<String>('platinum-preview'),
                child: page,
              ).createRoute(context),
              child: scoped(child),
            ),
            RetroDesktopPresentation.sheet => PreviewStage(
              route: (context, page) => RetroDesktopSheetPage<void>(
                key: const ValueKey<String>('platinum-preview'),
                drawer: drawer,
                child: page,
              ).createRoute(context),
              child: child,
            ),
          },
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<RetroDesktopThemeData>(
          'theme',
          theme,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<RetroDesktopThemeData>(
          'darkTheme',
          darkTheme,
          defaultValue: null,
        ),
      )
      ..add(
        EnumProperty<RetroDesktopPresentation>(
          'presentation',
          presentation,
          defaultValue: RetroDesktopPresentation.root,
        ),
      )
      ..add(
        IterableProperty<RetroDesktopTab>('tabs', tabs, defaultValue: const []),
      )
      ..add(IntProperty('activeIndex', activeIndex, defaultValue: 0))
      ..add(
        DiagnosticsProperty<ShellAction>('action', action, defaultValue: null),
      )
      ..add(StringProperty('brand', brand, defaultValue: null))
      ..add(FlagProperty('drawer', value: drawer, ifTrue: 'drawer'))
      ..add(
        EnumProperty<PreviewPlatform>(
          'platform',
          platform,
          defaultValue: PreviewPlatform.android,
        ),
      )
      ..add(
        EnumProperty<Brightness>(
          'brightness',
          brightness,
          defaultValue: Brightness.light,
        ),
      );
  }
}
