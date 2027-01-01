/// The pressable that buttons and other controls are built on.
library;

import 'dart:async';

import 'package:flutter/gestures.dart'
    show
        LongPressGestureRecognizer,
        PointerDeviceKind,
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
import 'internal/anchor_open.dart';
import 'internal/chat_semantics.dart';
import 'internal/control_inside.dart';
import 'internal/desktop_semantics.dart';
import 'internal/face_scope.dart';
import 'internal/focus_after_press.dart';
import 'internal/field_menu_keys.dart';
import 'internal/focus_semantics.dart';
import 'internal/line_target.dart';
import 'internal/lost_values.dart';
import 'internal/navigation_tab.dart';
import 'internal/opener_focus.dart';
import 'internal/reach_tap.dart';
import 'internal/row_actions.dart';
import 'internal/semantics_proxy.dart';
import 'localizations.dart';
import 'menu_semantics.dart';
import 'navigation_group.dart' show RawNavigationItemDetails;
import 'press_action.dart';
import 'press_reach.dart';
import 'tap_target.dart' show RawTapTargets;
import 'upper_case.dart';

// A design system's own pressable shows its focus as ui_core's parts do.

/// Builds what a pressable shows in its current [states]. [child] is the
/// pressable's own child, which is built only once.
///
/// {@category Controls}
typedef RawButtonBuilder = Widget Function(
  BuildContext context,
  Set<WidgetState> states,
  Widget? child,
);

/// What a screen reader says a [RawButton] is.
///
/// {@category Controls}
enum RawButtonRole {
  /// A button, which does something.
  button,

  /// A link, which goes somewhere.
  link,

  /// A tab in a tab bar, selected or not ([RawButton.semanticSelected], or
  /// [RawButton.selected] when that is null).
  tab,

  /// A checkbox: on or off ([RawButton.checked]) or partly on
  /// ([RawButton.mixed]).
  checkbox,

  /// A radio button: one of several of which only one is on
  /// ([RawButton.checked]).
  radio,

  /// A switch: on or off ([RawButton.checked]). A toggle button, such as Bold,
  /// isn't one: keep it a [button] and set [RawButton.semanticSelected].
  toggleSwitch,

  /// An item of a menu. It must stand inside a surface with the role of a menu
  /// or a menu bar, such as `RawPopover(role: SemanticsRole.menu)`.
  menuItem,

  /// No role; the text inside is read as it is.
  none,
}

