// Controls, moulded from the wall. Off is raised, in ink. Latched is pressed in AND carries the pigment AND says so: an
// icon or an LED, heavier words. The shadow is the third cue and never the only one, so a control still reads with every
// shadow gone (`NeumorphicFlatScope`). A control that isn't an object takes the control scale: 8 to 12, no pills.
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:ui_core/ui_core.dart';
import 'package:flutter/widgets.dart';

import 'helpers/icon_slot.dart';

import 'glyphs.dart';
import 'chrome_metrics.dart';

import 'fields.dart' show NeumorphicFormField;
import 'frames.dart';
import 'component_themes.dart';
import 'styled.dart';
import 'shapes.dart';
import 'editing.dart';
import 'entries.dart' show neumorphicRowCheckMark;
import 'localizations.dart';
import 'helpers/corners.dart';
import 'helpers/cell_bank.dart';
import 'helpers/eased_lines.dart';
import 'helpers/error_line.dart';
import 'helpers/field_hooks.dart';
import 'helpers/geometry.dart';
import 'helpers/pointer_depth.dart';
import 'helpers/reach.dart';
import 'helpers/risen_focus.dart';
import 'helpers/text_entry.dart';
import 'helpers/part_layout.dart';
import 'ornaments.dart';
import 'theme.dart';
import 'helpers/cap_label.dart';
import 'tell.dart' show NeumorphicCircularProgressIndicator;
import 'helpers/out_of_use.dart';
import 'helpers/field_list.dart' show NeumorphicFieldListOpen;
import 'helpers/moulded.dart';
import 'helpers/group_rows.dart' show NeumorphicGroupRowScope;
import 'helpers/actions.dart' show neumorphicInActionBar;
import 'helpers/relief.dart';
import 'helpers/slot.dart';

/// Makes a surface a control: ui_core's pressable under it, so Tab reaches it, Enter and Space press it, and one
/// semantics node names it. Keyboard focus lifts the surface off the wall and warms its lit side with the pigment; a
/// pointer's focus changes nothing.
///
/// Under a pointer the surface swells off the wall: a longer, softer pair of the shadows keyboard focus deepens, in
/// the wall's own light and shade, round the surface and short of the lift. A moulded surface answers in depth, never
/// with a tint, and a press sinks it. A control whose focus is drawn inside it ([showFocus] false: a box's socket, a
/// field's well, a switch's slot) goes part of the way to that focus instead. Over an enabled control the pointer
/// becomes [SystemMouseCursors.click] (or [mouseCursor]), over a disabled one [SystemMouseCursors.basic], and a
/// disabled control stays as it is. [WidgetState.hovered] reaches every style and builder, so an app can add a tint
/// of its own through a style's `overlay`.
///
/// A press sinks the surface a pixel and presses its exact outline in (a groove's paired inset), unless [pressRelief] is
/// false because the surface draws its own depression. [onDown] hears the press go in and come out, for a surface that
/// sinks. [radius] and [round] say which outline the lift follows.
///
/// ```dart
/// NeumorphicTap(onPressed: open, semanticLabel: 'Open', child: tile)
/// ```
class NeumorphicTap extends StatefulWidget {
  /// Creates a [NeumorphicTap].
  const NeumorphicTap({
    super.key,
    required this.child,
    this.onPressed,
    this.semanticLabel,
    this.semanticValue,
    this.semanticHint,
    this.enabled,
    this.selected,
    this.expanded,
    this.checked,
    this.toggled,
    this.mixed = false,
    this.inMutuallyExclusiveGroup = false,
    this.isError = false,
    this.onDown,
    this.onStatesChanged,
    this.radius,
    this.round = false,
    this.focusInset = 0,
    this.focusSize,
    this.surfaceAlignment = AlignmentDirectional.center,
    this.surfaceOutset = EdgeInsets.zero,
    this.focusNode,
    this.focusReach = 1,
    this.autofocus = false,
    this.button = true,
    this.onKeyEvent,
    this.style,
    this.themeStyle,
    this.shape,
    this.showFocus = true,
    this.pressRelief = true,
    this.mouseCursor,
  });

  /// The content placed inside this component.
  final Widget child;

  /// Whether keyboard focus lifts the surface. False when the surface lifts the part that moves itself (the slider's thumb),
  /// or shows focus its own way.
  final bool showFocus;

  /// Whether a press draws the groove's paired inset over the surface's outline. False for a surface that already goes in
  /// (a moulded button, a pressed cell), so the depth is never drawn twice.
  final bool pressRelief;

  /// The pointer over the enabled control; [SystemMouseCursors.click] when null. A disabled control always shows
  /// [SystemMouseCursors.basic].
  final MouseCursor? mouseCursor;

  /// The control's own state-resolved tint and outline.
  ///
  /// `side` and `padding` don't apply: a tap draws no surface of its own; the surface it holds draws its edge and its space.
  ///
  /// Reads only `fill`, `overlay`, `shape`, `borderRadius`, `corners`,
  /// `minimumSize`, `maximumSize`, `fixedSize`, `depth`, `shadows` and
  /// `tapTargetSize`.
  final NeumorphicStyle? style;

  /// The component theme below [style].
  final NeumorphicStyle? themeStyle;

  /// The role's shape when neither style overrides it.
  final OutlinedBorder? shape;

  /// Called when the item is activated.
  final VoidCallback? onPressed;

  /// An accessible name replacing the descendant semantics when supplied.
  final String? semanticLabel;

  /// The current value announced by accessibility services.
  final String? semanticValue;

  /// An additional description of the result of activation.
  final String? semanticHint;

  /// Overrides whether the pressable is enabled; null follows its callback.
  final bool? enabled;

  /// Whether this item is selected.
  final bool? selected;

  /// The expanded state announced for a disclosure control.
  final bool? expanded;

  /// The checked state announced for a checkbox.
  final bool? checked;

  /// The on/off state announced for a switch.
  final bool? toggled;

  /// Whether to announce a mixed checkbox state.
  final bool mixed;

  /// Whether the value it holds is wrong: the press's states take [WidgetState.error], so its face and an app's
  /// style can answer it, and a screen reader hears it as invalid. A helper key beside a field (a clear or a reveal key)
  /// leaves it false.
  final bool isError;

  /// Whether this is one choice in a mutually exclusive group.
  final bool inMutuallyExclusiveGroup;

  /// Reports when the press enters or leaves its down state.
  final ValueChanged<bool>? onDown;

  /// Reports the full pressable state set when an interaction changes it.
  final ValueChanged<Set<WidgetState>>? onStatesChanged;

  /// The corner the focus lift and the press follow; null, the theme's control corner
  /// (`NeumorphicThemeData.shapes`).
  final double? radius;

  /// A circle: the lift and the press are round.
  final bool round;

  /// The inset of the focus outline from the target bounds.
  final double focusInset;

  /// Optional dimensions of the focus outline within the target.
  final Size? focusSize;

  /// Where the surface ([focusSize], or the target moved in by [focusInset]) stands in the target: centred unless a
  /// control stands its surface on a keyline (RawTapTargetPadding's alignment), so the lift, a tint and the press follow it.
  final AlignmentGeometry surfaceAlignment;

  /// How far the surface runs past the target, side by side, for a part whose surface is wider than what it lays out: a
  /// grouped list's row is a band of its card, a breath inside its edge, so its lift and its press are the row's whole
  /// outline and not its text's. The lift, the press and an app's tint follow it; the target stays the child.
  final EdgeInsetsGeometry surfaceOutset;

  /// An optional externally owned focus node.
  final FocusNode? focusNode;

  /// How far keyboard focus lifts the surface: 1 for a part on the wall, less for a small one among others (a cell in its
  /// bank, an item in a menu).
  final double focusReach;

  /// Whether to request focus when first attached.
  final bool autofocus;

  /// Whether to expose the button semantic role.
  final bool button;

  /// An optional keyboard handler for keys not handled by activation.
  final KeyEventResult Function(FocusNode, KeyEvent)? onKeyEvent;
  @override
  State<NeumorphicTap> createState() => _NeumorphicTapState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<bool>('showFocus', showFocus, defaultValue: true),
      )
      ..add(
        DiagnosticsProperty<bool>(
          'pressRelief',
          pressRelief,
          defaultValue: true,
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
        DiagnosticsProperty<NeumorphicStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'themeStyle',
          themeStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<OutlinedBorder>('shape', shape, defaultValue: null),
      )
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(StringProperty('semanticValue', semanticValue, defaultValue: null))
      ..add(StringProperty('semanticHint', semanticHint, defaultValue: null))
      ..add(DiagnosticsProperty<bool>('enabled', enabled, defaultValue: null))
      ..add(DiagnosticsProperty<bool>('selected', selected, defaultValue: null))
      ..add(DiagnosticsProperty<bool>('expanded', expanded, defaultValue: null))
      ..add(DiagnosticsProperty<bool>('checked', checked, defaultValue: null))
      ..add(DiagnosticsProperty<bool>('toggled', toggled, defaultValue: null))
      ..add(DiagnosticsProperty<bool>('mixed', mixed, defaultValue: false))
      ..add(FlagProperty('isError', value: isError, ifTrue: 'isError'))
      ..add(
        DiagnosticsProperty<bool>(
          'inMutuallyExclusiveGroup',
          inMutuallyExclusiveGroup,
          defaultValue: false,
        ),
      )
      ..add(ObjectFlagProperty<ValueChanged<bool>>.has('onDown', onDown))
      ..add(
        ObjectFlagProperty<ValueChanged<Set<WidgetState>>>.has(
          'onStatesChanged',
          onStatesChanged,
        ),
      )
      ..add(DoubleProperty('radius', radius, defaultValue: null))
      ..add(DiagnosticsProperty<bool>('round', round, defaultValue: false))
      ..add(DoubleProperty('focusInset', focusInset, defaultValue: 0))
      ..add(
        DiagnosticsProperty<Size>('focusSize', focusSize, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<AlignmentGeometry>(
          'surfaceAlignment',
          surfaceAlignment,
          defaultValue: AlignmentDirectional.center,
        ),
      )
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'surfaceOutset',
          surfaceOutset,
          defaultValue: EdgeInsets.zero,
        ),
      )
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(DoubleProperty('focusReach', focusReach, defaultValue: 1))
      ..add(
        DiagnosticsProperty<bool>('autofocus', autofocus, defaultValue: false),
      )
      ..add(DiagnosticsProperty<bool>('button', button, defaultValue: true))
      ..add(
        ObjectFlagProperty<KeyEventResult Function(FocusNode, KeyEvent)>.has(
          'onKeyEvent',
          onKeyEvent,
        ),
      );
  }
}

class _NeumorphicTapState extends State<NeumorphicTap> {
  bool _pressed = false;

  void _states(Set<WidgetState> states) {
    widget.onStatesChanged?.call(states);
    final now = states.contains(WidgetState.pressed);
    if (now == _pressed) return;
    _pressed = now;
    widget.onDown?.call(now);
  }

  // What a screen reader hears it as: a switch, one of a group, a checkbox,
  // else a button ([NeumorphicTap.button] false: nothing of its own).
  RawButtonRole get _buttonRole {
    if (widget.toggled != null) return RawButtonRole.toggleSwitch;
    if (widget.inMutuallyExclusiveGroup) return RawButtonRole.radio;
    if (widget.checked != null || widget.mixed) return RawButtonRole.checkbox;
    return widget.button ? RawButtonRole.button : RawButtonRole.none;
  }

  @override
  Widget build(BuildContext context) {
    // A face that runs past the target (a grouped list's band of its card) is the control a person sees, so the
    // pressable is laid out round it: keyboard focus, a screen reader's outline and the scroll to a focused row are the
    // band, while the row keeps its room in its column. Laid out at the row's words, a group's first row would lift 14
    // out of the box its focus is measured on, and its focus read as none there.
    final outset = widget.surfaceOutset.resolve(Directionality.of(context));
    final band = EdgeInsets.fromLTRB(
      math.max(0, outset.left),
      math.max(0, outset.top),
      math.max(0, outset.right),
      math.max(0, outset.bottom),
    );
    final pressable = RawButton(
      onPressed: widget.onPressed,
      semanticLabel: widget.semanticLabel,
      semanticValue: widget.semanticValue,
      semanticHint: widget.semanticHint,
      enabled: widget.enabled,
      excludeSemantics: widget.semanticLabel != null,
      // One of a group that says checked (a segment, a latch, a tile of one
      // choice) is a radio: checked, never also selected, as ui_core's
      // RawSegmentedButton says it.
      semanticSelected:
          widget.checked != null && widget.inMutuallyExclusiveGroup
          ? null
          : widget.selected,
      expanded: widget.expanded,
      role: _buttonRole,
      checked: widget.toggled ?? widget.checked,
      mixed: _buttonRole == RawButtonRole.checkbox && widget.mixed,
      selected: widget.selected ?? false,
      isError: widget.isError,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      onKeyEvent: widget.onKeyEvent,
      enableFeedback: false,
      mouseCursor: WidgetStateMouseCursor.resolveWith(
        (states) => states.contains(WidgetState.disabled)
            ? SystemMouseCursors.basic
            : widget.mouseCursor ?? SystemMouseCursors.click,
      ),
      onStatesChanged: widget.onDown == null && widget.onStatesChanged == null
          ? null
          : _states,
      builder: (context, states, child) {
        final face = NeumorphicTapSurface(
          states: states,
          style: widget.style,
          themeStyle: widget.themeStyle,
          shape: widget.shape,
          radius: widget.radius,
          round: widget.round,
          focusInset: widget.focusInset,
          focusSize: widget.focusSize,
          surfaceAlignment: widget.surfaceAlignment,
          surfaceOutset: widget.surfaceOutset,
          focusReach: widget.focusReach,
          showFocus: widget.showFocus,
          pressRelief: widget.pressRelief,
          child: child,
        );
        return band == EdgeInsets.zero
            ? face
            : Padding(padding: band, child: face);
      },
      child: widget.child,
    );
    return band == EdgeInsets.zero
        ? pressable
        : _BandReach(band: band, child: pressable);
  }
}

/// A pressable laid out [band] past the space it takes: its parent lays it out, places it and takes presses on it as on
/// a box of that space, and it stands out over the space by [band] on each side.
class _BandReach extends SingleChildRenderObjectWidget {
  const _BandReach({required this.band, super.child});

  final EdgeInsets band;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderBandReach(band);

  @override
  void updateRenderObject(BuildContext context, _RenderBandReach renderObject) {
    renderObject.band = band;
  }
}

class _RenderBandReach extends RenderShiftedBox {
  _RenderBandReach(this._band) : super(null);

  EdgeInsets _band;
  set band(EdgeInsets value) {
    if (value == _band) return;
    _band = value;
    markNeedsLayout();
  }

  BoxConstraints _grown(BoxConstraints c) => BoxConstraints(
    minWidth: c.minWidth + _band.horizontal,
    maxWidth: c.maxWidth + _band.horizontal,
    minHeight: c.minHeight + _band.vertical,
    maxHeight: c.maxHeight + _band.vertical,
  );

  Size _room(Size grown, BoxConstraints c) => c.constrain(
    Size(
      math.max(0, grown.width - _band.horizontal),
      math.max(0, grown.height - _band.vertical),
    ),
  );

  double _less(double grown, double by) => math.max(0, grown - by);

  @override
  double computeMinIntrinsicWidth(double height) => _less(
    child?.getMinIntrinsicWidth(height + _band.vertical) ?? 0,
    _band.horizontal,
  );

  @override
  double computeMaxIntrinsicWidth(double height) => _less(
    child?.getMaxIntrinsicWidth(height + _band.vertical) ?? 0,
    _band.horizontal,
  );

  @override
  double computeMinIntrinsicHeight(double width) => _less(
    child?.getMinIntrinsicHeight(width + _band.horizontal) ?? 0,
    _band.vertical,
  );

  @override
  double computeMaxIntrinsicHeight(double width) => _less(
    child?.getMaxIntrinsicHeight(width + _band.horizontal) ?? 0,
    _band.vertical,
  );

  @override
  Size computeDryLayout(BoxConstraints constraints) => child == null
      ? constraints.smallest
      : _room(child!.getDryLayout(_grown(constraints)), constraints);

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) {
    final line = child?.getDryBaseline(_grown(constraints), baseline);
    return line == null ? null : line - _band.top;
  }

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    child.layout(_grown(constraints), parentUsesSize: true);
    size = _room(child.size, constraints);
    (child.parentData! as BoxParentData).offset = Offset(
      -_band.left,
      -_band.top,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<EdgeInsets>('band', _band));
  }
}

/// The surface a [NeumorphicTap] paints for its [states], for a part whose pressable is not a [NeumorphicTap]: a ui_core
/// behaviour's item (a toggle group's cell, a menu bar's item, a calendar's day) gets its states from ui_core and wears
/// the look's own relief, focus lift and press through this. Hidden from the barrel.
///
/// ```dart
/// NeumorphicTapSurface(states: states, shape: cell.border, child: label)
/// ```
class NeumorphicTapSurface extends StatelessWidget {
  /// The surface of a control in [states].
  const NeumorphicTapSurface({
    super.key,
    required this.states,
    this.child,
    this.style,
    this.themeStyle,
    this.shape,
    this.radius,
    this.round = false,
    this.focusInset = 0,
    this.focusSize,
    this.surfaceAlignment = AlignmentDirectional.center,
    this.surfaceOutset = EdgeInsets.zero,
    this.focusReach = 1,
    this.showFocus = true,
    this.pressRelief = true,
    this.padToTarget = true,
  });

  /// The control's states: pressed sinks it, keyboard focus lifts it.
  final Set<WidgetState> states;

  /// What the surface shows.
  final Widget? child;

  /// See [NeumorphicTap.style].
  ///
  /// `side` and `padding` don't apply: a tap draws no surface of its own; the surface it holds draws its edge and its space.
  ///
  /// Reads only `fill`, `overlay`, `shape`, `borderRadius`, `corners`,
  /// `minimumSize`, `maximumSize`, `fixedSize`, `depth`, `shadows` and
  /// `tapTargetSize`.
  final NeumorphicStyle? style;

  /// See [NeumorphicTap.themeStyle].
  final NeumorphicStyle? themeStyle;

  /// See [NeumorphicTap.shape].
  final OutlinedBorder? shape;

  /// See [NeumorphicTap.radius].
  final double? radius;

  /// See [NeumorphicTap.round].
  final bool round;

  /// See [NeumorphicTap.focusInset].
  final double focusInset;

  /// See [NeumorphicTap.focusSize].
  final Size? focusSize;

  /// See [NeumorphicTap.surfaceAlignment].
  final AlignmentGeometry surfaceAlignment;

  /// See [NeumorphicTap.surfaceOutset].
  final EdgeInsetsGeometry surfaceOutset;

  /// See [NeumorphicTap.focusReach].
  final double focusReach;

  /// See [NeumorphicTap.showFocus].
  final bool showFocus;

  /// See [NeumorphicTap.pressRelief].
  final bool pressRelief;

  /// Whether the surface's box grows to the minimum touch target in effect, its child centred in it. A surface whose
  /// neighbours are the row's targets turns it off: the number field's figure between its two keys, where the target
  /// pushed the unit under the figure away from it.
  final bool padToTarget;

  @override
  Widget build(BuildContext context) {
    final faceOutset = surfaceOutset.resolve(Directionality.of(context));
    final place = surfaceAlignment.resolve(Directionality.of(context));
    final theme = NeumorphicTheme.of(context);
    final radius = this.radius ?? theme.shapes.control;
    final motion = NeumorphicMotion.of(context);
    final look = neumorphicStyleOf([style, themeStyle], states);
    return AnimatedNeumorphicShape(
      shape: neumorphicCut(
        context,
        look,
        shape ?? (round ? theme.shapes.circle() : theme.shapes.corner(radius)),
      ),
      builder: (context, border) {
        final faceSize = focusSize == null
            ? null
            : Size(
                math.max(focusSize!.width, look.minimumSize?.width ?? 0),
                math.max(focusSize!.height, look.minimumSize?.height ?? 0),
              );
        Widget sunk(Widget? content) => TweenAnimationBuilder<double>(
          tween: Tween(end: states.contains(WidgetState.pressed) ? 1 : 0),
          duration: motion.press,
          curve: motion.enter,
          child: content,
          builder: (context, sink, child) =>
              Transform.translate(offset: Offset(0, sink), child: child),
        );
        // A face that runs past the child is its holder's (a grouped list's band of its card): it stays where the
        // card is when pressed, and only the words go in.
        final held = faceOutset != EdgeInsets.zero;
        // Keyboard focus lifts the face: never a line, and never sunk, since pressed in means on. The wrapper stays
        // in the tree: inserting it only on focus remounts stateful faces and resets their value animations.
        final risen = showFocus && states.contains(WidgetState.focused);
        // The hollows inside a risen face keep their depth; the wrapper stays in the tree for the same reason.
        final content = child == null
            ? null
            : NeumorphicRisenFocus(
                risen: risen,
                // The hollows inside a face that swells keep their depth under the pointer too.
                child: NeumorphicSwellingFace(swells: showFocus, child: child!),
              );
        Widget face = TweenAnimationBuilder<double>(
          tween: Tween(end: risen ? 1 : 0),
          duration: motion.state,
          curve: motion.enter,
          child: held ? sunk(content) : content,
          builder: (context, lift, child) => CustomPaint(
            foregroundPainter: lift == 0
                ? null
                : _FocusLift(
                    theme.colors,
                    neumorphicElevation(theme, look),
                    lift,
                    focusReach,
                    radius,
                    round,
                    focusInset,
                    faceSize,
                    border,
                    faceOutset,
                    place: place,
                  ),
            child: child,
          ),
        );
        // Under the pointer the face swells off the wall: the wide pair of the keyboard's lift at part strength, in
        // the wall's own light and shade. Never a tint, and short of focus, which adds the near pair; a press sinks
        // it. The wrapper stays in the tree, as the lift's does.
        final swollen =
            showFocus &&
            !risen &&
            states.contains(WidgetState.hovered) &&
            !states.contains(WidgetState.pressed) &&
            !states.contains(WidgetState.disabled);
        face = TweenAnimationBuilder<double>(
          tween: Tween(end: swollen ? 1 : 0),
          duration: motion.state,
          curve: motion.enter,
          child: face,
          builder: (context, swell, child) => CustomPaint(
            foregroundPainter: swell == 0 || NeumorphicFlatScope.of(context)
                ? null
                : _HoverSwell(
                    theme.colors,
                    neumorphicElevation(theme, look),
                    swell,
                    focusReach,
                    radius,
                    round,
                    focusInset,
                    faceSize,
                    border,
                    faceOutset,
                    place: place,
                  ),
            child: child,
          ),
        );
        // No wash by default, hovered or pressed: an app's own `overlay` style is the only tint, drawn in the
        // face's exact outline for the states it resolves.
        // The wrapper stays in the tree either way, so a face never remounts when the wash comes and goes.
        final overlay = look.overlayColor?.resolve(states);
        face = CustomPaint(
          foregroundPainter: overlay == null || overlay.a == 0
              ? null
              : _Overlay(
                  overlay,
                  radius,
                  round,
                  focusInset,
                  faceSize,
                  border,
                  faceOutset,
                  place: place,
                ),
          child: face,
        );
        // Always in the tree, like the lift's and the wash's wrappers: a part that turns its relief off when it is
        // chosen (a pressed-in cell) keeps its face mounted, and its own motion with it.
        face = TweenAnimationBuilder<double>(
          tween: Tween(
            end: pressRelief && states.contains(WidgetState.pressed) ? 1 : 0,
          ),
          duration: motion.press,
          curve: motion.enter,
          child: face,
          builder: (context, depth, child) => CustomPaint(
            foregroundPainter: depth == 0 || NeumorphicFlatScope.of(context)
                ? null
                : _PressRelief(
                    theme.colors,
                    neumorphicElevation(theme, look),
                    look.backgroundColor,
                    depth,
                    radius,
                    round,
                    focusInset,
                    faceSize,
                    border,
                    faceOutset,
                    place: place,
                  ),
            child: child,
          ),
        );
        if (!held) face = sunk(face);
        face = RepaintBoundary(child: face);
        return NeumorphicStatesScope(
          states: states,
          child: _TapTarget(
            minSize: padToTarget && !NeumorphicTargetOutside.holds(context)
                ? look.tapTargetSize ??
                      NeumorphicChromeMetrics.targetOf(context)
                : Size.zero,
            child: neumorphicSized(look, face),
          ),
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<WidgetState>('states', states))
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'themeStyle',
          themeStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<OutlinedBorder>('shape', shape, defaultValue: null),
      )
      ..add(DoubleProperty('radius', radius, defaultValue: null))
      ..add(DiagnosticsProperty<bool>('round', round, defaultValue: false))
      ..add(DoubleProperty('focusInset', focusInset, defaultValue: 0))
      ..add(
        DiagnosticsProperty<Size>('focusSize', focusSize, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<AlignmentGeometry>(
          'surfaceAlignment',
          surfaceAlignment,
          defaultValue: AlignmentDirectional.center,
        ),
      )
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'surfaceOutset',
          surfaceOutset,
          defaultValue: EdgeInsets.zero,
        ),
      )
      ..add(DoubleProperty('focusReach', focusReach, defaultValue: 1))
      ..add(
        DiagnosticsProperty<bool>('showFocus', showFocus, defaultValue: true),
      )
      ..add(
        DiagnosticsProperty<bool>(
          'pressRelief',
          pressRelief,
          defaultValue: true,
        ),
      )
      ..add(
        DiagnosticsProperty<bool>(
          'padToTarget',
          padToTarget,
          defaultValue: true,
        ),
      );
  }
}

