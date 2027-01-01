import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../face/face.dart';
import '../face/glow.dart';
import '../face/surface.dart';
import '../icons/icons.dart';
import '../theme/colors.dart';
import '../theme/motion.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'app_bar.dart' show OneFloatingPiece, oneWideWidth;
import 'button.dart';
import 'common.dart';
import 'kit.dart';
import 'pill_row.dart';

/// A destination of a [OneScaffold], such as "Today".
///
/// {@category Navigation}
@immutable
class OneDestination {
  /// A destination with [icon] and [label].
  const OneDestination({
    required this.icon,
    required this.label,
    this.selectedIcon,
    this.badge,
    this.badgeLabel,
  });

  /// The icon, one as an outline.
  final Widget icon;

  /// The label.
  final String label;

  /// The icon in the bar while the destination is open, a filled one; null
  /// takes [icon].
  final Widget? selectedIcon;

  /// A short number: on the icon in the bar of a phone, and after the label in
  /// the sidebar.
  final String? badge;

  /// What a screen reader says for [badge], such as "3 unread"; null reads the
  /// badge.
  final String? badgeLabel;

  // The name and the count, as a screen reader says them.
  String get _spoken =>
      badge == null ? label : '$label, ${badgeLabel ?? badge}';
}

/// What going back does on the first page of a destination.
///
/// {@category Navigation}
typedef OneBackBehavior = RawBranchBackBehavior;

/// The navigation of an app around its pages: a bar at the bottom of a phone,
/// and a sidebar from 760 wide. Below 1100 the sidebar shows only icons, and a
/// button in it shows or hides the labels.
///
/// Give it the open page as [body]. With [OneScaffold.branches] each
/// destination keeps its own pages.
///
/// ```dart
/// OneScaffold(
///   destinations: const [
///     OneDestination(
///       icon: OneIcon(OneIcons.homeOutline),
///       selectedIcon: OneIcon(OneIcons.home),
///       label: 'Today',
///     ),
///     OneDestination(icon: OneIcon(OneIcons.checklist), label: 'Tasks'),
///   ],
///   selectedIndex: place,
///   onDestinationSelected: (index) => setState(() => place = index),
///   floatingAction: OneFloatingActionButton(
///     icon: const OneIcon(OneIcons.add),
///     semanticLabel: 'New task',
///     onPressed: add,
///   ),
///   body: pages[place],
/// )
/// ```
///
/// {@category Navigation}
class OneScaffold extends StatefulWidget {
  /// The [destinations] around [body].
  const OneScaffold({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required Widget this.body,
    this.floatingAction,
    this.sideActions = const [],
    this.sideChildren = const [],
    this.showNavigation = true,
    this.bar,
    this.glow,
    this.style,
  }) : branches = null,
       navigatorKeys = null,
       backBehavior = RawBranchBackBehavior.firstDestination,
       hideBarOnPush = true;

  /// The [destinations], each with a [Navigator] that starts with its page of
  /// [branches].
  ///
  /// ```dart
  /// OneScaffold.branches(
  ///   destinations: places,
  ///   selectedIndex: place,
  ///   onDestinationSelected: (index) => setState(() => place = index),
  ///   branches: [
  ///     (context) => const Today(),
  ///     (context) => const Tasks(),
  ///   ],
  /// )
  /// ```
  const OneScaffold.branches({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required List<WidgetBuilder> this.branches,
    this.navigatorKeys,
    this.backBehavior = RawBranchBackBehavior.firstDestination,
    this.hideBarOnPush = true,
    this.floatingAction,
    this.sideActions = const [],
    this.sideChildren = const [],
    this.showNavigation = true,
    this.bar,
    this.glow,
    this.style,
  }) : body = null;

  /// The destinations in their order.
  final List<OneDestination> destinations;

  /// The index of the selected destination.
  final int selectedIndex;

  /// Called with the index of the chosen destination.
  final ValueChanged<int> onDestinationSelected;

  /// The open page. It goes on below the bar of a phone, whose height is in its
  /// [MediaQueryData.padding]. A `OneScreen` stays above the keyboard by
  /// itself; another page finds the keyboard's height in its
  /// [MediaQueryData.viewInsets].
  final Widget? body;

  /// The first page of each destination.
  final List<WidgetBuilder>? branches;

