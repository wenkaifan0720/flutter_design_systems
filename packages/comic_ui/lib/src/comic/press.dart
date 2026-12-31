// The one press every control in Comic stands on: ui_core's pressable (focus, Enter and Space, hover, one
// semantics node, the states) with Comic's face on it, in print (laws 1 and 4): the pointer lays a plain ink
// shade on the part's own outline, a press swells it and sinks the face (onto its hard print, for a part that stands
// on one), a disabled face is screened back toward its paper, and the keyboard's part pops off a hard print. Each
// moves on Comic's motion tokens.
import 'package:flutter/foundation.dart';

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'parts/value_error.dart';

import 'package:ui_core/ui_core.dart';

import 'parts/geometry.dart';
import 'parts/style_guard.dart' show ComicAnsweredSide;
import 'parts/lettered.dart';
import 'parts/pop.dart';
import 'parts/reach.dart';
import 'theme.dart';
import 'ink.dart';
import 'parts/field_label.dart';

/// Reads a control's states by name.
extension ComicPressStates on Set<WidgetState> {
  /// Whether the mouse is over it.
  bool get hovered => contains(WidgetState.hovered);

  /// Whether it shows the keyboard focus.
  bool get focused => contains(WidgetState.focused);

  /// Whether it is pressed.
  bool get pressed => contains(WidgetState.pressed);

  /// Whether it can be used.
  bool get enabled => !contains(WidgetState.disabled);

  /// Whether it is selected, checked or on.
  bool get selected => contains(WidgetState.selected);

  /// Whether its value is wrong.
  bool get error => contains(WidgetState.error);
}

/// The smallest area to press in Comic, 40 by 40 for a finger and for a mouse.
///
/// Change it with [ComicThemeData.tapTargets].
const RawTapTargets comicTapTargets = RawTapTargets(pointer: Size.square(40));

/// The smallest height to press at [context]; 0 inside a row that is pressed as
/// a whole.
double comicTargetOf(BuildContext context) =>
    ComicRowMark.inRow(context) ? 0 : RawTapTargets.of(context).sizeOn().height;

/// The smallest area to press at [context], or the `tapTargetSize` of [look]
/// where that is larger.
Size comicTargetSizeOf(BuildContext context, RawStyleOf? look) {
  final floor = ComicRowMark.inRow(context)
      ? Size.zero
      : RawTapTargets.of(context).sizeOn();
  final asked = look?.tapTargetSize;
  return asked == null
      ? floor
      : Size(
          math.max(asked.width, floor.width),
          math.max(asked.height, floor.height),
        );
}

/// The curve of all changes between the states of a component.
const Curve comicStateCurve = Curves.easeOutCubic;

/// Animates [value] when it changes, such as a colour that is different on
/// hover. With Reduce Motion on, it changes at once.
///
/// ```dart
/// ComicStateLerp<Color?>(value: colour, lerp: Color.lerp, builder: (context, colour, _) => Icon(icon, color: colour))
/// ```
class ComicStateLerp<T> extends StatelessWidget {
  /// Creates a [ComicStateLerp].
  const ComicStateLerp({
    super.key,
    required this.value,
    required this.lerp,
    required this.builder,
    this.child,
  });

  /// The value for the current states.
  final T value;

  /// Gives the value between two others, such as [Color.lerp].
  final T? Function(T? a, T? b, double t) lerp;

  /// Builds the widget with the value at this moment.
  final ValueWidgetBuilder<T> builder;

  /// A widget that doesn't depend on the value; [builder] gets it.
  final Widget? child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<T>(
    tween: _LerpTween<T>(value, lerp),
    duration: ComicMotion.of(context).state,
    curve: comicStateCurve,
    builder: builder,
    child: child,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<T>('value', value))
      ..add(
        ObjectFlagProperty<T? Function(T? a, T? b, double t)>.has('lerp', lerp),
      )
      ..add(ObjectFlagProperty<ValueWidgetBuilder<T>>.has('builder', builder));
  }
}

class _LerpTween<T> extends Tween<T> {
  _LerpTween(T end, this.by) : super(end: end);

  final T? Function(T? a, T? b, double t) by;

  @override
  T lerp(double t) => by(begin, end, t.clamp(0, 1)) as T;
}

/// A decoration that animates when it changes with the states of a component,
/// in place of a [DecoratedBox].
///
/// ```dart
/// ComicStateDecoration(decoration: ShapeDecoration(color: fill, shape: shape), child: label)
/// ```
class ComicStateDecoration extends StatelessWidget {
  /// Creates a [ComicStateDecoration].
  const ComicStateDecoration({
    super.key,
    required this.decoration,
    this.position = DecorationPosition.background,
    this.child,
  }) : padding = null,
       constraints = null,
       width = null,
       height = null,
       _box = false;

  /// One with [padding] and a size, in place of a [Container].
  const ComicStateDecoration.box({
    super.key,
    required this.decoration,
    this.padding,
    this.constraints,
    this.width,
    this.height,
    this.child,
  }) : position = DecorationPosition.background,
       _box = true;

  final bool _box;

  /// The decoration for the current states.
  final Decoration decoration;

  /// Whether it is painted behind the child or in front of it.
  final DecorationPosition position;

  /// The space around the child, as in a [Container].
  final EdgeInsetsGeometry? padding;

  /// The limits of its size, as in a [Container].
  final BoxConstraints? constraints;

  /// The width, as in a [Container].
  final double? width;

  /// The height, as in a [Container].
  final double? height;

