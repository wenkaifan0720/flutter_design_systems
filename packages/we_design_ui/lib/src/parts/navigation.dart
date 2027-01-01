import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'badge.dart';
import 'common.dart';
import 'row_face.dart';

/// How a [WeScaffold] shows its navigation: as a bar at the bottom, a rail or a
/// sidebar.
///
/// {@category Navigation}
typedef WeNavigationMode = RawNavigationMode;

/// What going back does on the first page of a destination, in
/// [WeScaffold.branches].
///
/// {@category Navigation}
typedef WeBackBehavior = RawBranchBackBehavior;

/// A main page of an app, in its navigation.
///
/// {@category Navigation}
@immutable
class WeDestination {
  /// A destination with [icon] and [label].
  const WeDestination({
    required this.icon,
    this.selectedIcon,
    required this.label,
    this.badge,
    this.badgeLabel,
  });

  /// The icon, usually an outlined one.
  final Widget icon;

  /// The icon when it is selected, usually the filled one; [icon] when null.
  final Widget? selectedIcon;

  /// The label.
  final String label;

  /// A short count on the icon; an empty text shows a dot, and null shows
  /// nothing.
  final String? badge;

  /// What a screen reader says for [badge], such as "3 questions"; a count
  /// itself when null.
  final String? badgeLabel;
}

/// The frame of an app: its pages, with the navigation at the bottom of a phone
/// or at the side of a wider window.
///
/// With [WeScaffold.branches], each destination keeps its open pages.
///
/// ```dart
/// WeScaffold(
///   destinations: const [
///     WeDestination(
///       icon: WeIcon(WeIcons.home),
///       selectedIcon: WeIcon(WeIcons.homeFilled),
///       label: 'Today',
///     ),
///     WeDestination(
///       icon: WeIcon(WeIcons.checklist),
///       label: 'Tasks',
///     ),
///   ],
///   selectedIndex: place,
///   onDestinationSelected: (index) => setState(() => place = index),
///   body: pages[place],
/// )
/// ```
///
/// {@category Navigation}
class WeScaffold extends StatelessWidget {
  /// A frame around [body].
  const WeScaffold({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required Widget this.body,
    this.header,
    this.footer,
    this.showNavigation = true,
    this.modeForWidth = modeFor,
    this.style,
  }) : branches = null,
       navigatorKeys = null,
       backBehavior = RawBranchBackBehavior.firstDestination,
       hideBarOnPush = true;

  /// A frame in which each destination has a [Navigator] of its own.
  ///
  /// ```dart
  /// WeScaffold.branches(
  ///   destinations: places,
  ///   selectedIndex: place,
  ///   onDestinationSelected: (index) => setState(() => place = index),
  ///   branches: [
  ///     (context) => const Today(),
  ///     (context) => const Tasks(),
  ///   ],
  /// )
  /// ```
  const WeScaffold.branches({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required List<WidgetBuilder> this.branches,
    this.navigatorKeys,
    this.backBehavior = RawBranchBackBehavior.firstDestination,
    this.hideBarOnPush = true,
    this.header,
    this.footer,
    this.showNavigation = true,
    this.modeForWidth = modeFor,
    this.style,
  }) : body = null;

  /// The destinations, in order.
  final List<WeDestination> destinations;

  /// The index of the selected destination.
  final int selectedIndex;

  /// Called with the index of the pressed destination.
  final ValueChanged<int> onDestinationSelected;

  /// The current page.
  final Widget? body;

  /// Builds the first page of each destination.
  final List<WidgetBuilder>? branches;

  /// The keys of the navigators, to open a page from your code.
  final List<GlobalKey<NavigatorState>>? navigatorKeys;

  /// What going back does on the first page of a destination.
  final WeBackBehavior backBehavior;

  /// Whether the bar at the bottom is hidden while a page is open over the
  /// first one of a destination.
  final bool hideBarOnPush;

  /// What is above the destinations at the side, such as the user's picture.
  final Widget? header;

  /// What is at the bottom of the navigation at the side, such as a button for
  /// the settings.
  final Widget? footer;

  /// Whether the bar at the bottom of a phone is shown.
  final bool showNavigation;

  /// Chooses the navigation for the width of the window.
  final RawNavigationModeForWidth modeForWidth;

