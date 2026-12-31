import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart' show SemanticsValidationResult;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../chrome_metrics.dart';
import '../../parts/face.dart';
import '../../parts/field_frame.dart';
import '../../parts/pointer_wash.dart';
import '../../theme.dart';

/// What a [LedgerPressable] is for a screen reader.
enum LedgerPressRole {
  /// A button.
  button,

  /// A link, which opens something.
  link,
}

/// Makes a widget of your own a button that behaves like Ledger's: with a
/// mouse, a finger, the keyboard and a screen reader.
///
/// Ledger's own components have it already. Give it a [semanticLabel] when
/// [child] doesn't say what it does.
class LedgerPressable extends StatelessWidget {
  /// A button that shows [child].
  const LedgerPressable({
    required this.onTap,
    required this.child,
    this.semanticLabel,
    this.value,
    this.hint,
    this.role = LedgerPressRole.button,
    this.selected,
    this.toggled,
    this.checked,
    this.mixed = false,
    this.inMutuallyExclusiveGroup = false,
    this.expanded,
    this.isError = false,
    this.borderRadius = BorderRadius.zero,
    this.ringInsets = EdgeInsets.zero,
    this.rulesFocus = true,
    this.excludeChild = true,
    this.pressedOpacity = 1,
    this.focusNode,
    this.autofocus = false,
    this.onLongPress,
    super.key,
  }) : assert(pressedOpacity >= 0 && pressedOpacity <= 1);

  /// Called when pressed; null disables it.
  final VoidCallback? onTap;

  /// Called on a long press.
  final VoidCallback? onLongPress;

  /// What it shows.
  final Widget child;

  /// The name for a screen reader; null reads what [child] says.
  final String? semanticLabel;

  /// The value a screen reader reads after the name.
  final String? value;

  /// What a screen reader adds about what a press does.
  final String? hint;

  /// What it is for a screen reader.
  final LedgerPressRole role;

  /// Whether it is selected; null when it can't be.
  final bool? selected;

  /// Whether a switch is on; null when it isn't one.
  final bool? toggled;

  /// Whether a checkbox or a radio button is checked; null when it isn't one.
  final bool? checked;

  /// Whether a checkbox is partly checked.
  final bool mixed;

  /// Whether it is one of a group of which only one can be chosen.
  final bool inMutuallyExclusiveGroup;

  /// Whether what it opens is open; null when it opens nothing.
  final bool? expanded;

  /// Whether its value is wrong.
  final bool isError;

  /// The corners of [child], for what shows a press and the focus.
  final BorderRadiusGeometry borderRadius;

  /// How far inside [child] its background is.
  final EdgeInsetsGeometry ringInsets;

  /// Whether the focus is shown as two lines below it. If false, show it
  /// yourself by [LedgerPressStates].
  final bool rulesFocus;

  /// Whether a screen reader reads only the [semanticLabel] and not [child].
  final bool excludeChild;

