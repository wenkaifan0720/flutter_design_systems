/// Tabs, headless: a controller, a bar of tabs and the pages they show, as
/// Material's TabController, TabBar and TabBarView on the widgets layer. The
/// bar is one tab stop, the arrows moving along it (a tab chosen as focus
/// reaches it, or with Enter and Space); swiping the pages moves the bar's
/// indicator with the finger, and pages, indicator and a scrolling strip
/// settle on a spring. A screen reader hears a tab bar of tabs, each
/// selected or not and its place ("Tab 1 of 3"), each tab controlling its
/// page.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show DragStartBehavior;
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'localizations.dart';
import 'motion.dart';
import 'pressable.dart';
import 'roving_focus.dart';
import 'internal/semantics_proxy.dart';
import 'roving_focus_intent.dart' show RawRovingFocusIntent;
import 'tap_target.dart';

/// Which tab is selected, and where a swipe or a change has got to: Material's
/// `TabController` without Material. A [RawTabBar] and a [RawTabBarView]
/// given the same one follow each other. The caller makes it, with a
/// [TickerProvider] ([TickerProviderStateMixin]), and disposes it.
///
/// ```dart
/// RawTabController(length: 2, vsync: vsync)
/// ```
///
/// {@category Navigation & shell}
class RawTabController extends ChangeNotifier {
  /// [length] tabs, [initialIndex] selected; a change runs on [motion], a
  /// spring by default.
  RawTabController({
    required this.length,
    int initialIndex = 0,
    required TickerProvider vsync,
    this.motion,
    @Deprecated(
      'Use motion: RawMotion.spring(dampingRatio: ..., stiffness: ...). This was deprecated in ui_core 3.1.0.',
    )
    this.dampingRatio = 1,
    @Deprecated(
      'Use motion: RawMotion.spring(dampingRatio: ..., stiffness: ...). This was deprecated in ui_core 3.1.0.',
    )
    this.stiffness = 700,
  }) : assert(length >= 0),
       assert(initialIndex >= 0 && (length == 0 || initialIndex < length)),
       assert(dampingRatio > 0 && stiffness > 0),
       _index = initialIndex,
       _previousIndex = initialIndex,
       _animation = AnimationController.unbounded(
         value: initialIndex.toDouble(),
         vsync: vsync,
       );

  /// How many tabs there are.
  final int length;

  /// How a change of tab moves: a spring ([RawMotion.spring]); a timed token or
  /// [RawMotion.none] runs as [RawMotionPolicy.springOf] gives it. Null:
  /// `RawMotion.spring(dampingRatio: 1, stiffness: 700)`, or the deprecated
  /// [dampingRatio] and [stiffness] when given.
  final RawMotion? motion;

  /// The change's spring damping ratio (ζ). Defaults to 1.
  /// Deprecated: [motion] holds it.
  @Deprecated(
    'Use motion: RawMotion.spring(dampingRatio: ..., stiffness: ...). This was deprecated in ui_core 3.1.0.',
  )
  final double dampingRatio;

  /// The change's spring stiffness (k). Defaults to 700.
  /// Deprecated: [motion] holds it.
  @Deprecated(
    'Use motion: RawMotion.spring(dampingRatio: ..., stiffness: ...). This was deprecated in ui_core 3.1.0.',
  )
  final double stiffness;

  RawMotion get _token =>
      motion ??
      RawMotion.spring(dampingRatio: dampingRatio, stiffness: stiffness);

  final AnimationController _animation;
  int _index;
  int _previousIndex;
  int _changing = 0;

  // Told by a bar or a view: under Reduce Motion a change runs critically
  // damped.
  RawMotionMode _motion = RawMotionMode.full;

  /// The selected tab. Set, it jumps there; [animateTo] springs.
  int get index => _index;
  set index(int value) => _change(value, animate: false);

  /// The tab selected before [index].
  int get previousIndex => _previousIndex;

  /// Whether [animateTo]'s spring is running.
  bool get indexIsChanging => _changing != 0;

  /// Where the selection stands: [index] at rest, between two tabs while
  /// the pages are swiped or a change runs (1.4: 40% of the way from the
  /// second tab to the third). An underdamped spring runs past its tab.
  Animation<double> get animation => _animation.view;

  /// How far a swipe has moved the pages from [index]: -1 to 1.
  double get offset => _animation.value - _index;

  // A swipe of the pages: the animation moves, the index stays.
  set _offset(double value) {
    if (value == offset) return;
    _animation.value = _index + value;
  }

  /// Selects [value] on the spring, from wherever the selection stands and
  /// at its speed.
  void animateTo(int value) => _change(value, animate: true);

  // A finger takes the pages: the spring stops where it is.
  void _stop() => _animation.stop();

  void _change(int value, {required bool animate}) {
    assert(value >= 0 && (value < length || length == 0));
    if (value == _index || length < 2) return;
    _previousIndex = _index;
    _index = value;
    if (!animate) {
      _changing++;
      _animation.value = value.toDouble();
      _changing--;
      notifyListeners();
      return;
    }
    _changing++;
    notifyListeners();
    _animation
        .animateWith(
          rawSpringSimulation(
            RawMotionPolicy(mode: _motion).springOf(_token),
            from: _animation.value,
            to: value.toDouble(),
            velocity: _animation.velocity,
          ),
        )
        .whenCompleteOrCancel(() {
          if (_disposed) return;
          _changing--;
          notifyListeners();
        });
  }

  bool _disposed = false;

  @override
  void dispose() {
    _disposed = true;
    _animation.dispose();
    super.dispose();
  }
}

/// A tab: its name, and what [RawTabBar.tabBuilder] paints it with.
///
/// {@category Navigation & shell}
@immutable
class RawTab {
  /// A tab named [label].
  const RawTab({
    required this.label,
    this.labelWidget,
    this.icon,
    this.enabled = true,
    this.data,
  });

  /// Its name, and what a screen reader calls it.
  final String label;

  /// What the tab builder paints in place of [label] (a label with a badge,
  /// text in two styles); null: [label]. [label] stays its name.
  final Widget? labelWidget;

  /// A glyph the tab builder may paint beside or instead of the label: any
  /// widget (an `Icon`, a picture, a glyph from the design system's
  /// `RawGlyphs`).
  final Widget? icon;

  /// Whether it can be chosen; a disabled tab is skipped by the arrows.
  final bool enabled;

  /// Anything else the tab builder needs to paint it (a badge count).
  final Object? data;
}

/// What [RawTabBar.tabBuilder] paints a tab from.
///
/// {@category Navigation & shell}
@immutable
class RawTabDetails {
  /// The state; the bar makes it.
  const RawTabDetails({
    required this.states,
    required this.index,
    required this.count,
    required this.selection,
  });

  /// Its pressable states; [WidgetState.selected] while it is the
  /// controller's [RawTabController.index].
  final Set<WidgetState> states;

  /// Its place: 0 first.
  final int index;

  /// How many tabs the bar has.
  final int count;

  /// How selected it is: 1 at rest on it, 0 a tab or more away, between as
  /// the pages are swiped or a change runs. A design system cross-fades its
  /// colour on it.
  final double selection;
}

/// Where [RawTabBar.indicatorBuilder] paints the indicator, and the selected
/// tab's states.
///
/// {@category Navigation & shell}
@immutable
class RawTabIndicatorDetails {
  /// The indicator's place; the bar makes it. [tabRect] is [rect] unless
  /// given.
  const RawTabIndicatorDetails({
    required this.rect,
    required this.direction,
    Rect? tabRect,
    this.states = const <WidgetState>{},
  }) : tabRect = tabRect ?? rect;

  /// The selected tab's visible box in the bar, moved and resized between
  /// tabs as the selection moves; the indicator is laid out in it. A tab's
  /// visible box is what a [RawTapTargetPadding] in it holds, when its target
  /// stands larger than its visible box (the target the hit area, the visible
  /// box its own size in it); otherwise the whole tab.
  final Rect rect;