/// Makes any widget a control that can be pressed, focused and hovered, with no
/// appearance of its own.
///
/// With [onPressed] and [enabled] both null it is disabled. With [enabled] true
/// and [onPressed] null it is busy: it keeps its focus, and a press does
/// nothing.
///
/// [WidgetState.focused] is set only after a key, or with [focusOnClick] after
/// a click too. The tap target is only as large as what is drawn, or
/// [minimumSize]; a `RawTapTargetPadding` makes it larger:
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
  /// A pressable drawn by [builder].
  ///
  /// Give [role], or the old [button], [link], [tab], [toggled] and
  /// [inMutuallyExclusiveGroup], not both.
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
    this.focusOnClick = false,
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

  /// Draws it for its current states.
  final RawButtonBuilder builder;

  /// Passed to [builder] as it is.
  final Widget? child;

  /// Called when it is pressed: by a tap, Enter, Space or a screen reader.
  final VoidCallback? onPressed;

  /// Called on a long press.
  final VoidCallback? onLongPress;

  /// Whether it can be used. Null: when it has an [onPressed] or an
  /// [onLongPress]. True without either: it is busy.
  final bool? enabled;

  /// Whether it is selected or switched on ([WidgetState.selected]).
  final bool selected;

  /// Whether its value is wrong ([WidgetState.error]). A screen reader is told
  /// so.
  final bool isError;

  /// Its states, to watch or set from outside. You dispose the one you give;
  /// null creates one.
  final WidgetStatesController? statesController;

  /// Its focus node, to move the focus from outside.
  ///
  /// {@template design.focusNode}
  /// The focus node; null creates one. You dispose the one you give.
  /// {@endtemplate}
  final FocusNode? focusNode;

  /// {@template design.autofocus}
  /// Whether it takes the focus when it first appears. Set it on one control of
  /// a page only.
  /// {@endtemplate}
  final bool autofocus;

  /// {@template design.focusOnClick}
  /// Whether a press of the mouse gives it the focus, which then shows, as on
  /// Windows. With a finger nothing changes.
  /// {@endtemplate}
  final bool focusOnClick;

  /// The mouse cursor. Null: the click cursor where it can be pressed,
  /// otherwise the one below it. A [WidgetStateMouseCursor] can differ by
  /// state.
  final MouseCursor? mouseCursor;

  /// The smallest area that takes a tap, with what is drawn in its centre.
  /// [Size.zero], the default, adds nothing.
  final Size minimumSize;

  /// More keyboard shortcuts while it has the focus, beside Enter and Space.
  final Map<ShortcutActivator, Intent>? shortcuts;

  /// More actions, beside [ActivateIntent] and [ButtonActivateIntent].
  final Map<Type, Action<Intent>>? actions;

  /// Called for keys that [shortcuts] doesn't cover, while it or something
  /// inside it has the focus.
  final KeyEventResult Function(FocusNode node, KeyEvent event)? onKeyEvent;

  /// Called with the new states whenever they change.
  final ValueChanged<Set<WidgetState>>? onStatesChanged;

  /// The name for a screen reader. Null: the text inside.
  final String? semanticLabel;

  /// The value a screen reader reads after the name, such as "3 of 5".
  final String? semanticValue;

  /// What a press does, for a screen reader, where the name doesn't say it.
  final String? semanticHint;

  /// What a screen reader says it is.
  ///
  /// A checkbox, a radio button and a switch take [checked], a checkbox that is
  /// partly on takes [mixed], and a tab takes [semanticSelected] or [selected].
  ///
  /// While this is [RawButtonRole.button], the old flags still decide: [link],
  /// [tab], [toggled], [inMutuallyExclusiveGroup], [checked] or [mixed] alone
  /// (a checkbox), and [button] false (no role).
  final RawButtonRole role;

  /// Whether a screen reader calls it a button. [link], [tab], [toggled] and
  /// the other flags come before it.
  @Deprecated(
    'Use role: RawButtonRole.none for no role; true is the default role. This was deprecated in ui_core 3.1.0.',
  )
  final bool button;

  /// Whether a screen reader calls it a link.
  @Deprecated(
    'Use role: RawButtonRole.link. This was deprecated in ui_core 3.1.0.',
  )
  final bool link;

  /// Whether a screen reader calls it a tab.
  @Deprecated(
    'Use role: RawButtonRole.tab. This was deprecated in ui_core 3.1.0.',
  )
  final bool tab;

  /// Whether a screen reader calls it selected. Null says nothing, except for a
  /// tab, which then uses [selected].
  ///
  /// Set it for a toggle button, such as Bold or a pin, and leave [role] as it
  /// is. A switch and a checkbox use [checked] instead.
  final bool? semanticSelected;

  /// Whether a checkbox, a radio button or a switch ([role]) is on; null is
  /// off. With the default role, setting it makes a checkbox.
  final bool? checked;

  /// Whether a checkbox is partly on.
  final bool mixed;

  /// Whether a switch is on; null when it isn't a switch.
  @Deprecated(
    'Use role: RawButtonRole.toggleSwitch with checked. This was deprecated in ui_core 3.1.0.',
  )
  final bool? toggled;

  /// Whether what it opens is open, for a screen reader; null when it opens
  /// nothing.
  final bool? expanded;

  /// Whether it is a radio button.
  @Deprecated(
    'Use role: RawButtonRole.radio. This was deprecated in ui_core 3.1.0.',
  )
  final bool inMutuallyExclusiveGroup;

  /// Whether a screen reader hears only [semanticLabel] and none of the text
  /// that [builder] draws.
  final bool excludeSemantics;

  /// Whether everything inside is read as one button. Set it to false for a row
  /// with a button of its own inside, so that a screen reader reaches both.
  final bool mergeSemantics;

  /// Whether a tap makes the platform's click sound or vibration.
  final bool enableFeedback;

  /// How far the pointer may slide away before the press is dropped. Null: the
  /// nearest [RawPressReachScope]'s, or [RawPressReach.fallback].
  ///
  /// Inside a scroll view, a scroll always ends the press.
  final RawPressReach? reach;

  /// The shortest time a press shows, however quick the tap.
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
        FlagProperty(
          'focusOnClick',
          value: focusOnClick,
          ifTrue: 'focus on click',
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

/// Tells the button in [child] whether what it opens is open, for a screen
/// reader. It is for a button of a design system that has no parameter for it.
///
/// ```dart
/// RawOpener(
///   isOpen: false,
///   child: RawButton(
///     onPressed: () {},
///     builder: (context, states, _) => const Text('Filters'),
///   ),
/// )
/// ```
///
/// The button that opens a `RawPopover` needs none, when its
/// [RawButton.onPressed] is the popover's `RawOverlayAnchor.toggle`.
///
/// A [RawButton] with an [RawButton.expanded] of its own keeps that. One without
/// an [RawButton.onPressed], or inside another button, says nothing. A button
/// drawn as selected while it is open doesn't say that it is selected too.
///
/// {@category Controls}
class RawOpener extends InheritedWidget {
  /// Tells the button in [child] whether what it opens is open.
  const RawOpener({required this.isOpen, required super.child, super.key});

  /// Whether what the button opens is open; null when it opens nothing.
  final bool? isOpen;

  /// Whether what a button at [context] opens is open, for a button of your own
  /// that isn't a [RawButton]; null when it opens nothing. With [onPressed] also
  /// for the button that opens a `RawPopover`.
  static bool? maybeOf(BuildContext context, {VoidCallback? onPressed}) =>
      context.dependOnInheritedWidgetOfExactType<RawOpener>()?.isOpen ??
      AnchorOpen.openedBy(context, onPressed);

  @override
  bool updateShouldNotify(RawOpener oldWidget) => isOpen != oldWidget.isOpen;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<bool>('isOpen', isOpen));
  }
}

