import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'badge.dart';
import 'common.dart';
import 'menu.dart';
import 'tab_bar.dart';
import 'way_back.dart';

/// What the back button does on the first page of a destination in
/// [AntLayout.branches].
///
/// {@category Layout}
typedef AntBackBehavior = RawBranchBackBehavior;

/// The frame of an app: a side menu, a header, the page and a footer. On a
/// phone, a bar at the top and one at the bottom instead.
///
/// With [AntLayout.branches], each destination keeps its own open pages.
///
/// ```dart
/// AntLayout(
///   sider: AntSider(collapsed: narrow, onCollapsed: setNarrow, child: menu),
///   header: const AppHeader(),
///   navBar: const AntNavBar(title: Text('Projects')),
///   tabBar: tabs,
///   child: const ProjectsPage(),
/// )
/// ```
///
/// {@category Layout}
class AntLayout extends StatelessWidget {
  /// A frame for [child], the current page.
  const AntLayout({
    super.key,
    this.header,
    this.sider,
    this.footer,
    this.navBar,
    this.tabBar,
    this.style,
    required Widget this.child,
  }) : items = null,
       selectedIndex = null,
       onChanged = null,
       branches = null,
       navigatorKeys = null,
       backBehavior = RawBranchBackBehavior.firstDestination,
       hideBarOnPush = true,
       showBack = false;

  /// A frame in which each destination keeps its own open pages.
  ///
  /// The destinations are in a bar at the bottom of a phone, and in a menu at
  /// the side on a desktop. A press on the current one goes back to its first
  /// page.
  ///
  /// ```dart
  /// AntLayout.branches(
  ///   items: const [
  ///     AntTabBarItem(label: 'Today', icon: AntIcon(AntIcons.homeOutlined)),
  ///     AntTabBarItem(label: 'Projects', icon: AntIcon(AntIcons.folderOutlined)),
  ///   ],
  ///   selectedIndex: place,
  ///   onChanged: (index) => setState(() => place = index),
  ///   branches: [
  ///     (context) => const TodayPage(),
  ///     (context) => const ProjectsPage(),
  ///   ],
  /// )
  /// ```
  const AntLayout.branches({
    super.key,
    required List<AntTabBarItem> this.items,
    required int this.selectedIndex,
    required this.onChanged,
    required List<WidgetBuilder> this.branches,
    this.navigatorKeys,
    this.backBehavior = RawBranchBackBehavior.firstDestination,
    this.hideBarOnPush = true,
    this.showBack = true,
    this.header,
    this.sider,
    this.footer,
    this.style,
  }) : navBar = null,
       tabBar = null,
       child = null;

  /// The destinations, in order; null without [branches].
  final List<AntTabBarItem>? items;

  /// The index of the current destination.
  final int? selectedIndex;

  /// Called with the index of the pressed destination; null disables them.
  final ValueChanged<int>? onChanged;

  /// Builds the first page of each destination.
  final List<WidgetBuilder>? branches;

  /// A key for the navigator of each destination, to open pages from outside
  /// it.
  final List<GlobalKey<NavigatorState>>? navigatorKeys;

  /// What the back button does on the first page of a destination.
  final AntBackBehavior backBehavior;

  /// Whether the bar at the bottom of a phone is hidden while a page is open
  /// over the first one.
  final bool hideBarOnPush;

  /// Whether a page that is open over the first one has a back button at the
  /// top, on a desktop. It has none when there is an [AntNavBar] or an
  /// [AntBreadcrumb] on the page, or a breadcrumb in the [header].
  final bool showBack;

  /// What is above the page on a desktop, at least 64 high.
  ///
  /// It and the [sider] are there on a phone held sideways too, 600 wide or
  /// more, if there is no [navBar] and no [tabBar].
  final Widget? header;

  /// The side menu on a desktop, usually an [AntSider].
  ///
  /// With [AntLayout.branches], null makes one from the [items]; in a window
  /// narrower than 992 it shows only the icons. For none, set a
  /// `SizedBox.shrink()`.
  final Widget? sider;

  /// What is below the page on a desktop.
  final Widget? footer;

  /// The bar above the page on a phone, usually an [AntNavBar].
  final Widget? navBar;

  /// The bar below the page on a phone, usually an [AntTabBar].
  final Widget? tabBar;

  /// Its style, over [AntThemeData.layoutStyle].
  ///
  /// Uses only `backgroundColor`.
  final AntStyle? style;