  /// The content.
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    // A container's padding takes the decoration's own (its rim): the target state's, so the layout holds still.
    final room = !_box
        ? null
        : (padding ?? EdgeInsets.zero).add(decoration.padding);
    final inner = room == null ? child : Padding(padding: room, child: child);
    Widget box = ComicStateLerp<Decoration>(
      value: decoration,
      lerp: Decoration.lerp,
      child: inner,
      builder: (context, decoration, child) {
        // Under a disabled face's screen an ink fill leaves the face: its solid tint is painted beneath the words.
        final ground = _ScreenScope.groundOf(context);
        final fill = ground == null || position != DecorationPosition.background
            ? null
            : _InkFill.of(decoration, ground);
        final painted = fill?.hollow ?? decoration;
        final rim = switch (this.decoration) {
          ShapeDecoration(shape: final OutlinedBorder shape)
              when ground != null && shape.side is ComicAnsweredSide =>
            shape,
          _ => null,
        };
        // The screen inks faces and lettering together. Paint the app's resolved rim over the screen so it keeps its own ink.
        final drawn = switch (painted) {
          ShapeDecoration(:final shape)
              when rim != null && shape is OutlinedBorder =>
            ShapeDecoration(
              color: painted.color,
              image: painted.image,
              gradient: painted.gradient,
              shadows: painted.shadows,
              shape: shape.copyWith(
                side: shape.side.copyWith(color: const Color(0x00000000)),
              ),
            ),
          _ => painted,
        };
        // The theme's pen inks the rim, its print slips the colour off its line: Comic's own leave it as it is.
        final t = ComicTheme.maybeOf(context);
        return _FillMark(
          fill: fill,
          rim: rim,
          child: DecoratedBox(
            decoration: t == null
                ? drawn
                : comicPenDecoration(
                    drawn,
                    t.pen,
                    t.print.misregister,
                    Directionality.maybeOf(context) ?? TextDirection.ltr,
                  ),
            position: position,
            child: child,
          ),
        );
      },
    );
    final sized = width != null || height != null
        ? constraints?.tighten(width: width, height: height) ??
              BoxConstraints.tightFor(width: width, height: height)
        : constraints;
    if (sized != null) box = ConstrainedBox(constraints: sized, child: box);
    return box;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Decoration>('decoration', decoration))
      ..add(
        EnumProperty<DecorationPosition>(
          'position',
          position,
          defaultValue: DecorationPosition.background,
        ),
      )
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'padding',
          padding,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<BoxConstraints>(
          'constraints',
          constraints,
          defaultValue: null,
        ),
      )
      ..add(DoubleProperty('width', width, defaultValue: null))
      ..add(DoubleProperty('height', height, defaultValue: null));
  }
}

/// Something to press, for a control of your own: it handles a tap, Enter and
/// Space, and shows hover, press and the keyboard focus.
///
/// Give it a [child], or a [builder] that gets the states. A null [onPressed]
/// disables it.
///
/// The name for a screen reader is [semanticLabel], or the text of the child.
///
/// ```dart
/// ComicPressable(onPressed: open, semanticLabel: 'Issue 12', child: tile)
/// ```
class ComicPressable extends StatelessWidget {
  /// Something to press.
  const ComicPressable({
    super.key,
    this.child,
    this.builder,
    this.onPressed,
    this.onLongPress,
    this.semanticLabel,
    this.hint,
    this.value,
    this.button = true,
    this.link = false,
    this.selected,
    this.checked,
    this.mixed = false,
    this.toggled,
    this.inGroup = false,
    this.expanded,
    this.error = false,
    this.focusNode,
    this.autofocus = false,
    this.statesController,
    this.radius = 0,
    this.ring = true,
    this.tint = true,
    this.tintColor,
    this.sink = true,
    this.plate = false,
    this.target = false,
    this.targetAlignment = AlignmentDirectional.center,
    this.busy = false,
    this.keys,
    this.outline,
    this.overlay,
    this.mouseCursor,
    this.look,
  }) : assert(child != null || builder != null);

  /// The content. Give this or [builder].
  final Widget? child;

  /// Builds the content for the current states, in place of [child].
  final Widget Function(BuildContext context, Set<WidgetState> states)? builder;

  /// Called when pressed, also with Enter or Space; null disables it.
  final VoidCallback? onPressed;

  /// Called on a long press.
  final VoidCallback? onLongPress;

  /// The name for a screen reader, when the child has no text.
  final String? semanticLabel;

  /// A hint for a screen reader.
  final String? hint;

  /// The value for a screen reader.
  final String? value;

  /// Whether a screen reader reads it as a button. Set it to false for a row or
  /// a tile.
  final bool button;

  /// Whether it is a link, not a button.
  final bool link;

  /// Whether a checkbox is partly checked, as for "Select all" with some
  /// selected. Leave [checked] false.
  final bool mixed;

  /// Whether it is a radio button, one of several of which one is selected.
  final bool inGroup;

  /// Whether it is the current one of several, such as a tab; null when it
  /// isn't one of several.
  final bool? selected;

  /// Whether a checkbox or a radio is checked; null when it isn't one.
  final bool? checked;

  /// Whether a switch is on; null when it isn't a switch.
  final bool? toggled;

  /// Whether it is open, for something that opens and closes; otherwise null.
  final bool? expanded;

  /// Whether its value is wrong, which gives it the state [WidgetState.error].
  final bool error;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The controller of its states.
  final WidgetStatesController? statesController;

  /// The corner radius of the marks for hover and focus without an [outline]; 0
  /// for the theme's.
  final double radius;

  /// Whether it shows the keyboard focus. Set it to false when the content
  /// shows it itself.
  final bool ring;

  /// Whether it is darker on hover and press.
  final bool tint;

  /// The colour of hover and press on a coloured background; that of the text
  /// when null.
  final Color? tintColor;

  /// Whether it moves down a little when pressed.
  final bool sink;

  /// Whether it is on a print and moves onto it when pressed.
  final bool plate;

  /// Whether it is at least as large as the smallest area to press, also inside
  /// a row.
  final bool target;

  /// Where the content is when the area to press is larger.
  final AlignmentGeometry targetAlignment;

  /// Whether it is waiting. It then can't be pressed, but keeps its focus and
  /// its look.
  final bool busy;

  /// Handles other keys than Enter and Space, such as the arrow keys.
  final KeyEventResult Function(FocusNode node, KeyEvent event)? keys;