  /// The selected tab's whole box, its hit area, moved and resized as
  /// [rect] is: [rect] itself unless the tab's touch target stands larger
  /// than its visible box.
  final Rect tabRect;

  /// Which way the tabs run.
  final Axis direction;

  /// The selected tab's states: [WidgetState.hovered],
  /// [WidgetState.pressed] and [WidgetState.focused] as the tab has them
  /// (an indicator painted in the tab's hover and press colours), with
  /// [WidgetState.selected] and, a disabled tab, [WidgetState.disabled].
  final Set<WidgetState> states;

  @override
  bool operator ==(Object other) =>
      other is RawTabIndicatorDetails &&
      other.rect == rect &&
      other.tabRect == tabRect &&
      other.direction == direction &&
      setEquals(other.states, states);

  @override
  int get hashCode =>
      Object.hash(rect, tabRect, direction, Object.hashAllUnordered(states));
}

/// Paints a tab.
///
/// {@category Navigation & shell}
typedef RawTabBuilder = Widget Function(
  BuildContext context,
  RawTab tab,
  RawTabDetails details,
);

/// Paints the indicator, laid out in [RawTabIndicatorDetails.rect].
///
/// {@category Navigation & shell}
typedef RawTabIndicatorBuilder = Widget Function(
  BuildContext context,
  RawTabIndicatorDetails details,
);

// The semantics identifier of [controller]'s page [index], which its tab
// controls.
String _panelId(RawTabController controller, int index) =>
    'RawTabBarView ${shortHash(controller)} $index';

/// A tab bar's behaviour round tabs the caller lays out, as Flutter's
/// `RadioGroup` is a radio group's: the bar's semantics, one tab stop with
/// the arrows along it, and the selection. [RawTabBar] is this group with
/// its own strip, indicator and labels.
///
/// Each tab is a [RawTabGroupTab] of the same type, with its own
/// [RawTabGroupTab.value], anywhere below the group: in the caller's
/// frames, between its text, in a row, a wrap or a scroll view of its own.
/// The group adds no layout, paints nothing, and moves none of it.
///
/// - **Selection.** [groupValue] is the caller's: the tab with that value
///   is selected. A press on a tab, or Enter or Space while it has the
///   focus, calls [onChanged] with its value, and so does the focus
///   reaching it by an arrow, Home or End when [selectionFollowsFocus].
/// - **Keyboard.** One tab stop, on the selected tab; the arrows along
///   [orientation] move the focus (mirrored right to left), wrapping, Home
///   and End to the ends, tabs turned off passed over, in reading order: a
///   [RawRovingFocusGroup], so an app changes a key the Flutter way (see
///   [RawRovingFocusIntent]).
/// - **Scrolling.** A tab the arrows, Home or End reach is brought wholly
///   into view in the scroll views round it, the least way, as Flutter's
///   own traversal brings a focused widget into view.
/// - **Semantics.** A screen reader hears each tab as a tab, with the
///   text its visible box shows, as given, and whether it is selected. The
///   group's node is a tab bar ([SemanticsRole.tabBar], named
///   [semanticLabel]) while every node under it is a tab, as Flutter
///   requires of a tab bar. Text between the tabs (a "·" or a "|", a "Sort
///   by" before them) makes no node of its own: it joins the bar's name and
///   is read with it. A part that makes a node of its own between the
///   group and its tabs (a scroll view round them, an image with a label,
///   a link) leaves the group's node a plain group: the part keeps its
///   place, the tabs stay tabs, each selected or not, but the bar's role
///   is gone. Put a scroll view round the group, not inside it, to keep it.
///
/// Give the type when [groupValue] may be null (`RawTabGroup<String>`), so
/// the tabs find the group.
///
/// ```dart
/// RawTabGroup<String>(
///   groupValue: 'overview',
///   onChanged: (value) {},
///   child: Row(
///     children: [
///       RawTabGroupTab(
///         value: 'overview',
///         builder: (context, states, _) => const Text('Overview'),
///       ),
///       const Text('·'),
///       RawTabGroupTab(
///         value: 'reviews',
///         builder: (context, states, _) => const Text('Reviews'),
///       ),
///     ],
///   ),
/// )
/// ```
///
/// {@category Navigation & shell}
class RawTabGroup<T> extends StatelessWidget {
  /// The tab bar's behaviour round the [RawTabGroupTab]s below [child].
  const RawTabGroup({
    super.key,
    required this.groupValue,
    required this.child,
    this.onChanged,
    this.orientation = Axis.horizontal,
    this.selectionFollowsFocus = true,
    this.semanticLabel,
  });

  /// The value of the selected tab; the caller's. Null: none is selected,
  /// and Tab enters the group on its first tab.
  final T? groupValue;

  /// Called with a tab's value as it is chosen; null: the tabs are turned
  /// off.
  final ValueChanged<T>? onChanged;

  /// Which way the tabs run, and so which arrows move along them.
  final Axis orientation;

  /// Whether a tab is chosen as the arrows, Home or End move the focus to it
  /// (automatic activation); otherwise Enter, Space or a press chooses it.
  final bool selectionFollowsFocus;

  /// What a screen reader calls the bar.
  final String? semanticLabel;

  /// The tabs, laid out as given, and what stands between them.
  final Widget child;

