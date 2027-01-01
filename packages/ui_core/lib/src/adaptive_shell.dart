/// The frame of an app: its navigation and the page beside it, for phones,
/// tablets and desktops.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'above_keyboard.dart';
import 'internal/kept_clear.dart';
import 'internal/key_owner.dart';
import 'internal/panes.dart';
import 'internal/navigation_tab.dart' show ShellNavigation;
import 'internal/roving_focus.dart';
import 'internal/scroll_least.dart';
import 'localizations.dart';
import 'motion.dart';
import 'page_keys.dart';
import 'pressable.dart';
import 'reading_order.dart';
import 'status_bar.dart';
import 'toast.dart';

/// How wide a window is, in Material's five classes.
///
/// {@category Navigation & shell}
enum RawWindowSizeClass {
  /// Below 600, such as a phone held upright.
  compact,

  /// From 600, such as a tablet held upright.
  medium,

  /// From 840, such as a tablet on its side.
  expanded,

  /// From 1200, such as a laptop.
  large,

  /// From 1600, such as a desktop.
  extraLarge;

  /// The class for a [width].
  ///
  /// ```dart
  /// RawWindowSizeClass.fromWidth(900)
  /// ```
  static RawWindowSizeClass fromWidth(double width) => width < 600
      ? compact
      : width < 840
      ? medium
      : width < 1200
      ? expanded
      : width < 1600
      ? large
      : extraLarge;

  /// The class of the window. The [context] rebuilds when the size of the
  /// window changes.
  static RawWindowSizeClass of(BuildContext context) =>
      fromWidth(MediaQuery.sizeOf(context).width);
}

/// How a [RawAdaptiveShell] shows its destinations.
///
/// {@category Navigation & shell}
enum RawNavigationMode {
  /// A bar at the bottom.
  bar,

  /// A narrow column at the start.
  rail,

  /// A wide column at the start.
  sidebar,

  /// A header at the top. It is never used by itself; choose it with
  /// [RawAdaptiveShell.modeForWidth] or [RawAdaptiveShell.mode].
  top;

  /// A bar below the width [rail], a rail from there, and a sidebar from the
  /// width [sidebar].
  ///
  /// ```dart
  /// RawNavigationMode.fromWidth(900, sidebar: 840)
  /// ```
  static RawNavigationMode fromWidth(
    double width, {
    double rail = 600,
    double sidebar = 1200,
  }) {
    assert(rail <= sidebar, 'a rail comes before a sidebar');
    return width < rail
        ? RawNavigationMode.bar
        : width < sidebar
        ? RawNavigationMode.rail
        : RawNavigationMode.sidebar;
  }

  /// Whether the destinations are in a row, as in a bar and a header.
  bool get isHorizontal => this == bar || this == top;
}

/// Returns how to show the navigation for the [width] of the shell.
///
/// {@category Navigation & shell}
typedef RawNavigationModeForWidth = RawNavigationMode Function(double width);

/// A destination in the navigation of an app, such as "Home".
///
/// {@category Recipes}
/// {@category Navigation & shell}
@immutable
class RawNavigationDestination {
  /// A destination with the name [label].
  const RawNavigationDestination({
    required this.label,
    required this.icon,
    this.selectedIcon,
    this.labelWidget,
    this.enabled = true,
    this.data,
  });

  /// The name, also for a screen reader.
  final String label;

  /// The icon.
  final Widget icon;

  /// The icon while it is selected; null uses [icon].
  final Widget? selectedIcon;

  /// Shown in place of [label]; null shows [label]. A screen reader still reads
  /// [label].
  final Widget? labelWidget;

  /// Whether it can be selected.
  final bool enabled;

  /// Anything else your builder needs to draw it, such as a number for a badge.
  final Object? data;
}

/// What a [RawDestinationBuilder] gets to draw a destination.
///
/// {@category Navigation & shell}
@immutable
class RawDestinationDetails {
  /// Made by the shell.
  const RawDestinationDetails({
    required this.states,
    required this.mode,
    required this.index,
    required this.count,
  });

  /// The destination's states, with [WidgetState.selected] for the one shown.
  final Set<WidgetState> states;

  /// Whether it is in a bar, a rail, a sidebar or a header.
  final RawNavigationMode mode;

  /// The place of the destination, from 0.
  final int index;

  /// The number of destinations.
  final int count;
}

/// What a [RawNavigationBuilder] gets to lay out the navigation.
///
/// {@category Navigation & shell}
@immutable
class RawNavigationDetails {
  /// Made by the shell.
  const RawNavigationDetails({
    required this.mode,
    required this.destinations,
    required this.selectedIndex,
    required this.visibility,
    this.pushed = false,
  });

  /// Whether to build a bar, a rail, a sidebar or a header.
  final RawNavigationMode mode;

  /// The destinations. Put them in a row for a bar or a header, and in a column
  /// for a rail or a sidebar.
  final List<Widget> destinations;

  /// The place of the selected destination, from 0.
  final int selectedIndex;

  /// How much of the bar shows, from 0 to 1, while it hides or comes back. A
  /// spring can go past both, so limit it for an `Opacity`.
  final Animation<double> visibility;

  /// Whether a page is open over the first page of the selected destination
  /// ([RawAdaptiveShell.branches]). A dialog or a menu doesn't count.
  final bool pushed;

  /// Groups the [destinations] for a screen reader.
  ///
  /// Use it when a bar or a header holds anything else too, such as a button:
  /// put it round the destinations only.
  Widget group(Widget destinations) =>
      _DestinationGroup(bar: mode.isHorizontal, child: destinations);
}

// The navigation's node: a sidebar's named; a bar's or a header's the tab
// bar, unless the look placed a [_DestinationGroup] round its destinations
// in it.
class _NavigationNode extends SingleChildRenderObjectWidget {
  const _NavigationNode({
    required this.bar,
    required this.label,
    required super.child,
  });

  final bool bar;
  final String? label;

  @override
  _RenderNavigationNode createRenderObject(BuildContext context) =>
      _RenderNavigationNode(bar, label, Directionality.of(context));

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderNavigationNode renderObject,
  ) {
    renderObject
      ..bar = bar
      ..label = label
      ..textDirection = Directionality.of(context);
  }
}

class _RenderNavigationNode extends RenderProxyBox {
  _RenderNavigationNode(this._bar, this._label, this._textDirection);

  bool get bar => _bar;
  bool _bar;
  set bar(bool value) {
    if (value == _bar) return;
    _bar = value;
    markNeedsSemanticsUpdate();
  }

  String? get label => _label;
  String? _label;
  set label(String? value) {
    if (value == _label) return;
    _label = value;
    markNeedsSemanticsUpdate();
  }