  /// The style of the destinations, over [WeThemeData.navigationStyle]. It can
  /// differ for [WidgetState.selected].
  final WeStyle? style;

  /// A bar at the bottom below 640, and a rail at the side from there on.
  ///
  /// For labels beside the icons, use a function of your own that returns
  /// [RawNavigationMode.sidebar].
  static RawNavigationMode modeFor(double width) =>
      width < 640 ? RawNavigationMode.bar : RawNavigationMode.rail;

  @override
  Widget build(BuildContext context) {
    final layers = [style, WeTheme.of(context).navigationStyle];
    final places = [
      for (final d in destinations)
        RawNavigationDestination(label: _spoken(d), icon: d.icon),
    ];
    final cursor = WePart.cursor(layers);
    Widget place(
      BuildContext context,
      RawNavigationDestination _,
      RawDestinationDetails details,
    ) => details.mode == RawNavigationMode.sidebar
        ? _Name(
            destination: destinations[details.index],
            open: details.index == selectedIndex,
            states: details.states,
            layers: layers,
          )
        : _Tab(
            destination: destinations[details.index],
            open: details.index == selectedIndex,
            inRail: details.mode == RawNavigationMode.rail,
            states: details.states,
            layers: layers,
          );
    Widget navigation(BuildContext context, RawNavigationDetails details) =>
        details.mode == RawNavigationMode.bar
        ? _Bar(places: details.destinations, wrap: details.group)
        : _Side(
            extended: details.mode == RawNavigationMode.sidebar,
            header: header,
            footer: footer,
            wrap: details.group,
            places: details.destinations,
          );
    final pages = branches;
    return pages == null
        ? RawAdaptiveShell(
            modeForWidth: modeForWidth,
            showNavigation: showNavigation,
            resizeToAvoidBottomInset: true,
            destinations: places,
            selectedIndex: selectedIndex,
            onDestinationSelected: onDestinationSelected,
            mouseCursor: cursor,
            destinationBuilder: place,
            navigationBuilder: navigation,
            body: body!,
          )
        : RawAdaptiveShell.branches(
            modeForWidth: modeForWidth,
            showNavigation: showNavigation,
            resizeToAvoidBottomInset: true,
            navigatorKeys: navigatorKeys,
            backBehavior: backBehavior,
            hideBarOnPush: hideBarOnPush,
            destinations: places,
            selectedIndex: selectedIndex,
            onDestinationSelected: onDestinationSelected,
            mouseCursor: cursor,
            destinationBuilder: place,
            navigationBuilder: navigation,
            branches: pages,
          );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('selectedIndex', selectedIndex))
      ..add(IntProperty('destinations', destinations.length))
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}

// The bar at a phone's foot, as deep as the edge under it asks.
class _Bar extends StatelessWidget {
  const _Bar({required this.places, this.wrap});

  final List<Widget> places;
  final Widget Function(Widget child)? wrap;

  @override
  Widget build(BuildContext context) {
    final row = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [for (final place in places) Expanded(child: place)],
    );
    return ColoredBox(
      color: WeTheme.of(context).colors.bar,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const WeHairline(),
          SafeArea(top: false, child: wrap?.call(row) ?? row),
        ],
      ),
    );
  }
}

// The bar at the side of a wider window: the same places under each other, or
// with the names beside the icons.
class _Side extends StatelessWidget {
  const _Side({
    required this.extended,
    required this.header,
    required this.footer,
    required this.places,
    this.wrap,
  });

  final bool extended;
  final Widget? header, footer;
  final List<Widget> places;
  final Widget Function(Widget child)? wrap;

  @override
  Widget build(BuildContext context) {
    final column = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: places,
    );
    // The names have room to grow with the text.
    final larger = (MediaQuery.textScalerOf(context).scale(10) / 10 - 1).clamp(
      0.0,
      1.0,
    );
    final foot = footer;
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (header case final top?)
          Padding(
            // Words over the places stand on the line of the page's name.
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: extended ? top : Center(heightFactor: 1, child: top),
          ),
        Expanded(
          child: _overFoot(
            wrap?.call(column) ?? column,
            foot == null
                ? null
                : Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: extended
                        ? foot
                        : Center(heightFactor: 1, child: foot),
                  ),
          ),
        ),
      ],
    );
    return ColoredBox(
      color: WeTheme.of(context).colors.bar,
      child: Stack(
        children: [
          RawNavigationSafeArea(
            child: SafeArea(
              // The line at its end is within its width, so that the page beside
              // it begins on a whole pixel.
              child: SizedBox(
                width: extended ? 240 + 80 * larger : 60 + 30 * larger,
                child: content,
              ),
            ),
          ),
          const PositionedDirectional(
            end: 0,
            top: 0,
            bottom: 0,
            child: WeHairline(direction: Axis.vertical),
          ),
        ],
      ),
    );
  }
}