  /// The shape of the marks for hover and focus, for each state; [radius] when
  /// null.
  final WidgetStateProperty<OutlinedBorder?>? outline;

  /// The colour over the content for each state, such as on hover; Comic's own
  /// when null.
  final WidgetStateProperty<Color?>? overlay;

  /// The mouse cursor; a hand when null, while it can be pressed.
  final MouseCursor? mouseCursor;

  /// The style of the component: its `mouseCursor`, `depth`, `shadows` and
  /// `tapTargetSize` are used here.
  final RawStyleOf? look;

  // What a screen reader hears it as: a link, a switch, one of a group, a
  // checkbox, else a button ([button] false: nothing of its own).
  RawButtonRole get _buttonRole {
    if (link) return RawButtonRole.link;
    if (toggled != null) return RawButtonRole.toggleSwitch;
    if (inGroup) return RawButtonRole.radio;
    if (checked != null || mixed) return RawButtonRole.checkbox;
    return button ? RawButtonRole.button : RawButtonRole.none;
  }

  @override
  Widget build(BuildContext context) {
    // Busy keeps the node and its focus only for a press that has somewhere to go; with none it is disabled, busy or not.
    final holds = onPressed != null || onLongPress != null;
    final live = holds && !busy;
    final tap = onPressed;
    return RawButton(
      onPressed: live && tap != null
          ? () {
              HapticFeedback.selectionClick();
              tap();
            }
          : null,
      onLongPress: live ? onLongPress : null,
      enabled: holds,
      selected: selected ?? checked ?? toggled ?? false,
      // Says it is invalid itself, in the same widgets in error and out of
      // it, so the part keeps its focus as an error comes and goes.
      isError: error || ComicValueError.of(context),
      statesController: statesController,
      focusNode: focusNode,
      autofocus: autofocus,
      onKeyEvent: keys,
      semanticLabel: ComicFieldLabel.unsaid(context, semanticLabel),
      semanticHint: hint,
      semanticValue: value,
      role: _buttonRole,
      semanticSelected: selected,
      checked: toggled ?? checked,
      mixed: _buttonRole == RawButtonRole.checkbox && mixed,
      // The press is wrapped here, so its popover doesn't know it again.
      expanded:
          expanded ??
          (live ? RawOpener.maybeOf(context, onPressed: tap) : null),
      excludeSemantics: semanticLabel != null,
      enableFeedback: false,
      mouseCursor: switch (look) {
        // The style's cursor for each state, over the part's own.
        final look? => WidgetStateMouseCursor.resolveWith(
          (states) =>
              look.at(states).mouseCursor ??
              mouseCursor ??
              (live ? SystemMouseCursors.click : SystemMouseCursors.basic),
        ),
        null =>
          mouseCursor ??
              (live ? SystemMouseCursors.click : SystemMouseCursors.basic),
      },
      builder: (context, states, _) => ComicPressMarks(
        states: states,
        holds: holds,
        live: live,
        radius: radius,
        ring: ring,
        tint: tint,
        tintColor: tintColor,
        sink: sink,
        plate: plate,
        target: target,
        targetAlignment: targetAlignment,
        outline: outline,
        overlay: overlay,
        look: look,
        builder: builder,
        child: child,
      ),
    );
  }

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
      ..add(ObjectFlagProperty<VoidCallback>.has('onLongPress', onLongPress))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(StringProperty('hint', hint, defaultValue: null))
      ..add(StringProperty('value', value, defaultValue: null))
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
      ..add(
        FlagProperty(
          'mixed',
          value: mixed,
          ifTrue: 'mixed',
          defaultValue: false,
        ),
      )
      ..add(
        FlagProperty(
          'inGroup',
          value: inGroup,
          ifTrue: 'inGroup',
          defaultValue: false,
        ),
      )
      ..add(DiagnosticsProperty<bool>('selected', selected, defaultValue: null))
      ..add(DiagnosticsProperty<bool>('checked', checked, defaultValue: null))
      ..add(DiagnosticsProperty<bool>('toggled', toggled, defaultValue: null))
      ..add(DiagnosticsProperty<bool>('expanded', expanded, defaultValue: null))
      ..add(
        FlagProperty(
          'error',
          value: error,
          ifTrue: 'error',
          defaultValue: false,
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
        DiagnosticsProperty<WidgetStatesController>(
          'statesController',
          statesController,
          defaultValue: null,
        ),
      )
      ..add(DoubleProperty('radius', radius, defaultValue: 0))
      ..add(
        FlagProperty(
          'ring',
          value: ring,
          ifFalse: 'ring: false',
          defaultValue: true,
        ),
      )
      ..add(
        FlagProperty(
          'tint',
          value: tint,
          ifFalse: 'tint: false',
          defaultValue: true,
        ),
      )
      ..add(ColorProperty('tintColor', tintColor, defaultValue: null))
      ..add(
        FlagProperty(
          'sink',
          value: sink,
          ifFalse: 'sink: false',
          defaultValue: true,
        ),
      )
      ..add(
        FlagProperty(
          'plate',
          value: plate,
          ifTrue: 'plate',
          defaultValue: false,
        ),
      )
      ..add(
        FlagProperty(
          'target',
          value: target,
          ifTrue: 'target',
          defaultValue: false,
        ),
      )
      ..add(
        DiagnosticsProperty<AlignmentGeometry>(
          'targetAlignment',
          targetAlignment,
          defaultValue: AlignmentDirectional.center,
        ),
      )
      ..add(
        FlagProperty('busy', value: busy, ifTrue: 'busy', defaultValue: false),
      )
      ..add(
        ObjectFlagProperty<
          KeyEventResult Function(FocusNode node, KeyEvent event)
        >.has('keys', keys),
      )
      ..add(
        DiagnosticsProperty<WidgetStateProperty<OutlinedBorder?>>(
          'outline',
          outline,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<WidgetStateProperty<Color?>>(
          'overlay',
          overlay,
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
      ..add(DiagnosticsProperty<RawStyleOf>('look', look, defaultValue: null));
  }
}

/// The shape of a control that gives none.
OutlinedBorder _defaultOutline(double radius, ComicThemeData t) => radius > 0
    ? RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius))
    : t.shapes.small;

/// The marks of [ComicPressable] for [states], without handling a press. Use it
/// for a control that handles the press itself.
class ComicPressMarks extends StatelessWidget {
  /// Draws the marks for [states] around [child].
  const ComicPressMarks({
    super.key,
    required this.states,
    required this.holds,
    required this.live,
    this.child,
    this.builder,
    this.radius = 0,
    this.ring = true,
    this.tint = true,
    this.tintColor,
    this.sink = true,
    this.plate = false,
    this.target = false,
    this.targetAlignment = AlignmentDirectional.center,
    this.outline,
    this.overlay,
    this.look,
  }) : assert(child != null || builder != null);

