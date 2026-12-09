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

/// Minimal's on/off switch for a preference: a compact 32 × 18 track with
/// a 14 px thumb, the accent when on and the strong hairline when off. It
/// sits in a row's trailing slot beside the text that name it; give a
/// standalone switch a [label] so a screen reader can say what it turns on.
///
/// Tap or Enter/Space flips it, and a short horizontal drag throws the
/// thumb. The thumb travels in [MinimalMotion.fast] with no overshoot, and in
/// no time at all under Reduce Motion (Android's, iOS's or the web's). A
/// null [onChanged] is a disabled switch: dimmed, and it swallows taps. The
/// hit area pads out to the minimum tap target.
///
/// `showLabel: true` is the labelled register for a switch that stands on
/// its own (a sheet footer's `Create another`, a form's `Favourite`): the
/// [label] prints after the track in the small body register, in the text colour
/// on or off (an off switch is a choice, not a disabled one; the quiet text colour
/// only when the switch is disabled), and the switch and the text is one
/// control — a tap on either flips it.
///
/// [style] dresses one switch, `components.switchTheme` every one, resolved
/// with [WidgetState.selected] when on: fill (the track), foreground (the
/// thumb), edge or side (the track's border), overlay and shape (the track;
/// the thumb takes the same outline 2 px inside it). The track is a capsule
/// whatever `shapes` says: a switch is round by meaning.
///
/// ```dart
/// MinimalSwitch(value: remind, label: const Text('Reminders'), onChanged: (v) => setState(() => remind = v))
/// ```
class MinimalSwitch extends StatefulWidget {
  /// A switch showing [value].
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

  /// Null disables the switch.
  final ValueChanged<bool>? onChanged;

  /// What the switch turns on: announced, and printed beside the track
  /// with [showLabel].
  final Widget? label;

  /// Print [label] after the track, the switch and the text one control.
  final bool showLabel;

  /// This switch's style, over `components.switchTheme`.
  /// It reads `fill`, `foreground`, `shape`, `borderRadius`, `corners`,
  /// `padding`, `minimumSize`, `maximumSize`, `fixedSize`, `textStyle`,
  /// `depth`, `shadows` and `tapTargetSize`.
  final MinimalStyle? style;

  /// {@macro minimal.focusNode}
  final FocusNode? focusNode;

  /// {@macro minimal.autofocus}
  final bool autofocus;

  @override
  State<MinimalSwitch> createState() => _MinimalSwitchState();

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

/// A switch's track [box], the space [inset] round its thumb, the thumb's
/// side and how far it travels.
typedef _SwitchGeometry = ({
  Size box,
  EdgeInsets inset,
  double thumb,
  double travel,
});

/// The geometry [so] draws: its `fixedSize`, `minimumSize` and
/// `maximumSize` over the 32 × 18 track, its `padding` the space round the
/// thumb (2 px by default).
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

class _MinimalSwitchState extends State<MinimalSwitch> {
  /// The thumb's position (0 off, 1 on) while a drag holds it.
  double? _drag;

  void _commit(bool value) {
    setState(() => _drag = null);
    final onChanged = widget.onChanged;
    if (onChanged != null && value != widget.value) {
      HapticFeedback.selectionClick();
      onChanged(value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final enabled = widget.onChanged != null;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final duration = MinimalMotion.of(context).fast;
    final fraction = _drag ?? (widget.value ? 1.0 : 0.0);
    final on = fraction >= 0.5;
    // In light the thumb is always the paper: a white knob, which holds 3:1
    // on every light accent and on the off track (ember's ink onAccent would
    // read as a hole in the track). In dark, on, it is the words the accent
    // carries (white on the standard indigo, the dark ink on graphite's and
    // ember's light fills); off, a ground-dark knob would read as a hole
    // punched in the grey track, so it takes the light ink.
    final thumb = t.isLightAppearance
        ? t.card
        : (on ? t.primaryForeground : t.foreground);
    final layers = <MinimalStyle?>[widget.style, t.components.switchTheme];
    // The track is a capsule by role (square under a square scale); the
    // thumb sits concentric inside it.
    final rest = RawStyleOf(layers, const {});
    final track = rest.outline(t, RawCorner.full);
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
          focusNode: widget.focusNode,
          autofocus: widget.autofocus,
          onPressed: enabled ? () => _commit(!widget.value) : null,
          enabled: enabled,
          shape: widget.showLabel ? t.shapes.mark : track,
          // A bare mark stands on its start keyline, its target growing
          // toward the end (a list row's trailing slot says the end).
          tapAlignment: alignment,

          style: rest.press,
          semanticLabel: minimalSlotText(widget.label),
          // On the pressable's own node: one control, a switch, that announces
          // its on/off state.
          toggled: widget.value,
          builder: (context, states) => _labelled(
            t,
            rest,
            GestureDetector(
              // The pressable owns the tap and its semantics; this only throws
              // the thumb.
              excludeFromSemantics: true,
              onHorizontalDragStart: enabled
                  ? (_) => setState(() => _drag = widget.value ? 1 : 0)
                  : null,
              onHorizontalDragUpdate: enabled
                  ? (d) => setState(
                      () => _drag =
                          ((_drag ?? fraction) +
                                  (rtl ? -1 : 1) * d.delta.dx / geo.travel)
                              .clamp(0.0, 1.0),
                    )
                  : null,
              onHorizontalDragEnd: enabled
                  ? (_) => _commit((_drag ?? fraction) >= 0.5)
                  : null,
              onHorizontalDragCancel: () => setState(() => _drag = null),
              child: AnimatedContainer(
                duration: duration,
                curve: MinimalMotion.of(context).curve,
                width: geo.box.width,
                height: geo.box.height,
                padding: geo.inset,
                decoration: _track(t, layers, states, fraction, track),
                child: AnimatedAlign(
                  // A dragged thumb follows the finger exactly.
                  duration: _drag == null ? duration : Duration.zero,
                  curve: MinimalMotion.of(context).curve,
                  alignment: Alignment((rtl ? -1 : 1) * (fraction * 2 - 1), 0),
                  child: AnimatedContainer(
                    duration: duration,
                    curve: MinimalMotion.of(context).curve,
                    width: geo.thumb,
                    height: geo.thumb,
                    decoration: _knob(
                      t,
                      RawStyleOf(layers, _at(states, on)),
                      thumb,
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

  /// [states] with the switch's own on or off in place of the pressable's.
  static Set<WidgetState> _at(Set<WidgetState> states, bool on) => {
    ...states.where((s) => s != WidgetState.selected),
    if (on) WidgetState.selected,
  };

  /// The track: off, the control edge (3:1 off every background, so a switch
  /// that is off still reads as a switch); on, the accent; between them
  /// while a drag holds the thumb.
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

  /// The thumb: the track's outline [inset] inside it, so the two stay
  /// concentric (a disc in a capsule, a square in a square track). It lies
  /// flat unless a style's `depth` or `shadows` lift it.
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

  /// The track alone, or in the labelled register the text after it.
  Widget _labelled(MinimalThemeData t, RawStyleOf rest, Widget track) {
    final label = widget.label;
    if (!widget.showLabel || label == null) return track;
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
                  widget.onChanged != null ? t.foreground : t.mutedForeground,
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
}
