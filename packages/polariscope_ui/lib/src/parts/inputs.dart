import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons.dart';
import '../material/moulding.dart';
import '../material/relief.dart';
import '../material/surface.dart';
import '../theme/theme.dart';
import 'common.dart';
import '../material/merge.dart';

/// A box and its words, the words pressing it too, as a `<label>` does.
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

  /// Whether the error mark stands after the label, as a field's message
  /// does: a box this small has no room for a notch of its own.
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

/// A check box moulded as a small square key; checked, its face is printed
/// with a check.
///
/// {@category Inputs}
class PolariscopeCheckbox extends StatelessWidget {
  /// A check box showing [value] (null: mixed, with [tristate]).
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
    this.merge,
  });

  /// Checked, unchecked, or null for mixed.
  final bool? value;

  /// Called with the next value; null disables it.
  final ValueChanged<bool?>? onChanged;

  /// Whether it passes through mixed.
  final bool tristate;

  /// Whether it is in error (a required box left empty).
  final bool isError;

  /// Its words, beside it; pressing them presses it.
  final Widget? label;

  /// What a screen reader hears, when [label] is not words.
  final String? semanticLabel;

  /// Its focus node.
  final FocusNode? focusNode;

  /// Whether it takes focus when it appears.
  final bool autofocus;

  bool? get _next => switch (value) {
    false => true,
    true => tristate ? null : false,
    null => false,
  };

  /// Whether the part, lying in a piece of plastic (a card, a dialog, a
  /// sheet), is cut from it and shows its bands, or is a piece of its own;
  /// null leaves it to the nearest [PolariscopeMergeScope] and the theme's
  /// [PolariscopeThemeData.merges].
  final PolariscopeMerge? merge;

  @override
  Widget build(BuildContext context) {
    final change = onChanged;
    return RawButton(
      role: RawButtonRole.checkbox,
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
                merge: merge,
                mould: Mould(
                  ground: off ? c.annealed : groundOf(context),
                  radius: 5,
                  annealed: off,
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

/// A radio button: a round key; chosen, a dot is printed at its centre.
///
/// Most radios stand in a `PolariscopeRadioGroup`, which holds the choice
/// under a legend: arrows move it and Tab stops once. Inside a Flutter
/// [RadioGroup] of your own (with ui_core's [RawRadioGroupTraversal] round
/// the radios) it does the same. Alone, give it [groupValue] and
/// [onChanged].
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
  /// The radio of [value]: in the [RadioGroup] round it, else in a group
  /// showing [groupValue].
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
    this.merge,
  });

  /// Its value.
  final T value;

  /// The group's chosen value, when it is not in a [RadioGroup].
  final T? groupValue;

  /// Called with [value] when chosen, when it is not in a [RadioGroup]; null
  /// disables it.
  final ValueChanged<T>? onChanged;

  /// Whether it can be chosen; by default, in a [RadioGroup] it can, alone
  /// it can when [onChanged] is given.
  final bool? enabled;

  /// Its words, beside it.
  final Widget? label;

  /// What a screen reader hears, when [label] is not words.
  final String? semanticLabel;

  /// Its focus node.
  final FocusNode? focusNode;

  /// Whether it takes focus when it appears.
  final bool autofocus;

  /// Whether the part, lying in a piece of plastic (a card, a dialog, a
  /// sheet), is cut from it and shows its bands, or is a piece of its own;
  /// null leaves it to the nearest [PolariscopeMergeScope] and the theme's
  /// [PolariscopeThemeData.merges].
  final PolariscopeMerge? merge;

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
  Widget build(BuildContext context) {
    final group = RadioGroup.maybeOf<T>(context);
    if (group == null) {
      final change = widget.onChanged;
      final on = widget.value == widget.groupValue;
      return RawButton(
        role: RawButtonRole.radio,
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
      child: RawRadio<T>(
        value: widget.value,
        mouseCursor: WidgetStateMouseCursor.clickable,
        toggleable: false,
        focusNode: _node,
        autofocus: widget.autofocus,
        groupRegistry: group,
        enabled: widget.enabled ?? true,
        builder: (context, radio) {
          Widget face = MouseRegion(
            onEnter: (e) => _hear(e.kind == PointerDeviceKind.mouse),
            onExit: (_) => _hear(false),
            child: Listener(
              // Hit all over, between the key and its label too: the radio
              // takes a press only where its face is hit.
              behavior: HitTestBehavior.opaque,
              child: _face(context, {
                ...radio.states,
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
            merge: widget.merge,
            mould: Mould(
              ground: off ? c.annealed : groundOf(context),
              radius: d / 2,
              annealed: off,
              // Chosen, it is moulded of the accent's dyed resin.
              dyed: on,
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

/// A switch: a knob riding in a pill; on, it sits at the end printed in the
/// key ink.
///
/// {@category Inputs}
class PolariscopeSwitch extends StatelessWidget {
  /// A switch showing [value].
  const PolariscopeSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.label,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.merge,
  });

  /// On or off.
  final bool value;

  /// Called with the next value; null disables it.
  final ValueChanged<bool>? onChanged;

  /// Its words, before it.
  final Widget? label;

  /// What a screen reader hears, when [label] is not words.
  final String? semanticLabel;

  /// Its focus node.
  final FocusNode? focusNode;

  /// Whether it takes focus when it appears.
  final bool autofocus;

  /// Whether the part, lying in a piece of plastic (a card, a dialog, a
  /// sheet), is cut from it and shows its bands, or is a piece of its own;
  /// null leaves it to the nearest [PolariscopeMergeScope] and the theme's
  /// [PolariscopeThemeData.merges].
  final PolariscopeMerge? merge;

  @override
  Widget build(BuildContext context) {
    final change = onChanged;
    return RawButton(
      role: RawButtonRole.toggleSwitch,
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
        final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
        const w = 52.0;
        const h = 30.0;
        final rtl = Directionality.of(context) == TextDirection.rtl;
        return TweenAnimationBuilder<double>(
          tween: Tween(end: value ? 1 : 0),
          duration: reduce ? Duration.zero : const Duration(milliseconds: 200),
          curve: const Cubic(0.2, 0.7, 0.25, 1),
          builder: (context, t, _) {
            final at = rtl ? 1 - t : t;
            final r = 9 + 2 * t;
            final cx = 15 + (w - 30) * at;
            final pin = Offset(cx, h / 2);
            final sw = SizedBox(
              width: w,
              height: h,
              child: Moulding(
                kind: PolariscopeSwitch,
                merge: merge,
                mould: Mould(
                  ground: off ? c.annealed : groundOf(context),
                  radius: h / 2,
                  annealed: off,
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
                  ),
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
  });

  final Offset center;
  final double radius;
  final Color fill;
  final Color ring;

  @override
  void paint(Canvas canvas, Size size) {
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
      old.ring != ring;
}
