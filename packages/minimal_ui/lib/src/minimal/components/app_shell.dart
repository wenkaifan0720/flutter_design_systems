import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../chrome_metrics.dart';
import '../component_themes.dart';
import '../ground.dart';
import '../helpers/controls.dart';
import '../helpers/nav_faces.dart';
import '../helpers/press_feedback.dart';
import '../helpers/rail_action.dart';
import '../helpers/styled.dart';
import '../localizations.dart';
import '../theme.dart';
import 'button.dart';
import 'icon_button.dart';
import 'navigation.dart';
import 'shell_action.dart';
import 'nav_item.dart';

/// The frame of an app: its pages in a bar at the bottom of a phone, in a rail
/// on a tablet or in a sidebar on a desktop. The width decides, as
/// [MinimalLayout] says.
///
/// With [MinimalAppShell.branches] each page has its own navigator, so what was
/// opened in it is still there when the reader comes back.
///
/// ```dart
/// MinimalAppShell.branches(destinations: const [MinimalNavItem(Icon(LucideIcons.bookOpen), 'Books'), MinimalNavItem(Icon(LucideIcons.settings), 'Settings')], selectedIndex: place, onDestinationSelected: (index) => setState(() => place = index), branches: [(context) => const BooksPage(), (context) => const SettingsPage()])
/// ```
class MinimalAppShell extends StatelessWidget {
  /// A shell around [body], for an app that changes the page itself.
  const MinimalAppShell({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required Widget this.body,
    this.action,
    this.header,
    this.sidebarWidth = defaultSidebarWidth,
    this.extended = true,
    this.onExtendedChanged,
  }) : branches = null,
       navigatorKeys = null,
       backBehavior = RawBranchBackBehavior.firstDestination;

  /// A shell that shows the page of [branches] with the index [selectedIndex],
  /// each with its own navigator.
  const MinimalAppShell.branches({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required List<WidgetBuilder> this.branches,
    this.navigatorKeys,
    this.backBehavior = RawBranchBackBehavior.firstDestination,
    this.action,
    this.header,
    this.sidebarWidth = defaultSidebarWidth,
    this.extended = true,
    this.onExtendedChanged,
  }) : body = null;

  /// The pages.
  final List<MinimalNavItem> destinations;

  /// The index of the current page.
  final int selectedIndex;

  /// Called with the index of the page that is pressed, also for the current
  /// one; null disables them.
  final ValueChanged<int>? onDestinationSelected;

  /// The current page; null with [branches].
  final Widget? body;

  /// The first screen of each page; null with [body].
  final List<WidgetBuilder>? branches;

  /// The keys of the pages' navigators, to open something in one from
  /// elsewhere; null creates them.
  final List<GlobalKey<NavigatorState>>? navigatorKeys;

  /// Where the back button goes from the first screen of a page.
  final RawBranchBackBehavior backBehavior;

  /// The most important action of the app, as a button on every page.
  final MinimalShellAction? action;

  /// Something at the top of the sidebar, such as the app's name. The bar and
  /// the rail don't show it.
  final Widget? header;

  /// The width of the sidebar.
  final double sidebarWidth;

  /// Whether a wide window has the sidebar; if not, it has the rail.
  final bool extended;

  /// Called with the new value of [extended] by a button that folds the
  /// sidebar; null leaves the button out.
  ///
  /// ```dart
  /// MinimalAppShell(destinations: const [MinimalNavItem(Icon(LucideIcons.bookOpen), 'Books'), MinimalNavItem(Icon(LucideIcons.settings), 'Settings')], selectedIndex: place, onDestinationSelected: go, extended: wide, onExtendedChanged: (value) => setState(() => wide = value), body: const BooksPage())
  /// ```
  final ValueChanged<bool>? onExtendedChanged;

  /// The width of the sidebar when none is given.
  static const double defaultSidebarWidth = 248;

  /// Whether a window of [width] has the bar, the rail or the sidebar.
  static RawNavigationMode modeFor(double width) =>
      width < MinimalLayout.compact
      ? RawNavigationMode.bar
      : width < MinimalLayout.expanded
      ? RawNavigationMode.rail
      : RawNavigationMode.sidebar;

  // A wide shell folded to the rail.
  RawNavigationMode _modeFor(double width) {
    final mode = modeFor(width);
    return !extended && mode == RawNavigationMode.sidebar
        ? RawNavigationMode.rail
        : mode;
  }