  /// The current states.
  final Set<WidgetState> states;

  /// Whether it can be used. If not, it is pale.
  final bool holds;

  /// Whether it can be pressed now.
  final bool live;

  /// See [ComicPressable.child].
  final Widget? child;

  /// See [ComicPressable.builder].
  final Widget Function(BuildContext context, Set<WidgetState> states)? builder;

  /// See [ComicPressable.radius].
  final double radius;

  /// See [ComicPressable.ring].
  final bool ring;

  /// See [ComicPressable.tint].
  final bool tint;

  /// See [ComicPressable.tintColor].
  final Color? tintColor;

  /// See [ComicPressable.sink].
  final bool sink;

  /// See [ComicPressable.plate].
  final bool plate;

  /// See [ComicPressable.target].
  final bool target;

  /// See [ComicPressable.targetAlignment].
  final AlignmentGeometry targetAlignment;

  /// See [ComicPressable.outline].
  final WidgetStateProperty<OutlinedBorder?>? outline;

  /// See [ComicPressable.overlay].
  final WidgetStateProperty<Color?>? overlay;

  /// See [ComicPressable.look].
  final RawStyleOf? look;

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    final motion = ComicMotion.of(context);
    // A busy face is not lit by a pointer: it takes nothing.
    final shown = live
        ? states
        : states.difference({WidgetState.hovered, WidgetState.pressed});
    Widget face = child ?? builder!(context, shown);
    // Disabled screens the face back toward its paper, opaque (law 1: nothing see-through); the change of state
    // moves, as every change of a face does.
    face = ComicScreened(on: !holds, child: face);
    // The marks take the face's own outline; a small face's larger target stays unmarked around it.
    final drawn = outline?.resolve(shown) ?? _defaultOutline(radius, t);
    final over = live ? overlay?.resolve(shown) : null;
    // A raised face stands on its print and sinks onto it; a disabled one has none, it can't be pressed.
    final printed = plate && holds;
    final given = look?.at(shown);
    face = ComicHighlight(
      states: shown,
      shape: drawn,
      tint: tint && live,
      tintColor: tintColor,
      overlay: over,
      ring: ring,
      printed: printed,
      child: face,
    );
    if (printed) {
      face = ComicPlated(
        down: shown.pressed,
        shape: drawn,
        depth: given?.depth,
        shadows: given?.shadows,
        child: face,
      );
    }
    if (target) {
      final floor = RawTapTargets.of(context).sizeOn();
      face = ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: floor.width,
          minHeight: floor.height,
        ),
        child: Center(widthFactor: 1, heightFactor: 1, child: face),
      );
    }
    if (sink && !printed) {
      face = TweenAnimationBuilder<double>(
        tween: Tween(end: shown.pressed ? 1 : 0),
        duration: motion.press,
        // A pop: the face lands past its pixel and settles, and springs back the same way.
        curve: Curves.easeOutBack,
        child: face,
        builder: (context, y, face) =>
            Transform.translate(offset: Offset(0, y), child: face),
      );
    }
    return RawTapTargetPadding(
      minSize: comicTargetSizeOf(context, look),
      alignment: targetAlignment,
      child: face,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<WidgetState>('states', states))
      ..add(FlagProperty('holds', value: holds, ifFalse: 'disabled'))
      ..add(FlagProperty('live', value: live, ifFalse: 'busy or disabled'))
      ..add(
        ObjectFlagProperty<
          Widget Function(BuildContext context, Set<WidgetState> states)
        >.has('builder', builder),
      )
      ..add(DoubleProperty('radius', radius, defaultValue: 0))
      ..add(
        FlagProperty(
          'ring',
          value: ring,
          ifFalse: 'ring: false',
          defaultValue: true,
        ),
      )
      ..add(
        FlagProperty(
          'tint',
          value: tint,
          ifFalse: 'tint: false',
          defaultValue: true,
        ),
      )
      ..add(ColorProperty('tintColor', tintColor, defaultValue: null))
      ..add(
        FlagProperty(
          'sink',
          value: sink,
          ifFalse: 'sink: false',
          defaultValue: true,
        ),
      )
      ..add(
        FlagProperty(
          'plate',
          value: plate,
          ifTrue: 'plate',
          defaultValue: false,
        ),
      )
      ..add(
        FlagProperty(
          'target',
          value: target,
          ifTrue: 'target',
          defaultValue: false,
        ),
      )
      ..add(
        DiagnosticsProperty<AlignmentGeometry>(
          'targetAlignment',
          targetAlignment,
          defaultValue: AlignmentDirectional.center,
        ),
      )
      ..add(
        DiagnosticsProperty<WidgetStateProperty<OutlinedBorder?>>(
          'outline',
          outline,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<WidgetStateProperty<Color?>>(
          'overlay',
          overlay,
          defaultValue: null,
        ),
      )
      ..add(DiagnosticsProperty<RawStyleOf>('look', look, defaultValue: null));
  }
}