  /// The current page; null with [branches].
  final Widget? child;

  @override
  Widget build(BuildContext context) => branches == null
      ? _frame(
          context,
          // It keeps its state where a phone's frame becomes a desktop's.
          KeyedSubtree(key: GlobalObjectKey(context), child: child!),
        )
      : _Places(this);

  // The bars and the side round [page]. With [branches] the places are [side],
  // or the bar that [page] draws itself on a phone.
  // What leads back in the header is told to [ways].
  Widget _frame(
    BuildContext context,
    Widget page, {
    Widget? side,
    AntWaysBack? ways,
  }) {
    final part = AntPart(context, [
      style,
      AntTheme.of(context).layoutStyle,
    ], const {});
    // A phone held sideways has the room for what stands round the page on a
    // desktop, where it was given no bars of its own.
    final phone =
        part.isMobile &&
        (branches != null ||
            (navBar ?? tabBar) != null ||
            (header ?? sider) == null ||
            MediaQuery.sizeOf(context).width < 600);
    final beside = phone ? null : side ?? sider;
    final foot = footer;
    final top = switch (phone ? navBar : header) {
      final bar? when ways != null => AntWaysBackScope(ways: ways, child: bar),
      final bar => bar,
    };
    final column = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (top != null)
          phone
              ? top
              : ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 64),
                  child: top,
                ),
        // The bars keep clear of the clock and the home bar for the page.
        Expanded(
          child: MediaQuery(
            data: MediaQuery.of(context)
                .removePadding(
                  removeTop: top != null,
                  removeBottom: phone ? tabBar != null : foot != null,
                )
                .removeViewInsets(removeBottom: phone),
            child: page,
          ),
        ),
        if (phone)
          _OverKeyboard(child: tabBar)
        else if (foot != null)
          DefaultTextStyle(
            style: part.type.base,
            textAlign: TextAlign.center,
            child: LayoutBuilder(
              builder: (context, box) => Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: math.min(50, box.maxWidth * 0.05),
                  vertical: 24,
                ),
                child: foot,
              ),
            ),
          ),
      ],
    );
    return ColoredBox(
      color: part.look.backgroundColor ?? part.colors.layout,
      child: phone && branches != null
          ? page
          : phone
          ? column
          : beside == null
          ? RawAboveKeyboard(child: column)
          : Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // A message stands in the middle of the page beside it.
                RawToasterKeepClear(
                  edge: RawKeepClearEdge.start,
                  child: beside,
                ),
                // The side keeps clear of the notch on its side of the window.
                Expanded(
                  child: MediaQuery.removePadding(
                    context: context,
                    removeLeft: part.direction == TextDirection.ltr,
                    removeRight: part.direction == TextDirection.rtl,
                    child: RawAboveKeyboard(child: column),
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
      ..add(IntProperty('items', items?.length, defaultValue: null))
      ..add(IntProperty('selectedIndex', selectedIndex, defaultValue: null))
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}

// The places of an [AntLayout.branches] and their pages: ui_core's shell with
// the bar on a phone, and without its own navigation beside the side.
class _Places extends StatefulWidget {
  const _Places(this.layout);

  final AntLayout layout;

  @override
  State<_Places> createState() => _PlacesState();
}

class _PlacesState extends State<_Places> {
  // The pages stay as a window goes from a phone's width to a computer's.
  final GlobalKey _shell = GlobalKey(debugLabel: 'AntLayout pages');
  final List<GlobalKey<NavigatorState>> _own = [];
  final AntWaysBack _ways = AntWaysBack();

  @override
  void dispose() {
    _ways.dispose();
    super.dispose();
  }

  List<GlobalKey<NavigatorState>> get _navigators {
    if (widget.layout.navigatorKeys case final given?) return given;
    while (_own.length < widget.layout.items!.length) {
      _own.add(GlobalKey(debugLabel: 'AntLayout place ${_own.length}'));
    }
    return _own;
  }

  // The open place chosen again goes back to its first page, as on the bar.
  void _choose(int index) {
    if (index == widget.layout.selectedIndex) {
      _navigators[index].currentState?.popUntil((route) => route.isFirst);
    }
    widget.layout.onChanged!(index);
  }

  @override
  Widget build(BuildContext context) {
    final layout = widget.layout;
    final items = layout.items!;
    final theme = AntTheme.of(context);
    final phone = AntPart(context, [
      layout.style,
      theme.layoutStyle,
    ], const {}).isMobile;
    final bar = [theme.tabBarStyle];
    final media = MediaQuery.of(context);
    final pages = RawAdaptiveShell.branches(
      key: _shell,
      mode: phone ? RawNavigationMode.bar : RawNavigationMode.rail,
      resizeToAvoidBottomInset: true,
      navigatorKeys: _navigators,
      backBehavior: layout.backBehavior,
      hideBarOnPush: layout.hideBarOnPush,
      destinations: [
        for (final item in items)
          RawNavigationDestination(
            label:
                item.semanticLabel ??
                [item.label, ?antBadgeWords(context, item.badge)].join(', '),
            icon: item.icon ?? const SizedBox.shrink(),
            enabled: item.enabled,
          ),
      ],
      selectedIndex: layout.selectedIndex!,
      onDestinationSelected: layout.onChanged,
      mouseCursor: AntPart.cursor(bar, enabled: layout.onChanged != null),
      destinationBuilder: (context, _, details) => AntTabBarPlace(
        item: items[details.index],
        layers: bar,
        states: details.states,
      ),
      navigationBuilder: (context, details) => !phone
          ? const SizedBox.shrink()
          // It stays as high as it is while the keyboard comes up over it.
          : MediaQuery(
              data: media.copyWith(
                padding: media.padding.copyWith(
                  bottom: media.viewPadding.bottom,
                ),
              ),
              child: AntTabBarGround(
                layers: bar,
                child: details.group(
                  Row(
                    children: [
                      for (final place in details.destinations)
                        Expanded(child: place),
                    ],
                  ),
                ),
              ),
            ),
      branches: [
        // The first pages have no way back, and theirs is not the header's.
        for (final page in layout.branches!)
          (context) => AntWayBack(child: Builder(builder: page)),
      ],
    );
    final narrow = media.size.width < 992;
    return layout._frame(
      context,
      AntPlacesScope(showBack: layout.showBack, ways: _ways, child: pages),
      ways: _ways,
      side:
          layout.sider ??
          AntSider(
            collapsed: narrow,
            child: AntMenu<int>(
              value: layout.selectedIndex,
              onChanged: layout.onChanged == null ? null : _choose,
              items: [
                for (final (i, item) in items.indexed)
                  AntMenuItem(
                    value: i,
                    label: item.label,
                    icon: item.icon,
                    extra: item.badge,
                    enabled: item.enabled,
                  ),
              ],
            ),
          ),
    );
  }
}

// The foot of a phone's page: the bar, or the keyboard over it where that is
// higher, so that the page ends above both.
class _OverKeyboard extends StatelessWidget {
  const _OverKeyboard({required this.child});

  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: media.viewInsets.bottom),
      child: Align(
        alignment: Alignment.bottomCenter,
        heightFactor: 1,
        // It stays as high as it is while the keyboard comes up over it.
        child: MediaQuery(
          data: media
              .removeViewInsets(removeBottom: true)
              .copyWith(
                padding: media.padding.copyWith(
                  bottom: media.viewPadding.bottom,
                ),
              ),
          child: child ?? const SizedBox.shrink(),
        ),
      ),
    );
  }
}

