import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../chrome_metrics.dart';
import '../../parts/one_choice.dart';
import '../../theme.dart';

/// What a [Fluent2Pressable] is to assistive technology.
enum Fluent2PressRole {
  /// It does something.
  button,

  /// It goes somewhere.
  link,
}

/// The step of Fluent's colour aliases a surface is drawn in: at rest, under
/// the pointer, pressed, or disabled, as Fluent's `Hover`, `Pressed` and
/// `Disabled` aliases step. Read from a press's states with
/// [Fluent2PressStates.press].
enum Fluent2Press {
  /// Neither under the pointer nor pressed.
  rest,

  /// Under the pointer.
  hover,

  /// Under a press.
  pressed,

  /// Taking no presses.
  disabled;

  /// The colour of [rest], [hover] or [pressed] by this state; [disabled]
  /// when given, else [rest].
  Color pick(Color rest, Color hover, Color pressed, [Color? disabled]) =>
      switch (this) {
        Fluent2Press.rest => rest,
        Fluent2Press.hover => hover,
        Fluent2Press.pressed => pressed,
        Fluent2Press.disabled => disabled ?? rest,
      };
}

/// A press's states read by name, for a surface that draws its own:
/// `states.hovered`, `states.pressed`, and [press] for Fluent's colour step.
extension Fluent2PressStates on Set<WidgetState> {
  /// Under the pointer.
  bool get hovered => contains(WidgetState.hovered);

  /// Holding the keyboard's focus (only while the keyboard moved it).
  bool get focused => contains(WidgetState.focused);

  /// Under a press.
  bool get pressed => contains(WidgetState.pressed);

  /// Taking presses: not disabled.
  bool get enabled => !contains(WidgetState.disabled);

  /// Chosen, ticked, or on.
  bool get selected => contains(WidgetState.selected);

  /// Holding something wrong.
  bool get error => contains(WidgetState.error);

  /// The step of Fluent's colour aliases these states draw: disabled first,
  /// then pressed, then hover, else rest.
  Fluent2Press get press => contains(WidgetState.disabled)
      ? Fluent2Press.disabled
      : pressed
      ? Fluent2Press.pressed
      : hovered
      ? Fluent2Press.hover
      : Fluent2Press.rest;
}

/// Makes a surface a Fluent 2 control. Every control in this library stands on
/// it; place one yourself only to make a row or a tile you composed one tap
/// target.
///
/// It stands on the shared `RawButton`: a tap and a long press,
/// Enter and Space through the app's shortcuts, the pointer's hover and
/// click cursor, keyboard focus, and one semantics node with the control's
/// role and state ([role], [selected], [toggled], [checked], [mixed],
/// [inGroup], [expanded]). [builder] gets the press's `Set<WidgetState>`;
/// [Fluent2PressStates.press] turns it into Fluent's rest, hover, pressed
/// and disabled colour step. While the keyboard holds focus it draws
/// Fluent's focus indicator over the surface: a 2 stroke of `strokeFocus2` on
/// the surface's edge and a 1 stroke of `strokeFocus1` inside it, [radius]
/// round (the theme's [Fluent2ThemeData.radiusMedium] unless given),
/// [ringInsets] in from the box.
///
/// A null [onPressed] (and no [onLongPress]) makes it disabled: the surface is
/// drawn disabled, the node is announced as disabled, and nothing answers a
/// tap or a key. [semanticLabel] is the spoken name; it replaces what the surface says
/// when [excludeChild] is true.
///
/// ```dart
/// Fluent2Pressable(onPressed: open, semanticLabel: 'Open file', builder: (context, states) => ColoredBox(color: states.press.pick(rest, hover, pressed), child: row))
/// ```
class Fluent2Pressable extends StatelessWidget {
  /// A control drawn by [builder], or [child] in every state.
  const Fluent2Pressable({
    super.key,
    required this.onPressed,
    this.child,
    this.builder,
    this.semanticLabel,
    this.value,
    this.hint,
    this.role = Fluent2PressRole.button,
    this.selected,
    this.toggled,
    this.checked,
    this.mixed = false,
    this.inGroup = false,
    this.expanded,
    this.isError = false,
    this.radius,
    this.shape,
    this.ringInsets = EdgeInsets.zero,
    this.ring = true,
    this.excludeChild = true,
    this.semantics = true,
    this.focusNode,
    this.autofocus = false,
    this.onLongPress,
    this.keys,
    this.mouseCursor,
    this.statesController,
    this.padded = true,
    AlignmentGeometry? childAlignment,
    @Deprecated(
      'Use childAlignment. This was deprecated in fluent2_design_ui 4.1.0.',
    )
    AlignmentGeometry? faceAlignment,
    this.mergeSemantics = true,
  }) : childAlignment =
           childAlignment ?? faceAlignment ?? AlignmentDirectional.center,
       assert(
         (child == null) != (builder == null),
         'a pressable draws a child or a builder, one of the two',
       );

