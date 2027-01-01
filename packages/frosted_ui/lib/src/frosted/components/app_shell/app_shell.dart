import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

export 'package:ui_core/ui_core.dart'
    show RawBranchBackBehavior, RawNavigationDestination;

import '../../chrome_metrics.dart';
import '../../parts/chosen_plate.dart';
import '../../parts/corner.dart';
import '../../parts/dim.dart';
import '../../parts/face.dart';
import '../../parts/footer_band.dart';
import '../../parts/sliding_pill.dart';
import '../../theme.dart';
import '../glass.dart' show FrostedBackdropView;
import '../nav_bar.dart' show FrostedNavItem;
import '../pressable/pressable.dart' show FrostedFocusRing;
import '../../parts/words.dart';

/// The layout of an app with several places: a bar at the bottom of a phone or
/// a tablet, and a sidebar at the start on a desktop. Every place keeps its own
/// stack of pages, as in Cupertino's tab scaffold.
///
/// `Navigator.of(context).push` opens a page in the current place. The sidebar
/// stays, and the bar at the bottom goes away ([hideBarOnPush]). A page opened
/// on the app's root navigator covers everything.
///
/// The arrow keys move between the places, and F6 moves to the page. It is
/// built on [RawAdaptiveShell.branches].
///
/// ```dart
/// FrostedAppShell(header: const FrostedWordmark('Harbor'), destinations: const [FrostedNavItem(Icon(FrostedGlyphs.house), Text('Home')), FrostedNavItem(Icon(FrostedGlyphs.person), Text('Account'))], branches: [(context) => const Text('Home'), (context) => const Text('Account')])
/// ```
class FrostedAppShell extends StatefulWidget {
  /// A layout with [destinations], each with its first page from [branches].
  const FrostedAppShell({
    required this.destinations,
    required this.branches,
    this.selectedIndex,
    this.onDestinationSelected,
    this.header,
    this.footer,
    this.navigatorKeys,
    this.backBehavior = RawBranchBackBehavior.firstDestination,
    this.hideBarOnPush = true,
    this.sidebarWidth = FrostedChromeMetrics.sideWidth,
    super.key,
  }) : assert(
         destinations.length == branches.length,
         'Each place has its root page.',
       );

  /// The places: two to five.
  final List<FrostedNavItem> destinations;

  /// The first page of each place, in the order of [destinations].
  final List<WidgetBuilder> branches;

  /// The index of the selected place; null leaves it to the widget, which
  /// starts with the first.
  final int? selectedIndex;

  /// Called with the index of the pressed place, also when it is already
  /// selected, which goes back to its first page.
  final ValueChanged<int>? onDestinationSelected;

  /// What is at the top of the sidebar, such as a [FrostedWordmark].
  final Widget? header;

  /// What is at the bottom of the sidebar, such as the account.
  final Widget? footer;

  /// The keys of the navigators of the places, to open a page in one from
  /// outside, as for a notification; null uses its own.
  final List<GlobalKey<NavigatorState>>? navigatorKeys;

  /// Where the back button goes from the first page of a place.
  final RawBranchBackBehavior backBehavior;

  /// Whether the bar at the bottom goes away while another page is open in the
  /// place. The sidebar always stays.
  final bool hideBarOnPush;

  /// The width of the sidebar.
  final double sidebarWidth;

  @override
  State<FrostedAppShell> createState() => _FrostedAppShellState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        IterableProperty<Widget>('destinations', [
          for (final d in destinations) d.label,
        ]),
      )
      ..add(IntProperty('branches', branches.length))
      ..add(
        IterableProperty<GlobalKey<NavigatorState>>(
          'navigatorKeys',
          navigatorKeys,
          defaultValue: null,
        ),
      )
      ..add(IntProperty('selectedIndex', selectedIndex, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<int>>.has(
          'onDestinationSelected',
          onDestinationSelected,
        ),
      )
      ..add(
        EnumProperty<RawBranchBackBehavior>(
          'backBehavior',
          backBehavior,
          defaultValue: RawBranchBackBehavior.firstDestination,
        ),
      )
      ..add(
        FlagProperty(
          'hideBarOnPush',
          value: hideBarOnPush,
          ifFalse: 'bar kept under pushed pages',
        ),
      )
      ..add(
        DoubleProperty(
          'sidebarWidth',
          sidebarWidth,
          defaultValue: FrostedChromeMetrics.sideWidth,
        ),
      );
  }
}

class _FrostedAppShellState extends State<FrostedAppShell> {
  int _own = 0;

  int get _selected => widget.selectedIndex ?? _own;

  void _select(int index) {
    if (widget.selectedIndex == null) setState(() => _own = index);
    widget.onDestinationSelected?.call(index);
  }