  /// The nearest [RawTabGroup] of type [T] round [context], or null when
  /// [context] stands in none: whether a part is inside a tab group, and
  /// the group's [groupValue], [onChanged] and [orientation], as Flutter's
  /// `RadioGroup.maybeOf` answers for a radio group. [context] builds again
  /// when the group's value, its [onChanged], its [orientation] or its
  /// [selectionFollowsFocus] change.
  ///
  /// The type is matched exactly: a `RawTabGroup<String>` is found by
  /// `maybeOf<String>` alone.
  ///
  /// ```dart
  /// RawTabGroup.maybeOf<String>(context)?.groupValue
  /// ```
  static RawTabGroup<T>? maybeOf<T>(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_TabGroupScope<T>>()?.group;

  @override
  Widget build(BuildContext context) => _TabBarSemantics(
    label: semanticLabel,
    textDirection: Directionality.maybeOf(context),
    child: RawRovingFocusGroup(
      orientation: orientation,
      child: _TabGroupScope<T>(group: this, child: child),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<T>('groupValue', groupValue))
      ..add(ObjectFlagProperty<ValueChanged<T>>.has('onChanged', onChanged))
      ..add(
        EnumProperty<Axis>(
          'orientation',
          orientation,
          defaultValue: Axis.horizontal,
        ),
      )
      ..add(
        FlagProperty(
          'selectionFollowsFocus',
          value: selectionFollowsFocus,
          ifFalse: 'selectionFollowsFocus: false',
          defaultValue: true,
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

// The group's node: a tab bar while every node under it is a tab (Flutter
// fails a tab bar holding anything else), else a plain group.
class _TabBarSemantics extends SingleChildRenderObjectWidget {
  const _TabBarSemantics({
    required this.label,
    required this.textDirection,
    required super.child,
  });

  final String? label;
  final TextDirection? textDirection;

  @override
  _RenderTabBarSemantics createRenderObject(BuildContext context) =>
      _RenderTabBarSemantics(label, textDirection);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderTabBarSemantics renderObject,
  ) {
    renderObject
      ..label = label
      ..wordsDirection = textDirection;
  }
}

class _RenderTabBarSemantics extends RenderSemanticsProxy {
  _RenderTabBarSemantics(this._label, this._wordsDirection);

  String? _label;
  set label(String? value) {
    if (value == _label) return;
    _label = value;
    markNeedsSemanticsUpdate();
  }

  // The direction of the words it adds (its label).
  TextDirection? _wordsDirection;
  set wordsDirection(TextDirection? value) {
    if (value == _wordsDirection) return;
    _wordsDirection = value;
    markNeedsSemanticsUpdate();
  }

  @override
  void describeSemanticsConfiguration(SemanticsConfiguration config) {
    super.describeSemanticsConfiguration(config);
    config
      ..isSemanticBoundary = true
      ..role = SemanticsRole.tabBar;
    final label = _label;
    if (label != null) {
      config
        ..label = label
        ..textDirection = _wordsDirection;
    }
  }

  @override
  void assembleSemanticsNode(
    SemanticsNode node,
    SemanticsConfiguration config,
    Iterable<SemanticsNode> children,
  ) {
    // The nodes under it are built by now; a tab's role may come from a
    // node merged into it, so read each as Flutter's check does.
    final tabs =
        children.isNotEmpty &&
        children.every(
          (child) => child.getSemanticsData().role == SemanticsRole.tab,
        );
    super.assembleSemanticsNode(
      node,
      tabs ? config : (config.copy()..role = SemanticsRole.none),
      children,
    );
  }
}

// Under a RawTabBar, which brings a tab into view on its own spring and
// keeps its tabs in their index order.
class _TabBarHooks extends InheritedWidget {
  const _TabBarHooks({required this.reveal, required super.child});

  final ValueChanged<int> reveal;

  @override
  bool updateShouldNotify(_TabBarHooks oldWidget) => false;
}

class _TabGroupScope<T> extends InheritedWidget {
  const _TabGroupScope({required this.group, required super.child});

  final RawTabGroup<T> group;

  @override
  bool updateShouldNotify(_TabGroupScope<T> oldWidget) =>
      group.groupValue != oldWidget.group.groupValue ||
      group.onChanged != oldWidget.group.onChanged ||
      group.orientation != oldWidget.group.orientation ||
      group.selectionFollowsFocus != oldWidget.group.selectionFollowsFocus;
}

/// One tab of the nearest [RawTabGroup] of the same type, standing for
/// [value]: a [RawButton] read as a tab ([RawButtonRole.tab]), selected while
/// [value] is the group's [RawTabGroup.groupValue] (and so drawn with
/// [WidgetState.selected]), its visible box what [builder] paints, laid out
/// as given. A press, Enter or Space chooses it.
///
/// ```dart
/// RawTabGroupTab(
///   value: 'overview',
///   builder: (context, states, _) => const Text('Overview'),
/// )
/// ```
///
/// {@category Navigation & shell}
class RawTabGroupTab<T> extends StatefulWidget {
  /// The group's tab for [value], its visible box from [builder].
  const RawTabGroupTab({
    super.key,
    required this.value,
    required this.builder,
    this.child,
    this.enabled = true,
    this.focusNode,
    this.statesController,
    this.order,
    this.mouseCursor,
  });

  /// What it stands for: the group's [RawTabGroup.groupValue] while it is
  /// selected, and what [RawTabGroup.onChanged] gives as it is chosen.
  final T value;

  /// The cursor over the tab; a [WidgetStateMouseCursor] resolves per state.
  /// Null: a click cursor over what presses, the one under it over what does not.
  final MouseCursor? mouseCursor;

  /// Paints the tab's visible box from its states.
  final RawButtonBuilder builder;

  /// Passed to [builder], for a part that doesn't change with the states.
  final Widget? child;

  /// Whether it can be chosen; the arrows pass over a tab turned off.
  final bool enabled;

  /// Its focus node; null: its own. The caller disposes one it gives.
  final FocusNode? focusNode;

  /// Watches and drives its states ([RawButton.statesController]).
  final WidgetStatesController? statesController;

  /// Its place among the group's tabs for the arrows, Home and End, when
  /// they are not in reading order ([RawRovingFocusItem.order]): the group
  /// takes the tabs' order when every tab gives one, else reading order.
  final int? order;

  @override
  State<RawTabGroupTab<T>> createState() => _RawTabGroupTabState<T>();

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
      ..add(DiagnosticsProperty<T>('value', value))
      ..add(ObjectFlagProperty<RawButtonBuilder>.has('builder', builder))
      ..add(
        FlagProperty(
          'enabled',
          value: enabled,
          ifFalse: 'disabled',
          defaultValue: true,
        ),
      )
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<WidgetStatesController>(
          'statesController',
          statesController,
          defaultValue: null,
        ),
      )
      ..add(IntProperty('order', order, defaultValue: null));
  }
}

class _RawTabGroupTabState<T> extends State<RawTabGroupTab<T>> {
  FocusNode? _own;

  FocusNode get _node =>
      widget.focusNode ??
      (_own ??= FocusNode(debugLabel: 'RawTabGroupTab ${widget.value}'));

  @override
  void didUpdateWidget(RawTabGroupTab<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.focusNode != null && _own != null) {
      _own!.dispose();
      _own = null;
    }
  }

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  // An arrow, Home or End moved the focus here.
  void _movedTo() {
    final group = context
        .getInheritedWidgetOfExactType<_TabGroupScope<T>>()!
        .group;
    final value = widget.value;
    if (group.selectionFollowsFocus) group.onChanged?.call(value);
    final bar = context.getInheritedWidgetOfExactType<_TabBarHooks>();
    if (bar != null) {
      bar.reveal(value as int);
      return;
    }
    // The least way: each policy moves only when its own edge is out.
    Scrollable.ensureVisible(
      context,
      alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
    );
    Scrollable.ensureVisible(
      context,
      alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtStart,
    );
  }

  @override
  Widget build(BuildContext context) {
    final group = context
        .dependOnInheritedWidgetOfExactType<_TabGroupScope<T>>()
        ?.group;
    assert(
      group != null,
      'a RawTabGroupTab<$T> stands below a RawTabGroup<$T>',
    );
    final value = widget.value;
    final selected = group?.groupValue == value;
    final choose = group?.onChanged;
    final enabled = widget.enabled && choose != null;
    final bar = context.getInheritedWidgetOfExactType<_TabBarHooks>();
    return RawRovingFocusItem(
      focusNode: _node,
      enabled: enabled,
      selected: selected,
      order: bar == null ? widget.order : value as int,
      onMovedTo: _movedTo,
      child: RawButton(
        focusNode: _node,
        statesController: widget.statesController,
        mouseCursor: widget.mouseCursor,
        onPressed: enabled ? () => choose(value) : null,
        selected: selected,
        role: RawButtonRole.tab,
        builder: widget.builder,
        child: widget.child,
      ),
    );
  }
}

/// A bar of [tabs], [controller] choosing among them; [tabBuilder] paints
/// each tab and [indicatorBuilder] the indicator under them, or over them
/// ([indicatorPosition]).
///
/// Tabs share the bar's width (or, [isScrollable], keep their own and the
/// bar scrolls, the selected and the focused tab kept wholly in view);
/// [direction] vertical stacks them (a settings sidebar), each its own
/// height. Across the bar every tab's visible box stands as tall as the
/// tallest (as wide as the widest, in a column). A tab's visible box is the
/// whole tab, or what a touch target ([RawTapTargetPadding]) in it holds when
/// the target stands larger: the target is the tab's hit area, the visible
/// box keeps its own size in it, and the indicator keeps to the visible box
/// ([RawTabIndicatorDetails.rect]). A tab whose label grows where it stands
/// (a larger text size, a tab renamed) lays the bar out again.
///
/// The bar is one tab stop, on the selected tab; the arrows along it move
/// focus (mirrored right to left), wrapping, Home and End to the ends,
/// disabled tabs skipped. With [selectionFollowsFocus] the focused tab is
/// chosen as focus reaches it; otherwise Enter or Space chooses it. Each
/// arrow, Home and End is a [RawRovingFocusIntent], which an [Actions]
/// round the bar overrides. It is a [RawTabGroup] with its own strip: a
/// tab row laid out otherwise (frames, text between its tabs) takes the
/// group itself.
///
/// ```dart
/// RawTabBar(
///   controller: controller,
///   tabs: const [
///     RawTab(label: 'Inbox'),
///     RawTab(label: 'Sent'),
///   ],
///   tabBuilder: (context, tab, details) => Text(tab.label),
/// )
/// ```
///
/// {@category Navigation & shell}
class RawTabBar extends StatefulWidget {
  /// A bar of [tabs], one per [controller] tab.
  const RawTabBar({
    super.key,
    required this.controller,
    required this.tabs,
    required this.tabBuilder,
    this.indicatorBuilder,
    this.isScrollable = false,
    this.scrollInsets,
    this.direction = Axis.horizontal,
    this.selectionFollowsFocus = true,
    this.semanticLabel,
    this.indicatorPosition = DecorationPosition.background,
    this.mouseCursor,
  });

