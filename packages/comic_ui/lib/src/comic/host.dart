// Comic's part of the host library: the router's pages and sheets, the router shell's action, the scope its chrome reads,
// and the preview frame. The package exports it from its host library, not the main one: an app mounts `ComicHost`
// and `ComicAppShell` and draws its screens from the main library, which needs none of this.
import 'package:flutter/foundation.dart';
import 'package:ui_core/ui_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_core_host/ui_core_host.dart';

import 'app.dart' show ComicPageRoute;
import 'app_host.dart';
import 'chrome.dart';
import 'nav.dart';
import 'raised.dart' show ComicBottomSheetRoute, ComicDialogRoute;
import 'theme.dart';

ComicBrand _brand(String? name) => ComicBrand(name: name ?? '');

// [action], a router's act, as the bar draws it; it runs with [context], under the router.
ComicAppAction? _appAction(ShellAction? action, BuildContext context) =>
    action == null
    ? null
    : ComicAppAction(
        icon: Icon(action.icon),
        label: action.label ?? '',
        accent: action.accent,
        key: action.key,
        onPressed: () => action.onPressed(context),
      );

/// The app-level act beside the tabs: a small balloon in the tab bar's middle on a phone, at the masthead's end on a desktop.
/// Quieter (a plain square) when [accent] is off.
class ComicShellAction extends ShellAction {
  /// Creates a [ComicShellAction].
  // The lab's ShellAction keeps a deprecated alias in its initializer, so only the package's can be const.
  const ComicShellAction({
    required super.icon,
    required super.onPressed,
    super.label,
    super.accent = true,
    super.key,
  });
}

/// What every page under the app's shell reads: the app's name and its places. [ComicAppShell] mounts it.
///
/// ```dart
/// ComicChromeScope(brand: const ComicBrand(name: 'The Issue'), nav: const [], active: 0, child: page)
/// ```
class ComicChromeScope extends InheritedWidget {
  /// Creates a [ComicChromeScope].
  const ComicChromeScope({
    super.key,
    required this.brand,
    required this.nav,
    required this.active,
    this.action,
    this.shellDrawn = false,
    required super.child,
  });

  /// The application identity shown by its chrome.
  final ComicBrand brand;

  /// Application destinations in display order.
  final List<ComicNavItem> nav;

  /// The active destination index.
  final int active;

  /// The optional action beside this content.
  final ShellAction? action;

  /// Whether the app's shell draws its places and its act ([ComicAppShell]): a page's top bar leaves them out.
  final bool shellDrawn;

  /// The nearest chrome scope, or null when none is installed.
  static ComicChromeScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ComicChromeScope>();
  @override
  bool updateShouldNotify(ComicChromeScope old) =>
      old.active != active ||
      old.brand != brand ||
      old.nav != nav ||
      old.action != action ||
      old.shellDrawn != shellDrawn;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ComicBrand>('brand', brand))
      ..add(IterableProperty<ComicNavItem>('nav', nav))
      ..add(IntProperty('active', active))
      ..add(
        DiagnosticsProperty<ShellAction>('action', action, defaultValue: null),
      )
      ..add(
        FlagProperty(
          'shellDrawn',
          value: shellDrawn,
          ifTrue: 'drawn by the app shell',
          defaultValue: false,
        ),
      );
  }
}

/// The router's page for a route pushed off a root, on the theme's ground.
class ComicPage<T> extends Page<T> {
  /// Creates a page on Comic's page ground.
  const ComicPage({required this.child, super.key, super.name});

  /// Page content, kept by the navigator when the page updates.
  final Widget child;
  @override
  Route<T> createRoute(BuildContext context) {
    return ComicPageRoute<T>(
      settings: this,
      builder: (context) {
        final current = ModalRoute.of(context)?.settings;
        final page = current is ComicPage<T> ? current : this;
        return page.child;
      },
    );
  }
}

/// The router's page for a sheet, raised on the root navigator over the shell: from a phone's foot, as a card in the
/// middle of a desktop. [drawer] stands it as tall as its content. The screen inside derives its close.
class ComicSheetPage<T> extends Page<T> {
  /// Creates a [ComicSheetPage].
  const ComicSheetPage({
    required this.child,
    this.drawer = false,
    this.fullScreen = false,
    super.key,
    super.name,
  });

  /// Content placed inside this widget.
  final Widget child;

  /// Sizes the sheet to its content rather than the usual height.
  final bool drawer;