  /// The keys of the navigators, for opening a page from outside.
  final List<GlobalKey<NavigatorState>>? navigatorKeys;

  /// What going back does on the first page of a destination.
  final OneBackBehavior backBehavior;

  /// Whether the bar of a phone is hidden while a destination has another page
  /// open over its first one.
  final bool hideBarOnPush;

  /// The main button of the app beside the bar of a phone, a
  /// `OneFloatingActionButton`. On a wide window put it on the page.
  final Widget? floatingAction;

  /// Buttons at the top of the sidebar, while it shows its labels.
  final List<Widget> sideActions;

  /// What is below the destinations in the sidebar, such as projects or
  /// folders.
  final List<Widget> sideChildren;

  /// Whether the bar of a phone is shown.
  final bool showNavigation;

  /// Whether the bar of a phone is above the page or fixed at the bottom; null
  /// takes [OneThemeData.bar].
  final OneBarPlace? bar;

  /// The soft colour of the open destination, if its page has one
  /// ([OneScreen.glow]): on a wide window it is behind the sidebar too.
  final OneGlow? glow;

  /// The style of the navigation, over [OneThemeData.navigationStyle]: the
  /// text, the icons and the mouse cursor. [OneStyle.backgroundColor] in
  /// [WidgetState.selected] is behind the open destination.
  final OneStyle? style;

  @override
  State<OneScaffold> createState() => _OneScaffoldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('selectedIndex', selectedIndex))
      ..add(IntProperty('destinations', destinations.length))
      ..add(IntProperty('branches', branches?.length, defaultValue: null))
      ..add(EnumProperty<OneBarPlace>('bar', bar, defaultValue: null))
      ..add(DiagnosticsProperty<OneGlow>('glow', glow, defaultValue: null))
      ..add(DiagnosticsProperty<OneStyle>('style', style, defaultValue: null));
  }
}

// How much wider an icon among the places gets with the size of the text.
double _larger(BuildContext context) =>
    math.max(0, MediaQuery.textScalerOf(context).scale(21) - 21);

class _OneScaffoldState extends State<OneScaffold> {
  // Whether the list at the side shows its names: null until someone said.
  bool? _named;

  // From here on it does so by itself.
  static const double _roomy = 1100;
  static const double _wide = 296, _narrow = 76;

  @override
  Widget build(BuildContext context) {
    final layers = [widget.style, OneTheme.of(context).navigationStyle];
    final place = widget.bar ?? OneTheme.of(context).bar;
    return LayoutBuilder(
      builder: (context, box) {
        final wide = box.maxWidth >= oneWideWidth;
        final named = _named ?? box.maxWidth >= _roomy;
        final mode = wide ? RawNavigationMode.sidebar : RawNavigationMode.bar;
        final places = [
          for (final d in widget.destinations)
            RawNavigationDestination(label: d._spoken, icon: d.icon),
        ];
        Widget piece(
          BuildContext context,
          RawNavigationDestination _,
          RawDestinationDetails details,
        ) => _Place(
          destination: widget.destinations[details.index],
          names: widget.destinations.map((d) => d.label),
          open: details.index == widget.selectedIndex,
          wide: wide,
          isFixed: wide ? null : place == OneBarPlace.fixed,
          states: details.states,
          layers: layers,
        );
        Widget navigation(BuildContext context, RawNavigationDetails details) =>
            wide
            ? _list(context, details, named: named)
            : _dock(context, layers, details, place);
        final cursor = OnePart.cursor(layers);
        final pages = widget.branches;
        return ColoredBox(
          color: OneTheme.of(context).colors.page,
          child: OneGlowGround(
            // On a phone the page brings it along, and moves with it.
            glow: wide ? widget.glow : null,
            child: pages == null
                ? RawAdaptiveShell(
                    mode: mode,
                    showNavigation: widget.showNavigation,
                    navigationMotion: OneMotion.fold,
                    extendBody: !wide,
                    destinations: places,
                    selectedIndex: widget.selectedIndex,
                    onDestinationSelected: widget.onDestinationSelected,
                    mouseCursor: cursor,
                    destinationBuilder: piece,
                    navigationBuilder: navigation,
                    body: widget.body!,
                  )
                : RawAdaptiveShell.branches(
                    mode: mode,
                    showNavigation: widget.showNavigation,
                    navigationMotion: OneMotion.fold,
                    extendBody: !wide,
                    navigatorKeys: widget.navigatorKeys,
                    backBehavior: widget.backBehavior,
                    hideBarOnPush: widget.hideBarOnPush,
                    destinations: places,
                    selectedIndex: widget.selectedIndex,
                    onDestinationSelected: widget.onDestinationSelected,
                    mouseCursor: cursor,
                    destinationBuilder: piece,
                    navigationBuilder: navigation,
                    branches: pages,
                  ),
          ),
        );
      },
    );
  }