  static final _firstLetter = RegExp(
    r'[\u200e\u200f\u061c\p{L}]',
    unicode: true,
  );

  /// The reading direction of a tab caption, for a one-line [Text] whose
  /// ellipsis should follow its text. The order of tabs, icons and numbers
  /// still follows the surrounding [Directionality]. A caption with no
  /// strong letter or direction mark takes the surrounding direction.
  static TextDirection labelDirectionOf(BuildContext context, String? caption) {
    final ambient = Directionality.of(context);
    if (caption == null) return ambient;
    final initial = _firstLetter.firstMatch(caption)?.group(0);
    if (initial == null) return ambient;
    final code = initial.codeUnitAt(0);
    if (code < 128 || code == 0x200e) return TextDirection.ltr;
    if (code == 0x200f || code == 0x061c) return TextDirection.rtl;
    // Ask the text engine for the letter's resolved bidi run, once per
    // letter. This keeps the same script coverage as the paragraph that will
    // draw the label.
    return _letterDirections[initial] ??= () {
      final painter = TextPainter(
        text: TextSpan(text: initial),
        textDirection: TextDirection.ltr,
      )..layout();
      try {
        final boxes = painter.getBoxesForSelection(
          TextSelection(baseOffset: 0, extentOffset: initial.length),
        );
        return boxes.firstOrNull?.direction ?? TextDirection.ltr;
      } finally {
        painter.dispose();
      }
    }();
  }

  static final _letterDirections = <String, TextDirection>{};

  /// Which tab is selected; the caller's.
  final RawTabController controller;

  /// The tabs, [RawTabController.length] of them.
  final List<RawTab> tabs;

  /// The cursor over a tab; a [WidgetStateMouseCursor] resolves per state.
  /// Null: a click cursor over what presses, the one under it over what does not.
  final MouseCursor? mouseCursor;

  /// Paints a tab.
  final RawTabBuilder tabBuilder;

  /// Paints the indicator, under the tabs ([indicatorPosition]); null:
  /// none.
  final RawTabIndicatorBuilder? indicatorBuilder;

  /// Whether the indicator is painted under the tabs
  /// ([DecorationPosition.background], the default) or over them
  /// ([DecorationPosition.foreground]). Under is right for most: a pill or
  /// a fill behind the selected tab's label must not cover it, and a line
  /// under it shows either way. Over suits a line a tab's own fill would
  /// hide (a tab that paints its hover or its selection across its whole
  /// box). It takes no hits either way.
  final DecorationPosition indicatorPosition;

  /// Whether the tabs keep their own widths and the bar scrolls, opening with
  /// the selected tab in view. Otherwise a row's tabs share its width evenly;
  /// given only a least width (in a scroll view of the caller's), they share
  /// it by need, none narrower than its own.
  final bool isScrollable;

  /// Room kept clear at the left and right edges of a scrollable horizontal
  /// strip, for the design system's scroll hints, while its tabs overrun the
  /// width.
  ///
  /// While they do, the tabs scroll between these edges, so a hint drawn in
  /// the room never covers a tab, and no tab is wider than the width between
  /// them. A strip whose tabs fit keeps the whole width. Only the horizontal
  /// edges are read. Use [EdgeInsets.zero] to fit long tabs to a strip
  /// without hints. With null (the default), tabs keep their own widths, even
  /// one wider than the strip.
  ///
  /// The [tabBuilder] decides how a label fits the width it is given, for
  /// example:
  ///
  /// ```dart
  /// RawTabBar(
  ///   controller: controller,
  ///   tabs: tabs,
  ///   isScrollable: true,
  ///   scrollInsets: const EdgeInsets.symmetric(horizontal: 24),
  ///   tabBuilder: (context, tab, state) => Text(
  ///     tab.label,
  ///     textDirection: RawTabBar.labelDirectionOf(context, tab.label),
  ///     maxLines: 1,
  ///     overflow: TextOverflow.ellipsis,
  ///   ),
  /// )
  /// ```
  final EdgeInsetsGeometry? scrollInsets;

  /// Which way the tabs run.
  final Axis direction;

  /// Whether a tab is chosen as focus reaches it (automatic activation).
  final bool selectionFollowsFocus;

  /// What a screen reader calls the bar.
  final String? semanticLabel;

  @override
  State<RawTabBar> createState() => _RawTabBarState();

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
      ..add(DiagnosticsProperty<RawTabController>('controller', controller))
      ..add(IterableProperty<String>('tabs', [for (final t in tabs) t.label]))
      ..add(ObjectFlagProperty<RawTabBuilder>.has('tabBuilder', tabBuilder))
      ..add(
        ObjectFlagProperty<RawTabIndicatorBuilder>.has(
          'indicatorBuilder',
          indicatorBuilder,
        ),
      )
      ..add(
        FlagProperty(
          'isScrollable',
          value: isScrollable,
          ifTrue: 'isScrollable',
        ),
      )
      ..add(
        EnumProperty<Axis>(
          'direction',
          direction,
          defaultValue: Axis.horizontal,
        ),
      )
      ..add(
        FlagProperty(
          'selectionFollowsFocus',
          value: selectionFollowsFocus,
          ifFalse: 'selectionFollowsFocus: false',
          defaultValue: true,
        ),
      )
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'scrollInsets',
          scrollInsets,
          defaultValue: null,
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        EnumProperty<DecorationPosition>(
          'indicatorPosition',
          indicatorPosition,
          defaultValue: DecorationPosition.background,
        ),
      );
  }
}

