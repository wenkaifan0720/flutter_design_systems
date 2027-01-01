import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/dressed.dart';
import '../icons.dart';
import '../material/moulding.dart';
import '../material/relief.dart';
import '../material/surface.dart';
import '../theme/theme.dart';
import '../theme/style.dart';
import 'common.dart';

/// A control with its label, which presses it too.
class _Labelled extends StatelessWidget {
  const _Labelled({
    required this.control,
    required this.label,
    required this.disabled,
    this.error = false,
  });

  final Widget control;
  final Widget? label;
  final bool disabled;

  /// Whether the error icon is shown after the label.
  final bool error;

  @override
  Widget build(BuildContext context) {
    final l = label;
    if (l == null && !error) return control;
    final theme = PolariscopeTheme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        control,
        if (l != null) ...[
          const Gap(10),
          Flexible(
            child: DefaultTextStyle.merge(
              style: theme.textTheme.body.copyWith(
                color: disabled ? theme.colors.inkFaint : theme.colors.ink,
              ),
              child: l,
            ),
          ),
        ],
        if (error) ...[
          Gap(l == null ? 2 : 8),
          PolariscopeIcon(
            PolariscopeIcons.error,
            size: 16,
            color: theme.colors.danger,
          ),
        ],
      ],
    );
  }
}

/// A checkbox, with a label if you give one.
///
/// {@category Inputs}
class PolariscopeCheckbox extends StatelessWidget {
  /// A checkbox.
  const PolariscopeCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    this.tristate = false,
    this.isError = false,
    this.label,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// Whether it is checked; null when it is partly checked.
  final bool? value;

  /// Called with the new value; null disables it.
  final ValueChanged<bool?>? onChanged;

  /// Whether a press can also make it partly checked, with the value null.
  final bool tristate;

  /// Whether it has an error, such as a required box that isn't checked.
  final bool isError;

  /// The label beside it. A press on it counts too.
  final Widget? label;

  /// The name for a screen reader. Set it when [label] isn't a [Text].
  final String? semanticLabel;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  bool? get _next => switch (value) {
    false => true,
    true => tristate ? null : false,
    null => false,
  };

  /// Its style, over [PolariscopeThemeData.checkboxStyle].
  ///
  /// Uses `backgroundColor`, `foregroundColor`, `textStyle`, `borderRadius` and
  /// `mouseCursor`, and [PolariscopeBands] and [PolariscopeEffects].
  ///
  /// `backgroundColor` is the colour of the checked box.
  final PolariscopeStyle? style;

  @override
  Widget build(BuildContext context) => dressed(context, [
    style,
    PolariscopeTheme.of(context).checkboxStyle,
  ], _build);

  Widget _build(BuildContext context) {
    final change = onChanged;
    final layers = [style, PolariscopeTheme.of(context).checkboxStyle];
    return RawButton(
      role: RawButtonRole.checkbox,
      mouseCursor: cursorOf(layers),
      checked: value ?? false,
      mixed: value == null,
      isError: isError,
      focusNode: focusNode,
      autofocus: autofocus,
      semanticLabel:
          semanticLabel ?? (label is Text ? (label! as Text).data : null),
      onPressed: change == null ? null : () => change(_next),
      builder: (context, states, _) {
        final theme = PolariscopeTheme.of(context);
        final c = theme.colors;
        final off = disabledIn(states);
        final on = value != false;
        final box = SizedBox(
          width: 40,
          height: 40,
          child: Center(
            child: SizedBox.square(
              dimension: 20,
              child: Moulding(
                kind: PolariscopeCheckbox,
                mould: Mould(
                  ground: off ? c.annealed : groundOf(context),
                  radius: radiusOf(
                    RawStyleOf(layers, states),
                    5,
                    Directionality.of(context),
                  ),
                  annealed: off,
                  // Empty, its edge alone says a box is there.
                  outline: on ? 0 : 1,
                  print: on
                      ? MouldPrint(color: off ? c.annealedInk : c.key)
                      : null,
                ),
                pressed: pressedIn(states),
                hovered: hoveredIn(states),
                focused: focusedIn(states),
                enabled: !off,
                core: 9,
                child: on
                    ? Relief(
                        ground: off ? c.annealedInk : c.key,
                        printed: true,
                        child: Center(
                          child: theme.glyphs.build(
                            context,
                            value == null
                                ? RawGlyph.indeterminate
                                : RawGlyph.check,
                          ),
                        ),
                      )
                    : null,
              ),
            ),
          ),
        );
        return IconTheme.merge(
          data: IconThemeData(
            color: off ? c.annealed : c.onKey,
            size: 14,
            applyTextScaling: false,
          ),
          child: _Labelled(
            control: box,
            label: label,
            disabled: off,
            error: isError && !off,
          ),
        );
      },
    );
  }
}