/// The pointer on the surface: it swells off the wall ([neumorphicPaintHoverSwell]).
class _HoverSwell extends CustomPainter {
  const _HoverSwell(
    this.c,
    this.elevation,
    this.amount,
    this.reach,
    this.radius,
    this.round,
    this.inset,
    this.faceSize,
    this.border,
    this.outset, {
    this.place = Alignment.center,
  });

  final NeumorphicColors c;
  final NeumorphicReliefDepth elevation;
  final Alignment place;
  final double amount, reach;
  final Size? faceSize;
  final OutlinedBorder? border;
  final double radius, inset;
  final bool round;
  final EdgeInsets outset;

  @override
  void paint(Canvas canvas, Size size) {
    final face = _faceBox(size, inset, faceSize, outset, place);
    neumorphicPaintHoverSwell(
      canvas,
      border?.getOuterPath(face) ??
          (Path()..addRRect(
            RRect.fromRectAndRadius(
              face,
              Radius.circular(round ? face.shortestSide / 2 : radius),
            ),
          )),
      c,
      amount: amount,
      reach: reach,
      elevation: elevation,
    );
  }

  @override
  bool shouldRepaint(_HoverSwell o) =>
      o.c != c ||
      o.elevation != elevation ||
      o.amount != amount ||
      o.reach != reach ||
      o.radius != radius ||
      o.round != round ||
      o.inset != inset ||
      o.faceSize != faceSize ||
      o.border != border ||
      o.outset != outset ||
      o.place != place;
}

/// Keyboard focus on the surface: it rises off the wall, its shadows deeper and crisper ([neumorphicPaintFocusLift]).
class _FocusLift extends CustomPainter {
  const _FocusLift(
    this.c,
    this.elevation,
    this.amount,
    this.reach,
    this.radius,
    this.round,
    this.inset,
    this.faceSize,
    this.border,
    this.outset, {
    this.place = Alignment.center,
  });
  final NeumorphicColors c;
  final NeumorphicReliefDepth elevation;
  final Alignment place;
  final double amount, reach;
  final Size? faceSize;
  final OutlinedBorder? border;
  final double radius, inset;
  final bool round;
  final EdgeInsets outset;
  @override
  void paint(Canvas canvas, Size size) {
    final face = _faceBox(size, inset, faceSize, outset, place);
    neumorphicPaintFocusLift(
      canvas,
      border?.getOuterPath(face) ??
          (Path()..addRRect(
            RRect.fromRectAndRadius(
              face,
              Radius.circular(round ? face.shortestSide / 2 : radius),
            ),
          )),
      c,
      amount: amount,
      reach: reach,
      elevation: elevation,
    );
  }

  @override
  bool shouldRepaint(_FocusLift o) =>
      o.c != c ||
      o.elevation != elevation ||
      o.amount != amount ||
      o.reach != reach ||
      o.radius != radius ||
      o.round != round ||
      o.inset != inset ||
      o.faceSize != faceSize ||
      o.border != border ||
      o.outset != outset ||
      o.place != place;
}

/// The surface's box in a target of [size]: the target moved in by [inset] and out by [outset], or [faceSize], standing
/// where [place] says (centred unless a control stands its surface on a keyline).
Rect _faceBox(
  Size size,
  double inset,
  Size? faceSize,
  EdgeInsets outset, [
  Alignment place = Alignment.center,
]) {
  final whole = Offset.zero & size;
  if (faceSize != null) return place.inscribe(faceSize, whole);
  final face = Size(
    math.max(0.0, size.width - 2 * inset),
    math.max(0.0, size.height - 2 * inset),
  );
  return outset.inflateRect(place.inscribe(face, whole));
}

/// The surface's outline for a highlight or a pressed inset: the part's own border, else its fallback radius.
Path _faceOutline(
  Size size,
  double radius,
  bool round,
  double inset,
  Size? faceSize,
  OutlinedBorder? border,
  EdgeInsets outset, [
  Alignment place = Alignment.center,
]) {
  final box = _faceBox(size, inset, faceSize, outset, place);
  return border?.getOuterPath(box) ??
      (Path()..addRRect(
        RRect.fromRectAndRadius(
          box,
          Radius.circular(round ? box.shortestSide / 2 : radius),
        ),
      ));
}

/// An app's own state tint, in the surface's exact outline. The look draws none.
class _Overlay extends CustomPainter {
  const _Overlay(
    this.color,
    this.radius,
    this.round,
    this.inset,
    this.faceSize,
    this.border,
    this.outset, {
    this.place = Alignment.center,
  });
  final Color color;
  final Alignment place;
  final double radius, inset;
  final bool round;
  final Size? faceSize;
  final OutlinedBorder? border;
  final EdgeInsets outset;
  @override
  void paint(Canvas canvas, Size size) => canvas.drawPath(
    _faceOutline(size, radius, round, inset, faceSize, border, outset, place),
    Paint()..color = color,
  );

  @override
  bool shouldRepaint(_Overlay old) =>
      old.color != color ||
      old.radius != radius ||
      old.round != round ||
      old.inset != inset ||
      old.faceSize != faceSize ||
      old.border != border ||
      old.outset != outset ||
      old.place != place;
}

/// A press in the look's own idiom: the groove's paired inset, light above and dark below, inside the surface's exact
/// outline and faded in by [depth]. No tint.
class _PressRelief extends CustomPainter {
  const _PressRelief(
    this.c,
    this.elevation,
    this.fill,
    this.depth,
    this.radius,
    this.round,
    this.inset,
    this.faceSize,
    this.border,
    this.outset, {
    this.place = Alignment.center,
  });
  final NeumorphicColors c;
  final NeumorphicReliefDepth elevation;
  final Color? fill;
  final Alignment place;
  final double depth, radius, inset;
  final bool round;
  final Size? faceSize;
  final OutlinedBorder? border;
  final EdgeInsets outset;
  @override
  void paint(Canvas canvas, Size size) {
    if (elevation.depth == 0) return;
    final shape = _faceOutline(
      size,
      radius,
      round,
      inset,
      faceSize,
      border,
      outset,
      place,
    );
    final box = shape.getBounds();
    final (light, dark) = neumorphicIsColourSurface(fill, c)
        ? neumorphicTones(fill!, c)
        : (c.highlight, c.shadowInset);
    Paint blurred(Color color) => Paint()
      ..isAntiAlias = true
      ..color = color.withValues(alpha: color.a * depth * elevation.strength)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, 3.5 * elevation.depth);
    Path outside(Offset by) => Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(box.inflate(24))
      ..addPath(shape, by * elevation.depth);
    canvas.save();
    canvas.clipPath(shape);
    canvas.drawPath(outside(c.lit(const Offset(-3, -3))), blurred(light));
    canvas.drawPath(outside(c.lit(const Offset(3, 3))), blurred(dark));
    canvas.restore();
  }

  @override
  bool shouldRepaint(_PressRelief old) =>
      old.c != c ||
      old.elevation != elevation ||
      old.fill != fill ||
      old.depth != depth ||
      old.radius != radius ||
      old.round != round ||
      old.inset != inset ||
      old.faceSize != faceSize ||
      old.border != border ||
      old.outset != outset ||
      old.place != place;
}

/// A raised part that goes in under a finger.
class _Moulded extends StatefulWidget {
  const _Moulded({
    required this.builder,
    this.style,
    this.themeStyle,
    this.shape,
    this.onPressed,
    this.label,
    this.selected,
    this.busy = false,
    this.showBusy = true,
    this.focusNode,
    this.autofocus = false,
    this.radius,
    this.padding = EdgeInsets.zero,
  });
  final Widget Function(BuildContext, RawStyleOf) builder;
  final NeumorphicStyle? style, themeStyle;
  final OutlinedBorder? shape;
  final VoidCallback? onPressed;
  final String? label;
  final bool? selected;
  final bool busy, showBusy;
  final FocusNode? focusNode;
  final double? radius;
  final EdgeInsets padding;

  /// Whether the control takes focus when it first appears.
  final bool autofocus;

  @override
  State<_Moulded> createState() => _MouldedState();
}

class _MouldedState extends State<_Moulded> {
  bool _down = false;
  @override
  void didUpdateWidget(_Moulded old) {
    super.didUpdateWidget(old);
    if (widget.busy || widget.onPressed == null) _down = false;
  }

  @override
  Widget build(BuildContext context) => NeumorphicTap(
    autofocus: widget.autofocus,
    style: widget.style,
    themeStyle: widget.themeStyle,
    shape: widget.shape,
    onPressed: widget.busy ? null : widget.onPressed,
    semanticLabel: widget.label,
    selected: widget.selected,
    focusNode: widget.focusNode,
    enabled: widget.busy ? widget.onPressed != null : null,
    semanticValue: widget.busy && widget.showBusy
        ? NeumorphicLocalizations.of(context).loading
        : null,
    radius: widget.radius,
    pressRelief: false,
    onDown: widget.onPressed == null || widget.busy
        ? null
        : (v) => setState(() => _down = v),
    // A busy key stays pressed in while it works, and rises when its work is done (law 7): raised and blank it read
    // as an empty key still waiting for a press.
    child: TweenAnimationBuilder<double>(
      tween: Tween(end: _down || (widget.busy && widget.showBusy) ? 1 : 0),
      duration: NeumorphicMotion.of(context).press,
      curve: NeumorphicMotion.of(context).enter,
      child: Builder(
        builder: (context) => widget.builder.call(
          context,
          neumorphicStyleOf([
            widget.style,
            widget.themeStyle,
          ], NeumorphicStatesScope.of(context)),
        ),
      ),
      builder: (context, depression, child) => RepaintBoundary(
        child: NeumorphicSurface(
          cast: widget.selected == true
              ? NeumorphicSurfaceLevel.groove
              : NeumorphicSurfaceLevel.part,
          style: widget.style,
          themeStyle: widget.themeStyle,
          shape: widget.shape,
          depression: widget.selected == true ? 0 : depression,
          outlined: true,
          radius: widget.radius,
          padding: widget.padding,
          child: child,
        ),
      ),
    ),
  );
}

class _ActPainter extends CustomPainter {
  _ActPainter(
    this.c,
    this.flat,
    this.radius,
    this.down, {
    this.border,
    this.fill,
    this.side,
    this.elevation = const NeumorphicReliefDepth(),
  });
  final OutlinedBorder? border;
  final Color? fill;
  final BorderSide? side;
  final NeumorphicReliefDepth elevation;
  final NeumorphicColors c;
  final bool flat;
  final double radius;

  /// How far the action has gone in, 0 to 1: raised, flush at a half, pressed.
  final double down;
  @override
  void paint(Canvas canvas, Size s) {
    final box = Offset.zero & s;
    final shape =
        border?.getOuterPath(box) ??
        (Path()
          ..addRRect(RRect.fromRectAndRadius(box, Radius.circular(radius))));
    // One depth, as every part's: the raised pair shrinks to nothing by the middle of a press, then the pigment face
    // takes its pressed pair. A release runs back from wherever it is.
    final up = math.max(0.0, 1 - 2 * down);
    final pressed = math.max(0.0, 2 * down - 1);
    final face = neumorphicLinearGradient(box, c.litAngle(145), [
      fill ?? c.pigment,
      fill ?? c.pigmentDk,
    ]);
    neumorphicPaintRaised(
      canvas,
      shape,
      c,
      light: (const Offset(-4, -4), 10),
      dark: (const Offset(5, 5), 12),
      surface: face,
      base: fill ?? c.pigment,
      elevation: elevation.copyWith(
        depth: elevation.depth * up,
        strength: elevation.strength * up,
      ),
      flat: flat || up == 0,
      innerHighlight: false,
    );
    if (!flat && pressed > 0) {
      neumorphicPaintPressed(
        canvas,
        shape,
        c,
        light: (const Offset(-3, -3), 7),
        dark: (const Offset(3, 3), 7),
        lightColor: c.pigmentHi.withValues(alpha: .6),
        darkColor: c.pigmentDk,
        tone: neumorphicIsColourSurface(fill, c) ? fill : null,
        surface: face,
        base: fill ?? c.pigment,
        elevation: elevation.copyWith(
          depth: elevation.depth * pressed,
          strength: elevation.strength * pressed,
        ),
      );
    }
    if (side != null) {
      (border ?? NeumorphicRoundedBorder(radius: radius))
          .copyWith(side: side)
          .paint(canvas, box);
    }
    if (flat) return;
    canvas.save();
    canvas.clipPath(shape);
    canvas.drawPath(
      Path()
        ..fillType = PathFillType.evenOdd
        ..addRect(box.inflate(4))
        ..addPath(shape, c.lit(const Offset(1, 1))),
      neumorphicFillPaint(c.pigmentHi.withValues(alpha: .55 * up)),
    );
    canvas.drawPath(
      Path()
        ..fillType = PathFillType.evenOdd
        ..addRect(box.inflate(4))
        ..addPath(shape, c.lit(const Offset(-1, -1))),
      neumorphicFillPaint(c.pigmentDk.withValues(alpha: c.pigmentDk.a * up)),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_ActPainter o) =>
      o.c != c ||
      o.flat != flat ||
      o.radius != radius ||
      o.down != down ||
      o.border != border ||
      o.fill != fill ||
      o.side != side ||
      o.elevation != elevation;
}

/// The three button surfaces; their padded touch targets remain at least the minimum touch target.
/// The visual size of a button, independent of its minimum hit target.
enum NeumorphicButtonSize {
  /// The smallest surface and spacing.
  small,

  /// The standard surface and spacing.
  medium,

  /// The largest surface and spacing.
  large,
}

// One control height per density (a field's, a select's, a bank's, a split button's): a button beside them shows
// the same top and bottom.
double _buttonHeight(NeumorphicButtonSize size) => switch (size) {
  NeumorphicButtonSize.small => 36,
  NeumorphicButtonSize.medium => 48,
  NeumorphicButtonSize.large => 56,
};

/// A filled key's side space by its size, so the sizes read as a scale: with one space for all, 'Large' would stand
/// narrower than 'Medium'.
EdgeInsets _buttonSides(NeumorphicButtonSize size) => EdgeInsets.symmetric(
  horizontal: switch (size) {
    NeumorphicButtonSize.small => 14,
    NeumorphicButtonSize.medium => 20,
    NeumorphicButtonSize.large => 28,
  },
);

/// The action's size for a round cap [size] across: small up to 40, large from 52, medium between.
NeumorphicButtonSize _capSize(double size) => size >= 52
    ? NeumorphicButtonSize.large
    : size <= 40
    ? NeumorphicButtonSize.small
    : NeumorphicButtonSize.medium;

/// The action's component theme: the filled button's over every button's.
NeumorphicStyle _actTheme(NeumorphicThemeData t) =>
    NeumorphicStyle.layered([t.filledButtonStyle, t.buttonStyle]);

/// What the action lays out by at a [NeumorphicButtonSize], read from its resolved look. A filled key or cap laid down
/// out of use draws a plain surface by these same measures, so it keeps the action's size and its glyph and text stands
/// where they stood live.
class _ActMeasures {
  factory _ActMeasures(
    BuildContext context,
    NeumorphicButtonSize size,
    RawStyleOf look,
  ) {
    final t = NeumorphicTheme.of(context);
    final padding = look.padding(Directionality.of(context));
    final own = math.max(
      t.density.height(_buttonHeight(size)),
      look.minimumSize?.height ?? 0,
    );
    return _ActMeasures._(
      height: neumorphicGrownHeight(context, own),
      diameter: math.max(own, look.minimumSize?.width ?? 0),
      sides: padding ?? t.density.padding(_buttonSides(size)),
      padded: padding != null,
      glyph: neumorphicGlyphBeside(context, look.iconSize ?? 20),
      capGlyph: look.iconSize ?? 22,
      words:
          (size == NeumorphicButtonSize.small
                  ? t.textTheme.caption.copyWith(fontWeight: FontWeight.w700)
                  : t.textTheme.title)
              .merge(look.textStyle),
    );
  }

  const _ActMeasures._({
    required this.height,
    required this.diameter,
    required this.sides,
    required this.padded,
    required this.glyph,
    required this.capGlyph,
    required this.words,
  });

  /// The key surface's least height.
  final double height;

  /// The cap's surface across.
  final double diameter;

  /// The surface's padding round its glyph and text: the look's, or the size's side space at the theme's density.
  final EdgeInsets sides;

  /// Whether the look sets the surface's padding, which then is all the space round the glyph and text.
  final bool padded;

  /// The key's glyph beside its text, grown with large text.
  final double glyph;

  /// The cap's glyph, alone on its surface.
  final double capGlyph;

  /// The text's style, before their text colour.
  final TextStyle words;

  /// The space above and below the text inside the surface's least height, clear of a pill's [cut]: 4, or none when
  /// the look sets the surface's padding.
  EdgeInsets lineRoom(EdgeInsets cut) => padded
      ? EdgeInsets.zero
      : neumorphicClearOfCut(const EdgeInsets.symmetric(vertical: 4), cut);
}

/// While busy, a key with a glyph turns the ring in the glyph's place and keeps its text: held in with its text
/// hidden too, a key with a ring alone read as an empty field. The ring's box is the glyph's, so the key keeps its
/// width.
Widget _glyphOrRing(Widget glyph, double size, bool busy, Color ink) => !busy
    ? glyph
    : SizedBox.square(
        dimension: size,
        child: Center(
          child: NeumorphicCircularProgressIndicator(
            size: math.min(20, size),
            color: ink,
          ),
        ),
      );

/// While busy, a key of text alone keeps its width with the ring in their place (a glyph's key uses [_glyphOrRing]).
Widget _busyContent(Widget child, bool busy, Color ink) => !busy
    ? child
    : Stack(
        alignment: Alignment.center,
        children: [
          Opacity(opacity: 0, child: child),
          Positioned.fill(
            child: Center(
              child: NeumorphicCircularProgressIndicator(size: 20, color: ink),
            ),
          ),
        ],
      );

// The act's face: NeumorphicButton.filled, and NeumorphicRoundButton.filled when [round] (a cap with its icon alone).
class _ActButton extends StatefulWidget {
  const _ActButton(
    this.label, {
    this.icon,
    this.leading,
    this.onPressed,
    this.wide = false,
    this.round = false,
    this.busy = false,
    this.showBusy = true,
    this.focusNode,
    this.autofocus = false,
    this.alignment = AlignmentDirectional.centerStart,
    this.size = NeumorphicButtonSize.medium,
    this.style,
  });

  /// State-resolved visual overrides before the component theme.
  final NeumorphicStyle? style;

  /// The text identifying this item or control.
  final Widget label;

  /// Placement of a hugging surface inside a wider slot.
  final AlignmentGeometry alignment;

  /// The glyph displayed with the content.
  final Widget? icon;

  /// Custom leading content; takes precedence over [icon].
  final Widget? leading;

  /// Called when the item is activated.
  final VoidCallback? onPressed;

  /// Whether the button fills the available width.
  final bool wide;

  /// Whether to use the rounder version of the raised surface.
  final bool round;

  /// Whether an operation is in progress and activation is blocked.
  final bool busy;

  /// Whether progress is visible while [busy]; false preserves the resting surface.
  /// Activation is blocked throughout [busy], including before progress appears.
  final bool showBusy;

  /// The control's focus, retained while busy.
  final FocusNode? focusNode;

  /// The button height, spacing and type scale.
  final NeumorphicButtonSize size;

  /// Whether the control takes focus when it first appears.
  final bool autofocus;

  @override
  State<_ActButton> createState() => _ActButtonState();
}

class _ActButtonState extends State<_ActButton> {
  Set<WidgetState> _states = const {};

  @override
  Widget build(BuildContext context) => widget.wide
      ? neumorphicWideButtonSpace(
          widget.alignment,
          LayoutBuilder(builder: _build),
        )
      : LayoutBuilder(builder: _build);

  Widget _build(BuildContext context, BoxConstraints box) {
    final t = NeumorphicTheme.of(context);
    final c = t.colors;
    final disabled = !widget.busy && widget.onPressed == null;
    final states = {..._states}..remove(WidgetState.disabled);
    if (disabled) states.add(WidgetState.disabled);
    if (widget.busy || disabled) states.remove(WidgetState.pressed);
    final themeStyle = _actTheme(t);
    final look = neumorphicStyleOf([widget.style, themeStyle], states);
    final act = _ActMeasures(context, widget.size, look);
    final height = act.height;
    // A face the style fills takes the ink that reads on it; with no fill, the accent's face takes the accent's ink.
    final ink =
        look.foregroundColor ?? neumorphicForegroundOn(look.backgroundColor, c);
    final words = act.words.copyWith(color: ink);
    final glyph = act.glyph;
    var shape =
        look.shape ??
        (!widget.round &&
                widget.size == NeumorphicButtonSize.small &&
                !widget.wide
            ? t.shapes.capsule
            : null);
    // The outline the act's face is drawn to, and the one it is laid out by: its own, so an app's corners redraw it
    // and never move its words.
    OutlinedBorder? drawn, laid;
    if (!widget.round && look.shape == null) {
      shape = neumorphicInlineRoleShape(
        context,
        shape: shape,
        text: neumorphicStringOf(widget.label) ?? '',
        textStyle: words,
        width: box.hasBoundedWidth ? box.maxWidth : double.infinity,
        padding: act.sides,
        beside: widget.leading != null || widget.icon != null ? glyph + 8 : 0,
      );
      laid = shape;
      // An app's corners over the act's own (its pill, or the control's corner).
      if (look.corners != null) {
        shape = neumorphicCornered(
          context,
          shape ?? t.shapes.corner(t.shapes.control),
          look.corners,
        );
      }
      // Its face is drawn to an outline even with no corners given, so corners given in one state alone (hovered,
      // say) ease from its own and back; the act's layout keeps to the shape above.
      drawn = shape ?? t.shapes.corner(t.shapes.control);
    }
    final diameter = act.diameter;
    if (widget.round && shape is NeumorphicBorder) {
      shape = shape.fit(Size.square(diameter));
    }
    final layout = drawn == null ? shape : laid;
    final onPressed = widget.busy ? null : widget.onPressed;
    final place = NeumorphicSurfacePlace.of(context);
    Widget tap(Widget face, {bool round = false}) => NeumorphicTap(
      autofocus: widget.autofocus,
      // The face draws its own depression.
      pressRelief: false,
      style: widget.style,
      themeStyle: themeStyle,
      shape: shape,
      onPressed: onPressed,
      semanticLabel: neumorphicStringOf(widget.label),
      focusNode: widget.focusNode,
      enabled: widget.busy ? widget.onPressed != null : null,
      semanticValue: widget.busy && widget.showBusy
          ? NeumorphicLocalizations.of(context).loading
          : null,
      round: round,
      focusInset: round ? (_targetSize(context, diameter) - diameter) / 2 : 0,
      surfaceAlignment: round ? place : AlignmentDirectional.center,
      onStatesChanged: (states) => setState(() => _states = Set.of(states)),
      child: NeumorphicOutOfUse(off: disabled, child: face),
    );
    // The act's face is its box (its relief paints outside it): marked as one item for ui_core's checks, which read
    // a raised pigment face's highlight and shadow into its edges.
    Widget paint(Widget child, {required EdgeInsets padding}) =>
        AnimatedNeumorphicShape(
          shape: drawn ?? shape,
          builder: (context, border) => TweenAnimationBuilder<double>(
            // Held in while busy, as a moulded key is.
            tween: Tween(
              end:
                  states.contains(WidgetState.pressed) ||
                      (widget.busy && widget.showBusy)
                  ? 1
                  : 0,
            ),
            duration: NeumorphicMotion.of(context).press,
            curve: NeumorphicMotion.of(context).enter,
            builder: (context, down, child) => CustomPaint(
              painter: _ActPainter(
                c,
                NeumorphicFlatScope.of(context),
                widget.round ? diameter / 2 : t.shapes.control,
                down,
                border: border,
                fill: look.backgroundColor,
                // High contrast prints the act's fine outline too, as it does every part's.
                side:
                    look.side ??
                    (look.sideColor != null || t.highContrast
                        ? BorderSide(
                            color: look.sideColor ?? c.edge,
                            width: neumorphicEdgeWidth,
                          )
                        : null),
                elevation: neumorphicElevation(t, look),
              ),
              child: child,
            ),
            child: Padding(
              padding:
                  padding +
                  (layout == null
                      ? EdgeInsets.zero
                      : border?.dimensions.resolve(
                              Directionality.of(context),
                            ) ??
                            EdgeInsets.zero),
              child: child,
            ),
          ),
        );
    if (widget.round) {
      return _padded(
        context,
        diameter,
        alignment: place,
        neumorphicOwnSize(
          width: _targetSize(context, diameter),
          height: _targetSize(context, diameter),
          child: tap(
            Align(
              alignment: place,
              child: SizedBox.square(
                dimension: diameter,
                child: paint(
                  _busyContent(
                    Center(
                      child:
                          widget.leading ??
                          neumorphicIconSlot(
                            widget.icon ??
                                neumorphicGlyph(context, RawGlyph.add),
                            size: act.capGlyph,
                            color: ink,
                          ),
                    ),
                    widget.busy && widget.showBusy,
                    ink,
                  ),
                  padding:
                      look.padding(Directionality.of(context)) ??
                      EdgeInsets.zero,
                ),
              ),
            ),
            round: true,
          ),
        ),
      );
    }
    final row = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (widget.leading != null || widget.icon != null) ...[
          _glyphOrRing(
            widget.leading ??
                neumorphicIconSlot(widget.icon, size: glyph, color: ink),
            glyph,
            widget.busy && widget.showBusy,
            ink,
          ),
          const SizedBox(width: 8),
        ],
        // As wide as its longest line, so glyph and words stay one centred group: a label wrapped at twice the text
        // would take the whole width, and its arrow stand stranded at the key's start while the lines centred.
        Flexible(
          child: neumorphicLabel(
            neumorphicText(
              widget.label,
              style: words,
              textAlign: TextAlign.center,
              textWidthBasis: TextWidthBasis.longestLine,
            ),
          ),
        ),
      ],
    );
    // A pill's cut-in counts towards the face's height, not on top of it.
    final cut =
        layout?.dimensions.resolve(Directionality.of(context)) ??
        EdgeInsets.zero;
    final button = tap(
      paint(
        ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: math.max(0.0, height - cut.vertical),
            minWidth: look.minimumSize?.width ?? 0,
          ),
          child: Padding(
            // The minimum face height already gives a one-line label room.
            // Wrapped or enlarged words need the same breathing space.
            padding: act.lineRoom(cut),
            child: _busyContent(
              Center(widthFactor: 1, heightFactor: 1, child: row),
              widget.busy &&
                  widget.showBusy &&
                  widget.leading == null &&
                  widget.icon == null,
              ink,
            ),
          ),
        ),
        padding: act.sides,
      ),
    );
    if (widget.wide) {
      return LayoutBuilder(
        builder: (context, box) => ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: box.hasBoundedWidth ? box.maxWidth : 0,
          ),
          child: button,
        ),
      );
    }
    // In a slab's keys the bar sizes the face: its own size side by side, the slab's width when it stacks.
    if (neumorphicInActionBar(context)) return button;
    return Align(
      alignment: widget.alignment,
      widthFactor: 1,
      heightFactor: 1,
      child: button,
    );
  }
}

