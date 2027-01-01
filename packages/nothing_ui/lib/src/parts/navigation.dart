import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'glide_row.dart';
import 'list_group.dart';
import 'row_place.dart';

/// What the navigation is: a bar, a rail or a sidebar.
///
/// {@category Navigation}
typedef NothingNavigationMode = RawNavigationMode;

/// What going back does on the first page of a destination.
///
/// {@category Navigation}
typedef NothingBackBehavior = RawBranchBackBehavior;

/// A destination of a [NothingScaffold], such as "Today".
///
/// {@category Navigation}
@immutable
class NothingDestination {
  /// A destination with [icon] and [label].
  const NothingDestination({
    required this.icon,
    required this.label,
    this.badge,
  });

  /// The icon.
  final Widget icon;

  /// The label.
  final String label;

  /// A short number after the label in the sidebar. Without labels there is a red dot on the icon.
  final String? badge;
}

/// The navigation of an app around its pages: a bar at the bottom of a phone, and a sidebar from 900 wide. With
/// [action] the page's main button is beside the bar.
///
/// With [NothingScaffold.branches] each destination keeps its own pages.
///
/// ```dart
/// NothingScaffold(
///   destinations: const [
///     NothingDestination(icon: NothingIcon(NothingIcons.home), label: 'Today'),
///     NothingDestination(icon: NothingIcon(NothingIcons.check), label: 'Tasks'),
///   ],
///   selectedIndex: place,
///   onDestinationSelected: (index) => setState(() => place = index),
///   action: NothingFloatingActionButton(
///     icon: const NothingIcon(NothingIcons.add),
///     semanticLabel: 'New task',
///     onPressed: addTask,
///   ),
///   body: pages[place],
/// )
/// ```
///
/// {@category Navigation}
class NothingScaffold extends StatelessWidget {
  /// The [destinations] around [body].
  const NothingScaffold({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required Widget this.body,
    this.action,
    this.header,
    this.footer,
    this.showNavigation = true,
    this.modeForWidth = modeFor,
    this.style,
  }) : branches = null,
       navigatorKeys = null,
       backBehavior = RawBranchBackBehavior.firstDestination,
       hideBarOnPush = true;

  /// The [destinations], each with a [Navigator] that starts with its page of [branches].
  ///
  /// ```dart
  /// NothingScaffold.branches(
  ///   destinations: places,
  ///   selectedIndex: place,
  ///   onDestinationSelected: (index) => setState(() => place = index),
  ///   branches: [
  ///     (context) => const Today(),
  ///     (context) => const Tasks(),
  ///   ],
  /// )
  /// ```
  const NothingScaffold.branches({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required List<WidgetBuilder> this.branches,
    this.navigatorKeys,
    this.backBehavior = RawBranchBackBehavior.firstDestination,
    this.hideBarOnPush = true,
    this.action,
    this.header,
    this.footer,
    this.showNavigation = true,
    this.modeForWidth = modeFor,
    this.style,
  }) : body = null;

  /// The destinations in their order.
  final List<NothingDestination> destinations;

  /// The index of the selected destination.
  final int selectedIndex;

  /// Called with the index of the chosen destination.
  final ValueChanged<int> onDestinationSelected;

  /// The open page. It goes on below the bar of a phone, whose height is in its [MediaQueryData.padding].
  final Widget? body;

  /// The first page of each destination.
  final List<WidgetBuilder>? branches;

  /// The keys of the navigators, for opening a page from outside.
  final List<GlobalKey<NavigatorState>>? navigatorKeys;

  /// What going back does on the first page of a destination.
  final NothingBackBehavior backBehavior;

  /// Whether the bar of a phone is hidden while a destination has another page open over its first one.
  final bool hideBarOnPush;

  /// The button beside the bar of a phone. On a wide window put it on the page.
  final Widget? action;

  /// What is above the destinations in the sidebar, such as the app's name.
  final Widget? header;

  /// What is at the bottom of the sidebar, such as the account.
  final Widget? footer;

  /// Whether the bar of a phone is shown.
  final bool showNavigation;

  /// Decides which navigation is shown at a width.
  final RawNavigationModeForWidth modeForWidth;

  /// The style of the navigation, over [NothingThemeData.navigationStyle]: the text, the icons and the mouse cursor.
  /// [NothingStyle.backgroundColor] in [WidgetState.selected] is behind the open destination.
  final NothingStyle? style;