  /// What a press does; null (with no [onLongPress]) makes it disabled.
  final VoidCallback? onPressed;

  /// The surface, drawn the same in every state.
  final Widget? child;

  /// The surface, drawn for the press's states.
  final Widget Function(BuildContext context, Set<WidgetState> states)? builder;

  /// The spoken name; null leaves the surface's own words.
  final String? semanticLabel;

  /// The spoken value after the name.
  final String? value;

  /// The spoken hint after the value.
  final String? hint;

  /// A button (the default) or a link.
  final Fluent2PressRole role;

  /// Set for one option of a set (a tab, a chip): chosen or not.
  final bool? selected;

  /// Set for an on/off control (a switch, a toggle button): on or off.
  final bool? toggled;

  /// Set for a checkbox or a radio: ticked or not.
  final bool? checked;

  /// A checkbox partly ticked.
  final bool mixed;

  /// One of a set where only one is chosen: a radio.
  final bool inGroup;

  /// Set for a disclosure: open or not.
  final bool? expanded;

  /// What it holds is wrong: the surface gets [WidgetState.error].
  final bool isError;

  /// The corner radius of the focus ring; null is the theme's
  /// [Fluent2ThemeData.radiusMedium], a control's corner.
  final double? radius;

  /// The focus ring's outline for the press's states, when the surface is a
  /// styled shape; null (or null for the states) rounds it [radius].
  final WidgetStateProperty<OutlinedBorder?>? shape;

  /// How far inside the box the ringed surface stands.
  final EdgeInsetsGeometry ringInsets;

  /// False when the surface draws its own focus ring from `states.focused`.
  final bool ring;

  /// Whether the surface's own semantics are replaced by [semanticLabel].
  final bool excludeChild;

  /// False when the control around it says what it is: the press then adds
  /// no words, role or state of its own.
  final bool semantics;

  /// Its focus node, when the caller moves focus itself.
  final FocusNode? focusNode;

  /// Whether it takes focus when it first shows.
  final bool autofocus;

  /// What a long press does (a row's context menu on a phone).
  final VoidCallback? onLongPress;

  /// More keys while it holds focus, beside Enter and Space (arrows on a
  /// radio group).
  final Map<LogicalKeyboardKey, VoidCallback>? keys;

  /// The pointer over it. Null: a click where it presses.
  final MouseCursor? mouseCursor;

  /// The states, when the caller watches or drives them.
  final WidgetStatesController? statesController;

  /// Whether, where a touch reaches it ([Fluent2Layout.padded]), the press
  /// stands at least the minimum touch target square (Fluent's 24 unless an app raises
  /// it), as Material's padded tap target stands its 48: the
  /// surface keeps its size, centred, the space round it takes the touch, and
  /// the press's semantics node is the whole target. False where the
  /// control around it holds the target.
  final bool padded;