class _RawTabBarState extends State<RawTabBar>
    with SingleTickerProviderStateMixin {
  // One node per tab, the bar's own.
  final List<FocusNode> _nodes = [];
  // Each tab's states, which the indicator reads from the selected tab's.
  final List<WidgetStatesController> _states = [];
  final ScrollController _scroll = ScrollController();
  late final AnimationController _strip = AnimationController.unbounded(
    vsync: this,
  )..addListener(_stripMoved);
  // The index the bar last brought into view.
  int _shown = 0;
  // The fitted strip, shared by its viewport and the strip itself.
  final _fit = _TabFit();
  bool _revealPending = false;

  bool get _fitsViewport =>
      widget.isScrollable && widget.direction == Axis.horizontal;

  RawTabController get _controller => widget.controller;

  @override
  void initState() {
    super.initState();
    _shown = _controller.index;
    _controller.addListener(_changed);
    // The bar opens with the selected tab in view.
    if (widget.isScrollable) _fitted();
  }

  @override
  void didUpdateWidget(RawTabBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_changed);
      widget.controller.addListener(_changed);
      _changed();
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_changed);
    for (final node in _nodes) {
      node.dispose();
    }
    _scroll.dispose();
    _strip.dispose();
    for (final states in _states) {
      states.dispose();
    }
    super.dispose();
  }

  // One states controller per tab: those of tabs gone are let go once their
  // tabs have let go of them, after the frame.
  void _syncStates(int n) {
    while (_states.length < n) {
      _states.add(WidgetStatesController());
    }
    if (_states.length == n) return;
    final gone = _states.sublist(n);
    _states.length = n;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      for (final states in gone) {
        states.dispose();
      }
    });
  }

  void _changed() {
    if (!mounted) return;
    setState(() {});
    if (_controller.index == _shown) return;
    _shown = _controller.index;
    // Once laid out, the newly selected tab is brought wholly into view.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _reveal(_controller.index);
    });
  }

  // Scrolls the strip, on the controller's spring (or at once, with [jump]),
  // the least way that shows tab [i] whole; a tab wider than the strip, the
  // least way that shows where its words start.
  void _reveal(int i, {bool jump = false}) {
    if (!widget.isScrollable || !_scroll.hasClients) return;
    if (i >= widget.tabs.length) return;
    final tab = _nodes[i].context?.findRenderObject();
    if (tab == null || !tab.attached) return;
    final viewport = RenderAbstractViewport.maybeOf(tab);
    if (viewport == null) return;
    final position = _scroll.position;
    final start = viewport.getOffsetToReveal(tab, 0).offset;
    final end = viewport.getOffsetToReveal(tab, 1).offset;
    // Revealed at its leading edge (its reading start, either way round),
    // the tab is shown whole when it fits: past [end] it is cut at its end.
    final to = (end <= start ? position.pixels.clamp(end, start) : start)
        .clamp(position.minScrollExtent, position.maxScrollExtent)
        .toDouble();
    if ((to - position.pixels).abs() < .5) return;
    if (jump) {
      _strip.stop();
      position.jumpTo(to);
      return;
    }
    _strip
      ..value = position.pixels
      ..animateWith(
        rawSpringSimulation(
          RawMotionPolicy.of(context).springOf(_controller._token),
          from: position.pixels,
          to: to,
        ),
      );
  }

  // The viewport fitted the strip anew (its first layout, another width, or
  // tabs that began or stopped overrunning it): once laid out, the tab in
  // use is shown at once.
  void _fitted() {
    if (_revealPending) return;
    _revealPending = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _revealPending = false;
      if (!mounted) return;
      final focus = widget.selectionFollowsFocus
          ? -1
          : _nodes.indexWhere((node) => node.hasFocus);
      _reveal(focus < 0 ? _controller.index : focus, jump: true);
    });
  }

  void _stripMoved() {
    if (_scroll.hasClients && _scroll.position.pixels != _strip.value) {
      _scroll.position.jumpTo(_strip.value);
    }
  }

  @override
  Widget build(BuildContext context) {
    assert(
      widget.tabs.length == _controller.length,
      'a RawTabBar has one tab per controller tab',
    );
    _controller._motion = RawMotionScope.of(context);
    final n = widget.tabs.length;
    while (_nodes.length < n) {
      _nodes.add(FocusNode(debugLabel: 'RawTabBar ${_nodes.length}'));
    }
    while (_nodes.length > n) {
      _nodes.removeLast().dispose();
    }
    _syncStates(n);
    final words = RawWidgetsLocalizations.of(context);
    final indicator = widget.indicatorBuilder;
    final selected = _controller.index;
    Widget bar = _TabStrip(
      direction: widget.direction,
      fill: !widget.isScrollable,
      fit: _fitsViewport ? _fit : null,
      hasIndicator: indicator != null,
      indicatorAbove: widget.indicatorPosition == DecorationPosition.foreground,
      children: [
        for (var i = 0; i < n; i++) _tab(i, words),
        if (indicator != null)
          _IndicatorLayer(
            animation: _controller.animation,
            direction: widget.direction,
            states: selected < n ? _states[selected] : null,
            builder: (context, details) =>
                ExcludeSemantics(child: indicator(context, details)),
          ),
      ],
    );
    bar = _TabBarHooks(
      reveal: _reveal,
      child: RawTabGroup<int>(
        groupValue: selected,
        onChanged: _controller.animateTo,
        orientation: widget.direction,
        selectionFollowsFocus: widget.selectionFollowsFocus,
        semanticLabel: widget.semanticLabel,
        child: bar,
      ),
    );
    if (widget.isScrollable) {
      bar = SingleChildScrollView(
        scrollDirection: widget.direction,
        controller: _scroll,
        child: bar,
      );
      if (widget.direction == Axis.horizontal) {
        // As Material's TabBar: a strip takes no scrollbar, which would lie
        // over the tabs' labels each time a chosen tab is scrolled into view.
        bar = ScrollConfiguration(
          behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
          child: bar,
        );
      }
      if (_fitsViewport) {
        bar = _TabViewport(
          fit: _fit,
          insets: widget.scrollInsets?.resolve(Directionality.of(context)),
          onFitted: _fitted,
          child: bar,
        );
      }
    }
    return bar;
  }

  Widget _tab(int i, RawWidgetsLocalizations words) {
    final tab = widget.tabs[i];
    final n = widget.tabs.length;
    final controller = _controller;
    return RawTabGroupTab<int>(
      value: i,
      enabled: tab.enabled,
      focusNode: _nodes[i],
      statesController: _states[i],
      mouseCursor: widget.mouseCursor,
      builder: (context, states, _) => Semantics(
        // As Material's TabBar: its name, then its place.
        label: '${tab.label}\n${words.tabLabel(tabIndex: i + 1, tabCount: n)}',
        controlsNodes: {_panelId(controller, i)},
        child: ExcludeSemantics(
          child: AnimatedBuilder(
            animation: controller.animation,
            builder: (context, _) => widget.tabBuilder(
              context,
              tab,
              RawTabDetails(
                states: states,
                index: i,
                count: n,
                selection: (1 - (controller.animation.value - i).abs()).clamp(
                  0.0,
                  1.0,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// What a fitted strip and its viewport share: the strip, for the viewport to
// read its tabs' own widths and set how wide a tab may be.
class _TabFit {
  _RenderTabStrip? strip;
}

// A scrollable strip in the width it is given. While its tabs (more than
// one) overrun that width, the strip scrolls inside [insets], each tab at most
// as wide as the room between them; a strip that fits keeps the whole width,
// and one with no insets keeps its tabs' own widths.
// Fitted in its own layout, so no frame shows a strip unfitted. [onFitted]
// runs whenever the fit changes, the first layout included.
class _TabViewport extends SingleChildRenderObjectWidget {
  const _TabViewport({
    required this.fit,
    required this.insets,
    required this.onFitted,
    required super.child,
  });

  final _TabFit fit;
  final EdgeInsets? insets;
  final VoidCallback onFitted;

  @override
  _RenderTabViewport createRenderObject(BuildContext context) =>
      _RenderTabViewport(fit: fit, insets: insets, onFitted: onFitted);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderTabViewport renderObject,
  ) {
    renderObject
      ..fit = fit
      ..insets = insets
      ..onFitted = onFitted;
  }
}

class _RenderTabViewport extends RenderShiftedBox {
  _RenderTabViewport({
    required this._fit,
    required this._insets,
    required this.onFitted,
  }) : super(null);

  _TabFit _fit;
  set fit(_TabFit value) {
    if (identical(value, _fit)) return;
    _fit = value;
    markNeedsLayout();
  }

  EdgeInsets? _insets;
  set insets(EdgeInsets? value) {
    if (value == _insets) return;
    _insets = value;
    markNeedsLayout();
  }

  VoidCallback onFitted;

  // Whether the tabs, at their own widths, overrun the width given.
  bool _overruns = false;
  // The width and overrun the last fit was for.
  (double?, bool)? _fitted;

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) {
    final child = this.child;
    if (child == null) return constraints.smallest;
    return constraints.constrain(child.getDryLayout(constraints));
  }

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    final width = constraints.hasBoundedWidth ? constraints.maxWidth : null;
    final strip = _fit.strip;
    final insets = _insets;
    void layOut() {
      final scrolls = _overruns && (strip?.tabCount ?? 0) > 1;
      final room = scrolls && insets != null
          ? EdgeInsets.only(left: insets.left, right: insets.right)
          : EdgeInsets.zero;
      final limit = _overruns && width != null && insets != null
          ? math.max(0.0, width - room.horizontal)
          : null;
      if (strip != null && strip.limit != limit) {
        invokeLayoutCallback<BoxConstraints>((_) => strip.limit = limit);
      }
      child.layout(constraints.deflate(room), parentUsesSize: true);
      (child.parentData! as BoxParentData).offset = Offset(room.left, 0);
      size = constraints.constrain(
        Size(child.size.width + room.horizontal, child.size.height),
      );
    }

    layOut();
    // The tabs' own widths tell whether they overrun the whole width: a
    // strip that began or stopped overrunning it is laid out again.
    final overruns =
        width != null && strip != null && strip.naturalWidth > width;
    if (overruns != _overruns) {
      _overruns = overruns;
      layOut();
    }
    if (_fitted != (width, overruns)) {
      _fitted = (width, overruns);
      onFitted();
    }
  }
}

// The tabs in a row (or a column), then the indicator: tabs share a bounded
// row's width when [fill] (one given only a least width, by need), else keep
// their own; every face as tall as the tallest (as wide as the widest, in a
// column), a touch target larger than its face the hit area round it. A tab
// that grows (its words larger, or renamed) lays the strip out again, unless
// its share holds it at a width.
class _TabStrip extends MultiChildRenderObjectWidget {
  const _TabStrip({
    required this.direction,
    required this.fill,
    required this.fit,
    required this.hasIndicator,
    required this.indicatorAbove,
    required super.children,
  });

  final Axis direction;
  final bool fill;
  final _TabFit? fit;
  final bool hasIndicator;
  final bool indicatorAbove;

  @override
  _RenderTabStrip createRenderObject(BuildContext context) => _RenderTabStrip(
    direction: direction,
    fill: fill,
    fit: fit,
    hasIndicator: hasIndicator,
    indicatorAbove: indicatorAbove,
    textDirection: Directionality.of(context),
  );

  @override
  void updateRenderObject(BuildContext context, _RenderTabStrip renderObject) {
    renderObject
      ..direction = direction
      ..fill = fill
      ..fit = fit
      ..hasIndicator = hasIndicator
      ..indicatorAbove = indicatorAbove
      ..textDirection = Directionality.of(context);
  }
}

class _StripParentData extends ContainerBoxParentData<RenderBox> {}

class _RenderTabStrip extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _StripParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _StripParentData> {
  _RenderTabStrip({
    required this._direction,
    required this._fill,
    required this._fit,
    required this._hasIndicator,
    required this._indicatorAbove,
    required this._textDirection,
  });

  Axis get direction => _direction;
  Axis _direction;
  set direction(Axis value) {
    if (value == _direction) return;
    _direction = value;
    markNeedsLayout();
  }

  bool get fill => _fill;
  bool _fill;
  set fill(bool value) {
    if (value == _fill) return;
    _fill = value;
    markNeedsLayout();
  }

  // The viewport that fits this strip, if one does.
  _TabFit? _fit;
  set fit(_TabFit? value) {
    if (identical(value, _fit)) return;
    if (_fit?.strip == this) _fit!.strip = null;
    _fit = value;
    if (value == null) {
      limit = null;
    } else if (attached) {
      value.strip = this;
    }
  }

  /// The tabs' widths laid end to end, each at its own width: what a fitted
  /// strip compares with its viewport.
  double get naturalWidth => _naturalWidth;
  double _naturalWidth = 0;

  /// The widest a tab may be in a horizontal scrolling strip; null, its own
  /// width. Its fitting viewport sets it.
  double? get limit => _limit;
  double? _limit;
  set limit(double? value) {
    if (value == _limit) return;
    _limit = value;
    markNeedsLayout();
  }

  int get tabCount => childCount - (hasIndicator ? 1 : 0);

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _fit?.strip = this;
  }

  @override
  void detach() {
    if (_fit?.strip == this) _fit!.strip = null;
    super.detach();
  }

  bool get hasIndicator => _hasIndicator;
  bool _hasIndicator;
  set hasIndicator(bool value) {
    if (value == _hasIndicator) return;
    _hasIndicator = value;
    markNeedsLayout();
  }

  bool get indicatorAbove => _indicatorAbove;
  bool _indicatorAbove;
  set indicatorAbove(bool value) {
    if (value == _indicatorAbove) return;
    _indicatorAbove = value;
    markNeedsPaint();
  }

  TextDirection get textDirection => _textDirection;
  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _StripParentData) {
      child.parentData = _StripParentData();
    }
  }

  RenderBox? get _indicator => hasIndicator ? lastChild : null;

  List<RenderBox> get _tabs => [
    for (RenderBox? c = firstChild; c != null; c = childAfter(c))
      if (c != _indicator) c,
  ];

  // Each tab's box, in [constraints], and the strip's size: [layout] lays
  // each out at it, else they are measured dry. A tab is measured along the
  // run (its share of a filled row, else its own extent), then laid out so
  // again with every face at least as broad across the run as the broadest
  // face: never tight unless the strip's constraints are, so its growing
  // reaches the strip, and a touch target larger than its face stretches
  // no face. A tab narrower across than the strip stands in its middle.
  (List<Rect>, Size) _place(BoxConstraints constraints, {required bool dry}) {
    final tabs = _tabs;
    final n = tabs.length;
    final horizontal = direction == Axis.horizontal;
    Size measure(RenderBox tab, BoxConstraints c) {
      if (dry) return tab.getDryLayout(c);
      tab.layout(c, parentUsesSize: true);
      return tab.size;
    }

    double across(Size size) => horizontal ? size.height : size.width;
    double most(Iterable<double> v) => v.fold(0.0, math.max);
    final each = horizontal && fill && constraints.hasBoundedWidth && n > 0
        ? constraints.maxWidth / n
        : null;
    final run = horizontal
        ? BoxConstraints(
            minWidth: each ?? 0,
            maxWidth: each ?? double.infinity,
            maxHeight: constraints.maxHeight,
          )
        : BoxConstraints(maxWidth: constraints.maxWidth);
    // A short, expanding face keeps its natural width. Only a tab which
    // exceeds the viewport needs the finite constraint for its label.
    final limit = horizontal && !fill ? _limit : null;
    final runs = <BoxConstraints>[];
    final measured = <Size>[];
    var total = 0.0;
    for (final tab in tabs) {
      final natural = measure(tab, run);
      total += natural.width;
      final c = limit != null && natural.width > limit
          ? run.copyWith(maxWidth: limit)
          : run;
      runs.add(c);
      measured.add(identical(c, run) ? natural : measure(tab, c));
    }
    if (!dry) _naturalWidth = total;
    // Tabs that fill share a least width by need.
    if (horizontal && fill && each == null && constraints.minWidth > 0) {
      final shares = _shares([
        for (final size in measured) size.width,
      ], constraints.minWidth);
      for (var i = 0; i < n; i++) {
        runs[i] = run.copyWith(minWidth: shares[i], maxWidth: shares[i]);
        measured[i] = measure(tabs[i], runs[i]);
      }
    }
    // Dry, a tab's face is taken for the whole tab.
    final faces = dry
        ? [for (final size in measured) Offset.zero & size]
        : _faces(tabs);
    final broadest = most([for (final f in faces) across(f.size)]);
    final sizes = [
      for (var i = 0; i < n; i++)
        measure(
          tabs[i],
          horizontal
              ? runs[i].copyWith(
                  minHeight: constraints.constrainHeight(broadest),
                )
              : runs[i].copyWith(
                  minWidth: constraints.constrainWidth(broadest),
                ),
        ),
    ];
    final breadth = most([for (final s in sizes) across(s)]);
    final rects = <Rect>[];
    var at = 0.0;
    if (horizontal) {
      final height = constraints.constrainHeight(breadth);
      final width = constraints.constrainWidth(
        sizes.fold(0.0, (a, s) => a + s.width),
      );
      for (final size in sizes) {
        final left = textDirection == TextDirection.rtl
            ? width - at - size.width
            : at;
        rects.add(Offset(left, (height - size.height) / 2) & size);
        at += size.width;
      }
      return (rects, Size(width, height));
    }
    final width = constraints.constrainWidth(breadth);
    for (final size in sizes) {
      rects.add(Offset((width - size.width) / 2, at) & size);
      at += size.height;
    }
    return (rects, Size(width, constraints.constrainHeight(at)));
  }

  // [room] shared among tabs [own] wide: evenly, but a tab wider than its even
  // share keeps its own width and the others share what it leaves. Tabs that
  // overrun the room all keep their own.
  static List<double> _shares(List<double> own, double room) {
    final shares = [...own];
    final open = [for (var i = 0; i < own.length; i++) i];
    var left = room;
    while (open.isNotEmpty) {
      final even = left / open.length;
      final wide = open.where((i) => own[i] > even).toSet();
      if (wide.isEmpty) {
        for (final i in open) {
          shares[i] = even;
        }
        break;
      }
      for (final i in wide) {
        left -= own[i];
      }
      open.removeWhere(wide.contains);
    }
    return shares;
  }

  // Each tab's face, in the tab's own space, read in a layout
  // callback: the strip reads its tabs' insides, laid out just now.
  List<Rect> _faces(List<RenderBox> tabs) {
    var faces = const <Rect>[];
    invokeLayoutCallback<BoxConstraints>((_) {
      faces = [for (final t in tabs) RenderTapTargetPadding.visibleRectOf(t)];
    });
    return faces;
  }

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) =>
      _place(constraints, dry: true).$2;

  @override
  void performLayout() {
    final (rects, size) = _place(constraints, dry: false);
    this.size = size;
    final tabs = _tabs;
    final faces = _faces(tabs);
    for (var i = 0; i < tabs.length; i++) {
      (tabs[i].parentData! as _StripParentData).offset = rects[i].topLeft;
    }
    final indicator = _indicator;
    if (indicator != null) {
      indicator.layout(
        _IndicatorConstraints(size, rects, [
          for (var i = 0; i < tabs.length; i++)
            faces[i].shift(rects[i].topLeft),
        ]),
      );
      (indicator.parentData! as _StripParentData).offset = Offset.zero;
    }
  }

  double _sum(double Function(RenderBox) f) =>
      _tabs.fold(0.0, (a, t) => a + f(t));

  double _most(double Function(RenderBox) f) =>
      _tabs.fold(0.0, (a, t) => math.max(a, f(t)));

  @override
  double computeMinIntrinsicWidth(double height) => direction == Axis.horizontal
      ? _sum((t) => t.getMinIntrinsicWidth(height))
      : _most((t) => t.getMinIntrinsicWidth(double.infinity));

  @override
  double computeMaxIntrinsicWidth(double height) => direction == Axis.horizontal
      ? (fill
            ? _most((t) => t.getMaxIntrinsicWidth(height)) * _tabs.length
            : _sum((t) => t.getMaxIntrinsicWidth(height)))
      : _most((t) => t.getMaxIntrinsicWidth(double.infinity));

  @override
  double computeMinIntrinsicHeight(double width) => direction == Axis.horizontal
      ? _most((t) => t.getMinIntrinsicHeight(double.infinity))
      : _sum((t) => t.getMinIntrinsicHeight(width));

  @override
  double computeMaxIntrinsicHeight(double width) => direction == Axis.horizontal
      ? _most((t) => t.getMaxIntrinsicHeight(double.infinity))
      : _sum((t) => t.getMaxIntrinsicHeight(width));

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    for (final tab in _tabs.reversed) {
      final offset = (tab.parentData! as _StripParentData).offset;
      final hit = result.addWithPaintOffset(
        offset: offset,
        position: position,
        hitTest: (result, transformed) =>
            tab.hitTest(result, position: transformed),
      );
      if (hit) return true;
    }
    return false;
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    // The indicator under the tabs, or over them.
    final indicator = _indicator;
    if (indicator != null && !indicatorAbove) {
      context.paintChild(indicator, offset);
    }
    for (final tab in _tabs) {
      context.paintChild(
        tab,
        offset + (tab.parentData! as _StripParentData).offset,
      );
    }
    if (indicator != null && indicatorAbove) {
      context.paintChild(indicator, offset);
    }
  }
}

