/// The one pressable every design system's controls stand on: the behaviour
/// Material's and Cupertino's buttons share, with no appearance of its own. A
/// tap and a long press; Enter and Space through the app's shortcuts
/// ([ActivateIntent], [ButtonActivateIntent]); hover, a keyboard focus that
/// shows only when the keyboard moves it; a hit area of at least
/// [RawButton.minimumSize]; one semantics node with the control's role and
/// state. Under it sit a [WidgetStatesController] and a
/// [FocusableActionDetector], and the design system's builder gets the
/// `Set<WidgetState>` to resolve its styles against, as [WidgetStateProperty]
/// does.
library;

import 'dart:async';

import 'package:flutter/gestures.dart'
    show
        LongPressGestureRecognizer,
        PointerDeviceKind,
        TapGestureRecognizer,
        computeHitSlop,
        kPressTimeout,
        kPrimaryMouseButton,
        kTouchSlop;
import 'package:flutter/semantics.dart'
    show
        ChildSemanticsConfigurationsResult,
        ChildSemanticsConfigurationsResultBuilder,
        SemanticsConfiguration,
        SemanticsRole,
        SemanticsValidationResult;
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'focus_shown.dart';
import 'internal/chat_semantics.dart';
import 'internal/face_scope.dart';
import 'internal/focus_semantics.dart';
import 'internal/row_actions.dart';
import 'internal/semantics_proxy.dart';
import 'press_reach.dart';
import 'upper_case.dart';

// A design system's own pressable shows its focus as ui_core's parts do.

/// Builds a pressable's visible box for its current [states] (hovered, focused,
/// pressed, disabled, selected, error). [child] is the pressable's own child,
/// passed through so a visible box that does not change with state is built
/// once.
///
/// {@category Controls}
typedef RawButtonBuilder = Widget Function(
  BuildContext context,
  Set<WidgetState> states,
  Widget? child,
);

/// What a screen reader says a [RawButton] is ([RawButton.role]).
///
/// {@category Controls}
enum RawButtonRole {
  /// A button: pressing it acts.
  button,

  /// A link: it goes somewhere.
  link,

  /// One of a tab bar's tabs, showing its panel; heard selected or not
  /// ([RawButton.semanticSelected], else [RawButton.selected]). A row of
  /// tabs may span its bar where buttons keep to their content.
  tab,

  /// A checkbox: checked or not ([RawButton.checked]), or partly
  /// ([RawButton.mixed]).
  checkbox,

  /// A radio button: one of a set where only one is chosen, checked or not
  /// ([RawButton.checked]).
  radio,

  /// A switch: on or off ([RawButton.checked]). A toggle button (Bold, a
  /// pin) is not one: it stays a [button] and says
  /// [RawButton.semanticSelected].
  toggleSwitch,

  /// An item of a menu: inside a surface whose role is a menu or a menu bar
  /// (`RawPopover(role: SemanticsRole.menu)`), as Flutter asks.
  menuItem,

  /// No role of its own: the text inside is read as it is.
  none,
}

