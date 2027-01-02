import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart' show SchedulerPhase;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../face/face.dart';
import '../face/fading.dart';
import '../face/ground.dart';
import '../face/scene.dart';
import '../face/surface.dart';
import '../icons/icons.dart';
import '../page_route.dart' show HyperPlaceScope;
import '../theme/colors.dart';
import '../theme/motion.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'app_bar.dart' show hyperWideWidth;
import 'button.dart';
import 'common.dart';
import 'edge_fade.dart';
import 'foot_veil.dart';
import 'kit.dart';
import 'pill_row.dart';
import 'places.dart';
import 'row_face.dart' show hyperRowHover;

/// A destination of a [HyperScaffold], such as "Today".
///
/// {@category Navigation}
@immutable
class HyperDestination {
  /// A destination with [icon] and [label].
  const HyperDestination({
    required this.icon,
    required this.label,
    this.badge,
    this.badgeLabel,
  });

  /// The icon, a filled one.
  final Widget icon;

  /// The label.
  final String label;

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
typedef HyperBackBehavior = RawBranchBackBehavior;

/// The navigation of an app around its pages: a bar at the bottom of a phone, a
/// small bar at the top from 760 wide, and a sidebar from about 1180, which can
/// be hidden.
///
/// Give it the open page as [body]. With [HyperScaffold.branches] each
/// destination keeps its own pages.
///
/// ```dart
/// HyperScaffold(
///   destinations: const [
///     HyperDestination(icon: HyperIcon(HyperIcons.home), label: 'Today'),
///     HyperDestination(icon: HyperIcon(HyperIcons.checklist), label: 'Tasks'),
///   ],
///   selectedIndex: place,
///   onDestinationSelected: (index) => setState(() => place = index),
///   floatingAction: HyperFloatingActionButton(
///     icon: const HyperIcon(HyperIcons.add),
///     semanticLabel: 'New task',
///     onPressed: add,
///   ),
///   body: pages[place],
/// )
/// ```
///
/// {@category Navigation}
class HyperScaffold extends StatefulWidget {
  /// The [destinations] around [body].
  const HyperScaffold({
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
    this.backdrop,
    this.style,
  }) : branches = null,
       navigatorKeys = null,
       backBehavior = RawBranchBackBehavior.firstDestination,
       hideBarOnPush = true;

  /// The [destinations], each with a [Navigator] that starts with its page of
  /// [branches].
  ///
  /// ```dart
  /// HyperScaffold.branches(
  ///   destinations: places,
  ///   selectedIndex: place,
  ///   onDestinationSelected: (index) => setState(() => place = index),
  ///   branches: [
  ///     (context) => const Today(),
  ///     (context) => const Tasks(),
  ///   ],
  /// )
  /// ```
  const HyperScaffold.branches({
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
    this.backdrop,
    this.style,
  }) : body = null;

  /// The destinations in their order.
  final List<HyperDestination> destinations;

  /// The index of the selected destination.
  final int selectedIndex;

  /// Called with the index of the chosen destination.
  final ValueChanged<int> onDestinationSelected;

  /// The open page. It goes on below the bar of a phone, whose height is in its
  /// [MediaQueryData.padding].
  final Widget? body;

  /// The first page of each destination. A page that is opened over it is a
  /// plain one, even if the destination has a [backdrop]; put a `HyperScene`
  /// into it for a picture of its own.
  final List<WidgetBuilder>? branches;

  /// The keys of the navigators, for opening a page from outside.
  final List<GlobalKey<NavigatorState>>? navigatorKeys;

  /// What going back does on the first page of a destination.
  final HyperBackBehavior backBehavior;

  /// Whether the bar of a phone is hidden while a destination has another page
  /// open over its first one.
  final bool hideBarOnPush;

  /// The main button of the app beside the bar of a phone, a
  /// `HyperFloatingActionButton`. On a wide window put it on the page.
  final Widget? floatingAction;

  /// Buttons at the top of the sidebar.
  final List<Widget> sideActions;

  /// What is below the destinations in the sidebar, such as projects or
  /// folders.
  final List<Widget> sideChildren;

  /// Whether the bar of a phone is shown.
  final bool showNavigation;

  /// Whether the bar of a phone is above the page or fixed at the bottom; null
  /// takes [HyperThemeData.bar].
  final HyperBarPlace? bar;

  /// What is behind the open page, the bar and the sidebar, as in a
  /// [HyperScene]; null for a plain page.
  final HyperBackdrop? backdrop;

  /// The style of the navigation, over [HyperThemeData.navigationStyle]: the
  /// text, the icons and the mouse cursor. [HyperStyle.backgroundColor] in
  /// [WidgetState.selected] is behind the open destination.
  final HyperStyle? style;

