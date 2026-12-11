import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../component_themes.dart';
import '../helpers/kit_paint.dart';
import '../helpers/press_feedback.dart';
import '../helpers/styled.dart';
import '../helpers/tap_band.dart';

/// Adds keyboard, pointer and screen reader support to a custom control.
///
/// Enter, Space and a tap invoke [onPressed]. Under the pointer the control
/// takes shadcn/ui's hover tint (the quiet fill under a bare or bordered
/// control, a filled one at 90%) and keeps the arrow cursor (a [link] shows
/// the hand); a pressed control takes a light overlay over that. Keyboard focus draws a 2 px outline using the theme’s accent.
/// [shape] or [radius] determines both outlines. Supply [backgroundColor] and
/// [foregroundColor] for a coloured control so the press keeps its label's
/// contrast.
///
/// Use [builder] to resolve the child's appearance for each [WidgetState].
/// Set [enabled] to false for an unavailable control: it dims, takes no
/// press or focus, and a screen reader hears it disabled. With [enabled]
/// true and [onPressed] null it is not a control at all: [child] stands as
/// it is, with no overlay, focus stop, tap target or button semantics, and
/// handles its own interactions.
///
/// The hit target is at least the minimum tap target in force
/// (`RawTapTargets.of(context).floorOn()`): 40 px for touch, 24 px for a
/// pointer.
/// [tapAlignment] places the painted control inside it. A larger control
/// can provide a shared target for its parts with [tapTarget] false.
///
/// [toggled] and [checked] announce the value on the control's own node,
/// which then reads as a switch, a checkbox or a radio, not as a button.
/// Use [focusable] false for a part of a composite focus stop, such as a
/// tab. [focusInside] places the outline within clipped surfaces. Supply
/// [focusNode] to move focus programmatically.
///
/// ```dart
/// MinimalPressable(onPressed: open, shape: t.shapes.medium, child: tile)
/// ```
class MinimalPressable extends StatefulWidget {
  /// Makes [child] pressable.
  const MinimalPressable({
    super.key,
    this.child,
    this.builder,
    this.onPressed,
    this.enabled = true,
    this.behavior = HitTestBehavior.opaque,
    this.radius,
    this.shape,
    this.style,
    this.semanticLabel,
    this.selected,
    this.toggled,
    this.checked,
    this.mixed = false,
    this.inMutuallyExclusiveGroup = false,
    this.link = false,
    this.focusable = true,
    this.focusInside,
    this.focusNode,
    this.autofocus = false,
    this.backgroundColor,
    this.foregroundColor,
    this.outset,
    this.tapTarget = true,
    this.tapAlignment,
    this.invalid = false,
  }) : assert(
         (child == null) != (builder == null),
         'a pressable takes a child or a builder, one of them',
       );

  /// What the control shows, whatever its state.
  final Widget? child;

  /// What the control shows for its states, in place of [child].
  final Widget Function(BuildContext context, Set<WidgetState> states)? builder;

  /// Its press. Null with [enabled] true leaves [child] as it is, not a
  /// control; to show a disabled control, set [enabled] to false.
  final VoidCallback? onPressed;

  /// Whether the control can receive input. A disabled control is dimmed
  /// and announces its unavailable state to screen readers.
  final bool enabled;

  /// How it takes hits on its empty parts.
  final HitTestBehavior behavior;

  /// The corner radius of the pressed overlay and the focus ring; null takes
  /// [shape], else the theme's `shapes.small`.
  final double? radius;

  /// The outline of the pressed overlay and the focus ring, any
  /// [OutlinedBorder]; wins over [radius].
  final OutlinedBorder? shape;

  /// The part's style, of which this reads two slots for the control's
  /// states: `overlay` (the overlay; the look's is the hover tint, and the
  /// text colour at 8% over it while pressed) and `shape` (wins over [shape]).
  /// It also reads `borderRadius`, `corners` and `tapTargetSize`.
  /// `side` doesn't apply: a press draws no border of its own (its ring is the
  /// theme's focus ring); the part it wraps draws the border.
  final MinimalStyle? style;

  /// What a screen reader announces, for a control whose child says nothing
  /// in words (an icon). A child with text announces that text.
  final String? semanticLabel;

  /// Whether this control is the current one of a set (a tab, a segment),
  /// or an on/off button that is on, announced on the control's own node;
  /// null for a control that is neither. It stays a button.
  final bool? selected;

  /// The on/off state of a switch, announced on the control's own node;
  /// null for a control that is not a switch.
  final bool? toggled;

  /// The checked state of a checkbox-like control, announced on the
  /// control's own node; null for a control that is not one.
  final bool? checked;

