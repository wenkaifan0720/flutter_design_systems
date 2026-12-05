/// Comic's host layer, for an app that shows the look's screens in a shell of its own: the scaffold every
/// look shares (`package:ui_core_host/ui_core_host.dart`: its tabs, its main action, its background, the
/// preview frame and platform) and Comic's own part of it. An app that draws its screens from
/// `package:comic_ui/comic_ui.dart` does not need this library; the look's own chrome, example and tests import it
/// beside that one.
///
/// {@canonicalFor chrome_metrics}
/// {@canonicalFor chrome_metrics.ComicChromeMetrics}
/// {@canonicalFor host}
/// {@canonicalFor host.ComicChromeScope}
/// {@canonicalFor host.ComicPage}
/// {@canonicalFor host.ComicPresentation}
/// {@canonicalFor host.ComicPreview}
/// {@canonicalFor host.ComicSheetPage}
/// {@canonicalFor host.ComicShellAction}
/// {@canonicalFor registry}
/// {@canonicalFor registry.comicInventory}
library;

export 'package:ui_core_host/ui_core_host.dart';
// What this library gave from ui_core's host.dart before 3.0, now ui_core.dart's.
export 'package:ui_core/ui_core.dart'
    show RawRoutePresentation, RawRoutePresentationScope, RawShellInsets;

export 'src/comic/chrome_metrics.dart';
export 'src/comic/host.dart';
export 'src/comic/inventory/registry.dart';
