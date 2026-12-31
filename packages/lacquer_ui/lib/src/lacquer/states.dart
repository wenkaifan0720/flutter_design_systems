// A part's states as numbers that spring: hover, press, keyboard focus and
// selection each move on their own spring, so no state snaps.
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'theme.dart';
import 'plate.dart';

/// How far each state of a control shows, from 0 to 1.
@immutable
class LacquerStateValues implements LacquerStateLike {
  /// The values, all given.
  const LacquerStateValues({
    required this.hover,
    required this.press,
    required this.focus,
    required this.select,
  });

  @override
  final double hover;

  @override
  final double press;

  /// For the keyboard focus.
  final double focus;

  /// For a control that is selected, on or checked.
  final double select;
}

/// Builds a control with how far each of its states shows, and animates every
/// change.
class LacquerStateSprings extends StatefulWidget {
  /// Animates the change to [states].
  const LacquerStateSprings({
    super.key,
    required this.states,
    required this.builder,
    this.selected,
    this.thumb,
    this.child,
  });

  /// The states of the control.
  final Set<WidgetState> states;

  /// Whether it is selected, in place of [WidgetState.selected] in [states].
  final bool? selected;

  /// Where a finger or a mouse holds the knob of a switch, which it follows at
  /// once.
  final RawSwitchThumb? thumb;

  /// Builds the control with the current values.
  final Widget Function(
    BuildContext context,
    LacquerStateValues values,
    Widget? child,
  )
  builder;

  /// A widget that is passed to [builder] as it is.
  final Widget? child;

  @override
  State<LacquerStateSprings> createState() => _LacquerStateSpringsState();
}

class _LacquerStateSpringsState extends State<LacquerStateSprings>
    with TickerProviderStateMixin {
  late final AnimationController _hover = _make(_target(WidgetState.hovered));
  late final AnimationController _press = _make(_target(WidgetState.pressed));
  late final AnimationController _focus = _make(_target(WidgetState.focused));
  late final AnimationController _select = _make(_selected);
  late final Listenable _all = Listenable.merge([
    _hover,
    _press,
    _focus,
    _select,
  ]);

  AnimationController _make(double value) =>
      AnimationController.unbounded(vsync: this, value: value);

  bool get _off => widget.states.contains(WidgetState.disabled);

  double _target(WidgetState s) => !_off && widget.states.contains(s) ? 1 : 0;

  double get _selected =>
      widget.thumb?.position ??
      ((widget.selected ?? widget.states.contains(WidgetState.selected))
          ? 1
          : 0);

  void _to(
    AnimationController c,
    double target,
    ({double dampingRatio, double stiffness}) s, {
    bool spatial = false,
  }) {
    if (c.value == target && !c.isAnimating) return;
    final policy = RawMotionPolicy.of(context);
    c.springTo(
      target,
      spatial
          ? policy.spatial(dampingRatio: s.dampingRatio, stiffness: s.stiffness)
          : policy.effects(
              dampingRatio: s.dampingRatio,
              stiffness: s.stiffness,
            ),
    );
  }

  @override
  void didUpdateWidget(LacquerStateSprings old) {
    super.didUpdateWidget(old);
    _to(
      _hover,
      _target(WidgetState.hovered),
      LacquerMotion.of(context).hoverSpring,
    );
    final press = _target(WidgetState.pressed);
    _to(
      _press,
      press,
      press > 0
          ? LacquerMotion.of(context).pressSpring
          : LacquerMotion.of(context).releaseSpring,
      spatial: true,
    );
    _to(
      _focus,
      _target(WidgetState.focused),
      LacquerMotion.of(context).focusSpring,
    );
    if (widget.thumb?.isHeld ?? false) {
      _select.value = _selected;
      return;
    }
    _to(
      _select,
      _selected,
      LacquerMotion.of(context).toggleSpring,
      spatial: true,
    );
  }

  @override
  void dispose() {
    _hover.dispose();
    _press.dispose();
    _focus.dispose();
    _select.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _all,
    child: widget.child,
    builder: (context, child) => widget.builder(
      context,
      LacquerStateValues(
        hover: _hover.value.clamp(0.0, 1.0),
        press: _press.value.clamp(0.0, 1.0),
        focus: _focus.value.clamp(0.0, 1.0),
        select: _select.value,
      ),
      child,
    ),
  );
}

/// The colour of text on a [lacquerPlaque], [t] of the way from [rest] to the
/// colour of selected text.
Color lacquerInkOnPlaque(LacquerColors colors, Color rest, double t) =>
    RawPalette.lerpForeground(
      rest,
      colors.onLacquer,
      t,
      onA: colors.lacquer.withValues(alpha: 0),
      onB: colors.lacquer,
      page: colors.background,
    );

/// The background of something that can be selected, such as a day of a
/// calendar. [chosen] is how far it is selected, from 0 to 1.
LacquerPlate lacquerPlaque(
  LacquerThemeData theme,
  LacquerStateValues v, {
  required ShapeBorder shape,
  required Color foregroundColor,
  double chosen = 0,
  BorderSide? side,
}) {
  final c = theme.colors;
  final t = chosen.clamp(0.0, 1.0);
  return LacquerPlate(
    shape: shape,
    side: side,
    colors: c,
    fill: t > 0
        ? Color.lerp(c.lacquer.withValues(alpha: 0), c.lacquer, t)
        : null,
    edge: c.metal.withValues(alpha: t),
    stroke: theme.stroke,
    overlay: lacquerPlateOverlay(
      v,
      foregroundColor,
      metal: c.metal,
      sheen: theme.ornament.polish,
    ),
    lines: Color.lerp(c.accent, c.onLacquer, t)!,
    linesT: v.focus,
    linesInset: 4,
  );
}