  TextDirection get textDirection => _textDirection;
  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsSemanticsUpdate();
  }

  // The destination groups the look placed in it.
  int _groups = 0;

  void _grouped(int by) {
    _groups += by;
    if (attached) markNeedsSemanticsUpdate();
  }

  @override
  void describeSemanticsConfiguration(SemanticsConfiguration config) {
    super.describeSemanticsConfiguration(config);
    config
      ..isSemanticBoundary = true
      ..explicitChildNodes = true;
    if (label case final label?) {
      config
        ..label = label
        ..textDirection = textDirection;
    }
    if (bar && _groups == 0) config.role = SemanticsRole.tabBar;
  }
}

// [RawNavigationDetails.group]: in a bar, the tab bar round the
// destinations alone; it tells the navigation's node it is there.
class _DestinationGroup extends SingleChildRenderObjectWidget {
  const _DestinationGroup({required this.bar, required super.child});

  final bool bar;

  @override
  _RenderDestinationGroup createRenderObject(BuildContext context) =>
      _RenderDestinationGroup(bar);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderDestinationGroup renderObject,
  ) {
    renderObject.bar = bar;
  }
}

class _RenderDestinationGroup extends RenderProxyBox {
  _RenderDestinationGroup(this._bar);

  bool get bar => _bar;
  bool _bar;
  set bar(bool value) {
    if (value == _bar) return;
    _bar = value;
    markNeedsSemanticsUpdate();
  }

  _RenderNavigationNode? _node;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    for (var up = parent; up != null; up = up.parent) {
      if (up is _RenderNavigationNode) {
        _node = up.._grouped(1);
        break;
      }
    }
  }

  @override
  void detach() {
    _node?._grouped(-1);
    _node = null;
    super.detach();
  }

  @override
  void describeSemanticsConfiguration(SemanticsConfiguration config) {
    super.describeSemanticsConfiguration(config);
    if (!bar) return;
    config
      ..isSemanticBoundary = true
      ..explicitChildNodes = true
      ..role = SemanticsRole.tabBar;
  }
}

/// Builds a destination.
///
/// {@category Navigation & shell}
typedef RawDestinationBuilder = Widget Function(
  BuildContext context,
  RawNavigationDestination destination,
  RawDestinationDetails details,
);

/// Builds the navigation round its destinations.
///
/// {@category Navigation & shell}
typedef RawNavigationBuilder = Widget Function(
  BuildContext context,
  RawNavigationDetails details,
);

/// Builds the change from one destination to another. [animation] goes from 0
/// to 1 for the page that comes in, and [secondaryAnimation] from 0 to 1 for
/// the page that goes out.
///
/// ```dart
/// (context, animation, secondaryAnimation, child) => FadeTransition(
///   opacity: animation,
///   child: FadeTransition(
///     opacity: ReverseAnimation(secondaryAnimation),
///     child: child,
///   ),
/// )
/// ```
///
/// {@category Navigation & shell}
typedef RawBranchTransitionBuilder = Widget Function(
  BuildContext context,
  Animation<double> animation,
  Animation<double> secondaryAnimation,
  Widget child,
);

/// Where the back button goes from the first page of a destination.
///
/// {@category Navigation & shell}
enum RawBranchBackBehavior {
  /// To the first destination, and from there out of the app.
  firstDestination,

  /// To the destination that was selected before, and at last out of the app.
  history,

  /// Out of the app.
  none,
}

/// The frame of an app: its navigation as a bar, a rail or a sidebar, depending
/// on the width, and the page beside it.
///
/// You draw it: [destinationBuilder] a destination, and [navigationBuilder] the
/// bar, rail or sidebar round them. Choose other widths, or a header, with
/// [modeForWidth].
///
/// With [RawAdaptiveShell.branches] each destination keeps its own pages. Use
/// the plain constructor when your router already does this.
///
/// F6 moves the focus between the navigation and the page.
///
/// ```dart
/// RawAdaptiveShell(
///   destinations: const [
///     RawNavigationDestination(label: 'Home', icon: Text('⌂')),
///     RawNavigationDestination(label: 'Mail', icon: Text('✉')),
///   ],
///   selectedIndex: 0,
///   onDestinationSelected: (index) {},
///   destinationBuilder: (context, destination, details) =>
///       Text(destination.label),
///   navigationBuilder: (context, details) =>
///       Row(children: details.destinations),
///   body: const Text('Home'),
/// )
/// ```
///
/// {@category Recipes}
/// {@category Navigation & shell}
class RawAdaptiveShell extends StatefulWidget {
  /// A shell round your own [body], such as the one of a router.
  const RawAdaptiveShell({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.destinationBuilder,
    required this.navigationBuilder,
    required Widget this.body,
    this.mode,
    this.modeForWidth,
    this.showNavigation = true,
    this.navigationMotion,
    @Deprecated(
      'Use navigationMotion: RawMotion.spring(dampingRatio: ..., stiffness: ...). This was deprecated in ui_core 3.1.0.',
    )
    this.dampingRatio = 1,
    @Deprecated(
      'Use navigationMotion: RawMotion.spring(dampingRatio: ..., stiffness: ...). This was deprecated in ui_core 3.1.0.',
    )
    this.stiffness = 700,
    this.mouseCursor,
    this.extendBody = false,
    this.resizeToAvoidBottomInset = false,
  }) : branches = null,
       navigatorKeys = null,
       backBehavior = RawBranchBackBehavior.firstDestination,
       hideBarOnPush = false,
       transitionBuilder = null,
       transitionMotion = RawMotion.none,
       assert(dampingRatio > 0 && stiffness > 0);