  /// What the navigation is in a window that is [width] wide: a bar below 900, a sidebar from there.
  static RawNavigationMode modeFor(double width) =>
      width < 900 ? RawNavigationMode.bar : RawNavigationMode.sidebar;

  @override
  Widget build(BuildContext context) {
    final layers = [style, NothingTheme.of(context).navigationStyle];
    final places = [
      for (final d in destinations)
        RawNavigationDestination(label: d.label, icon: d.icon),
    ];
    final cursor = NothingPart.cursor(layers);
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
        : _Disc(
            destination: destinations[details.index],
            open: details.index == selectedIndex,
            states: details.states,
            layers: layers,
          );
    Widget column(BuildContext context, RawNavigationDetails details) =>
        _column(
          context,
          layers,
          details,
          wide: details.mode == RawNavigationMode.sidebar,
        );
    return LayoutBuilder(
      builder: (context, box) {
        final floats = modeForWidth(box.maxWidth) == RawNavigationMode.bar;
        if (branches case final pages?) {
          return RawAdaptiveShell.branches(
            modeForWidth: modeForWidth,
            showNavigation: showNavigation,
            extendBody: floats,
            resizeToAvoidBottomInset: true,
            navigatorKeys: navigatorKeys,
            backBehavior: backBehavior,
            hideBarOnPush: hideBarOnPush,
            destinations: places,
            selectedIndex: selectedIndex,
            onDestinationSelected: onDestinationSelected,
            mouseCursor: cursor,
            destinationBuilder: place,
            navigationBuilder: (context, details) =>
                details.mode == RawNavigationMode.bar
                ? _foot(context, layers, details)
                : column(context, details),
            branches: pages,
          );
        }
        return RawAdaptiveShell(
          modeForWidth: modeForWidth,
          // The floating bar is the page's own: a sheet covers it.
          showNavigation: !floats,
          extendBody: floats,
          destinations: places,
          selectedIndex: selectedIndex,
          onDestinationSelected: onDestinationSelected,
          mouseCursor: cursor,
          destinationBuilder: place,
          navigationBuilder: (context, details) =>
              details.mode == RawNavigationMode.bar
              ? const SizedBox.shrink()
              : column(context, details),
          body: _Floating(
            shown: floats && showNavigation,
            bar: floats
                ? NothingNavigationBar(
                    destinations: destinations,
                    selectedIndex: selectedIndex,
                    onDestinationSelected: onDestinationSelected,
                    style: style,
                  )
                : null,
            action: action,
            child: body!,
          ),
        );
      },
    );
  }

  // The bar over the places' own navigators, with the room round it that the
  // pages keep clear.
  Widget _foot(
    BuildContext context,
    List<NothingStyle?> layers,
    RawNavigationDetails details,
  ) => Stack(
    children: [
      const Positioned(left: 0, right: 0, bottom: 0, child: _Shade()),
      Padding(
        padding: EdgeInsets.fromLTRB(12, 12, 12, _Floating.foot(context)),
        child: Center(
          heightFactor: 1,
          child: _barAndAction(
            details.group(
              _discs(context, layers, details.destinations, selectedIndex),
            ),
            action,
          ),
        ),
      ),
    ],
  );