// A button in the menu of a text field, for the menu's keys.
class _MenuButton implements FieldMenuButton {
  _MenuButton(this._button);

  final RawButtonState _button;

  @override
  BuildContext get context => _button.context;

  @override
  bool get canPress => _button._enabled && _button.widget.onPressed != null;

  @override
  String? get name => _button.widget.semanticLabel;

  @override
  void highlight(bool on) {
    if (!_button.mounted) return;
    _button._set(WidgetState.focused, on && _button._enabled);
  }

  @override
  void press() => _button._press();
}

/// The state of a [RawButton].
///
/// {@category Controls}
class RawButtonState extends State<RawButton> {
  // What it is: [RawButton.role], else, left at button, what the old flags
  // say.
  RawButtonRole get _role {
    if (_tab != null) return RawButtonRole.tab;
    if (widget.role != RawButtonRole.button) return widget.role;
    if (widget.link) return RawButtonRole.link;
    if (widget.tab) return RawButtonRole.tab;
    if (widget.toggled != null) return RawButtonRole.toggleSwitch;
    if (widget.inMutuallyExclusiveGroup) return RawButtonRole.radio;
    if (widget.checked != null || widget.mixed) return RawButtonRole.checkbox;
    return widget.button ? RawButtonRole.button : RawButtonRole.none;
  }

  final GlobalKey _face = GlobalKey();

