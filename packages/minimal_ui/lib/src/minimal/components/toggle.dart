import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../component_themes.dart';
import '../helpers/cap_label.dart';
import '../helpers/styled.dart';
import '../helpers/tap_band.dart';
import '../shapes.dart';
import '../helpers/slots.dart';
import '../theme.dart';
import 'pressable.dart';
import '../helpers/pointer_tint.dart';

/// A switch, for a setting that changes at once. It can be pressed or dragged.
///
/// Give it a [label] for a screen reader; with [showLabel] it is also shown
/// beside the switch.
///
/// ```dart
/// MinimalSwitch(value: remind, label: const Text('Reminders'), onChanged: (v) => setState(() => remind = v))
/// ```
class MinimalSwitch extends StatelessWidget {
  /// A switch that is on when [value] is true.
  const MinimalSwitch({
    super.key,
    required this.value,
    this.onChanged,
    this.label,
    this.showLabel = false,
    this.style,
    this.focusNode,
    this.autofocus = false,
  }) : assert(!showLabel || label != null, 'showLabel prints the label');

  /// Whether it is on.
  final bool value;

  /// Called with the new value; null disables it.
  final ValueChanged<bool>? onChanged;

  /// What it switches, as a [Text]: the name for a screen reader, and shown
  /// with [showLabel].
  final Widget? label;

  /// Whether [label] is shown after the switch. Pressing it works too.
  final bool showLabel;

  /// Its style, over [MinimalComponentThemes.switchTheme]. `backgroundColor` is
  /// the track, `foregroundColor` the thumb, `padding` the gap between them.
  ///
  /// Doesn't use `iconSize`.
  final MinimalStyle? style;

  /// {@macro minimal.focusNode}
  final FocusNode? focusNode;

  /// {@macro minimal.autofocus}
  final bool autofocus;