  Widget _column(
    BuildContext context,
    List<NothingStyle?> layers,
    RawNavigationDetails details, {
    required bool wide,
  }) {
    final top = header;
    // The names have room to grow with the text.
    final larger = (MediaQuery.textScalerOf(context).scale(16) / 16 - 1).clamp(
      0,
      1,
    );
    return RawNavigationSafeArea(
      child: SafeArea(
        child: SizedBox(
          width: wide ? 272 + 72.0 * larger : 95,
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 20, 12, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (wide && top != null) ...[top, const SizedBox(height: 13)],
                Expanded(
                  child: _overFoot(
                    details.group(
                      wide
                          ? _names(context, layers, details.destinations)
                          : _discs(
                              context,
                              layers,
                              details.destinations,
                              selectedIndex,
                              direction: Axis.vertical,
                            ),
                    ),
                    wide ? footer : null,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('selectedIndex', selectedIndex))
      ..add(IntProperty('destinations', destinations.length))
      ..add(
        DiagnosticsProperty<NothingStyle>('style', style, defaultValue: null),
      );
  }
}

Widget _barAndAction(Widget bar, Widget? action) => Row(
  mainAxisSize: MainAxisSize.min,
  children: [
    Flexible(child: bar),
    if (action != null) ...[const SizedBox(width: 8), action],
  ],
);

// The page, and over its foot the bar with the button beside it.
class _Floating extends StatelessWidget {
  const _Floating({
    required this.shown,
    required this.bar,
    required this.action,
    required this.child,
  });

  final bool shown;
  final Widget? bar, action;
  final Widget child;

  // How far it stands over the window's foot.
  static double foot(BuildContext context) =>
      math.max(36, MediaQuery.viewPaddingOf(context).bottom);

  @override
  Widget build(BuildContext context) {
    final foot = _Floating.foot(context);
    // The bar's room at the page's foot, less what a keyboard covers of it.
    final room =
        foot + _barHeight + 12 - MediaQuery.viewInsetsOf(context).bottom;
    final calm = rawReduceMotionOf(context);
    final row = bar;
    // The stack stays where the window grows wide, and the page with it.
    return Stack(
      fit: StackFit.expand,
      children: [
        // The page stands over a keyboard, the bar stays under it.
        RawAboveKeyboard(
          child: Builder(
            builder: (context) {
              final media = MediaQuery.of(context);
              final padding = media.padding;
              return MediaQuery(
                data: media.copyWith(
                  padding: padding.copyWith(
                    bottom: math.max(padding.bottom, shown ? room : 0),
                  ),
                ),
                child: child,
              );
            },
          ),
        ),
        if (row != null)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: AnimatedOpacity(
              opacity: shown ? 1 : 0,
              duration: const Duration(milliseconds: 200),
              child: const _Shade(),
            ),
          ),
        if (row != null)
          Positioned(
            left: 12,
            right: 12,
            bottom: foot,
            child: IgnorePointer(
              ignoring: !shown,
              child: ExcludeFocus(
                excluding: !shown,
                child: ExcludeSemantics(
                  excluding: !shown,
                  // It goes out of the window whole: fading, it would show a
                  // page that is not blurred.
                  child: AnimatedOpacity(
                    opacity: shown || !calm ? 1 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: AnimatedSlide(
                      offset: Offset(
                        0,
                        shown || calm ? 0 : 1.1 + foot / _barHeight,
                      ),
                      duration: const Duration(milliseconds: 300),
                      curve: nothingEase,
                      child: Center(
                        heightFactor: 1,
                        child: _keepsClear(_barAndAction(row, action)),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  // A note at the page's foot stands over it.
  Widget _keepsClear(Widget child) => TickerMode(
    enabled: shown,
    child: RawToasterKeepClear(child: child),
  );
}

// The shade along the window's foot that the bar stands on, as in Nothing's own
// apps: the page shows less under the bar, and at its sides.
class _Shade extends StatelessWidget {
  const _Shade();

  @override
  Widget build(BuildContext context) => const IgnorePointer(
    child: SizedBox(
      height: 90,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RawLinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0x00000000),
              Color(0x08000000),
              Color(0x14000000),
              Color(0x24000000),
            ],
            stops: [0, .39, .71, 1],
          ),
        ),
      ),
    ),
  );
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
              children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: 13),
                  child: places,
                ),
                foot,
              ],
            ),
          ),
        ),
      );

const double _barHeight = 63;

/// How strongly the page is blurred behind the bar.
const double nothingBarBlur = 24;

// Places as discs in a pill that the page shows through, with one that glides
// under the open one.
Widget _discs(
  BuildContext context,
  List<NothingStyle?> layers,
  List<Widget> places,
  int selected, {
  Axis direction = Axis.horizontal,
}) {
  final part = NothingPart(context, layers, const {WidgetState.selected});
  final c = part.colors;
  final round = part.corners.control;
  final whole = NothingPart(context, layers, const {}).rimmed(
    NothingFace(
      fill: c.glass,
      line: c.ink.withValues(alpha: 0.04),
      radius: round,
    ),
  );
  final pill = NothingSurface(
    face: whole,
    child: Padding(
      padding: const EdgeInsets.all(3),
      child: NothingGlideRow(
        index: selected,
        direction: direction,
        equal: true,
        // Up to four stand a little apart; more need the room on a phone.
        gap: places.length > 4 ? 0 : 8,
        piece: NothingSurface(
          face: NothingFace(
            fill: part.look.backgroundColor ?? c.onGlass,
            radius: round,
          ),
        ),
        children: places,
      ),
    ),
  );
  if (c.glass.a == 1) return pill;
  final glass = RawBackdropSurface(
    child: RawBackdropBlur(
      sigma: nothingBarBlur,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(math.min(round, _barHeight / 2)),
      ),
      child: pill,
    ),
  );
  // The glass keeps to its own shape: a style's shadows lie round it.
  return whole.shadows == null
      ? glass
      : NothingSurface(
          face: NothingFace(
            fill: c.glass.withValues(alpha: 0),
            radius: round,
            shadows: whole.shadows,
          ),
          child: glass,
        );
}

// Places under each other on a group of cards.
Widget _names(
  BuildContext context,
  List<NothingStyle?> layers,
  List<Widget> places,
) => NothingPanel(
  part: NothingPart(context, [
    NothingTheme.of(context).listGroupStyle,
  ], const {}),
  children: places,
);

// The places as buttons, for a rail that stands by itself.
List<Widget> _places(
  List<NothingStyle?> layers,
  List<NothingDestination> destinations,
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
        mouseCursor: NothingPart.cursor(layers, enabled: onSelected != null),
        builder: (context, states, _) => wide
            ? _Name(
                destination: destination,
                open: index == selected,
                states: states,
                layers: layers,
              )
            : _Disc(
                destination: destination,
                open: index == selected,
                states: states,
                layers: layers,
              ),
      ),
    ),
];