/// The marks of [ComicPressable] for hover, press and the keyboard focus around
/// a part of a control.
///
/// Turn off those of the control with [ComicPressable.tint] and
/// [ComicPressable.ring].
///
/// ```dart
/// ComicHighlight(states: states, shape: theme.shapes.small, child: indicator)
/// ```
class ComicHighlight extends StatelessWidget {
  /// Creates a [ComicHighlight].
  const ComicHighlight({
    super.key,
    required this.states,
    required this.shape,
    required this.child,
    this.tint = true,
    this.tintColor,
    this.overlay,
    this.ring = true,
    this.ringGap,
    this.printed = false,
  });

  /// Whether the child is already on a print ([ComicPlated]). With the focus,
  /// that print gets wider.
  final bool printed;

  /// The current states.
  final Set<WidgetState> states;

  /// The background of the child while it has the focus, when it has none of
  /// its own; [ComicColors.card] when null.
  final Color? ringGap;

  /// The shape of the marks.
  final OutlinedBorder shape;

  /// The content.
  final Widget child;

  /// Whether it is darker on hover and press.
  final bool tint;

  /// The colour of hover and press; that of the text when null.
  final Color? tintColor;

  /// The colour over the content, in place of Comic's own.
  final Color? overlay;

  /// Whether it shows the keyboard focus.
  final bool ring;

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    final ringed = ring && states.focused;
    final over = overlay;
    // A styled overlay keeps its own strength. The default is an even tint.
    final washTo = over != null
        ? 1.0
        : !tint
        ? 0.0
        : states.pressed
        ? 1.0
        : states.hovered
        ? _hoverShade
        : 0.0;
    final hoverTint =
        over ?? (tintColor ?? t.colors.text).withValues(alpha: _pressTint);
    final motion = ComicMotion.of(context);
    final direction = Directionality.maybeOf(context);
    // The tint and the pop each move from where they are: under the keyboard the part pops off the page, lifting up
    // and to the start off a hard print of its outline, and settles back.
    return TweenAnimationBuilder<double>(
      tween: Tween(end: ringed ? 1 : 0),
      duration: motion.state,
      curve: comicStateCurve,
      child: child,
      builder: (context, r, child) => TweenAnimationBuilder<double>(
        tween: Tween(end: washTo),
        duration: motion.press,
        curve: Curves.easeOut,
        child: child,
        builder: (context, w, child) {
          final outline = shape.copyWith(side: BorderSide.none);
          final popped = r > 0;
          // A part with no fill of its own pops on the card, a panel off the page, unless it stands on a filled ground
          // (a lamp, a chosen row): that fill stays behind its words, and its print takes their ink, which reads on it.
          final ground = !popped
              ? null
              : ringGap ?? (ComicLettered.of(context) ? null : t.colors.card);
          final ink =
              t.print.focusColor ??
              (ground == null ? t.colors.text : _printInk(t, ground));
          final inside = popped && ComicPopInside.of(context);
          final ringed = t.focusForm == ComicFocusForm.ring;
          final dir = direction ?? TextDirection.ltr;
          final lift = popped && !inside && !ringed
              ? -t.print.step(
                  (printed ? comicPrintedFocusLift : comicFocusLift) *
                      t.depth *
                      r,
                  dir,
                )
              : Offset.zero;
          final step = t.focus.width * r;
          // One tree in every state, only its paint and offset change, so the part (a field, a scrolling list) keeps
          // its state as the focus comes and goes.
          return CustomPaint(
            // A part on its print already stands on one: lifted, the print shows wider. Any other gets its own.
            painter: !popped || inside || ringed || printed
                ? null
                : _PopPainter(
                    outline,
                    ink,
                    ground,
                    t.print.step(step, dir),
                    lift,
                    dir,
                  ),
            foregroundPainter: popped && ringed
                ? _RingPainter(
                    outline,
                    t.print.focusColor ?? t.focus.color,
                    t.focus.width * r,
                    inside,
                    dir,
                  )
                : !inside
                ? null
                : _InsetPrint(
                    outline,
                    ink,
                    ringGap,
                    (t.focus.width + 2) * r,
                    direction ?? TextDirection.ltr,
                  ),
            // Drawn, not hit: the part answers the pointer where it stood.
            child: Transform.translate(
              offset: lift,
              transformHitTests: false,
              child: CustomPaint(
                foregroundPainter: w <= 0
                    ? null
                    : _WashPainter(
                        hoverTint.withValues(alpha: hoverTint.a * w),
                        outline,
                        direction,
                      ),
                child: child,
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
    properties
      ..add(
        FlagProperty(
          'printed',
          value: printed,
          ifTrue: 'printed',
          defaultValue: false,
        ),
      )
      ..add(IterableProperty<WidgetState>('states', states))
      ..add(ColorProperty('ringGap', ringGap, defaultValue: null))
      ..add(DiagnosticsProperty<OutlinedBorder>('shape', shape))
      ..add(
        FlagProperty(
          'tint',
          value: tint,
          ifFalse: 'tint: false',
          defaultValue: true,
        ),
      )
      ..add(ColorProperty('tintColor', tintColor, defaultValue: null))
      ..add(ColorProperty('overlay', overlay, defaultValue: null))
      ..add(
        FlagProperty(
          'ring',
          value: ring,
          ifFalse: 'ring: false',
          defaultValue: true,
        ),
      );
  }
}

// The even tint in the letters' ink: a press's, and the share of it a pointer leaves. Deep enough to read on
// newsprint, and one ground behind the words: no screen in either state.
const double _pressTint = .2;
const double _hoverShade = .65;

/// Paints the colour of hover and press.
class _WashPainter extends CustomPainter {
  _WashPainter(this.wash, this.drawn, this.direction);

  final Color wash;
  final OutlinedBorder drawn;
  final TextDirection? direction;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawPath(
    drawn.getOuterPath(Offset.zero & size, textDirection: direction),
    comicFillPaint(wash),
  );

  @override
  bool shouldRepaint(_WashPainter o) =>
      o.wash != wash || o.drawn != drawn || o.direction != direction;
}

/// Paints the focus of something that can't rise, such as a row in a list: a
/// band inside its bottom and its end.
class _InsetPrint extends CustomPainter {
  const _InsetPrint(
    this.outline,
    this.ink,
    this.gap,
    this.step,
    this.direction,
  );

  final OutlinedBorder outline;
  final Color ink;
  final Color? gap;
  final double step;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    if (step <= 0) return;
    final box = Offset.zero & size;
    final end = direction == TextDirection.rtl ? -1.0 : 1.0;
    final face = outline.getOuterPath(box, textDirection: direction);
    // Even-odd: the outline less itself moved up and to the start (the web build doesn't cut a difference).
    Path band(double d) => Path()
      ..fillType = PathFillType.evenOdd
      ..addPath(face, Offset.zero)
      ..addPath(
        outline.getOuterPath(
          box.shift(Offset(-end * d, -d)),
          textDirection: direction,
        ),
        Offset.zero,
      );
    canvas
      ..save()
      ..clipPath(face);
    final gap = this.gap;
    if (gap != null) canvas.drawPath(band(step + 2), comicFillPaint(gap));
    canvas
      ..drawPath(band(step), comicFillPaint(ink))
      ..restore();
  }

  @override
  bool shouldRepaint(_InsetPrint o) =>
      o.outline != outline ||
      o.ink != ink ||
      o.gap != gap ||
      o.step != step ||
      o.direction != direction;
}

/// The depth of the print under a control, in logical pixels, for a theme with
/// a depth of 1.
const double comicPressPlate = 3;

/// How much paler a disabled control is, from 0 to 1.
const double comicDisabledScreen = .5;

/// How much paler the background of a disabled filled button is, from 0 to 1.
const double comicDisabledFillScreen = .85;

/// The colour of the outline and the text of a disabled control.
Color comicDisabledInk(ComicColors colors) =>
    Color.lerp(colors.text, colors.card, comicDisabledScreen)!;

/// A widget on a print. While [down] is true, it is moved onto the print.
///
/// ```dart
/// ComicPlated(down: states.pressed, shape: theme.shapes.small, child: part)
/// ```
class ComicPlated extends StatelessWidget {
  /// Creates a [ComicPlated].
  const ComicPlated({
    super.key,
    required this.down,
    required this.shape,
    this.depth,
    this.shadows,
    required this.child,
  });

  /// Whether it is pressed.
  final bool down;

  /// The shape of the widget and of the print.
  final OutlinedBorder shape;

  /// The depth of the print as a multiple of Comic's own, 0 for none; the
  /// theme's when null.
  final double? depth;

  /// Shadows in place of the print. The widget then doesn't move when pressed.
  final List<BoxShadow>? shadows;

  /// The content.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    final direction = Directionality.of(context);
    // The print's depth: the theme's share of the plate as drawn.
    final given = shadows;
    if (given != null) {
      return DecoratedBox(
        decoration: ShapeDecoration(
          shape: shape.copyWith(side: BorderSide.none),
          shadows: given,
        ),
        child: child,
      );
    }
    final plate = comicPressPlate * (depth ?? t.depth);
    final step = t.print.step(plate, direction);
    return CustomPaint(
      painter: _PrintPainter(
        shape.copyWith(side: BorderSide.none),
        t.print.plate ?? t.colors.darkModeLine,
        step,
        direction,
      ),
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: down ? 1 : 0),
        duration: ComicMotion.of(context).press,
        curve: Curves.easeOutBack,
        child: child,
        builder: (context, d, face) =>
            Transform.translate(offset: step * d, child: face),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        FlagProperty(
          'down',
          value: down,
          ifTrue: 'down',
          ifFalse: 'down: false',
        ),
      )
      ..add(DiagnosticsProperty<OutlinedBorder>('shape', shape))
      ..add(DoubleProperty('depth', depth, defaultValue: null))
      ..add(
        IterableProperty<BoxShadow>('shadows', shadows, defaultValue: null),
      );
  }
}

/// Paints the print under something with the keyboard focus.
class _PopPainter extends CustomPainter {
  const _PopPainter(
    this.outline,
    this.color,
    this.background,
    this.step,
    this.lift,
    this.direction,
  );
  final ShapeBorder outline;
  final Color color;
  final Color? background;
  final Offset step, lift;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    final box = Offset.zero & size;
    final print = outline.getOuterPath(
      box.shift(step),
      textDirection: direction,
    );
    // Even-odd round the lifted face: the clip is everything but the face (the web build doesn't cut a difference).
    final outside = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(box.inflate(step.distance + lift.distance + 8))
      ..addPath(
        outline.getOuterPath(box.shift(lift), textDirection: direction),
        Offset.zero,
      );
    canvas
      ..save()
      ..clipPath(outside)
      ..drawPath(print, comicFillPaint(color))
      ..restore();
    final background = this.background;
    if (background != null) {
      canvas.drawPath(
        outline.getOuterPath(box.shift(lift), textDirection: direction),
        comicFillPaint(background),
      );
    }
  }

  @override
  bool? hitTest(Offset position) => false;

  @override
  bool shouldRepaint(_PopPainter old) =>
      old.outline != outline ||
      old.color != color ||
      old.background != background ||
      old.step != step ||
      old.lift != lift ||
      old.direction != direction;
}

/// Paints the ring around something with the keyboard focus.
class _RingPainter extends CustomPainter {
  const _RingPainter(
    this.outline,
    this.color,
    this.width,
    this.inside,
    this.direction,
  );
  final OutlinedBorder outline;
  final Color color;
  final double width;
  final bool inside;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    if (width <= 0) return;
    final reach = inside ? -width / 2 : 2 + width / 2;
    canvas.drawPath(
      outline.getOuterPath(
        (Offset.zero & size).inflate(reach),
        textDirection: direction,
      ),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = width,
    );
  }

