/// Cyberdeck's host layer, for an app that shows the look's screens in a shell of its own: the scaffold every
/// look shares (`package:ui_core_host/ui_core_host.dart`: its tabs, its main action, its background, the
/// preview frame and platform) and Cyberdeck's own part of it. An app that draws its screens from
/// `package:cyberdeck_ui/cyberdeck_ui.dart` does not need this library; the look's own chrome, example and tests import it
/// beside that one.
library;

export 'package:ui_core_host/ui_core_host.dart';
// What this library gave from ui_core's host.dart before 3.0, now ui_core.dart's.
export 'package:ui_core/ui_core.dart'
    show RawRoutePresentation, RawRoutePresentationScope, RawShellInsets;
