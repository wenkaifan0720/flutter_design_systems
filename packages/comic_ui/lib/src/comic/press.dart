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
import 'package:ui_core/ui_core.dart';

import 'parts/geometry.dart';
import 'parts/style_guard.dart' show ComicAnsweredSide;
import 'parts/lettered.dart';
import 'parts/pop.dart';
import 'parts/reach.dart';
import 'theme.dart';
import 'ink.dart';
import 'parts/field_label.dart';

/// A press's states read by name, for a part that draws its own: `states.hovered`, `states.pressed` and so on.
extension ComicPressStates on Set<WidgetState> {
  /// Under the pointer.
  bool get hovered => contains(WidgetState.hovered);

  /// Holding the keyboard's focus.
  bool get focused => contains(WidgetState.focused);

  /// Under a press.
  bool get pressed => contains(WidgetState.pressed);

  /// Taking presses: not disabled.
  bool get enabled => !contains(WidgetState.disabled);

  /// Chosen, or on.
  bool get selected => contains(WidgetState.selected);

  /// Holding something wrong.
  bool get error => contains(WidgetState.error);
}

/// Comic's smallest targets: ui_core's smallest for a finger (40), under a pointer too, since Comic's surfaces are drawn for a thumb
/// on every platform. [ComicTheme] stands every control on them unless [ComicThemeData.tapTargets] or an enclosing
/// [RawTapTargetScope] gives others.
const RawTapTargets comicTapTargets = RawTapTargets(pointer: Size.square(40));

/// The least target at [context]: the smallest target in force for what reaches the controls there (40 under Comic's own
/// smallest targets). None inside a row that takes the press itself (a check row's box).
double comicTargetOf(BuildContext context) => ComicRowMark.inRow(context)
    ? 0
    : RawTapTargets.of(context).sizeOn().shortestSide;

/// The least target [look] asks at [context]: its `tapTargetSize`, never under the smallest target in force there
/// ([comicTargetOf]): an app's size can raise it, not lower it.
Size comicTargetSizeOf(BuildContext context, RawStyleOf? look) {
  final floor = comicTargetOf(context);
  final asked = look?.tapTargetSize;
  return asked == null
      ? Size.square(floor)
      : Size(math.max(asked.width, floor), math.max(asked.height, floor));
}

/// The curve every change of a part's state moves on: a quick cut that lands without a drift.
const Curve comicStateCurve = Curves.easeOutCubic;

/// The look's one state motion. A part resolves what it draws (its decoration, its colour) for its current states, and
/// this carries [value] from where the part is to where those states now put it, by [lerp], on [ComicMotion.state];
/// under Reduce Motion it changes at once. A change that comes mid-way turns from where the part is, with no jump back.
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

  /// What the part's states resolve to now: the value the animation moves to.
  final T value;

  /// Interpolates two values: the class's own `lerp`, such as [Color.lerp] or [Decoration.lerp].
  final T? Function(T? a, T? b, double t) lerp;

  /// Builds the part from the value as it moves.
  final ValueWidgetBuilder<T> builder;

  /// A subtree that does not depend on the value, built once.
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

/// A part's decoration, moving from one state's to the next with [ComicStateLerp]: what a part draws its fill, border
/// and print with in place of a [DecoratedBox], or, with [ComicStateDecoration.box], of a [Container] that decorates.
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

  /// Creates one that lays out as a [Container] does: [padding] round the child with the decoration's own padding
  /// added (a border's width), inside [constraints], [width] and [height].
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

  /// The decoration the part's states resolve to now.
  final Decoration decoration;

  /// Whether the decoration is painted behind the child or in front of it.
  final DecorationPosition position;

  /// Space inside the decoration round the child, as a [Container]'s ([ComicStateDecoration.box]).
  final EdgeInsetsGeometry? padding;

  /// Constraints round the decorated box, as a [Container]'s.
  final BoxConstraints? constraints;

  /// A fixed width, as a [Container]'s.
  final double? width;

  /// A fixed height, as a [Container]'s.
  final double? height;

  /// The part's content.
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