// The ordinary button's face: NeumorphicButton.
class _LineButton extends StatelessWidget {
  const _LineButton(
    this.label, {
    this.icon,
    this.leading,
    this.onPressed,
    this.wide = false,
    this.busy = false,
    this.showBusy = true,
    this.focusNode,
    this.alignment = AlignmentDirectional.centerStart,
    this.size = NeumorphicButtonSize.medium,
    this.act,
    this.danger = false,
    this.style,
  });

  /// State-resolved visual overrides before the component theme.
  final NeumorphicStyle? style;

  /// Whether its text and glyph are in the danger text colour: a destructive action in use.
  final bool danger;

  /// The action's measures, for the action laid down out of use: this plain surface lays out its glyph and text by them, so it
  /// keeps the action's size. Null lays out the plain key's own.
  final _ActMeasures? act;

  /// The text identifying this item or control.
  final Widget label;

  /// Placement of a hugging surface inside a wider slot.
  final AlignmentGeometry alignment;

  /// The glyph displayed with the content.
  final Widget? icon;

  /// Custom leading content; takes precedence over [icon].
  final Widget? leading;

  /// Called when the item is activated.
  final VoidCallback? onPressed;

  /// Whether the button fills the available width.
  final bool wide;

  /// Whether an operation is in progress and activation is blocked.
  final bool busy;

  /// Whether progress is visible while [busy]; false preserves the resting surface.
  /// Activation is blocked throughout [busy], including before progress appears.
  final bool showBusy;

  /// The control's focus, retained while busy.
  final FocusNode? focusNode;

  /// The button height, spacing and type scale.
  final NeumorphicButtonSize size;
  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final act = this.act;
    final height =
        act?.height ??
        neumorphicGrownHeight(context, t.density.height(_buttonHeight(size)));
    final themeStyle = NeumorphicStyle.layered([t.buttonStyle]);
    final shape = size == NeumorphicButtonSize.small && !wide
        ? t.shapes.capsule
        : null;
    // Large text keeps a margin of face above and below its words: at 4 px, twice-size words filled the face edge to
    // edge.
    final grown = (MediaQuery.textScalerOf(context).scale(16) / 16 - 1).clamp(
      0.0,
      1.5,
    );
    final inset = EdgeInsets.symmetric(horizontal: 16, vertical: 4 + 6 * grown);
    // A destructive act's words and warning glyph are in the danger ink, on the same plain face: the material marks it
    // with no pigment and no ring.
    final ink = danger ? t.colors.danger : t.colors.text;
    final body = LayoutBuilder(
      builder: (context, box) {
        final limit = box.hasBoundedWidth
            ? box.maxWidth
            : (t.desk ? 280.0 : 168.0);
        final look = neumorphicStyleOf(
          [style, themeStyle],
          {if (onPressed == null && !busy) WidgetState.disabled},
        );
        TextStyle words(RawStyleOf look) =>
            act?.words ??
            (size == NeumorphicButtonSize.small
                    ? t.textTheme.caption
                    : t.textTheme.title)
                .merge(look.textStyle);
        final role = neumorphicInlineRoleShape(
          context,
          shape: shape,
          text: neumorphicStringOf(label) ?? '',
          textStyle: words(look),
          width: limit,
          padding:
              act?.sides ??
              look.padding(Directionality.of(context)) ??
              t.density.padding(inset),
          beside: leading != null || icon != null
              ? (act?.glyph ??
                        neumorphicGlyphBeside(context, look.iconSize ?? 18)) +
                    8
              : 0,
        );
        // A pill's cut-in counts towards the face's height, not on top of it.
        final cut =
            role?.dimensions.resolve(Directionality.of(context)) ??
            EdgeInsets.zero;
        // The room above and below the words counts towards the face's least height. The act's side room stands
        // outside it, as on the act's own face.
        final lineRoom =
            act?.lineRoom(cut) ??
            neumorphicClearOfCut(t.density.padding(inset), cut);
        final facePadding = act == null ? lineRoom : act.sides + lineRoom;
        final button = ConstrainedBox(
          constraints: BoxConstraints(maxWidth: limit, minHeight: height),
          // Out of use the whole face goes quiet: a shallow relief, its words in the quiet ink.
          child: NeumorphicOutOfUse(
            off: onPressed == null && !busy,
            child: _Moulded(
              style: style,
              themeStyle: themeStyle,
              shape: role,
              onPressed: onPressed,
              label: neumorphicStringOf(label),
              busy: busy,
              showBusy: showBusy,
              focusNode: focusNode,
              padding: facePadding,
              builder: (context, look) => ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: math.max(
                    0.0,
                    height - lineRoom.vertical - cut.vertical,
                  ),
                ),
                child: Center(
                  widthFactor: wide && box.hasBoundedWidth ? null : 1,
                  heightFactor: 1,
                  child: _busyContent(
                    NeumorphicFitRow(
                      fill: leading == null && icon == null ? 0 : 1,
                      gap: 8,
                      shrink: true,
                      children: [
                        if (leading != null || icon != null)
                          _glyphOrRing(
                            leading ??
                                neumorphicIconSlot(
                                  icon,
                                  size: act?.glyph ?? look.iconSize ?? 18,
                                  color: look.foregroundColor ?? ink,
                                ),
                            act?.glyph ?? look.iconSize ?? 18,
                            busy && showBusy,
                            look.foregroundColor ?? ink,
                          ),
                        neumorphicLabel(
                          neumorphicText(
                            label,
                            style: words(look).copyWith(
                              color:
                                  look.foregroundColor ??
                                  (danger ? t.colors.danger : null),
                            ),
                            textAlign: TextAlign.center,
                            // The act's words are as wide as their longest line, so its wrapped words keep its width.
                            textWidthBasis: act == null
                                ? TextWidthBasis.parent
                                : TextWidthBasis.longestLine,
                          ),
                        ),
                      ],
                    ),
                    busy && showBusy && leading == null && icon == null,
                    look.foregroundColor ?? ink,
                  ),
                ),
              ),
            ),
          ),
        );
        // In a slab's keys the bar sizes the face: its own size side by side, the slab's width when it stacks.
        if (wide || neumorphicInActionBar(context)) return button;
        return Align(
          alignment: alignment,
          widthFactor: 1,
          heightFactor: 1,
          child: button,
        );
      },
    );
    return wide ? neumorphicWideButtonSpace(alignment, body) : body;
  }
}

// The frameless button's face: NeumorphicButton.text.
class _QuietButton extends StatelessWidget {
  const _QuietButton(
    this.label, {
    this.icon,
    this.leading,
    this.onPressed,
    this.size = NeumorphicButtonSize.medium,
    this.wide = false,
    this.busy = false,
    this.showBusy = true,
    this.focusNode,
    this.alignment = AlignmentDirectional.centerStart,
    this.danger = false,
    this.style,
  });

  /// State-resolved visual overrides before the component theme.
  final NeumorphicStyle? style;

  /// Whether its text and glyph are in the danger text colour rather than the pigment's: a destructive action in use.
  final bool danger;

  /// The text identifying this item or control.
  final Widget label;

  /// Placement of a hugging surface inside a wider slot.
  final AlignmentGeometry alignment;

  /// The glyph displayed with the content.
  final Widget? icon;

  /// Custom leading content; takes precedence over [icon].
  final Widget? leading;

  /// Called when the item is activated.
  final VoidCallback? onPressed;

  /// Whether progress is visible while [busy]; false preserves the resting surface.
  /// Activation is blocked throughout [busy], including before progress appears.
  final bool showBusy;

  /// The control's focus, retained while busy.
  final FocusNode? focusNode;

  /// The button height, spacing and type scale.
  final NeumorphicButtonSize size;

  /// Whether the button fills the available width.
  final bool wide;

  /// Whether an operation is in progress and activation is blocked.
  final bool busy;
  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final themeStyle = NeumorphicStyle.layered([
      t.textButtonStyle,
      t.buttonStyle,
    ]);
    final shape = size == NeumorphicButtonSize.small && !wide
        ? t.shapes.capsule
        : null;
    final button = NeumorphicTap(
      style: style,
      themeStyle: themeStyle,
      shape: shape,
      semanticLabel: neumorphicStringOf(label),
      focusNode: focusNode,
      onPressed: busy ? null : onPressed,
      enabled: busy ? onPressed != null : null,
      semanticValue: busy && showBusy
          ? NeumorphicLocalizations.of(context).loading
          : null,
      child: Builder(
        builder: (context) {
          final look = neumorphicStyleOf([
            style,
            themeStyle,
          ], NeumorphicStatesScope.of(context));
          // Its words are in the pigment's ink, the look's mark of what is live (law 5): in the plain ink, with no face, a
          // live text button read as the out-of-use one beside it.
          final ink =
              look.foregroundColor ??
              (danger ? t.colors.danger : t.colors.pigmentText);
          final outline = look.shape ?? shape;
          return ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: math.max(
                neumorphicGrownHeight(
                      context,
                      t.density.height(_buttonHeight(size)),
                    ) +
                    (outline?.dimensions
                            .resolve(Directionality.of(context))
                            .vertical ??
                        0),
                look.minimumSize?.height ?? 0,
              ),
              minWidth: look.minimumSize?.width ?? 0,
            ),
            child: Padding(
              padding:
                  (look.padding(Directionality.of(context)) ??
                      t.density.padding(
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      )) +
                  (outline?.dimensions.resolve(Directionality.of(context)) ??
                      EdgeInsets.zero),
              child: _busyContent(
                NeumorphicOutOfUse(
                  off: onPressed == null && !busy,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (leading != null || icon != null) ...[
                        _glyphOrRing(
                          leading ??
                              neumorphicIconSlot(
                                icon,
                                size: neumorphicGlyphBeside(
                                  context,
                                  look.iconSize ?? 18,
                                ),
                                color: ink,
                              ),
                          neumorphicGlyphBeside(context, look.iconSize ?? 18),
                          busy && showBusy,
                          ink,
                        ),
                        const SizedBox(width: 8),
                      ],
                      Flexible(
                        child: neumorphicLabel(
                          neumorphicText(
                            label,
                            textAlign: TextAlign.center,
                            style:
                                (size == NeumorphicButtonSize.small
                                        ? t.textTheme.caption
                                        : t.textTheme.title)
                                    .merge(look.textStyle)
                                    .copyWith(color: ink),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                busy && showBusy && leading == null && icon == null,
                ink,
              ),
            ),
          );
        },
      ),
    );
    if (wide) {
      return neumorphicWideButtonSpace(
        alignment,
        LayoutBuilder(
          builder: (context, box) => ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: box.hasBoundedWidth ? box.maxWidth : 0,
            ),
            child: button,
          ),
        ),
      );
    }
    // In a slab's keys the bar sizes the face: its own size side by side, the slab's width when it stacks.
    if (neumorphicInActionBar(context)) return button;
    return Align(
      alignment: alignment,
      widthFactor: 1,
      heightFactor: 1,
      child: button,
    );
  }
}

enum _ButtonForm { ordinary, filled, text }

/// A button with its text: the plain moulded button, in the text colour, any number of them. Height 48, radius 12. It hugs its
/// text, and [wide] makes it take the width it's given; in a bare Row it leaves its neighbours their text.
/// [NeumorphicButton.filled] is the page's one action; [NeumorphicButton.text] has no raised surface; [isDestructiveAction]
/// on any of them puts a warning mark beside explicit text such as Delete, the text and the mark in the danger text colour,
/// and a destructive action never takes the pigment: a filled one stands as the plain moulded key, so Delete never reads
/// as the page's Save, nor as the Keep beside it.
///
/// ```dart
/// NeumorphicButton(icon: Icon(NeumorphicGlyphs.arrowRight), onPressed: () {}, child: Text('Open'))
/// ```
class NeumorphicButton extends StatelessWidget {
  /// The plain moulded button, in the text colour.
  const NeumorphicButton({
    required this.child,
    super.key,
    this.autofocus = false,
    this.icon,
    this.leading,
    this.onPressed,
    this.wide = false,
    this.busy = false,
    this.showBusy = true,
    this.focusNode,
    this.alignment = AlignmentDirectional.centerStart,
    this.size = NeumorphicButtonSize.medium,
    this.isDestructiveAction = false,
    this.style,
  }) : _form = _ButtonForm.ordinary;

  /// THE action: the one pigment-filled button on a screen. [NeumorphicRoundButton.filled] is the act as a round cap
  /// with its icon alone. Out of use (no [onPressed]) it lays its pigment down and stands as a plain key out of use.
  ///
  /// ```dart
  /// NeumorphicButton.filled(icon: Icon(NeumorphicGlyphs.power), onPressed: () {}, child: Text('Turn off'))
  /// ```
  const NeumorphicButton.filled({
    required this.child,
    super.key,
    this.autofocus = false,
    this.icon,
    this.leading,
    this.onPressed,
    this.wide = false,
    this.busy = false,
    this.showBusy = true,
    this.focusNode,
    this.alignment = AlignmentDirectional.centerStart,
    this.size = NeumorphicButtonSize.medium,
    this.isDestructiveAction = false,
    this.style,
  }) : _form = _ButtonForm.filled;

  /// A quiet text button, in the pigment's colour with no raised surface, for an action that does not need one.
  ///
  /// ```dart
  /// NeumorphicButton.text(onPressed: skip, child: Text('Skip for now'))
  /// ```
  const NeumorphicButton.text({
    required this.child,
    super.key,
    this.autofocus = false,
    this.icon,
    this.leading,
    this.onPressed,
    this.wide = false,
    this.busy = false,
    this.showBusy = true,
    this.focusNode,
    this.alignment = AlignmentDirectional.centerStart,
    this.size = NeumorphicButtonSize.medium,
    this.isDestructiveAction = false,
    this.style,
  }) : _form = _ButtonForm.text;

  /// The button's text: any widget; a `Text` is drawn in the button's own lettering.
  final Widget child;

  /// The glyph beside the text.
  final Widget? icon;

  /// Custom leading content; takes precedence over [icon].
  final Widget? leading;

  /// Called when the button is pressed; null draws it out of use.
  final VoidCallback? onPressed;

  /// Whether the button fills the available width.
  final bool wide;

  /// Whether an operation is in progress; activation is blocked throughout.
  final bool busy;

  /// Whether progress is visible while [busy]; false keeps the resting surface.
  final bool showBusy;

  /// The button's focus, kept while busy.
  final FocusNode? focusNode;

  /// Where a hugging surface stands inside a wider slot.
  final AlignmentGeometry alignment;

  /// The button's height, spacing and type scale.
  final NeumorphicButtonSize size;

  /// Whether the action destroys something: a warning mark stands beside its text when no [icon] is given, the mark
  /// reads without colour, and a filled button stands as the plain key (the pigment is the page's one action). In use, its
  /// text and the mark are in the danger text colour ([NeumorphicColors.danger], read on every surface) on the plain
  /// surface, with no fill and no ring; out of use it goes quiet as any key does.
  final bool isDestructiveAction;

  /// State-resolved visual overrides before the button's component theme.
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `alignment`, `textStyle`, `iconSize`,
  /// `mouseCursor`, `depth`, `shadows`, `tapTargetSize`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final NeumorphicStyle? style;

  final _ButtonForm _form;

  /// Whether the control takes focus when it first appears.
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final mark =
        icon ??
        (isDestructiveAction
            ? neumorphicGlyph(context, RawGlyph.warning)
            : null);
    // Out of use, the act lays its pigment down: it stands as any key out of use does, shallower and grey, since the
    // pigment is for what is live (law 3).
    // It lays out by the act's measures, so it keeps the act's size, glyph and words, and a key going out of use never
    // shifts its row.
    final laidDown = _form == _ButtonForm.filled && onPressed == null && !busy;
    // The pigment is the page's one act; what destroys stands apart from it, as the plain key with its warning mark.
    final form =
        laidDown || (_form == _ButtonForm.filled && isDestructiveAction)
        ? _ButtonForm.ordinary
        : _form;
    // In use, what destroys says so in the danger ink; out of use it is as quiet as any key.
    final danger = isDestructiveAction && (onPressed != null || busy);
    return switch (form) {
      _ButtonForm.ordinary => _LineButton(
        child,
        icon: mark,
        leading: leading,
        onPressed: onPressed,
        wide: wide,
        busy: busy,
        showBusy: showBusy,
        focusNode: focusNode,
        alignment: alignment,
        size: size,
        danger: danger,
        act: laidDown
            ? _ActMeasures(
                context,
                size,
                neumorphicStyleOf(
                  [style, _actTheme(NeumorphicTheme.of(context))],
                  const {WidgetState.disabled},
                ),
              )
            : null,
        style: style,
      ),
      _ButtonForm.filled => _ActButton(
        autofocus: autofocus,
        child,
        icon: mark,
        leading: leading,
        onPressed: onPressed,
        wide: wide,
        busy: busy,
        showBusy: showBusy,
        focusNode: focusNode,
        alignment: alignment,
        size: size,
        style: style,
      ),
      _ButtonForm.text => _QuietButton(
        child,
        danger: danger,
        icon: mark,
        leading: leading,
        onPressed: onPressed,
        wide: wide,
        busy: busy,
        showBusy: showBusy,
        focusNode: focusNode,
        alignment: alignment,
        size: size,
        style: style,
      ),
    };
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('child', child))
      ..add(DiagnosticsProperty<Widget>('icon', icon, defaultValue: null))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(DiagnosticsProperty<bool>('wide', wide, defaultValue: false))
      ..add(DiagnosticsProperty<bool>('busy', busy, defaultValue: false))
      ..add(DiagnosticsProperty<bool>('showBusy', showBusy, defaultValue: true))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<AlignmentGeometry>(
          'alignment',
          alignment,
          defaultValue: AlignmentDirectional.centerStart,
        ),
      )
      ..add(
        EnumProperty<NeumorphicButtonSize>(
          'size',
          size,
          defaultValue: NeumorphicButtonSize.medium,
        ),
      )
      ..add(
        DiagnosticsProperty<bool>(
          'isDestructiveAction',
          isDestructiveAction,
          defaultValue: false,
        ),
      )
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<bool>('autofocus', autofocus, defaultValue: false),
      );
  }
}

/// Words that go somewhere: text colour with a printed underline, so the underline stays when shadows tint out.
///
/// ```dart
/// NeumorphicLink(onPressed: () {}, child: Text('Details'))
/// ```
class NeumorphicLink extends StatelessWidget {
  /// Creates a [NeumorphicLink].
  const NeumorphicLink({
    required this.child,
    super.key,
    this.autofocus = false,
    this.onPressed,
    this.focusNode,
    this.alignment = AlignmentDirectional.centerStart,
    this.busy = false,
    this.showBusy = true,
    this.leading,
    this.style,
  });

  /// State-resolved content, padding and optional surface styling, before the
  /// quiet-button and general button themes. The default remains an underlined
  /// link; fill, side, edge or shape can give it an explicit surface.
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `alignment`, `textStyle`, `iconSize`,
  /// `mouseCursor`, `depth`, `shadows`, `tapTargetSize`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final NeumorphicStyle? style;

  /// The link's text: any widget; a `Text` is drawn in the link's own lettering.
  final Widget child;

  /// Placement of a hugging surface inside a wider slot.
  final AlignmentGeometry alignment;

  /// Whether an operation is in progress and activation is blocked.
  final bool busy;

  /// Whether the busy state displays its progress indicator.
  final bool showBusy;

  /// Optional content before the main text.
  final Widget? leading;

  /// The link's keyboard focus.
  final FocusNode? focusNode;

  /// Called when the item is activated.
  final VoidCallback? onPressed;

  /// Whether the control takes focus when it first appears.
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final themeStyle = NeumorphicStyle.layered([
      t.textButtonStyle,
      t.buttonStyle,
    ]);
    // Bare words have no face to sink: the press shows in the underline, keyboard focus lifts the words' small
    // corner off the wall, and a dead link goes quiet as a dead button does. A style that gives the link a face gets a
    // button's press and lift back.
    final idle = neumorphicStyleOf([style, themeStyle], <WidgetState>{});
    final faced =
        idle.backgroundColor != null ||
        idle.side != null ||
        idle.sideColor != null ||
        idle.shape != null;
    final disabled = onPressed == null && !busy;
    return Align(
      alignment: alignment,
      widthFactor: 1,
      heightFactor: 1,
      child: NeumorphicTap(
        autofocus: autofocus,
        style: style,
        themeStyle: themeStyle,
        shape: faced ? null : t.shapes.corner(4),
        pressRelief: faced,
        onPressed: busy ? null : onPressed,
        enabled: busy ? onPressed != null : null,
        semanticValue: busy && showBusy
            ? NeumorphicLocalizations.of(context).loading
            : null,
        semanticLabel: neumorphicStringOf(child),
        focusNode: focusNode,
        child: LayoutBuilder(
          builder: (context, box) {
            final states = NeumorphicStatesScope.of(context);
            final look = neumorphicStyleOf([style, themeStyle], states);
            // A link is live: its words in the pigment's ink (law 5), its underline quiet until pressed.
            final ink = look.foregroundColor ?? t.colors.pigmentText;
            final words = t.textTheme.caption
                .copyWith(
                  color: t.colors.pigmentText,
                  fontWeight: FontWeight.w700,
                  decoration: TextDecoration.underline,
                  decorationColor:
                      !faced && states.contains(WidgetState.pressed)
                      ? ink
                      : t.colors.quiet,
                )
                .merge(look.textStyle)
                .copyWith(color: ink);
            final padding =
                look.padding(Directionality.of(context)) ?? EdgeInsets.zero;
            final border = neumorphicCut(
              context,
              look,
              neumorphicInlineRoleShape(
                    context,
                    shape: null,
                    text: neumorphicStringOf(child) ?? '',
                    textStyle: words,
                    width: box.maxWidth,
                    padding: padding,
                    beside: leading == null ? 0 : (look.iconSize ?? 18) + 6,
                  ) ??
                  NeumorphicRoundedBorder(radius: t.shapes.control),
            );
            final hasFace =
                look.backgroundColor != null ||
                look.side != null ||
                look.sideColor != null ||
                look.shape != null;
            return AnimatedNeumorphicShape(
              shape: border,
              builder: (context, animated) {
                final frame = animated ?? border;
                final inset = hasFace
                    ? frame.dimensions.resolve(Directionality.of(context))
                    : EdgeInsets.zero;
                Widget content = Padding(
                  padding: padding + inset,
                  child: _busyContent(
                    NeumorphicOutOfUse(
                      off: disabled,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (leading != null) ...[
                            IconTheme.merge(
                              data: IconThemeData(
                                color: ink,
                                size: look.iconSize,
                              ),
                              child: leading!,
                            ),
                            const SizedBox(width: 6),
                          ],
                          // As wide as its longest line: a child that wraps would take the whole width, and its glyph
                          // stand stranded at the key's start while the lines centred.
                          Flexible(
                            child: neumorphicText(
                              child,
                              style: words,
                              textWidthBasis: TextWidthBasis.longestLine,
                            ),
                          ),
                        ],
                      ),
                    ),
                    busy && showBusy,
                    ink,
                  ),
                );
                if (look.minimumSize != null) {
                  content = ConstrainedBox(
                    constraints: BoxConstraints(
                      minWidth: look.minimumSize!.width,
                      minHeight: look.minimumSize!.height,
                    ),
                    child: content,
                  );
                }
                if (hasFace) {
                  content = DecoratedBox(
                    decoration: ShapeDecoration(
                      color: look.backgroundColor,
                      shape: frame.copyWith(
                        side:
                            look.side ??
                            (look.sideColor == null
                                ? BorderSide.none
                                : BorderSide(
                                    color: look.sideColor!,
                                    width: neumorphicEdgeWidth,
                                  )),
                      ),
                    ),
                    child: content,
                  );
                }
                return content;
              },
            );
          },
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(DiagnosticsProperty<Widget>('child', child))
      ..add(
        DiagnosticsProperty<AlignmentGeometry>(
          'alignment',
          alignment,
          defaultValue: AlignmentDirectional.centerStart,
        ),
      )
      ..add(DiagnosticsProperty<bool>('busy', busy, defaultValue: false))
      ..add(DiagnosticsProperty<bool>('showBusy', showBusy, defaultValue: true))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(
        DiagnosticsProperty<bool>('autofocus', autofocus, defaultValue: false),
      );
  }
}