  /// A shell in which each destination has its own [Navigator], which starts at
  /// its page in [branches] and keeps its pages and their state.
  ///
  /// Selecting the selected destination again goes back to its first page. The
  /// back button closes the last page, and then goes where [backBehavior] says.
  ///
  /// ```dart
  /// RawAdaptiveShell.branches(
  ///   destinations: const [
  ///     RawNavigationDestination(label: 'Home', icon: Text('⌂')),
  ///     RawNavigationDestination(label: 'Mail', icon: Text('✉')),
  ///   ],
  ///   selectedIndex: 0,
  ///   onDestinationSelected: (index) {},
  ///   destinationBuilder: (context, destination, details) =>
  ///       Text(destination.label),
  ///   navigationBuilder: (context, details) =>
  ///       Row(children: details.destinations),
  ///   branches: [
  ///     (context) => const Text('Home'),
  ///     (context) => const Text('Mail'),
  ///   ],
  /// )
  /// ```
  const RawAdaptiveShell.branches({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.destinationBuilder,
    required this.navigationBuilder,
    required List<WidgetBuilder> this.branches,
    this.navigatorKeys,
    this.backBehavior = RawBranchBackBehavior.firstDestination,
    this.hideBarOnPush = true,
    this.transitionBuilder,
    this.transitionMotion = _branchMotion,
    this.mode,
    this.modeForWidth,
    this.showNavigation = true,
    this.navigationMotion,
    @Deprecated(
      'Use navigationMotion: RawMotion.spring(dampingRatio: ..., stiffness: ...). This was deprecated in ui_core 3.1.0.',
    )
    this.dampingRatio = 1,
    @Deprecated(
      'Use navigationMotion: RawMotion.spring(dampingRatio: ..., stiffness: ...). This was deprecated in ui_core 3.1.0.',
    )
    this.stiffness = 700,
    this.mouseCursor,
    this.extendBody = false,
    this.resizeToAvoidBottomInset = false,
  }) : body = null,
       assert(dampingRatio > 0 && stiffness > 0);

  /// The mouse cursor over a destination; a [WidgetStateMouseCursor] can differ
  /// by state. Null uses the click cursor over those that can be selected.
  final MouseCursor? mouseCursor;

  /// The destinations, in order.
  final List<RawNavigationDestination> destinations;

  /// The place of the selected destination, from 0.
  final int selectedIndex;

  /// Called with the destination the user selects, also when it is already
  /// selected. Null disables all of them.
  final ValueChanged<int>? onDestinationSelected;

  /// Builds a destination.
  final RawDestinationBuilder destinationBuilder;

  /// Builds the navigation round the destinations.
  final RawNavigationBuilder navigationBuilder;

  /// The page beside the navigation; null with [branches].
  final Widget? body;

  /// The first page of each destination; null with [body].
  final List<WidgetBuilder>? branches;

  /// Keys for the navigators, one for each destination, to open a page from
  /// outside. Null creates them.
  final List<GlobalKey<NavigatorState>>? navigatorKeys;

  /// Where the back button goes from the first page of a destination.
  final RawBranchBackBehavior backBehavior;

  /// Whether the bar hides while a page is open over the first one. A rail, a
  /// sidebar and a header always stay, and a dialog or a menu doesn't hide the
  /// bar.
  ///
  /// It is always false with a [body] of your own; use [showNavigation] there.
  final bool hideBarOnPush;

  /// Builds the change from one destination to another; null changes at once.
  final RawBranchTransitionBuilder? transitionBuilder;

  /// How the change of [transitionBuilder] moves; [RawMotion.none] changes at
  /// once.
  final RawMotion transitionMotion;

  static const RawMotion _branchMotion = RawMotion.timed(
    duration: Duration(milliseconds: 250),
    curve: Curves.linear,
  );

  /// How the navigation shows; null decides by the width ([modeForWidth]).
  final RawNavigationMode? mode;

  /// Returns how the navigation shows for the width of the shell. Null uses
  /// [RawNavigationMode.fromWidth]: a bar below 600, a rail from there and a
  /// sidebar from 1200.
  ///
  /// ```dart
  /// RawAdaptiveShell(
  ///   modeForWidth: (width) =>
  ///       width < 600 ? RawNavigationMode.bar : RawNavigationMode.top,
  ///   destinations: const [
  ///     RawNavigationDestination(label: 'Home', icon: Text('⌂')),
  ///     RawNavigationDestination(label: 'Mail', icon: Text('✉')),
  ///   ],
  ///   selectedIndex: 0,
  ///   onDestinationSelected: (index) {},
  ///   destinationBuilder: (context, destination, details) =>
  ///       Text(destination.label),
  ///   navigationBuilder: (context, details) =>
  ///       Row(children: details.destinations),
  ///   body: const Text('Home'),
  /// )
  /// ```
  final RawNavigationModeForWidth? modeForWidth;

  /// Whether the bar shows. A rail, a sidebar and a header always show.
  final bool showNavigation;

  /// How the bar hides and comes back. Null is `RawMotion.spring(dampingRatio:
  /// 1, stiffness: 700)`, or the old [dampingRatio] and [stiffness].
  ///
  /// A timed motion runs as a spring of the same duration.
  final RawMotion? navigationMotion;

  /// The spring's damping ratio. Use [navigationMotion].
  @Deprecated(
    'Use navigationMotion: RawMotion.spring(dampingRatio: ..., stiffness: ...). This was deprecated in ui_core 3.1.0.',
  )
  final double dampingRatio;

  /// The spring's stiffness. Use [navigationMotion].
  @Deprecated(
    'Use navigationMotion: RawMotion.spring(dampingRatio: ..., stiffness: ...). This was deprecated in ui_core 3.1.0.',
  )
  final double stiffness;

  /// Whether the page goes on behind the navigation, such as for a bar of
  /// glass.
  ///
  /// The page then gets the size of the navigation as [MediaQueryData.padding].
  /// A list or a [SafeArea] uses it to keep its content clear.
  final bool extendBody;

  /// Whether the page gets shorter when the keyboard of a phone opens, as with
  /// Material's `Scaffold.resizeToAvoidBottomInset`.
  ///
  /// When false, the page keeps its height, and [MediaQueryData.viewInsets]
  /// tells how much of it the keyboard covers.
  final bool resizeToAvoidBottomInset;

  RawMotion get _token =>
      navigationMotion ??
      RawMotion.spring(dampingRatio: dampingRatio, stiffness: stiffness);