String _spoken(NothingDestination destination) => destination.badge == null
    ? destination.label
    : '${destination.label}, ${destination.badge}';

/// The navigation bar at the bottom of a phone. A [NothingScaffold] has one; use this for a layout of your own.
///
/// ```dart
/// NothingNavigationBar(
///   destinations: const [
///     NothingDestination(icon: NothingIcon(NothingIcons.home), label: 'Today'),
///     NothingDestination(icon: NothingIcon(NothingIcons.check), label: 'Tasks'),
///   ],
///   selectedIndex: place,
///   onDestinationSelected: (next) => setState(() => place = next),
/// )
/// ```
///
/// {@category Navigation}
class NothingNavigationBar extends StatelessWidget {
  /// A bar with [destinations], of which the one numbered [selectedIndex] is open.
  const NothingNavigationBar({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.style,
  });

  /// The destinations, three to five of them.
  final List<NothingDestination> destinations;

  /// The index of the selected destination.
  final int selectedIndex;

  /// Called with the index of the destination that is pressed; null disables it.
  final ValueChanged<int>? onDestinationSelected;

  /// Its style, over [NothingThemeData.navigationStyle].
  final NothingStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, NothingTheme.of(context).navigationStyle];
    final change = onDestinationSelected;
    return RawNavigationGroup(
      mode: RawNavigationMode.bar,
      selectedIndex: selectedIndex,
      count: destinations.length,
      child: _discs(context, layers, [
        for (final (index, destination) in destinations.indexed)
          RawNavigationItem(
            index: index,
            child: RawButton(
              onPressed: change == null ? null : () => change(index),
              selected: index == selectedIndex,
              semanticLabel: _spoken(destination),
              excludeSemantics: true,
              mouseCursor: NothingPart.cursor(layers, enabled: change != null),
              builder: (context, states, _) => _Disc(
                destination: destination,
                open: index == selectedIndex,
                states: states,
                layers: layers,
              ),
            ),
          ),
      ], selectedIndex),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('destinations', destinations.length))
      ..add(IntProperty('selectedIndex', selectedIndex))
      ..add(
        DiagnosticsProperty<NothingStyle>('style', style, defaultValue: null),
      );
  }
}

/// The navigation at the side of a tablet or a desktop. A [NothingScaffold] has one; use this for a layout of your own,
/// or in a [NothingSideSheet].
///
/// {@category Navigation}
class NothingNavigationRail extends StatelessWidget {
  /// A rail with [destinations], of which the one numbered [selectedIndex] is open.
  const NothingNavigationRail({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.extended = false,
    this.header,
    this.footer,
    this.style,
  });

  /// The destinations.
  final List<NothingDestination> destinations;

  /// The index of the selected destination.
  final int selectedIndex;

  /// Called with the index of the destination that is pressed; null disables it.
  final ValueChanged<int>? onDestinationSelected;

  /// Whether the labels are beside the icons, as in a sidebar.
  final bool extended;