  @override
  bool? hitTest(Offset position) => false;

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.outline != outline ||
      old.color != color ||
      old.width != width ||
      old.inside != inside ||
      old.direction != direction;
}

class _PrintPainter extends CustomPainter {
  const _PrintPainter(this.outline, this.ink, this.step, this.direction);
  final ShapeBorder outline;
  final Color ink;
  final Offset step;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawPath(
    outline.getOuterPath(
      (Offset.zero & size).shift(step),
      textDirection: direction,
    ),
    comicFillPaint(ink),
  );

  @override
  bool? hitTest(Offset position) => false;

  @override
  bool shouldRepaint(_PrintPainter old) =>
      old.outline != outline ||
      old.ink != ink ||
      old.step != step ||
      old.direction != direction;
}

/// Makes a control that can't be used paler.
///
/// ```dart
/// ComicScreened(on: !enabled, child: field)
/// ```
class ComicScreened extends StatelessWidget {
  /// Creates a [ComicScreened].
  const ComicScreened({
    super.key,
    required this.on,
    this.amount = comicDisabledScreen,
    this.muteFill = true,
    required this.child,
  });

  /// Whether it is paler.
  final bool on;

  /// How much paler, from 0 to 1.
  final double amount;

  /// Whether the background and the text get paler separately, so that the text
  /// can still be read. Set it to false for a picture.
  final bool muteFill;