  /// Whether a checkbox-like control is mixed (some of what it stands for
  /// checked, not all), announced on the control's own node with [checked]
  /// false: a "Select all" over a part-checked set.
  final bool mixed;

  /// Whether [checked] is one choice of a set where one is chosen (a radio),
  /// announced on the control's own node: a screen reader says a radio
  /// button, not a checkbox.
  final bool inMutuallyExclusiveGroup;

  /// Announce a link rather than a button: words that go somewhere
  /// ([MinimalLink]), on the control's own node.
  final bool link;

  /// Whether the control is a keyboard focus stop of its own. False for a
  /// part of a larger stop — a segment of a track, a tab of a strip — which
  /// then announces no focus either.
  final bool focusable;

  /// Draw the focus ring inside the edge rather than outside it: a
  /// full-bleed or clipped surface's register. Null draws it inside for a
  /// surface given `radius: 0` (a full-bleed row) and outside otherwise.
  final bool? focusInside;

  /// The control's focus node, for a caller that moves focus to it; null
  /// keeps one of its own.
  final FocusNode? focusNode;

  /// {@macro minimal.autofocus}
  final bool autofocus;

  /// The control's own fill (a filled button's), which the press overlay
  /// lands on: the overlay deepens a light or mid fill and lifts a dark one
  /// ([minimalPressColor]). Null reads the page's background.
  final Color? backgroundColor;

  /// The colour of the text on [backgroundColor]. Null reads the page's text
  /// colour.
  final Color? foregroundColor;

  /// Whether the value the control holds is wrong (shadcn/ui's
  /// `aria-invalid`): a screen reader hears it as invalid, the builder's
  /// states hold [WidgetState.error] and the focus ring is drawn in the
  /// destructive colour. The part draws its own border in error.
  final bool invalid;

  /// Whether the control is laid out at least the minimum tap target
  /// ([RawTapTargetPadding]); false for a part whose larger control lays the
  /// target out round it.
  final bool tapTarget;

  /// Where the surface stands in its tap target, the target growing away from
  /// the edges it names (mirrored right to left):
  /// [AlignmentDirectional.centerStart] keeps a surface on its start keyline.
  /// Null: the part's own placement under a [MinimalTapAlignment], else
  /// centred.
  final AlignmentGeometry? tapAlignment;

  /// How far the pressed overlay and the keyboard ring reach past the child's
  /// box on each side, [shape] drawn on the grown box; the child's layout
  /// and hit area stay its own. A flush form row's words line up with the
  /// form's other labels at rest, and its feedback still stands clear of
  /// them. Null keeps the feedback on the box.
  final EdgeInsetsGeometry? outset;