  @override
  Widget build(BuildContext context) {
    final places = [
      for (final item in destinations)
        RawNavigationDestination(
          label: item.label ?? item.semanticLabel ?? '',
          icon: item.icon,
          data: item,
        ),
    ];
    final branches = this.branches;
    // Whether the shell is wide enough for the sidebar, folded or not: the
    // folded rail's key unfolds it there, and only there.
    return LayoutBuilder(
      builder: (context, box) {
        final width = box.hasBoundedWidth
            ? box.maxWidth
            : MediaQuery.sizeOf(context).width;
        final wide = modeFor(width) == RawNavigationMode.sidebar;
        Widget navigation(BuildContext context, RawNavigationDetails details) =>
            _navigation(context, details, wide: wide);
        return branches == null
            ? RawAdaptiveShell(
                // The arrow, as over every Minimal control but a link.
                mouseCursor: SystemMouseCursors.basic,
                destinations: places,
                selectedIndex: selectedIndex,
                onDestinationSelected: onDestinationSelected,
                destinationBuilder: _destination,
                navigationBuilder: navigation,
                modeForWidth: _modeFor,
                body: body!,
              )
            : RawAdaptiveShell.branches(
                mouseCursor: SystemMouseCursors.basic,
                destinations: places,
                selectedIndex: selectedIndex,
                onDestinationSelected: onDestinationSelected,
                destinationBuilder: _destination,
                navigationBuilder: navigation,
                modeForWidth: _modeFor,
                branches: branches,
                navigatorKeys: navigatorKeys,
                backBehavior: backBehavior,
              );
      },
    );
  }

  Widget _destination(
    BuildContext context,
    RawNavigationDestination destination,
    RawDestinationDetails details,
  ) {
    final t = context.minimalTheme;
    final item = destinations[details.index];
    final states = details.states;
    final selected = states.contains(WidgetState.selected);
    final enabled = !states.contains(WidgetState.disabled);
    final styles = [_styleIn(t, details.mode)];
    final so = RawStyleOf(styles, const {});
    final face = switch (details.mode) {
      RawNavigationMode.bar || RawNavigationMode.top => MinimalTabCell(
        item: item,
        selected: selected,
        styles: styles,
        foot: minimalTabFoot(context, styles),
      ),
      RawNavigationMode.rail => MinimalRailCell(
        item: item,
        selected: selected,
        width: minimalRailCellWidth(context, destinations),
        styles: styles,
      ),
      RawNavigationMode.sidebar => MinimalSidebarRow(
        item: item,
        selected: selected,
        styles: styles,
      ),
    };
    return KeyedSubtree(
      key: item.key,
      child: MinimalPressFeedback(
        states: states,
        enabled: enabled,
        pressed: states.contains(WidgetState.pressed),
        focused: states.contains(WidgetState.focused),
        shape: details.mode != RawNavigationMode.bar
            ? so.outline(t, RawCorner.small)
            : so.shaped
            ? so.outline(t, RawCorner.none)
            : null,
        focusInside: details.mode != RawNavigationMode.rail,
        child: face,
      ),
    );
  }

  /// The theme's style for [mode].
  MinimalStyle? _styleIn(MinimalThemeData t, RawNavigationMode mode) =>
      switch (mode) {
        RawNavigationMode.rail => t.components.navigationRail,
        RawNavigationMode.sidebar => t.components.navigationDrawer,
        _ => t.components.navigationBar,
      };

  Widget _navigation(
    BuildContext context,
    RawNavigationDetails details, {
    required bool wide,
  }) {
    final index = details.selectedIndex;
    final ground = index >= 0 && index < destinations.length
        ? destinations[index].background
        : MinimalBackground.surface;
    return MinimalBackgroundScope(
      background: ground,
      child: Builder(
        builder: (context) => switch (details.mode) {
          // Minimal's widths never ask for a header of places; were one
          // asked for, it would be the bar's row.
          RawNavigationMode.bar ||
          RawNavigationMode.top => _bar(context, details),
          RawNavigationMode.rail => _side(
            details.mode,
            context,
            _rail(context, details, folded: wide && !extended),
          ),
          RawNavigationMode.sidebar => _side(
            details.mode,
            context,
            _sidebar(context, details),
          ),
        },
      ),
    );
  }