  @override
  State<RawAdaptiveShell> createState() => _RawAdaptiveShellState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<MouseCursor>(
        'mouseCursor',
        mouseCursor,
        defaultValue: null,
      ),
    );
    properties
      ..add(
        IterableProperty<String>('destinations', [
          for (final d in destinations) d.label,
        ]),
      )
      ..add(IntProperty('selectedIndex', selectedIndex))
      ..add(
        ObjectFlagProperty<ValueChanged<int>>.has(
          'onDestinationSelected',
          onDestinationSelected,
        ),
      )
      ..add(
        ObjectFlagProperty<RawDestinationBuilder>.has(
          'destinationBuilder',
          destinationBuilder,
        ),
      )
      ..add(
        ObjectFlagProperty<RawNavigationBuilder>.has(
          'navigationBuilder',
          navigationBuilder,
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
        FlagProperty(
          'hideBarOnPush',
          value: hideBarOnPush,
          ifTrue: 'bar hidden on push',
        ),
      )
      ..add(
        ObjectFlagProperty<RawBranchTransitionBuilder>.has(
          'transitionBuilder',
          transitionBuilder,
        ),
      )
      ..add(
        DiagnosticsProperty<RawMotion>(
          'transitionMotion',
          transitionMotion,
          defaultValue: RawMotion.none,
        ),
      )
      ..add(EnumProperty<RawNavigationMode>('mode', mode, defaultValue: null))
      ..add(
        ObjectFlagProperty<RawNavigationModeForWidth>.has(
          'modeForWidth',
          modeForWidth,
        ),
      )
      ..add(
        FlagProperty(
          'showNavigation',
          value: showNavigation,
          ifFalse: 'navigation hidden',
          defaultValue: true,
        ),
      )
      ..add(
        DiagnosticsProperty<RawMotion>(
          'navigationMotion',
          navigationMotion,
          defaultValue: null,
        ),
      )
      ..add(DoubleProperty('dampingRatio', dampingRatio, defaultValue: 1))
      ..add(DoubleProperty('stiffness', stiffness, defaultValue: 700))
      ..add(
        FlagProperty(
          'extendBody',
          value: extendBody,
          ifTrue: 'body under the navigation',
          defaultValue: false,
        ),
      )
      ..add(
        FlagProperty(
          'resizeToAvoidBottomInset',
          value: resizeToAvoidBottomInset,
          ifTrue: 'body over the keyboard',
          defaultValue: false,
        ),
      );
  }
}

