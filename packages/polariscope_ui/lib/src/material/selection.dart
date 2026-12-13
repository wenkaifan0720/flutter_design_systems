import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../theme/theme.dart';
import 'moulding.dart';
import 'surface.dart';

/// How strong a printed face's softer words are (a selected row's second
/// line, its icons and value): over the fringes they keep 5.5:1.
const double kPrintedSoft = 0.9;

/// The selected item's face printed in the key ink, over its whole box and
/// inside it. The print has no stress of its own: the part's loads under it
/// show through the ink.
class SelectionPrint extends StatelessWidget {
  /// The print for an item of corner [radius].
  const SelectionPrint({super.key, required this.radius, this.inset = 3});

  /// The item's corner radius.
  final double radius;

  /// How far inside the item's box the print keeps.
  final double inset;

  @override
  Widget build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    // Under the focus tint, over the whole part or over this item's box, the
    // ink pulls back, so the tint shows round it.
    return MouldPrintTint(
      builder: (context, tint) {
        final at = inset + kTintPull * tint;
        final r = math.max(0.0, radius - at);
        return Padding(
          padding: EdgeInsets.all(at),
          child: PolariscopeSurface(
            optics: opticsOf(context),
            mould: Mould(
              ground: theme.colors.key,
              radius: r,
              residual: 0,
              print: MouldPrint(color: theme.colors.key, radius: r),
            ),
            child: const SizedBox.expand(),
          ),
        );
      },
    );
  }
}

/// A selected face: [child] over its [SelectionPrint], kept inside the
/// print, so the halos round its letters, in the print's ink, never spill
/// onto the plastic round it (a descender at the print's edge would).
class PrintedFace extends StatelessWidget {
  /// [child] printed in an item of corner [radius].
  const PrintedFace({
    super.key,
    required this.radius,
    required this.child,
    this.inset = 3,
  });

  /// The item's corner radius.
  final double radius;

  /// How far inside the item's box the print keeps.
  final double inset;

  /// The face.
  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
    alignment: Alignment.center,
    children: [
      Positioned.fill(
        child: SelectionPrint(radius: radius, inset: inset),
      ),
      ClipRRect(clipper: _PrintClip(radius, inset), child: child),
    ],
  );
}

class _PrintClip extends CustomClipper<RRect> {
  const _PrintClip(this.radius, this.inset);

  final double radius;
  final double inset;

  @override
  RRect getClip(Size size) => RRect.fromRectAndRadius(
    (Offset.zero & size).deflate(inset),
    Radius.circular(math.max(0, radius - inset)),
  );

  @override
  bool shouldReclip(_PrintClip oldClipper) =>
      radius != oldClipper.radius || inset != oldClipper.inset;
}

/// Eases a selected item's rect from one place to the next.
class SelectionSlide extends StatefulWidget {
  /// Slides to [rect] over [duration]; Reduce Motion jumps.
  const SelectionSlide({
    super.key,
    required this.rect,
    required this.builder,
    this.duration = const Duration(milliseconds: 220),
  });

  /// Where the selected item is, or null for none.
  final Rect? rect;

  /// Builds with the rect on the way there.
  final Widget Function(BuildContext context, Rect? rect) builder;

  /// How long the slide takes.
  final Duration duration;

  @override
  State<SelectionSlide> createState() => _SelectionSlideState();
}

class _SelectionSlideState extends State<SelectionSlide>
    with SingleTickerProviderStateMixin {
  late final AnimationController _t = AnimationController(
    vsync: this,
    duration: widget.duration,
  );
  late final CurvedAnimation _curve = CurvedAnimation(
    parent: _t,
    curve: const Cubic(0.2, 0.7, 0.25, 1),
  );
  Rect? _from;
  Rect? _to;

  @override
  void initState() {
    super.initState();
    _to = widget.rect;
    _t.value = 1;
  }

  @override
  void didUpdateWidget(SelectionSlide old) {
    super.didUpdateWidget(old);
    if (widget.rect == _to) return;
    final now = _current;
    _from = now ?? widget.rect;
    _to = widget.rect;
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (reduce || _from == null || _to == null) {
      _t.value = 1;
    } else {
      _t.forward(from: 0);
    }
  }

  Rect? get _current {
    if (_t.value >= 1 || _from == null || _to == null) return _to;
    return Rect.lerp(_from, _to, _curve.value);
  }

  @override
  void dispose() {
    _curve.dispose();
    _t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _t,
    builder: (context, _) => widget.builder(context, _current),
  );
}