  // The list at the side, on the page itself; without its names a row of icons.
  Widget _list(
    BuildContext context,
    RawNavigationDetails details, {
    required bool named,
  }) => OneSprung(
    value: named ? 1 : 0,
    motion: OneMotion.fold,
    builder: (context, t, _) {
      final names = t.clamp(0.0, 1.0);
      final side = 12.0 + 8 * names;
      return RawNavigationSafeArea(
        child: SafeArea(
          child: SizedBox(
            width: lerpDouble(_narrow + _larger(context), _wide, names),
            child: OneSideScope(
              names: names,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: EdgeInsetsDirectional.fromSTEB(
                      6 + 8 * names,
                      14,
                      6 + 8 * names,
                      8,
                    ),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 64 - 14 * names,
                          child: Center(
                            child: OneIconButton.plain(
                              icon: const OneIcon(OneIcons.menu),
                              semanticLabel: RawWidgetsLocalizations.of(context)
                                  .showMenuTooltip,
                              onPressed: () => setState(() => _named = !named),
                            ),
                          ),
                        ),
                        if (names > 0.6) ...[
                          const Spacer(),
                          ...widget.sideActions,
                        ],
                      ],
                    ),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      primary: false,
                      padding: EdgeInsetsDirectional.fromSTEB(
                        side,
                        0,
                        12 + 4 * names,
                        16,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          details.group(
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: details.destinations,
                            ),
                          ),
                          if (widget.sideChildren.isNotEmpty) ...[
                            Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: OneDivider.dotted(indent: 6 + 10 * names),
                            ),
                            ...widget.sideChildren,
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );

  // A phone's bar with the main action beside it; the page goes out under it.
  Widget _dock(
    BuildContext context,
    List<OneStyle?> layers,
    RawNavigationDetails details,
    OneBarPlace place,
  ) {
    final c = OneTheme.of(context).colors;
    final ground =
        OneGroundLook.of(context, widget.glow) ?? OneGroundLook.plain(c.page);
    final foot = MediaQuery.paddingOf(context).bottom;
    final action = widget.floatingAction;
    final bar = _BarPiece(
      layers: layers,
      places: details.destinations,
      selected: widget.selectedIndex,
      fixed: place == OneBarPlace.fixed,
      onSelected: widget.onDestinationSelected,
      group: details.group,
    );
    if (place == OneBarPlace.fixed) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (action != null)
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Padding(
                padding: const EdgeInsetsDirectional.only(end: 16, bottom: 16),
                child: action,
              ),
            ),
          ColoredBox(
            color: c.bar.withValues(alpha: 1),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const OneDivider(),
                Padding(
                  padding: EdgeInsets.only(bottom: foot),
                  child: bar,
                ),
              ],
            ),
          ),
        ],
      );
    }
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          top: -64,
          child: IgnorePointer(
            child: DecoratedBox(decoration: OneFootFade(ground)),
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(12, 26, 12, math.max(22, foot)),
          // The two blur what lies behind them together.
          child: BackdropGroup(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(child: bar),
                if (action != null) ...[const SizedBox(width: 8), action],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// How far the pill under the open place of a phone's bar reaches past the place.
EdgeInsets _pillOf(bool fixed) => fixed
    ? const EdgeInsets.symmetric(horizontal: -6, vertical: -4)
    : const EdgeInsets.symmetric(horizontal: 4, vertical: -4);

// What lies under the open place.
Color _chosen(List<OneStyle?> layers, OneColors c) =>
    RawStyleOf(layers, const {WidgetState.selected}).backgroundColor ??
    c.chosen;

// The bar at a phone's foot, with its places in a row.
class _BarPiece extends StatelessWidget {
  const _BarPiece({
    required this.layers,
    required this.places,
    required this.selected,
    required this.onSelected,
    this.fixed = false,
    this.group,
  });

  final List<OneStyle?> layers;
  final List<Widget> places;
  final int selected;
  final ValueChanged<int>? onSelected;
  final bool fixed;
  final Widget Function(Widget child)? group;

  @override
  Widget build(BuildContext context) {
    final part = OnePart(context, layers, const {});
    final row = OnePillRow(
      index: selected,
      expand: true,
      spread: _pillOf(fixed),
      pill: (context, held) => OneSurface(
        feel: part.feel,
        face: OneFace(
          fill: _chosen(layers, part.colors),
          radius: part.feel.corners == 0 ? 0 : 100,
        ),
      ),
      children: places,
    );
    final whole = group == null ? row : group!(row);
    if (fixed) return SizedBox(width: double.infinity, child: whole);
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: 76.0 * places.length + 16),
      child: OneFloatingPiece(
        part: part,
        through: OneFace.barThrough,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: whole,
        ),
      ),
    );
  }
}