/// A round moulded key: a stepper's, a transport's, a way back. An object, so it stays round. [selected] latches it: pressed, with
/// the pigment in its glyph and a tint under it.
///
/// ```dart
/// NeumorphicRoundButton(Icon(NeumorphicGlyphs.plus), size: 52, semanticLabel: 'Up', onPressed: () {})
/// ```
class NeumorphicRoundButton extends StatelessWidget {
  /// Creates a [NeumorphicRoundButton].
  const NeumorphicRoundButton(
    this.icon, {
    this.badge,
    this.badgeLabel,
    super.key,
    this.focusNode,
    this.autofocus = false,
    this.size = 44,
    this.iconSize,
    this.semanticLabel,
    this.selected = false,
    this.onPressed,
    this.style,
  }) : assert(size > 0),
       assert((iconSize ?? 1) > 0),
       _filled = false,
       _states = null;

  /// The plain key's surface for a ui_core behaviour that holds the press itself (a number field's step keys): no
  /// pressable, no focus and no node of its own; [states] are the behaviour's, pressed sinking it and disabled laying
  /// it flat.
  const NeumorphicRoundButton._driven(
    this.icon,
    Set<WidgetState> this._states, {
    this.style,
  }) : _filled = false,
       badge = null,
       badgeLabel = null,
       focusNode = null,
       autofocus = false,
       size = 44,
       iconSize = null,
       semanticLabel = null,
       selected = false,
       onPressed = null;

  /// The act as a round key: the pigment-filled cap with [icon] alone, for a phone's top or a row with no space for the
  /// word; [semanticLabel] is read out, never drawn. [size] is the surface's diameter: 36, 48 or 56. Out of use (no
  /// [onPressed]) it lays its pigment down and stands as a plain cap out of use.
  ///
  /// ```dart
  /// NeumorphicRoundButton.filled(Icon(NeumorphicGlyphs.power), semanticLabel: 'Turn off', onPressed: () {})
  /// ```
  const NeumorphicRoundButton.filled(
    this.icon, {
    super.key,
    this.focusNode,
    this.autofocus = false,
    required String this.semanticLabel,
    this.size = 48,
    this.onPressed,
    this.style,
  }) : assert(size > 0),
       badge = null,
       badgeLabel = null,
       iconSize = null,
       selected = false,
       _filled = true,
       _states = null;

  final bool _filled;

  /// The driven surface's states ([NeumorphicRoundButton._driven]); null for a key that is its own pressable.
  final Set<WidgetState>? _states;

  bool get _off => _states?.contains(WidgetState.disabled) ?? onPressed == null;

  /// State-resolved visual overrides before the component theme.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth`, `shadows` and
  /// `tapTargetSize`.
  final NeumorphicStyle? style;

  /// The glyph displayed with the content.
  final Widget icon;

  /// The surface diameter in logical pixels; the hit target may be larger.
  final double size;

  /// The glyph size in logical pixels; null uses the component default.
  final double? iconSize;

  /// The accessible name of the icon action.
  final String? semanticLabel;

  /// Whether to emphasize the active state with the pigment colour.
  final bool selected;

  /// Called when the item is activated.
  final VoidCallback? onPressed;

  /// A small count at its shoulder, on the pigment: something is waiting.
  final Widget? badge;

  /// Spoken value for the decorative badge.
  final String? badgeLabel;

  /// An optional focus node for the control; it uses its own when null.
  final FocusNode? focusNode;