  @override
  Widget build(BuildContext context) => FrostedShellFoot(
    hideBarOnPush: widget.hideBarOnPush,
    child: RawAdaptiveShell.branches(
      // ui_core's shell draws nothing of a destination's glyph: each item
      // rides in its destination's data, and the builders draw its widget.
      destinations: [
        for (final item in widget.destinations)
          RawNavigationDestination(
            label: frostedPlainText(item.label) ?? '',
            icon: const SizedBox.shrink(),
            data: item,
          ),
      ],
      branches: widget.branches,
      navigatorKeys: widget.navigatorKeys,
      backBehavior: widget.backBehavior,
      hideBarOnPush: widget.hideBarOnPush,
      selectedIndex: _selected,
      onDestinationSelected: _select,
      // The tab bar to a desktop's width, the sidebar from there.
      modeForWidth: (width) => width < FrostedBreakpoints.wide
          ? RawNavigationMode.bar
          : RawNavigationMode.sidebar,
      destinationBuilder: (context, destination, details) =>
          details.mode.isHorizontal
          ? _Tab(
              item: destination.data! as FrostedNavItem,
              states: details.states,
            )
          : _Link(
              item: destination.data! as FrostedNavItem,
              states: details.states,
            ),
      navigationBuilder: (context, details) => details.mode.isHorizontal
          ? _Bar(details: details)
          : _Sidebar(
              details: details,
              width: widget.sidebarWidth,
              header: widget.header,
              footer: widget.footer,
            ),
    ),
  );
}

/// The bar at the bottom, on glass, with a lighter background behind the
/// selected tab, which moves to another at a press. On a tablet it is only as
/// wide as its tabs.
class _Bar extends StatelessWidget {
  const _Bar({required this.details});

  final RawNavigationDetails details;

  @override
  Widget build(BuildContext context) {
    final t = context.frostedTheme;
    final count = details.destinations.length;
    const edges = EdgeInsets.all(FrostedStrokes.regular);
    final radius = t.corner(
      RawCorner.extraLarge,
      FrostedChromeMetrics.slabRadius,
    );
    const plateInset =
        FrostedChromeMetrics.selectionInset + FrostedStrokes.regular;
    final slab = SizedBox(
      height: FrostedChromeMetrics.slabHeight,
      child: FrostedGlass(
        material: FrostedMaterial.bar,
        radius: BorderRadius.circular(radius),
        edge: t.glass.edge,
        edges: edges,
        sheen: t.glass.rim,
        shadows: t.shadows.bar,
        child: FrostedSlidingPill(
          count: count,
          selected: details.selectedIndex,
          inset: const EdgeInsets.all(FrostedChromeMetrics.selectionInset),
          pill: FrostedChosenPlate(
            radius: BorderRadius.circular(math.max(0, radius - plateInset)),
          ),
          builder: (context, keys) => details.group(
            Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, destination) in details.destinations.indexed)
                  Expanded(
                    child: KeyedSubtree(key: keys[i], child: destination),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
    // Between the notches of a phone held sideways.
    final safe = MediaQuery.paddingOf(context);
    final box = Padding(
      padding: EdgeInsets.fromLTRB(
        FrostedChromeMetrics.tabBarSide + safe.left,
        FrostedSpacing.s8,
        FrostedChromeMetrics.tabBarSide + safe.right,
        math.max(FrostedChromeMetrics.tabBarBottom, safe.bottom),
      ),
      child: slab,
    );
    // The look's light under the slab, so the glass reads the page's ground.
    return _OnLight(
      child: FrostedBreakpoints.isCompact(context)
          ? box
          : Align(
              alignment: Alignment.bottomCenter,
              heightFactor: 1,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth:
                      safe.horizontal +
                      2 * FrostedChromeMetrics.tabBarSide +
                      count * FrostedChromeMetrics.tabBarTabMedium,
                ),
                child: box,
              ),
            ),
    );
  }
}

/// A tab: an icon above its label. The selected one has the text colour, a
/// semibold label and its own icon.
class _Tab extends StatelessWidget {
  const _Tab({required this.item, required this.states});

  final FrostedNavItem item;
  final Set<WidgetState> states;