  /// The content.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    return TweenAnimationBuilder<double>(
      tween: Tween(end: on ? amount : 0),
      duration: ComicMotion.of(context).state,
      curve: comicStateCurve,
      child: child,
      builder: (context, a, face) {
        final screen = _Screen(
          amount: a,
          target: amount,
          ground: t.colors.card,
          ink: Color.lerp(t.colors.text, t.colors.card, amount)!,
          own: amount == comicDisabledScreen
              ? comicDisabledTextColors(t.colors)
              : null,
          muteFill: muteFill,
          child: face,
        );
        return _ScreenScope(
          ground: muteFill && a > 0 ? t.colors.card : null,
          child: screen,
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('on', value: on, ifTrue: 'on', ifFalse: 'on: false'))
      ..add(DoubleProperty('amount', amount, defaultValue: comicDisabledScreen))
      ..add(
        FlagProperty(
          'muteFill',
          value: muteFill,
          ifFalse: 'muteFill: false',
          defaultValue: true,
        ),
      );
  }
}

// Tells the face's decorations under a screen that prints ink fills separately which paper they stand on; null: none does.
class _ScreenScope extends InheritedWidget {
  const _ScreenScope({required this.ground, required super.child});
  final Color? ground;

  static Color? groundOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_ScreenScope>()?.ground;

  @override
  bool updateShouldNotify(_ScreenScope old) => old.ground != ground;
}

/// The colour of the focus print that shows most on [background].
Color _printInk(ComicThemeData t, Color background) {
  double on(Color color) => RawPalette.contrastRatio(color, background);
  return [
    t.colors.darkModeLine,
    t.colors.onCaption,
    t.colors.text,
    t.focus.color,
  ].reduce((a, b) => on(b) > on(a) ? b : a);
}

// A decoration's ink fill: an opaque colour of its own, away from the paper, and the decoration without it.
class _InkFill {
  const _InkFill(this.color, this.decoration, this.hollow);
  final Color color;
  final Decoration decoration;
  final Decoration hollow;

  // A fill this close to the paper is paper (a field's, a card's): it stays in the face, screened back with it.
  static const double _fromPaper = 1.2;

  static _InkFill? of(Decoration d, Color ground) {
    final (Color? color, Decoration? hollow) = switch (d) {
      ShapeDecoration(
        color: final c?,
        gradient: null,
        image: null,
        :final shape,
        :final shadows,
      ) =>
        (c, ShapeDecoration(shape: shape, shadows: shadows)),
      BoxDecoration(
        color: final c?,
        gradient: null,
        image: null,
        backgroundBlendMode: null,
        :final border,
        :final borderRadius,
        :final boxShadow,
        :final shape,
      ) =>
        (
          c,
          BoxDecoration(
            border: border,
            borderRadius: borderRadius,
            boxShadow: boxShadow,
            shape: shape,
          ),
        ),
      _ => (null, null),
    };
    if (color == null || hollow == null || color.a < 1) return null;
    if (RawPalette.contrastRatio(color, ground) < _fromPaper) {
      return null;
    }
    return _InkFill(color, d, hollow);
  }
}

// Hands its ink fill, in its own outline, to the screen above it as it paints.
class _FillMark extends SingleChildRenderObjectWidget {
  const _FillMark({required this.fill, this.rim, super.child});
  final _InkFill? fill;
  final OutlinedBorder? rim;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderFillMark(fill, rim, Directionality.maybeOf(context));

  @override
  void updateRenderObject(BuildContext context, _RenderFillMark renderObject) =>
      renderObject
        ..fill = fill
        ..rim = rim
        ..direction = Directionality.maybeOf(context);
}

class _RenderFillMark extends RenderProxyBox {
  _RenderFillMark(this._fill, this._rim, this._direction);
  _InkFill? _fill;
  OutlinedBorder? _rim;

  set rim(OutlinedBorder? value) {
    if (value == _rim) return;
    _rim = value;
    markNeedsPaint();
  }

  TextDirection? _direction;

  set fill(_InkFill? value) {
    if (identical(value, _fill)) return;
    _fill = value;
    markNeedsPaint();
  }

  set direction(TextDirection? value) {
    if (value == _direction) return;
    _direction = value;
    markNeedsPaint();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final fill = _fill;
    if (fill != null) {
      for (var above = parent; above != null; above = above.parent) {
        if (above is! _RenderScreen) continue;
        final outline = fill.decoration.getClipPath(
          Offset.zero & size,
          _direction ?? TextDirection.ltr,
        );
        above._fills.add((
          fill.color,
          outline.transform(getTransformTo(above).storage),
        ));
        break;
      }
    }
    final rim = _rim;
    if (rim != null) {
      _RenderScreen? outer;
      for (var above = parent; above != null; above = above.parent) {
        if (above is _RenderScreen && above._amount > 0) outer = above;
      }
      if (outer != null) {
        outer._rims.add((rim, getTransformTo(outer), size, _direction));
      }
    }
    super.paint(context, offset);
  }
}