/// An accessible press target for a custom control.
///
/// [builder] receives the current widget states. Hover and press animate a
/// plain tint across the part. [plate] gives the part a hard shadow and
/// lets it sink when pressed. Keyboard focus draws an outline around the part.
/// Enter and Space activate it. A null [onPressed] disables it.
///
/// Supply [semanticLabel] to name the control or omit it to merge the child's semantics.
/// [busy] temporarily suspends activation while retaining focus.
///
/// ```dart
/// ComicPressable(onPressed: open, semanticLabel: 'Issue 12', child: tile)
/// ```
class ComicPressable extends StatelessWidget {
  /// Creates a [ComicPressable].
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

  /// The part. Give this or [builder].
  final Widget? child;

  /// A part that draws its own states.
  final Widget Function(BuildContext context, Set<WidgetState> states)? builder;

  /// Called on a press: a tap, Enter or Space. Null is disabled.
  final VoidCallback? onPressed;

  /// Called on a long press. Null: none.
  final VoidCallback? onLongPress;

  /// The control's one name. Null: its own words are its name.
  final String? semanticLabel;

  /// What a press does, read after the name: 'Opens the menu'. Null: none.
  final String? hint;

  /// Its value, read after the name: '3 new'. Null: none.
  final String? value;

  /// Read as a button. False for a part that is no button: a tile, a row.
  final bool button;

  /// Read as a link: it goes somewhere.
  final bool link;

  /// A checkbox partly ticked.
  final bool mixed;

  /// One of a set where only one is selected: a radio.
  final bool inGroup;

  /// Chosen, for a tab or an option. Null: it is no choice.
  final bool? selected;

  /// Ticked, for a checkbox or a radio. Null: it is neither.
  final bool? checked;

  /// On, for a switch. Null: it is no switch.
  final bool? toggled;

  /// Open, for a disclosure. Null: it opens nothing.
  final bool? expanded;

  /// What it holds is wrong: the part is told ([WidgetState.error]).
  final bool error;

  /// An optional focus node to use as the focus node for this widget.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first shows.
  final bool autofocus;

  /// The states, when the caller watches or drives them.
  final WidgetStatesController? statesController;

  /// A corner its pop and tint follow when [outline] is null; 0 takes the theme's control step (`shapes.small`).
  final double radius;

  /// False when the part draws its focus itself.
  final bool ring;

  /// Whether hover and press tint the part.
  final bool tint;

  /// The tint on a part that isn't paper: the letters' colour.
  final Color? tintColor;

  /// The part lands a pixel under the finger.
  final bool sink;

  /// Whether the part rises on a hard shadow and sinks when pressed.
  final bool plate;

  /// A part under the smallest target: its target is the smallest target round it, inside a row too ([comicTargetOf]).
  final bool target;

  /// Where the part stands in its target when the target is larger: centred, or on the edges named
  /// ([AlignmentDirectional.centerStart] keeps a bare part on its column's start keyline), the target growing away
  /// from them. A tap anywhere in the target reaches the part.
  final AlignmentGeometry targetAlignment;

  /// Waiting: takes no press, keeps its focus and its surface.
  final bool busy;

  /// More keys, on top of Enter and Space: arrows on a radio group, a slider.
  final KeyEventResult Function(FocusNode node, KeyEvent event)? keys;

  /// A styled part's outline, for its states: the pop and the tint follow it in place of [radius]. Null keeps [radius].
  final WidgetStateProperty<OutlinedBorder?>? outline;

  /// A styled part's tint for its states, as `ButtonStyle.overlayColor`: drawn as given in place of the look's colour at
  /// 10% under the press (and nothing under the pointer). Null for a state keeps the look's.
  final WidgetStateProperty<Color?>? overlay;

