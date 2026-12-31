/// Pushing the thumb of a switch with a finger or a mouse.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';

import 'internal/drags.dart' show controlDragDevices;

/// Lets a finger or a mouse push the thumb of a switch to the other side.
///
/// Letting go past the middle, or with a throw, turns the switch, and a shorter
/// push goes back. Put it round the track, inside the button that a tap
/// presses.
///
/// ```dart
/// RawButton(
///   role: RawButtonRole.toggleSwitch,
///   checked: true,
///   onPressed: () {},
///   builder: (context, states, _) => RawSwitchDrag(
///     value: true,
///     onChanged: (value) {},
///     builder: (context, thumb) => SizedBox(
///       width: 44,
///       height: 24,
///       child: AnimatedAlign(
///         // While it is pushed, the thumb is where the finger is.
///         duration: thumb.isHeld
///             ? Duration.zero
///             : const Duration(milliseconds: 150),
///         alignment: AlignmentDirectional(2 * thumb.position - 1, 0),
///         child: const Text('●'),
///       ),
///     ),
///   ),
/// )
/// ```
///
/// {@category Forms & fields}
class RawSwitchDrag extends StatefulWidget {
  /// Pushes the thumb that [builder] draws.
  const RawSwitchDrag({
    super.key,
    required this.value,
    required this.onChanged,
    this.travel,
    required this.builder,
  });

  /// Whether the switch is on.
  final bool value;

  /// Called with the new value when a push turns the switch. Null disables it.
  final ValueChanged<bool>? onChanged;

  /// How far the thumb moves between off and on. Null is the width of what
  /// [builder] draws less its height, which fits a thumb with the same gap on
  /// all sides.
  final double? travel;

  /// Draws the switch with its thumb at `thumb`.
  final Widget Function(BuildContext context, RawSwitchThumb thumb) builder;

  @override
  State<RawSwitchDrag> createState() => _RawSwitchDragState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('value', value: value, ifTrue: 'on', ifFalse: 'off'))
      ..add(DoubleProperty('travel', travel, defaultValue: null))
      ..add(
        FlagProperty('enabled', value: onChanged != null, ifFalse: 'disabled'),
      )
      ..add(ObjectFlagProperty<ValueChanged<bool>?>.has('onChanged', onChanged))
      ..add(
        ObjectFlagProperty<
          Widget Function(BuildContext context, RawSwitchThumb thumb)
        >.has('builder', builder),
      );
  }
}

/// Where the thumb of a switch is.
///
/// {@category Forms & fields}
@immutable
class RawSwitchThumb {
  /// A thumb at [position].
  const RawSwitchThumb(this.position, {this.isHeld = false});

  /// Its place, from 0 for off to 1 for on. Without a push it is the switch's
  /// value, so that you animate the way there.
  final double position;

  /// Whether a finger or a mouse pushes it. Draw it at [position] then, without
  /// an animation.
  final bool isHeld;

  /// Whether it is on the side for on, to which letting go would turn it.
  bool get isOn => position >= 0.5;

  @override
  bool operator ==(Object other) =>
      other is RawSwitchThumb &&
      other.position == position &&
      other.isHeld == isHeld;

  @override
  int get hashCode => Object.hash(position, isHeld);
}

class _RawSwitchDragState extends State<RawSwitchDrag> {
  double? _thumb;
  double _travel = 1;

  @override
  void didUpdateWidget(RawSwitchDrag oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Turned or disabled by the app in the middle of a push.
    if (widget.onChanged == null || widget.value != oldWidget.value) {
      _thumb = null;
    }
  }

  // How far on [dx] pixels to the right push the thumb.
  double _on(double dx) =>
      Directionality.of(context) == TextDirection.rtl ? -dx : dx;

  void _start(DragStartDetails details) {
    final size = context.size!;
    _travel = math.max(1, widget.travel ?? size.width - size.height);
    setState(() => _thumb = widget.value ? 1 : 0);
  }

  void _update(DragUpdateDetails details) {
    final thumb = _thumb;
    if (thumb == null) return;
    final by = _on(details.delta.dx) / _travel;
    setState(() => _thumb = clampDouble(thumb + by, 0, 1));
  }

  void _end(DragEndDetails details) {
    final thumb = _thumb;
    if (thumb == null) return;
    setState(() => _thumb = null);
    final speed = _on(details.velocity.pixelsPerSecond.dx);
    final on = speed.abs() > 300 ? speed > 0 : thumb >= 0.5;
    if (on != widget.value) widget.onChanged?.call(on);
  }

  void _cancel() {
    if (_thumb != null) setState(() => _thumb = null);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onChanged != null;
    return GestureDetector(
      supportedDevices: controlDragDevices,
      // Also between the thumb and the ends, where a track may have nothing to
      // hit.
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onHorizontalDragStart: enabled ? _start : null,
      onHorizontalDragUpdate: enabled ? _update : null,
      onHorizontalDragEnd: enabled ? _end : null,
      onHorizontalDragCancel: enabled ? _cancel : null,
      child: widget.builder(
        context,
        RawSwitchThumb(
          _thumb ?? (widget.value ? 1 : 0),
          isHeld: _thumb != null,
        ),
      ),
    );
  }
}