// The strip's size, its tabs' boxes and their faces: an indicator lays out
// again when any changes.
class _IndicatorConstraints extends BoxConstraints {
  _IndicatorConstraints(super.size, this.tabs, this.faces) : super.tight();

  final List<Rect> tabs;
  final List<Rect> faces;

  @override
  bool operator ==(Object other) =>
      other is _IndicatorConstraints &&
      super == other &&
      listEquals(tabs, other.tabs) &&
      listEquals(faces, other.faces);

  @override
  int get hashCode =>
      Object.hash(super.hashCode, Object.hashAll(tabs), Object.hashAll(faces));
}

// The box the selection stands in: between two tabs' boxes, past the last
// (or before the first) as an underdamped spring runs on.
Rect _between(List<Rect> rects, double at) {
  if (rects.isEmpty) return Rect.zero;
  if (rects.length == 1) return rects.single;
  final low = at.floor().clamp(0, rects.length - 2);
  return Rect.lerp(rects[low], rects[low + 1], at - low)!;
}

// The indicator, built as the strip lays out, from where the selection
// stands among the tabs' faces and the selected tab's [states]; it alone
// lays out again as the selection moves or those states change.
class _IndicatorLayer extends AbstractLayoutBuilder<RawTabIndicatorDetails> {
  const _IndicatorLayer({
    required this.animation,
    required this.direction,
    required this.states,
    required this.builder,
  });