  @override
  State<HyperScaffold> createState() => _HyperScaffoldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('selectedIndex', selectedIndex))
      ..add(IntProperty('destinations', destinations.length))
      ..add(IntProperty('branches', branches?.length, defaultValue: null))
      ..add(EnumProperty<HyperBarPlace>('bar', bar, defaultValue: null))
      ..add(
        DiagnosticsProperty<HyperBackdrop>(
          'backdrop',
          backdrop,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<HyperStyle>('style', style, defaultValue: null),
      );
  }
}

class _HyperScaffoldState extends State<HyperScaffold> {
  // Whether the list at the side is open: null until someone said.
  bool? _side;

  // The place that was open before.
  int _before = 0;
  final List<GlobalKey<NavigatorState>> _own = [];

  // The page's, which is at another place in the tree on a phone: it keeps its
  // state when the window gets wider or narrower.
  final GlobalKey _page = GlobalKey();

  // The places' navigators.
  List<GlobalKey<NavigatorState>> get _navigators {
    if (widget.navigatorKeys case final keys?) return keys;
    while (_own.length < widget.destinations.length) {
      _own.add(GlobalKey<NavigatorState>());
    }
    return _own;
  }

  // The pages open over the first one of each place, plain ones all.
  final Map<int, Set<Route<dynamic>>> _open = {};

  // Whether a plain page lies between the open place's ground and what floats.
  bool get _isPlain => _open[widget.selectedIndex]?.isNotEmpty ?? false;

  void _onPage(int place, Route<dynamic> page, bool isOpen) {
    final pages = _open.putIfAbsent(place, () => {});
    if (!(isOpen ? pages.add(page) : pages.remove(page))) return;
    if (pages.length > 1 || isOpen != pages.isNotEmpty) return;
    void change() {
      if (mounted) setState(() {});
    }

    // A router changes its pages while the app is built.
    if (WidgetsBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      WidgetsBinding.instance.addPostFrameCallback((_) => change());
    } else {
      change();
    }
  }

  // What floats over the open page, in the look for what is behind it.
  Widget _floats(WidgetBuilder builder) => HyperOffScene(
    isOff: _isPlain,
    backdrop: widget.backdrop,
    child: Builder(builder: builder),
  );

  @override
  void didUpdateWidget(HyperScaffold old) {
    super.didUpdateWidget(old);
    if (old.selectedIndex != widget.selectedIndex) _before = old.selectedIndex;
  }

  // From here on the list stands beside the page; under it, over the page.
  static const double _beside = 1180;

  // How much of the window the list takes: more for large words, so that a long
  // one isn't broken.
  static double _widthOf(BuildContext context) =>
      272 * (MediaQuery.textScalerOf(context).scale(16) / 16).clamp(1.0, 1.35);

  void _choose(int index, {required bool over}) {
    if (over && (_side ?? false)) setState(() => _side = false);
    widget.onDestinationSelected(index);
  }

  // The small bar's places: the open one goes back to its first page.
  void _chooseSmall(int index) {
    if (widget.branches != null && index == widget.selectedIndex) {
      _navigators[index].currentState?.popUntil((route) => route.isFirst);
    }
    widget.onDestinationSelected(index);
  }

  @override
  Widget build(BuildContext context) => HyperSceneTheme(
    backdrop: widget.backdrop,
    child: LayoutBuilder(
      builder: (context, box) => HyperFootScope(
        floats:
            box.maxWidth < hyperWideWidth &&
            (widget.bar ?? HyperTheme.of(context).bar) ==
                HyperBarPlace.floating,
        hides: widget.hideBarOnPush,
        safe: MediaQuery.paddingOf(context).bottom,
        layers: [widget.style, HyperTheme.of(context).navigationStyle],
        child: _shell(context, box),
      ),
    ),
  );

