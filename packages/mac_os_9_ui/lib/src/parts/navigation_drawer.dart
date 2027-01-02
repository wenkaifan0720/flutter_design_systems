import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'navigation_places.dart';
import 'window_scope.dart';

/// Pages that belong together in a [MacOs9NavigationDrawer].
///
/// {@category Navigation}
@immutable
class MacOs9NavigationSection {
  /// Creates a group of [destinations].
  const MacOs9NavigationSection({this.title, required this.destinations});

  /// The name of the group.
  final Widget? title;

  /// Its pages.
  final List<MacOs9Destination> destinations;
}

/// The pages of an app as a list at the side of a window.
///
/// ```dart
/// MacOs9NavigationDrawer(
///   sections: [MacOs9NavigationSection(destinations: places)],
///   selectedIndex: index,
///   onDestinationSelected: (value) => setState(() => index = value),
/// )
/// ```
///
/// {@category Navigation}
class MacOs9NavigationDrawer extends StatelessWidget {
  /// Creates a list of the pages in [sections].
  const MacOs9NavigationDrawer({
    super.key,
    required this.sections,
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.header,
    this.footer,
    this.width = 190,
    this.style,
  });

  /// The groups of pages.
  final List<MacOs9NavigationSection> sections;

  /// The index of the page that shows, counted through all groups.
  final int selectedIndex;

  /// Called with the index of a page that the user presses, counted through all
  /// groups.
  final ValueChanged<int>? onDestinationSelected;

  /// Something above the list, such as the name of the app.
  final Widget? header;

  /// Something below the list, such as the account.
  final Widget? footer;

  /// Its width.
  final double width;

  /// How it differs from the theme's [MacOs9ThemeData.navigationDrawerStyle].
  final MacOs9Style? style;

  @override
  Widget build(BuildContext context) {
    final theme = MacOs9Theme.of(context);
    final layers = [style, theme.navigationDrawerStyle];
    final places = [for (final section in sections) ...section.destinations];
    final buttons = macOs9Places(
      places,
      selectedIndex: selectedIndex,
      onSelected: onDestinationSelected,
      layers: layers,
      builder: (place, states) => Builder(
        builder: (context) => MacOs9DrawerPlace(
          place: place,
          states: macOs9Shown(context, states),
          layers: layers,
        ),
      ),
    );
    final rows = <Widget>[];
    var index = 0;
    for (final section in sections) {
      if (section.title case final title?) {
        rows.add(
          macOs9Padding(
            context,
            Semantics(
              header: true,
              child: macOs9Label(
                title,
                style: macOs9SmallTitle(context),
                color: theme.colors.secondaryText,
              ),
            ),
            start: 8,
            top: rows.isEmpty ? 6 : 12,
            end: 8,
            bottom: 4,
          ),
        );
      }
      for (final _ in section.destinations) {
        rows.add(buttons[index++]);
      }
    }
    return MacOs9DrawerFrame(
      width: width,
      layers: layers,
      header: header,
      footer: footer,
      group: (rows) => RawNavigationGroup(
        mode: RawNavigationMode.sidebar,
        selectedIndex: selectedIndex,
        count: places.length,
        child: rows,
      ),
      rows: rows,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('sections', sections.length))
      ..add(IntProperty('selectedIndex', selectedIndex))
      ..add(DoubleProperty('width', width, defaultValue: 190))
      ..add(
        DiagnosticsProperty<MacOs9Style>('style', style, defaultValue: null),
      );
  }
}