class _RawAdaptiveShellState extends State<RawAdaptiveShell>
    with TickerProviderStateMixin {
  final RovingFocus _focus = RovingFocus('RawAdaptiveShell');
  // Whether the navigation was built hidden last, out of the focus' reach.
  bool _wasHidden = false;

  // The body keeps its state as the mode changes and the frame with it.
  final GlobalKey _body = GlobalKey(debugLabel: 'RawAdaptiveShell body');
  _BranchTraversalPolicy? _traversal;
  FocusTraversalPolicy? _fallbackTraversal;
  late final AnimationController _visibility = AnimationController.unbounded(
    vsync: this,
    value: widget.showNavigation ? 1 : 0,
  )..addStatusListener(_barSettled);
  // Where the bar's spring is going: shown or not.
  late bool _barShown = widget.showNavigation;
  // The bar over the body, and whether the body gives it its room.
  late final BarOverPage _over = BarOverPage(
    _visibility.view,
    () => _body.currentContext?.findRenderObject() as RenderBox?,
    barHasRoom: widget.showNavigation,
  );

  // The branches built so far, their own navigators' keys, whether each can
  // go back (a page or a popup over its root: Back closes it), and whether
  // each has a page over its root (which takes the bar away; a popup does
  // not).
  final Set<int> _built = {};
  final List<GlobalKey<NavigatorState>> _keys = [];
  final Map<int, bool> _deep = {};
  final Map<int, bool> _paged = {};
  final Map<int, _BranchPages> _pages = {};

  // Each built branch's coming in and going out, and the branches going
  // out now (painted until they are hidden).
  final Map<int, AnimationController> _in = {};
  final Map<int, AnimationController> _out = {};
  final Set<int> _leaving = {};

  // Where the focus was in each branch it left, to come back to.
  final Map<int, WeakReference<FocusNode>> _lastFocus = {};

  @override
  void initState() {
    super.initState();
    SchedulerBinding.instance.addPostFrameCallback((_) {
      // The first frame's focus requests are applied in microtasks queued as
      // it built, and the request a first page makes once it is in (its
      // route's) queues one more: the second hop comes after them all.
      scheduleMicrotask(() => scheduleMicrotask(_leaveOpeningFocus));
    });
  }

  // A navigator in the body (each branch's, or one of the app's own) takes
  // the focus for its first page as it is made: its own node, or the page's
  // scope. The first Tab then started inside that page, after the
  // navigation and anything above the shell, and a shell shown inside a page
  // took its focus. Given back to the page round the shell, its record of
  // where the focus was cleared, the first Tab goes in reading order from
  // the top. A control that asked for the focus (autofocus) keeps it, and a
  // page pushed later takes the focus as before.
  void _leaveOpeningFocus() {
    if (!mounted) return;
    final focus = FocusManager.instance.primaryFocus;
    final context = focus?.context;
    if (focus == null || context == null) return;
    if (context.findAncestorStateOfType<_RawAdaptiveShellState>() != this) {
      return;
    }
    final navigator = context
        .findAncestorStateOfType<NavigatorState>()
        ?.focusNode;
    if (navigator == null) return;
    if (focus == navigator ||
        (focus is FocusScopeNode && focus.parent == navigator)) {
      focus.unfocus();
    }
  }

  AnimationController _inOf(int i) =>
      _in[i] ??= AnimationController(vsync: this);

  AnimationController _outOf(int i) =>
      _out[i] ??= AnimationController(vsync: this)
        ..addStatusListener((status) {
          if (status == AnimationStatus.completed) _hide(i);
        });

  // A branch gone out is hidden, ready to come in again from the start.
  void _hide(int i) {
    if (!mounted || i == widget.selectedIndex) return;
    _in[i]?.value = 0;
    _out[i]?.value = 0;
    setState(() => _leaving.remove(i));
  }

  // The selected branch changed from [from] to [to].
  void _switchBranch(int from, int to) {
    // Focus in the branch going out goes to the one coming in.
    final focusWasIn =
        _built.contains(from) &&
        (_navigatorKey(from).currentState?.focusNode.hasFocus ?? false);
    final primary = FocusManager.instance.primaryFocus;
    if (focusWasIn && primary != null) {
      _lastFocus[from] = WeakReference(primary);
    }
    // Focus outside the branches (on a destination) stays there, though a
    // branch shown for the first time pushes its first page, which asks for
    // the focus.
    final stay =
        primary != null &&
            primary is! FocusScopeNode &&
            !_built.any(
              (i) => _navigatorKey(i).currentState?.focusNode.hasFocus ?? false,
            )
        ? primary
        : null;
    final instant =
        widget.transitionBuilder == null ||
        switch (widget.transitionMotion) {
          RawNoMotion() => true,
          RawTimedMotion(:final duration) => duration == Duration.zero,
          RawSpringMotion() => false,
        } ||
        rawReduceMotionOf(context);
    if (instant) {
      _leaving
        ..remove(from)
        ..remove(to);
      _in[from]?.value = 0;
      _out[from]?.value = 0;
      _out[to]?.value = 0;
      _in[to]?.value = 1;
    } else {
      _leaving
        ..add(from)
        ..remove(to);
      final motion = widget.transitionMotion;
      motion.drive(_outOf(from), 1);
      motion.drive(_outOf(to), 0);
      motion.drive(_inOf(to), 1);
    }
    if (stay != null) {
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (mounted && stay.context != null && stay.canRequestFocus) {
          stay.requestFocus();
        }
      });
    }
    if (focusWasIn) {
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (!mounted || widget.selectedIndex != to) return;
        final branch = _navigatorKey(to).currentState?.focusNode;
        if (branch == null) return;
        final last = _lastFocus[to]?.target;
        if (last != null &&
            last.canRequestFocus &&
            last.ancestors.contains(branch)) {
          last.requestFocus();
        } else {
          branch.requestFocus();
        }
      });
    }
  }

  // The destinations chosen before ([RawBranchBackBehavior.history]).
  final List<int> _history = [];
  bool _goingBack = false;

  // Whether the selected branch has a page over its root: a page route
  // covering the one under it, not a popup (a dialog, a menu, a select's
  // list, a bottom sheet), which a branch's own navigator holds too.
  bool get _pushed =>
      widget.branches != null && (_paged[widget.selectedIndex] ?? false);

  // Springs the bar in or away as [RawAdaptiveShell.showNavigation] and a
  // page pushed on the selected branch say; at once with less motion, as the
  // branches change.
  void _syncBar() {
    final shown = widget.showNavigation && !(widget.hideBarOnPush && _pushed);
    if (shown == _barShown) return;
    _barShown = shown;
    if (!shown) _over.barHasRoom = false;
    if (rawReduceMotionOf(context)) {
      _over.barHasRoom = shown;
      _visibility.value = shown ? 1 : 0;
      return;
    }
    _visibility.animateWith(
      rawSpringSimulation(
        RawMotionPolicy.of(context).springOf(widget._token),
        from: _visibility.value,
        to: shown ? 1 : 0,
        velocity: _visibility.velocity,
      ),
    );
  }

  void _barSettled(AnimationStatus status) {
    if (status != AnimationStatus.completed) return;
    if (!_barShown || _over.barHasRoom) return;
    setState(() => _over.barHasRoom = true);
  }

  @override
  void didUpdateWidget(RawAdaptiveShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncBar();
    if (oldWidget.selectedIndex != widget.selectedIndex) {
      if (widget.branches != null) {
        _switchBranch(oldWidget.selectedIndex, widget.selectedIndex);
      }
      if (!_goingBack && widget.backBehavior == RawBranchBackBehavior.history) {
        _history
          ..remove(oldWidget.selectedIndex)
          ..add(oldWidget.selectedIndex);
      }
    }
    _goingBack = false;
  }

  @override
  void dispose() {
    for (final c in [..._in.values, ..._out.values]) {
      c.dispose();
    }
    _focus.dispose();
    _over.dispose();
    _visibility.dispose();
    super.dispose();
  }

  GlobalKey<NavigatorState> _navigatorKey(int i) {
    final given = widget.navigatorKeys;
    if (given != null) return given[i];
    while (_keys.length <= i) {
      _keys.add(
        GlobalKey<NavigatorState>(debugLabel: 'branch ${_keys.length}'),
      );
    }
    return _keys[i];
  }

  bool _enabled(int i) =>
      widget.onDestinationSelected != null && widget.destinations[i].enabled;

  void _choose(int i) {
    if (i == widget.selectedIndex && widget.branches != null) {
      _navigatorKey(i).currentState?.popUntil((route) => route.isFirst);
    }
    widget.onDestinationSelected?.call(i);
  }

  // The tab stop: the selected destination, else the first enabled.
  int? _stop() {
    final n = widget.destinations.length;
    final selected = widget.selectedIndex;
    if (selected >= 0 && selected < n && _enabled(selected)) return selected;
    for (var i = 0; i < n; i++) {
      if (_enabled(i)) return i;
    }
    return null;
  }

  KeyEventResult _key(int i, KeyEvent event, RawNavigationMode mode) {
    if (isShortcutHeld) return KeyEventResult.ignored;
    final to = RovingFocus.target(
      event,
      from: i,
      count: widget.destinations.length,
      axis: mode.isHorizontal ? Axis.horizontal : Axis.vertical,
      textDirection: Directionality.of(context),
      enabled: _enabled,
    );
    if (to == null) return KeyEventResult.ignored;
    _focus[to].requestFocus();
    if (_focus[to].context case final destination?) scrollLeast(destination);
    return KeyEventResult.handled;
  }

  // Back goes somewhere inside the shell: a page off the selected branch,
  // or another destination.
  bool get _takesBack {
    if (widget.branches == null || widget.onDestinationSelected == null) {
      return false;
    }
    if (_deep[widget.selectedIndex] ?? false) return true;
    return switch (widget.backBehavior) {
      RawBranchBackBehavior.firstDestination => widget.selectedIndex != 0,
      RawBranchBackBehavior.history => _history.isNotEmpty,
      RawBranchBackBehavior.none => false,
    };
  }

  void _back() {
    final selected = widget.selectedIndex;
    if (_deep[selected] ?? false) {
      _navigatorKey(selected).currentState?.maybePop();
      return;
    }
    switch (widget.backBehavior) {
      case RawBranchBackBehavior.firstDestination:
        if (selected != 0) widget.onDestinationSelected?.call(0);
      case RawBranchBackBehavior.history:
        if (_history.isEmpty) return;
        _goingBack = true;
        widget.onDestinationSelected?.call(_history.removeLast());
      case RawBranchBackBehavior.none:
        break;
    }
  }

  void _branchDepth(int i, bool deep) {
    if ((_deep[i] ?? false) == deep) return;
    _afterBuild(() => setState(() => _deep[i] = deep));
  }

  void _branchPaged(int i, bool paged) {
    if ((_paged[i] ?? false) == paged) return;
    _afterBuild(() {
      setState(() => _paged[i] = paged);
      _syncBar();
    });
  }

  // A navigator says so as it builds: the shell hears after the frame.
  void _afterBuild(VoidCallback change) {
    void run() {
      if (mounted) change();
    }

    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      SchedulerBinding.instance.addPostFrameCallback((_) => run());
    } else {
      run();
    }
  }

  // The order Tab takes round the shell: the one it stands in, else reading
  // order.
  FocusTraversalPolicy _around(BuildContext context) =>
      FocusTraversalGroup.maybeOf(context) ??
      (_fallbackTraversal ??= RawReadingOrderTraversalPolicy());

  Widget _branches(List<WidgetBuilder> branches) {
    final selected = widget.selectedIndex;
    _built.add(selected);
    final around = _around(context);
    if (!identical(_traversal?.around, around)) {
      _traversal = _BranchTraversalPolicy(around);
    }
    return PopScope<Object?>(
      canPop: !_takesBack,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: FocusTraversalGroup(
        policy: _traversal,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // The selected branch over those going out.
            for (final i in [
              for (var i = 0; i < branches.length; i++)
                if (_built.contains(i) && i != selected) i,
              selected,
            ])
              KeyedSubtree(key: ValueKey(i), child: _branch(i, selected)),
          ],
        ),
      ),
    );
  }

  // Branch [i]: painted while it is the [selected] one or going out, only
  // the selected one taking pointers, focus and a screen reader.
  Widget _branch(int i, int selected) {
    final shown = i == selected;
    final painted = shown || _leaving.contains(i);
    Widget branch = NotificationListener<NavigationNotification>(
      onNotification: (notification) {
        _branchDepth(i, notification.canHandlePop);
        return true;
      },
      child: Navigator(
        key: _navigatorKey(i),
        observers: [
          _pages[i] ??= _BranchPages((paged) => _branchPaged(i, paged)),
        ],
        onGenerateInitialRoutes: (navigator, name) => [
          PageRouteBuilder<void>(
            settings: RouteSettings(name: name),
            transitionDuration: Duration.zero,
            reverseTransitionDuration: Duration.zero,
            // A design system may have no screen of its own that answers a tap on
            // the status bar.
            pageBuilder: (context, _, _) =>
                RawStatusBarScrollToTop(child: widget.branches![i](context)),
          ),
        ],
      ),
    );
    final transition = widget.transitionBuilder;
    if (transition != null) {
      // A branch first drawn at rest is in; one a change brings in starts
      // from nothing (made then, in [_switchBranch]).
      final comingIn = _in[i] ??= AnimationController(
        vsync: this,
        value: shown ? 1 : 0,
      );
      branch = transition(context, comingIn, _outOf(i), branch);
    }
    return Offstage(
      offstage: !painted,
      child: TickerMode(
        enabled: painted,
        child: ExcludeFocus(
          excluding: !shown,
          child: ExcludeSemantics(
            excluding: !shown,
            child: IgnorePointer(ignoring: !shown, child: branch),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    assert(
      widget.branches == null ||
          widget.branches!.length == widget.destinations.length,
      'one branch per destination',
    );
    return RawPageKeys(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.hasBoundedWidth
              ? constraints.maxWidth
              : MediaQuery.sizeOf(context).width;
          final modeFor = widget.modeForWidth ?? RawNavigationMode.fromWidth;
          return _build(context, widget.mode ?? modeFor(width));
        },
      ),
    );
  }

  Widget _build(BuildContext context, RawNavigationMode mode) {
    final n = widget.destinations.length;
    _focus
      ..sync(n)
      ..stopAt(_stop());
    final words = RawWidgetsLocalizations.of(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final destinations = [
      for (var i = 0; i < n; i++)
        RawButton(
          focusNode: _focus[i],
          onPressed: _enabled(i) ? () => _choose(i) : null,
          mouseCursor: widget.mouseCursor,
          onKeyEvent: (node, event) => _key(i, event, mode),
          selected: i == widget.selectedIndex,
          role: RawButtonRole.tab,
          builder: (context, states, _) => Semantics(
            label:
                '${widget.destinations[i].label}\n'
                '${words.tabLabel(tabIndex: i + 1, tabCount: n)}',
            child: ExcludeSemantics(
              child: widget.destinationBuilder(
                context,
                widget.destinations[i],
                RawDestinationDetails(
                  states: states,
                  mode: mode,
                  index: i,
                  count: n,
                ),
              ),
            ),
          ),
        ),
    ];
    final bar = mode == RawNavigationMode.bar;
    final top = mode == RawNavigationMode.top;
    final side = !mode.isHorizontal;
    final hidden = bar && !_barShown;
    if (hidden != _wasHidden) {
      _wasHidden = hidden;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _focus.askAgain();
      });
    }
    Widget navigation = widget.navigationBuilder(
      context,
      RawNavigationDetails(
        mode: mode,
        destinations: destinations,
        selectedIndex: widget.selectedIndex,
        visibility: _visibility.view,
        pushed: _pushed,
      ),
    );
    // A bar or a header is a tab bar (or its destinations are, the look's
    // group round them); a sidebar is the navigation menu.
    navigation = _NavigationNode(
      bar: mode.isHorizontal,
      label: mode == RawNavigationMode.sidebar ? words.drawerLabel : null,
      child: navigation,
    );
    // The navigation and the body are each a group for Tab, taken whole in
    // reading order: the navigation before a body beside or below it, after
    // one above it. In one group, a sidebar's controls would share the
    // body's band, the whole height, and go by their start edges alone: a
    // key under the brand, set in from the places, after them.
    final around = _around(context);
    navigation = Pane(
      debugLabel: 'RawAdaptiveShell navigation',
      child: FocusTraversalGroup(
        policy: around,
        child: ExcludeFocus(
          excluding: hidden,
          child: ExcludeSemantics(
            excluding: hidden,
            child: IgnorePointer(
              ignoring: hidden,
              child: ShellNavigation(child: navigation),
            ),
          ),
        ),
      ),
    );
    // A bar keeps the toasts above it, as Material's Scaffold keeps a
    // snackbar above its bottomNavigationBar; a header keeps them below it;
    // a rail or a sidebar beside it, whatever stands above or below it, so
    // they centre on the body. The bar is the one part a sheet opened over
    // the shell stands on; a page's foot kept clear on it is covered.
    navigation = _NavigationLayer(
      visibility: bar ? _over.visibility : null,
      child: navigation,
    );
    navigation = KeptNavigationBar(
      child: RawToasterKeepClear(
        edge: switch (mode) {
          RawNavigationMode.bar => null,
          RawNavigationMode.top => RawKeepClearEdge.top,
          RawNavigationMode.rail ||
          RawNavigationMode.sidebar => RawKeepClearEdge.start,
        },
        child: navigation,
      ),
    );
    final branches = widget.branches;
    Widget body = branches == null ? widget.body! : _branches(branches);
    // A node of its own: a route pushed in the body blocks the nodes painted
    // before it in its container (the pages under it), and the navigation,
    // painted before it beside it or above it, is in another.
    body = Semantics(container: true, explicitChildNodes: true, child: body);
    // What stands at a page's foot rides on the bar as it moves.
    if (!bar) _over.barHeight = 0;
    body = BarOverPageScope(over: _over, child: body);
    // What changes on the bar over it, a chosen place's pill say, leaves the
    // page as it was painted.
    body = RepaintBoundary(child: body);
    final under = widget.extendBody;
    final content = body;
    body = Pane(
      key: _body,
      debugLabel: 'RawAdaptiveShell body',
      // Its own context: under the navigation, the padding round it is the
      // navigation's extent (_UnderNavigation).
      child: FocusTraversalGroup(
        policy: around,
        child: Builder(
          builder: (context) => MediaQuery.removePadding(
            context: context,
            // The navigation takes the safe inset on its side; a body under
            // it keeps the inset, or the navigation's extent when that is
            // more.
            removeBottom: !under && bar && _over.barHasRoom,
            removeTop: !under && top,
            removeLeft: !under && side && !rtl,
            removeRight: !under && side && rtl,
            child: content,
          ),
        ),
      ),
    );
    final keyboard = widget.resizeToAvoidBottomInset
        ? MediaQuery.viewInsetsOf(context).bottom
        : 0.0;
    // Under the navigation, the body takes the whole shell and the
    // navigation is painted over it. The keyed body moves between the two
    // frames and keeps its state.
    if (under) {
      return PaneCycle(
        child: CustomMultiChildLayout(
          delegate: _UnderLayout(
            mode,
            rtl ? TextDirection.rtl : TextDirection.ltr,
            _over,
            barHasRoom: _over.barHasRoom,
            keyboard: keyboard,
          ),
          children: [
            LayoutId(
              id: _BarSlot.body,
              child: _BodyMedia(child: body),
            ),
            LayoutId(id: _BarSlot.bar, child: navigation),
          ],
        ),
      );
    }
    final Widget beside = widget.resizeToAvoidBottomInset
        ? RawAboveKeyboard(child: body)
        : body;
    final Widget frame = switch (mode) {
      RawNavigationMode.bar => CustomMultiChildLayout(
        delegate: _BarLayout(
          _over,
          barHasRoom: _over.barHasRoom,
          keyboard: keyboard,
        ),
        children: [
          LayoutId(
            id: _BarSlot.body,
            child: _BodyMedia(child: body),
          ),
          LayoutId(id: _BarSlot.bar, child: navigation),
        ],
      ),
      RawNavigationMode.top => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          navigation,
          Expanded(child: beside),
        ],
      ),
      RawNavigationMode.rail || RawNavigationMode.sidebar => Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          navigation,
          Expanded(child: beside),
        ],
      ),
    };
    return PaneCycle(child: frame);
  }
}