/// Makes any widget a control (press, focus, hover and what a screen reader
/// hears), with no appearance of its own.
///
/// [onPressed] null and [enabled] null: disabled (no focus, no hover, a screen
/// reader hears it dimmed, [WidgetState.disabled] in the states). [enabled]
/// true with [onPressed] null: waiting (busy): it keeps its focus, its
/// appearance and its tap for a screen reader, and a press does nothing, so a
/// control that is working changes neither its node nor its actions.
///
/// [WidgetState.focused] is in the states only while the focus should show (the
/// keyboard moved it, not a tap) and the control holds it itself, not a
/// control inside it (a row's menu key), so a design system draws its ring
/// from it directly and one ring shows.
///
/// [WidgetState.pressed] comes from the pointer itself, as soon as a finger or
/// a button goes down (a touch or a stylus inside a scroll view waits
/// [kPressTimeout], so a scroll that starts on it does not show it pressed; a
/// mouse does not drag a scroll view, so its press shows at once), and stays at
/// least [minimumPressDuration], so a quick tap, shorter than a frame's worth
/// of the press animation, still shows its press. A drag past [kTouchSlop], in
/// a scroll view past the touch slop of [MediaQueryData.gestureSettings], lets
/// it go at once: a scroll took the pointer. A long press holds it until the
/// finger lifts.
///
/// It is as large as its visible box, or [minimumSize]: a `RawTapTargetScope`'s
/// minimum sizes reach it only through a `RawTapTargetPadding` round it. A
/// small icon (16 by 16) under a touch scope stays 16 by 16 to a finger and to
/// a screen reader until it is wrapped:
///
/// ```dart
/// RawTapTargetPadding(
///   child: RawButton(
///     semanticLabel: 'Play',
///     onPressed: play,
///     builder: (context, states, _) => const SizedBox.square(dimension: 16),
///   ),
/// )
/// ```
///
/// ```dart
/// RawButton(
///   onPressed: () {},
///   semanticLabel: 'Save',
///   builder: (context, states, child) => Opacity(
///     opacity: states.contains(WidgetState.pressed) ? 0.6 : 1,
///     child: const Text('Save'),
///   ),
/// )
/// ```
///
/// {@category Recipes}
/// {@category Controls}
class RawButton extends StatefulWidget {
  /// A pressable area drawn by [builder].
  ///
  /// [role] replaces [button], [link], [tab], [toggled] and
  /// [inMutuallyExclusiveGroup]: give it alone.
  const RawButton({
    super.key,
    required this.builder,
    this.child,
    this.onPressed,
    this.onLongPress,
    this.enabled,
    this.selected = false,
    this.isError = false,
    this.statesController,
    this.focusNode,
    this.autofocus = false,
    this.mouseCursor,
    this.minimumSize = Size.zero,
    this.shortcuts,
    this.actions,
    this.onKeyEvent,
    this.onStatesChanged,
    this.semanticLabel,
    this.semanticValue,
    this.semanticHint,
    this.role = RawButtonRole.button,
    @Deprecated(
      'Use role: RawButtonRole.none for no role; true is the default role. This was deprecated in ui_core 3.1.0.',
    )
    this.button = true,
    @Deprecated(
      'Use role: RawButtonRole.link. This was deprecated in ui_core 3.1.0.',
    )
    this.link = false,
    @Deprecated(
      'Use role: RawButtonRole.tab. This was deprecated in ui_core 3.1.0.',
    )
    this.tab = false,
    this.semanticSelected,
    this.checked,
    this.mixed = false,
    @Deprecated(
      'Use role: RawButtonRole.toggleSwitch with checked. This was deprecated in ui_core 3.1.0.',
    )
    this.toggled,
    this.expanded,
    @Deprecated(
      'Use role: RawButtonRole.radio. This was deprecated in ui_core 3.1.0.',
    )
    this.inMutuallyExclusiveGroup = false,
    this.excludeSemantics = false,
    this.mergeSemantics = true,
    this.enableFeedback = true,
    this.reach,
  }) : assert(
         role == RawButtonRole.button ||
             (button &&
                 !link &&
                 !tab &&
                 toggled == null &&
                 !inMutuallyExclusiveGroup),
         'role replaces button, link, tab, toggled and '
         'inMutuallyExclusiveGroup: give role alone',
       ),
       assert(
         !mixed ||
             role == RawButtonRole.button ||
             role == RawButtonRole.checkbox,
         'only a checkbox is mixed',
       ),
       assert(
         checked == null ||
             role == RawButtonRole.button ||
             role == RawButtonRole.checkbox ||
             role == RawButtonRole.radio ||
             role == RawButtonRole.toggleSwitch,
         'checked belongs to a checkbox, a radio or a switch',
       );

  /// Draws the visible box for the current states.
  final RawButtonBuilder builder;

  /// Passed to [builder] untouched.
  final Widget? child;

  /// What a press does (a tap, Enter, Space, a screen reader's tap).
  final VoidCallback? onPressed;

  /// What a long press does, when anything.
  final VoidCallback? onLongPress;

  /// Whether it takes focus and reports enabled. Null: whether it has
  /// [onPressed] or [onLongPress]. True with neither: waiting.
  final bool? enabled;

  /// [WidgetState.selected]: the chosen one of a set, or toggled on.
  final bool selected;

  /// [WidgetState.error]: what it holds is wrong. The node says so
  /// ([SemanticsValidationResult.invalid]).
  final bool isError;

  /// The states, when the caller watches or drives them itself. The
  /// caller's, who disposes it; null: the pressable makes its own and
  /// disposes it.
  final WidgetStatesController? statesController;

  /// Its focus node, when the caller moves focus itself.
  ///
  /// {@template design.focusNode}
  /// A focus node given is the caller's, who disposes it: the part never
  /// does. Given none, the part makes its own and disposes it.
  /// {@endtemplate}
  final FocusNode? focusNode;

  /// {@template design.autofocus}
  /// Whether it takes focus when it first appears, as [Focus.autofocus]
  /// does: one part on a route asks for it.
  /// {@endtemplate}
  final bool autofocus;

  /// The pointer over it. Null: a click where it presses, else the one
  /// under it. A [WidgetStateMouseCursor] resolves against the states.
  final MouseCursor? mouseCursor;

  /// The least area that takes a tap, the visible box centred in it (40 by 40
  /// for a visible box drawn smaller than a finger).
  final Size minimumSize;

  /// More keys while it has focus, beside Enter and Space (arrows on a
  /// radio group).
  final Map<ShortcutActivator, Intent>? shortcuts;

  /// More actions, beside [ActivateIntent] and [ButtonActivateIntent].
  final Map<Type, Action<Intent>>? actions;

  /// Keys the shortcuts do not cover, while it or what it holds has focus.
  final KeyEventResult Function(FocusNode node, KeyEvent event)? onKeyEvent;

  /// Called whenever the states change, after the visible box is rebuilt.
  final ValueChanged<Set<WidgetState>>? onStatesChanged;

