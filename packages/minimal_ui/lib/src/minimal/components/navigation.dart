/// Navigation for tablets and desktops: a rail and a sidebar.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../chrome_metrics.dart';
import '../component_themes.dart';
import '../helpers/controls.dart';
import '../helpers/nav_faces.dart';
import '../helpers/slots.dart';
import '../helpers/styled.dart';
import '../theme.dart';
import 'nav_bar.dart';
import 'pressable.dart';
import 'nav_item.dart';

/// A column at the side of the window, whose content stays clear of the notch.
class _SideColumn extends StatelessWidget {
  const _SideColumn({
    required this.constraints,
    required this.decoration,
    required this.padding,
    required this.child,
  });

  final BoxConstraints constraints;
  final Decoration decoration;
  final EdgeInsets padding;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final screen = MediaQuery.paddingOf(context);
    final edge = screen.copyWith(left: rtl ? 0 : null, right: rtl ? null : 0);
    return Container(
      constraints: constraints.copyWith(
        minWidth: constraints.minWidth + edge.horizontal,
        maxWidth: constraints.maxWidth + edge.horizontal,
      ),
      decoration: decoration,
      padding: padding + edge,
      child: MediaQuery.removePadding(
        context: context,
        removeLeft: !rtl,
        removeTop: true,
        removeRight: rtl,
        removeBottom: true,
        child: child,
      ),
    );
  }
}

/// The pages of an app as a narrow column of icons with labels, for a tablet or a small window. It takes the same
/// [MinimalNavItem]s as the [MinimalNavigationBar] of a phone.
///
/// ```dart
/// MinimalNavigationRail(destinations: const [MinimalNavItem(Icon(LucideIcons.inbox), 'Inbox'), MinimalNavItem(Icon(LucideIcons.folder), 'Projects')], selectedIndex: tab, onDestinationSelected: setTab)
/// ```
class MinimalNavigationRail extends StatelessWidget {
  /// A rail with [destinations].
  const MinimalNavigationRail({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    this.onDestinationSelected,
    this.leading,
    this.trailing,
    this.style,
  });

  /// The pages.
  final List<MinimalNavItem> destinations;

  /// The index of the current page.
  final int selectedIndex;

  /// Called with the index of the page that is pressed.
  final ValueChanged<int>? onDestinationSelected;

  /// Something above the pages, such as a button that creates something.
  final Widget? leading;

  /// Something at the bottom, such as the account.
  final Widget? trailing;

  /// Its style, over [MinimalComponentThemes.navigationRail]; [WidgetState.selected] is the current page. `shape`,
  /// `foregroundColor`, `textStyle`, `iconSize` and a `backgroundColor` for the current page are for each page, the
  /// rest for the rail.
  ///
  /// Doesn't use `overlayColor` and `tapTargetSize`. Also uses `iconColor`.
  final MinimalStyle? style;

  /// Its width at normal text size.
  static const double width = 72;