  /// Where the surface stands in its padded target: centred, or, for two
  /// presses joined as one control (a tag and its dismiss), each against
  /// the other so no gap opens between them.
  final AlignmentGeometry childAlignment;

  /// The same as [childAlignment].
  @Deprecated(
    'Use childAlignment. This was deprecated in fluent2_design_ui 4.1.0.',
  )
  AlignmentGeometry get faceAlignment => childAlignment;

  /// Whether every node inside comes to the press's one node, as a
  /// button's should. False keeps the press a container that merges no node
  /// into it: the surface's words still name it, and a control inside (a row's
  /// trailing button, a card's) keeps a node of its own that a screen reader
  /// reaches apart.
  final bool mergeSemantics;

  bool get _live => onPressed != null || onLongPress != null;

  KeyEventResult _key(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final action = keys?[event.logicalKey];
    if (!_live || action == null) return KeyEventResult.ignored;
    action();
    return KeyEventResult.handled;
  }

  // What a screen reader hears it as ([semantics] false: nothing): a link, a
  // switch, one of a group, a checkbox, else a button.
  RawButtonRole _buttonRole(bool oneChoice) {
    if (!semantics) return RawButtonRole.none;
    if (role == Fluent2PressRole.link) return RawButtonRole.link;
    if (toggled != null) return RawButtonRole.toggleSwitch;
    if (inGroup || oneChoice) return RawButtonRole.radio;
    if (checked != null || mixed) return RawButtonRole.checkbox;
    return role == Fluent2PressRole.button
        ? RawButtonRole.button
        : RawButtonRole.none;
  }