// Paints the navigation in a layer of its own: a page that scrolls under it
// leaves it as it was painted. A bar that has gone paints nothing. Its shadow,
// which reaches further than the bar, was still drawn at the window's foot, and
// in a browser that costs as much in every frame as a bar that is there.
class _NavigationLayer extends SingleChildRenderObjectWidget {
  const _NavigationLayer({required this.visibility, super.child});

  // How much of a bar has come; null for what is always there.
  final ValueListenable<double>? visibility;

  @override
  _RenderNavigationLayer createRenderObject(BuildContext context) =>
      _RenderNavigationLayer(visibility);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderNavigationLayer renderObject,
  ) => renderObject.visibility = visibility;
}

class _RenderNavigationLayer extends RenderProxyBox {
  _RenderNavigationLayer(this._visibility);

  ValueListenable<double>? _visibility;
  set visibility(ValueListenable<double>? value) {
    if (value == _visibility) return;
    if (attached) {
      _visibility?.removeListener(_moved);
      value?.addListener(_moved);
    }
    _visibility = value;
    _moved();
  }

  // A spring comes to rest near its end, not on it.
  bool get _gone => (_visibility?.value ?? 1) < 0.001;

  bool _wasGone = false;

  void _moved() {
    if (_gone != _wasGone) markNeedsPaint();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _visibility?.addListener(_moved);
    _moved();
  }