  Widget _shell(BuildContext context, BoxConstraints box) {
    final layers = [widget.style, HyperTheme.of(context).navigationStyle];
    final place = widget.bar ?? HyperTheme.of(context).bar;
    final wide = box.maxWidth >= hyperWideWidth;
    return HyperGrounded(
      backdrop: widget.backdrop,
      // On a phone two pages go past each other, each on its own ground.
      paints: wide,
      child: Builder(
        builder: (context) {
          final beside = box.maxWidth >= _beside + _widthOf(context) - 272;
          final open = wide && (_side ?? beside);
          final mode = wide ? RawNavigationMode.sidebar : RawNavigationMode.bar;
          final places = [
            for (final d in widget.destinations)
              RawNavigationDestination(label: d._spoken, icon: d.icon),
          ];
          final cursor = HyperPart.cursor(layers);
          void choose(int index) => _choose(index, over: !beside);
          Widget piece(
            BuildContext context,
            RawNavigationDestination _,
            RawDestinationDetails details,
          ) => _Place(
            destination: widget.destinations[details.index],
            open: details.index == widget.selectedIndex,
            wide: wide,
            states: details.states,
            layers: layers,
          );
          Widget navigation(
            BuildContext context,
            RawNavigationDetails details,
          ) => wide && beside
              ? _list(context, layers, details, open: open, beside: true)
              : _floats(
                  (context) => wide
                      ? _list(
                          context,
                          layers,
                          details,
                          open: open,
                          beside: false,
                        )
                      : _dock(context, layers, details, place),
                );
          final pages = widget.branches;
          return HyperSprung(
            value: open ? 1 : 0,
            motion: HyperMotion.fold,
            builder: (context, t, child) => _Fold(t: t, child: child!),
            child: pages == null
                ? RawAdaptiveShell(
                    mode: mode,
                    showNavigation: widget.showNavigation,
                    navigationMotion: HyperMotion.fold,
                    extendBody: true,
                    destinations: places,
                    selectedIndex: widget.selectedIndex,
                    onDestinationSelected: choose,
                    mouseCursor: cursor,
                    destinationBuilder: piece,
                    navigationBuilder: navigation,
                    body: wide
                        ? Stack(
                            fit: StackFit.expand,
                            children: [
                              _besideList(
                                open,
                                beside,
                                KeyedSubtree(key: _page, child: widget.body!),
                              ),
                              _smallBar(layers, open: open, beside: beside),
                            ],
                          )
                        : HyperPlaces(
                            index: widget.selectedIndex,
                            slides: widget.showNavigation,
                            page: widget.backdrop == null
                                ? HyperTheme.of(context).colors.page
                                : null,
                            child: HyperGrounded(
                              backdrop: widget.backdrop,
                              place: widget.selectedIndex,
                              child: HyperFootVeil(
                                child: RawAboveKeyboard(
                                  child: KeyedSubtree(
                                    key: _page,
                                    child: widget.body!,
                                  ),
                                ),
                              ),
                            ),
                          ),
                  )
                : Stack(
                    fit: StackFit.expand,
                    children: [
                      RawAdaptiveShell.branches(
                        mode: mode,
                        showNavigation: widget.showNavigation,
                        navigationMotion: HyperMotion.fold,
                        extendBody: true,
                        navigatorKeys: _navigators,
                        backBehavior: widget.backBehavior,
                        hideBarOnPush: widget.hideBarOnPush,
                        destinations: places,
                        selectedIndex: widget.selectedIndex,
                        onDestinationSelected: choose,
                        mouseCursor: cursor,
                        destinationBuilder: piece,
                        navigationBuilder: navigation,
                        transitionMotion: wide || !widget.showNavigation
                            ? RawMotion.none
                            : _Branch.motion,
                        transitionBuilder: (context, coming, going, pages) =>
                            _Branch(
                              selected: widget.selectedIndex,
                              before: _before,
                              coming: coming,
                              going: going,
                              backdrop: widget.backdrop,
                              wide: wide,
                              navigators: _navigators,
                              onPage: _onPage,
                              isPlain: (place) =>
                                  _open[place]?.isNotEmpty ?? false,
                              child: wide
                                  ? _besideList(open, beside, pages)
                                  : RawAboveKeyboard(child: pages),
                            ),
                        branches: [
                          for (final page in pages)
                            (context) => HyperFootVeil(
                              isFirst: true,
                              child: Builder(builder: page),
                            ),
                        ],
                      ),
                      if (wide) _smallBar(layers, open: open, beside: beside),
                    ],
                  ),
          );
        },
      ),
    );
  }

  // The page beside the list, or under it.
  Widget _besideList(bool open, bool beside, Widget page) => Builder(
    builder: (context) {
      final media = MediaQuery.of(context);
      final view = MediaQueryData.fromView(View.of(context));
      final padding = media.padding.copyWith(
        left: view.padding.left,
        right: view.padding.right,
        top: media.padding.top + (open ? 0 : 58),
      );
      final shown = MediaQuery(
        data: media.copyWith(padding: padding),
        child: RawAboveKeyboard(child: page),
      );
      return Builder(
        builder: (context) => Padding(
          padding: EdgeInsetsDirectional.only(
            start: beside ? _startOf(context, _Fold.of(context)) : 0,
          ),
          child: shown,
        ),
      );
    },
  );

  // Where the page begins beside a list that is open by [t].
  static double _startOf(BuildContext context, double t) {
    final view = MediaQueryData.fromView(View.of(context));
    final start = Directionality.of(context) == TextDirection.ltr
        ? view.padding.left
        : view.padding.right;
    return (start + _widthOf(context)) * math.max(0, t);
  }