  /// The pointer over the part. Null: [SystemMouseCursors.click] while it takes presses,
  /// [SystemMouseCursors.basic] while it is disabled or busy.
  final MouseCursor? mouseCursor;

  /// The part's style, read for each state: its `mouseCursor` over [mouseCursor], its `depth` and `shadows` for the
  /// print under a [plate], its `tapTargetSize` for the target round the part. Null: the part's own.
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
    final press = RawButton(
      onPressed: live && tap != null
          ? () {
              HapticFeedback.selectionClick();
              tap();
            }
          : null,
      onLongPress: live ? onLongPress : null,
      enabled: holds,
      selected: selected ?? checked ?? toggled ?? false,
      isError: error,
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
      expanded: expanded,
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
    return error
        ? MergeSemantics(
            child: Semantics(
              validationResult: SemanticsValidationResult.invalid,
              child: press,
            ),
          )
        : press;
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

/// A press's own outline when none is given: its [ComicPressable.radius] when set, the control step otherwise.
OutlinedBorder _defaultOutline(double radius, ComicThemeData t) => radius > 0
    ? RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius))
    : t.shapes.small;

/// What [ComicPressable] draws round a part for its [states]: the screen while it is disabled, the tint, the keys' pop
/// and the print, the sink under a press, and its target. A radio drawn on Flutter's `RawRadio` draws its surface with it
/// too, so a radio and a pressable look and move alike.
class ComicPressMarks extends StatelessWidget {
  /// Draws [child] (or what [builder] draws) for [states].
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

  /// The press's states.
  final Set<WidgetState> states;

  /// Whether it has a press to take (busy or not): false screens it back.
  final bool holds;

  /// Whether it takes a press now: false leaves it inactive by a pointer.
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

/// The look's screen under the pointer, filled in to an even tint under a press, and the keyboard's pop: under the
/// focus the part lifts up and to the start off a hard print of its outline, down and to the end, its text on a plain
/// fill. The screen and the tint are in the letters' ink, so neither shows on the lettering.
///
/// [ComicPressable] draws it over its whole surface. A part whose pressable part is smaller than its target (a tab bar's
/// indicator above its word) turns the press's own marks off and puts this around that part.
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

  /// Whether the part stands on its print ([ComicPlated]): lifted, that print shows wider, and no second one is drawn.
  final bool printed;

  /// The press's states: hovered and pressed shade it, focused pops it.
  final Set<WidgetState> states;

  /// The plain fill a part with no fill of its own stands on while it pops: the part its text was written on (a
  /// split button's half on the act surface, a trough's cell on the trough). Null: the card. Where the part pops inside
  /// its row ([ComicPopInside]), the band laid inside its print.
  final Color? ringGap;

  /// The part's outline, from the look's shape theme.
  final OutlinedBorder shape;

  /// The part.
  final Widget child;

  /// Shades under the pointer and the press.
  final bool tint;

  /// The tint on a part that isn't paper: the letters' colour. Null: the text colour.
  final Color? tintColor;

  /// A styled part's tint for these states, drawn as given.
  final Color? overlay;

  /// Pops under the keyboard's focus.
  final bool ring;

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    final ringed = ring && states.focused;
    final over = overlay;
    // A styled overlay keeps its own strength. The default is a light, even tint.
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
        over ?? (tintColor ?? t.colors.text).withValues(alpha: .10);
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
              ? -t.print.step(comicFocusLift * t.depth * r, dir)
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
                        // The pointer prints the look's screen on the part, in its letters' ink: a tone a reader
                        // sees on newsprint, where the even tint alone is a shade too close to the paper's. A
                        // press fills the tone in. A styled overlay is drawn as given, with no screen.
                        screen: over != null ? null : t.screen,
                        tone: (tintColor ?? t.colors.text).withValues(
                          alpha: _hoverTone * math.min(1, w / _hoverShade),
                        ),
                        dpr: MediaQuery.devicePixelRatioOf(context),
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

const double _hoverShade = .65;

// The strength of the screen the pointer prints, and its dots: a fine tone, small enough for a checkbox.
const double _hoverTone = .16;
const double _hoverPitch = 6;
const double _hoverDot = 1.3;

/// The pointer's and the press's tint, filling the part's outline: an even [wash], and over it [screen] in [tone].
class _WashPainter extends CustomPainter {
  _WashPainter(
    this.wash,
    this.drawn,
    this.direction, {
    this.screen,
    this.tone,
    this.dpr = 1,
  });