/// Tells the destinations in the sidebar how much of their labels is shown,
/// from 0 to 1.
class OneSideScope extends InheritedWidget {
  /// [names] for the destinations in [child].
  const OneSideScope({super.key, required this.names, required super.child});

  /// From 0, for icons alone, to 1.
  final double names;

  @override
  bool updateShouldNotify(OneSideScope old) => names != old.names;
}

/// The navigation bar at the bottom of a phone. A [OneScaffold] has one; use
/// this for a layout of your own.
///
/// ```dart
/// OneNavigationBar(
///   destinations: const [
///     OneDestination(icon: OneIcon(OneIcons.home), label: 'Today'),
///     OneDestination(icon: OneIcon(OneIcons.time), label: 'Time'),
///   ],
///   selectedIndex: place,
///   onDestinationSelected: (index) => setState(() => place = index),
/// )
/// ```
///
/// {@category Navigation}
class OneNavigationBar extends StatelessWidget {
  /// A bar with [destinations], of which the one numbered [selectedIndex] is
  /// open.
  const OneNavigationBar({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.semanticLabel,
    this.style,
  });

  /// The destinations in their order.
  final List<OneDestination> destinations;

  /// The index of the selected destination.
  final int selectedIndex;

  /// Called with the index of the destination that is pressed; null disables it.
  final ValueChanged<int>? onDestinationSelected;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [OneThemeData.navigationStyle].
  final OneStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, OneTheme.of(context).navigationStyle];
    final choose = onDestinationSelected;
    return RawNavigationGroup(
      mode: RawNavigationMode.bar,
      selectedIndex: selectedIndex,
      count: destinations.length,
      semanticLabel: semanticLabel,
      child: Center(
        heightFactor: 1,
        child: _BarPiece(
          layers: layers,
          selected: selectedIndex,
          onSelected: choose,
          places: [
            for (final (index, destination) in destinations.indexed)
              RawNavigationItem(
                index: index,
                child: RawButton(
                  onPressed: choose == null ? null : () => choose(index),
                  selected: index == selectedIndex,
                  semanticSelected: index == selectedIndex,
                  semanticLabel: destination._spoken,
                  excludeSemantics: true,
                  mouseCursor: OnePart.cursor(layers, enabled: choose != null),
                  builder: (context, states, _) => _Place(
                    destination: destination,
                    names: destinations.map((d) => d.label),
                    open: index == selectedIndex,
                    wide: false,
                    isFixed: false,
                    states: states,
                    layers: layers,
                  ),
                ),
              ),
          ],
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
      ..add(DiagnosticsProperty<OneStyle>('style', style, defaultValue: null));
  }
}

/// The navigation at the side of a tablet or a desktop. A [OneScaffold] has
/// one; use this for a layout of your own, or in a [OneSideSheet].
///
/// {@category Navigation}
class OneNavigationRail extends StatelessWidget {
  /// A rail with [destinations], of which the one numbered [selectedIndex] is
  /// open.
  const OneNavigationRail({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.extended = false,
    this.header,
    this.footer,
    this.semanticLabel,
    this.style,
  });

  /// The destinations in their order.
  final List<OneDestination> destinations;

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

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [OneThemeData.navigationStyle].
  final OneStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, OneTheme.of(context).navigationStyle];
    final choose = onDestinationSelected;
    return RawNavigationGroup(
      mode: extended ? RawNavigationMode.sidebar : RawNavigationMode.rail,
      selectedIndex: selectedIndex,
      count: destinations.length,
      semanticLabel: semanticLabel,
      child: RawNavigationSafeArea(
        child: SizedBox(
          width: extended ? null : 76 + _larger(context),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (header case final top?) ...[top, const SizedBox(height: 12)],
              Expanded(
                child: SingleChildScrollView(
                  primary: false,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: extended ? 0 : 8,
                    children: [
                      for (final (index, destination) in destinations.indexed)
                        RawNavigationItem(
                          index: index,
                          child: RawButton(
                            onPressed: choose == null
                                ? null
                                : () => choose(index),
                            selected: index == selectedIndex,
                            semanticSelected: index == selectedIndex,
                            semanticLabel: destination._spoken,
                            excludeSemantics: true,
                            mouseCursor: OnePart.cursor(
                              layers,
                              enabled: choose != null,
                            ),
                            builder: (context, states, _) => _Place(
                              destination: destination,
                              names: destinations.map((d) => d.label),
                              open: index == selectedIndex,
                              wide: extended,
                              fills: true,
                              states: states,
                              layers: layers,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              ?footer,
            ],
          ),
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
      ..add(DiagnosticsProperty<OneStyle>('style', style, defaultValue: null));
  }
}

/// A row in the sidebar below the app's destinations, such as a project or a
/// folder.
///
/// {@category Navigation}
class OneSideItem extends StatelessWidget {
  /// A row with [label].
  const OneSideItem({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.badge,
    this.selected = false,
    this.style,
  });

  /// Its label.
  final String label;

  /// Called when pressed; null disables it.
  final VoidCallback? onPressed;

  /// An icon or a [OneTile] before the label.
  final Widget? icon;

  /// A short number after the label.
  final String? badge;

  /// Whether it is the open one.
  final bool selected;

  /// Its style, over [OneThemeData.navigationStyle].
  final OneStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, OneTheme.of(context).navigationStyle];
    return RawButton(
      onPressed: onPressed,
      selected: selected,
      semanticSelected: selected,
      semanticLabel: badge == null ? label : '$label, $badge',
      excludeSemantics: true,
      mouseCursor: OnePart.cursor(layers, enabled: onPressed != null),
      builder: (context, states, _) => _Place(
        destination: OneDestination(
          icon: icon ?? const SizedBox.shrink(),
          label: label,
          badge: badge,
        ),
        names: const [],
        open: selected,
        wide: true,
        states: states,
        layers: layers,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('label', label))
      ..add(FlagProperty('selected', value: selected, ifTrue: 'selected'));
  }
}

class _Place extends StatelessWidget {
  const _Place({
    required this.destination,
    required this.names,
    required this.open,
    required this.wide,
    required this.states,
    required this.layers,
    this.fills = false,
    this.isFixed,
  });

  final OneDestination destination;

  /// The labels of all destinations. Below the icons they have the same size.
  final Iterable<String> names;

  final bool open, wide;

  /// Whether it draws its own background when it is open and has its label
  /// below the icon.
  final bool fills;

  /// Whether it is in a bar at the bottom from side to side, or in one with
  /// space around it; null in neither.
  final bool? isFixed;

  final Set<WidgetState> states;
  final List<OneStyle?> layers;

  @override
  Widget build(BuildContext context) {
    final part = OnePart(context, layers, {
      ...states,
      if (open) WidgetState.selected,
    });
    final c = part.colors;
    final own = _chosen(layers, c);
    final beside = wide
        ? context.dependOnInheritedWidgetOfExactType<OneSideScope>()?.names
        : null;
    final place = OnePressable(
      child: OneSurface(
        states: part.states,
        feel: part.feel,
        // The pill under the open place answers for it.
        washes: wide || fills || !open,
        isQuiet: !open && isFixed != false,
        face: OneFace(
          fill: open && (wide || fills) ? own : own.withValues(alpha: 0),
          radius:
              (wide
                  ? beside == null
                        ? 9
                        : 8
                  : fills
                  ? 16
                  : 100) *
              part.feel.corners!.clamp(0, wide ? 2.5 : 1),
          line: part.isFocused ? 1 : 0,
          lineGap: oneInside,
        ),
        // Where the pill is, or beside the one of its neighbour.
        overhang: switch (isFixed) {
          null => EdgeInsets.zero,
          false when !open => const EdgeInsets.all(-4),
          final fixed => _pillOf(fixed),
        },
        child: wide
            ? _row(part, beside)
            : _stack(
                context,
                part,
                part.text(
                  oneWeight(
                    part.theme.textTheme.caption,
                    open ? 700 : 500,
                  ).copyWith(fontSize: 10.3, height: 12 / 10.3),
                  part.ink(open ? c.ink : c.inkSoft),
                ),
              ),
      ),
    );
    // In a wide window's list they stand apart.
    return beside == null
        ? place
        : Padding(padding: const EdgeInsets.only(bottom: 12), child: place);
  }

  Widget _row(OnePart part, double? names) {
    final type = part.theme.textTheme;
    final ink = part.ink(part.colors.ink);
    final shown = names ?? 1;
    return ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: part.height(names == null ? 53 : 40),
      ),
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(
          names == null ? 13 : 15,
          names == null ? 8 : 4,
          names == null ? 22 : 15 * shown,
          names == null ? 8 : 4,
        ),
        child: OneWords(
          style: part.text(open ? type.bodyStrong : type.body, ink),

          iconSize: part.look.iconSize ?? 21,
          child: Row(
            children: [
              IconTheme.merge(
                data: IconThemeData(
                  color: part.iconInk(
                    ink.withValues(alpha: open ? 0.85 : 0.75),
                  ),
                ),
                child: destination.icon,
              ),
              Expanded(
                child: shown < 0.05
                    ? const SizedBox.shrink()
                    : Opacity(
                        opacity: shown,
                        child: Padding(
                          padding: EdgeInsetsDirectional.only(
                            start: names == null ? 22 : 18,
                          ),
                          child: Text(
                            destination.label,
                            maxLines: shown < 1 ? 1 : null,
                            softWrap: shown == 1,
                            overflow: shown < 1 ? TextOverflow.clip : null,
                          ),
                        ),
                      ),
              ),
              if (destination.badge case final badge? when shown > 0.95)
                Padding(
                  padding: const EdgeInsetsDirectional.only(start: 12),
                  child: Text(
                    badge,
                    style: type.secondary.copyWith(
                      fontSize: 14,
                      height: 17 / 14,
                      color: part.colors.hint,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  double _widest(BuildContext context, TextStyle style) {
    final bold = oneWeight(style, 700);
    var most = 0.0;
    for (final name in names) {
      final text = TextPainter(
        text: TextSpan(text: name, style: bold),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
        maxLines: 1,
      )..layout();
      most = math.max(most, text.width);
      text.dispose();
    }
    return most.ceilToDouble();
  }

  Widget _stack(BuildContext context, OnePart part, TextStyle style) {
    final glyph = open
        ? destination.selectedIcon ?? destination.icon
        : destination.icon;
    final size = part.look.iconSize ?? 20.5;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 6),
        child: OneWords(
          style: style,
          textAlign: TextAlign.center,
          iconSize: size,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (destination.badge case final badge?)
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    glyph,
                    PositionedDirectional(
                      // At the corner of the icon, which grows with the text.
                      start: MediaQuery.textScalerOf(context).scale(size) - 6.5,
                      top: -5,
                      child: _Count(badge, part.colors),
                    ),
                  ],
                )
              else
                glyph,
              const SizedBox(height: 3),
              // One line: where a long name has no room, all of them step down
              // together, each being as wide as the longest.
              FittedBox(
                fit: BoxFit.scaleDown,
                child: SizedBox(
                  width: _widest(context, style),
                  child: Text(destination.label, maxLines: 1, softWrap: false),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// The red count on a place's icon.
class _Count extends StatelessWidget {
  const _Count(this.words, this.colors);

  final String words;
  final OneColors colors;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: colors.badge,
      borderRadius: BorderRadius.circular(10),
    ),
    child: ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Center(
          widthFactor: 1,
          heightFactor: 1,
          child: Text(
            words,
            style: OneTheme.of(context).textTheme.caption.copyWith(
              fontSize: 11,
              height: 1.2,
              color: const Color(0xFFFFFFFF),
            ),
          ),
        ),
      ),
    ),
  );
}
