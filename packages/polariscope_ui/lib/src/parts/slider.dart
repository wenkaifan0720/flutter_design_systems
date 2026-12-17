import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/moulding.dart';
import '../material/surface.dart';
import '../theme/theme.dart';
import 'common.dart';
import '../material/merge.dart';

/// A slider: a pill of plastic with a slot along it and a knob printed at
/// the value.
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
    this.merge,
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

  /// Whether the part, lying in a piece of plastic (a card, a dialog, a
  /// sheet), is cut from it and shows its bands, or is a piece of its own;
  /// null leaves it to the nearest [PolariscopeMergeScope] and the theme's
  /// [PolariscopeThemeData.merges].
  final PolariscopeMerge? merge;

  @override
  Widget build(BuildContext context) => _Slider(this);
}

// The plastic holds the whole slider, its knob too: a press or a drag on
// the knob loads the plastic under it, and the load follows the pointer.
class _Slider extends StatefulWidget {
  const _Slider(this.slider);

  final PolariscopeSlider slider;

  @override
  State<_Slider> createState() => _SliderState();
}

class _SliderState extends State<_Slider> {
  final WidgetStatesController _states = WidgetStatesController();

  @override
  void dispose() {
    _states.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.slider;
    final c = PolariscopeTheme.of(context).colors;
    final off = s.onChanged == null;
    const h = 32.0;
    return LayoutBuilder(
      builder: (context, box) {
        // RawSlider's own length when its width is unbounded.
        final w = box.maxWidth.isFinite ? box.maxWidth : 144.0;
        return ValueListenableBuilder<Set<WidgetState>>(
          valueListenable: _states,
          builder: (context, states, slider) => Moulding(
            kind: PolariscopeSlider,
            merge: widget.slider.merge,
            mould: Mould(
              ground: off ? c.annealed : groundOf(context),
              radius: h / 2,
              annealed: off,
              slot: _slot(w, h),
            ),
            focused: states.contains(WidgetState.focused),
            enabled: !off,
            core: 11,
            child: slider,
          ),
          child: RawSlider(
            value: s.value,
            onChanged: s.onChanged,
            min: s.min,
            max: s.max,
            divisions: s.divisions,
            onChangeStart: s.onChangeStart,
            onChangeEnd: s.onChangeEnd,
            semanticLabel: s.semanticLabel,
            semanticFormatterCallback: s.semanticFormatterCallback,
            focusNode: s.focusNode,
            autofocus: s.autofocus,
            statesController: _states,
            thumbSize: const Size(h, h),
            trackBuilder: (context, details) => _Track(details),
          ),
        );
      },
    );
  }
}

Rect _slot(double w, double h) =>
    Rect.fromLTRB(12, h / 2 - 2, w - 12, h / 2 + 2);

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
        return SizedBox(
          width: w,
          height: h,
          child: CustomPaint(
            painter: _TrackPainter(
              slot: _slot(w, h),
              pin: Offset(x, h / 2),
              rtl: rtl,
              fill: off ? c.annealedInk : c.key,
              // By day the light field alone leaves the slot too faint: it
              // is printed in soft ink.
              groove: off
                  ? c.annealed
                  : c.isDay
                  ? c.inkSoft.withValues(alpha: 0.7)
                  : c.inkSoft.withValues(alpha: 0.5),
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