  /// Presents the sheet as a full-screen page.
  final bool fullScreen;
  @override
  Route<T> createRoute(BuildContext context) {
    final t = ComicTheme.of(context);
    // Read as it builds: a window that grows takes the sheet with it.
    double most(BuildContext sheetContext) =>
        MediaQuery.sizeOf(sheetContext).height * .9;
    Widget current(BuildContext sheetContext) {
      final page = ModalRoute.of(sheetContext)?.settings;
      return page is ComicSheetPage ? page.child : child;
    }

    // A sheet on a desktop is a phone-wide panel, so its parts lay out as they do on a phone: one column, phone type.
    Widget card(BuildContext sheetContext) {
      final media = MediaQuery.of(sheetContext);
      return MediaQuery(
        data: media.copyWith(
          size: Size(
            media.size.width < 560 ? media.size.width : 560,
            media.size.height,
          ),
        ),
        child: ComicTheme(
          data: t,
          child: RawRoutePresentationScope(
            presentation: RawRoutePresentation.sheet,
            child: DecoratedBox(
              decoration: ShapeDecoration(
                color: t.colors.card,
                shape: t.shapes.large.copyWith(
                  side: BorderSide(color: t.colors.nightLine, width: t.rim(3)),
                ),
              ),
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
      return MaterialPageRoute<T>(
        settings: this,
        fullscreenDialog: true,
        builder: (sheetContext) => RawRoutePresentationScope(
          presentation: RawRoutePresentation.sheet,
          child: ColoredBox(
            color: t.colors.background,
            child: current(sheetContext),
          ),
        ),
      );
    }
    if (t.desk) {
      return ComicDialogRoute<T>(
        screenInk: t.colors.scrim,
        settings: this,
        barrierDismissible: true,
        barrierLabel: RawWidgetsLocalizations.of(context).closeButtonLabel,
        builder: (sheetContext) => Center(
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
    // The route stands the panel above the keyboard.
    return ComicBottomSheetRoute<T>(
      screenInk: t.colors.scrim,
      settings: this,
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

/// How a page stands in its preview.
enum ComicPresentation {
  /// A navigation root.
  root,

  /// A page pushed above a root.
  pushed,

  /// A raised sheet.
  sheet,
}

/// One page's isolated preview: the same host, tab bar, route and sheet the app gives it live, without the router.
///
/// ```dart
/// ComicPreview(child: ComicScaffold(body: Text('Preview')))
/// ```
class ComicPreview extends StatelessWidget {
  /// Creates a [ComicPreview].
  const ComicPreview({
    super.key,
    required this.child,
    this.light,
    this.dark,
    this.presentation = ComicPresentation.root,
    this.tabs = const [],
    this.activeIndex = 0,
    this.action,
    this.brand,
    this.drawer = false,
    this.platform = PreviewPlatform.android,
    this.brightness = Brightness.light,
  });

  /// Content placed inside this widget.
  final Widget child;

  /// The theme for the light appearance.
  final ComicThemeData? light;

  /// The theme or flag for the dark appearance.
  final ComicThemeData? dark;

  /// Whether the preview is a root, pushed page or sheet.
  final ComicPresentation presentation;

  /// Destinations represented by the shell.
  final List<ComicNavItem> tabs;

  /// The active destination index.
  final int activeIndex;

  /// The optional action beside this content.
  final ShellAction? action;

  /// The application identity shown by its chrome.
  final String? brand;

  /// Sizes the sheet to its content rather than the usual height.
  final bool drawer;

  /// The platform simulated by the preview.
  final PreviewPlatform platform;

  /// The requested light or dark appearance.
  final Brightness brightness;
  @override
  Widget build(BuildContext context) {
    final nav = [
      for (final tab in tabs)
        ComicNavItem(
          label: tab.label,
          short: tab.short,
          icon: tab.icon,
          selectedIcon: tab.selectedIcon,
          key: tab.key,
          badge: tab.badge,
          badgeLabel: tab.badgeLabel,
          onPressed: () {},
        ),
    ];
    Widget scoped(Widget page) => tabs.isEmpty
        ? page
        : ComicChromeScope(
            brand: _brand(brand),
            nav: nav,
            active: activeIndex,
            action: action,
            child: page,
          );
    return PreviewFrame(
      platform: platform,
      brightness: brightness,
      // A preview is an app nested in a page. Its own semantics container keeps the page readable: material_ui's
      // MaterialApp puts none round its Navigator, and the home route's barrier would hide from a screen reader
      // all the page paints before it.
      child: Semantics(
        container: true,
        child: MaterialApp(
          key: ValueKey<Object>((presentation, drawer)),
          debugShowCheckedModeBanner: false,
          builder: (context, app) => ComicHost(
            light: light,
            dark: dark,
            brightness: brightness,
            child: app ?? const SizedBox.shrink(),
          ),
          home: switch (presentation) {
            ComicPresentation.root => Builder(
              builder: (context) => tabs.isEmpty
                  ? child
                  : Column(
                      children: [
                        Expanded(child: scoped(child)),
                        if (!ComicTheme.of(context).desk)
                          ComicNavigationBar(
                            destinations: nav,
                            selectedIndex: activeIndex,
                            action: _appAction(action, context),
                          ),
                      ],
                    ),
            ),
            ComicPresentation.pushed => PreviewStage(
              route: (context, page) => ComicPage<void>(
                key: const ValueKey<String>('comic-preview'),
                child: page,
              ).createRoute(context),
              child: scoped(child),
            ),
            ComicPresentation.sheet => PreviewStage(
              route: (context, page) => ComicSheetPage<void>(
                key: const ValueKey<String>('comic-preview'),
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
        DiagnosticsProperty<ComicThemeData>('light', light, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<ComicThemeData>('dark', dark, defaultValue: null),
      )
      ..add(
        EnumProperty<ComicPresentation>(
          'presentation',
          presentation,
          defaultValue: ComicPresentation.root,
        ),
      )
      ..add(
        IterableProperty<ComicNavItem>('tabs', tabs, defaultValue: const []),
      )
      ..add(IntProperty('activeIndex', activeIndex, defaultValue: 0))
      ..add(
        DiagnosticsProperty<ShellAction>('action', action, defaultValue: null),
      )
      ..add(StringProperty('brand', brand, defaultValue: null))
      ..add(
        FlagProperty(
          'drawer',
          value: drawer,
          ifTrue: 'drawer',
          defaultValue: false,
        ),
      )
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