  /// What a screen reader calls it. Null: the text inside it.
  final String? semanticLabel;

  /// What it holds, read after the name ("3 of 5").
  final String? semanticValue;

  /// What pressing it does, when the name does not say.
  final String? semanticHint;

  /// What a screen reader says it is: [RawButtonRole.button] by default.
  ///
  /// A checkbox, a radio and a switch say whether they are on with
  /// [checked], a checkbox partly ticked with [mixed]; a tab says whether it
  /// is the chosen one with [semanticSelected], else [selected].
  ///
  /// Left at [RawButtonRole.button], the old flags still decide: [link],
  /// [tab], [toggled], [inMutuallyExclusiveGroup], [checked] or [mixed]
  /// alone (a checkbox), or [button] false (no role).
  final RawButtonRole role;

  /// Gives an ordinary pressable the button role. A [link], [tab],
  /// checkbox, switch or radio keeps its own role.
  @Deprecated(
    'Use role: RawButtonRole.none for no role; true is the default role. This was deprecated in ui_core 3.1.0.',
  )
  final bool button;

  /// Read as a link rather than a button: it goes somewhere.
  @Deprecated(
    'Use role: RawButtonRole.link. This was deprecated in ui_core 3.1.0.',
  )
  final bool link;

  /// Read as a tab rather than a button: one of a tab bar's, showing its
  /// panel. A screen reader hears it selected or not ([semanticSelected],
  /// else [selected]); a row of them may span its bar where a button keeps
  /// to its content.
  @Deprecated(
    'Use role: RawButtonRole.tab. This was deprecated in ui_core 3.1.0.',
  )
  final bool tab;

  /// A screen reader's selected flag, when the control is a choice; null
  /// leaves it out. Defaults to nothing even when [selected] is true.
  ///
  /// A toggle button (a formatting bar's Bold, a pin, a password reveal) says
  /// it here and stays a button, read as a button that is selected, as
  /// `IconButton(isSelected:)` and `SegmentedButton` are. A switch
  /// ([RawButtonRole.toggleSwitch]) and a checkbox ([RawButtonRole.checkbox])
  /// say [checked] instead, and neither is a button.
  ///
  /// A switch's role is no way to say a toggle button is on: Flutter reads it as a
  /// switch everywhere (role switch on the web, a native switch on iOS,
  /// `android.widget.Switch` on Android), and no Flutter flag gives the web's
  /// `aria-pressed`. On the web a selected button is read as the current one
  /// (`aria-current`), which `ToggleButtons` avoids by saying checked; this
  /// button keeps to selected, as `IconButton` does.
  final bool? semanticSelected;

  /// Whether a checkbox, a radio or a switch ([role]) is on; null: off.
  /// With the default role, a checked flag alone reads as a checkbox, as
  /// before [role].
  final bool? checked;

  /// A checkbox partly ticked.
  final bool mixed;

  /// A screen reader's toggled flag, for a switch. Null leaves it out.
  ///
  /// A switch is not a button, so this drops the button role. A toggle button
  /// says [semanticSelected] instead and keeps it.
  @Deprecated(
    'Use role: RawButtonRole.toggleSwitch with checked. This was deprecated in ui_core 3.1.0.',
  )
  final bool? toggled;

  /// A screen reader's expanded flag, for a disclosure. Null leaves it out.
  final bool? expanded;

  /// One of a set where only one is chosen: a radio.
  @Deprecated(
    'Use role: RawButtonRole.radio. This was deprecated in ui_core 3.1.0.',
  )
  final bool inMutuallyExclusiveGroup;

  /// Whether to drop the semantics of what [builder] draws, so only
  /// [semanticLabel] is read. Otherwise the text it draws merges into the one
  /// node.
  final bool excludeSemantics;

  /// Whether every node inside comes to the press's one node: the text
  /// [builder] draws, and a control in it (a row's trailing button), as a
  /// button's should. False keeps the press's node a container that merges
  /// nothing into it, as an InkWell's is: the text [builder] draws still names
  /// it, and a control inside keeps a node of its own, which a screen reader
  /// reaches apart (a row's share or "more" button).
  final bool mergeSemantics;

  /// Whether a tap plays the platform's tap feedback.
  final bool enableFeedback;

  /// How far a press may slide off it before it is let go, and whether it is
  /// pressed again when the pointer comes back. Null: the nearest
  /// [RawPressReachScope]'s, else [RawPressReach.fallback] (let go
  /// [kTouchSlop] from where it came down, as Flutter's tap is).
  ///
  /// In a scroll view that can take the pointer the press is let go where the
  /// scroll view takes it, whatever the reach.
  final RawPressReach? reach;

  /// The least time [WidgetState.pressed] stays in the states once a press
  /// shows, however quick the tap: long enough for a design system's press
  /// animation to be seen.
  static const Duration minimumPressDuration = kPressTimeout;