  final Color wash;
  final OutlinedBorder drawn;
  final TextDirection? direction;
  final ComicScreen? screen;
  final Color? tone;
  final double dpr;

  @override
  void paint(Canvas canvas, Size size) {
    final area = drawn.getOuterPath(
      Offset.zero & size,
      textDirection: direction,
    );
    canvas.drawPath(area, comicFillPaint(wash));
    final tone = this.tone;
    if (screen == null || tone == null || tone.a <= 0) return;
    screen!.paintPath(
      canvas,
      area,
      tone,
      dpr: dpr,
      pitch: _hoverPitch,
      radius: _hoverDot,
    );
  }

  @override
  bool shouldRepaint(_WashPainter o) =>
      o.wash != wash ||
      o.drawn != drawn ||
      o.direction != direction ||
      o.screen != screen ||
      o.tone != tone ||
      o.dpr != dpr;
}

/// The print a focused part pops off where it cannot lift (a row edge to edge in its list, [ComicPopInside]): a band
/// [step] deep inside its outline along the bottom and the end, as its shadow would show, with a band of [gap] inside
/// it to keep it apart from a fill near its colour.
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

/// The distance between a raised control and its hard shadow, in logical pixels, at a theme's depth of 1.
const double comicPressPlate = 3;

/// How far a disabled part is screened back toward its paper: half way, opaque.
const double comicDisabledScreen = .5;

/// Amount of paper in a screened solid fill.
const double comicDisabledFillScreen = .85;

/// A raised part with a fixed shadow. When [down] is true, the part moves
/// toward the shadow. [shape] defines both outlines.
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

  /// Pressed: the part stands on its print.
  final bool down;

  /// The part's outline, which the print repeats.
  final OutlinedBorder shape;

  /// The print's depth, in the theme's units (1: a 3 px plate, 0: none); null: the theme's.
  final double? depth;

  /// Shadows drawn in place of the print, as given; the part stays put when pressed. Null: the print.
  final List<BoxShadow>? shadows;

  /// The part.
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
        t.print.plate ?? t.colors.nightLine,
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

/// The print a focused part pops off: its outline [step] down and to the end in [color], and the part lifted by [lift]
/// laid on a plain [background], so a part with no fill of its own (a link, a quiet button, a row) pops as a panel with its
/// words on a plain fill. A part with a fill covers the background with its own; with no [background] the fill under the part
/// (a lamp, a chosen row) stays behind it.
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

/// The focus as a ring ([ComicFocusForm.ring]): [width] of [color] round the part's outline, a gap away, or just inside
/// it for a part that can't draw past its edge ([inside]).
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

/// Softens an unavailable control's colour while keeping its text distinct on a
/// flat, lightly drawn background.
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

  /// Screened back.
  final bool on;

  /// How far toward the paper, from 0 (the part as it is) to 1 (paper).
  final double amount;

  /// Gives disabled controls a muted fill and separate readable colour. An avatar
  /// outside a group instead softens its portrait as a whole.
  final bool muteFill;

  /// The part.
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

/// A focus print's colour on a filled [background] (a lamp, a chosen row): of the comic's colours, the one that shows most there.
Color _printInk(ComicThemeData t, Color background) {
  double on(Color color) => RawPalette.contrastRatio(color, background);
  return [
    t.colors.nightLine,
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
