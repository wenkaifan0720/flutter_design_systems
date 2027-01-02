import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'navigation_places.dart';

/// Pages that belong together in a [Win95NavigationDrawer].
///
/// {@category Navigation}
@immutable
class Win95NavigationSection {
  /// Creates a group of [destinations].
  const Win95NavigationSection({this.title, required this.destinations});

  /// The name of the group.
  final Widget? title;

  /// Its pages.
  final List<Win95Destination> destinations;
}

/// The pages of an app as a list at the side of a window.
///
/// ```dart
/// Win95NavigationDrawer(
///   sections: [Win95NavigationSection(destinations: places)],
///   selectedIndex: index,
///   onDestinationSelected: (value) => setState(() => index = value),
/// )
/// ```
///
/// {@category Navigation}
class Win95NavigationDrawer extends StatelessWidget {
  /// Creates a list of the pages in [sections].
  const Win95NavigationDrawer({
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
  final List<Win95NavigationSection> sections;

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

  /// How it differs from the theme's [Win95ThemeData.navigationDrawerStyle].
  final Win95Style? style;

  @override
  Widget build(BuildContext context) {
    final theme = Win95Theme.of(context);
    final layers = [style, theme.navigationDrawerStyle];
    final places = [for (final section in sections) ...section.destinations];
    final buttons = win95Places(
      places,
      selectedIndex: selectedIndex,
      onSelected: onDestinationSelected,
      layers: layers,
      builder: (place, states) => Builder(
        builder: (context) =>
            Win95DrawerPlace(place: place, states: states, layers: layers),
      ),
    );
    final rows = <Widget>[];
    var index = 0;
    for (final section in sections) {
      if (section.title case final title?) {
        rows.add(
          win95Padding(
            context,
            Semantics(
              header: true,
              child: win95Label(
                context,
                title,
                style: theme.textTheme.caption.copyWith(
                  fontWeight: FontWeight.w700,
                ),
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
    return Win95DrawerFrame(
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
        DiagnosticsProperty<Win95Style>('style', style, defaultValue: null),
      );
  }
}