  @override
  void detach() {
    _visibility?.removeListener(_moved);
    super.detach();
  }

  @override
  bool get isRepaintBoundary => true;

  @override
  bool paintsChild(RenderObject child) => !_gone;

  @override
  void paint(PaintingContext context, Offset offset) {
    _wasGone = _gone;
    if (!_wasGone) super.paint(context, offset);
  }
}

enum _BarSlot { body, bar }

// The body above the bar, the bar along the bottom at its own height. The
// body takes the bar's room as soon as the bar starts to leave, and gives it
// back once the bar has come in, so no empty strip shows under either. It
// ends at the top of a [keyboard] taller than the bar.
class _BarLayout extends MultiChildLayoutDelegate {
  _BarLayout(this.over, {required this.barHasRoom, required this.keyboard})
    : super(relayout: over.visibility);

  final BarOverPage over;
  final bool barHasRoom;
  final double keyboard;

  @override
  void performLayout(Size size) {
    final bar = layoutChild(
      _BarSlot.bar,
      BoxConstraints(
        minWidth: size.width,
        maxWidth: size.width,
        maxHeight: size.height,
      ),
    );
    over.barHeight = bar.height;
    final room = math.min(
      math.max(barHasRoom ? bar.height : 0.0, keyboard),
      size.height,
    );
    layoutChild(
      _BarSlot.body,
      _BodyConstraints(Size(size.width, size.height - room), below: room),
    );
    positionChild(_BarSlot.body, Offset.zero);
    positionChild(
      _BarSlot.bar,
      Offset(0, size.height - bar.height * over.visibility.value),
    );
  }

  @override
  bool shouldRelayout(_BarLayout oldDelegate) =>
      over != oldDelegate.over ||
      barHasRoom != oldDelegate.barHasRoom ||
      keyboard != oldDelegate.keyboard;
}

// The navigation over the body, laid out as beside it (a bar along the
// bottom at its own height, a header across the top, a rail or a sidebar
// along the reading start at its own width); the body takes the whole shell,
// down to a [keyboard], told the navigation's extent on its side.
class _UnderLayout extends MultiChildLayoutDelegate {
  _UnderLayout(
    this.mode,
    this.textDirection,
    this.over, {
    required this.barHasRoom,
    required this.keyboard,
  }) : super(relayout: over.visibility);

  final RawNavigationMode mode;
  final TextDirection textDirection;
  final BarOverPage over;
  final bool barHasRoom;
  final double keyboard;