// The places with [foot] at the column's end; it scrolls with them where there
// is no room for both.
Widget _overFoot(Widget places, Widget? foot) => foot == null
    ? SingleChildScrollView(primary: false, child: places)
    : LayoutBuilder(
        builder: (context, box) => SingleChildScrollView(
          primary: false,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: box.maxHeight),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [places, foot],
            ),
          ),
        ),
      );

// The places as buttons, for a rail that stands by itself.
List<Widget> _places(
  List<WeStyle?> layers,
  List<WeDestination> destinations,
  int selected,
  ValueChanged<int>? onSelected, {
  required bool wide,
}) => [
  for (final (index, destination) in destinations.indexed)
    RawNavigationItem(
      index: index,
      child: RawButton(
        onPressed: onSelected == null ? null : () => onSelected(index),
        selected: index == selected,
        semanticSelected: index == selected,
        semanticLabel: _spoken(destination),
        excludeSemantics: true,
        mouseCursor: WePart.cursor(layers, enabled: onSelected != null),
        builder: (context, states, _) => wide
            ? _Name(
                destination: destination,
                open: index == selected,
                states: states,
                layers: layers,
              )
            : _Tab(
                destination: destination,
                open: index == selected,
                inRail: true,
                states: states,
                layers: layers,
              ),
      ),
    ),
];

String _spoken(WeDestination destination) {
  final badge = destination.badge;
  final said = badge == null ? null : destination.badgeLabel ?? badge;
  return said == null || said.isEmpty
      ? destination.label
      : '${destination.label}, $said';
}

/// A bar with the main pages of an app, for the bottom of a phone.
///
/// A [WeScaffold] has one already.
///
/// ```dart
/// WeNavigationBar(
///   destinations: const [
///     WeDestination(icon: WeIcon(WeIcons.home), label: 'Today'),
///     WeDestination(icon: WeIcon(WeIcons.checklist), label: 'Tasks'),
///   ],
///   selectedIndex: place,
///   onDestinationSelected: (next) => setState(() => place = next),
/// )
/// ```
///
/// {@category Navigation}
class WeNavigationBar extends StatelessWidget {
  /// A bar with [destinations].
  const WeNavigationBar({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.style,
  });

  /// The destinations, usually three to five.
  final List<WeDestination> destinations;

  /// The index of the selected destination.
  final int selectedIndex;

  /// Called with the index of the pressed destination; null disables all of
  /// them.
  final ValueChanged<int>? onDestinationSelected;