  @override
  State<RawButton> createState() => RawButtonState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ObjectFlagProperty<RawButtonBuilder>.has('builder', builder))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(ObjectFlagProperty<VoidCallback>.has('onLongPress', onLongPress))
      ..add(DiagnosticsProperty<bool>('enabled', enabled, defaultValue: null))
      ..add(
        FlagProperty(
          'selected',
          value: selected,
          ifTrue: 'selected',
          defaultValue: false,
        ),
      )
      ..add(
        FlagProperty(
          'isError',
          value: isError,
          ifTrue: 'isError',
          defaultValue: false,
        ),
      )
      ..add(
        DiagnosticsProperty<WidgetStatesController>(
          'statesController',
          statesController,
          defaultValue: null,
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
        FlagProperty(
          'autofocus',
          value: autofocus,
          ifTrue: 'autofocus',
          defaultValue: false,
        ),
      )
      ..add(
        DiagnosticsProperty<MouseCursor>(
          'mouseCursor',
          mouseCursor,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<Size>(
          'minimumSize',
          minimumSize,
          defaultValue: Size.zero,
        ),
      )
      ..add(
        DiagnosticsProperty<Map<ShortcutActivator, Intent>>(
          'shortcuts',
          shortcuts,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<Map<Type, Action<Intent>>>(
          'actions',
          actions,
          defaultValue: null,
        ),
      )
      ..add(
        ObjectFlagProperty<
          KeyEventResult Function(FocusNode node, KeyEvent event)
        >.has('onKeyEvent', onKeyEvent),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<Set<WidgetState>>>.has(
          'onStatesChanged',
          onStatesChanged,
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(StringProperty('semanticValue', semanticValue, defaultValue: null))
      ..add(StringProperty('semanticHint', semanticHint, defaultValue: null))
      ..add(
        EnumProperty<RawButtonRole>(
          'role',
          role,
          defaultValue: RawButtonRole.button,
        ),
      )
      ..add(
        FlagProperty(
          'button',
          value: button,
          ifFalse: 'button: false',
          defaultValue: true,
        ),
      )
      ..add(
        FlagProperty('link', value: link, ifTrue: 'link', defaultValue: false),
      )
      ..add(FlagProperty('tab', value: tab, ifTrue: 'tab', defaultValue: false))
      ..add(
        DiagnosticsProperty<bool>(
          'semanticSelected',
          semanticSelected,
          defaultValue: null,
        ),
      )
      ..add(DiagnosticsProperty<bool>('checked', checked, defaultValue: null))
      ..add(
        FlagProperty(
          'mixed',
          value: mixed,
          ifTrue: 'mixed',
          defaultValue: false,
        ),
      )
      ..add(DiagnosticsProperty<bool>('toggled', toggled, defaultValue: null))
      ..add(DiagnosticsProperty<bool>('expanded', expanded, defaultValue: null))
      ..add(
        FlagProperty(
          'inMutuallyExclusiveGroup',
          value: inMutuallyExclusiveGroup,
          ifTrue: 'inMutuallyExclusiveGroup',
          defaultValue: false,
        ),
      )
      ..add(
        FlagProperty(
          'excludeSemantics',
          value: excludeSemantics,
          ifTrue: 'excludeSemantics',
          defaultValue: false,
        ),
      )
      ..add(
        FlagProperty(
          'mergeSemantics',
          value: mergeSemantics,
          ifFalse: 'not merging semantics',
          defaultValue: true,
        ),
      )
      ..add(
        FlagProperty(
          'enableFeedback',
          value: enableFeedback,
          ifFalse: 'enableFeedback: false',
          defaultValue: true,
        ),
      )
      ..add(
        DiagnosticsProperty<RawPressReach>('reach', reach, defaultValue: null),
      );
  }
}

/// The state of a [RawButton]: [states] is what its builder was last
/// given.
///
/// {@category Controls}
class RawButtonState extends State<RawButton> {
  // What it is: [RawButton.role], else, left at button, what the old flags
  // say.
  RawButtonRole get _role {
    if (widget.role != RawButtonRole.button) return widget.role;
    if (widget.link) return RawButtonRole.link;
    if (widget.tab) return RawButtonRole.tab;
    if (widget.toggled != null) return RawButtonRole.toggleSwitch;
    if (widget.inMutuallyExclusiveGroup) return RawButtonRole.radio;
    if (widget.checked != null || widget.mixed) return RawButtonRole.checkbox;
    return widget.button ? RawButtonRole.button : RawButtonRole.none;
  }

  WidgetStatesController? _own;

  WidgetStatesController get _controller =>
      widget.statesController ?? (_own ??= WidgetStatesController());

  /// The states the visible box was last built for.
  Set<WidgetState> get states => Set.unmodifiable(_controller.value);

  bool get _enabled =>
      widget.enabled ??
      (widget.onPressed != null || widget.onLongPress != null);

  bool get _presses => widget.onPressed != null || widget.onLongPress != null;

  // The pointer pressing it, from its down to its up or cancel.
  int? _pointer;
  Offset? _downAt;
  // Shows the press once a finger has held still in a scroll view.
  Timer? _pressDelay;
  // Lets the press go once it has shown for minimumPressDuration.
  Timer? _hold;
  // Whether the press has shown long enough to be let go.
  bool _heldLongEnough = false;
  // Whether the pointer lifted while the press still had to show.
  bool _lifted = false;
  // How far a press may slide off before it is let go: RawButton.reach, else
  // the scope's, as it was last built.
  RawPressReach _reach = RawPressReach.fallback;
  // Whether this press is let go past the edge of its box, by _reachBy, and
  // pressed again when the pointer comes back, rather than at _slop from where
  // it came down: a reach from the edge, outside a scroll view that can take
  // the pointer.
  bool _edge = false;
  double _reachBy = 0;
  // The pointer is past the reach: the press is let go until it comes back.
  bool _out = false;
  // The tap the recognizer may still send for this pointer is none: the press
  // was let go (past _slop, or lifted past the reach).
  bool _lostTap = false;
  // The long press has won this pointer.
  bool _longPressed = false;
  // The focus shown as a browser's :focus-visible shows it: not after a
  // pointer's press (a dialog a click opened, its safe action focused),
  // until a key.
  late final RawFocusShown _focus;

  // Its own focus node when it is given none: read for whether it holds the
  // focus itself, as :focus-visible marks the focused element only. A
  // control inside it (a row's menu key) shows its own focus, and the row
  // shows none beside it.
  FocusNode? _ownFocus;

  FocusNode get _focusNode =>
      widget.focusNode ?? (_ownFocus ??= FocusNode(debugLabel: 'RawButton'));

  @override
  void initState() {
    super.initState();
    _focus = RawFocusShown((shown) => _set(WidgetState.focused, shown));
    _focusNode.addListener(_focusMoved);
    _controller.addListener(_changed);
    _sync();
  }

  void _focusMoved() {
    if (!mounted) return;
    _focus.onFocusChange(_focusNode.hasPrimaryFocus && _enabled);
  }

  @override
  void didUpdateWidget(RawButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      (oldWidget.focusNode ?? _ownFocus)?.removeListener(_focusMoved);
      if (widget.focusNode != null) {
        _ownFocus?.dispose();
        _ownFocus = null;
      }
      _focusNode.addListener(_focusMoved);
    }
    if (oldWidget.statesController != widget.statesController) {
      (oldWidget.statesController ?? _own)?.removeListener(_changed);
      if (widget.statesController != null) {
        _own?.dispose();
        _own = null;
      }
      _controller.addListener(_changed);
    }
    final before = Set.of(_controller.value);
    _sync();
    // A change the widget brought (selected, disabled, an error) is told to
    // the controller's listeners and onStatesChanged once the frame is
    // built, as one a pointer or the focus brings is told at once.
    if (!setEquals(before, _controller.value)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _controller.value = Set.of(_controller.value);
      });
    }
  }

  @override
  void dispose() {
    _pressDelay?.cancel();
    _hold?.cancel();
    _focus.dispose();
    _focusNode.removeListener(_focusMoved);
    _ownFocus?.dispose();
    _controller.removeListener(_changed);
    _own?.dispose();
    super.dispose();
  }

  void _changed() {
    if (!mounted) return;
    setState(() {});
    widget.onStatesChanged?.call(states);
  }

  /// Brings the given states in line with the widget, during build-time
  /// updates: no listener runs a setState mid-build.
  void _sync() {
    final c = _controller;
    final v = c.value;
    v.removeAll(<WidgetState>{
      if (_enabled) WidgetState.disabled,
      if (!_enabled) ...{WidgetState.hovered, WidgetState.focused},
      if (!_presses || !_enabled) WidgetState.pressed,
      if (!widget.selected) WidgetState.selected,
      if (!widget.isError) WidgetState.error,
    });
    if (!_presses || !_enabled) _forget();
    v.addAll(<WidgetState>{
      if (!_enabled) WidgetState.disabled,
      if (widget.selected) WidgetState.selected,
      if (widget.isError) WidgetState.error,
    });
  }

  void _set(WidgetState state, bool on) {
    if (_controller.value.contains(state) != on) {
      _controller.update(state, on);
    }
  }

  // The pointer's press, from the pointer itself rather than the tap
  // recognizer, whose tap down comes with its tap up when the tap is quicker
  // than kPressTimeout and anything else wants the pointer (a scroll view,
  // a long press): the face would never be built pressed.
  void _down(PointerDownEvent event) {
    if (_pointer != null || !_presses || !_enabled) return;
    if (event.kind == PointerDeviceKind.mouse &&
        event.buttons != kPrimaryMouseButton) {
      return;
    }
    _pointer = event.pointer;
    _downAt = event.position;
    _lifted = false;
    _out = false;
    _lostTap = false;
    _longPressed = false;
    final scroll = _scrollMayTake(event.kind);
    _edge = _reach.fromEdge && !scroll;
    _reachBy = _reach.distanceFor(event.kind);
    if (scroll) {
      _slop = computeHitSlop(
        event.kind,
        context
            .getInheritedWidgetOfExactType<MediaQuery>()
            ?.data
            .gestureSettings,
      );
      _pressDelay = Timer(kPressTimeout, _show);
    } else {
      _slop = _reach.fromEdge ? kTouchSlop : _reach.distance;
      _show();
    }
  }

  // How far the pointer goes before the press is let go: in a scroll view as
  // far as that waits before it takes the pointer (MediaQuery's
  // gestureSettings, 8 on most Android phones), so that nothing looks pressed
  // while it scrolls.
  double _slop = kTouchSlop;

  // Whether a scroll view round the pressable can take this pointer for a
  // drag: then the press waits kPressTimeout, as the tap recognizer's tap down
  // does while a drag may win. A scroll view drags only with its
  // ScrollBehavior's dragDevices (a mouse is not one, so a mouse press shows at
  // once, as InkWell's splash does) and only while its physics accepts the
  // user's offset: content that fits a scroll view that does not always
  // scroll gives it no drag recognizer (Scrollable.setCanDrag), and the press
  // shows at once there too. Asked on each down, so a view whose content grew
  // or shrank since is read as it is now.
  bool _scrollMayTake(PointerDeviceKind kind) {
    var scrollable = context.findAncestorStateOfType<ScrollableState>();
    while (scrollable != null) {
      final behavior =
          scrollable.widget.scrollBehavior ??
          ScrollConfiguration.of(scrollable.context);
      final position = scrollable.position;
      if (behavior.dragDevices.contains(kind) &&
          (!position.hasContentDimensions ||
              position.physics.shouldAcceptUserOffset(position))) {
        return true;
      }
      scrollable = scrollable.context
          .findAncestorStateOfType<ScrollableState>();
    }
    return false;
  }

  void _show() {
    _pressDelay?.cancel();
    _pressDelay = null;
    if (!mounted || _pointer == null) return;
    _heldLongEnough = false;
    _hold?.cancel();
    _hold = Timer(RawButton.minimumPressDuration, () {
      _heldLongEnough = true;
      if (_lifted) _forget();
    });
    _set(WidgetState.pressed, true);
  }

  // A button taken out of the tree while it is held still hears the pointer it
  // was hit by, until that pointer lifts; it no longer answers it.
  void _move(PointerMoveEvent event) {
    if (!mounted || event.pointer != _pointer) return;
    if (!_edge) {
      if ((event.position - _downAt!).distance > _slop) {
        _lostTap = true;
        _forget();
      }
      return;
    }
    // Past the reach the press is let go, and back within it, it is pressed
    // again, as UIKit's controls are (touchDragExit, touchDragEnter).
    final out = !_within(event.position);
    if (out == _out) return;
    _out = out;
    if (out) {
      _hold?.cancel();
      _hold = null;
      _set(WidgetState.pressed, false);
    } else {
      _show();
    }
  }

  // Whether [position] lies within the reach of the box that takes its taps.
  bool _within(Offset position) {
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize || !box.attached) return true;
    return (Offset.zero & box.size)
        .inflate(_reachBy)
        .contains(box.globalToLocal(position));
  }

  void _up(PointerUpEvent event) {
    if (!mounted || event.pointer != _pointer) return;
    // Lifted past the reach, it does nothing.
    if (_out) {
      _lostTap = true;
      _forget();
      return;
    }
    _lifted = true;
    // A quick tap in a scroll view lifts before its press showed: show it
    // now, for its least time.
    if (_pressDelay != null) _show();
    if (_heldLongEnough) _forget();
  }

  void _cancel(PointerCancelEvent event) {
    if (mounted && event.pointer == _pointer) _forget();
  }

  // Lets the press go, and the pointer.
  void _forget() {
    _pressDelay?.cancel();
    _pressDelay = null;
    _hold?.cancel();
    _hold = null;
    _pointer = null;
    _downAt = null;
    _lifted = false;
    _out = false;
    if (mounted && _controller.value.contains(WidgetState.pressed)) {
      _controller.update(WidgetState.pressed, false);
    }
  }

  void _press() {
    final onPressed = widget.onPressed;
    if (onPressed == null || !_enabled) return;
    if (widget.enableFeedback) Feedback.forTap(context);
    onPressed();
  }

  // The recognizer's tap under a reach of a design system's: none when the
  // press was let go.
  void _tap() {
    final lost = _lostTap;
    _lostTap = false;
    if (!lost) _press();
  }

  // Something else has taken the pointer from the tap (a sheet's pull, a
  // drag): the press is let go as it takes it. The tap is turned down too when
  // the long press wins it; the press stays then, as under Flutter's own tap,
  // until the pointer lifts.
  void _lost() {
    final pointer = _pointer;
    if (pointer == null || _lifted) return;
    scheduleMicrotask(() {
      if (!mounted || _pointer != pointer || _longPressed || _lifted) return;
      _lostTap = true;
      _forget();
    });
  }

  void _longPress() {
    _longPressed = true;
    widget.onLongPress?.call();
  }

  // The tap and the long press under a reach other than Flutter's: the tap's
  // slop is the reach's, and none for a reach from the edge, where the press
  // itself decides.
  Widget _reaching(
    RawPressReach reach, {
    required bool taps,
    required bool longPresses,
    required Widget child,
  }) {
    final settings = MediaQuery.maybeGestureSettingsOf(context);
    return RawGestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      gestures: <Type, GestureRecognizerFactory>{
        if (taps)
          _ReachTap: GestureRecognizerFactoryWithHandlers<_ReachTap>(
            () => _ReachTap(debugOwner: this),
            (r) => r
              ..slop = reach.fromEdge ? null : reach.distance
              ..onTap = _tap
              ..onLost = _lost
              ..gestureSettings = settings,
          ),
        if (longPresses)
          LongPressGestureRecognizer:
              GestureRecognizerFactoryWithHandlers<LongPressGestureRecognizer>(
                () => LongPressGestureRecognizer(debugOwner: this),
                (r) => r
                  ..onLongPress = _longPress
                  ..gestureSettings = settings,
              ),
      },
      child: child,
    );
  }

  /// A waiting control's press: nothing, until it has somewhere to go.
  void _wait() {}

  Object? _activate(Intent _) {
    _press();
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final enabled = _enabled;
    final presses = _presses;
    final current = states;
    final cursor =
        widget.mouseCursor ??
        (presses && enabled ? SystemMouseCursors.click : MouseCursor.defer);
    Widget face = widget.builder(context, current, widget.child);
    if (widget.minimumSize != Size.zero) {
      face = ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: widget.minimumSize.width,
          minHeight: widget.minimumSize.height,
        ),
        child: Center(widthFactor: 1, heightFactor: 1, child: face),
      );
    }
    if (widget.excludeSemantics) {
      face = ExcludeSemantics(child: face);
    } else if (widget.semanticLabel != null || widget.semanticValue != null) {
      face = _FaceSemantics(
        label: widget.semanticLabel,
        value: widget.semanticValue,
        child: widget.mergeSemantics ? FaceScope(child: face) : face,
      );
    }
    final reach = _reach = widget.reach ?? RawPressReach.of(context);
    // Disabled, it takes no press, as an InkWell with no onTap takes none.
    final taps = widget.onPressed != null && enabled;
    Widget node = reach == RawPressReach.fallback
        ? GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTap: taps ? _press : null,
            onLongPress: enabled ? widget.onLongPress : null,
            child: face,
          )
        : _reaching(
            reach,
            taps: taps,
            longPresses: enabled && widget.onLongPress != null,
            child: face,
          );
    // The press from the pointer, beside the recognizers rather than in
    // their arena (as forui's FTappable does), so a tap quicker than
    // kPressTimeout still shows it.
    node = Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: presses && enabled ? _down : null,
      onPointerMove: _move,
      onPointerUp: _up,
      onPointerCancel: _cancel,
      child: node,
    );
    // Hover from the pointer itself, as InkWell does: FocusableActionDetector
    // shows a hover only in the traditional highlight mode, so a mouse on a
    // touch-first platform would never light the face.
    node = MouseRegion(
      onEnter: (_) => _set(WidgetState.hovered, _enabled),
      onExit: (_) => _set(WidgetState.hovered, false),
      child: node,
    );
    node = FocusableActionDetector(
      enabled: enabled,
      focusNode: _focusNode,
      autofocus: widget.autofocus,
      // A button that is never focused itself (a calendar's day) does not say
      // it can be.
      includeFocusSemantics: !RawNoFocusSemantics.isIn(context),
      mouseCursor: WidgetStateProperty.resolveAs<MouseCursor>(cursor, current),
      shortcuts: widget.shortcuts,
      // The focus itself, not the detector's highlight: the detector reads
      // Flutter's highlight mode as it is built, and a mouse that connects
      // before any input turns that mode traditional without telling it.
      // Heard from the node (_focusMoved), which also hears the focus move
      // between the control and one inside it.
      onFocusChange: (_) => _focusMoved(),
      actions: {
        ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: _activate),
        ButtonActivateIntent: CallbackAction<ButtonActivateIntent>(
          onInvoke: _activate,
        ),
        ...?widget.actions,
      },
      child: node,
    );
    if (widget.onKeyEvent != null) {
      node = Focus(
        canRequestFocus: false,
        skipTraversal: true,
        includeSemantics: false,
        onKeyEvent: widget.onKeyEvent,
        child: node,
      );
    }
    // In a chat message that was not sent, the button that sends it again is
    // the one thing a screen reader finds beside the message: a button, where
    // it is drawn as a link too.
    final resends = ChatRetryScope.sends(context, widget.onPressed);
    final role = resends == true && _role == RawButtonRole.link
        ? RawButtonRole.button
        : _role;
    final merges = !widget.excludeSemantics && widget.mergeSemantics;
    node = Semantics(
      // Merging, the MergeSemantics below makes the button's one node: a node
      // of its own inside it would be a second one, merged in, that never
      // takes the hidden flag of a button scrolled out of a list.
      container: !merges,
      label: widget.semanticLabel,
      value: widget.semanticValue,
      hint: widget.semanticHint,
      button: role == RawButtonRole.button ? true : null,
      link: role == RawButtonRole.link ? true : null,
      role: switch (role) {
        RawButtonRole.tab => SemanticsRole.tab,
        RawButtonRole.menuItem => SemanticsRole.menuItem,
        _ => null,
      },
      // A tab says whether it is the chosen one.
      selected:
          widget.semanticSelected ??
          (role == RawButtonRole.tab ? widget.selected : null),
      // A role given says off when unchecked; the old flags pass the flag
      // as given, as before the role.
      checked: role == RawButtonRole.checkbox || role == RawButtonRole.radio
          ? (widget.role == RawButtonRole.button
                ? widget.checked
                : widget.checked ?? false)
          : null,
      mixed: role == RawButtonRole.checkbox && widget.mixed ? true : null,
      toggled: role == RawButtonRole.toggleSwitch
          ? (widget.role == RawButtonRole.button
                ? widget.toggled
                : widget.checked ?? false)
          : null,
      expanded: widget.expanded,
      inMutuallyExclusiveGroup: role == RawButtonRole.radio ? true : null,
      enabled: enabled,
      validationResult: widget.isError
          ? SemanticsValidationResult.invalid
          : SemanticsValidationResult.none,
      onTap: !enabled
          ? null
          : widget.onPressed != null
          ? _press
          : _wait,
      onLongPress: presses && enabled ? widget.onLongPress : null,
      // A button that is a swipe row's whole content offers the row's
      // actions on its own node.
      child: RowActionsScope.isIn(context)
          ? RowActionsTarget(child: node)
          : node,
    );
    return ChatRetryScope.mark(
      merges ? MergeSemantics(child: node) : node,
      sends: resends,
    );
  }
}