  WidgetStatesController? _own;

  WidgetStatesController get _controller =>
      widget.statesController ?? (_own ??= WidgetStatesController());

  /// The states it was last built with.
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
      widget.focusNode ??
      _tab?.focusNode ??
      (_ownFocus ??= FocusNode(debugLabel: 'RawButton'));

  // The destination of a navigation that it is, if any.
  RawNavigationItemDetails? _tab;

  @override
  void initState() {
    super.initState();
    _tab = context.getInheritedWidgetOfExactType<NavigationTab>()?.details;
    _focus = RawFocusShown(
      (shown) => _set(WidgetState.focused, shown),
      afterClick: widget.focusOnClick,
    );
    _hearFocus();
    _controller.addListener(_changed);
    _sync();
  }

  // The keys of the text field's menu that it is in, if any. The field keeps the
  // focus then, and they highlight the button as if it had it.
  FieldMenuKeys? _menuKeys;
  late final _MenuButton _inMenu = _MenuButton(this);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final tab = NavigationTab.maybeOf(context);
    if (tab?.focusNode != _tab?.focusNode) {
      final before = _focusNode;
      _tab = tab;
      if (_focusNode != before) {
        before.removeListener(_focusMoved);
        _hearFocus();
      }
    }
    _tab = tab;
    final keys = FieldMenu.maybeOf(context);
    if (identical(keys, _menuKeys)) return;
    _menuKeys?.remove(_inMenu);
    _menuKeys = keys?..add(_inMenu);
  }

  // A node that has the focus already does not say so: it is read once the
  // frame is built.
  void _hearFocus() {
    _focusNode.addListener(_focusMoved);
    if (_focusNode.hasPrimaryFocus != _focus.value) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _focusMoved());
    }
  }

  void _focusMoved() {
    if (!mounted) return;
    _focus.onFocusChange(_focusNode.hasPrimaryFocus && _enabled);
  }

  @override
  void didUpdateWidget(RawButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusOnClick != widget.focusOnClick) {
      _focus.afterClick = widget.focusOnClick;
      WidgetsBinding.instance.addPostFrameCallback((_) => _focusMoved());
    }
    if (oldWidget.focusNode != widget.focusNode) {
      (oldWidget.focusNode ?? _tab?.focusNode ?? _ownFocus)?.removeListener(
        _focusMoved,
      );
      if (widget.focusNode != null) {
        _ownFocus?.dispose();
        _ownFocus = null;
      }
      _hearFocus();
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
    _menuKeys?.remove(_inMenu);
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

  /// Brings the states in line with the widget without calling a listener
  /// during the build.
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
    // The one before, lifted and still shown for its least time, gives way.
    if (_pointer != null && !_lifted || !_presses || !_enabled) return;
    if (event.kind == PointerDeviceKind.mouse &&
        event.buttons != kPrimaryMouseButton) {
      return;
    }
    if (widget.focusOnClick && event.kind == PointerDeviceKind.mouse) {
      focusAfterPress(_focusNode);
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
    final out = !isWithinReach(context, event.position, _reachBy);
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
    RawOpenerFocus.press(_focusNode);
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
          ReachTap: GestureRecognizerFactoryWithHandlers<ReachTap>(
            () => ReachTap(debugOwner: this),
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

  /// The press of a busy control: it does nothing.
  void _wait() {}

  // A held key presses once.
  late final _onKey = RawPressAction<ActivateIntent>(_press),
      _onButtonKey = RawPressAction<ButtonActivateIntent>(_press);

  @override
  Widget build(BuildContext context) {
    final enabled = _enabled;
    final presses = _presses;
    final current = states;
    final cursor =
        widget.mouseCursor ??
        (presses && enabled ? SystemMouseCursors.click : MouseCursor.defer);
    // The same face wherever it stands: what is in it keeps its state as a name
    // for screen readers, a hint or a key handler comes or goes round it.
    Widget face = KeyedSubtree(
      key: _face,
      child: widget.builder(context, current, widget.child),
    );
    if (widget.minimumSize != Size.zero) {
      face = ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: widget.minimumSize.width,
          minHeight: widget.minimumSize.height,
        ),
        child: Center(widthFactor: 1, heightFactor: 1, child: face),
      );
    }
    final tab = _tab;
    final place = tab?.label(context);
    // What a Mac leaves out is in the name there, after what the face says: that
    // a box is mixed, and the value of what is no button or link.
    final unsaid = [
      if (losesValues)
        if (_role
            case RawButtonRole.none ||
                RawButtonRole.checkbox ||
                RawButtonRole.radio ||
                RawButtonRole.toggleSwitch) ...[
          ?widget.semanticValue,
          if (widget.mixed) RawWidgetsLocalizations.of(context).mixedLabel,
        ],
    ];
    if (widget.excludeSemantics) {
      face = ExcludeSemantics(child: face);
    } else if (widget.semanticLabel != null ||
        widget.semanticValue != null ||
        unsaid.isNotEmpty ||
        place != null) {
      face = _FaceSemantics(
        label: widget.semanticLabel,
        value: widget.semanticValue,
        after: unsaid.isEmpty ? place : unsaid.join('\n'),
        child: widget.mergeSemantics ? FaceScope(child: face) : face,
      );
    }
    // A button in this one is no destination.
    if (tab != null) face = NavigationTab(details: null, child: face);
    final opener = context.dependOnInheritedWidgetOfExactType<RawOpener>();
    if (opener != null) face = RawOpener(isOpen: null, child: face);
    final reach = _reach = widget.reach ?? RawPressReach.of(context);
    // Disabled, it takes no press, as an InkWell with no onTap takes none.
    final taps = widget.onPressed != null && enabled;
    final expanded =
        widget.expanded ??
        (taps ? RawOpener.maybeOf(context, onPressed: widget.onPressed) : null);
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
        ActivateIntent: _onKey,
        ButtonActivateIntent: _onButtonKey,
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
    final controlInside = ControlInside.maybeOf(context);
    final merges =
        !widget.excludeSemantics &&
        widget.mergeSemantics &&
        controlInside != true;
    // A tab says whether it is the chosen one. A button that looks selected
    // while what it opens is open says that it is open, and not both.
    final selected =
        role == RawButtonRole.button &&
            widget.expanded == null &&
            expanded != null &&
            widget.semanticSelected == expanded
        ? null
        : widget.semanticSelected ??
              tab?.selected ??
              (role == RawButtonRole.tab ? widget.selected : null);
    // A role given says off when unchecked; the old flags pass the flag as
    // given, as before the role.
    final checked =
        role == RawButtonRole.checkbox || role == RawButtonRole.radio
        ? (widget.role == RawButtonRole.button
              ? widget.checked
              : widget.checked ?? false)
        : null;
    final toggled = role == RawButtonRole.toggleSwitch
        ? (widget.role == RawButtonRole.button
              ? widget.toggled
              : widget.checked ?? false)
        : null;
    // In a menu in a browser: an item of it, checked or not where it is one of
    // these. The chosen one of a list is one of several.
    final itemChecked = checked ?? toggled ?? selected;
    final item = role == RawButtonRole.none || role == RawButtonRole.tab
        ? null
        : RawMenuSemantics.itemRoleOf(
            context,
            checked: itemChecked,
            isRadio:
                role == RawButtonRole.radio ||
                checked == null && toggled == null,
          );
    node = Semantics(
      // Merging, the MergeSemantics below makes the button's one node: a node
      // of its own inside it would be a second one, merged in, that never
      // takes the hidden flag of a button scrolled out of a list.
      container: !merges,
      label: widget.excludeSemantics && (place != null || unsaid.isNotEmpty)
          ? [?widget.semanticLabel, ...unsaid, ?place].join('\n')
          : widget.semanticLabel,
      value: unsaid.isEmpty ? widget.semanticValue : null,
      hint: widget.semanticHint,
      button:
          item == null &&
              (role == RawButtonRole.button ||
                  // A Mac, Windows and Linux know no such roles: there it is a
                  // text that can't be pressed, unless it is a button too.
                  RawDesktopSemantics.isHere &&
                      (role == RawButtonRole.tab ||
                          role == RawButtonRole.menuItem))
          ? true
          : null,
      link: item == null && role == RawButtonRole.link ? true : null,
      role:
          item ??
          switch (role) {
            RawButtonRole.tab => SemanticsRole.tab,
            RawButtonRole.menuItem => SemanticsRole.menuItem,
            _ => null,
          },
      selected: item == null ? selected : null,
      checked: item == null ? checked : itemChecked,
      mixed: role == RawButtonRole.checkbox && widget.mixed ? true : null,
      toggled: item == null ? toggled : null,
      expanded: expanded,
      // TalkBack says whether it is open only where it can also change that.
      onExpand: taps && expanded == false ? _press : null,
      onCollapse: taps && expanded == true ? _press : null,
      inMutuallyExclusiveGroup: item == null && role == RawButtonRole.radio
          ? true
          : null,
      enabled: enabled,
      validationResult: widget.isError
          ? SemanticsValidationResult.invalid
          : SemanticsValidationResult.none,
      onTap: !enabled
          ? null
          : widget.onPressed != null
          ? _press
          // What has no role and nothing to press is no control that waits.
          : role == RawButtonRole.none
          ? null
          : _wait,
      onLongPress: presses && enabled ? widget.onLongPress : null,
      // A button that is a swipe row's whole content offers the row's
      // actions on its own node, and one that fills a RawControlActions those.
      child: RowActionsScope.isIn(context)
          ? RowActionsTarget(longPress: widget.onLongPress == null, child: node)
          : node,
    );
    if (controlInside != null) {
      node = MergeSemanticsWhen(isMerging: merges, child: node);
    } else if (merges) {
      node = MergeSemantics(child: node);
    }
    if (widget.excludeSemantics || widget.mergeSemantics) {
      // A short word in a line takes the taps beside it.
      final targets = RawTapTargets.of(context);
      final width = targets.reachOn();
      if (width > targets.sizeOn().width) {
        node = LineTarget(width: width, child: node);
      }
    }
    return ChatRetryScope.mark(node, sends: resends);
  }
}

