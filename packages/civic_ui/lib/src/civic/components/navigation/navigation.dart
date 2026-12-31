import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../chrome_metrics.dart';
import '../../parts/frame_scope.dart';
import '../../parts/places.dart';
import '../../theme.dart';

/// An item of a [CivicNavigationBar], a [CivicSideNavigation] or a [CivicAppShell].
@immutable
class CivicNavigationDestination {
  /// An item with [label].
  const CivicNavigationDestination({
    required this.icon,
    required this.label,
    this.labelWidget,
    this.selectedIcon,
    this.key,
  });

  /// The icon. The wide navigation at the side doesn't show it.
  final Widget icon;

  /// The icon while it is the current page; [icon] when null.
  final Widget? selectedIcon;

  /// The label.
  final String label;

  /// Shown instead of [label], which still names it for a screen reader.
  final Widget? labelWidget;

  /// The key of the item.
  final Key? key;
}

/// The navigation of an app, at the bottom of the screen. In a [CivicScaffold] it moves to the side from a window width
/// of [CivicLayout.medium].
///
/// From [CivicLayout.expanded] use a [CivicSideNavigation]; a [CivicAppShell] does all three by itself.
///
/// ```dart
/// CivicNavigationBar(
///   selectedIndex: index,
///   onDestinationSelected: (i) => setState(() => index = i),
///   destinations: const [
///     CivicNavigationDestination(icon: Icon(LucideIcons.house), label: 'Home'),
///     CivicNavigationDestination(icon: Icon(LucideIcons.fileText), label: 'Applications'),
///   ],
/// )
/// ```
class CivicNavigationBar extends StatelessWidget {
  /// The navigation with [destinations].
  const CivicNavigationBar({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.style,
  });

  /// The items, in order.
  final List<CivicNavigationDestination> destinations;

  /// The index of the current item.
  final int selectedIndex;

  /// Called with the index of the pressed item; null disables them.
  final ValueChanged<int>? onDestinationSelected;

  /// Its style, over [CivicThemeData.navigationStyle].
  ///
  /// Uses only `fill`, `foreground`, `edge` and `textStyle`.
  final CivicStyle? style;

  /// The least height, without the device's safe area.
  static const double height = CivicChromeMetrics.navigationBar;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final styles = [style, t.navigationStyle];
    final rail = CivicRailScope.of(context);
    final labels = [for (final d in destinations) d.label];
    final places = [
      for (final (i, d) in destinations.indexed)
        RawNavigationItem(
          index: i,
          child: RawButton(
            key: d.key,
            onPressed: onDestinationSelected == null
                ? null
                : () => onDestinationSelected!(i),
            semanticSelected: i == selectedIndex,
            semanticLabel: d.label,
            excludeSemantics: true,
            mouseCursor: SystemMouseCursors.click,
            builder: (context, states, _) => CivicBarPlace(
              styles: styles,
              icon: d.icon,
              selectedIcon: d.selectedIcon,
              label: d.label,
              labelWidget: d.labelWidget,
              states: states,
              selected: i == selectedIndex,
              rail: rail,
            ),
          ),
        ),
    ];
    Widget group(Widget child) => RawNavigationGroup(
      mode: rail ? RawNavigationMode.rail : RawNavigationMode.bar,
      selectedIndex: selectedIndex,
      count: destinations.length,
      child: child,
    );
    return rail
        ? group(
            CivicPlacesRail(
              styles: styles,
              labels: labels,
              lead: CivicRailScope.leadingOf(context),
              places: places,
            ),
          )
        : CivicPlacesBand(
            styles: styles,
            labels: labels,
            places: places,
            group: group,
          );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('destinations', destinations.length))
      ..add(IntProperty('selectedIndex', selectedIndex))
      ..add(
        ObjectFlagProperty<ValueChanged<int>>.has(
          'onDestinationSelected',
          onDestinationSelected,
        ),
      )
      ..add(
        DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null),
      );
  }
}

/// The navigation of a wide window, at the side. It shows labels without icons.
///
/// Give it to [CivicScaffold.sideNavigation].
///
/// ```dart
/// CivicSideNavigation(
///   selectedIndex: index,
///   onDestinationSelected: (i) => setState(() => index = i),
///   destinations: destinations,
/// )
/// ```
class CivicSideNavigation extends StatelessWidget {
  /// The navigation with [destinations].
  const CivicSideNavigation({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.header,
    this.footer,
    this.style,
  });

  /// The items, in order.
  final List<CivicNavigationDestination> destinations;

  /// The index of the current item.
  final int selectedIndex;

  /// Called with the index of the pressed item; null disables them.
  final ValueChanged<int>? onDestinationSelected;

  /// Its style, over [CivicThemeData.navigationStyle].
  ///
  /// Uses only `fill`, `foreground`, `edge`, `shape`, `borderRadius`, `corners` and `textStyle`.
  final CivicStyle? style;

  /// Shown above the items.
  final Widget? header;

  /// Shown below the items.
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final styles = [style, t.navigationStyle];
    return RawNavigationGroup(
      mode: RawNavigationMode.sidebar,
      selectedIndex: selectedIndex,
      count: destinations.length,
      child: CivicPlacesSide(
        styles: styles,
        header: header,
        footer: footer,
        places: [
          for (final (i, d) in destinations.indexed)
            RawNavigationItem(
              index: i,
              child: RawButton(
                key: d.key,
                onPressed: onDestinationSelected == null
                    ? null
                    : () => onDestinationSelected!(i),
                semanticSelected: i == selectedIndex,
                semanticLabel: d.label,
                excludeSemantics: true,
                mouseCursor: SystemMouseCursors.click,
                builder: (context, states, _) => CivicSidePlace(
                  styles: styles,
                  label: d.label,
                  labelWidget: d.labelWidget,
                  states: states,
                  selected: i == selectedIndex,
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('destinations', destinations.length))
      ..add(IntProperty('selectedIndex', selectedIndex))
      ..add(
        ObjectFlagProperty<ValueChanged<int>>.has(
          'onDestinationSelected',
          onDestinationSelected,
        ),
      )
      ..add(
        DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null),
      );
  }
}