// A label or value explicitly supplied by the button already names that text.
// Keep other content, such as a subtitle that changes independently.
class _FaceSemantics extends SingleChildRenderObjectWidget {
  const _FaceSemantics({
    required this.label,
    required this.value,
    required super.child,
  });
  final String? label;
  final String? value;

  @override
  _RenderFaceSemantics createRenderObject(BuildContext context) =>
      _RenderFaceSemantics(
        label: label,
        value: value,
        locale: Localizations.maybeLocaleOf(context),
      );

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderFaceSemantics renderObject,
  ) {
    renderObject
      ..label = label
      ..value = value
      ..locale = Localizations.maybeLocaleOf(context);
  }
}

// What a RawButton given its own words puts round its face. A word the face
// shows that repeats the button's label or value is dropped from what a
// screen reader hears, so the button's name is read once, in capitals or not;
// the face's other words (a subtitle) stay.
class _RenderFaceSemantics extends RenderSemanticsProxy {
  _RenderFaceSemantics({String? label, String? value, Locale? locale}) {
    _label = label;
    _value = value;
    _locale = locale;
  }

  String? get label => _label;
  String? _label;
  set label(String? value) {
    if (_label == value) return;
    _label = value;
    markNeedsSemanticsUpdate();
  }

  String? get value => _value;
  String? _value;
  set value(String? value) {
    if (_value == value) return;
    _value = value;
    markNeedsSemanticsUpdate();
  }