  /// The style of the destinations, over [WeThemeData.navigationStyle].
  final WeStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, WeTheme.of(context).navigationStyle];
    final change = onDestinationSelected;
    return RawNavigationGroup(
      mode: RawNavigationMode.bar,
      selectedIndex: selectedIndex,
      count: destinations.length,
      child: _Bar(
        places: [
          for (final (index, destination) in destinations.indexed)
            RawNavigationItem(
              index: index,
              child: RawButton(
                onPressed: change == null ? null : () => change(index),
                selected: index == selectedIndex,
                semanticLabel: _spoken(destination),
                excludeSemantics: true,
                mouseCursor: WePart.cursor(layers, enabled: change != null),
                builder: (context, states, _) => _Tab(
                  destination: destination,
                  open: index == selectedIndex,
                  states: states,
                  layers: layers,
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
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}

/// The main pages of an app below each other, for the side of a wide window.
///
/// A [WeScaffold] has one already. It can be in a [WeSideSheet] too.
///
/// {@category Navigation}
class WeNavigationRail extends StatelessWidget {
  /// A rail with [destinations].
  const WeNavigationRail({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.extended = false,
    this.header,
    this.footer,
    this.style,
  });

  /// The destinations, in order.
  final List<WeDestination> destinations;

  /// The index of the selected destination.
  final int selectedIndex;

  /// Called with the index of the pressed destination; null disables all of
  /// them.
  final ValueChanged<int>? onDestinationSelected;

  /// Whether the labels are beside the icons, as in a sidebar.
  final bool extended;

  /// What is above the destinations.
  final Widget? header;

  /// What is at the bottom.
  final Widget? footer;

  /// The style of the destinations, over [WeThemeData.navigationStyle].
  final WeStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, WeTheme.of(context).navigationStyle];
    return RawNavigationGroup(
      mode: extended ? RawNavigationMode.sidebar : RawNavigationMode.rail,
      selectedIndex: selectedIndex,
      count: destinations.length,
      child: _Side(
        extended: extended,
        header: header,
        footer: footer,
        places: _places(
          layers,
          destinations,
          selectedIndex,
          onDestinationSelected,
          wide: extended,
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('destinations', destinations.length))
      ..add(IntProperty('selectedIndex', selectedIndex))
      ..add(FlagProperty('extended', value: extended, ifTrue: 'extended'))
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}

// A place on the bar or the rail: its icon over its name.
class _Tab extends StatelessWidget {
  const _Tab({
    required this.destination,
    required this.open,
    required this.states,
    required this.layers,
    this.inRail = false,
  });

  final WeDestination destination;
  final bool open, inRail;
  final Set<WidgetState> states;
  final List<WeStyle?> layers;

  @override
  Widget build(BuildContext context) {
    // No tone under a pointer in a tab bar: WeUI's has none.
    final part = WePart(context, layers, {
      ...inRail ? states : states.difference(const {WidgetState.hovered}),
      if (open) WidgetState.selected,
    });
    final c = part.colors;
    final icon = part.iconInk(open ? c.accent : c.inkMuted);
    final ink = part.ink(open ? c.accent : c.ink);
    final glyph = SizedBox.square(
      dimension: 28,
      child: Center(
        child: IconTheme.merge(
          data: IconThemeData(
            color: icon,
            size: part.look.iconSize ?? 24,
            applyTextScaling: false,
          ),
          child: open
              ? destination.selectedIcon ?? destination.icon
              : destination.icon,
        ),
      ),
    );
    return WePressable(
      child: part.surface(
        WeFace(
          veil: part.isHovered && !part.isPressed ? part.veil : null,
          // From side to side of the rail.
          corners: inRail ? BorderRadius.zero : null,
          focusGap: -4,
        ),
        rim: false,
        child: Opacity(
          opacity: part.isPressed ? 0.5 : 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 60, minWidth: 60),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (destination.badge case final badge?)
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        glyph,
                        PositionedDirectional(
                          start: badge.isEmpty ? 26 : 23,
                          top: badge.isEmpty ? 0 : -2,
                          child: badge.isEmpty
                              ? const WeBadge()
                              : WeBadge(label: badge),
                        ),
                      ],
                    )
                  else
                    glyph,
                  const SizedBox(height: 2),
                  // Five names have to stand beside each other.
                  MediaQuery.withClampedTextScaling(
                    maxScaleFactor: 1.5,
                    child: Text(
                      destination.label,
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: part.text(part.type.micro, ink),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// A place in a column: its icon and its name beside it.
class _Name extends StatelessWidget {
  const _Name({
    required this.destination,
    required this.open,
    required this.states,
    required this.layers,
  });

  final WeDestination destination;
  final bool open;
  final Set<WidgetState> states;
  final List<WeStyle?> layers;

  @override
  Widget build(BuildContext context) {
    final part = WePart(context, layers, {
      ...states,
      if (open) WidgetState.selected,
    });
    final c = part.colors;
    return WePressable(
      child: weRow(
        context,
        part,
        selected: open,
        // From side to side of the bar.
        corners: BorderRadius.zero,
        lead: IconTheme.merge(
          data: IconThemeData(
            color: part.iconInk(open ? c.accent : c.ink),
            size: part.look.iconSize ?? 24,
          ),
          child: open
              ? destination.selectedIcon ?? destination.icon
              : destination.icon,
        ),
        title: Text(destination.label),
        end: switch (destination.badge) {
          null => null,
          '' => const WeBadge(),
          final badge => WeBadge(label: badge),
        },
      ),
    );
  }
}