  /// What is above the destinations.
  final Widget? header;

  /// What is at the bottom.
  final Widget? footer;

  /// Its style, over [NothingThemeData.navigationStyle].
  final NothingStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, NothingTheme.of(context).navigationStyle];
    return RawNavigationGroup(
      mode: extended ? RawNavigationMode.sidebar : RawNavigationMode.rail,
      selectedIndex: selectedIndex,
      count: destinations.length,
      child: RawNavigationSafeArea(
        child: SizedBox(
          width: extended ? null : _barHeight,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (header case final top?) ...[top, const SizedBox(height: 13)],
              Expanded(
                child: _overFoot(
                  extended
                      ? _names(context, layers, _buttons(layers))
                      : _discs(
                          context,
                          layers,
                          _buttons(layers),
                          selectedIndex,
                          direction: Axis.vertical,
                        ),
                  footer,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buttons(List<NothingStyle?> layers) => _places(
    layers,
    destinations,
    selectedIndex,
    onDestinationSelected,
    wide: extended,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('destinations', destinations.length))
      ..add(IntProperty('selectedIndex', selectedIndex))
      ..add(FlagProperty('extended', value: extended, ifTrue: 'extended'))
      ..add(
        DiagnosticsProperty<NothingStyle>('style', style, defaultValue: null),
      );
  }
}

// A place on the bar: its icon.
class _Disc extends StatelessWidget {
  const _Disc({
    required this.destination,
    required this.open,
    required this.states,
    required this.layers,
  });

  final NothingDestination destination;
  final bool open;
  final Set<WidgetState> states;
  final List<NothingStyle?> layers;

  @override
  Widget build(BuildContext context) {
    final part = NothingPart(context, layers, {
      ...states,
      if (open) WidgetState.selected,
    });
    final c = part.colors;
    final ink = part.iconInk(c.ink);
    return NothingPressable(
      child: NothingSurface(
        face: NothingFace(
          fill: c.ink.withValues(alpha: 0),
          radius: part.corners.control,
          focus: part.isFocused ? 1 : 0,
          focusGap: nothingInside,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints.tightFor(width: 57, height: 57),
          child: Stack(
            alignment: Alignment.center,
            children: [
              IconTheme.merge(
                data: IconThemeData(
                  color: !open && part.isOver
                      ? ink.withValues(alpha: ink.a * 0.7)
                      : ink,
                  size: part.look.iconSize ?? 24,
                  applyTextScaling: false,
                ),
                child: destination.icon,
              ),
              if (destination.badge != null)
                PositionedDirectional(
                  top: 14,
                  end: 14,
                  child: SizedBox.square(
                    dimension: 7,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: c.danger,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// A place in a column: its icon and its name.
class _Name extends StatelessWidget {
  const _Name({
    required this.destination,
    required this.open,
    required this.states,
    required this.layers,
  });

  final NothingDestination destination;
  final bool open;
  final Set<WidgetState> states;
  final List<NothingStyle?> layers;

  @override
  Widget build(BuildContext context) {
    final part = NothingPart(context, layers, {
      ...states,
      if (open) WidgetState.selected,
    });
    final c = part.colors;
    return NothingPressable(
      child: NothingSurface(
        face: NothingFace(
          fill: open
              ? part.look.backgroundColor ?? part.overSolid(c.main)
              : part.veil,
          corners: NothingRowPlace.maybeOf(context)?.resolve(part.direction),
          radius: part.corners.group,
          focus: part.isFocused ? 1 : 0,
          focusGap: nothingInside,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: part.isCompact ? 42 : 52),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: NothingTurn(
              part: part,
              on: open,
              builder: (context, part, on) {
                final ink = part.ink(on ? c.onMain : c.ink, solid: on);
                return nothingWords(
                  NothingOnFill(
                    fill: on ? part.look.backgroundColor ?? c.main : null,
                    ink: ink,
                    child: Row(
                      children: [
                        destination.icon,
                        const SizedBox(width: 13),
                        Expanded(child: Text(destination.label)),
                        if (destination.badge case final badge?)
                          Text(
                            badge,
                            style: part.type.secondary.copyWith(
                              color: on
                                  ? ink.withValues(alpha: 0.76 * ink.a)
                                  : part.quietInk,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                  style: part.text(part.type.body, ink),
                  icon: part.iconInk(ink, solid: on),
                  iconSize: part.look.iconSize ?? 22,
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