  final Animation<double> animation;
  final Axis direction;
  final WidgetStatesController? states;

  @override
  final Widget Function(BuildContext, RawTabIndicatorDetails) builder;

  @override
  _RenderIndicatorLayer createRenderObject(BuildContext context) =>
      _RenderIndicatorLayer(animation, direction, states);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderIndicatorLayer renderObject,
  ) {
    renderObject
      ..animation = animation
      ..direction = direction
      ..states = states;
  }
}

class _RenderIndicatorLayer extends RenderBox
    with
        RenderObjectWithChildMixin<RenderBox>,
        RenderObjectWithLayoutCallbackMixin,
        RenderAbstractLayoutBuilderMixin<RawTabIndicatorDetails, RenderBox> {
  _RenderIndicatorLayer(this._animation, this._direction, this._states);

  Animation<double> get animation => _animation;
  Animation<double> _animation;
  set animation(Animation<double> value) {
    if (value == _animation) return;
    if (attached) {
      _animation.removeListener(markNeedsLayout);
      value.addListener(markNeedsLayout);
    }
    _animation = value;
    markNeedsLayout();
  }

  Axis get direction => _direction;
  Axis _direction;
  set direction(Axis value) {
    if (value == _direction) return;
    _direction = value;
    markNeedsLayout();
  }

  WidgetStatesController? get states => _states;
  WidgetStatesController? _states;
  set states(WidgetStatesController? value) {
    if (identical(value, _states)) return;
    if (attached) {
      _states?.removeListener(markNeedsLayout);
      value?.addListener(markNeedsLayout);
    }
    _states = value;
    markNeedsLayout();
  }

  Offset _at = Offset.zero;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _animation.addListener(markNeedsLayout);
    _states?.addListener(markNeedsLayout);
  }

  @override
  void detach() {
    _animation.removeListener(markNeedsLayout);
    _states?.removeListener(markNeedsLayout);
    super.detach();
  }

  @override
  RawTabIndicatorDetails get layoutInfo {
    final strip = constraints as _IndicatorConstraints;
    final at = _animation.value;
    return RawTabIndicatorDetails(
      rect: _between(strip.faces, at),
      tabRect: _between(strip.tabs, at),
      direction: _direction,
      states: Set<WidgetState>.unmodifiable(
        _states?.value ?? const <WidgetState>{},
      ),
    );
  }

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) =>
      constraints.biggest;

  @override
  void performLayout() {
    runLayoutCallback();
    size = constraints.biggest;
    final rect = layoutInfo.rect;
    _at = rect.topLeft;
    child?.layout(
      BoxConstraints.tight(
        Size(math.max(0, rect.width), math.max(0, rect.height)),
      ),
    );
  }

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) => false;

  @override
  void paint(PaintingContext context, Offset offset) {
    final child = this.child;
    if (child != null) context.paintChild(child, offset + _at);
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) {
    transform.translateByDouble(_at.dx, _at.dy, 0, 1);
  }
}