/// The side of an [AntLayout], with a menu that can be collapsed to its icons.
///
/// An [AntMenu] in it takes its background, dark or light.
///
/// ```dart
/// AntSider(
///   collapsed: narrow,
///   onCollapsed: (next) => setState(() => narrow = next),
///   child: AntMenu(
///     items: places,
///     value: place,
///     onChanged: (next) => setState(() => place = next),
///   ),
/// )
/// ```
///
/// {@category Layout}
class AntSider extends StatelessWidget {
  /// A side with [child].
  const AntSider({
    super.key,
    this.collapsed = false,
    this.onCollapsed,
    this.width = 200,
    this.collapsedWidth = 80,
    this.dark,
    this.header,
    this.footer,
    this.semanticLabel,
    this.style,
    required this.child,
  });

  /// Whether it has the [collapsedWidth]. An [AntMenu] in it then shows only
  /// its icons.
  final bool collapsed;

  /// Called with the new value for [collapsed] when the button at the bottom is
  /// pressed; null shows no button.
  final ValueChanged<bool>? onCollapsed;

  /// The width.
  final double width;

  /// The width while it is [collapsed].
  final double collapsedWidth;

  /// Whether it has white text on [AntColors.sider], also in light mode, or
  /// with false dark text on [AntColors.container].
  ///
  /// When null, the background is that of the [style], or [AntColors.sider],
  /// and the text is white if that is dark.
  final bool? dark;

