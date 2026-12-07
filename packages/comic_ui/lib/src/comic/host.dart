// Comic's router pages and sheets, the shell's act and the scope its chrome reads: an app's, in the main library. The
// preview (one page alone, as the app stands it) is the example's (preview.dart, design.shell).
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:material_ui/material_ui.dart' show Material, MaterialType;

import 'app.dart' show ComicPageRoute;
import 'chrome.dart';
import 'nav.dart';
import 'parts/material_text.dart';
import 'raised.dart' show ComicBottomSheetRoute, ComicDialogRoute;
import 'theme.dart';

/// The app-level act beside the tabs: a small balloon in the tab bar's middle on a phone, at the masthead's end on a desktop.
/// Quieter (a plain square) when [accent] is off. A [ComicChromeScope] carries it to the chrome.
@immutable
class ComicShellAction {
  /// Creates a [ComicShellAction].
  const ComicShellAction({
    required this.icon,
    required this.onPressed,
    this.label,
    this.accent = true,
    this.key,
  });

  /// The glyph the act wears.
  final IconData icon;

  /// What the act does, run with a context under the app's navigator (or router).
  final void Function(BuildContext context) onPressed;

  /// What the act does, announced for an icon-only control, and printed beside the glyph on a desktop's masthead.
  final String? label;

  /// Whether the act is the app's standing invitation, drawn filled rather than as a plain square.
  final bool accent;

  /// A key set on the act's hit target, so a test or a driver can find and tap it; null sets none.
  final Key? key;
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
  final ComicShellAction? action;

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
        DiagnosticsProperty<ComicShellAction>(
          'action',
          action,
          defaultValue: null,
        ),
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

/// The router's page for a route pushed off a root, on the theme's background.
class ComicPage<T> extends Page<T> {
  /// Creates a page on Comic's page background.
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
                  side: BorderSide(
                    color: t.colors.nightLine,
                    width: t.borderWidth(3),
                  ),
                ),
              ),
              child: Material(
                type: MaterialType.transparency,
                textStyle: comicMaterialBody(t),
                child: current(sheetContext),
              ),
            ),
          ),
        ),
      );
    }

    if (fullScreen) {
      return ComicPageRoute<T>(
        settings: this,
        fullscreenDialog: true,
        builder: (sheetContext) => RawRoutePresentationScope(
          presentation: RawRoutePresentation.sheet,
          child: current(sheetContext),
        ),
      );
    }
    if (t.desk) {
      return ComicDialogRoute<T>(
        screenColor: t.colors.scrim,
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
      screenColor: t.colors.scrim,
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
