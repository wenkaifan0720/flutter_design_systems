/// A page's preview as the app frames it, without the router
/// ([AppliancePreview], [AppliancePresentation], its places as
/// [ApplianceTab]s): the host layer, which the package exports from its host
/// library, not the main one.
library;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_core/host.dart';

import 'app.dart';
import 'navigation.dart';
import 'overlays.dart';
import 'page_transitions.dart';
import 'theme.dart';

/// How a page stands in its [AppliancePreview].
enum AppliancePresentation {
  /// A place: its page with the app's navigation.
  root,

  /// A page pushed over a place.
  pushed,

  /// A page raised as a sheet.
  sheet,
}

/// One page's preview as the app frames it, without the router: the host,
/// the places and the act round a [AppliancePresentation.root] page, the
/// page change under a pushed one, the sheet round a sheet.
///
/// ```dart
/// AppliancePreview(tabs: const [ApplianceTab(LucideIcons.house, Text('Home'))], child: ApplianceScreen(topBar: const ApplianceAppBar(title: Text('Home')), body: const Text('Today')))
/// ```
class AppliancePreview extends StatelessWidget {
  /// [child] framed as [presentation].
  const AppliancePreview({
    super.key,
    required this.child,
    this.light,
    this.dark,
    this.presentation = AppliancePresentation.root,
    this.tabs = const [],
    this.selectedIndex = 0,
    this.action,
    this.drawer = false,
    this.platform = PreviewPlatform.android,
    this.brightness = Brightness.light,
  });

  /// The page.
  final Widget child;

  /// The theme by day; [ApplianceThemeData.light] when null.
  final ApplianceThemeData? light;

  /// The theme by night; [ApplianceThemeData.dark] when null.
  final ApplianceThemeData? dark;

  /// How the page stands.
  final AppliancePresentation presentation;

  /// The app's places, round a root page.
  final List<ApplianceTab> tabs;

  /// The place the page is.
  final int selectedIndex;

  /// The app's act, beside its places.
  final ApplianceShellAction? action;

  /// Whether a sheet stands only as tall as a drawer.
  final bool drawer;

  /// The platform whose behaviour applies.
  final PreviewPlatform platform;

  /// Day or night.
  final Brightness brightness;

  @override
  Widget build(BuildContext context) {
    Widget framed(Widget page) => tabs.isEmpty
        ? page
        : ApplianceScaffold(
            destinations: [for (final tab in tabs) tab.destination],
            selectedIndex: selectedIndex,
            onSelected: (_) {},
            action: action,
            body: page,
          );
    // The previewed app stands in a semantics container of its own: its first
    // page's modal barrier would otherwise hide from a screen reader
    // everything its host painted before it.
    return PreviewFrame(
      platform: platform,
      brightness: brightness,
      child: Semantics(
        container: true,
        child: MaterialApp(
          key: ValueKey<Object>((presentation, drawer)),
          debugShowCheckedModeBanner: false,
          builder: (context, app) => ApplianceHost(
            light: light,
            dark: dark,
            brightness: brightness,
            child: app ?? const SizedBox.shrink(),
          ),
          home: switch (presentation) {
            AppliancePresentation.root => framed(child),
            AppliancePresentation.pushed => PreviewStage(
              route: (context, page) => AppliancePage<void>(
                key: const ValueKey<String>('appliance-preview'),
                child: page,
              ).createRoute(context),
              child: child,
            ),
            AppliancePresentation.sheet => PreviewStage(
              route: (context, page) => ApplianceSheetPage<void>(
                key: const ValueKey<String>('appliance-preview'),
                size: drawer
                    ? ApplianceSheetSize.drawer
                    : ApplianceSheetSize.standard,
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
      ..add(EnumProperty('presentation', presentation))
      ..add(IntProperty('tabs', tabs.length))
      ..add(EnumProperty('brightness', brightness));
  }
}

/// One tab as an app declares it: its glyph, its name and the key on its
/// hit target (a test finds and presses it by that key).
///
/// ```dart
/// ApplianceTab(LucideIcons.house, Text('Home'), key: ValueKey('open-home'))
/// ```
@immutable
class ApplianceTab {
  /// The tab [label], marked by [icon].
  const ApplianceTab(this.icon, this.label, {this.key});

  /// Its glyph.
  final IconData icon;

  /// Its name (an [ApplianceDestination]'s label).
  final Widget label;

  /// The key on its hit target.
  final Key? key;

  /// The place it is in [ApplianceScaffold]'s navigation.
  ApplianceDestination get destination =>
      ApplianceDestination(icon: Icon(icon), label: label, key: key);
}