// A disabled face keeps its muted fills separate from its lettering.
class _Screen extends SingleChildRenderObjectWidget {
  const _Screen({
    required this.amount,
    required this.target,
    required this.ground,
    required this.ink,
    required this.own,
    required this.muteFill,
    super.child,
  });
  final double amount, target;
  final Color ground, ink;
  final Map<int, Color>? own;
  final bool muteFill;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderScreen(amount, target, ground, ink, own, muteFill);

  @override
  void updateRenderObject(BuildContext context, _RenderScreen renderObject) =>
      renderObject
        ..amount = amount
        ..target = target
        ..ground = ground
        ..ink = ink
        ..own = own
        ..muteFill = muteFill;
}

class _RenderScreen extends RenderProxyBox {
  _RenderScreen(
    this._amount,
    this._target,
    this._ground,
    this._ink,
    this._own,
    this._muteFill,
  );
  double _amount, _target;
  Color _ground, _ink;
  Map<int, Color>? _own;
  bool _muteFill;

  // The ink fills the face's decorations handed up as it painted, in this box's coordinates.
  final List<(Color, Path)> _fills = [];
  final List<(OutlinedBorder, Matrix4, Size, TextDirection?)> _rims = [];

  // The muted fills' layer, kept from frame to frame as the screen's is and held here: a context that never takes it
  // into its tree (a recording one, as a test paints with) leaves nothing undisposed.
  final LayerHandle<ContainerLayer> _under = LayerHandle<ContainerLayer>();

  @override
  void dispose() {
    _under.layer = null;
    super.dispose();
  }

  set amount(double value) {
    if (value == _amount) return;
    final was = _amount > 0;
    _amount = value;
    if (was != (value > 0)) markNeedsCompositingBitsUpdate();
    markNeedsPaint();
  }

  set target(double value) {
    if (value == _target) return;
    _target = value;
    markNeedsPaint();
  }

  set ground(Color value) {
    if (value == _ground) return;
    _ground = value;
    markNeedsPaint();
  }

  set ink(Color value) {
    if (value == _ink) return;
    _ink = value;
    markNeedsPaint();
  }

  set own(Map<int, Color>? value) {
    if (value == _own) return;
    _own = value;
    markNeedsPaint();
  }

  set muteFill(bool value) {
    if (value == _muteFill) return;
    _muteFill = value;
    markNeedsPaint();
  }

  @override
  bool get alwaysNeedsCompositing => child != null && _amount > 0;

  // The same solid fill is used here and in paint, so every label is read
  // against the ground the reader actually sees.
  Color _muted(Color fill) =>
      Color.lerp(fill, _ground, comicDisabledFillScreen)!;

  // The words screened back ([_ink]), or the palette's own ink for a fill under them where it reads better on
  // every ground: of the candidates, the one that reads best on the ground it reads worst on.
  Color _wordsOn() {
    final grounds = [_ground, for (final (fill, _) in _fills) _muted(fill)];
    double worst(Color c) => grounds
        .map((g) => RawPalette.contrastRatio(c, g))
        .reduce((a, b) => a < b ? a : b);
    var best = _ink;
    for (final (fill, _) in _fills) {
      final own = _own?[fill.toARGB32()];
      if (own != null && worst(own) > worst(best)) best = own;
    }
    return best;
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final child = this.child;
    _fills.clear();
    _rims.clear();
    if (child == null) return;
    if (_amount <= 0) {
      layer = null;
      _under.layer = null;
      context.paintChild(child, offset);
      return;
    }
    // The muted fills go under the face: a layer laid before it, filled once the face has handed them up.
    final ContainerLayer? under;
    if (_muteFill) {
      under = _under.layer ??= ContainerLayer();
      under.removeAllChildren();
      context.addLayer(under);
    } else {
      _under.layer = null;
      under = null;
    }
    // The colour-filter layer kept from frame to frame, pushed as `pushColorFilter` pushes it (a recording context,
    // as a test paints with, takes a pushed layer too).
    final screen = layer is ColorFilterLayer
        ? layer! as ColorFilterLayer
        : ColorFilterLayer();
    layer = screen;
    context.pushLayer(
      screen,
      (context, offset) => context.paintChild(child, offset),
      offset,
    );
    for (final (rim, transform, size, direction) in _rims) {
      final canvas = context.canvas;
      canvas.save();
      canvas.translate(offset.dx, offset.dy);
      canvas.transform(transform.storage);
      rim.paint(canvas, Offset.zero & size, textDirection: direction);
      canvas.restore();
    }
    if (under == null || _fills.isEmpty) {
      final a = _muteFill ? _amount * .24 : _amount;
      final k = 1 - a, g = _ground;
      screen.colorFilter = ColorFilter.matrix([
        k, 0, 0, 0, a * g.r * 255, //
        0, k, 0, 0, a * g.g * 255,
        0, 0, k, 0, a * g.b * 255,
        0, 0, 0, 1, 0,
      ]);
      return;
    }
    // How far along the change of state: the fill goes from ink to its flat tint, the face from its own
    // colours to the one screened ink.
    final s = _target <= 0 ? 1.0 : (_amount / _target).clamp(0.0, 1.0);
    final w = _wordsOn(), k = 1 - s;
    screen.colorFilter = ColorFilter.matrix([
      k, 0, 0, 0, s * w.r * 255, //
      0, k, 0, 0, s * w.g * 255,
      0, 0, k, 0, s * w.b * 255,
      0, 0, 0, 1, 0,
    ]);
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    var bounds = Rect.zero;
    for (final (color, outline) in _fills) {
      final drawn = outline.shift(offset);
      final box = drawn.getBounds();
      bounds = bounds.isEmpty ? box : bounds.expandToInclude(box);
      canvas.drawPath(
        drawn,
        comicFillPaint(Color.lerp(color, _muted(color), s)!),
      );
    }
    under.append(PictureLayer(bounds)..picture = recorder.endRecording());
  }
}