/// The pages of [controller]'s tabs, one per tab, swiped between: Material's
/// `TabBarView` without Material. Swiping moves the controller's
/// [RawTabController.animation], so a bar's indicator follows the finger;
/// let go, the pages spring to the nearer page (or the next, flung) on the
/// controller's spring. A change from the bar springs the pages the same
/// way. Each page is its tab's panel to a screen reader; pages off screen
/// are not built, unless a page keeps itself alive.
///
/// ```dart
/// RawTabBarView(
///   controller: controller,
///   children: const [Text('Inbox'), Text('Sent')],
/// )
/// ```
///
/// {@category Navigation & shell}
class RawTabBarView extends StatefulWidget {
  /// One page of [children] per [controller] tab.
  const RawTabBarView({
    super.key,
    required this.controller,
    required this.children,
    this.physics,
    this.dragStartBehavior = DragStartBehavior.start,
  });

  /// Which tab is selected; the caller's.
  final RawTabController controller;

  /// The pages, [RawTabController.length] of them.
  final List<Widget> children;

  /// How the pages respond to a swipe, under the paging;
  /// [NeverScrollableScrollPhysics] stops swiping, as on `TabBarView`.
  /// Null: clamped at the ends.
  final ScrollPhysics? physics;

  /// Where a swipe starts: where it was recognised (the default), or where
  /// the finger went down.
  final DragStartBehavior dragStartBehavior;

  @override
  State<RawTabBarView> createState() => _RawTabViewState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<RawTabController>('controller', controller))
      ..add(
        DiagnosticsProperty<ScrollPhysics>(
          'physics',
          physics,
          defaultValue: null,
        ),
      )
      ..add(
        EnumProperty<DragStartBehavior>(
          'dragStartBehavior',
          dragStartBehavior,
          defaultValue: DragStartBehavior.start,
        ),
      );
  }
}

class _RawTabViewState extends State<RawTabBarView> {
  late final PageController _pages = PageController(
    initialPage: widget.controller.index,
  );

  // The view moving its pages itself: its own scroll notifications are not
  // a swipe.
  int _driving = 0;

  // A swipe moving the controller: its moves are not a change to follow.
  bool _swiping = false;

  // A finger holds the pages: a change does not move them.
  bool _held = false;

  _Follow? _follow;

  RawTabController get _controller => widget.controller;

  @override
  void initState() {
    super.initState();
    _listen(_controller);
  }

  void _listen(RawTabController controller) {
    controller.addListener(_changed);
    controller.animation.addListener(_moved);
  }

  void _unlisten(RawTabController controller) {
    controller.removeListener(_changed);
    controller.animation.removeListener(_moved);
  }

  @override
  void didUpdateWidget(RawTabBarView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      _unlisten(oldWidget.controller);
      _listen(widget.controller);
      _moved();
    }
  }

  @override
  void dispose() {
    _unlisten(_controller);
    _follow = null;
    _pages.dispose();
    super.dispose();
  }

  // The controller's change ended (or jumped): the pages stop following it,
  // on its page.
  void _changed() {
    if (_swiping || _controller.indexIsChanging) return;
    final follow = _follow;
    if (follow == null || !_pages.hasClients) return;
    _follow = null;
    _driving++;
    _pages.position.jumpTo(
      _controller.animation.value * _pages.position.viewportDimension,
    );
    _driving--;
  }

  // The selection moved: unless the pages moved it, they follow it.
  void _moved() {
    if (_swiping || _held || !_pages.hasClients) return;
    final position = _pages.position;
    if (!position.hasViewportDimension || !position.hasContentDimensions) {
      return;
    }
    final to = _controller.animation.value * position.viewportDimension;
    _driving++;
    try {
      if (_controller.indexIsChanging) {
        // The spring moves the pages, as a scroll they can be grabbed from.
        var follow = _follow;
        if (follow == null) {
          follow = _follow = _Follow(
            position as ScrollPositionWithSingleContext,
            _followEnded,
          );
          position.beginActivity(follow);
        }
        (position as ScrollActivityDelegate).setPixels(to);
      } else if (position.pixels != to) {
        position.jumpTo(to);
      }
    } finally {
      _driving--;
    }
  }

  // Something else took the pages from the spring: a finger did.
  void _followEnded(_Follow follow) {
    if (!identical(follow, _follow)) return;
    _follow = null;
    _held = true;
    _controller._stop();
  }

  bool _scrolled(ScrollNotification notification) {
    if (_driving > 0 || notification.depth != 0) return false;
    if (notification is ScrollStartNotification &&
        notification.dragDetails != null) {
      _held = true;
      _controller._stop();
    }
    if (notification is ScrollEndNotification) _held = false;
    final page = _pages.hasClients ? _pages.page : null;
    if (page == null || _controller.indexIsChanging) return false;
    _swiping = true;
    try {
      if (notification is ScrollUpdateNotification) {
        if ((page - _controller.index).abs() > 1) {
          _controller.index = page.round();
        }
        _controller._offset = (page - _controller.index).clamp(-1.0, 1.0);
      } else if (notification is ScrollEndNotification) {
        _controller.index = page.round();
        _controller._offset = (page - _controller.index).clamp(-1.0, 1.0);
      }
    } finally {
      _swiping = false;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    assert(
      widget.children.length == _controller.length,
      'a RawTabBarView has one page per controller tab',
    );
    final motion = RawMotionScope.of(context);
    _controller._motion = motion;
    final spring = RawMotionPolicy(mode: motion).springOf(_controller._token);
    return NotificationListener<ScrollNotification>(
      onNotification: _scrolled,
      child: PageView(
        controller: _pages,
        physics: _SpringPages(spring)
            .applyTo(widget.physics ?? const ClampingScrollPhysics()),
        dragStartBehavior: widget.dragStartBehavior,
        children: [
          for (var i = 0; i < widget.children.length; i++)
            Semantics(
              container: true,
              role: SemanticsRole.tabPanel,
              identifier: _panelId(_controller, i),
              child: widget.children[i],
            ),
        ],
      ),
    );
  }
}

// Pages that settle on the controller's spring.
class _SpringPages extends PageScrollPhysics {
  const _SpringPages(this._spring, {super.parent});

  final SpringDescription _spring;

  @override
  SpringDescription get spring => _spring;

  @override
  _SpringPages applyTo(ScrollPhysics? ancestor) =>
      _SpringPages(_spring, parent: buildParent(ancestor));
}

// The pages following the controller's spring: a scroll in progress, which
// a finger may take over.
class _Follow extends ScrollActivity {
  _Follow(super.delegate, this._ended);

  final void Function(_Follow follow) _ended;

  @override
  bool get shouldIgnorePointer => false;

  @override
  bool get isScrolling => true;

  @override
  double get velocity => 0;

  @override
  void dispose() {
    _ended(this);
    super.dispose();
  }
}