  /// The opacity while it is pressed; at 1 its colours get darker instead.
  final double pressedOpacity;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// {@macro ledger.autofocus}
  final bool autofocus;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ObjectFlagProperty<VoidCallback>.has('onTap', onTap))
      ..add(ObjectFlagProperty<VoidCallback>.has('onLongPress', onLongPress))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(StringProperty('value', value, defaultValue: null))
      ..add(StringProperty('hint', hint, defaultValue: null))
      ..add(EnumProperty<LedgerPressRole>('role', role))
      ..add(DiagnosticsProperty<bool>('selected', selected, defaultValue: null))
      ..add(DiagnosticsProperty<bool>('toggled', toggled, defaultValue: null))
      ..add(DiagnosticsProperty<bool>('checked', checked, defaultValue: null))
      ..add(FlagProperty('mixed', value: mixed, ifTrue: 'mixed'))
      ..add(
        FlagProperty(
          'inMutuallyExclusiveGroup',
          value: inMutuallyExclusiveGroup,
          ifTrue: 'inMutuallyExclusiveGroup',
        ),
      )
      ..add(DiagnosticsProperty<bool>('expanded', expanded, defaultValue: null))
      ..add(FlagProperty('isError', value: isError, ifTrue: 'isError'))
      ..add(
        DiagnosticsProperty<BorderRadiusGeometry>(
          'borderRadius',
          borderRadius,
          defaultValue: BorderRadius.zero,
        ),
      )
      ..add(DiagnosticsProperty<EdgeInsetsGeometry>('ringInsets', ringInsets))
      ..add(
        FlagProperty(
          'rulesFocus',
          value: rulesFocus,
          ifFalse: 'face writes focus',
        ),
      )
      ..add(
        FlagProperty(
          'excludeChild',
          value: excludeChild,
          ifTrue: 'excludeChild',
        ),
      )
      ..add(DoubleProperty('pressedOpacity', pressedOpacity))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'));
  }

  // What a screen reader hears it as: a link, a switch, one of a group, a
  // checkbox, else a button ([role] none: nothing of its own).
  RawButtonRole get _buttonRole {
    if (role == LedgerPressRole.link) return RawButtonRole.link;
    if (toggled != null) return RawButtonRole.toggleSwitch;
    if (inMutuallyExclusiveGroup) return RawButtonRole.radio;
    if (checked != null || mixed) return RawButtonRole.checkbox;
    return role == LedgerPressRole.button
        ? RawButtonRole.button
        : RawButtonRole.none;
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    return RawButton(
      onPressed: onTap,
      onLongPress: onLongPress,
      focusNode: focusNode,
      autofocus: autofocus,
      selected: selected ?? toggled ?? checked ?? false,
      isError: isError,
      semanticLabel: semanticLabel,
      semanticValue: value,
      semanticHint: hint,
      role: _buttonRole,
      semanticSelected: selected,
      checked: toggled ?? checked,
      mixed: _buttonRole == RawButtonRole.checkbox && mixed,
      expanded: expanded,
      excludeSemantics: excludeChild && semanticLabel != null,
      child: child,
      builder: (context, states, child) => _dress(
        context,
        t,
        states,
        child!,
        borderRadius: borderRadius,
        ringInsets: ringInsets,
        rulesFocus: rulesFocus,
        pressedOpacity: pressedOpacity,
        focusNode: focusNode,
      ),
    );
  }
}

// A pressable's dress in [states]: the impression (or [pressedOpacity]) of a
// press, the double rule of the keyboard's focus, and the states for the
// face under it ([LedgerPressStates]).
Widget _dress(
  BuildContext context,
  LedgerThemeData t,
  Set<WidgetState> states,
  Widget child, {
  required BorderRadiusGeometry borderRadius,
  required EdgeInsetsGeometry ringInsets,
  required bool rulesFocus,
  required double pressedOpacity,
  required FocusNode? focusNode,
  bool impressed = true,
}) {
  // One tree in every state, so a press or a focus never rebuilds the face
  // from scratch.
  final pressed = states.contains(WidgetState.pressed);
  // An option that writes focus in its own words (a rule across an open list
  // would read as a break between options) takes the pointer's impression
  // under the keys too, so the row the keys are on reads across its width.
  final marked =
      !rulesFocus &&
      states.contains(WidgetState.focused) &&
      !states.contains(WidgetState.disabled);
  final face = LedgerPressStates(states: states, child: child);
  // A button answers the pointer in its own fill: no impression over that.
  final pointed =
      !LedgerOwnPointerAnswer.of(context) &&
      states.contains(WidgetState.hovered) &&
      !states.contains(WidgetState.disabled);
  return LedgerFocusRing(
    borderRadius: borderRadius,
    insets: ringInsets,
    color: t.textPrimary,
    shown:
        rulesFocus &&
        states.contains(WidgetState.focused) &&
        !LedgerFieldRuled.rules(context, focusNode),
    child: pressedOpacity < 1
        // A surface that fades under a press takes the pointer's wash on its
        // paper alone.
        ? LedgerPointerWash(
            states: pointed ? states : const {},
            borderRadius: borderRadius,
            child: LedgerEase(
              value: pressed ? pressedOpacity : 1,
              builder: (context, o, face) => Opacity(opacity: o, child: face),
              child: face,
            ),
          )
        // Under a pointer the surface takes a lighter impression than a
        // press's, its marks and its paper together: wherever a press
        // shows, the pointer shows first.
        : LedgerEase(
            // A press goes its own depth past where the pointer left the
            // surface, so it shows over the hover as it does on its own.
            value: !impressed
                ? 0
                : pressed
                ? LedgerImpression.pressed +
                      (pointed ? LedgerPointerWash.depth : 0)
                : pointed || marked
                ? LedgerPointerWash.depth
                : 0,
            builder: (context, depth, face) => LedgerImpression(
              color: t.textPrimary,
              depth: depth,
              borderRadius: borderRadius.resolve(Directionality.of(context)),
              child: face,
            ),
            child: face,
          ),
  );
}

