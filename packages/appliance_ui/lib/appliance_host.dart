/// Appliance's host layer, for an app that shows the look's screens in a shell of its own: the scaffold every
/// look shares (`package:ui_core/host.dart`: its tabs, its main action, its background and insets, the
/// preview frame and platform) and Appliance's own part of it. An app that draws its screens from
/// `package:appliance_ui/appliance_ui.dart` does not need this library; the look's own chrome, example and tests import it
/// beside that one.
///
/// {@canonicalFor preview}
/// {@canonicalFor preview.AppliancePresentation}
/// {@canonicalFor preview.AppliancePreview}
/// {@canonicalFor preview.ApplianceTab}
library;

export 'package:ui_core/host.dart';

export 'src/appliance/preview.dart';