// A label or value explicitly supplied by the button already names that text.
// Keep other content, such as a subtitle that changes independently.
class _FaceSemantics extends SingleChildRenderObjectWidget {
  const _FaceSemantics({
    required this.label,
    required this.value,
    this.after,
    required super.child,
  });
  final String? label;
  final String? value;
  // Said after everything in the button.
  final String? after;

  @override
  _RenderFaceSemantics createRenderObject(BuildContext context) =>
      _RenderFaceSemantics(
          label: label,
          value: value,
          locale: Localizations.maybeLocaleOf(context),
        )
        ..after = after
        ..afterDirection = Directionality.maybeOf(context);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderFaceSemantics renderObject,
  ) {
    renderObject
      ..label = label
      ..value = value
      ..after = after
      ..afterDirection = Directionality.maybeOf(context)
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

  String? get after => _after;
  String? _after;
  set after(String? value) {
    if (_after == value) return;
    _after = value;
    markNeedsSemanticsUpdate();
  }

  // The direction of [after].
  TextDirection? get afterDirection => _afterDirection;
  TextDirection? _afterDirection;
  set afterDirection(TextDirection? value) {
    if (_afterDirection == value) return;
    _afterDirection = value;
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
    if (after case final after?) {
      result.markAsMergeUp(
        SemanticsConfiguration()
          ..label = after
          ..textDirection = afterDirection,
      );
    }
    return result.build();
  }
}