  /// The least width and height of a page in it.
  static const double cell = 56;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final cellWidth = minimalRailCellWidth(context, destinations);
    final styles = [style, t.components.navigationRail];
    final so = RawStyleOf(styles, const {});
    final shape = so.outline(t, RawCorner.small);
    final rule = so.rule(t.rule);
    final select = onDestinationSelected;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final lead = leading;
    final trail = trailing;
    return RawNavigationGroup(
      mode: RawNavigationMode.rail,
      selectedIndex: selectedIndex,
      count: destinations.length,
      child: _SideColumn(
        constraints: so.boxConstraints(
          BoxConstraints.tightFor(width: cellWidth + width - cell),
        ),
        decoration: RawBoxDecoration(
          color: so.backgroundColor ?? t.card,
          border: rtl ? Border(left: rule) : Border(right: rule),
          boxShadow: so.lift(t, null),
        ),
        padding:
            so.paddingIn(context) ??
            const EdgeInsets.symmetric(vertical: MinimalSpacing.s12),
        child: Column(
          children: [
            if (lead != null) ...[
              lead,
              const SizedBox.square(dimension: MinimalSpacing.s12),
            ],
            // The places stand at the top and the foot at the bottom; when
            // large text makes them taller than the rail, they scroll.
            Expanded(
              child: Align(
                alignment: Alignment.topCenter,
                // Cut a scrolled run past the rail's room, but not a place's
                // focus ring, drawn outside its cell.
                child: ClipRect(
                  clipper: const MinimalFocusRingClipper(),
                  child: SingleChildScrollView(
                    primary: false,
                    clipBehavior: Clip.none,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (var i = 0; i < destinations.length; i++)
                          Padding(
                            padding: const EdgeInsets.only(
                              bottom: MinimalSpacing.s4,
                            ),
                            child: RawNavigationItem(
                              index: i,
                              child: _RailCell(
                                width: cellWidth, // A tab's walkthrough key finds it in the rail too.
                                key: destinations[i].key,
                                item: destinations[i],
                                selected: i == selectedIndex,
                                shape: shape,
                                styles: styles,
                                onPressed: select == null
                                    ? null
                                    : () => select(i),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            ?trail,
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<MinimalNavItem>('destinations', destinations))
      ..add(IntProperty('selectedIndex', selectedIndex))
      ..add(
        ObjectFlagProperty<ValueChanged<int>>.has(
          'onDestinationSelected',
          onDestinationSelected,
        ),
      )
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}

class _RailCell extends StatelessWidget {
  const _RailCell({
    super.key,
    required this.item,
    required this.width,
    required this.selected,
    required this.shape,
    required this.onPressed,
    required this.styles,
  });

  final MinimalNavItem item;
  final double width;
  final bool selected;
  final OutlinedBorder shape;
  final VoidCallback? onPressed;
  final List<MinimalStyle?> styles;

  @override
  Widget build(BuildContext context) => MinimalPressable(
    onPressed: onPressed,
    selected: selected,
    shape: shape,
    hovers: false,
    semanticLabel: item.label ?? item.semanticLabel,
    // The current place's ink fades in, the last one's out.
    child: MinimalRailCell(
      item: item,
      selected: selected,
      width: width,
      styles: styles,
    ),
  );
}

/// A group of pages in a [MinimalNavigationDrawer].
@immutable
class MinimalNavigationSection {
  /// A group of [destinations] titled [title].
  const MinimalNavigationSection({this.title, required this.destinations});

  /// The title; null for none.
  final Widget? title;

  /// The pages.
  final List<MinimalNavItem> destinations;
}

/// The pages of an app as a sidebar in groups, for a wide window.
///
/// ```dart
/// MinimalNavigationDrawer(sections: const [MinimalNavigationSection(destinations: [MinimalNavItem(Icon(LucideIcons.inbox), 'Inbox'), MinimalNavItem(Icon(LucideIcons.listTodo), 'My issues')])], selectedIndex: page, onDestinationSelected: setPage)
/// ```
class MinimalNavigationDrawer extends StatelessWidget {
  /// A sidebar with [sections].
  const MinimalNavigationDrawer({
    super.key,
    required this.sections,
    required this.selectedIndex,
    this.onDestinationSelected,
    this.header,
    this.footer,
    this.width = 248,
    this.style,
  });

  /// The groups of pages.
  final List<MinimalNavigationSection> sections;

  /// The index of the current page, counted through all groups.
  final int selectedIndex;

  /// Called with the index of the page that is pressed, counted through all groups.
  final ValueChanged<int>? onDestinationSelected;

  /// Something above the pages, such as the name of the workspace or a search field.
  final Widget? header;

  /// Something at the bottom, such as the account.
  final Widget? footer;

  /// Its width.
  final double width;

  /// Its style, over [MinimalComponentThemes.navigationDrawer]; [WidgetState.selected] is the current page. `shape`,
  /// `foregroundColor`, `textStyle`, `iconSize` and a `backgroundColor` for the current page are for each page, the
  /// rest for the sidebar.
  ///
  /// Doesn't use `overlayColor` and `tapTargetSize`. Also uses `iconColor`.
  final MinimalStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final select = onDestinationSelected;
    final head = header;
    final foot = footer;
    final styles = [style, t.components.navigationDrawer];
    final so = RawStyleOf(styles, const {});
    final shape = so.outline(t, RawCorner.small);
    final rule = so.rule(t.rule);
    var index = 0;
    final rows = <Widget>[];
    for (final section in sections) {
      final title = section.title;
      if (title != null) {
        rows.add(
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              MinimalSpacing.s8,
              MinimalSpacing.s16,
              MinimalSpacing.s8,
              MinimalSpacing.s4,
            ),
            child: Semantics(
              container: true,
              header: true,
              child: minimalText(
                title,
                style: t.caption.medium.c(t.textTertiary),
              ),
            ),
          ),
        );
      }
      for (final item in section.destinations) {
        final i = index++;
        rows.add(
          RawNavigationItem(
            index: i,
            child: _DrawerRow(
              item: item,
              styles: styles,
              shape: shape,
              selected: i == selectedIndex,
              onPressed: select == null ? null : () => select(i),
            ),
          ),
        );
      }
    }
    return RawNavigationGroup(
      mode: RawNavigationMode.sidebar,
      selectedIndex: selectedIndex,
      count: index,
      child: _SideColumn(
        constraints: so.boxConstraints(BoxConstraints.tightFor(width: width)),
        decoration: RawBoxDecoration(
          color: so.backgroundColor ?? t.card,
          border: rtl ? Border(left: rule) : Border(right: rule),
          boxShadow: so.lift(t, null),
        ),
        padding:
            so.paddingIn(context) ??
            EdgeInsets.fromLTRB(
              MinimalSpacing.s8,
              head == null ? MinimalSpacing.s8 : 0,
              MinimalSpacing.s8,
              MinimalSpacing.s8,
            ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // The head stands in a band a page's bar tall, centred in it, so
            // it lines up with the bars of the panes beside the drawer.
            if (head != null)
              ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: MinimalChromeMetrics.barHeight,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [head],
                ),
              ),
            Expanded(
              child: SingleChildScrollView(
                primary: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: rows,
                ),
              ),
            ),
            ?foot,
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<MinimalNavigationSection>('sections', sections))
      ..add(IntProperty('selectedIndex', selectedIndex))
      ..add(
        ObjectFlagProperty<ValueChanged<int>>.has(
          'onDestinationSelected',
          onDestinationSelected,
        ),
      )
      ..add(DoubleProperty('width', width, defaultValue: 248))
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}

class _DrawerRow extends StatelessWidget {
  const _DrawerRow({
    required this.item,
    required this.selected,
    required this.onPressed,
    required this.styles,
    required this.shape,
  });

  final MinimalNavItem item;
  final bool selected;
  final VoidCallback? onPressed;
  final List<MinimalStyle?> styles;
  final OutlinedBorder shape;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: MinimalSpacing.s2),
    child: MinimalPressable(
      onPressed: onPressed,
      selected: selected,
      shape: shape,
      focusInside: true,
      child: MinimalSidebarRow(item: item, selected: selected, styles: styles),
    ),
  );
}