/// A radio button, to choose one of a few options.
///
/// A [PolariscopeRadioGroup] makes them for you, with a question above. It also
/// works in Flutter's [RadioGroup], with a [RawRadioGroupTraversal] around the
/// radio buttons. Alone it needs [groupValue] and [onChanged].
///
/// ```dart
/// PolariscopeRadioGroup<String>(
///   legendText: 'Show',
///   options: const ['day', 'week'],
///   labelOf: (v) => v == 'day' ? 'Day' : 'Week',
///   groupValue: span,
///   onChanged: (v) => setState(() => span = v),
/// )
/// ```
///
/// {@category Inputs}
class PolariscopeRadio<T> extends StatefulWidget {
  /// A radio button for [value].
  const PolariscopeRadio({
    super.key,
    required this.value,
    this.groupValue,
    this.onChanged,
    this.enabled,
    this.label,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// Its value.
  final T value;

  /// The chosen value of the group, when it isn't in a [RadioGroup].
  final T? groupValue;

  /// Called with [value] when it is chosen, when it isn't in a [RadioGroup];
  /// null then disables it.
  final ValueChanged<T>? onChanged;

  /// Whether it can be chosen; when null it can in a [RadioGroup], and alone
  /// when [onChanged] is set.
  final bool? enabled;

  /// The label beside it. A press on it counts too.
  final Widget? label;

  /// The name for a screen reader. Set it when [label] isn't a [Text].
  final String? semanticLabel;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its style, over [PolariscopeThemeData.radioStyle].
  ///
  /// Uses `backgroundColor`, `foregroundColor`, `textStyle` and `mouseCursor`,
  /// and [PolariscopeBands] and [PolariscopeEffects].
  ///
  /// `backgroundColor` is the colour of the dot.
  final PolariscopeStyle? style;

  @override
  State<PolariscopeRadio<T>> createState() => _RadioState<T>();
}

class _RadioState<T> extends State<PolariscopeRadio<T>> {
  FocusNode? _own;

  FocusNode get _node => widget.focusNode ?? (_own ??= FocusNode());

  // Whether a mouse rests on the radio or its label: its control does not
  // report it.
  bool _heard = false;

  void _hear(bool heard) {
    if (mounted && heard != _heard) setState(() => _heard = heard);
  }

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  String? get _words {
    final label = widget.label;
    return widget.semanticLabel ?? (label is Text ? label.data : null);
  }

  @override
  Widget build(BuildContext context) => dressed(context, [
    widget.style,
    PolariscopeTheme.of(context).radioStyle,
  ], _build);

  Widget _build(BuildContext context) {
    final group = RadioGroup.maybeOf<T>(context);
    final cursor = cursorOf([
      widget.style,
      PolariscopeTheme.of(context).radioStyle,
    ]);
    if (group == null) {
      final change = widget.onChanged;
      final on = widget.value == widget.groupValue;
      return RawButton(
        role: RawButtonRole.radio,
        mouseCursor: cursor,
        checked: on,
        focusNode: widget.focusNode,
        autofocus: widget.autofocus,
        semanticLabel: _words,
        onPressed: change == null || widget.enabled == false
            ? null
            : () => change(widget.value),
        builder: (context, states, _) => _face(context, states, on),
      );
    }
    final words = _words;
    return MergeSemantics(
      child: RawRadioButton<T>(
        value: widget.value,
        mouseCursor: cursor ?? WidgetStateMouseCursor.clickable,
        focusNode: _node,
        autofocus: widget.autofocus,
        groupRegistry: group,
        enabled: widget.enabled ?? true,
        builder: (context, radio, radioStates) {
          Widget face = MouseRegion(
            onEnter: (e) => _hear(e.kind == PointerDeviceKind.mouse),
            onExit: (_) => _hear(false),
            child: Listener(
              // Hit all over, between the key and its label too: the radio
              // takes a press only where its face is hit.
              behavior: HitTestBehavior.opaque,
              child: _face(context, {
                ...radioStates,
                if (radio.downPosition != null) WidgetState.pressed,
                if (_heard) WidgetState.hovered,
              }, radio.value ?? false),
            ),
          );
          if (words != null) {
            face = Semantics(
              label: words,
              child: ExcludeSemantics(child: face),
            );
          }
          return face;
        },
      ),
    );
  }

  Widget _face(BuildContext context, Set<WidgetState> states, bool on) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    final off = disabledIn(states);
    const d = 22.0;
    final box = SizedBox(
      width: 40,
      height: 40,
      child: Center(
        child: SizedBox.square(
          dimension: d,
          child: Moulding(
            kind: PolariscopeRadio,
            mould: Mould(
              ground: off ? c.annealed : groundOf(context),
              radius: d / 2,
              annealed: off,
              // Chosen, it is moulded of the accent's dyed resin.
              dyed: on,
              // Its ring says a choice is there, chosen or not.
              outline: 1,
            ),
            pressed: pressedIn(states),
            hovered: hoveredIn(states),
            focused: focusedIn(states),
            enabled: !off,
            core: 9,
            child: on
                ? Center(
                    child: SizedBox.square(
                      dimension: 9,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: off ? c.annealedInk : c.key,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  )
                : null,
          ),
        ),
      ),
    );
    return _Labelled(control: box, label: widget.label, disabled: off);
  }
}

/// A switch, for a setting that is on or off.
///
/// {@category Inputs}
class PolariscopeSwitch extends StatelessWidget {
  /// A switch, on when [value] is true.
  const PolariscopeSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.label,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// Whether it is on.
  final bool value;

  /// Called with the new value; null disables it.
  final ValueChanged<bool>? onChanged;

  /// The label before it. A press on it counts too.
  final Widget? label;

  /// The name for a screen reader. Set it when [label] isn't a [Text].
  final String? semanticLabel;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its style, over [PolariscopeThemeData.switchStyle].
  ///
  /// Uses `backgroundColor`, `foregroundColor`, `textStyle` and `mouseCursor`,
  /// and [PolariscopeBands] and [PolariscopeEffects].
  ///
  /// `backgroundColor` is its colour when it is on.
  final PolariscopeStyle? style;

  @override
  Widget build(BuildContext context) => dressed(context, [
    style,
    PolariscopeTheme.of(context).switchStyle,
  ], _build);

  Widget _build(BuildContext context) {
    final change = onChanged;
    return RawButton(
      role: RawButtonRole.toggleSwitch,
      mouseCursor: cursorOf([style, PolariscopeTheme.of(context).switchStyle]),
      checked: value,
      focusNode: focusNode,
      autofocus: autofocus,
      semanticLabel:
          semanticLabel ?? (label is Text ? (label! as Text).data : null),
      onPressed: change == null ? null : () => change(!value),
      builder: (context, states, _) {
        final theme = PolariscopeTheme.of(context);
        final c = theme.colors;
        final off = disabledIn(states);
        final reduce = rawReduceMotionOf(context);
        const w = 52.0;
        const h = 30.0;
        final rtl = Directionality.of(context) == TextDirection.rtl;
        final time = reduce ? Duration.zero : const Duration(milliseconds: 200);
        const ease = Cubic(0.2, 0.7, 0.25, 1);
        // The pin goes from 15 in at one end to 15 in at the other.
        final sw = RawSwitchDrag(
          value: value,
          onChanged: change,
          travel: w - 30,
          builder: (context, thumb) => TweenAnimationBuilder<double>(
            tween: Tween(end: thumb.position),
            duration: thumb.isHeld ? Duration.zero : time,
            curve: ease,
            // The ink comes over the middle: halfway there the pin is as grey
            // as the pill.
            builder: (context, at, _) => TweenAnimationBuilder<double>(
              tween: Tween(end: thumb.isOn ? 1 : 0),
              duration: time,
              curve: ease,
              builder: (context, t, _) {
                final r = 9 + 2 * at;
                final cx = 15 + (w - 30) * (rtl ? 1 - at : at);
                final pin = Offset(cx, h / 2);
                return SizedBox(
                  width: w,
                  height: h,
                  child: Moulding(
                    kind: PolariscopeSwitch,
                    mould: Mould(
                      ground: off ? c.annealed : groundOf(context),
                      radius: h / 2,
                      annealed: off,
                      // Off, its edge alone says where the pill runs; the ink
                      // takes over as it turns on.
                      outline: 1 - t,
                      // On, it is moulded through in the key ink.
                      print: t <= 0
                          ? null
                          : MouldPrint(
                              color: Color.lerp(
                                off ? c.annealed : groundOf(context),
                                off ? c.annealedInk : c.key,
                                t,
                              )!,
                            ),
                    ),
                    pressed: pressedIn(states),
                    hovered: hoveredIn(states),
                    focused: focusedIn(states),
                    enabled: !off,
                    core: 10,
                    child: CustomPaint(
                      painter: _PinPainter(
                        center: pin,
                        radius: r,
                        fill: Color.lerp(
                          const Color(0x00000000),
                          off ? c.annealed : c.onKey,
                          t,
                        )!,
                        ring: Color.lerp(
                          off ? c.annealedInk : c.inkSoft,
                          const Color(0x00000000),
                          t,
                        )!,
                        // The ink covers the plastic's own edge line.
                        edge: t <= 0 || off
                            ? const Color(0x00000000)
                            : outlineAgainst(
                                groundOf(context),
                                light: opticsOf(context).lightField,
                              ).withValues(alpha: 1 - t),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        );
        final l = label;
        if (l == null) {
          return Padding(padding: const EdgeInsets.all(5), child: sw);
        }
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: DefaultTextStyle.merge(
                style: theme.textTheme.body.copyWith(
                  color: off ? c.inkFaint : c.ink,
                ),
                child: l,
              ),
            ),
            const Gap(12),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: sw,
            ),
          ],
        );
      },
    );
  }
}

class _PinPainter extends CustomPainter {
  _PinPainter({
    required this.center,
    required this.radius,
    required this.fill,
    required this.ring,
    required this.edge,
  });

  final Offset center;
  final double radius;
  final Color fill;
  final Color ring;
  final Color edge;

  @override
  void paint(Canvas canvas, Size size) {
    if (edge.a > 0) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Offset.zero & size,
          Radius.circular(size.height / 2),
        ).deflate(kOutlineWidth / 2),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = kOutlineWidth
          ..color = edge,
      );
    }
    if (fill.a > 0) canvas.drawCircle(center, radius, Paint()..color = fill);
    if (ring.a > 0) {
      canvas.drawCircle(
        center,
        radius - 1,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = ring,
      );
    }
  }

  @override
  bool shouldRepaint(_PinPainter old) =>
      old.center != center ||
      old.radius != radius ||
      old.fill != fill ||
      old.ring != ring ||
      old.edge != edge;
}
