import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/item.dart';
import '../material/moulding.dart';
import '../material/surface.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A slider: a pill of plastic with a slot along it and a pin pressed in at
/// the value. The stress rides with the pin as it slides.
///
/// ```dart
/// PolariscopeSlider(value: v, onChanged: (x) => setState(() => v = x))
/// ```
///
/// {@category Inputs}
class PolariscopeSlider extends StatelessWidget {
  /// A slider of [value] between [min] and [max].
  const PolariscopeSlider({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.onChangeStart,
    this.onChangeEnd,
    this.semanticLabel,
    this.semanticFormatterCallback,
    this.focusNode,
    this.autofocus = false,
  });

  /// The value.
  final double value;

  /// Called as it changes; null disables it.
  final ValueChanged<double>? onChanged;

  /// The least value.
  final double min;

  /// The greatest value.
  final double max;

  /// Steps it snaps to, or null for none.
  final int? divisions;

  /// Called as a drag starts.
  final ValueChanged<double>? onChangeStart;

  /// Called as a drag ends.
  final ValueChanged<double>? onChangeEnd;

  /// What a screen reader calls it.
  final String? semanticLabel;

  /// What a screen reader hears of the value.
  final String Function(double value)? semanticFormatterCallback;

  /// Its focus node.
  final FocusNode? focusNode;

  /// Whether it takes focus when it appears.
  final bool autofocus;

  @override
  Widget build(BuildContext context) => RawSlider(
    value: value,
    onChanged: onChanged,
    min: min,
    max: max,
    divisions: divisions,
    onChangeStart: onChangeStart,
    onChangeEnd: onChangeEnd,
    semanticLabel: semanticLabel,
    semanticFormatterCallback: semanticFormatterCallback,
    focusNode: focusNode,
    autofocus: autofocus,
    thumbSize: const Size(32, 32),
    trackBuilder: (context, details) => _Track(details),
  );
}

class _Track extends StatelessWidget {
  const _Track(this.details);

  final RawSliderDetails details;

  @override
  Widget build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    final off = !details.enabled;
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        const h = 32.0;
        final rtl = Directionality.of(context) == TextDirection.rtl;
        final inset = details.inset;
        final along = inset + (w - 2 * inset) * details.fraction;
        final x = rtl ? w - along : along;
        final slot = Rect.fromLTRB(12, h / 2 - 2, w - 12, h / 2 + 2);
        final pin = Offset(x, h / 2);
        return SizedBox(
          width: w,
          height: h,
          child: Moulding(
            mould: Mould(
              ground: off ? c.annealed : groundOf(context),
              radius: h / 2,
              annealed: off,
              slot: slot,
              pins: [MouldPin(pin, 10)],
            ),
            focused: details.states.contains(WidgetState.focused),
            enabled: !off,
            core: 11,
            child: Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: _TrackPainter(
                      slot: slot,
                      pin: pin,
                      rtl: rtl,
                      fill: off ? c.annealedInk : c.key,
                      // By day the light field alone leaves the slot too
                      // faint: it is printed in soft ink.
                      groove: off
                          ? c.annealed
                          : c.isDay
                          ? c.inkSoft.withValues(alpha: 0.7)
                          : c.rule,
                    ),
                  ),
                ),
                Positioned.fromRect(
                  rect: Rect.fromCircle(center: pin, radius: 10),
                  child: ItemCue(
                    hovered: hoveredIn(details.states),
                    enabled: !off,
                    circle: true,
                    inset: 0,
                    child: const SizedBox.expand(),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _TrackPainter extends CustomPainter {
  _TrackPainter({
    required this.slot,
    required this.pin,
    required this.rtl,
    required this.fill,
    required this.groove,
  });

  final Rect slot;
  final Offset pin;
  final bool rtl;
  final Color fill;
  final Color groove;

  @override
  void paint(Canvas canvas, Size size) {
    final r = Radius.circular(slot.height / 2);
    canvas.drawRRect(RRect.fromRectAndRadius(slot, r), Paint()..color = groove);
    final filled = rtl
        ? Rect.fromLTRB(pin.dx, slot.top + 0.5, slot.right, slot.bottom - 0.5)
        : Rect.fromLTRB(slot.left, slot.top + 0.5, pin.dx, slot.bottom - 0.5);
    canvas
      ..drawRRect(RRect.fromRectAndRadius(filled, r), Paint()..color = fill)
      ..drawCircle(pin, 10, Paint()..color = fill);
  }

  @override
  bool shouldRepaint(_TrackPainter old) =>
      old.slot != slot ||
      old.pin != pin ||
      old.rtl != rtl ||
      old.fill != fill ||
      old.groove != groove;
}