/// Makes a widget of your own a radio button that behaves like Ledger's.
class LedgerRadioPress<T> extends StatefulWidget {
  /// A radio button for [value] that shows [child].
  const LedgerRadioPress({
    required this.value,
    required this.enabled,
    required this.child,
    this.registry,
    this.toggleable = false,
    this.semanticLabel,
    this.borderRadius = BorderRadius.zero,
    this.ringInsets = EdgeInsets.zero,
    this.impressed = true,
    this.focusNode,
    this.autofocus = false,
    this.isError = false,
    super.key,
  });

  /// The value it stands for.
  final T value;

  /// Whether the choice is wrong.
  final bool isError;

  /// Whether it can be chosen.
  final bool enabled;

  /// What it shows.
  final Widget child;

  /// The group it belongs to; null takes the [RadioGroup] above it.
  final RadioGroupRegistry<T>? registry;

  /// Whether pressing the chosen one clears the choice.
  final bool toggleable;

  /// The name for a screen reader; null reads what [child] says.
  final String? semanticLabel;

  /// As [LedgerPressable.borderRadius].
  final BorderRadiusGeometry borderRadius;

  /// As [LedgerPressable.ringInsets].
  final EdgeInsetsGeometry ringInsets;

  /// Whether a press and a mouse are shown on it. If false, show them yourself
  /// by [LedgerPressStates].
  final bool impressed;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// {@macro ledger.autofocus}
  final bool autofocus;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<T>('value', value))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'))
      ..add(
        DiagnosticsProperty<RadioGroupRegistry<T>>(
          'registry',
          registry,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('toggleable', value: toggleable, ifTrue: 'toggleable'))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<BorderRadiusGeometry>(
          'borderRadius',
          borderRadius,
          defaultValue: BorderRadius.zero,
        ),
      )
      ..add(DiagnosticsProperty<EdgeInsetsGeometry>('ringInsets', ringInsets))
      ..add(
        FlagProperty(
          'impressed',
          value: impressed,
          ifFalse: 'impressed: false',
        ),
      )
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(FlagProperty('isError', value: isError, ifTrue: 'isError'));
  }

  @override
  State<LedgerRadioPress<T>> createState() => _LedgerRadioPressState<T>();
}

class _LedgerRadioPressState<T> extends State<LedgerRadioPress<T>> {
  FocusNode? _own;

  FocusNode get _node =>
      widget.focusNode ?? (_own ??= FocusNode(debugLabel: 'LedgerRadio'));

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final node = _node;
    final label = widget.semanticLabel;
    return MergeSemantics(
      child: RawRadioButton<T>(
        value: widget.value,
        toggleable: widget.toggleable,
        focusNode: node,
        autofocus: widget.autofocus,
        groupRegistry: widget.registry ?? RadioGroup.maybeOf<T>(context),
        enabled: widget.enabled,
        builder: (context, radio, radioStates) {
          // All of its box takes a press, its gaps too: RawRadio's detector
          // finds only what the face paints.
          final face = Listener(
            behavior: HitTestBehavior.opaque,
            child: _dress(
              context,
              t,
              // The radio's states, and pressed while a press is down on it.
              {
                ...radioStates,
                if (radio.downPosition != null) WidgetState.pressed,
              },
              widget.child,
              borderRadius: widget.borderRadius,
              ringInsets: widget.ringInsets,
              impressed: widget.impressed,
              rulesFocus: true,
              pressedOpacity: 1,
              focusNode: node,
            ),
          );
          final named = label == null
              ? face
              : Semantics(
                  label: label,
                  child: ExcludeSemantics(child: face),
                );
          // A wrong choice is heard as invalid, on the radio's own node.
          return widget.isError
              ? Semantics(
                  validationResult: SemanticsValidationResult.invalid,
                  child: named,
                )
              : named;
        },
      ),
    );
  }
}