  @override
  Widget build(BuildContext context) {
    final on = (selected ?? false) || (checked ?? false) || (toggled ?? false);
    // One choice of a set (a segment, a tag of a one-choice group) is a radio,
    // checked or not, as ui_core's RawSegmentedButton announces a segment.
    final oneChoice = selected != null && Fluent2OneChoice.of(context);
    final buttonRole = _buttonRole(oneChoice);
    final drawn = builder;
    final face = child;
    return RawButton(
      onPressed: onPressed,
      onLongPress: onLongPress,
      selected: on,
      isError: isError,
      statesController: statesController,
      focusNode: focusNode,
      autofocus: autofocus,
      mouseCursor: mouseCursor,
      onKeyEvent: keys == null || keys!.isEmpty ? null : _key,
      semanticLabel: semantics ? semanticLabel : null,
      semanticValue: semantics ? value : null,
      semanticHint: semantics ? hint : null,
      role: buttonRole,
      semanticSelected: semantics && !oneChoice ? selected : null,
      checked: semantics ? toggled ?? (oneChoice ? selected : checked) : null,
      mixed: buttonRole == RawButtonRole.checkbox && mixed,
      expanded: semantics ? expanded : null,
      excludeSemantics: !semantics || (excludeChild && semanticLabel != null),
      mergeSemantics: mergeSemantics,
      // Fluent's controls answer a press with their own face, not a click.
      enableFeedback: false,
      builder: (context, states, _) => Fluent2PressTarget(
        states: states,
        radius: radius,
        shape: shape,
        ringInsets: ringInsets,
        ring: ring,
        padded: padded,
        childAlignment: childAlignment,
        child: drawn != null ? drawn(context, states) : face!,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ObjectFlagProperty<VoidCallback?>.has('onPressed', onPressed))
      ..add(
        ObjectFlagProperty<
          Widget Function(BuildContext context, Set<WidgetState> states)?
        >.has('builder', builder),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(StringProperty('value', value, defaultValue: null))
      ..add(StringProperty('hint', hint, defaultValue: null))
      ..add(
        EnumProperty<Fluent2PressRole>(
          'role',
          role,
          defaultValue: Fluent2PressRole.button,
        ),
      )
      ..add(DiagnosticsProperty<bool>('selected', selected, defaultValue: null))
      ..add(DiagnosticsProperty<bool>('toggled', toggled, defaultValue: null))
      ..add(DiagnosticsProperty<bool>('checked', checked, defaultValue: null))
      ..add(FlagProperty('mixed', value: mixed, ifTrue: 'mixed'))
      ..add(FlagProperty('inGroup', value: inGroup, ifTrue: 'inGroup'))
      ..add(DiagnosticsProperty<bool>('expanded', expanded, defaultValue: null))
      ..add(FlagProperty('isError', value: isError, ifTrue: 'isError'))
      ..add(DoubleProperty('radius', radius, defaultValue: null))
      ..add(
        DiagnosticsProperty<WidgetStateProperty<OutlinedBorder?>>(
          'shape',
          shape,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'ringInsets',
          ringInsets,
          defaultValue: EdgeInsets.zero,
        ),
      )
      ..add(FlagProperty('ring', value: ring, ifFalse: 'ring: false'))
      ..add(
        FlagProperty(
          'mergeSemantics',
          value: mergeSemantics,
          ifFalse: 'mergeSemantics: false',
        ),
      )
      ..add(
        FlagProperty(
          'excludeChild',
          value: excludeChild,
          ifFalse: 'excludeChild: false',
        ),
      )
      ..add(
        FlagProperty(
          'semantics',
          value: semantics,
          ifFalse: 'semantics: false',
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
      ..add(ObjectFlagProperty<VoidCallback?>.has('onLongPress', onLongPress))
      ..add(
        DiagnosticsProperty<Map<LogicalKeyboardKey, VoidCallback>>(
          'keys',
          keys,
          defaultValue: null,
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
        DiagnosticsProperty<WidgetStatesController>(
          'statesController',
          statesController,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('padded', value: padded, ifFalse: 'padded: false'))
      ..add(
        DiagnosticsProperty<AlignmentGeometry>(
          'childAlignment',
          childAlignment,
          defaultValue: AlignmentDirectional.center,
        ),
      );
  }
}

/// What a [Fluent2Pressable] draws round its surface in [states]: Fluent's
/// focus indicator while the keyboard holds it, and the tap target. A radio
/// standing on Flutter's `RawRadio` draws it too, so both look alike.
typedef Fluent2PressTarget = Fluent2PressFace;

/// The same as [Fluent2PressTarget], under its old name.
@Deprecated(
  'Use Fluent2PressTarget. This was deprecated in fluent2_design_ui 4.1.0.',
)
class Fluent2PressFace extends StatelessWidget {
  /// [child] ringed and padded for [states].
  const Fluent2PressFace({
    super.key,
    required this.states,
    required this.child,
    this.radius,
    this.shape,
    this.ringInsets = EdgeInsets.zero,
    this.ring = true,
    this.padded = true,
    AlignmentGeometry? childAlignment,
    @Deprecated(
      'Use childAlignment. This was deprecated in fluent2_design_ui 4.1.0.',
    )
    AlignmentGeometry? faceAlignment,
  }) : childAlignment =
           childAlignment ?? faceAlignment ?? AlignmentDirectional.center;

  /// The press's states: the ring shows while they hold
  /// [WidgetState.focused].
  final Set<WidgetState> states;

  /// The surface.
  final Widget child;

  /// See [Fluent2Pressable.radius].
  final double? radius;

  /// See [Fluent2Pressable.shape].
  final WidgetStateProperty<OutlinedBorder?>? shape;

  /// See [Fluent2Pressable.ringInsets].
  final EdgeInsetsGeometry ringInsets;

  /// See [Fluent2Pressable.ring].
  final bool ring;

  /// See [Fluent2Pressable.padded].
  final bool padded;

  /// See [Fluent2Pressable.childAlignment].
  final AlignmentGeometry childAlignment;

  /// The same as [childAlignment].
  @Deprecated(
    'Use childAlignment. This was deprecated in fluent2_design_ui 4.1.0.',
  )
  AlignmentGeometry get faceAlignment => childAlignment;

  @override
  Widget build(BuildContext context) {
    final ringAt = ringInsets.resolve(Directionality.maybeOf(context));
    final ringed = !ring || !states.focused
        ? child
        : Stack(
            fit: StackFit.passthrough,
            clipBehavior: Clip.none,
            children: [
              child,
              Positioned.fromRelativeRect(
                rect: RelativeRect.fromLTRB(
                  ringAt.left,
                  ringAt.top,
                  ringAt.right,
                  ringAt.bottom,
                ),
                child: IgnorePointer(
                  child: Fluent2FocusRing(
                    radius: radius,
                    shape: shape?.resolve(states),
                  ),
                ),
              ),
            ],
          );
    if (!padded || !Fluent2Layout.padded(context)) return ringed;
    // Centred, or a joined face against its partner (a split button's
    // halves, a tag's two parts): the target grows away from the join.
    return RawTapTargetPadding(
      minSize: Fluent2Layout.minTapTargetOf(context),
      alignment: childAlignment,
      child: ringed,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<WidgetState>('states', states))
      ..add(DoubleProperty('radius', radius, defaultValue: null))
      ..add(
        DiagnosticsProperty<WidgetStateProperty<OutlinedBorder?>>(
          'shape',
          shape,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'ringInsets',
          ringInsets,
          defaultValue: EdgeInsets.zero,
        ),
      )
      ..add(FlagProperty('ring', value: ring, ifFalse: 'ring: false'))
      ..add(FlagProperty('padded', value: padded, ifFalse: 'padded: false'))
      ..add(
        DiagnosticsProperty<AlignmentGeometry>(
          'childAlignment',
          childAlignment,
          defaultValue: AlignmentDirectional.center,
        ),
      );
  }
}

/// Fluent's focus indicator, filling its box: a 2 stroke of `strokeFocus2`
/// on the edge and a 1 stroke of `strokeFocus1` inside it, [radius] round
/// (or along [shape]). The two tones stand apart on any fill, so the ring reads on a
/// brand or a selected surface as on the page. A [Fluent2Pressable] draws it
/// while the keyboard holds focus; a control that draws its own ring (one
/// that takes text) places it the same way.
///
/// ```dart
/// Positioned.fill(child: Fluent2FocusRing())
/// ```
class Fluent2FocusRing extends StatelessWidget {
  /// A focus ring [radius] round, or along [shape].
  const Fluent2FocusRing({super.key, this.radius, this.shape});

  /// The ringed surface's corner radius; null is the theme's
  /// [Fluent2ThemeData.radiusMedium], a control's corner.
  final double? radius;

  /// The ringed surface's outline, when it is a styled shape; it wins over
  /// [radius].
  final OutlinedBorder? shape;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    final c = t.colors;
    final outer = Fluent2ChromeMetrics.focusOuter;
    final radius = this.radius ?? t.radiusMedium;
    final drawn = shape;
    if (drawn != null) {
      return DecoratedBox(
        decoration: ShapeDecoration(
          shape: drawn.copyWith(
            side: BorderSide(color: c.strokeFocus2, width: outer),
          ),
        ),
        child: Padding(
          padding: EdgeInsets.all(outer),
          child: DecoratedBox(
            decoration: ShapeDecoration(
              shape: drawn.copyWith(
                side: BorderSide(
                  color: c.strokeFocus1,
                  width: Fluent2ChromeMetrics.focusInner,
                ),
              ),
            ),
          ),
        ),
      );
    }
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: c.strokeFocus2, width: outer),
      ),
      child: Padding(
        padding: EdgeInsets.all(outer),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(
              (radius - outer).clamp(0, double.infinity),
            ),
            border: Border.all(
              color: c.strokeFocus1,
              width: Fluent2ChromeMetrics.focusInner,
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
      ..add(DoubleProperty('radius', radius, defaultValue: null))
      ..add(
        DiagnosticsProperty<OutlinedBorder>('shape', shape, defaultValue: null),
      );
  }
}