  // The language its capitals are in.
  Locale? get locale => _locale;
  Locale? _locale;
  set locale(Locale? value) {
    if (_locale == value) return;
    _locale = value;
    markNeedsSemanticsUpdate();
  }

  // Whether [text] is [word], as written or in capitals.
  bool _says(String text, String? word) =>
      word != null && (text == word || text == upperCaseFor(word, _locale));

  @override
  void describeSemanticsConfiguration(SemanticsConfiguration config) {
    super.describeSemanticsConfiguration(config);
    config.childConfigurationsDelegate = _merge;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('label', label, defaultValue: null))
      ..add(StringProperty('value', value, defaultValue: null));
  }

  ChildSemanticsConfigurationsResult _merge(
    List<SemanticsConfiguration> children,
  ) {
    final result = ChildSemanticsConfigurationsResultBuilder();
    for (final child in children) {
      final text = child.label;
      if (text.isNotEmpty && (_says(text, _label) || _says(text, _value))) {
        result.markAsMergeUp(child.copy()..label = '');
      } else {
        result.markAsMergeUp(child);
      }
    }
    return result.build();
  }
}

// Flutter's tap with a slop that can be none, which tells when something else
// takes the pointer from it.
class _ReachTap extends TapGestureRecognizer {
  _ReachTap({super.debugOwner});

  // How far the pointer may go from where it came down; null: as far as it
  // likes.
  double? slop;

  VoidCallback? onLost;

  @override
  double? get preAcceptSlopTolerance => slop;

  @override
  double? get postAcceptSlopTolerance => slop;

  @override
  void rejectGesture(int pointer) {
    super.rejectGesture(pointer);
    onLost?.call();
  }
}