  // The small bar at the page's top while the list is away.
  Widget _smallBar(
    List<HyperStyle?> layers, {
    required bool open,
    required bool beside,
  }) => Builder(
    builder: (context) {
      final t = _Fold.of(context);
      return Stack(
        fit: StackFit.expand,
        children: [
          if (t < 0.999)
            PositionedDirectional(
              top: MediaQuery.paddingOf(context).top + 16,
              start: beside ? _startOf(context, t) : 0,
              end: 0,
              child: IgnorePointer(
                ignoring: open,
                child: ExcludeSemantics(
                  excluding: open,
                  child: HyperFading(
                    opacity: AlwaysStoppedAnimation((1 - t).clamp(0.0, 1.0)),
                    child: Transform.translate(
                      offset: Offset(0, -14 * t),
                      child: Transform.scale(
                        scale: 1 - 0.2 * t,
                        child: Padding(
                          // Between the notches of a phone held sideways.
                          padding:
                              const EdgeInsets.symmetric(horizontal: 12) +
                              MediaQuery.paddingOf(context)
                                  .copyWith(top: 0, bottom: 0),
                          child: Center(
                            child: _floats(
                              (context) => _small(context, layers),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      );
    },
  );

  // The small bar at the top of a wide window without its list.
  Widget _small(BuildContext context, List<HyperStyle?> layers) {
    final part = HyperPart(context, layers, const {});
    return RawToasterKeepClear(
      child: _GlassBar(
        part: part,
        // Over whatever a wide page shows it covers more than a phone's bar.
        fill: part.colors.isDark || part.colors.isScene
            ? null
            : part.colors.bar.withValues(alpha: 0.78),
        child: Padding(
          padding: const EdgeInsets.all(3),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // As the places beside it: the line of focus on its own edge.
              HyperToolbarScope(
                child: HyperIconButton.plain(
                  style: const HyperStyle(
                    minimumSize: WidgetStatePropertyAll(Size(46, 38)),
                  ),
                  icon: const HyperIcon(HyperIcons.sidebar, size: 22),
                  semanticLabel: RawWidgetsLocalizations.of(context)
                      .showSidebarTooltip,
                  onPressed: () => setState(() => _side = true),
                ),
              ),
              // Wider than the window, the places scroll.
              Flexible(
                child: HyperEdgeFade(
                  child: ScrollConfiguration(
                    behavior: ScrollConfiguration.of(context)
                        .copyWith(scrollbars: false),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: HyperInView(
                        index: widget.selectedIndex,
                        isChosen: (place) =>
                            place is RawButton && place.selected,
                        child: RawNavigationGroup(
                          mode: RawNavigationMode.top,
                          selectedIndex: widget.selectedIndex,
                          count: widget.destinations.length,
                          child: HyperPillRow(
                            index: widget.selectedIndex,
                            pill: (context, held) =>
                                _pill(part, layers, held: held),
                            children: [
                              for (final (index, d)
                                  in widget.destinations.indexed)
                                RawNavigationItem(
                                  index: index,
                                  child: _smallPlace(d, index, layers),
                                ),
                            ],
                          ),
                        ),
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

  Widget _smallPlace(
    HyperDestination place,
    int index,
    List<HyperStyle?> layers,
  ) => RawButton(
    onPressed: () => _chooseSmall(index),
    selected: index == widget.selectedIndex,
    semanticSelected: index == widget.selectedIndex,
    mouseCursor: HyperPart.cursor(layers),
    builder: (context, states, _) {
      final part = HyperPart(context, layers, states);
      return HyperSurface(
        states: states,
        feel: part.feel,
        washes: index != widget.selectedIndex,
        hoverBy: hyperRowHover,
        face: HyperFace(
          fill: part.colors.bar.withValues(alpha: 0),
          radius: 100,
          line: part.isFocused ? 1 : 0,
          lineGap: -2.5,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 38),
          child: Padding(
            // On a small tablet the names stand closer.
            padding: EdgeInsets.symmetric(
              horizontal: MediaQuery.sizeOf(context).width < 900 ? 10 : 16,
            ),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: Text(
                place.label,
                maxLines: 1,
                style: part.text(
                  part.theme.textTheme.control.copyWith(fontSize: 15.3),
                  part.ink(part.colors.ink),
                ),
              ),
            ),
          ),
        ),
      );
    },
  );

  // The list at the side: a card of its own, clear of the window's edges.
  Widget _list(
    BuildContext context,
    List<HyperStyle?> layers,
    RawNavigationDetails details, {
    required bool open,
    required bool beside,
  }) {
    final part = HyperPart(context, layers, const {});
    final toStart = Directionality.of(context) == TextDirection.ltr ? -1 : 1;
    final width = _widthOf(context);
    final c = part.colors;
    final list = SafeArea(
      child: SizedBox(
        width: width,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: HyperSurface(
            feel: part.feel,
            face: part.rimmed(
              HyperFace(
                // Beside the page nothing goes on behind it that could be seen.
                fill: beside && !c.isScene
                    ? Color.lerp(c.page, c.card, 0.45)!
                    : c.raised,
                edge: c.isScene
                    ? null
                    : Color(c.isDark ? 0x14FFFFFF : 0xFFFFFFFF),
                edgeWidth: c.isScene ? 0 : 1,
                material: beside ? HyperMaterial.card : HyperMaterial.glass,
                radius: 20 * part.feel.corners!,
                lift: HyperLift.low,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      HyperIconButton.plain(
                        icon: const HyperIcon(HyperIcons.sidebar),
                        semanticLabel: RawWidgetsLocalizations.of(context)
                            .hideSidebarTooltip,
                        onPressed: () => setState(() => _side = false),
                      ),
                      const Spacer(),
                      ...widget.sideActions,
                    ],
                  ),
                  const SizedBox(height: 6),
                  Expanded(
                    child: SingleChildScrollView(
                      primary: false,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          details.group(
                            HyperPillRow(
                              index: widget.selectedIndex,
                              direction: Axis.vertical,
                              expand: true,
                              gap: 2,
                              pill: (context, held) =>
                                  _pill(part, layers, held: held),
                              children: details.destinations,
                            ),
                          ),
                          if (widget.sideChildren.isNotEmpty) ...[
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 10),
                              child: HyperDivider(indent: 8),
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
      ),
    );
    return ExcludeFocus(
      excluding: !open,
      child: ExcludeSemantics(
        excluding: !open,
        child: IgnorePointer(
          ignoring: !open,
          child: HyperSprung(
            value: open ? 1 : 0,
            motion: HyperMotion.fold,
            // Away it takes no room, which a toast would keep clear.
            builder: (context, t, child) => t <= 0.001
                ? const SizedBox.shrink()
                : Transform.translate(
                    offset: Offset((width + 20) * toStart * (1 - t), 0),
                    child: HyperFading(
                      opacity: AlwaysStoppedAnimation(
                        (t * 1.4).clamp(0.0, 1.0),
                      ),
                      child: child!,
                    ),
                  ),
            child: list,
          ),
        ),
      ),
    );
  }

  // A phone's bar with the main action beside it; the page goes out under it.
  Widget _dock(
    BuildContext context,
    List<HyperStyle?> layers,
    RawNavigationDetails details,
    HyperBarPlace place,
  ) {
    final foot = MediaQuery.paddingOf(context).bottom;
    final action = widget.floatingAction;
    final bar = _BarPiece(
      layers: layers,
      names: [for (final place in widget.destinations) place.label],
      places: details.destinations,
      // A round button and its gap.
      beside: action == null ? 0 : 12 + 55,
      selected: widget.selectedIndex,
      fixed: place == HyperBarPlace.fixed,
      onSelected: widget.onDestinationSelected,
      group: details.group,
    );
    if (place == HyperBarPlace.fixed) {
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
          _FootBar(
            layers: layers,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const HyperDivider(),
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
    // The page itself gets fainter towards the foot: [HyperFootVeil].
    return Padding(
      padding: EdgeInsets.fromLTRB(12, 20, 12, math.max(25.5, foot)),
      // The two blur what lies behind them together.
      child: BackdropGroup(
        child: HyperDockScope(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(child: bar),
              if (action != null) ...[const SizedBox(width: 12), action],
            ],
          ),
        ),
      ),
    );
  }
}

// How far the list at the side is open.
class _Fold extends InheritedWidget {
  const _Fold({required this.t, required super.child});

  final double t;

  static double of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Fold>()!.t;

  @override
  bool updateShouldNotify(_Fold old) => t != old.t;
}

// The pages of one place with a navigator of its own. On a phone the pages of
// two places go past side by side, each on its own ground.
class _Branch extends StatefulWidget {
  const _Branch({
    required this.selected,
    required this.before,
    required this.coming,
    required this.going,
    required this.backdrop,
    required this.wide,
    required this.navigators,
    required this.onPage,
    required this.isPlain,
    required this.child,
  });

  /// The index of the open destination, or of the one before.
  final int selected, before;

  /// How far these pages have come in, or gone out.
  final Animation<double> coming, going;

  /// The backdrop of the open destination.
  final HyperBackdrop? backdrop;

  final bool wide;

  /// The navigators of all destinations.
  final List<GlobalKey<NavigatorState>> navigators;

  /// Called when a page is opened above the first one of a destination, and
  /// when it closes.
  final void Function(int place, Route<dynamic> page, bool isOpen) onPage;

  /// Whether a page is above the first one of a destination.
  final bool Function(int place) isPlain;

  final Widget child;

  /// [HyperMotion.places] with a short delay.
  static const motion = RawMotion.timed(
    duration: Duration(milliseconds: 600),
    curve: Interval(1 / 6, 1, curve: HyperSpringCurve(0.92, 341, 0.5)),
  );

  @override
  State<_Branch> createState() => _BranchState();
}

class _BranchState extends State<_Branch> {
  // A place's pages are made as it opens for the first time.
  late final int _place = widget.selected;

  // The ground it had when it was open last.
  HyperBackdrop? _backdrop;

  @override
  Widget build(BuildContext context) {
    final isOpen = widget.selected == _place;
    if (isOpen) _backdrop = widget.backdrop;
    final other = isOpen ? widget.before : widget.selected;
    final ltr = Directionality.of(context) == TextDirection.ltr;
    final side = (_place < other) == ltr ? -1.0 : 1.0;
    return AnimatedBuilder(
      animation: Listenable.merge([widget.coming, widget.going]),
      builder: (context, child) => FractionalTranslation(
        translation: Offset(
          widget.wide
              ? 0
              : side * (1 - widget.coming.value + widget.going.value),
          0,
        ),
        child: child,
      ),
      child: HyperSceneTheme(
        backdrop: _backdrop,
        child: HyperGrounded(
          backdrop: _backdrop,
          paints: !widget.wide,
          place: _place,
          child: HyperFootVeil(
            isFirst: false,
            isPlain: widget.isPlain(_place),
            child: HyperPlaceScope(
              navigator: widget.navigators[_place],
              onPage: (page, isOpen) => widget.onPage(_place, page, isOpen),
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }
}

// The pill under the open place.
Widget _pill(HyperPart part, List<HyperStyle?> layers, {required bool held}) {
  final c = part.colors;
  final own = RawStyleOf(layers, const {WidgetState.selected}).backgroundColor;
  return HyperSurface(
    feel: part.feel,
    face: HyperFace(
      fill: own ?? (held ? c.held : hyperChosenInBar(c, atFoot: true)),
      radius: part.feel.corners == 0 ? 0 : 100,
      edge: const Color(0x99FFFFFF),
      edgeWidth: held ? 1 : 0,
    ),
  );
}

// The bar at a phone's foot, with its places in a row.
class _BarPiece extends StatelessWidget {
  const _BarPiece({
    required this.layers,
    required this.names,
    required this.places,
    required this.selected,
    required this.onSelected,
    this.fixed = false,
    this.beside = 0,
    this.group,
  });

  final List<HyperStyle?> layers;
  final List<String> names;
  final List<Widget> places;
  final int selected;
  final ValueChanged<int>? onSelected;
  final bool fixed;

  /// The space that the main button needs beside it.
  final double beside;
  final Widget Function(Widget child)? group;

  // How far the names may grow with the reader's text: by a third at most, all
  // to one size, and no further than the longest has room for.
  double _most(BuildContext context, HyperPart part) {
    const most = 1.3;
    final reader = MediaQuery.textScalerOf(context);
    if (reader.scale(10) <= 10) return most;
    final window =
        MediaQuery.sizeOf(context).width -
        MediaQuery.paddingOf(context).horizontal;
    final room = fixed
        ? window
        : math.min(window - 24 - beside - 15, 82.0 * places.length);
    final style = part.text(part.theme.textTheme.caption, part.colors.ink);
    final icon = reader.scale(part.look.iconSize ?? 23);
    for (var size = most; size > 1; size -= 0.05) {
      var wide = 0.0;
      for (final name in names) {
        final words = TextPainter(
          text: TextSpan(text: name, style: style),
          textDirection: Directionality.of(context),
          textScaler: reader.clamp(maxScaleFactor: size),
          maxLines: 1,
        )..layout();
        // Never narrower than its icon, with a little air at both sides.
        wide += math.max(icon, words.width) + 5;
        words.dispose();
      }
      if (wide <= room) return size;
    }
    return 1;
  }

  @override
  Widget build(BuildContext context) {
    final part = HyperPart(context, layers, const {});
    final spread = fixed
        ? const EdgeInsets.symmetric(horizontal: -6, vertical: -4)
        : const EdgeInsets.symmetric(horizontal: 4.8, vertical: -2.7);
    final row = HyperPillRow(
      index: selected,
      expand: true,
      onCarried: fixed ? null : onSelected,
      spread: spread,
      pill: (context, held) => _pill(part, layers, held: held),
      children: places,
    );
    final whole = _BarPlaces(
      most: _most(context, part),
      spread: spread,
      child: group == null ? row : group!(row),
    );
    if (fixed) return SizedBox(width: double.infinity, child: whole);
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: 82.0 * places.length + 15),
      child: _GlassBar(
        part: part,
        fill: hyperFootFill(part),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 7.5),
          child: whole,
        ),
      ),
    );
  }
}

// What the places in a bar at the foot share.
class _BarPlaces extends InheritedWidget {
  const _BarPlaces({
    required this.most,
    required this.spread,
    required super.child,
  });

  // How far the names under the icons may grow with the reader's text.
  final double most;

  // How far the pill reaches past its place.
  final EdgeInsets spread;

  static _BarPlaces? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_BarPlaces>();

  @override
  bool updateShouldNotify(_BarPlaces old) =>
      most != old.most || spread != old.spread;
}

// The ground of a bar that stands at the foot from side to side: solid on a
// plain page. Over a picture it is glass, or the words that go under it would
// be read through it.
class _FootBar extends StatelessWidget {
  const _FootBar({required this.layers, required this.child});

  final List<HyperStyle?> layers;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final part = HyperPart(context, layers, const {});
    final c = part.colors;
    if (!hyperHasGround(context)) {
      return ColoredBox(color: Color.alphaBlend(c.bar, c.page), child: child);
    }
    return HyperSurface(
      // It runs out of the window on three sides: no rim there.
      feel: part.feel.copyWith(
        glass: part.feel.glass?.copyWith(rim: 0, bend: 0),
      ),
      face: HyperFace(
        fill: c.bar,
        material: HyperMaterial.glass,
        radius: 0,
        lift: HyperLift.none,
      ),
      child: child,
    );
  }
}

// The pill of glass an app's places stand on.
class _GlassBar extends StatelessWidget {
  const _GlassBar({required this.part, required this.child, this.fill});

  final HyperPart part;
  final Widget child;

  /// Its colour; null takes that of the bar.
  final Color? fill;

  @override
  Widget build(BuildContext context) => HyperGround(
    kind: HyperGroundKind.glass,
    child: HyperSurface(
      feel: part.feel,
      face: part.rimmed(
        HyperFace(
          fill: fill ?? part.colors.bar,
          material: HyperMaterial.glass,
          radius: part.feel.corners == 0 ? 0 : 100,
          edge: part.isStrong ? part.colors.rule : part.flatEdge,
          edgeWidth: part.isStrong || part.flatEdge != null ? 1 : 0,
          lift: HyperLift.low,
        ),
      ),
      child: child,
    ),
  );
}

/// The navigation bar at the bottom of a phone. A [HyperScaffold] has one; use
/// this for a layout of your own.
///
/// ```dart
/// HyperNavigationBar(
///   destinations: const [
///     HyperDestination(icon: HyperIcon(HyperIcons.home), label: 'Today'),
///     HyperDestination(icon: HyperIcon(HyperIcons.time), label: 'Time'),
///   ],
///   selectedIndex: place,
///   onDestinationSelected: (index) => setState(() => place = index),
/// )
/// ```
///
/// {@category Navigation}
class HyperNavigationBar extends StatelessWidget {
  /// A bar with [destinations], of which the one numbered [selectedIndex] is
  /// open.
  const HyperNavigationBar({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.semanticLabel,
    this.style,
  });

  /// The destinations in their order.
  final List<HyperDestination> destinations;

  /// The index of the selected destination.
  final int selectedIndex;

  /// Called with the index of the destination that is pressed; null disables it.
  final ValueChanged<int>? onDestinationSelected;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [HyperThemeData.navigationStyle].
  final HyperStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, HyperTheme.of(context).navigationStyle];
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
          names: [for (final place in destinations) place.label],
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
                  mouseCursor: HyperPart.cursor(
                    layers,
                    enabled: choose != null,
                  ),
                  builder: (context, states, _) => _Place(
                    destination: destination,
                    open: index == selectedIndex,
                    wide: false,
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
      ..add(
        DiagnosticsProperty<HyperStyle>('style', style, defaultValue: null),
      );
  }
}

/// The navigation at the side of a tablet or a desktop. A [HyperScaffold] has
/// one; use this for a layout of your own, or in a [HyperSideSheet].
///
/// {@category Navigation}
class HyperNavigationRail extends StatelessWidget {
  /// A rail with [destinations], of which the one numbered [selectedIndex] is
  /// open.
  const HyperNavigationRail({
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
  final List<HyperDestination> destinations;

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

  /// Its style, over [HyperThemeData.navigationStyle].
  final HyperStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, HyperTheme.of(context).navigationStyle];
    final part = HyperPart(context, layers, const {});
    final choose = onDestinationSelected;
    return RawNavigationGroup(
      mode: extended ? RawNavigationMode.sidebar : RawNavigationMode.rail,
      selectedIndex: selectedIndex,
      count: destinations.length,
      semanticLabel: semanticLabel,
      child: RawNavigationSafeArea(
        child: SizedBox(
          width: extended ? null : 76,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (header case final top?) ...[top, const SizedBox(height: 12)],
              Expanded(
                child: SingleChildScrollView(
                  primary: false,
                  child: HyperPillRow(
                    index: selectedIndex,
                    direction: Axis.vertical,
                    gap: extended ? 2 : 8,
                    pill: (context, held) => _pill(part, layers, held: held),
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
                            mouseCursor: HyperPart.cursor(
                              layers,
                              enabled: choose != null,
                            ),
                            builder: (context, states, _) => _Place(
                              destination: destination,
                              open: index == selectedIndex,
                              wide: extended,
                              least: 60,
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
      ..add(
        DiagnosticsProperty<HyperStyle>('style', style, defaultValue: null),
      );
  }
}

/// A row in the sidebar below the app's destinations, such as a project or a
/// folder.
///
/// {@category Navigation}
class HyperSideItem extends StatelessWidget {
  /// A row with [label].
  const HyperSideItem({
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

  /// An icon or a [HyperTile] before the label.
  final Widget? icon;

  /// A short number after the label.
  final String? badge;

  /// Whether it is the open one.
  final bool selected;

  /// Its style, over [HyperThemeData.navigationStyle].
  final HyperStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, HyperTheme.of(context).navigationStyle];
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: RawButton(
        onPressed: onPressed,
        selected: selected,
        semanticSelected: selected,
        mouseCursor: HyperPart.cursor(layers, enabled: onPressed != null),
        builder: (context, states, _) => _Place(
          destination: HyperDestination(
            icon: icon ?? const SizedBox.shrink(),
            label: label,
            badge: badge,
          ),
          open: selected,
          wide: true,
          fills: true,
          states: states,
          layers: layers,
        ),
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
    required this.open,
    required this.wide,
    required this.states,
    required this.layers,
    this.fills = false,
    this.least = 0,
  });

  final HyperDestination destination;
  final bool open, wide;

  /// Whether it draws its own background when it is open.
  final bool fills;

  /// Its smallest width with its label below its icon.
  final double least;

  final Set<WidgetState> states;
  final List<HyperStyle?> layers;

  @override
  Widget build(BuildContext context) {
    final part = HyperPart(context, layers, {
      ...states,
      if (open) WidgetState.selected,
    });
    final c = part.colors;
    final type = part.theme.textTheme;
    final ink = part.ink(c.ink);
    return HyperPressable(
      child: HyperSurface(
        states: part.states,
        feel: part.feel,
        // The pill under the open place answers for it, and in a bar for them
        // all.
        washes: open ? wide && fills : _BarPlaces.of(context) == null,
        hoverBy: hyperRowHover,
        // The line of the keyboard goes round the pill's shape.
        overhang: wide
            ? EdgeInsets.zero
            : _BarPlaces.of(context)?.spread ?? EdgeInsets.zero,
        face: HyperFace(
          fill: open && fills ? c.chosen : c.chosen.withValues(alpha: 0),
          radius: part.feel.corners == 0 ? 0 : 100,
          line: part.isFocused ? 1 : 0,
          lineGap: -2.5,
        ),
        child: wide
            ? _row(part, ink)
            : _stack(part, part.text(type.caption, ink)),
      ),
    );
  }

  Widget _row(HyperPart part, Color ink) => ConstrainedBox(
    constraints: BoxConstraints(minHeight: part.height(44)),
    child: Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(12, 6, 14, 6),
      child: HyperWords(
        style: part.text(
          part.theme.textTheme.bodyStrong.copyWith(
            fontSize: 16.3,
            height: 22 / 16.3,
          ),
          ink,
        ),
        iconSize: 22,
        child: Row(
          children: [
            // The words begin at one place after an icon and after a tile.
            ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 28),
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: destination.icon,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(child: Text(destination.label)),
            if (destination.badge case final badge?)
              Text(
                badge,
                style: part.theme.textTheme.secondary.copyWith(
                  color: part.colors.inkFaint,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
          ],
        ),
      ),
    ),
  );

  Widget _stack(HyperPart part, TextStyle style) => ConstrainedBox(
    constraints: BoxConstraints(minWidth: least, minHeight: 54),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 6),
      child: HyperWords(
        style: style,
        textAlign: TextAlign.center,
        iconSize: part.look.iconSize ?? 23,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (destination.badge case final badge?)
              Stack(
                clipBehavior: Clip.none,
                children: [
                  destination.icon,
                  PositionedDirectional(
                    start: 14,
                    top: -5,
                    child: _Count(badge, part.colors),
                  ),
                ],
              )
            else
              destination.icon,
            const SizedBox(height: 2.5),
            // Small words in a small place: they grow by a third at most, and
            // end in dots where they have no room.
            Builder(
              builder: (context) => MediaQuery.withClampedTextScaling(
                maxScaleFactor: _BarPlaces.of(context)?.most ?? 1.3,
                child: Text(
                  destination.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

// The red count on a place's icon.
class _Count extends StatelessWidget {
  const _Count(this.words, this.colors);

  final String words;
  final HyperColors colors;

  @override
  Widget build(BuildContext context) {
    final strong = MediaQuery.maybeHighContrastOf(context) ?? false;
    final fill = strong ? colors.danger : const Color(0xFFF5222D);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(9),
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
              style: HyperTheme.of(context).textTheme.caption
                  .copyWith(fontSize: 11, height: 1.2, color: hyperOn(fill)),
            ),
          ),
        ),
      ),
    );
  }
}