/// The states of the [LedgerPressable] around a widget, such as pressed.
class LedgerPressStates extends InheritedWidget {
  /// Gives [states] to [child].
  const LedgerPressStates({
    required this.states,
    required super.child,
    super.key,
  });

  /// The states.
  final Set<WidgetState> states;

  /// The states at [context]; none without a [LedgerPressable].
  static Set<WidgetState> of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<LedgerPressStates>()?.states ??
      const {};

  /// Whether it is pressed or a mouse is over it.
  static bool isHot(BuildContext context) {
    final states = of(context);
    return states.contains(WidgetState.hovered) ||
        states.contains(WidgetState.pressed);
  }

  @override
  bool updateShouldNotify(LedgerPressStates oldWidget) =>
      !setEquals(oldWidget.states, states);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IterableProperty<Object?>('states', states));
  }
}

/// The two lines below what has the focus.
class LedgerFocusRing extends StatelessWidget {
  /// Two lines below [child].
  const LedgerFocusRing({
    required this.borderRadius,
    required this.color,
    required this.child,
    this.insets = EdgeInsets.zero,
    this.shown = true,
    super.key,
  });

  /// The corners of [child].
  final BorderRadiusGeometry borderRadius;

  /// The colour of the lines.
  final Color color;

  /// How far inside [child] its background is.
  final EdgeInsetsGeometry insets;

  /// What has the focus.
  final Widget child;

  /// Whether the lines are shown.
  final bool shown;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<BorderRadiusGeometry>('borderRadius', borderRadius),
      )
      ..add(ColorProperty('color', color))
      ..add(DiagnosticsProperty<EdgeInsetsGeometry>('insets', insets))
      ..add(FlagProperty('shown', value: shown, ifTrue: 'shown'));
  }

  @override
  Widget build(BuildContext context) {
    const gap = LedgerChromeMetrics.focusGap;
    const line = LedgerChromeMetrics.focusRing;
    const under = 2 * gap;
    final direction = Directionality.of(context);
    final rtl = direction == TextDirection.rtl;
    final at = insets.resolve(direction);
    final corners = borderRadius.resolve(direction);
    final foot = math.max(corners.bottomLeft.x, corners.bottomRight.x);
    return LedgerEase(
      value: shown ? 1 : 0,
      duration: LedgerTheme.of(context).motion.baseDuration,
      builder: (context, drawn, child) => Stack(
        fit: StackFit.passthrough,
        clipBehavior: Clip.none,
        children: [
          child!,
          if (drawn > 0)
            Positioned(
              left: at.left,
              right: at.right,
              bottom: at.bottom - under - (2 * line + gap),
              height: 2 * line + gap,
              child: IgnorePointer(
                child: CustomPaint(
                  painter: _DoubleRule(color, foot, drawn, rtl: rtl),
                ),
              ),
            ),
        ],
      ),
      child: child,
    );
  }
}

/// Paints the two lines.
class _DoubleRule extends CustomPainter {
  const _DoubleRule(this.color, this.radius, this.drawn, {required this.rtl});

  final Color color;
  final double radius;
  final double drawn;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    const line = LedgerChromeMetrics.focusRing;
    final run = size.width - math.min(radius, size.width / 4);
    final start = (size.width - run) / 2;
    final ink = run * drawn.clamp(0.0, 1.0);
    final left = rtl ? start + run - ink : start;
    final paint = Paint()..color = color;
    canvas
      ..drawRect(Rect.fromLTWH(left, 0, ink, line), paint)
      ..drawRect(Rect.fromLTWH(left, size.height - line, ink, line), paint);
  }

  @override
  bool shouldRepaint(_DoubleRule old) =>
      old.color != color ||
      old.radius != radius ||
      old.drawn != drawn ||
      old.rtl != rtl;
}