  /// Whether the control takes focus when it first appears.
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    // Out of use, the act's cap lays its pigment down and stands as a plain cap out of use (law 3), at the act's
    // diameter with the act's glyph, so it keeps its place.
    if (_filled && onPressed != null) {
      return _ActButton(
        focusNode: focusNode,
        autofocus: autofocus,
        Text(semanticLabel ?? ''),
        icon: icon,
        round: true,
        size: _capSize(size),
        onPressed: onPressed,
        style: style,
      );
    }
    final t = NeumorphicTheme.of(context);
    final c = t.colors;
    final act = _filled
        ? _ActMeasures(
            context,
            _capSize(size),
            neumorphicStyleOf(
              [style, _actTheme(t)],
              const {WidgetState.disabled},
            ),
          )
        : null;
    final rest = neumorphicStyleOf(
      [style, t.iconButtonStyle],
      {if (selected) WidgetState.selected, if (_off) WidgetState.disabled},
    );
    double faceMinimum(RawStyleOf look) =>
        act?.diameter ??
        math.max(
          t.density.height(size),
          math.max(
            (look.iconSize ??
                    iconSize ??
                    (t.density.height(size) * .46).clamp(18, 28)) *
                math.sqrt2,
            math.max(
              look.minimumSize?.width ?? 0,
              look.minimumSize?.height ?? 0,
            ),
          ),
        );
    // The tap is the button's own size wherever it stands: a row that hands it its whole width still gets the lift
    // round the face, not round the room. The merge keeps the button's one spoken node at its own root.
    // Laid out at its target: the press, the spoken node and the box are one. The face stands on the start keyline
    // unless its slot says otherwise (NeumorphicFacePlace).
    final place = NeumorphicSurfacePlace.of(context);
    final driven = _states;
    final face = Builder(
      builder: (context) {
        final states = {
          ...NeumorphicStatesScope.of(context),
          if (selected) WidgetState.selected,
        };
        final look = neumorphicStyleOf([style, t.iconButtonStyle], states);
        final faceSize = faceMinimum(look);
        var shape = look.shape ?? t.shapes.circle();
        if (shape is NeumorphicBorder) {
          shape = shape.fit(Size.square(faceSize));
        }
        final glyph = Center(
          child: neumorphicIconSlot(
            icon,
            size:
                act?.capGlyph ??
                look.iconSize ??
                iconSize ??
                (faceSize * .46).clamp(18, 28).toDouble(),
            color:
                look.foregroundColor ??
                (selected ? c.pigmentTextOnTint : c.text),
          ),
        );
        // Out of use it reads as the buttons do: a shallow relief, its ink quiet.
        final body = NeumorphicOutOfUse(
          off: _off,
          child: SizedBox.square(
            dimension: faceSize,
            child: TweenAnimationBuilder<double>(
              tween: Tween(
                end: !selected && states.contains(WidgetState.pressed) ? 1 : 0,
              ),
              duration: NeumorphicMotion.of(context).press,
              curve: NeumorphicMotion.of(context).enter,
              builder: (context, depression, child) => NeumorphicSurface(
                cast: selected
                    ? NeumorphicSurfaceLevel.groove
                    : NeumorphicSurfaceLevel.part,
                style: style,
                themeStyle: t.iconButtonStyle,
                shape: shape,
                states: states,
                outlined: true,
                round: true,
                live: selected,
                depression: depression,
                child: child,
              ),
              child: glyph,
            ),
          ),
        );
        // The bead keeps its place on the face wherever the face stands in its target.
        final beadEnd =
            -6 -
            place.start * (_keyBox(context, faceSize, size) - faceSize) / 2;
        return neumorphicOwnSize(
          width: _keyBox(context, faceSize, size),
          height: _keyBox(context, faceSize, size),
          child: badge == null
              ? Align(alignment: place, child: body)
              : Stack(
                  clipBehavior: Clip.none,
                  fit: StackFit.expand,
                  children: [
                    // The count is a bead of the wall with its figure in the ink, as NeumorphicBadge's:
                    // pigment is never a body of its own (law 5). It is cast in one piece with its key (law 4):
                    // its shadow lies under the key, so it never falls on the key's face, and its face comes
                    // over the key's. Large text grows it only so far, so it never swallows the key it counts
                    // for.
                    PositionedDirectional(
                      top: -4,
                      end: beadEnd,
                      child: MediaQuery.withClampedTextScaling(
                        maxScaleFactor: 1.4,
                        child: CustomPaint(
                          painter: _KeyBeadPainter(
                            under: true,
                            t.shapes.capsule,
                            c,
                            neumorphicElevation(t, look),
                            NeumorphicFlatScope.of(context),
                          ),
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(
                              minWidth: 18,
                              minHeight: 18,
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 5,
                              ),
                              child: Center(
                                widthFactor: 1,
                                heightFactor: 1,
                                child: ExcludeSemantics(
                                  child: Opacity(
                                    opacity: 0,
                                    child: neumorphicLabel(
                                      neumorphicText(
                                        badge!,
                                        style: t.textTheme.micro.copyWith(
                                          fontWeight: FontWeight.w700,
                                          height: 18 / 12,
                                          color: c.text,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Align(alignment: place, child: body),
                    // Its face over the key's, its figure in the ink.
                    PositionedDirectional(
                      top: -4,
                      end: beadEnd,
                      child: MediaQuery.withClampedTextScaling(
                        maxScaleFactor: 1.4,
                        child: CustomPaint(
                          painter: _KeyBeadPainter(
                            under: false,
                            t.shapes.capsule,
                            c,
                            neumorphicElevation(t, look),
                            NeumorphicFlatScope.of(context),
                          ),
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(
                              minWidth: 18,
                              minHeight: 18,
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 5,
                              ),
                              child: Center(
                                widthFactor: 1,
                                heightFactor: 1,
                                child: ExcludeSemantics(
                                  child: neumorphicLabel(
                                    neumorphicText(
                                      badge!,
                                      style: t.textTheme.micro.copyWith(
                                        fontWeight: FontWeight.w700,
                                        height: 18 / 12,
                                        color: c.text,
                                      ),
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
                ),
        );
      },
    );
    return _padded(
      context,
      faceMinimum(rest),
      alignment: place,
      box: _keyBox(context, faceMinimum(rest), size),
      MergeSemantics(
        child: Align(
          alignment: AlignmentDirectional.topStart,
          widthFactor: 1,
          heightFactor: 1,
          child: driven == null
              ? NeumorphicTap(
                  focusNode: focusNode,
                  autofocus: autofocus,
                  // The face draws its own depression.
                  pressRelief: false,
                  style: style,
                  themeStyle: t.iconButtonStyle,
                  shape: t.shapes.circle(),
                  onPressed: onPressed,
                  semanticLabel: semanticLabel,
                  semanticValue: badgeLabel ?? neumorphicStringOf(badge),
                  focusSize: Size.square(faceMinimum(rest)),
                  surfaceAlignment: place,
                  selected: selected ? true : null,
                  round: true,
                  child: face,
                )
              // ui_core's step key says nothing to the pointer: the face says it acts, as the look's own keys do.
              : MouseRegion(
                  cursor: _off ? MouseCursor.defer : SystemMouseCursors.click,
                  child: NeumorphicStatesScope(states: driven, child: face),
                ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(DiagnosticsProperty<Widget>('icon', icon))
      ..add(DoubleProperty('size', size, defaultValue: 44))
      ..add(DoubleProperty('iconSize', iconSize, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<bool>('selected', selected, defaultValue: false),
      )
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(DiagnosticsProperty<Widget>('badge', badge, defaultValue: null))
      ..add(StringProperty('badgeLabel', badgeLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<bool>('autofocus', autofocus, defaultValue: false),
      );
  }
}

/// A key's count: a small bead cast in one piece with its key. [under] it casts and fills (under the key, so its
/// shadow never falls on the key's surface); over it only lays its surface.
class _KeyBeadPainter extends CustomPainter {
  const _KeyBeadPainter(
    this.border,
    this.c,
    this.elevation,
    this.flat, {
    required this.under,
  });
  final bool under;
  final ShapeBorder border;
  final NeumorphicColors c;
  final NeumorphicReliefDepth elevation;
  final bool flat;

  @override
  void paint(Canvas canvas, Size size) {
    final box = Offset.zero & size;
    final face = LinearGradient(
      begin: c.light,
      end: -c.light,
      colors: [c.surfaceStart, c.surfaceEnd],
    ).createShader(box);
    final path = border.getOuterPath(box);
    if (!under) {
      canvas.drawPath(path, Paint()..shader = face);
      return;
    }
    neumorphicPaintRaised(
      canvas,
      path,
      c,
      light: (const Offset(-1.5, -1.5), 3),
      dark: (const Offset(1.5, 1.5), 4),
      surface: face,
      flat: flat,
      elevation: elevation,
    );
  }

  @override
  bool shouldRepaint(_KeyBeadPainter old) =>
      old.under != under ||
      old.border != border ||
      old.c != c ||
      old.elevation != elevation ||
      old.flat != flat;
}

/// A labelled icon on a round moulded button.
///
/// ```dart
/// NeumorphicIconButton(Icon(NeumorphicGlyphs.plus), semanticLabel: 'Add', onPressed: add)
/// ```
class NeumorphicIconButton extends StatelessWidget {
  /// Creates a [NeumorphicIconButton].
  const NeumorphicIconButton(
    this.icon, {
    super.key,
    this.focusNode,
    this.autofocus = false,
    required this.semanticLabel,
    this.onPressed,
    this.size = 44,
    this.iconSize,
    this.badge,
    this.badgeLabel,
    this.selected = false,
    this.style,
  }) : assert(size > 0),
       assert((iconSize ?? 1) > 0);

  /// State-resolved visual overrides before the component theme.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth`, `shadows` and
  /// `tapTargetSize`.
  final NeumorphicStyle? style;

  /// The glyph displayed with the content.
  final Widget icon;

  /// The accessible name of the icon action.
  final String semanticLabel;

  /// Called when the item is activated.
  final VoidCallback? onPressed;

  /// The surface diameter in logical pixels; the hit target may be larger.
  final double size;

  /// The glyph size in logical pixels; null uses the component default.
  final double? iconSize;

  /// Optional short text displayed over the icon.
  final Widget? badge;

  /// Spoken value for the decorative badge.
  final String? badgeLabel;

  /// Whether this item is selected.
  final bool selected;

  /// An optional focus node for the control; it uses its own when null.
  final FocusNode? focusNode;

  /// Whether the control takes focus when it first appears.
  final bool autofocus;

  @override
  Widget build(BuildContext context) => NeumorphicRoundButton(
    focusNode: focusNode,
    autofocus: autofocus,
    icon,
    style: style,
    semanticLabel: semanticLabel,
    onPressed: onPressed,
    size: size,
    iconSize: iconSize,
    badge: badge,
    badgeLabel: badgeLabel,
    selected: selected,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(DiagnosticsProperty<Widget>('icon', icon))
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(DoubleProperty('size', size, defaultValue: 44))
      ..add(DoubleProperty('iconSize', iconSize, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('badge', badge, defaultValue: null))
      ..add(StringProperty('badgeLabel', badgeLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<bool>('selected', selected, defaultValue: false),
      )
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<bool>('autofocus', autofocus, defaultValue: false),
      );
  }
}

/// A short raised chip: a fact, a filter, a quick reply. Height 36, radius 10. [selected]: pressed, in heavier text colour, its icon in
/// the pigment, or an LED when it has none.
///
/// ```dart
/// NeumorphicChip(label: Text('All secure'), icon: Icon(NeumorphicGlyphs.shieldCheck), live: true)
/// ```
class NeumorphicChip extends StatelessWidget {
  /// Creates a [NeumorphicChip].
  const NeumorphicChip({
    required this.label,
    super.key,
    this.focusNode,
    this.autofocus = false,
    this.icon,
    this.leading,
    this.trailingIcon,
    this.onPressed,
    this.onDeleted,
    this.deleteLabel,
    this.isEnabled = true,
    this.selected = false,
    this.live = false,
    this.dense = false,
    this.style,
  });

  /// The text identifying this item or control.
  final Widget label;

  /// The glyph displayed with the content.
  final Widget? icon;

  /// An optional glyph after the label.
  final Widget? trailingIcon;

  /// Optional content before the main text.
  final Widget? leading;

  /// Called when the item is activated.
  final VoidCallback? onPressed;

  /// Called by the separate delete target when deletion is offered.
  final VoidCallback? onDeleted;

  /// The accessible label of the delete target; null uses localizations.
  final String? deleteLabel;

  /// Whether the control accepts user interaction.
  final bool isEnabled;

  /// Whether this item is selected.
  final bool selected;

  /// Whether to emphasize the active state with the pigment colour.
  final bool live;

  /// Whether to use the compact chip surface.
  final bool dense;

  /// State-resolved surface, text, outline and spacing, before the chip theme.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth`, `shadows` and
  /// `tapTargetSize`.
  final NeumorphicStyle? style;

  /// An optional focus node for the control; it uses its own when null.
  final FocusNode? focusNode;

  /// Whether the control takes focus when it first appears.
  final bool autofocus;

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: _build);
  Widget _build(BuildContext context, BoxConstraints box) {
    final t = NeumorphicTheme.of(context);
    final c = t.colors;

    final pad = EdgeInsetsDirectional.fromSTEB(
      leading != null || icon != null || selected ? 12 : (dense ? 12 : 14),
      0,
      trailingIcon != null ? 10 : (dense ? 12 : 14),
      0,
    ).resolve(Directionality.of(context));
    final padding = t.density.padding(pad);
    final rest = neumorphicStyleOf(
      [style, t.chipStyle],
      {
        if (selected) WidgetState.selected,
        if (!isEnabled) WidgetState.disabled,
      },
    );
    final shape = neumorphicInlineRoleShape(
      context,
      shape: t.shapes.capsule,
      text: neumorphicStringOf(label) ?? '',
      textStyle: t.textTheme.caption
          .copyWith(fontWeight: selected ? FontWeight.w700 : FontWeight.w600)
          .merge(rest.textStyle),
      width: box.hasBoundedWidth ? box.maxWidth : double.infinity,
      padding: rest.padding(Directionality.of(context)) ?? padding,
      beside:
          (leading != null || icon != null || selected
              ? (rest.iconSize ?? 18) + 8
              : 0) +
          (trailingIcon != null ? (rest.iconSize ?? 18) + 8 : 0) +
          (onDeleted != null
              ? NeumorphicChromeMetrics.targetOf(context).width
              : 0),
    );
    final states = <WidgetState>{
      if (selected) WidgetState.selected,
      if (!isEnabled || (onPressed == null && onDeleted == null))
        WidgetState.disabled,
    };
    Widget content(BuildContext context, RawStyleOf look) {
      final pigment = selected || live;
      final words = t.textTheme.caption
          .copyWith(
            fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
            color: pigment ? c.text : c.textSecondary,
          )
          .merge(look.textStyle)
          .copyWith(color: look.foregroundColor);
      final mark =
          leading ??
          (icon != null
              ? neumorphicIconSlot(
                  icon,
                  size: look.iconSize ?? 18,
                  color:
                      look.foregroundColor ??
                      (pigment ? c.pigment : c.textSecondary),
                )
              : selected
              ? const NeumorphicLed()
              : null);
      return ConstrainedBox(
        constraints: BoxConstraints(
          // A pill's cut-in counts towards the chip's height, not on top of it.
          minHeight: math.max(
            0.0,
            t.density.height(dense ? 32 : 36) -
                (shape?.dimensions.resolve(Directionality.of(context)) ??
                        EdgeInsets.zero)
                    .vertical,
          ),
        ),
        child: Center(
          widthFactor: 1,
          heightFactor: 1,
          child: NeumorphicFitRow(
            fill: mark != null ? 1 : 0,
            gap: 8,
            shrink: true,
            children: [
              ?mark,
              neumorphicLabel(
                neumorphicText(label, style: dense ? words.tabular : words),
              ),
              if (trailingIcon != null)
                neumorphicIconSlot(
                  trailingIcon,
                  size: look.iconSize ?? 18,
                  color: look.foregroundColor ?? c.textSecondary,
                ),
            ],
          ),
        ),
      );
    }

    Widget inner(BuildContext context) => content(
      context,
      neumorphicStyleOf(
        [style, t.chipStyle],
        {...NeumorphicStatesScope.of(context), ...states},
      ),
    );
    Widget face;
    if (onDeleted != null) {
      // One row, one height: a removable chip's face is as tall as any chip's. Its two keys (the chip's own press and
      // the cross) keep the platform's target in the reach round the face, as a plain chip's does, not by growing it.
      final dims =
          shape?.dimensions.resolve(Directionality.of(context)) ??
          EdgeInsets.zero;
      // The words as laid out beside the cross: in a narrow room they may wrap, and the band then grows to hold them.
      final words = TextPainter(
        text: TextSpan(
          text: neumorphicStringOf(label) ?? '',
          style: t.textTheme.caption
              .copyWith(
                fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
              )
              .merge(rest.textStyle),
        ),
        textScaler: MediaQuery.textScalerOf(context),
        textDirection: Directionality.of(context),
      );
      words.layout(
        maxWidth: math.max(
          0.0,
          (box.hasBoundedWidth ? box.maxWidth : double.infinity) -
              NeumorphicChromeMetrics.targetOf(context).width -
              padding.horizontal -
              dims.horizontal -
              (leading != null || icon != null || selected
                  ? (rest.iconSize ?? 18) + 8
                  : 0) -
              (trailingIcon != null ? (rest.iconSize ?? 18) + 8 : 0),
        ),
      );
      final band = math.max(
        words.height,
        MediaQuery.textScalerOf(context).scale(
          math.max(0.0, t.density.height(dense ? 32 : 36) - dims.vertical),
        ),
      );
      words.dispose();
      // The chip is laid out at its target's height, and a press anywhere in it (above or below the face, or on its
      // rim) lands on the face's middle line at its own x: on the words' part or the cross, each a touch-floor target in the
      // band. Each speaks for its own part: the words' node outlined the cross too, which a press there never reached.
      face = NeumorphicReach(
        height: NeumorphicChromeMetrics.targetOf(context).height,
        inset: math.max(dims.left, dims.right) + .5,
        child: NeumorphicSurface(
          cast: selected
              ? NeumorphicSurfaceLevel.groove
              : NeumorphicSurfaceLevel.part,
          style: style,
          themeStyle: t.chipStyle,
          shape: shape,
          states: states,
          outlined: true,
          radius: t.shapes.chip,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: band),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: NeumorphicTallTarget(
                    height: NeumorphicChromeMetrics.targetOf(context).height,
                    child: Semantics(
                      container: true,
                      button: onPressed != null,
                      enabled: isEnabled,
                      selected: selected,
                      label: neumorphicStringOf(label),
                      onTap: isEnabled ? onPressed : null,
                      child: ExcludeSemantics(
                        child: NeumorphicTap(
                          focusNode: focusNode,
                          autofocus: autofocus,
                          onPressed: isEnabled ? onPressed : null,
                          style: style,
                          themeStyle: t.chipStyle,
                          shape: shape,
                          semanticLabel: neumorphicStringOf(label),
                          selected: selected,
                          radius: t.shapes.chip,
                          child: Padding(
                            padding: padding,
                            child: Builder(builder: inner),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                // The cross is the chip's own face at its end, sinking where it is pressed as the words' part does: a
                // raised key on the raised chip would stand one bump on another (law 4). Its target is the platform's,
                // reaching past the band up and down.
                NeumorphicTallTarget(
                  height: NeumorphicChromeMetrics.targetOf(context).height,
                  child: NeumorphicTap(
                    onPressed: isEnabled ? onDeleted : null,
                    semanticLabel:
                        deleteLabel ??
                        '${NeumorphicLocalizations.of(context).delete} '
                            '${neumorphicStringOf(label) ?? ''}',
                    style: style,
                    themeStyle: t.chipStyle,
                    shape: shape,
                    radius: t.shapes.chip,
                    child: SizedBox(
                      width: NeumorphicChromeMetrics.targetOf(context).width,
                      height: band,
                      child: neumorphicGlyph(
                        context,
                        RawGlyph.close,
                        size: 16,
                        color: isEnabled ? c.textSecondary : c.textTertiary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    } else {
      face = _Moulded(
        focusNode: focusNode,
        autofocus: autofocus,
        onPressed: isEnabled ? onPressed : null,
        label: neumorphicStringOf(label),
        selected: selected,
        style: style,
        themeStyle: t.chipStyle,
        shape: shape,
        radius: t.shapes.chip,
        padding: padding,
        builder: (context, look) =>
            content(context, look.at({...look.states, ...states})),
      );
    }
    return Align(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: 1,
      heightFactor: 1,
      child: NeumorphicOutOfUse(off: !isEnabled, child: face),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('label', label))
      ..add(DiagnosticsProperty<Widget>('icon', icon, defaultValue: null))
      ..add(
        DiagnosticsProperty<Widget>(
          'trailingIcon',
          trailingIcon,
          defaultValue: null,
        ),
      )
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(ObjectFlagProperty<VoidCallback>.has('onDeleted', onDeleted))
      ..add(StringProperty('deleteLabel', deleteLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<bool>('isEnabled', isEnabled, defaultValue: true),
      )
      ..add(
        DiagnosticsProperty<bool>('selected', selected, defaultValue: false),
      )
      ..add(DiagnosticsProperty<bool>('live', live, defaultValue: false))
      ..add(DiagnosticsProperty<bool>('dense', dense, defaultValue: false))
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'style',
          style,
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
        DiagnosticsProperty<bool>('autofocus', autofocus, defaultValue: false),
      );
  }
}

/// One of a bank's push buttons.
class NeumorphicLatch {
  /// Creates a [NeumorphicLatch].
  const NeumorphicLatch({required this.label, this.icon, this._value});

  /// The text identifying this item or control.
  final Widget label;

  /// The stable value returned when this option is selected.
  final String? _value;

  /// Its value: the one given, else its label's text.
  String get value => _value ?? neumorphicStringOf(label) ?? '';

  /// The glyph displayed with the content.
  final Widget? icon;
}

/// A bank of latching push buttons: one is in. Pressed AND pigment AND heavier text: its icon in the pigment, or an LED when it
/// has none, so the latched one reads with no shadow at all. The bank's radius is 12, its caps' 8. A screen reader
/// meets the bank as a radio group and each cap as a radio of it, checked when in.
///
/// ```dart
/// NeumorphicLatchGroup(options: const [NeumorphicLatch(label: Text('Day')), NeumorphicLatch(label: Text('Week'))], value: 'Day', onChanged: (v) {})
/// ```
class NeumorphicLatchGroup extends StatelessWidget {
  /// Creates a [NeumorphicLatchGroup].
  const NeumorphicLatchGroup({
    super.key,
    required this.options,
    this.value,
    this.onChanged,
    this.style,
  });

  /// The available latch options, in display order.
  final List<NeumorphicLatch> options;

  /// The value of the selected option, or null for no selection.
  final String? value;

  /// Reports a user-requested value change; update the supplied value to reflect it.
  final ValueChanged<String>? onChanged;

  /// State-resolved caps and text, before the segmented-button theme.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth`, `shadows` and
  /// `tapTargetSize`.
  final NeumorphicStyle? style;
  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context), c = t.colors;
    if (options.isEmpty) return const SizedBox.shrink();
    final bank = neumorphicStyleOf([style, t.segmentedButtonStyle], const {});
    final padding =
        bank.padding(Directionality.of(context)) ??
        t.density.padding(const EdgeInsets.symmetric(horizontal: 6));
    final words = t.textTheme.caption
        .copyWith(fontWeight: FontWeight.w700)
        .merge(bank.textStyle);
    var need = NeumorphicChromeMetrics.targetOf(context).width;
    for (final o in options) {
      need = math.max(
        need,
        _wholeWidth(
              neumorphicStringOf(o.label) ?? '',
              words,
              MediaQuery.textScalerOf(context),
            ) +
            (o.icon != null ? (bank.iconSize ?? 18) + 7 : 30) +
            padding.horizontal,
      );
    }
    final chosen = options.indexWhere((o) => o.value == value);
    Widget cap(NeumorphicLatch o) {
      final on = o.value == value;
      return Builder(
        builder: (context) {
          final cell = NeumorphicCellScope.of(context);
          return NeumorphicTap(
            onPressed: onChanged == null ? null : () => onChanged!(o.value),
            style: style,
            themeStyle: t.segmentedButtonStyle,
            shape: cell.border,
            focusReach: .5,
            pressRelief: !on,
            semanticLabel: neumorphicStringOf(o.label),
            selected: on,
            checked: on,
            inMutuallyExclusiveGroup: true,
            button: false,
            child: NeumorphicCellSurface(
              child: Builder(
                builder: (context) {
                  final states = {
                    ...NeumorphicStatesScope.of(context),
                    if (on) WidgetState.selected,
                    if (onChanged == null) WidgetState.disabled,
                  };
                  final look = neumorphicStyleOf([
                    style,
                    t.segmentedButtonStyle,
                  ], states);
                  // One weight in both states: a chosen label never reflows or moves.
                  final label = t.textTheme.caption
                      .copyWith(
                        fontWeight: FontWeight.w700,
                        color: on ? c.text : c.textSecondary,
                      )
                      .merge(look.textStyle)
                      .copyWith(color: look.foregroundColor);
                  final mark = o.icon != null
                      ? neumorphicIconSlot(
                          o.icon,
                          size: look.iconSize ?? 18,
                          color:
                              look.foregroundColor ??
                              (on ? c.pigmentTextOnTint : c.textSecondary),
                        )
                      // A latch with no icon carries the pigment as an LED: latched reads with no shadow visible. Off has
                      // no LED, but keeps its room, so the label stands still when its latch is chosen.
                      : on
                      ? const NeumorphicLed()
                      : const SizedBox.square(dimension: 8);
                  Widget face = Padding(
                    padding: padding,
                    child: Center(
                      child: NeumorphicFitRow(
                        fill: 1,
                        gap: 7,
                        shrink: true,
                        children: [
                          mark,
                          neumorphicLabel(
                            neumorphicText(o.label, style: label),
                          ),
                          // The LED's room again after the words, so they stand on the cell's middle: with its room
                          // on one side only, Off and On sat 7 px past their centres beside a centred Auto.
                          if (o.icon == null)
                            const SizedBox.square(dimension: 8),
                        ],
                      ),
                    ),
                  );
                  if (look.backgroundColor != null) {
                    face = DecoratedBox(
                      decoration: ShapeDecoration(
                        color: look.backgroundColor,
                        shape: cell.border,
                      ),
                      child: face,
                    );
                  }
                  return face;
                },
              ),
            ),
          );
        },
      );
    }

    // One cap in at a time: a radio group to a screen reader, as ui_core's
    // RawSegmentedButton says a single choice.
    return Semantics(
      container: true,
      role: SemanticsRole.radioGroup,
      explicitChildNodes: true,
      child: NeumorphicCellBank(
        selected: chosen,
        minCellWidth: need,
        side: bank.side,
        edge: bank.sideColor,
        corners: bank.corners,
        naturalWidth: 390,
        // The tallest label at the cell's width: a label that wraps makes its row taller.
        contentHeight: (cellWidth) {
          var tallest = 0.0;
          for (final o in options) {
            final painter =
                TextPainter(
                  text: TextSpan(
                    text: neumorphicStringOf(o.label) ?? '',
                    style: words,
                  ),
                  textDirection: Directionality.of(context),
                  textScaler: MediaQuery.textScalerOf(context),
                )..layout(
                  maxWidth: math.max(
                    0,
                    cellWidth -
                        padding.horizontal -
                        (o.icon != null ? (bank.iconSize ?? 18) : 8) -
                        7,
                  ),
                );
            tallest = math.max(tallest, painter.height);
            painter.dispose();
          }
          return tallest + padding.vertical;
        },
        group: (bank) => NeumorphicOutOfUse(
          // Out of use (no onChanged) it reads as every control does: the bank shallow, its ink quiet.
          off: onChanged == null,
          child: bank,
        ),
        children: [for (final o in options) cap(o)],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<NeumorphicLatch>('options', options))
      ..add(StringProperty('value', value, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<String>>.has('onChanged', onChanged),
      )
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

/// A field's shell: a pressed groove with a 12-pixel radius.
/// The theme's high-contrast setting adds an explicit boundary.
///
/// ```dart
/// NeumorphicFieldBox(child: Text('A custom input'))
/// ```
class NeumorphicFieldBox extends StatelessWidget {
  /// Creates a [NeumorphicFieldBox].
  const NeumorphicFieldBox({
    super.key,
    required this.child,
    this.minHeight = 48,
    this.padding = const EdgeInsets.symmetric(horizontal: 14),
    this.style,
    this.states = const {},
    this.multiline = false,
    this.shape,
  }) : assert(minHeight >= 0);

  /// The content placed inside this component.
  final Widget child;

  /// The requested minimum height, before the platform target minimum.
  final double minHeight;

  /// Space between the surface and its content, before any shape inset.
  final EdgeInsetsGeometry padding;

  /// State-resolved shell slots, before textFieldStyle.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize`, `depth` and `shadows`.
  final NeumorphicStyle? style;

  /// Editing states in addition to a containing pressable's states.
  final Set<WidgetState> states;

  /// Tall inputs use the surface role, so stadiums cannot cut into paragraphs.
  final bool multiline;

  /// A specific role, such as a code cell's square mark.
  final OutlinedBorder? shape;
  @override
  Widget build(BuildContext context) {
    final padding = this.padding.resolve(Directionality.of(context));
    final t = NeumorphicTheme.of(context);
    // A press anywhere in the box reaches the words it holds (its side air included), as a TextField's decoration does.
    return NeumorphicEntryReach(
      child: NeumorphicSurface(
        cast: NeumorphicSurfaceLevel.groove,
        outlined: true,
        boundary: true,
        style: style,
        themeStyle: t.textFieldStyle,
        states: states,
        shape: shape,
        padding: t.density.padding(padding),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            // The density's control height, as a button's beside it: no floor of its own.
            minHeight: t.density.height(minHeight),
          ),
          // Several lines start at the top; the first stands where one line does.
          child: Align(
            alignment: multiline
                ? AlignmentDirectional.topStart
                : Alignment.center,
            heightFactor: 1,
            child: child,
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('minHeight', minHeight, defaultValue: 48))
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'padding',
          padding,
          defaultValue: const EdgeInsets.symmetric(horizontal: 14),
        ),
      )
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(
        IterableProperty<WidgetState>(
          'states',
          states,
          defaultValue: const <WidgetState>{},
        ),
      )
      ..add(
        DiagnosticsProperty<bool>('multiline', multiline, defaultValue: false),
      )
      ..add(
        DiagnosticsProperty<OutlinedBorder>('shape', shape, defaultValue: null),
      );
  }
}

/// A text input in Neumorphism's field: the look's groove around a bare editable, one line centred in it whatever the
/// platform, density or an app's input theme.
/// [maxLines] > 1 makes a note box; [trailing] holds a send button or a unit.
///
/// ```dart
/// NeumorphicTextField(hintText: 'A name', trailing: const Icon(NeumorphicGlyphs.search, size: 18))
/// ```
class NeumorphicTextField extends StatefulWidget {
  /// Creates a [NeumorphicTextField].
  const NeumorphicTextField({
    super.key,
    this.controller,
    this.initialValue,
    this.label,
    this.labelText,
    this.hint,
    this.hintText,
    this.helper,
    this.helperText,
    this.error,
    this.errorText,
    this.onChanged,
    this.onSubmitted,
    this.onEditingComplete,
    this.leading,
    this.trailing,
    this.maxLines = 1,
    this.counter,
    this.counterText,
    this.minHeight,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.inputFormatters,
    this.focusNode,
    this.autofocus = false,
    this.enabled = true,
    this.readOnly = false,
    this.obscureText = false,
    this.maxLength,
    this.revealLabels,
    this.style,
  }) : assert(maxLines > 0),
       assert(!obscureText || maxLines == 1);

  /// Visual shell and editable text slots, before textFieldStyle.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize`, `depth` and `shadows`.
  final NeumorphicStyle? style;

  /// An optional externally owned text controller.
  final TextEditingController? controller;

  /// The initial text when no controller is supplied.
  final String? initialValue;

  /// The label drawn over the field, in place of [labelText]'s text; a screen reader reads [labelText], or the
  /// label's text when it is a [Text].
  final Widget? label;

  /// The text identifying this item or control.
  final String? labelText;

  /// What the empty field shows, in place of [hintText], in the hint's lettering.
  final Widget? hint;

  /// Placeholder text shown when the input is empty.
  final String? hintText;

  /// The help drawn under the field, in place of [helperText]'s text; a screen reader reads [helperText], or the
  /// help's text when it is a [Text].
  final Widget? helper;

  /// Supporting text beneath the input.
  final String? helperText;

  /// The failure drawn under the field, in place of [errorText]'s text; the field is in error while either is
  /// given, and a screen reader reads [errorText], or the error's text when it is a [Text].
  final Widget? error;

  /// An error message displayed beneath the input.
  final String? errorText;

  /// The count or limit drawn under the field's end, in place of [counterText].
  final Widget? counter;

  /// Words describing the input count or limit.
  final String? counterText;

  /// Reports a user-requested value change; update the supplied value to reflect it.
  final ValueChanged<String>? onChanged;

  /// Called when the user submits the current text.
  final ValueChanged<String>? onSubmitted;

  /// Called when the user finishes editing.
  final VoidCallback? onEditingComplete;

  /// Optional content before the main text.
  final Widget? leading;

  /// Optional content after the editable text.
  final Widget? trailing;

  /// The number of visible input lines; values above one use the multiline role.
  final int maxLines;

  /// The maximum number of input characters, when specified.
  final int? maxLength;

  /// The requested minimum height, before the platform target minimum.
  final double? minHeight;

  /// The keyboard layout requested from the platform.
  final TextInputType? keyboardType;

  /// The action shown on the platform keyboard.
  final TextInputAction? textInputAction;

  /// Autofill purposes supplied to the platform text input.
  final Iterable<String>? autofillHints;

  /// Formatters applied to user edits in order.
  final List<TextInputFormatter>? inputFormatters;

  /// An optional externally owned focus node.
  final FocusNode? focusNode;

  /// Whether to request focus when first attached.
  final bool autofocus;

  /// Whether the control accepts user interaction.
  final bool enabled;

  /// Whether text can be selected but not edited.
  final bool readOnly;

  /// Whether to obscure the entered text.
  final bool obscureText;

  /// Caller-provided text for the password's show and hide actions.
  final (String show, String hide)? revealLabels;

  @override
  State<NeumorphicTextField> createState() => _NeumorphicTextFieldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<TextEditingController>(
          'controller',
          controller,
          defaultValue: null,
        ),
      )
      ..add(StringProperty('initialValue', initialValue, defaultValue: null))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('counter', counter, defaultValue: null))
      ..add(StringProperty('counterText', counterText, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('label', label, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('hint', hint, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('helper', helper, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('error', error, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<String>>.has('onChanged', onChanged),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<String>>.has(
          'onSubmitted',
          onSubmitted,
        ),
      )
      ..add(
        ObjectFlagProperty<VoidCallback>.has(
          'onEditingComplete',
          onEditingComplete,
        ),
      )
      ..add(IntProperty('maxLines', maxLines, defaultValue: 1))
      ..add(IntProperty('maxLength', maxLength, defaultValue: null))
      ..add(DoubleProperty('minHeight', minHeight, defaultValue: null))
      ..add(
        DiagnosticsProperty<TextInputType>(
          'keyboardType',
          keyboardType,
          defaultValue: null,
        ),
      )
      ..add(
        EnumProperty<TextInputAction>(
          'textInputAction',
          textInputAction,
          defaultValue: null,
        ),
      )
      ..add(
        IterableProperty<String>(
          'autofillHints',
          autofillHints,
          defaultValue: null,
        ),
      )
      ..add(
        IterableProperty<TextInputFormatter>(
          'inputFormatters',
          inputFormatters,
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
        DiagnosticsProperty<bool>('autofocus', autofocus, defaultValue: false),
      )
      ..add(DiagnosticsProperty<bool>('enabled', enabled, defaultValue: true))
      ..add(
        DiagnosticsProperty<bool>('readOnly', readOnly, defaultValue: false),
      )
      ..add(
        DiagnosticsProperty<bool>(
          'obscureText',
          obscureText,
          defaultValue: false,
        ),
      )
      ..add(
        DiagnosticsProperty<(String show, String hide)>(
          'revealLabels',
          revealLabels,
          defaultValue: null,
        ),
      );
  }
}

class _NeumorphicTextFieldState extends State<NeumorphicTextField> {
  bool _focused = false, _hovered = false;
  TextEditingController? _ownText;
  FocusNode? _ownFocus;

  TextEditingController get _text =>
      widget.controller ??
      (_ownText ??= TextEditingController(text: widget.initialValue));
  FocusNode get _focus =>
      widget.focusNode ??
      (_ownFocus ??= FocusNode(debugLabel: 'NeumorphicTextField'));

  @override
  void dispose() {
    _ownText?.dispose();
    _ownFocus?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.obscureText) return _field(context, null);
    // A password's show and hide is ui_core's (RawPasswordReveal): the eye's state, its words and the field's
    // obscuring; the look draws the eye.
    final words = NeumorphicLocalizations.of(context);
    return RawPasswordReveal(
      showLabel: widget.revealLabels?.$1 ?? words.showPassword,
      hideLabel: widget.revealLabels?.$2 ?? words.hidePassword,
      builder: _field,
    );
  }

  Widget _field(BuildContext context, RawPasswordDetails? reveal) {
    final t = NeumorphicTheme.of(context);
    // A form that says the field's words itself (a kit adapter) wraps the editable in them; else ui_core's decorator
    // reads the label, the help and the error on the input's node.
    final hooks = NeumorphicFieldHooks.maybeOf(context);
    final decorate = hooks?.decorate;
    final failureLine = hooks?.failureLine;
    final nameOnly = hooks?.nameOnly ?? false;
    final lines = hooks?.lines ?? true;
    final expanded = hooks?.expanded;
    final own = decorate == null;
    final states = <WidgetState>{
      // While its own list is open the well rests: the list shows where the keys are.
      if (_focused && !NeumorphicFieldListOpen.of(context)) WidgetState.focused,
      if (_hovered && widget.enabled) WidgetState.hovered,
      if (!widget.enabled) WidgetState.disabled,
      // Its own error, or the error of a field round it.
      if (widget.errorText != null ||
          widget.error != null ||
          RawInputDecorator.isErrorOf(context))
        WidgetState.error,
    };
    final look = neumorphicStyleOf([widget.style, t.textFieldStyle], states);
    final shape = look.shape;
    final text = neumorphicEntryStyle(
      t.textTheme.body
          .merge(look.textStyle)
          .copyWith(color: look.foregroundColor),
    );
    final hintStyle = text.copyWith(
      color: look.foregroundColor ?? t.colors.textTertiary,
    );
    final multi = widget.maxLines > 1;
    // The box's control height: one line is centred in it, and the first of several stands where that line does. Large
    // text keeps 8 px of well above and below its line: at twice the size a 48 well held its words edge to edge.
    final control = math.max(
      t.density.height(multi ? 48 : widget.minHeight ?? 48),
      neumorphicLineHeight(context, text) + 16,
    );
    // A number, a phone number, an address or a link is written left to right in any page, as the platforms enter
    // them: set in a right-to-left page's direction, '07700 900 412' read '412 900 07700'. It keeps the page's side.
    final rtl = Directionality.of(context) == TextDirection.rtl;
    // By index, so a number with options (a decimal point, a sign) counts as a number.
    final leftToRight =
        rtl &&
        const [
          TextInputType.number,
          TextInputType.phone,
          TextInputType.datetime,
          TextInputType.emailAddress,
          TextInputType.url,
        ].any((kind) => kind.index == widget.keyboardType?.index);
    // The editable is bare: the box is the look's, the spoken node the seat's;
    // the label, the box and the help are drawn in its builder, so a tap or a
    // long press anywhere on the field reaches it, as on Flutter's text field.
    return RawTextField(
      controller: _text,
      focusNode: _focus,
      autofocus: widget.autofocus,
      enabled: widget.enabled,
      readOnly: widget.readOnly,
      obscureText: reveal?.obscured ?? false,
      autocorrect: !widget.obscureText,
      enableSuggestions: !widget.obscureText,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      onEditingComplete: widget.onEditingComplete,
      // What Material's field laid under the look's words, the words winning.
      style: _materialBody.merge(text),
      keyboardType: widget.keyboardType,
      textDirection: leftToRight ? TextDirection.ltr : null,
      textAlign: leftToRight ? TextAlign.right : TextAlign.start,
      textInputAction: widget.textInputAction,
      autofillHints: widget.autofillHints,
      inputFormatters: [
        ...?widget.inputFormatters,
        if (widget.maxLength != null)
          LengthLimitingTextInputFormatter(widget.maxLength),
      ],
      minLines: widget.maxLines,
      maxLines: widget.maxLines,
      cursorColor: t.colors.text,
      cursorWidth: 1.5,
      hintText: own && widget.hint == null ? widget.hintText : null,
      keyboardAppearance: NeumorphicTheme.of(context).colors.dark
          ? Brightness.dark
          : Brightness.light,
      contextMenuBuilder: NeumorphicTextContextMenu.editable,
      selectionControls: NeumorphicTextSelectionControls.of(
        defaultTargetPlatform,
      ),
      magnifierConfiguration: NeumorphicTextMagnifier.configuration,
      builder: (context, details) {
        final hint = widget.hint != null
            ? DefaultTextStyle.merge(style: hintStyle, child: widget.hint!)
            : own && widget.hintText != null
            ? Text(
                widget.hintText!,
                style: hintStyle,
                textAlign: leftToRight ? TextAlign.right : TextAlign.start,
                // A box of several lines lets its hint take them: cut to
                // one, the notes' hint ended in an ellipsis in an empty
                // three-line box at large text.
                maxLines: widget.maxLines,
                overflow: TextOverflow.ellipsis,
              )
            : widget.hintText != null
            ? Text(widget.hintText!, style: hintStyle)
            : null;
        final editable = hint == null
            ? details.editableText
            : RawTextFieldHint(field: details, hint: hint);

        final input = NeumorphicEntrySeat(
          height: control,
          line: neumorphicLineHeight(context, text),
          lines: widget.maxLines,
          focusNode: _focus,
          // The seat is in the text field's builder: the field takes a press off
          // the text as one on it, placing the caret.
          enabled: false,
          maxLength: widget.maxLength,
          // One line's node is its reach round the whole box (below).
          node: multi,
          expanded: expanded,
          // One line stands on the seat's middle by its capitals (ui_core's RawCapCenter): caret, hint and taps move
          // with it. Several lines start at the top, where they are laid out.
          child: multi
              ? (decorate?.call(editable) ?? editable)
              : neumorphicLabel(decorate?.call(editable) ?? editable),
        );
        // Beside several lines, a glyph or a key stands on the first line's band. Beside one, a key's own target
        // overhangs a groove the density draws smaller instead of growing it; the field's reach takes a press there to it.
        Widget band(Widget part) => multi
            ? SizedBox(
                height: control,
                child: Center(widthFactor: 1, child: part),
              )
            : SizedBox(
                height: control,
                child: OverflowBox(
                  fit: OverflowBoxFit.deferToChild,
                  minHeight: 0,
                  maxHeight: double.infinity,
                  child: part,
                ),
              );
        // The eye key stands in the groove's end with as much floor round it as above and below it: a 32 key in a 40
        // groove sat 4 from its top and bottom and jammed into the end, and at 8 round it in a 48 groove its light still
        // ran into the groove's curved end. At 12 its relief stays on the groove's floor.
        final keySize = (control - 24).clamp(24.0, 28.0);
        final keyFloor = (control - keySize) / 2;
        // The key stands at its target (RawTapTargetPadding), its face centred: the target's own air round the face stands in
        // for as much of the box's end padding and the gap before the key, so the face keeps its place.
        final keyAir = reveal != null
            ? (_targetSize(context, keySize) - keySize) / 2
            : widget.trailing is NeumorphicSendButton
            ? (_targetSize(context, t.density.height(34)) -
                      t.density.height(34)) /
                  2
            : 0.0;
        final trailing = reveal != null
            ? NeumorphicRoundButton(
                neumorphicGlyph(
                  context,
                  reveal.obscured ? RawGlyph.reveal : RawGlyph.conceal,
                ),
                semanticLabel: reveal.toggleLabel,
                size: keySize,
                onPressed: widget.enabled ? reveal.toggle : null,
              )
            : widget.trailing;
        // A field that fails carries the look's error mark at its end, raised on its warmed bead, as the line under it
        // does: the field itself reads as failed, with no colour of its own (the look's one pigment is for what is live,
        // and only warms the bead). A key of its own there (the eye, a send key) keeps its place, and the line under the
        // field still says why.
        final end = trailing;
        final field = NeumorphicFieldBox(
          style: widget.style,
          states: states,
          multiline: multi,
          shape: shape,
          minHeight: widget.minHeight ?? (multi ? 92 : 48),
          // The key's end floor is the floor above and below it after the density's step, which the box takes off its
          // padding: given as is, a compact groove would set the key 5 from its end against 8 above it, jammed into the
          // end. A send key at the end of one line stands as the eye key does, as far from the end as from the top and
          // bottom: at 14 it would stand 10 from the end against 6 above and below.
          padding: EdgeInsetsDirectional.only(
            start: 14,
            end: reveal != null && !multi
                ? math.max(
                    0,
                    math.max(keyFloor, 8) -
                        math.min(0.0, t.density.paddingDelta) -
                        keyAir,
                  )
                : widget.trailing is NeumorphicSendButton && !multi
                ? math.max(
                    0,
                    (control - t.density.height(34)) / 2 -
                        math.min(0.0, t.density.paddingDelta) -
                        keyAir,
                  )
                : 14,
          ),
          child: Row(
            crossAxisAlignment: multi
                ? CrossAxisAlignment.start
                : CrossAxisAlignment.center,
            children: [
              if (widget.leading != null) ...[
                band(widget.leading!),
                const SizedBox(width: _keyGap),
              ],
              Expanded(child: input),
              if (end != null) ...[
                SizedBox(width: math.max(0, _keyGap - keyAir)),
                // Centred in its target, inside the box: the box's end padding is cut for the target's air.
                band(
                  NeumorphicSurfacePlace(
                    alignment: AlignmentDirectional.center,
                    child: end,
                  ),
                ),
              ],
            ],
          ),
        );
        final drawn = NeumorphicOutOfUse(off: !widget.enabled, child: field);
        // The words a screen reader reads; a widget slot draws in their place.
        final label =
            widget.labelText ??
            neumorphicStringOf(widget.label) ??
            (widget.label == null ? null : '');
        final helper =
            widget.helperText ??
            neumorphicStringOf(widget.helper) ??
            (widget.helper == null ? null : '');
        final error =
            widget.errorText ??
            neumorphicStringOf(widget.error) ??
            (widget.error == null ? null : '');
        final box = MouseRegion(
          // The text cursor over the whole field, its padding included; the face itself doesn't change.
          cursor: widget.enabled
              ? SystemMouseCursors.text
              : SystemMouseCursors.basic,
          onEnter: (_) => setState(() => _hovered = true),
          onExit: (_) => setState(() => _hovered = false),
          child: Focus(
            canRequestFocus: false,
            skipTraversal: true,
            includeSemantics: false,
            onFocusChange: (v) => setState(() => _focused = v),
            // One line keeps a control's touch-floor target round its face, as a button does: the groove takes the density's
            // height in it, so a field and a button share a box in any row, and a press in it off the groove reaches the
            // line. Its flags go on the field's node, which is the text entry's: beside an eye or a send key too, the
            // entry reads the field's name, help and error.
            child: multi
                ? drawn
                : Semantics(
                    expanded: expanded,
                    maxValueLength: widget.maxLength,
                    child: NeumorphicReach(
                      height: NeumorphicChromeMetrics.targetOf(context).height,
                      child: drawn,
                    ),
                  ),
          ),
        );
        return RawInputDecorator(
          labelText: own ? label : null,
          helperText: own ? helper : null,
          errorText: own ? error : null,
          isError: error != null,
          enabled: widget.enabled,
          focusNode: _focus,
          child: box,
          builder: (context, parts) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (label != null && !nameOnly) ...[
                // A field being typed in names itself in the pigment's ink: its deeper well alone is barely deeper
                // by night, and the caret blinks, so focus would have no steady mark but the edge.
                NeumorphicFieldLabel(
                  focused: _focused,
                  style: t.textTheme.caption.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                  child: widget.label != null
                      ? ExcludeSemantics(child: widget.label!)
                      : parts.label ?? ExcludeSemantics(child: Text(label)),
                ),
                const SizedBox(height: 8),
              ],
              parts.control,
              // The help or the failure eases in under the field.
              NeumorphicHintSlot(
                child: !lines
                    ? null
                    : error != null
                    ? KeyedSubtree(
                        key: const ValueKey<bool>(true),
                        child: (failureLine ?? (child) => child)(
                          // The decorator's error line is the field's announcement; a form's own is the form's.
                          // The mark leads the line, as under every field: one place for it, whatever stands at the
                          // field's end.
                          NeumorphicErrorLine(
                            live: !own && failureLine == null,
                            child: widget.error ?? parts.error ?? Text(error),
                          ),
                        ),
                      )
                    : helper != null
                    ? DefaultTextStyle.merge(
                        key: const ValueKey<bool>(false),
                        style: t.textTheme.caption,
                        child: widget.helper != null
                            ? ExcludeSemantics(child: widget.helper!)
                            : parts.helper ??
                                  ExcludeSemantics(child: Text(helper)),
                      )
                    : null,
              ),
              if (widget.counter ?? neumorphicTextOf(widget.counterText)
                  case final counter?) ...[
                const SizedBox(height: 6),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: DefaultTextStyle.merge(
                    style: t.textTheme.micro,
                    child: counter,
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

/// The small action at the end of an ask field: a round pigment key. It is an action, so a screen with one has no other.
///
/// ```dart
/// NeumorphicSendButton(onPressed: () {})
/// ```
class NeumorphicSendButton extends StatelessWidget {
  /// Creates a [NeumorphicSendButton].
  const NeumorphicSendButton({
    super.key,
    this.focusNode,
    this.autofocus = false,
    this.onPressed,
    this.style,
  });

  /// Called when the item is activated.
  final VoidCallback? onPressed;

  /// The small action surface before the icon-button theme.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `iconSize`, `depth`, `shadows` and `tapTargetSize`.
  final NeumorphicStyle? style;

  /// An optional focus node for the control; it uses its own when null.
  final FocusNode? focusNode;

  /// Whether the control takes focus when it first appears.
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final rest = neumorphicStyleOf(
      [style, t.iconButtonStyle],
      {if (onPressed == null) WidgetState.disabled},
    );
    final diameter = math.max(
      t.density.height(34),
      math.max(rest.minimumSize?.width ?? 0, rest.minimumSize?.height ?? 0),
    );
    var shape = rest.shape;
    if (shape is NeumorphicBorder) shape = shape.fit(Size.square(diameter));
    // A send key ends its line: its face stands on the end keyline unless its slot says otherwise.
    final place =
        NeumorphicSurfacePlace.maybeOf(context) ??
        AlignmentDirectional.centerEnd;
    return _padded(
      context,
      diameter,
      alignment: place,
      neumorphicOwnSize(
        width: _targetSize(context, diameter),
        height: _targetSize(context, diameter),
        child: NeumorphicTap(
          focusNode: focusNode,
          autofocus: autofocus,
          // The face draws its own depression.
          pressRelief: false,
          onPressed: onPressed,
          semanticLabel: NeumorphicLocalizations.of(context).send,
          style: style,
          themeStyle: t.iconButtonStyle,
          shape: shape,
          round: true,
          focusSize: Size.square(diameter),
          surfaceAlignment: place,
          child: Builder(
            builder: (context) {
              final states = NeumorphicStatesScope.of(context);
              final look = neumorphicStyleOf([
                style,
                t.iconButtonStyle,
              ], states);
              var border = look.shape ?? shape;
              if (border is NeumorphicBorder) {
                border = border.fit(Size.square(diameter));
              }
              return Align(
                alignment: place,
                child: SizedBox.square(
                  dimension: diameter,
                  child: AnimatedNeumorphicShape(
                    shape: border,
                    builder: (context, border) => TweenAnimationBuilder<double>(
                      tween: Tween(
                        end: states.contains(WidgetState.pressed) ? 1 : 0,
                      ),
                      duration: NeumorphicMotion.of(context).press,
                      curve: NeumorphicMotion.of(context).enter,
                      builder: (context, down, child) => CustomPaint(
                        painter: _ActPainter(
                          t.colors,
                          NeumorphicFlatScope.of(context),
                          diameter / 2,
                          down,
                          border: border,
                          fill: look.backgroundColor,
                          side:
                              look.side ??
                              (look.sideColor == null
                                  ? null
                                  : BorderSide(
                                      color: look.sideColor!,
                                      width: neumorphicEdgeWidth,
                                    )),
                          elevation: neumorphicElevation(t, look),
                        ),
                        child: child,
                      ),
                      child: Padding(
                        padding:
                            (look.padding(Directionality.of(context)) ??
                                EdgeInsets.zero) +
                            (border?.dimensions.resolve(
                                  Directionality.of(context),
                                ) ??
                                EdgeInsets.zero),
                        child: Center(
                          child: Icon(
                            NeumorphicGlyphs.sendHorizontal,
                            size: look.iconSize ?? 17,
                            color:
                                look.foregroundColor ??
                                neumorphicForegroundOn(
                                  look.backgroundColor,
                                  t.colors,
                                ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'style',
          style,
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
        DiagnosticsProperty<bool>('autofocus', autofocus, defaultValue: false),
      );
  }
}

/// A read-only picker row: a value, a small note and a chevron.
///
/// ```dart
/// NeumorphicSelectField(value: Text('Every day'), onPressed: () {})
/// ```
class NeumorphicSelectField extends StatelessWidget {
  /// Creates a [NeumorphicSelectField].
  const NeumorphicSelectField({
    super.key,
    this.focusNode,
    this.autofocus = false,
    required this.value,
    this.note,
    this.onPressed,
    this.style,
    this.errorText,
  });

  /// What is wrong, said under the field as a field says it: the look's error mark leads the words, and a screen
  /// reader hears the field as invalid, the words as its hint. Inside a [NeumorphicFormField], leave it null and give
  /// the field the error.
  final String? errorText;

  /// Visual slots before the text-field component theme.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth`, `shadows` and
  /// `tapTargetSize`.
  final NeumorphicStyle? style;

  /// The currently displayed selection.
  final Widget value;

  /// Supporting text displayed with the primary content.
  final Widget? note;

  /// Called when the item is activated.
  final VoidCallback? onPressed;

  /// An optional focus node for the control; it uses its own when null.
  final FocusNode? focusNode;

  /// Whether the control takes focus when it first appears.
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final errorText = this.errorText;
    if (errorText == null) return _built(context);
    // The field writes the failure under the part, the look's mark leading it, and says it as the part's hint; the
    // part is heard as invalid.
    return NeumorphicFormField(
      errorText: errorText,
      enabled: onPressed != null,
      group: true,
      child: Semantics(
        validationResult: SemanticsValidationResult.invalid,
        child: Builder(builder: _built),
      ),
    );
  }

  Widget _built(BuildContext context) {
    // In a column it takes the column, as every field does.
    return _row(context);
  }

  Widget _row(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    return NeumorphicTap(
      focusNode: focusNode,
      autofocus: autofocus,
      style: style,
      themeStyle: t.textFieldStyle,
      // A field: its focus deepens its well, as a text field's does, and never raises the face.
      showFocus: false,
      // In error (its own, or a field's round it) the well's states hold it, and it is heard as invalid.
      isError: RawInputDecorator.isErrorOf(context),
      onPressed: onPressed,
      semanticLabel: neumorphicStringOf(value),
      child: Builder(
        builder: (context) {
          final look = neumorphicStyleOf([
            style,
            t.textFieldStyle,
          ], NeumorphicStatesScope.of(context));
          return NeumorphicOutOfUse(
            // Disabled reads as the other fields do.
            off: onPressed == null,
            child: NeumorphicFieldBox(
              style: style,
              // The pointer and the press reach its well, as they reach a select's.
              states: NeumorphicStatesScope.of(context),
              // Large text keeps 8 px of well above and below its lines, as a text field's does: at twice the size a
              // 48 well held its words edge to edge, a descender 2 px off the foot.
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: NeumorphicFitRow(
                  fill: 0,
                  gap: 10,
                  fillShare: .3,
                  children: [
                    neumorphicLabel(
                      neumorphicText(
                        value,
                        style: t.textTheme.body
                            .merge(look.textStyle)
                            .copyWith(color: look.foregroundColor),
                      ),
                    ),
                    if (note != null)
                      neumorphicLabel(
                        neumorphicText(
                          note!,
                          style: t.textTheme.caption
                              .merge(look.textStyle)
                              .copyWith(color: look.foregroundColor),
                        ),
                      ),
                    neumorphicGlyph(
                      context,
                      RawGlyph.dropdown,
                      size: look.iconSize ?? 18,
                      color: look.foregroundColor ?? t.colors.textSecondary,
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(StringProperty('errorText', errorText, defaultValue: null));
    properties
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(DiagnosticsProperty<Widget>('value', value))
      ..add(DiagnosticsProperty<Widget>('note', note, defaultValue: null))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<bool>('autofocus', autofocus, defaultValue: false),
      );
  }
}

/// The tallest a choice box of one line stands: below it the chosen LED sits at the line's end, above it in the corner.
const double _choiceBoxOneLine = 64;

/// The shared box of every option: raised in the text colour; selected, pressed with an LED at its end (a row) or in its corner (a
/// taller cell), so it reads with no shadow.
///
/// ```dart
/// NeumorphicChoiceBox(selected: true, onPressed: () {}, child: Text('Morning'))
/// ```
class NeumorphicChoiceBox extends StatelessWidget {
  /// Creates a [NeumorphicChoiceBox].
  const NeumorphicChoiceBox({
    super.key,
    this.focusNode,
    this.autofocus = false,
    required this.child,
    this.selected = false,
    this.padding = const EdgeInsets.all(12),
    this.onPressed,
    this.semanticLabel,
    this.hint,
    this.many = false,
    this.inGroup = false,
    this.style,
  });

  /// Surface, outline and padding before the option component theme.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth`, `shadows` and
  /// `tapTargetSize`.
  final NeumorphicStyle? style;

  /// The content placed inside this component.
  final Widget child;

  /// Whether this item is selected.
  final bool selected;

  /// Space between the surface and its content, before any shape inset.
  final EdgeInsetsGeometry padding;

  /// Called when the item is activated.
  final VoidCallback? onPressed;

  /// The text identifying this item or control.
  final String? semanticLabel;

  /// An accessible description of what selecting this option does.
  final Widget? hint;

  /// Announce a checked choice when multiple choices are allowed.
  final bool many;

  /// Whether it is one option of a group that takes one choice: a screen
  /// reader then hears a radio, checked when [selected], rather than a
  /// selected button.
  final bool inGroup;

  /// An optional focus node for the control; it uses its own when null.
  final FocusNode? focusNode;

  /// Whether the control takes focus when it first appears.
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final padding = this.padding.resolve(Directionality.of(context));
    final t = NeumorphicTheme.of(context);
    return NeumorphicTap(
      focusNode: focusNode,
      autofocus: autofocus,
      style: style,
      themeStyle: t.optionStyle,
      onPressed: onPressed,
      semanticLabel: semanticLabel,
      selected: many ? null : selected,
      // Many: a checkbox's checked. One of a group: a radio's checked.
      checked: many || inGroup ? selected : null,
      inMutuallyExclusiveGroup: inGroup,
      button: !many && !inGroup,
      semanticHint: neumorphicStringOf(hint),
      // The box takes the room it is given (a grid's cell), so the chosen LED stands in its own corner, not the cell's.
      // Out of use it reads as the buttons do: a shallow relief, its ink quiet.
      child: NeumorphicOutOfUse(
        off: onPressed == null,
        child: Stack(
          clipBehavior: Clip.none,
          fit: StackFit.passthrough,
          children: [
            NeumorphicSurface(
              style: style,
              themeStyle: t.optionStyle,
              states: {
                if (selected) WidgetState.selected,
                if (onPressed == null) WidgetState.disabled,
              },
              cast: selected
                  ? NeumorphicSurfaceLevel.groove
                  : NeumorphicSurfaceLevel.part,
              outlined: true,
              radius: t.shapes.control,
              padding: padding,
              child: child,
            ),
            // Chosen carries the pigment as an LED, so it reads with no shadow visible. In a box of one line it stands
            // on the line's middle at its end, where a radio's mark stands: in the corner of a row it read as a badge.
            // A taller box (a grid's cell) keeps it in its corner, concentric with the curve (its centre on the
            // curve's centre, a control's 12), as far from the curve as from both edges.
            if (selected)
              Positioned.fill(
                child: LayoutBuilder(
                  builder: (context, box) {
                    final oneLine = box.maxHeight < _choiceBoxOneLine;
                    return Align(
                      alignment: oneLine
                          ? AlignmentDirectional.centerEnd
                          : AlignmentDirectional.topEnd,
                      child: Padding(
                        padding: EdgeInsetsDirectional.only(
                          top: oneLine ? 0 : t.shapes.control - 4,
                          end: t.shapes.control - 4,
                        ),
                        child: const NeumorphicLed(),
                      ),
                    );
                  },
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
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<bool>('selected', selected, defaultValue: false),
      )
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'padding',
          padding,
          defaultValue: const EdgeInsets.all(12),
        ),
      )
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('hint', hint, defaultValue: null))
      ..add(DiagnosticsProperty<bool>('many', many, defaultValue: false))
      ..add(DiagnosticsProperty<bool>('inGroup', inGroup, defaultValue: false))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<bool>('autofocus', autofocus, defaultValue: false),
      );
  }
}

/// One option of a [NeumorphicChoices].
class NeumorphicChoice {
  /// Creates a [NeumorphicChoice].
  const NeumorphicChoice({required this.label, this.note, this._value});

  /// The text identifying this item or control.
  final Widget label;

  /// The stable value returned when this choice is selected.
  final String? _value;

  /// Its value: the one given, else its label's text.
  String get value => _value ?? neumorphicStringOf(label) ?? '';

  /// Supporting text displayed with the primary content.
  final Widget? note;
}

double _wholeWidth(String text, TextStyle style, TextScaler textScaler) {
  final tp = TextPainter(
    text: TextSpan(text: text, style: style),
    textScaler: textScaler,
    textDirection: TextDirection.ltr,
  )..layout();
  final w = tp.width;
  tp.dispose();
  return w;
}

/// One choice from a few, as tiles: a filter, a grade, a size, a kind. Give it the text: it puts as many on a row as hold
/// their longest word, and the rest on the next rows, so no tile crushes, where a `Row` of `Expanded` tiles would.
/// A screen reader meets the set as a radio group and each tile as a radio of it, checked when chosen.
///
/// ```dart
/// NeumorphicChoices(options: const [NeumorphicChoice(label: Text('All')), NeumorphicChoice(label: Text('Some'), note: Text('A small note'))], value: 'All', onChanged: (v) {})
/// ```
class NeumorphicChoices extends StatelessWidget {
  /// Creates a [NeumorphicChoices].
  const NeumorphicChoices({
    super.key,
    required this.options,
    this.value,
    this.onChanged,
    this.style,
  });

  /// Per-option state styling.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth`, `shadows` and
  /// `tapTargetSize`.
  final NeumorphicStyle? style;

  /// The available choices, in display order.
  final List<NeumorphicChoice> options;

  /// The value of the value option; none, if null.
  final String? value;

  /// Reports a user-requested value change; update the supplied value to reflect it.
  final ValueChanged<String>? onChanged;
  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final words = t.textTheme.caption.copyWith(fontWeight: FontWeight.w700);
    final notes = options.any((o) => o.note != null);
    return LayoutBuilder(
      builder: (context, box) {
        const pad = 12.0, gap = 10.0;
        var need = notes ? 104.0 : 56.0;
        for (final o in options) {
          // A short label stays on one line; a long one may wrap, between its words.
          final holds = (neumorphicStringOf(o.label) ?? '').length <= 16
              ? _wholeWidth(
                  neumorphicStringOf(o.label) ?? '',
                  words,
                  MediaQuery.textScalerOf(context),
                )
              : neumorphicWidestWord(
                  neumorphicStringOf(o.label) ?? '',
                  words,
                  textScaler: MediaQuery.textScalerOf(context),
                );
          need = math.max(need, holds + 2 * pad + 18);
        }
        final w = box.hasBoundedWidth ? box.maxWidth : 390.0;
        // From 600 up a tile keeps to its words and note (at most 240), the row starting on the column's edge; below,
        // the tiles share the column.
        final wide = MediaQuery.widthOf(context) >= 600;
        if (wide) {
          for (final o in options) {
            if (o.note == null) continue;
            need = math.max(
              need,
              _wholeWidth(
                    neumorphicStringOf(o.note) ?? '',
                    t.textTheme.micro,
                    MediaQuery.textScalerOf(context),
                  ) +
                  2 * pad +
                  18,
            );
          }
          need = need.clamp(140.0, 240.0);
        }
        var columns = math.max(
          1,
          math.min(options.length, ((w + gap) / (need + gap)).floor()),
        );
        // One left alone on its row reads worse than a row one shorter.
        if (columns > 1 && options.length % columns == 1) columns -= 1;
        Widget grid = NeumorphicGridOf(
          columns: columns,
          gap: gap,
          runGap: gap,
          children: [
            for (final o in options)
              NeumorphicChoiceBox(
                style: style,
                selected: o.value == value,
                inGroup: true,
                padding: const EdgeInsets.symmetric(
                  horizontal: pad,
                  vertical: 10,
                ),
                semanticLabel: neumorphicStringOf(o.label),
                onPressed: onChanged == null ? null : () => onChanged!(o.value),
                child: Builder(
                  builder: (context) {
                    final look = neumorphicStyleOf(
                      [style, t.optionStyle],
                      {
                        ...NeumorphicStatesScope.of(context),
                        if (o.value == value) WidgetState.selected,
                        if (onChanged == null) WidgetState.disabled,
                      },
                    );
                    return SizedBox(
                      width: double.infinity,
                      child: Column(
                        crossAxisAlignment: notes
                            ? CrossAxisAlignment.start
                            : CrossAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          neumorphicText(
                            o.label,
                            style:
                                (o.value == value
                                        ? words
                                        : words.copyWith(
                                            fontWeight: FontWeight.w600,
                                          ))
                                    .merge(look.textStyle)
                                    .copyWith(color: look.foregroundColor),
                            textAlign: notes
                                ? TextAlign.start
                                : TextAlign.center,
                          ),
                          if (o.note != null) ...[
                            const SizedBox(height: 2),
                            neumorphicText(
                              o.note!,
                              style: t.textTheme.micro
                                  .merge(look.textStyle)
                                  .copyWith(color: look.foregroundColor),
                            ),
                          ],
                        ],
                      ),
                    );
                  },
                ),
              ),
          ],
        );
        // One tile chosen of the set: a radio group to a screen reader.
        grid = Semantics(
          container: true,
          role: SemanticsRole.radioGroup,
          explicitChildNodes: true,
          child: grid,
        );
        if (!wide) return grid;
        return Align(
          alignment: AlignmentDirectional.centerStart,
          widthFactor: 1,
          child: SizedBox(
            width: math.min(w, columns * need + (columns - 1) * gap),
            child: grid,
          ),
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(IterableProperty<NeumorphicChoice>('options', options))
      ..add(StringProperty('value', value, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<String>>.has('onChanged', onChanged),
      );
  }
}

/// A number you type or step: two round keys and the figure between them in a groove as tall as their surfaces, the
/// figure in the title's tabular figures and its unit after it.
///
/// On ui_core's [RawNumberField]. The figure is the one tab stop and takes typing, in the reader's digits and
/// separators, taken on Enter or as the focus leaves; Up and Down step it, Page Up and Page Down ten steps. A key steps
/// once on a press and repeats while held, and goes out of use at its bound ([min], [max]). A screen reader hears one
/// field with the next and previous values.
///
/// ```dart
/// NeumorphicNumberField(value: 2, min: 1, unit: Text('people'), onChanged: (value) {})
/// ```
class NeumorphicNumberField extends StatelessWidget {
  /// Creates a [NeumorphicNumberField].
  const NeumorphicNumberField({
    super.key,
    required this.value,
    required this.onChanged,
    this.min,
    this.max,
    this.step = 1,
    this.unit,
    this.helperText,
    this.labelText,
    this.focusNode,
    this.autofocus = false,
    this.style,
    this.errorText,
  }) : assert(step > 0),
       assert(min == null || max == null || min <= max);

  /// What is wrong, said under the number field as a field says it: the look's error mark leads the words, and a screen
  /// reader hears the number field as invalid, the words as its hint. Inside a [NeumorphicFormField], leave it null and give
  /// the field the error.
  final String? errorText;

  /// Key surfaces and the central value, before the stepper component theme.
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `alignment`, `textStyle`, `iconSize`,
  /// `mouseCursor`, `depth`, `shadows`, `tapTargetSize`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final NeumorphicStyle? style;

  /// The number shown; null, an empty field.
  final double? value;

  /// Called with the number as it is taken (a step, Enter, the focus leaving), or null when the field is emptied;
  /// null puts the whole field out of use.
  final ValueChanged<double?>? onChanged;

  /// The least number; its key goes out of use there. Null, none.
  final double? min;

  /// The greatest number; its key goes out of use there. Null, none.
  final double? max;

  /// What a key or an arrow moves the number by: whole numbers by default.
  final double step;

  /// A unit displayed under the figure; read out as the field's name when there is no [labelText].
  final Widget? unit;

  /// Supporting text displayed with the primary content.
  final String? helperText;

  /// What a screen reader calls the field; null, the [unit].
  final String? labelText;

  /// The figure's focus; null, its own.
  final FocusNode? focusNode;

  /// Whether the figure takes focus when it first shows.
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final errorText = this.errorText;
    if (errorText == null) return _built(context);
    // The field writes the failure under the part, the look's mark leading it, and says it as the part's hint; the
    // part is heard as invalid.
    return NeumorphicFormField(
      errorText: errorText,
      enabled: onChanged != null,
      group: true,
      child: Semantics(
        validationResult: SemanticsValidationResult.invalid,
        child: Builder(builder: _built),
      ),
    );
  }

  Widget _built(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final layers = NeumorphicStyle.layered([style, t.stepperStyle]);
    final look = neumorphicStyleOf([layers], const {});
    final scaler = MediaQuery.textScalerOf(context);
    final figure = t.textTheme.title.tabular
        .merge(look.textStyle)
        .copyWith(color: look.foregroundColor);
    final unitWord = unit == null
        ? 0.0
        : neumorphicWidestWord(
            neumorphicStringOf(unit) ?? '',
            t.textTheme.micro,
            textScaler: scaler,
          );
    // As wide as its keys, their gaps and its field round its widest word, from 176: any wider, a one-figure count
    // stands so far from its keys that they no longer read as one stepper.
    final width = math.max(
      176.0,
      96 +
          2 * _numberGap +
          2 * _numberInset +
          8 +
          neumorphicWidestWord(
            value == null
                ? ''
                : RawWidgetsLocalizations.of(context).formatDecimal(value!),
            figure,
            textScaler: scaler,
          ) +
          (unit == null ? 0 : 4 + unitWord),
    );
    return NeumorphicColumn(
      gap: 6,
      children: [
        // The field is its row, not the column's width: ui_core's field node (a screen reader's frame, and on the web
        // the element a click focuses) is as wide as the field.
        Align(
          alignment: AlignmentDirectional.centerStart,
          heightFactor: 1,
          child: RawNumberField(
            value: value,
            onChanged: onChanged,
            min: min,
            max: max,
            step: step,
            focusNode: focusNode,
            autofocus: autofocus,
            semanticLabel: labelText ?? neumorphicStringOf(unit),
            fieldBuilder: (context, field) => _NumberFigure(
              field: field,
              style: figure,
              unit: unit,
              unitSpoken: labelText == null,
              // With both keys out of use the field is: its figure goes quiet with them. One key out (at a bound) is
              // not.
              off: onChanged == null,
            ),
            buttonBuilder: (context, key) => NeumorphicRoundButton._driven(
              neumorphicGlyph(
                context,
                key.isIncrement ? RawGlyph.add : RawGlyph.remove,
              ),
              key.states,
              style: layers,
            ),
            // The keys stand at their targets at the row's ends, their faces centred in them, the field between them a
            // clear gap from each, as tall as their faces.
            layoutBuilder: (context, figure, less, more) => SizedBox(
              width: width.toDouble(),
              child: Row(
                children: [
                  less,
                  const SizedBox(width: _numberGap),
                  Expanded(child: figure),
                  const SizedBox(width: _numberGap),
                  // The last key's face stands on the row's end, as the first's on its start.
                  NeumorphicSurfacePlace(
                    alignment: AlignmentDirectional.centerEnd,
                    child: more,
                  ),
                ],
              ),
            ),
          ),
        ),
        if (helperText != null) Text(helperText!, style: t.textTheme.caption),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(StringProperty('errorText', errorText, defaultValue: null));
    properties
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(DoubleProperty('value', value))
      ..add(DoubleProperty('min', min, defaultValue: null))
      ..add(DoubleProperty('max', max, defaultValue: null))
      ..add(DoubleProperty('step', step, defaultValue: 1))
      ..add(DiagnosticsProperty<Widget>('unit', unit, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        ObjectFlagProperty<ValueChanged<double?>>.has('onChanged', onChanged),
      );
  }
}

/// The number field's keys' surface, and so its groove's height.
const _numberFace = 44.0;

/// The space between a number field's key target and its field.
const _numberGap = 6.0;

/// The space inside a number field's groove at either end.
const _numberInset = 12.0;

// The number field's figure: an editable in the title's figures, its unit after it, in a groove as tall as the keys'
// faces, so the stepper reads as one control of one height: a place to type the number between its two keys. Focus
// deepens the groove, as every field's well, and the caret does the rest. Bare, not a Material TextField: a TextField
// says whether it is enabled, as ui_core's field does, so its text would stand as a node of its own and the field's
// steps on one with no value. It takes a text field's gestures (a tap places the caret, a double tap and a drag select,
// the look's menu).
class _NumberFigure extends StatefulWidget {
  const _NumberFigure({
    required this.field,
    required this.style,
    required this.unit,
    required this.unitSpoken,
    required this.off,
  });

  final RawNumberFieldDetails field;
  final TextStyle style;
  final Widget? unit;
  final bool unitSpoken;
  final bool off;

  @override
  State<_NumberFigure> createState() => _NumberFigureState();
}

class _NumberFigureState extends State<_NumberFigure>
    implements TextSelectionGestureDetectorBuilderDelegate {
  @override
  final GlobalKey<EditableTextState> editableTextKey =
      GlobalKey<EditableTextState>();

  @override
  bool get forcePressEnabled => false;

  @override
  bool get selectionEnabled => !_disabled;

  late final _gestures = TextSelectionGestureDetectorBuilder(delegate: this);

  bool get _disabled => widget.field.states.contains(WidgetState.disabled);

  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final field = widget.field;
    final platform = defaultTargetPlatform;
    final touch =
        platform == TargetPlatform.iOS || platform == TargetPlatform.android;
    final selection = DefaultSelectionStyle.of(context);
    // The figure and its unit are one target between the keys, as a text field's padding is part of the field: a press
    // anywhere on them places the caret (on the web, a click at the field's node, which spans the row, lands here).
    return NeumorphicOutOfUse(
      off: widget.off,
      child: MouseRegion(
        cursor: _disabled ? MouseCursor.defer : SystemMouseCursors.text,
        child: _gestures.buildGestureDetector(
          behavior: HitTestBehavior.translucent,
          // At least the keys' faces' height at the density; taller only when large text needs it.
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: t.density.height(_numberFace),
            ),
            child: NeumorphicSurface(
              cast: NeumorphicSurfaceLevel.groove,
              radius: t.density.height(_numberFace) / 2,
              states: {
                if (field.states.contains(WidgetState.focused))
                  WidgetState.focused,
              },
              padding: const EdgeInsets.symmetric(horizontal: _numberInset),
              // The figure and its unit on one line in the groove's middle while they fit; a unit too long for it
              // takes the next line, and the groove grows to hold it.
              child: Wrap(
                alignment: WrapAlignment.center,
                runAlignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 4,
                children: [
                  // As wide as its figure. Its capitals on the line's middle, as every field's one line stands
                  // (ui_core's RawCapCenter): an editable's strut sat it half a pixel off the plain figure it
                  // replaced.
                  IntrinsicWidth(
                    child: neumorphicLabel(
                      EditableText(
                        key: editableTextKey,
                        controller: field.controller,
                        focusNode: field.focusNode,
                        readOnly: _disabled,
                        keyboardType: field.keyboardType,
                        inputFormatters: field.inputFormatters,
                        onEditingComplete: field.onEditingComplete,
                        // Text that does not read yet ("-", "1.") stays in the ink: it goes back to the number when it is
                        // taken, and the look keeps colour for pigment, never for a warning.
                        style: widget.style,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        cursorColor: t.colors.text,
                        backgroundCursorColor: t.colors.quiet,
                        cursorWidth: 1.5,
                        selectionColor: field.focusNode.hasFocus
                            ? selection.selectionColor
                            : null,
                        selectionControls: NeumorphicTextSelectionControls.of(
                          platform,
                        ),
                        contextMenuBuilder: NeumorphicTextContextMenu.editable,
                        magnifierConfiguration:
                            NeumorphicTextMagnifier.configuration,
                        showSelectionHandles: touch,
                        rendererIgnoresPointer: true,
                      ),
                    ),
                  ),
                  if (widget.unit != null)
                    ExcludeSemantics(
                      excluding: widget.unitSpoken,
                      child: neumorphicText(
                        widget.unit!,
                        textAlign: TextAlign.center,
                        style: t.textTheme.micro,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SwitchPainter extends CustomPainter {
  _SwitchPainter(
    this.on,
    this.c,
    this.flat,
    this.size,
    this.position, {
    this.border,
    this.knobBorder,
    this.fill,
    this.foreground,
    this.side,
    this.elevation = const NeumorphicReliefDepth(),
    this.rule = 1,
    this.focus = 0,
    this.rtl = false,
  });
  final double position, rule;

  /// Whether the switch reads right to left: off at the right, its thumb travelling left to on.
  final bool rtl;

  /// How far keyboard focus has come in, 0 to 1: the slot deepens and the thumb rises in it.
  final double focus;
  final bool on, flat;
  final NeumorphicColors c;
  final Size size;
  final OutlinedBorder? border, knobBorder;
  final Color? fill, foreground;
  final BorderSide? side;
  final NeumorphicReliefDepth elevation;
  @override
  void paint(Canvas canvas, Size s) {
    final slot = Rect.fromCenter(
      center: s.center(Offset.zero),
      width: size.width,
      height: size.height,
    );
    final outline = border ?? NeumorphicRoundedBorder(radius: size.height / 2);
    final direction = rtl ? TextDirection.rtl : TextDirection.ltr;
    final shape = outline.getOuterPath(slot, textDirection: direction);
    neumorphicPaintPressed(
      canvas,
      shape,
      c,
      light: (const Offset(-2, -2), 4),
      dark: (const Offset(2, 2), 4),
      lightColor: on ? c.pigmentHi.withValues(alpha: .35) : null,
      tone: neumorphicIsColourSurface(fill, c) ? fill : null,
      darkColor: on
          ? c.pigmentDk.withValues(alpha: .7)
          : c.shadowInset.withValues(alpha: c.dark ? .9 : .55),
      surface: fill != null
          ? neumorphicLinearGradient(slot, 145, [fill!, fill!])
          : on
          ? neumorphicLinearGradient(slot, c.litAngle(145), [
              c.pigmentDk,
              c.pigment,
            ])
          : null,
      flat: flat,
      elevation: elevation,
    );
    // Keyboard focus deepens the slot a little, as it does a field's well.
    if (!flat && focus > 0) {
      neumorphicPaintHollowFocus(canvas, shape, c, amount: focus);
    }
    // No rim of its own is BorderSide.none, not null: read as null, so a flat off track still prints its outline (taking
    // none for a rim left the knob alone on the wall, a ring that read as a radio).
    if (side != null && side!.style != BorderStyle.none) {
      outline
          .copyWith(side: side!)
          .paint(canvas, slot, textDirection: direction);
    } else if (flat && !on) {
      // Flat, an off track has no groove left: its outline is printed in the quiet ink, so the knob still has a
      // track to sit in (alone it read as a lone ring, not a switch).
      outline
          .copyWith(
            side: BorderSide(color: c.quiet, width: rule),
          )
          .paint(canvas, slot, textDirection: direction);
    }
    final travel = (slot.width - size.height) * position;
    final knob = Rect.fromCircle(
      center: Offset(
        rtl
            ? slot.right - size.height / 2 - travel
            : slot.left + size.height / 2 + travel,
        slot.center.dy,
      ),
      radius: size.height * .375,
    );
    final knobShape =
        knobBorder?.getOuterPath(knob, textDirection: direction) ??
        (Path()..addOval(knob));
    neumorphicPaintRaised(
      canvas,
      knobShape,
      c,
      light: (const Offset(-1, -1), 2),
      dark: (const Offset(2, 2), 5),
      lightColor: c.highlightSoft,
      surface: neumorphicLinearGradient(knob, c.litAngle(145), [
        foreground ?? c.domeLight,
        foreground ?? c.domeMid,
      ]),
      flat: flat,
      elevation: elevation,
    );
    if (!flat && focus > 0) {
      // The thumb, the part that moves, rises in its slot: its light and shade stay inside the slot's rim, so the slot
      // keeps its own edge.
      canvas.save();
      canvas.clipPath(shape);
      neumorphicPaintFocusLift(
        canvas,
        knobShape,
        c,
        amount: focus,
        reach: .6,
        elevation: elevation,
      );
      canvas.restore();
    }
    if (flat && !on) {
      (knobBorder ?? const NeumorphicCircleBorder())
          .copyWith(
            side: BorderSide(color: c.quiet, width: rule),
          )
          .paint(canvas, knob, textDirection: direction);
    }
    // The thumb's printed mark says the state without colour or shadow: a bar for on, a ring for off. The bar is the
    // pigment by night too: the thumb is the wall's colour, and the dark ink that stands on the pigment vanished on it.
    if (on) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: knob.center, width: 2, height: 10),
          const Radius.circular(1),
        ),
        neumorphicFillPaint(c.pigment),
      );
    } else {
      canvas.drawCircle(
        knob.center,
        4,
        neumorphicStrokePaint(c.textTertiary, rule * 2),
      );
    }
  }

  @override
  bool shouldRepaint(_SwitchPainter o) =>
      o.on != on ||
      o.c != c ||
      o.flat != flat ||
      o.position != position ||
      o.size != size ||
      o.border != border ||
      o.knobBorder != knobBorder ||
      o.fill != fill ||
      o.foreground != foreground ||
      o.side != side ||
      o.elevation != elevation ||
      o.rule != rule ||
      o.focus != focus ||
      o.rtl != rtl;
}

/// The keyboard focus of a switch row with no surface of its own, handed to the switch in it.
class _SwitchRowFocus extends InheritedWidget {
  const _SwitchRowFocus({
    required this.focused,
    required this.hovered,
    required super.child,
  });
  final bool focused;

  /// Whether a pointer is on the row: its switch answers, as it does for the row's focus.
  final bool hovered;

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_SwitchRowFocus>()?.focused ??
      false;

  static bool hoveredOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_SwitchRowFocus>()?.hovered ??
      false;

  @override
  bool updateShouldNotify(_SwitchRowFocus oldWidget) =>
      oldWidget.focused != focused || oldWidget.hovered != hovered;
}

/// The slotted switch: a 56 by 32 surface inside a padded activation target.
/// The pigment slot, the sliding thumb and the thumb's printed mark (a bar on, a ring off) indicate its value; with no
/// [onChanged] it is disabled: its slot and thumb stay moulded, shallow, and its text colour goes quiet.
///
/// ```dart
/// NeumorphicSwitch(value: true, onChanged: (v) {})
/// ```
class NeumorphicSwitch extends StatelessWidget {
  /// Creates a [NeumorphicSwitch].
  const NeumorphicSwitch({
    super.key,
    this.autofocus = false,
    required this.value,
    this.onChanged,
    this.focusNode,
    this.style,
    this.semanticLabel,
  });

  /// Whether the switch is on.
  final bool value;

  /// An optional externally owned focus node.
  final FocusNode? focusNode;

  /// Reports a user-requested value change; update the supplied value to reflect it.
  final ValueChanged<bool>? onChanged;

  /// The setting announced with its on/off value. Supply this for a standalone
  /// switch; [NeumorphicSwitchRow] owns the label for its decorative switch.
  final String? semanticLabel;

  /// Track fill, knob text colour, edge and shape before the switch theme.
  ///
  /// `corners` doesn't apply: the track is the switch's own capsule round its knob; a style's `shape` changes it.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `depth`, `shadows` and `tapTargetSize`.
  final NeumorphicStyle? style;

  /// Whether the control takes focus when it first appears.
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final initial = neumorphicStyleOf(
      [style, t.switchStyle],
      {
        if (value) WidgetState.selected,
        if (onChanged == null) WidgetState.disabled,
      },
    );
    // The style's size where it gives one, else the look's 56 by 32 between its least and its most.
    final size = neumorphicSizeOf(initial, const Size(56, 32));
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final motion = NeumorphicMotion.of(context);
    return neumorphicOwnSize(
      width: _targetSize(context, size.width),
      height: _targetSize(context, size.height),
      child: NeumorphicTap(
        autofocus: autofocus,
        semanticLabel: semanticLabel,
        toggled: value,
        focusNode: focusNode,
        button: false,
        style: NeumorphicStyle.layered([neumorphicOwnCorners, style]),
        themeStyle: t.switchStyle,
        shape: t.shapes.capsule,
        onPressed: onChanged == null ? null : () => onChanged!(!value),
        radius: 16,
        focusSize: size,
        // Keyboard focus is drawn in the switch: its thumb rises and its slot deepens. The slot never rises.
        showFocus: false,
        child: Builder(
          builder: (context) {
            final states = {
              ...NeumorphicStatesScope.of(context),
              if (value) WidgetState.selected,
            };
            final focused =
                states.contains(WidgetState.focused) ||
                _SwitchRowFocus.of(context);
            // Under a pointer the switch goes part of the way to its focus: the thumb starts to rise in its slot.
            final hovered =
                onChanged != null &&
                !states.contains(WidgetState.pressed) &&
                (states.contains(WidgetState.hovered) ||
                    _SwitchRowFocus.hoveredOf(context));
            final look = neumorphicStyleOf([style, t.switchStyle], states);
            // The track is the switch's face, whichever end its thumb stands at: marked for ui_core's checks, which
            // would read an off switch's ground-coloured track by its thumb alone.
            final paint = RepaintBoundary(
              child: AnimatedNeumorphicShape(
                shape: look.shape ?? t.shapes.capsule,
                builder: (context, border) => TweenAnimationBuilder<double>(
                  tween: Tween(
                    end: focused
                        ? 1
                        : hovered
                        ? neumorphicHoverDepth
                        : 0,
                  ),
                  duration: motion.state,
                  curve: motion.enter,
                  builder: (context, focus, _) => TweenAnimationBuilder<double>(
                    tween: Tween(end: value ? 1 : 0),
                    duration: motion.state,
                    curve: motion.standard,
                    builder: (context, position, _) => CustomPaint(
                      painter: _SwitchPainter(
                        value,
                        t.colors,
                        NeumorphicFlatScope.of(context),
                        size,
                        position,
                        focus: focus.clamp(0.0, 1.0),
                        border: border,
                        // The thumb is the track moved in by its inset: round in a capsule, square in a square track,
                        // concentric either way.
                        knobBorder: NeumorphicShapes.inset(
                          border ??
                              NeumorphicRoundedBorder(radius: size.height / 2),
                          size.height * .125,
                        ),
                        fill: look.backgroundColor,
                        foreground: look.foregroundColor,
                        side:
                            look.side ??
                            (look.sideColor != null || t.highContrast
                                ? BorderSide(
                                    color: look.sideColor ?? t.colors.edge,
                                    width: neumorphicEdgeWidth,
                                  )
                                : BorderSide.none),
                        elevation: neumorphicElevation(t, look),
                        rule: neumorphicRuleWidth,
                        rtl: rtl,
                      ),
                    ),
                  ),
                ),
              ),
            );
            // Disabled reads as the other controls do: a shallow relief, its ink quiet.
            return NeumorphicOutOfUse(off: onChanged == null, child: paint);
          },
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<bool>('value', value))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(ObjectFlagProperty<ValueChanged<bool>>.has('onChanged', onChanged))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<bool>('autofocus', autofocus, defaultValue: false),
      );
  }
}

/// A line of text and its switch: a setting. The text says on or off; the switch doesn't have to say it alone.
/// [NeumorphicSwitchRow.check] is its twin for a thing ticked off: the same row with a check in the switch's place.
///
/// ```dart
/// NeumorphicSwitchRow(label: Text('Reminders'), subtitle: Text('On, at 09:00'), value: true, onChanged: (v) {})
/// ```
class NeumorphicSwitchRow extends StatelessWidget {
  /// Creates a [NeumorphicSwitchRow].
  const NeumorphicSwitchRow({
    super.key,
    this.autofocus = false,
    required this.label,
    this.subtitle,
    required this.value,
    this.onChanged,
    this.focusNode,
    this.leading,
    this.style,
  }) : _check = false;

  /// The switch row with the checkbox's box in the switch's place: its words in the title type, the box on the row's
  /// end edge where a switch stands, and the whole row one target heard as one checkbox. Among switch rows, a thing
  /// ticked off (done, read, paid) stands as one more row of the same form, where [NeumorphicCheckRow] leads with its
  /// box.
  ///
  /// ```dart
  /// NeumorphicSwitchRow.check(label: Text('Done'), value: done, onChanged: (v) {})
  /// ```
  const NeumorphicSwitchRow.check({
    super.key,
    this.autofocus = false,
    required this.label,
    this.subtitle,
    required this.value,
    this.onChanged,
    this.focusNode,
    this.leading,
    this.style,
  }) : _check = true;

  final bool _check;

  /// Switch surface and setting text before the switch theme.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `depth`, `shadows` and `tapTargetSize`.
  final NeumorphicStyle? style;

  /// The text identifying this item or control.
  final Widget label;

  /// Supporting text displayed with the primary content.
  final Widget? subtitle;

  /// Whether the switch is on.
  final bool value;

  /// Focus for the whole switch row.
  final FocusNode? focusNode;

  /// A decorative mark inside the row's single activation target.
  final Widget? leading;

  /// Reports a user-requested value change; update the supplied value to reflect it.
  final ValueChanged<bool>? onChanged;

  /// Whether the control takes focus when it first appears.
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    // In a grouped list the row is a band of its card, a breath inside its rim, as a list tile is: its focus lift goes
    // round that band and not round its words and its control. Elsewhere the row has no face to rise: its switch shows
    // the focus, its thumb rising in its slot.
    final cell = NeumorphicGroupRowScope.cellOf(context);
    return NeumorphicTap(
      autofocus: autofocus,
      // The row takes the style's colours, outline and room; its sizes are the switch's.
      style: neumorphicUnsized(style),
      themeStyle: neumorphicUnsized(t.switchStyle),
      semanticLabel: neumorphicStringOf(label),
      semanticHint: neumorphicStringOf(subtitle),
      toggled: _check ? null : value,
      checked: _check ? value : null,
      button: false,
      // A row that holds a control passes its press to the control: the row stays flat and the control moves.
      pressRelief: false,
      shape: cell?.border,
      surfaceOutset: cell?.outset ?? EdgeInsets.zero,
      focusReach: cell == null ? 1 : .5,
      showFocus: cell != null,
      focusNode: focusNode,
      onPressed: onChanged == null ? null : () => onChanged!(!value),
      child: Builder(
        builder: (context) {
          final look = neumorphicStyleOf(
            [style, t.switchStyle],
            {
              ...NeumorphicStatesScope.of(context),
              if (value) WidgetState.selected,
            },
          );
          final rowFocus =
              cell == null &&
              NeumorphicStatesScope.of(context).contains(WidgetState.focused);
          final rowHover =
              cell == null &&
              NeumorphicStatesScope.of(context).contains(WidgetState.hovered);
          // The row's own room is its own style's: the switch part style pads the switch, not the row round it.
          final own = neumorphicStyleOf([
            style,
          ], NeumorphicStatesScope.of(context));
          final room = own.padding(Directionality.of(context));
          // As tall as the medium line it shares with the buttons and fields beside it, its switch on the line's middle.
          final row = ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: NeumorphicChromeMetrics.lineOf(context),
            ),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: NeumorphicFitRow(
                fill: leading == null ? 0 : 1,
                gap: 14,
                children: [
                  if (leading != null) ExcludeSemantics(child: leading!),
                  // A disabled setting's words fade with its switch.
                  NeumorphicOutOfUse(
                    off: onChanged == null,
                    child: NeumorphicColumn(
                      children: [
                        neumorphicText(
                          label,
                          style: t.textTheme.title
                              .merge(look.textStyle)
                              .copyWith(color: look.foregroundColor),
                        ),
                        if (subtitle != null)
                          neumorphicText(
                            subtitle!,
                            style: t.textTheme.caption
                                .merge(look.textStyle)
                                .copyWith(
                                  color:
                                      look.foregroundColor ??
                                      t.colors.textTertiary,
                                ),
                          ),
                      ],
                    ),
                  ),
                  ExcludeFocus(
                    child: ExcludeSemantics(
                      child: IgnorePointer(
                        child: _check
                            // The box answers the row as the switch does: a press, and the focus and pointer of a
                            // row with no band of its own.
                            ? NeumorphicStatesScope(
                                states: {
                                  for (final s in NeumorphicStatesScope.of(
                                    context,
                                  ))
                                    if (cell == null ||
                                        (s != WidgetState.focused &&
                                            s != WidgetState.hovered))
                                      s,
                                },
                                child: neumorphicRowCheckMark(
                                  value: value,
                                  enabled: onChanged != null,
                                  style: style,
                                ),
                              )
                            : _SwitchRowFocus(
                                focused: rowFocus,
                                hovered: rowHover,
                                child: NeumorphicSwitch(
                                  value: value,
                                  style: style,
                                  onChanged: onChanged == null ? null : (_) {},
                                ),
                              ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
          return room == null ? row : Padding(padding: room, child: row);
        },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(DiagnosticsProperty<Widget>('label', label))
      ..add(
        DiagnosticsProperty<Widget>('subtitle', subtitle, defaultValue: null),
      )
      ..add(DiagnosticsProperty<bool>('value', value))
      ..add(FlagProperty('check', value: _check, ifTrue: 'check'))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(ObjectFlagProperty<ValueChanged<bool>>.has('onChanged', onChanged))
      ..add(
        DiagnosticsProperty<bool>('autofocus', autofocus, defaultValue: false),
      );
  }
}

class _SliderPainter extends CustomPainter {
  _SliderPainter(
    this.at,
    this.c,
    this.flat,
    this.h,
    this.thumb,
    this.rtl, {
    this.border,
    this.knobBorder,
    this.fill,
    this.foreground,
    this.side,
    this.elevation = const NeumorphicReliefDepth(),
  });
  final OutlinedBorder? border, knobBorder;
  final Color? fill, foreground;
  final BorderSide? side;
  final NeumorphicReliefDepth elevation;
  final double at, h, thumb;
  final NeumorphicColors c;
  final bool flat, rtl;
  @override
  void paint(Canvas canvas, Size s) {
    final y = s.height / 2;
    final track = Rect.fromLTWH(0, y - h / 2, s.width, h);
    final r = Radius.circular(h / 2);
    // By night a groove this narrow is mostly its shadow, which the dark wall swallows: its floor takes a shade of the
    // quiet ink, so the reach past the thumb still shows.
    final floor = Color.lerp(c.background, c.textTertiary, .22)!;
    final groove =
        border?.getOuterPath(track) ??
        (Path()..addRRect(RRect.fromRectAndRadius(track, r)));
    neumorphicPaintPressed(
      canvas,
      groove,
      c,
      light: (const Offset(-3, -3), 7),
      dark: (const Offset(3, 3), 7),
      surface: c.dark
          ? neumorphicLinearGradient(track, 90, [floor, floor])
          : null,
      flat: flat,
      elevation: elevation,
    );
    (border ?? NeumorphicRoundedBorder(radius: h / 2))
        .copyWith(side: side ?? BorderSide.none)
        .paint(canvas, track);
    final x = rtl ? s.width * (1 - at) : s.width * at;
    if (at > 0) {
      final filled = rtl
          ? Rect.fromLTRB(x, track.top, track.right, track.bottom)
          : Rect.fromLTRB(track.left, track.top, x, track.bottom);
      // The fill is the groove's floor where it reaches, under the groove's own shade in the pigment's tones: laid
      // over the groove, it would stand fuller than the groove beside it, whose upper edge is shade (by night the dark
      // wall swallows it). Its end lies under the thumb.
      canvas.save();
      canvas.clipRect(filled);
      neumorphicPaintPressed(
        canvas,
        groove,
        c,
        light: (const Offset(-3, -3), 7),
        dark: (const Offset(3, 3), 7),
        tone: fill ?? c.pigment,
        surface: neumorphicLinearGradient(filled, rtl ? 270 : 90, [
          fill ?? c.pigmentHi,
          fill ?? c.pigment,
        ]),
        flat: flat,
        elevation: elevation,
      );
      canvas.restore();
    }
    final knob = knobRect(s, at, thumb, rtl);
    neumorphicPaintRaised(
      canvas,
      knobBorder?.getOuterPath(knob) ?? (Path()..addOval(knob)),
      c,
      light: (const Offset(-2, -2), 5),
      dark: (const Offset(3, 3), 7),
      lightColor: c.highlightSoft,
      surface: neumorphicLinearGradient(knob, c.litAngle(145), [
        foreground ?? c.domeLight,
        foreground ?? c.domeMid,
      ]),
      flat: flat,
      elevation: elevation,
    );
    // An explicit or high-contrast edge rims the thumb as it does the track, and stays visible without shadows.
    if (flat || (side != null && side!.style != BorderStyle.none)) {
      (knobBorder ?? const NeumorphicCircleBorder())
          .copyWith(side: side ?? BorderSide.none)
          .paint(canvas, knob);
    }
    // The filled track and thumb position already express the value.
  }

  /// Where the thumb stands in a slider of size [s] at [at].
  static Rect knobRect(Size s, double at, double thumb, bool rtl) {
    final x = rtl ? s.width * (1 - at) : s.width * at;
    // A slider narrower than its thumb keeps the thumb at its middle.
    final half = math.min(thumb / 2, s.width / 2);
    final clamped = x.clamp(half, s.width - half).toDouble();
    return Rect.fromCircle(
      center: Offset(clamped, s.height / 2),
      radius: thumb / 2,
    );
  }

  @override
  bool shouldRepaint(_SliderPainter o) =>
      o.at != at ||
      o.c != c ||
      o.flat != flat ||
      o.h != h ||
      o.thumb != thumb ||
      o.rtl != rtl ||
      o.border != border ||
      o.knobBorder != knobBorder ||
      o.fill != fill ||
      o.foreground != foreground ||
      o.side != side ||
      o.elevation != elevation;
}

/// The slider's keyboard focus: its thumb, the raised part that moves, lifts ([neumorphicPaintFocusLift]), and its
/// groove stays a hollow and deepens round it ([neumorphicPaintHollowFocus]), as a field's well does.
class _ThumbLift extends CustomPainter {
  _ThumbLift(
    this.c,
    this.elevation,
    this.border,
    this.at,
    this.thumb,
    this.rtl, {
    required this.track,
    this.trackBorder,
    this.pointer = false,
  });
  final NeumorphicColors c;
  final NeumorphicReliefDepth elevation;
  final OutlinedBorder border;
  final OutlinedBorder? trackBorder;
  final double at, thumb, track;
  final bool rtl;

  /// A pointer on the thumb, not the keys: the thumb swells and its groove stays as it is.
  final bool pointer;

  @override
  void paint(Canvas canvas, Size size) {
    final knob = border.getOuterPath(
      _SliderPainter.knobRect(size, at, thumb, rtl),
    );
    if (pointer) {
      neumorphicPaintHoverSwell(
        canvas,
        knob,
        c,
        reach: .6,
        elevation: elevation,
      );
      return;
    }
    final groove = Rect.fromLTWH(
      0,
      size.height / 2 - track / 2,
      size.width,
      track,
    );
    // The groove's deeper hollow lies under the thumb, never over it: an even-odd clip round the thumb, which the web
    // draws as it is (a Path.combine hole is not).
    canvas.save();
    canvas.clipPath(
      Path()
        ..fillType = PathFillType.evenOdd
        ..addRect((Offset.zero & size).inflate(8))
        ..addPath(knob, Offset.zero),
    );
    neumorphicPaintHollowFocus(
      canvas,
      trackBorder?.getOuterPath(groove) ??
          (Path()..addRRect(
            RRect.fromRectAndRadius(groove, Radius.circular(track / 2)),
          )),
      c,
    );
    canvas.restore();
    neumorphicPaintFocusLift(canvas, knob, c, reach: .6, elevation: elevation);
  }

  @override
  bool shouldRepaint(_ThumbLift o) =>
      o.c != c ||
      o.elevation != elevation ||
      o.border != border ||
      o.trackBorder != trackBorder ||
      o.at != at ||
      o.thumb != thumb ||
      o.track != track ||
      o.rtl != rtl ||
      o.pointer != pointer;
}

/// A level you drag: a groove, a pigment fill, a raised round thumb. At zero the fill goes and the thumb's point turns text colour.
///
/// It shows no number of its own, as Material's slider shows none at rest: where the reader needs the value, write it
/// beside the slider, in its field's label or help (`NeumorphicFormField(helperText: '${depth.toStringAsFixed(2)}×')`).
/// [valueLabel] is what a screen reader says.
///
/// ```dart
/// NeumorphicSlider(semanticLabel: 'Level', value: .3, onChanged: (v) {})
/// ```
class NeumorphicSlider extends StatefulWidget {
  /// Creates a [NeumorphicSlider].
  const NeumorphicSlider({
    super.key,
    this.focusNode,
    this.autofocus = false,
    required this.value,
    this.semanticLabel = '',
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.onChanged,
    this.onChangeEnd,
    this.valueLabel,
    this.style,
    this.mouseCursor,
  }) : assert(max >= min),
       assert(divisions == null || divisions > 0);

  /// Active track fill, knob, outline and target size before the slider theme.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `depth`, `shadows` and `tapTargetSize`.
  final NeumorphicStyle? style;

  /// The current value, within the inclusive min/max range.
  final double value;

  /// The lower bound of the value range.
  final double min;

  /// The upper bound of the value range.
  final double max;

  /// The number of discrete intervals, or null for continuous movement.
  final int? divisions;

  /// Reports a user-requested value change; update the supplied value to reflect it.
  final ValueChanged<double>? onChanged;

  /// The committed level after a pointer gesture or keyboard change.
  final ValueChanged<double>? onChangeEnd;

  /// A screen reader's name for this level; empty, it gives none of its own. Inside a labelled [NeumorphicFormField]
  /// leave it out: the field's label is its name (the same text is heard once). On its own a slider needs one.
  final String semanticLabel;

  /// Formats the current and adjacent accessibility values.
  final String Function(double value)? valueLabel;

  /// An optional focus node for the control; it uses its own when null.
  final FocusNode? focusNode;

  /// Whether the control takes focus when it first appears.
  final bool autofocus;

  /// The cursor over the groove and the thumb; a [WidgetStateMouseCursor]
  /// resolves per state (disabled, dragged), as material_ui's `Slider`
  /// resolves its own. Null: a click over the groove, a grab over the
  /// thumb, grabbing over both while it is dragged and the basic arrow
  /// while it is off, as ui_core's `RawRangeSlider`.
  final MouseCursor? mouseCursor;

  @override
  State<NeumorphicSlider> createState() => _NeumorphicSliderState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(DoubleProperty('value', value))
      ..add(DoubleProperty('min', min, defaultValue: 0))
      ..add(DoubleProperty('max', max, defaultValue: 1))
      ..add(IntProperty('divisions', divisions, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<double>>.has('onChanged', onChanged),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<double>>.has(
          'onChangeEnd',
          onChangeEnd,
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: ''))
      ..add(
        ObjectFlagProperty<String Function(double value)>.has(
          'valueLabel',
          valueLabel,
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
        DiagnosticsProperty<bool>('autofocus', autofocus, defaultValue: false),
      );
    properties.add(
      DiagnosticsProperty<MouseCursor>(
        'mouseCursor',
        mouseCursor,
        defaultValue: null,
      ),
    );
  }
}

class _NeumorphicSliderState extends State<NeumorphicSlider> {
  bool _dragging = false;

  // A pointer on the thumb: it swells.
  bool _overThumb = false;
  double? _last;
  double get _span => widget.max - widget.min;
  bool get _enabled => widget.onChanged != null && _span > 0;
  double get _step => _span / (widget.divisions ?? 20);
  double _snap(double value) {
    final at = value.clamp(widget.min, widget.max);
    if (widget.divisions == null || _span == 0) return at;
    return widget.min +
        ((at - widget.min) / _span * widget.divisions!).round() /
            widget.divisions! *
            _span;
  }

  void _drag(bool active) {
    if (_dragging != active) setState(() => _dragging = active);
  }

  void _change(double value, {bool commit = false}) {
    if (!_enabled) return;
    final next = _snap(value);
    _last = next;
    widget.onChanged!(next);
    if (commit) widget.onChangeEnd?.call(next);
  }

  void _finish() {
    _drag(false);
    if (_enabled) widget.onChangeEnd?.call(_last ?? widget.value);
    _last = null;
  }

  // One cursor from the slider's state, as ui_core's RawRangeSlider: the
  // given one at the state; else the arrow while off, grabbing while dragged
  // (over the thumb and the track alike: a quick hand is past the thumb
  // before a frame brings it), a grab over the thumb, a click elsewhere.
  MouseCursor _cursor({required bool thumb}) {
    final enabled = widget.onChanged != null;
    final given = widget.mouseCursor;
    if (given != null) {
      return WidgetStateProperty.resolveAs<MouseCursor>(given, {
        if (!enabled) WidgetState.disabled,
        if (enabled && _dragging) WidgetState.dragged,
      });
    }
    if (!enabled) return SystemMouseCursors.basic;
    if (_dragging) return SystemMouseCursors.grabbing;
    return thumb ? SystemMouseCursors.grab : SystemMouseCursors.click;
  }

  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final c = t.colors;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final enabled = _enabled;
    final words = NeumorphicLocalizations.of(context);
    String spoken(double value) =>
        widget.valueLabel?.call(_snap(value)) ??
        (widget.min == 0 && widget.max == 1
            ? words.formatPercent(_snap(value))
            : words.formatNumber(_snap(value)));
    // The slider's own size, from its style: its least, most or fixed width and height.
    final sized = neumorphicStyleOf(
      [widget.style, t.sliderStyle],
      {if (!enabled) WidgetState.disabled},
    );
    return _floored(
      context,
      sized,
      LayoutBuilder(
        builder: (context, box) {
          final width = box.hasBoundedWidth ? box.maxWidth : 200.0;
          void pick(double dx) {
            if (width <= 0) return;
            final at = (dx / width).clamp(0.0, 1.0);
            _change(widget.min + (rtl ? 1 - at : at) * _span);
          }

          return SizedBox(
            width: width,
            child: MergeSemantics(
              child: Semantics(
                slider: true,
                label: widget.semanticLabel.isEmpty
                    ? null
                    : widget.semanticLabel,
                value: spoken(widget.value),
                increasedValue: enabled ? spoken(widget.value + _step) : null,
                decreasedValue: enabled ? spoken(widget.value - _step) : null,
                onIncrease: enabled
                    ? () => _change(widget.value + _step, commit: true)
                    : null,
                onDecrease: enabled
                    ? () => _change(widget.value - _step, commit: true)
                    : null,
                child: NeumorphicTap(
                  focusNode: widget.focusNode,
                  autofocus: widget.autofocus,
                  style: NeumorphicStyle.layered([
                    neumorphicOwnCorners,
                    widget.style,
                  ]),
                  themeStyle: t.sliderStyle,
                  // Its focus is the thumb's, lifted by the face below; the thumb drags, so the pointer is grab, and
                  // grabbing while held.
                  shape: t.shapes.capsule,
                  showFocus: false,
                  button: false,
                  pressRelief: false,
                  mouseCursor: _cursor(thumb: false),
                  onPressed: enabled ? () {} : null,
                  onKeyEvent: (node, event) {
                    if (!enabled ||
                        (event is! KeyDownEvent && event is! KeyRepeatEvent)) {
                      return KeyEventResult.ignored;
                    }
                    final key = event.logicalKey;
                    final direction = key == LogicalKeyboardKey.arrowUp
                        ? 1.0
                        : key == LogicalKeyboardKey.arrowDown
                        ? -1.0
                        : key == LogicalKeyboardKey.arrowRight
                        ? (rtl ? -1.0 : 1.0)
                        : key == LogicalKeyboardKey.arrowLeft
                        ? (rtl ? 1.0 : -1.0)
                        : 0.0;
                    if (key == LogicalKeyboardKey.home ||
                        key == LogicalKeyboardKey.end) {
                      _change(
                        key == LogicalKeyboardKey.home
                            ? widget.min
                            : widget.max,
                        commit: true,
                      );
                      return KeyEventResult.handled;
                    }
                    if (direction == 0) return KeyEventResult.ignored;
                    _change(widget.value + direction * _step, commit: true);
                    return KeyEventResult.handled;
                  },
                  child: GestureDetector(
                    excludeFromSemantics: true,
                    behavior: HitTestBehavior.opaque,
                    onTapDown: enabled
                        ? (d) {
                            _drag(true);
                            pick(d.localPosition.dx);
                          }
                        : null,
                    onTapUp: enabled ? (_) => _finish() : null,
                    onTapCancel: enabled ? () => _drag(false) : null,
                    onHorizontalDragStart: enabled ? (_) => _drag(true) : null,
                    onHorizontalDragUpdate: enabled
                        ? (d) => pick(d.localPosition.dx)
                        : null,
                    onHorizontalDragEnd: enabled ? (_) => _finish() : null,
                    onHorizontalDragCancel: enabled ? () => _drag(false) : null,
                    child: RepaintBoundary(
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(
                          end: _span == 0
                              ? 0
                              : (_snap(widget.value) - widget.min) / _span,
                        ),
                        duration: _dragging
                            ? Duration.zero
                            : NeumorphicMotion.of(context).state,
                        curve: NeumorphicMotion.of(context).standard,
                        builder: (context, at, child) {
                          final states = {
                            ...NeumorphicStatesScope.of(context),
                            if (_dragging) WidgetState.dragged,
                          };
                          final look = neumorphicStyleOf([
                            widget.style,
                            t.sliderStyle,
                          ], states);
                          // Disabled reads as the other controls do: a shallow relief, its ink quiet.
                          return NeumorphicOutOfUse(
                            off: !enabled,
                            child: AnimatedNeumorphicShape(
                              shape: look.shape ?? t.shapes.capsule,
                              builder: (context, border) => CustomPaint(
                                painter: _SliderPainter(
                                  at,
                                  c,
                                  NeumorphicFlatScope.of(context),
                                  12,
                                  26,
                                  rtl,
                                  border: border,
                                  knobBorder: t.shapes.circle(26),
                                  fill: look.backgroundColor,
                                  foreground: look.foregroundColor,
                                  side: neumorphicBorderSide(
                                    t,
                                    look,
                                    c.edge,
                                    1.5,
                                  ),
                                  elevation: neumorphicElevation(t, look),
                                ),
                                foregroundPainter:
                                    states.contains(WidgetState.focused) ||
                                        (_overThumb && enabled && !_dragging)
                                    ? _ThumbLift(
                                        c,
                                        neumorphicElevation(t, look),
                                        t.shapes.circle(26),
                                        at,
                                        26,
                                        rtl,
                                        track: 12,
                                        trackBorder: border,
                                        pointer: !states.contains(
                                          WidgetState.focused,
                                        ),
                                      )
                                    : null,
                                child: SizedBox(
                                  height: math.max(
                                    NeumorphicChromeMetrics.targetOf(context)
                                        .height,
                                    look.minimumSize?.height ?? 0,
                                  ),
                                  width: double.infinity,
                                  // The thumb grabs: a region over it, where
                                  // _SliderPainter puts it.
                                  child: LayoutBuilder(
                                    builder: (context, box) => Stack(
                                      children: [
                                        Positioned.fromRect(
                                          rect: _SliderPainter.knobRect(
                                            box.biggest,
                                            at,
                                            26,
                                            rtl,
                                          ),
                                          child: MouseRegion(
                                            cursor: _cursor(thumb: true),
                                            onEnter: (_) => setState(
                                              () => _overThumb = true,
                                            ),
                                            onExit: (_) => setState(
                                              () => _overThumb = false,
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
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// How far along a thing is: a thin groove, a pigment fill, a thumb. Two times stand under it. For a level you set, use the slider.
///
/// ```dart
/// NeumorphicProgress(value: .21, start: Text('0:25:12'), end: Text('1:58:00'))
/// ```
class NeumorphicProgress extends StatelessWidget {
  /// Creates a [NeumorphicProgress].
  const NeumorphicProgress({
    super.key,
    this.style,
    required this.value,
    this.start,
    this.end,
  }) : assert(value >= 0 && value <= 1);

  /// The fraction complete, from zero to one.
  final double value;

  /// Optional text at the start of the progress track.
  final Widget? start;

  /// Optional text at the end of the progress track.
  final Widget? end;

  /// The part's own style, over the theme's [NeumorphicThemeData.progressIndicatorStyle].
  ///
  /// Reads only `fill`, `foreground`, `side`, `shape`, `borderRadius`,
  /// `corners`, `minimumSize`, `maximumSize`, `fixedSize`, `textStyle`, `depth`
  /// and `shadows`.
  final NeumorphicStyle? style;
  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final look = neumorphicStyleOf([
      style,
      t.progressIndicatorStyle,
    ], NeumorphicStatesScope.of(context));
    final track = neumorphicSizeOf(look, const Size(double.infinity, 8));
    return NeumorphicColumn(
      gap: 6,
      children: [
        CustomPaint(
          painter: _SliderPainter(
            value.clamp(0, 1).toDouble(),
            t.colors,
            NeumorphicFlatScope.of(context),
            track.height,
            26,
            rtl,
            border: neumorphicCut(context, look, t.shapes.capsule),
            knobBorder: t.shapes.circle(26),
            fill: look.backgroundColor,
            side: look.side,
            elevation: neumorphicElevation(t, look),
          ),
          child: SizedBox(height: track.height, width: track.width),
        ),
        if (start != null || end != null)
          NeumorphicSplit(
            start: neumorphicText(
              start ?? const Text(''),
              style: t.textTheme.micro.tabular
                  .merge(look.textStyle)
                  .copyWith(color: look.foregroundColor),
            ),
            end: neumorphicText(
              end ?? const Text(''),
              style: t.textTheme.micro.tabular
                  .merge(look.textStyle)
                  .copyWith(color: look.foregroundColor),
            ),
          ),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<NeumorphicStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(DoubleProperty('value', value))
      ..add(DiagnosticsProperty<Widget>('start', start, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('end', end, defaultValue: null));
  }
}

class _TapTarget extends SingleChildRenderObjectWidget {
  const _TapTarget({required this.minSize, required super.child});

  final Size minSize;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderTapTarget(minSize);

  @override
  void updateRenderObject(BuildContext context, _RenderTapTarget target) =>
      target.minSize = minSize;
}

class _RenderTapTarget extends RenderShiftedBox {
  _RenderTapTarget(this._minSize) : super(null);

  Size get minSize => _minSize;
  Size _minSize;
  set minSize(Size value) {
    if (_minSize == value) return;
    _minSize = value;
    markNeedsLayout();
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      math.max(child?.getMinIntrinsicWidth(height) ?? 0, minSize.width);

  @override
  double computeMinIntrinsicHeight(double width) =>
      math.max(child?.getMinIntrinsicHeight(width) ?? 0, minSize.height);

  @override
  double computeMaxIntrinsicWidth(double height) =>
      math.max(child?.getMaxIntrinsicWidth(height) ?? 0, minSize.width);

  @override
  double computeMaxIntrinsicHeight(double width) =>
      math.max(child?.getMaxIntrinsicHeight(width) ?? 0, minSize.height);

  Size _sized(BoxConstraints constraints, Size face) => constraints.constrain(
    Size(
      math.max(face.width, minSize.width),
      math.max(face.height, minSize.height),
    ),
  );

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final child = this.child;
    if (child == null) return Size.zero;
    return _sized(constraints, child.getDryLayout(constraints));
  }

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) {
    final child = this.child;
    if (child == null) return null;
    final at = child.getDryBaseline(constraints, baseline);
    if (at == null) return null;
    final face = child.getDryLayout(constraints);
    return at +
        Alignment.center
            .alongOffset(_sized(constraints, face) - face as Offset)
            .dy;
  }

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = Size.zero;
      return;
    }
    child.layout(constraints, parentUsesSize: true);
    size = _sized(constraints, child.size);
    (child.parentData! as BoxParentData).offset = Alignment.center.alongOffset(
      size - child.size as Offset,
    );
  }

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    if (super.hitTest(result, position: position)) return true;
    final child = this.child;
    if (child == null || !size.contains(position)) return false;
    final centre = child.size.center(Offset.zero);
    return result.addWithRawTransform(
      transform: MatrixUtils.forceToPoint(centre),
      position: centre,
      hitTest: (result, position) => child.hitTest(result, position: centre),
    );
  }
}

/// [child], a control whose surface is [face] across, laid out at its target (the platform's least however small the
/// density draws the surface, the same on every platform): its box, the area a press reaches and the box a screen reader
/// outlines are one, as Material's padded tap target lays out (ui_core's RawTapTargetPadding). The surface stands where
/// [alignment] says, the control's [NeumorphicSurfacePlace]: on the start keyline unless its slot sets another. No
/// neighbour, nor the parent's edge, takes a press a screen reader says is the control's.
Widget _padded(
  BuildContext context,
  double face,
  Widget child, {
  AlignmentDirectional alignment = AlignmentDirectional.center,
  double? box,
}) => RawTapTargetPadding(
  minSize: Size.square(box ?? _targetSize(context, face)),
  alignment: alignment,
  child: child,
);

/// The space between a field's text and a glyph or key beside them.
const double _keyGap = 10;

/// [child] held to [look]'s sizes ([neumorphicGivenSize]), never under the minimum touch target: a slider made small keeps its
/// track and thumb in a target of the minimum's size. [child] itself when the style gives no size.
Widget _floored(BuildContext context, RawStyleOf look, Widget child) {
  final given = neumorphicGivenSize(look);
  if (given == null) return child;
  final target = NeumorphicChromeMetrics.targetOf(context);
  return ConstrainedBox(
    constraints: given.copyWith(
      minWidth: math.max(given.minWidth, target.width),
      maxWidth: math.max(given.maxWidth, target.width),
      minHeight: math.max(given.minHeight, target.height),
      maxHeight: math.max(given.maxHeight, target.height),
    ),
    child: child,
  );
}

double _targetSize(BuildContext context, double face) =>
    math.max(NeumorphicChromeMetrics.targetOf(context).width, face);

/// The least size of the look's icon keys (40 and 44); a smaller key is a small one, as a small button is.
const double _iconKeyLeast = 40;

/// A round key's box: its [face], never under the minimum touch target; an icon key (a [size] of 40 up, the look's 40 and 44
/// keys) as tall as the medium line ([NeumorphicChromeMetrics.lineOf]), so it shares a row's height with the buttons
/// and fields beside it and its surface keeps its space inside the box at every density. A small key (36 and under) stands
/// at the minimum, as the small buttons do.
double _keyBox(BuildContext context, double face, double size) =>
    size >= _iconKeyLeast
    ? math.max(
        _targetSize(context, face),
        NeumorphicChromeMetrics.lineOf(context),
      )
    : _targetSize(context, face);

// What Material's text field laid under a style it was given (its theme's
// body text): every value the given style sets wins over it.
const TextStyle _materialBody = TextStyle(
  inherit: false,
  fontSize: 16,
  fontWeight: FontWeight.w400,
  letterSpacing: .5,
  height: 1.5,
  textBaseline: TextBaseline.alphabetic,
  leadingDistribution: TextLeadingDistribution.even,
  decoration: TextDecoration.none,
);