  /// What is above the menu and doesn't scroll, such as the logo.
  final Widget? header;

  /// What is below the menu and doesn't scroll.
  final Widget? footer;

  /// The name of the button at the bottom for a screen reader; in the app's
  /// language when null.
  final String? semanticLabel;

  /// Its style, over [AntThemeData.siderStyle].
  ///
  /// Uses only `backgroundColor` and `foregroundColor`, the colour of the
  /// [header], the [footer] and the button.
  final AntStyle? style;

  /// The menu.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = AntTheme.of(context);
    final layers = [style, theme.siderStyle];
    final part = AntPart(context, layers, const {});
    final c = part.colors;
    final fill =
        part.look.backgroundColor ??
        (this.dark ?? true ? c.sider : c.container);
    final dark =
        this.dark ??
        Color.alphaBlend(fill, c.container).computeLuminance() < 0.5;
    final change = onCollapsed;
    // The words over and under the menu have the colour of those in it.
    final ink = part.ink(dark ? const Color(0xFFFFFFFF) : c.text);
    Widget? inked(Widget? child) => child == null
        ? null
        : IconTheme.merge(
            data: IconThemeData(color: ink),
            child: DefaultTextStyle.merge(
              style: TextStyle(color: ink),
              child: child,
            ),
          );
    final top = inked(header), foot = inked(footer);
    // Drawn out, it uncovers the menu as wide as it will be: its rows need that
    // room from the first frame on.
    final inside = collapsed ? null : width - (dark ? 0 : 1);
    return AnimatedContainer(
      duration: rawReduceMotionOf(context) ? Duration.zero : antMid,
      curve: Curves.ease,
      width:
          (collapsed ? collapsedWidth : width) +
          RawNavigationSafeArea.widthOf(context),
      decoration: BoxDecoration(
        color: fill,
        border: dark
            ? null
            : BorderDirectional(end: BorderSide(color: c.split)),
      ),
      child: RawNavigationSafeArea(
        child: ClipRect(
          child: OverflowBox(
            alignment: AlignmentDirectional.centerStart,
            minWidth: inside,
            maxWidth: inside,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ?top,
                Expanded(
                  child: AntSideScope(
                    ground: fill,
                    dark: dark,
                    collapsed: collapsed,
                    child: SingleChildScrollView(primary: false, child: child),
                  ),
                ),
                ?foot,
                if (change != null)
                  RawButton(
                    onPressed: () => change(!collapsed),
                    expanded: !collapsed,
                    semanticLabel:
                        semanticLabel ??
                        (collapsed
                            ? RawWidgetsLocalizations.of(context)
                                  .showSidebarTooltip
                            : RawWidgetsLocalizations.of(context)
                                  .hideSidebarTooltip),
                    mouseCursor: SystemMouseCursors.click,
                    builder: (context, states, _) {
                      final part = AntPart(context, layers, states);
                      final ltr = part.direction == TextDirection.ltr;
                      return AntSurface(
                        face: AntFace(
                          fill: Color.alphaBlend(
                            part.isHovered || part.isPressed
                                ? c.fillQuaternary
                                : c.fillQuaternary.withValues(alpha: 0),
                            !dark
                                ? fill
                                : fill == const Color(0xFF001529)
                                ? const Color(0xFF002140)
                                : Color.alphaBlend(
                                    const Color(0x14FFFFFF),
                                    fill,
                                  ),
                          ),
                          radius: 0,
                          focus: part.isFocused,
                          focusGap: -4,
                        ),
                        child: SizedBox(
                          height: 48,
                          child: Center(
                            child: AntIcon(
                              collapsed == ltr
                                  ? AntIcons.rightOutlined
                                  : AntIcons.leftOutlined,
                              size: 14,
                              color: ink,
                            ),
                          ),
                        ),
                      );
                    },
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
      ..add(FlagProperty('collapsed', value: collapsed, ifTrue: 'drawn in'))
      ..add(DoubleProperty('width', width))
      ..add(FlagProperty('dark', value: dark, ifTrue: 'dark', ifFalse: 'light'))
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}