  @override
  State<MinimalPressable> createState() => _MinimalPressableState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        ObjectFlagProperty<
          Widget Function(BuildContext context, Set<WidgetState> states)
        >.has('builder', builder),
      )
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'enabled: false'))
      ..add(
        EnumProperty<HitTestBehavior>(
          'behavior',
          behavior,
          defaultValue: HitTestBehavior.opaque,
        ),
      )
      ..add(DoubleProperty('radius', radius, defaultValue: null))
      ..add(
        DiagnosticsProperty<OutlinedBorder>('shape', shape, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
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
      ..add(FlagProperty('link', value: link, ifTrue: 'link'))
      ..add(
        FlagProperty(
          'focusable',
          value: focusable,
          ifFalse: 'focusable: false',
        ),
      )
      ..add(
        DiagnosticsProperty<bool>(
          'focusInside',
          focusInside,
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
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        ColorProperty('backgroundColor', backgroundColor, defaultValue: null),
      )
      ..add(
        ColorProperty('foregroundColor', foregroundColor, defaultValue: null),
      )
      ..add(
        FlagProperty(
          'tapTarget',
          value: tapTarget,
          ifFalse: 'tapTarget: false',
        ),
      )
      ..add(FlagProperty('invalid', value: invalid, ifTrue: 'invalid'))
      ..add(
        DiagnosticsProperty<AlignmentGeometry>(
          'tapAlignment',
          tapAlignment,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'outset',
          outset,
          defaultValue: null,
        ),
      );
  }
}

class _MinimalPressableState extends State<MinimalPressable> {
  // Focus shows as ui_core's parts show it: after a key, not after a
  // click (on the web, a click that focuses through semantics too).
  late final RawFocusShown _shown = RawFocusShown((shown) {
    if (mounted) setState(() => _focus = shown);
  });

  @override
  void dispose() {
    _shown.dispose();
    super.dispose();
  }

  bool _down = false;
  bool _hover = false;
  bool _focus = false;

  void _setDown(bool down) {
    if (_down != down) setState(() => _down = down);
  }

  @override
  Widget build(BuildContext context) {
    // Nothing wired and nothing disabled: not a control, so no wash, no
    // focus stop and no tap target.
    final enabled = widget.enabled && widget.onPressed != null;
    final states = minimalStates(
      enabled: enabled,
      pressed: enabled && _down,
      hovered: enabled && _hover,
      focused: enabled && _focus,
      selected:
          (widget.selected ?? false) ||
          (widget.toggled ?? false) ||
          (widget.checked ?? false) ||
          widget.mixed,
      error: widget.invalid,
    );
    final child = widget.child ?? widget.builder!(context, states);
    if (widget.enabled && widget.onPressed == null) return child;
    // The tap target is the outermost layer: laid out at the floor, so the
    // area a tap reaches is the box a screen reader outlines (the node
    // below spans it).
    final control = Semantics(
      container: true,
      // A switch, a checkbox or a radio is that control alone, as Flutter's
      // are; the rest are buttons, or links.
      button:
          !widget.link &&
              widget.checked == null &&
              widget.toggled == null &&
              !widget.inMutuallyExclusiveGroup
          ? true
          : null,
      link: widget.link,
      enabled: enabled,
      selected: widget.selected,
      toggled: widget.toggled,
      checked: widget.checked,
      mixed: widget.mixed ? true : null,
      inMutuallyExclusiveGroup: widget.inMutuallyExclusiveGroup ? true : null,
      validationResult: widget.invalid
          ? SemanticsValidationResult.invalid
          : SemanticsValidationResult.none,
      label: widget.semanticLabel,
      child: _interactionScope(
        FocusableActionDetector(
          focusNode: widget.focusNode,
          autofocus: widget.autofocus,
          enabled: enabled,
          includeFocusSemantics: widget.focusable,
          // The arrow, as shadcn/ui's buttons keep it; the hand is a
          // link's.
          mouseCursor: enabled && widget.link
              ? SystemMouseCursors.click
              : SystemMouseCursors.basic,
          onFocusChange: _shown.onFocusChange,
          actions: <Type, Action<Intent>>{
            ActivateIntent: CallbackAction<ActivateIntent>(
              onInvoke: (_) {
                widget.onPressed?.call();
                return null;
              },
            ),
            // In a browser Enter is a button's press alone
            // (ButtonActivateIntent), as on the web: a button, a toggle
            // button or a link takes it; a checkbox or a radio keeps to
            // Space.
            if (widget.checked == null)
              ButtonActivateIntent: CallbackAction<ButtonActivateIntent>(
                onInvoke: (_) {
                  widget.onPressed?.call();
                  return null;
                },
              ),
          },
          child: GestureDetector(
            behavior: widget.behavior,
            onTap: enabled ? widget.onPressed : null,
            onTapDown: enabled ? (_) => _setDown(true) : null,
            onTapUp: enabled ? (_) => _setDown(false) : null,
            onTapCancel: enabled ? () => _setDown(false) : null,
            child: MinimalPressFeedback(
              // A link stays untinted under the pointer: its underline
              // answers.
              states: widget.link
                  ? states.difference(const {WidgetState.hovered})
                  : states,
              enabled: enabled,
              pressed: enabled && _down,
              focused: _focus && enabled,
              radius: widget.radius,
              shape: widget.shape,
              style: widget.style,
              focusInside: widget.focusInside,
              backgroundColor: widget.backgroundColor,
              foregroundColor: widget.foregroundColor,
              outset: widget.outset,
              invalid: widget.invalid,
              child: child,
            ),
          ),
        ),
      ),
    );
    if (!widget.tapTarget) return control;
    return minimalInlineNode(
      context,
      RawTapTargetPadding(
        minSize: _target(context),
        alignment:
            widget.tapAlignment ??
            MinimalTapAlignment.maybeOf(context) ??
            AlignmentDirectional.center,
        // The target's own node says whether the control is enabled, not
        // only the node it merges: Flutter's contrast guideline reads a
        // node's own flags, and would hold a disabled control's dimmed words
        // to the contrast of live ones.
        child: Semantics(enabled: enabled, child: control),
      ),
    );
  }

  // A style's `tapTargetSize` raises the target past the floor, never
  // under it; null keeps the floor.
  Size? _target(BuildContext context) =>
      minimalRaisedTarget(context, widget.style?.tapTargetSize);

  Widget _interactionScope(Widget child) => MouseRegion(
    // A pointer can hover even when touch was the last input. Keyboard
    // highlight mode only controls the focus outline.
    onEnter: (_) => setState(() => _hover = true),
    onExit: (_) => setState(() => _hover = false),
    child: widget.focusable ? child : ExcludeFocus(child: child),
  );
}