  void _commit(bool value) {
    HapticFeedback.selectionClick();
    onChanged?.call(value);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final enabled = onChanged != null;
    final duration = MinimalMotion.of(context).fast;
    // In light the thumb is always the paper: a white knob, which holds 3:1
    // on every light accent and on the off track (ember's ink onAccent would
    // read as a hole in the track). In dark, on, it is the words the accent
    // carries (white on the standard indigo, the dark ink on graphite's and
    // ember's light fills); off, a ground-dark knob would read as a hole
    // punched in the grey track, so it takes the light ink.
    Color ink({required bool on}) => t.isLightAppearance
        ? t.card
        : (on ? t.primaryForeground : t.foreground);
    final layers = <MinimalStyle?>[style, t.components.switchTheme];
    // The track is a capsule by role (square under a square scale); the
    // thumb sits concentric inside it.
    final rest = RawStyleOf(layers, const {});
    final track = minimalTrackOutline(t, rest);
    final geo = _geometry(rest, Directionality.of(context));

    final alignment =
        MinimalTapAlignment.maybeOf(context) ??
        AlignmentDirectional.centerStart;
    // The track keeps its own size where a column stretches its children
    // (a form's column): it stood the column's width, the words unseen.
    return Align(
      alignment: alignment,
      widthFactor: 1,
      heightFactor: 1,
      child: MinimalStillUnderPointer(
        child: MinimalPressable(
          focusNode: focusNode,
          autofocus: autofocus,
          onPressed: enabled ? () => _commit(!value) : null,
          enabled: enabled,
          shape: showLabel ? t.shapes.mark : track,
          // A bare mark stands on its start keyline, its target growing
          // toward the end (a list row's trailing slot says the end).
          tapAlignment: alignment,

          style: rest.press,
          semanticLabel: minimalSlotText(label),
          // On the pressable's own node: one control, a switch, that announces
          // its on/off state.
          toggled: value,
          builder: (context, states) => _labelled(
            t,
            rest,
            RawSwitchDrag(
              value: value,
              onChanged: enabled ? _commit : null,
              travel: geo.travel,
              builder: (context, thumb) => AnimatedContainer(
                duration: duration,
                curve: MinimalMotion.of(context).curve,
                width: geo.box.width,
                height: geo.box.height,
                padding: geo.inset,
                decoration: _track(t, layers, states, thumb.position, track),
                child: AnimatedAlign(
                  // A dragged thumb follows the finger exactly.
                  duration: thumb.isHeld ? Duration.zero : duration,
                  curve: MinimalMotion.of(context).curve,
                  alignment: AlignmentDirectional(thumb.position * 2 - 1, 0),
                  child: AnimatedContainer(
                    duration: duration,
                    curve: MinimalMotion.of(context).curve,
                    width: geo.thumb,
                    height: geo.thumb,
                    decoration: _knob(
                      t,
                      RawStyleOf(layers, _at(states, thumb.isOn)),
                      ink(on: thumb.isOn),
                      track,
                      geo.inset.top,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// [states] for the side the thumb is on.
  static Set<WidgetState> _at(Set<WidgetState> states, bool on) => {
    ...states.where((s) => s != WidgetState.selected),
    if (on) WidgetState.selected,
  };

  /// The track, between its two colours while the thumb is dragged.
  static Decoration _track(
    MinimalThemeData t,
    List<MinimalStyle?> layers,
    Set<WidgetState> states,
    double fraction,
    OutlinedBorder track,
  ) {
    final off = RawStyleOf(layers, _at(states, false));
    final on = RawStyleOf(layers, _at(states, true));
    final now = fraction >= 0.5 ? on : off;
    final fill = Color.lerp(
      off.backgroundColor ?? t.input,
      on.backgroundColor ?? t.primary,
      fraction,
    );
    // Under a hovering pointer, a neutral halo just outside the track.
    final hovered =
        states.contains(WidgetState.hovered) &&
        !states.contains(WidgetState.pressed) &&
        now.resolvedOverlayColor == null;
    return minimalFrame(
      now.shape ?? track,
      fill: fill,
      side: now.borderSide(null, t.borderWidth),
      shadows: hovered
          ? [
              BoxShadow(
                color: t.foreground.withValues(alpha: 0.22),
                spreadRadius: 2,
              ),
            ]
          : null,
    );
  }

  /// The thumb, in the track's shape.
  static Decoration _knob(
    MinimalThemeData t,
    RawStyleOf so,
    Color own,
    OutlinedBorder track,
    double inset,
  ) {
    final shape = MinimalShapes.inset(so.shape ?? track, inset);
    return minimalFrame(
      shape is StadiumBorder ? const CircleBorder() : shape,
      fill: so.foregroundColor ?? own,
      shadows: so.lift(t, null),
    );
  }

  /// The switch, with its label when that is shown.
  Widget _labelled(MinimalThemeData t, RawStyleOf rest, Widget track) {
    final label = this.label;
    if (!showLabel || label == null) return track;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        track,
        const SizedBox.square(dimension: MinimalSpacing.s8),
        Flexible(
          // The words by their capitals, on the track's middle.
          child: ExcludeSemantics(
            child: minimalCapLabel(
              minimalText(
                label,
                // The ink on or off: the quiet ink would read as disabled.
                style: rest.text(
                  t.bodySmall,
                  onChanged != null ? t.foreground : t.mutedForeground,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<bool>('value', value))
      ..add(ObjectFlagProperty<ValueChanged<bool>>.has('onChanged', onChanged))
      ..add(DiagnosticsProperty<Widget>('label', label, defaultValue: null))
      ..add(FlagProperty('showLabel', value: showLabel, ifTrue: 'showLabel'))
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'));
  }
}

// The track and thumb: a 32 × 18 track, 2 px of it showing around the
// thumb; a style's sizes and padding draw over them.
const Size _trackSize = Size(32, 18);
const double _inset = 2;

/// The sizes of a switch: its track, the gap around the thumb, the thumb and
/// how far it moves.
typedef _SwitchGeometry = ({
  Size box,
  EdgeInsets inset,
  double thumb,
  double travel,
});

/// The sizes that the style [so] gives.
_SwitchGeometry _geometry(RawStyleOf so, TextDirection direction) {
  final box = so.boxSize(_trackSize);
  final inset = so.padding(direction) ?? const EdgeInsets.all(_inset);
  final thumb = math.max(0.0, box.height - inset.vertical);
  return (
    box: box,
    inset: inset,
    thumb: thumb,
    travel: math.max(1.0, box.width - thumb - inset.horizontal),
  );
}