  @override
  Widget build(BuildContext context) {
    final t = context.frostedTheme;
    final motion = FrostedMotion.of(context);
    final selected = states.contains(WidgetState.selected);
    final ink = selected
        ? t.colorScheme.textPrimary
        : t.colorScheme.textTertiary;
    final glyph = selected ? (item.selectedIcon ?? item.icon) : item.icon;
    return FrostedFocusRing(
      shown: states.contains(WidgetState.focused),
      hovered: !selected && states.contains(WidgetState.hovered),
      radius: t.corner(RawCorner.small, FrostedCorners.r10),
      insets: const EdgeInsets.all(FrostedStrokes.heavy),
      inside: true,
      child: FrostedEase<(Color, TextStyle)>(
        value: (
          ink,
          selected ? t.textTheme.tab.semibold.c(ink) : t.textTheme.tab.c(ink),
        ),
        lerp: FrostedEase.colorAndTextStyle,
        builder: (context, shown) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: FrostedChromeMetrics.tabGap,
            children: [
              // The chosen glyph fades in over the plain one.
              AnimatedSwitcher(
                duration: motion.base,
                switchInCurve: motion.curve,
                switchOutCurve: motion.curve,
                child: KeyedSubtree(
                  key: ValueKey(selected && item.selectedIcon != null),
                  child: IconTheme.merge(
                    data: IconThemeData(
                      size: FrostedChromeMetrics.tabGlyph,
                      color: shown.$1,
                    ),
                    child: glyph,
                  ),
                ),
              ),
              frostedText(
                context,
                item.label,
                shown.$2,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The sidebar, on glass, with the [header] above the places and the [footer]
/// at the bottom.
class _Sidebar extends StatelessWidget {
  const _Sidebar({
    required this.details,
    required this.width,
    required this.header,
    required this.footer,
  });

  final RawNavigationDetails details;
  final double width;
  final Widget? header;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final t = context.frostedTheme;
    final padding = MediaQuery.paddingOf(context);
    return SizedBox(
      width: width + RawNavigationSafeArea.widthOf(context),
      child: _OnLight(
        child: FrostedGlass(
          material: FrostedMaterial.bar,
          radius: BorderRadius.zero,
          ring: const Color(0x00000000),
          sheen: const Color(0x00000000),
          child: DecoratedBox(
            decoration: BoxDecoration(
              border: BorderDirectional(
                end: BorderSide(color: t.glass.sidebarEdge),
              ),
            ),
            // In a low window the places scroll between what is above and below.
            child: RawNavigationSafeArea(
              child: PrimaryScrollController.none(
                child: RawScrollingBody(
                  expand: true,
                  minChildHeight: 96,
                  padding: EdgeInsetsDirectional.fromSTEB(
                    FrostedChromeMetrics.sideStart,
                    FrostedChromeMetrics.sideTop + padding.top,
                    FrostedChromeMetrics.sideEnd + FrostedChromeMetrics.outline,
                    FrostedChromeMetrics.sideBottom + padding.bottom,
                  ),
                  top: header == null
                      ? null
                      : Padding(
                          padding: const EdgeInsets.only(
                            bottom: FrostedChromeMetrics.sideGap,
                          ),
                          child: header,
                        ),
                  bottom: footer == null
                      ? null
                      : Padding(
                          padding: const EdgeInsets.only(
                            top: FrostedChromeMetrics.sideGap,
                          ),
                          child: footer,
                        ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: FrostedChromeMetrics.navGap,
                    children: details.destinations,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A place in the sidebar: an icon beside its label. The selected one has a
/// lighter background and the text colour.
class _Link extends StatelessWidget {
  const _Link({required this.item, required this.states});

  final FrostedNavItem item;
  final Set<WidgetState> states;

  @override
  Widget build(BuildContext context) {
    final t = context.frostedTheme;
    const h = FrostedChromeMetrics.navLink;
    final selected = states.contains(WidgetState.selected);
    final row = FrostedEase<(Color, TextStyle)>(
      value: (
        selected ? t.colorScheme.textPrimary : t.colorScheme.textTertiary,
        selected
            ? t.textTheme.link.semibold.c(t.colorScheme.textPrimary)
            : t.textTheme.link.c(t.colorScheme.textSecondary),
      ),
      lerp: FrostedEase.colorAndTextStyle,
      builder: (context, shown) => Row(
        spacing: FrostedChromeMetrics.navLinkGap,
        children: [
          IconTheme.merge(
            data: IconThemeData(
              size: FrostedChromeMetrics.navGlyph,
              color: shown.$1,
            ),
            child: selected ? (item.selectedIcon ?? item.icon) : item.icon,
          ),
          Expanded(
            child: frostedText(
              context,
              item.label,
              shown.$2,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
    const padding = EdgeInsets.symmetric(
      horizontal: FrostedChromeMetrics.navLinkInset,
    );
    return FrostedFocusRing(
      shown: states.contains(WidgetState.focused),
      hovered: !selected && states.contains(WidgetState.hovered),
      radius: t.roundEnd(h / 2),
      child: SizedBox(
        height: h,
        // The chosen place stands on thicker, brighter glass; the others on
        // the bar's own. Both keep the same room, so a glyph and its word
        // stand still as the place is chosen.
        child: selected
            ? FrostedChosenPlate(
                radius: BorderRadius.circular(t.roundEnd(h / 2)),
                padding: padding,
                child: row,
              )
            : FrostedGlass(
                material: FrostedMaterial.paint,
                radius: BorderRadius.circular(t.roundEnd(h / 2)),
                padding: padding,
                child: row,
              ),
      ),
    );
  }
}

/// Draws the theme's backdrop behind the glass of the navigation, as a piece of
/// the one behind the page.
class _OnLight extends StatelessWidget {
  const _OnLight({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      const Positioned.fill(child: FrostedBackdropView()),
      child,
    ],
  );
}