  @override
  void performLayout(Size size) {
    final EdgeInsets inset;
    switch (mode) {
      case RawNavigationMode.bar:
        final bar = layoutChild(
          _BarSlot.bar,
          BoxConstraints(
            minWidth: size.width,
            maxWidth: size.width,
            maxHeight: size.height,
          ),
        );
        over.barHeight = bar.height;
        positionChild(
          _BarSlot.bar,
          Offset(0, size.height - bar.height * over.visibility.value),
        );
        inset = EdgeInsets.only(bottom: barHasRoom ? bar.height : 0);
      case RawNavigationMode.top:
        final header = layoutChild(
          _BarSlot.bar,
          BoxConstraints.tightFor(width: size.width),
        );
        positionChild(_BarSlot.bar, Offset.zero);
        inset = EdgeInsets.only(top: header.height);
      case RawNavigationMode.rail || RawNavigationMode.sidebar:
        final rail = layoutChild(
          _BarSlot.bar,
          BoxConstraints.tightFor(height: size.height),
        );
        final ltr = textDirection == TextDirection.ltr;
        positionChild(
          _BarSlot.bar,
          Offset(ltr ? 0 : size.width - rail.width, 0),
        );
        inset = ltr
            ? EdgeInsets.only(left: rail.width)
            : EdgeInsets.only(right: rail.width);
    }
    final below = math.min(keyboard, size.height);
    layoutChild(
      _BarSlot.body,
      _BodyConstraints(
        Size(size.width, size.height - below),
        inset: inset,
        below: below,
      ),
    );
    positionChild(_BarSlot.body, Offset.zero);
  }

  @override
  bool shouldRelayout(_UnderLayout oldDelegate) =>
      mode != oldDelegate.mode ||
      textDirection != oldDelegate.textDirection ||
      over != oldDelegate.over ||
      barHasRoom != oldDelegate.barHasRoom ||
      keyboard != oldDelegate.keyboard;
}

// The body's tight size, the navigation's extent over it, and the room the
// shell has left below it (the bar's, or the keyboard's). Equal only with the
// same of both, so the body lays out again (and its padding follows) as the
// bar leaves and once it is back.
class _BodyConstraints extends BoxConstraints {
  _BodyConstraints(super.size, {this.inset = EdgeInsets.zero, this.below = 0})
    : super.tight();

  final EdgeInsets inset;
  final double below;

  @override
  bool operator ==(Object other) =>
      super == other &&
      other is _BodyConstraints &&
      other.inset == inset &&
      other.below == below;

  @override
  int get hashCode => Object.hash(super.hashCode, inset, below);
}

// What the body hears of the window. Its padding is the safe inset, or the
// extent of the navigation over it where that is more, less what a keyboard
// covers; its view inset is as much of the keyboard as reaches into it.
class _BodyMedia extends StatelessWidget {
  const _BodyMedia({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final (inset, below) = constraints is _BodyConstraints
          ? (constraints.inset, constraints.below)
          : (EdgeInsets.zero, 0.0);
      final metrics = MediaQuery.of(context);
      final safe = metrics.padding;
      final keyboard = metrics.viewInsets.bottom;
      return MediaQuery(
        data: metrics.copyWith(
          padding: EdgeInsets.fromLTRB(
            math.max(safe.left, inset.left),
            math.max(safe.top, inset.top),
            math.max(safe.right, inset.right),
            math.max(safe.bottom, inset.bottom - keyboard),
          ),
          viewInsets: metrics.viewInsets.copyWith(
            bottom: math.max(0, keyboard - below),
          ),
        ),
        child: child,
      );
    },
  );
}

// The branches' traversal, the policy round the shell's otherwise: a page
// with nothing to focus on it is no stop, and keys move on from it.
//
// Each branch's navigator focuses its page's scope, as a route does when it
// is pushed. A scope holding nothing to focus is its own first focus, so Tab
// there found nothing to move to; from it, traversal goes on from where the
// page stands in the scope round it, to the navigation, as from a page that
// holds a field.
class _BranchTraversalPolicy extends FocusTraversalPolicy {
  _BranchTraversalPolicy(this.around)
    : super(requestFocusCallback: around.requestFocusCallback);

  final FocusTraversalPolicy around;

  // A page's scope with nothing to focus in it.
  static bool _empty(FocusNode node) =>
      node is FocusScopeNode && node.traversalDescendants.isEmpty;

  // The scope round an empty page focused, else [node].
  static FocusNode _from(FocusNode node) {
    final outer = node.enclosingScope;
    return _empty(node) && outer != null && outer.focusedChild == node
        ? outer
        : node;
  }

  @override
  bool next(FocusNode currentNode) => around.next(_from(currentNode));

  @override
  bool previous(FocusNode currentNode) => around.previous(_from(currentNode));

  @override
  bool inDirection(FocusNode currentNode, TraversalDirection direction) =>
      around.inDirection(currentNode, direction);

  @override
  FocusNode? findFirstFocus(
    FocusNode currentNode, {
    bool ignoreCurrentFocus = false,
  }) => around.findFirstFocus(
    currentNode,
    ignoreCurrentFocus: ignoreCurrentFocus,
  );

  @override
  FocusNode findLastFocus(
    FocusNode currentNode, {
    bool ignoreCurrentFocus = false,
  }) =>
      around.findLastFocus(currentNode, ignoreCurrentFocus: ignoreCurrentFocus);

  @override
  FocusNode? findFirstFocusInDirection(
    FocusNode currentNode,
    TraversalDirection direction,
  ) => around.findFirstFocusInDirection(currentNode, direction);

  @override
  Iterable<FocusNode> sortDescendants(
    Iterable<FocusNode> descendants,
    FocusNode currentNode,
  ) => around.sortDescendants([
    for (final d in descendants)
      if (identical(d, currentNode) || !_empty(d)) d,
  ], currentNode);

  @override
  void invalidateScopeData(FocusScopeNode node) {
    super.invalidateScopeData(node);
    around.invalidateScopeData(node);
  }

  @override
  void changedScope({FocusNode? node, FocusScopeNode? oldScope}) {
    super.changedScope(node: node, oldScope: oldScope);
    around.changedScope(node: node, oldScope: oldScope);
  }
}

// The routes a branch's navigator holds, for whether a page stands over its
// root: a page route covering the one under it ([PageRoute.opaque]). A popup
// (a dialog, a menu, a select's list, a date picker, a bottom sheet) or a
// page that shows the one under it is no page: the bar stays under it.
class _BranchPages extends NavigatorObserver {
  _BranchPages(this.onChanged);

  final void Function(bool paged) onChanged;
  final List<Route<dynamic>> _routes = [];

  static bool _isPage(Route<dynamic> route) =>
      route is PageRoute && route.opaque;

  void _changed() => onChanged(_routes.where(_isPage).length > 1);

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _routes.add(route);
    _changed();
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _routes.remove(route);
    _changed();
  }

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _routes.remove(route);
    _changed();
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    final at = oldRoute == null ? -1 : _routes.indexOf(oldRoute);
    if (newRoute == null) {
      if (at >= 0) _routes.removeAt(at);
    } else if (at >= 0) {
      _routes[at] = newRoute;
    } else {
      _routes.add(newRoute);
    }
    _changed();
  }
}