  // The rail or the sidebar on the side's card, its edge ruled: as one
  // folds to the other the card's width eases between theirs, the
  // sidebar's words cut at its edge rather than squeezed.
  Widget _side(RawNavigationMode mode, BuildContext context, Widget side) {
    final t = context.minimalTheme;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final so = RawStyleOf([_styleIn(t, mode)], const {});
    final rule = so.rule(t.rule);
    return DecoratedBox(
      decoration: RawBoxDecoration(
        color: so.backgroundColor ?? t.card,
        border: rtl ? Border(left: rule) : Border(right: rule),
        boxShadow: so.lift(t, null),
      ),
      child: RawNavigationSafeArea(
        // Under Reduce Motion, or in a theme without motion, it folds at once.
        child: MinimalMotion.of(context).slow == Duration.zero
            ? side
            : AnimatedSize(
                duration: MinimalMotion.of(context).slow,
                curve: MinimalMotion.of(context).curve,
                alignment: AlignmentDirectional.topStart,
                clipBehavior: Clip.hardEdge,
                child: side,
              ),
      ),
    );
  }

  // The space in the rail or the sidebar: the style's, else [own]. A rule
  // heavier than the theme's takes its room off the end.
  EdgeInsets _room(BuildContext context, RawStyleOf so, EdgeInsets own) {
    final t = context.minimalTheme;
    final heavier = math.max(0.0, so.rule(t.rule).width - t.rule.width);
    return (so.paddingIn(context) ?? own) +
        EdgeInsetsDirectional.only(end: heavier)
            .resolve(Directionality.of(context));
  }

  // The key that folds the sidebar to the rail and back, when the caller
  // takes the answer; its glyph's panel stands on the start side.
  Widget? _fold(BuildContext context) {
    final onChanged = onExtendedChanged;
    if (onChanged == null) return null;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final words = MinimalLocalizations.of(context);
    return MinimalIconButton(
      Icon(switch ((extended, rtl)) {
        (true, false) => LucideIcons.panelLeftClose,
        (true, true) => LucideIcons.panelRightClose,
        (false, false) => LucideIcons.panelLeftOpen,
        (false, true) => LucideIcons.panelRightOpen,
      }),
      semanticLabel:
          '${RawWidgetsLocalizations.of(context).drawerLabel}, '
          '${words.expandedState(expanded: extended)}',
      variant: MinimalIconButtonVariant.ghost,
      onPressed: () => onChanged(!extended),
    );
  }

  Widget _bar(BuildContext context, RawNavigationDetails details) {
    final t = context.minimalTheme;
    final styles = [t.components.navigationBar];
    final so = RawStyleOf(styles, const {});
    final room = so.paddingIn(context) ?? EdgeInsets.zero;
    final foot = minimalTabFoot(context, styles);
    final safeBottom = MediaQuery.paddingOf(context).bottom;
    final action = this.action;
    final tabs = Row(
      children: [
        for (final place in details.destinations) Expanded(child: place),
      ],
    );
    return Container(
      height:
          so.boxSize(const Size(0, MinimalChromeMetrics.tabHeight)).height +
          room.vertical +
          safeBottom,
      padding: room + EdgeInsets.only(bottom: safeBottom - foot),
      decoration: RawBoxDecoration(
        color: so.backgroundColor ?? t.background,
        border: Border(top: so.rule(t.rule)),
        boxShadow: so.lift(t, null),
      ),
      child: action == null
          ? tabs
          : Row(
              children: [
                // The tab bar is the places alone; the act is no tab.
                Expanded(child: details.group(tabs)),
                Container(
                  width: MinimalChromeMetrics.tabActionSlot,
                  padding: EdgeInsets.only(bottom: foot),
                  child: Center(child: MinimalRailAction(action: action)),
                ),
              ],
            ),
    );
  }

  Widget _rail(
    BuildContext context,
    RawNavigationDetails details, {
    required bool folded,
  }) {
    final action = this.action;
    final cell = minimalRailCellWidth(context, destinations);
    final so = RawStyleOf([
      context.minimalTheme.components.navigationRail,
    ], const {});
    // Folded from a sidebar, the rail's top holds the key that unfolds it.
    final unfold = folded ? _fold(context) : null;
    return ConstrainedBox(
      constraints: so.boxConstraints(
        BoxConstraints.tightFor(
          width:
              cell + MinimalNavigationRail.width - MinimalNavigationRail.cell,
        ),
      ),
      child: SafeArea(
        left: false,
        right: false,
        child: Padding(
          padding: _room(
            context,
            so,
            const EdgeInsets.symmetric(vertical: MinimalSpacing.s12),
          ),
          child: Column(
            children: [
              if (unfold != null) ...[
                unfold,
                const SizedBox.square(dimension: MinimalSpacing.s12),
              ],
              if (action != null) ...[
                MinimalRailAction(action: action),
                const SizedBox.square(dimension: MinimalSpacing.s12),
              ],
              Expanded(
                child: Align(
                  alignment: Alignment.topCenter,
                  // Cut a scrolled run past the rail's room, but not a
                  // place's focus ring, drawn outside its cell.
                  child: ClipRect(
                    clipper: const MinimalFocusRingClipper(),
                    child: SingleChildScrollView(
                      primary: false,
                      clipBehavior: Clip.none,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (final place in details.destinations)
                            Padding(
                              padding: const EdgeInsets.only(
                                bottom: MinimalSpacing.s4,
                              ),
                              child: place,
                            ),
                        ],
                      ),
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

  Widget _sidebar(BuildContext context, RawNavigationDetails details) {
    final action = this.action;
    final head = header;
    final fold = _fold(context);
    final so = RawStyleOf([
      context.minimalTheme.components.navigationDrawer,
    ], const {});
    return ConstrainedBox(
      constraints: so.boxConstraints(
        BoxConstraints.tightFor(width: sidebarWidth),
      ),
      child: SafeArea(
        left: false,
        right: false,
        child: Padding(
          padding: _room(
            context,
            so,
            EdgeInsets.fromLTRB(
              MinimalSpacing.s8,
              head == null && fold == null ? MinimalSpacing.s8 : 0,
              MinimalSpacing.s8,
              MinimalSpacing.s8,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // The head stands in a band a page's bar tall, so it lines up
              // with the bar of the page beside it.
              // The fold key at the band's end, on the head's middle.
              if (head != null || fold != null)
                ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: MinimalChromeMetrics.barHeight,
                  ),
                  child: Padding(
                    padding: EdgeInsetsDirectional.only(
                      start: MinimalSpacing.s8,
                      end: fold == null ? MinimalSpacing.s8 : 0,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [?head],
                          ),
                        ),
                        ?fold,
                      ],
                    ),
                  ),
                ),
              if (action != null)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: MinimalSpacing.s8,
                  ),
                  child: Builder(
                    builder: (context) => MinimalButton(
                      key: action.key,
                      icon: action.icon,
                      variant: action.primary
                          ? MinimalButtonVariant.primary
                          : MinimalButtonVariant.secondary,
                      expand: true,
                      onPressed: () => action.onPressed(context),
                      child: Text(
                        action.label ?? MinimalLocalizations.of(context).create,
                      ),
                    ),
                  ),
                ),
              Expanded(
                child: SingleChildScrollView(
                  primary: false,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final place in details.destinations)
                        Padding(
                          padding: const EdgeInsets.only(
                            bottom: MinimalSpacing.s2,
                          ),
                          child: place,
                        ),
                    ],
                  ),
                ),
              ),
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
      ..add(IterableProperty<MinimalNavItem>('destinations', destinations))
      ..add(IntProperty('selectedIndex', selectedIndex))
      ..add(
        ObjectFlagProperty<ValueChanged<int>>.has(
          'onDestinationSelected',
          onDestinationSelected,
        ),
      )
      ..add(IntProperty('branches', branches?.length, defaultValue: null))
      ..add(
        IterableProperty<GlobalKey<NavigatorState>>(
          'navigatorKeys',
          navigatorKeys,
          defaultValue: null,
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
        DiagnosticsProperty<MinimalShellAction>(
          'action',
          action,
          defaultValue: null,
        ),
      )
      ..add(
        DoubleProperty(
          'sidebarWidth',
          sidebarWidth,
          defaultValue: defaultSidebarWidth,
        ),
      )
      ..add(
        FlagProperty(
          'extended',
          value: extended,
          ifFalse: 'folded to the rail',
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<bool>>.has(
          'onExtendedChanged',
          onExtendedChanged,
        ),
      );
  }
}
