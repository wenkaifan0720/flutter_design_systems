import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../theme/theme.dart';
import 'moulding.dart';
import 'relief.dart';
import 'stress.dart';
import 'surface.dart';

/// How a selected segment, tab, destination or chip shows in the plastic.
///
/// Three candidates for M1's study; the one chosen stays and this enum goes.
enum SelectionMark {
  /// A steady gentle load under the selected item: soft rings round its
  /// label.
  load,

  /// The selected item's face printed in the key ink.
  print,

  /// The selected item moulded thicker: a raised boss whose step holds
  /// moulding stress, a bright outline inside the part.
  boss,
}

/// The mark the parts use when none is given. Not exported: the M1 sheets
/// set it to compare.
SelectionMark polariscopeSelectionMark = SelectionMark.print;

/// The steady load of [SelectionMark.load] for an item of [size].
PolariscopeLoad selectionLoad(Size size) => PolariscopeLoad(
  size.center(Offset.zero),
  0.34,
  (size.shortestSide * 0.42).clamp(8.0, 18.0),
);

/// How much thicker a boss is than its part.
const double kSelectionBossThickness = 0.8;

/// Draws [mark] over a selected item's whole box: a printed face, a steady
/// load or a boss. It rests on the part (its stress carries in) and keeps
/// inside the item.
class SelectionMarkBox extends StatelessWidget {
  /// The mark for an item of corner [radius].
  const SelectionMarkBox({
    super.key,
    required this.mark,
    required this.radius,
    this.inset = 3,
  });

  /// Which mark.
  final SelectionMark mark;

  /// The item's corner radius.
  final double radius;

  /// How far inside the item's box the mark keeps.
  final double inset;

  @override
  Widget build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final r = math.max(0.0, radius - inset);
    return Padding(
      padding: EdgeInsets.all(inset),
      child: switch (mark) {
        // A print of its own over the item: no stress of its own, so only
        // the part's loads under it show through the ink.
        SelectionMark.print => PolariscopeSurface(
          optics: opticsOf(context),
          mould: Mould(
            ground: theme.colors.key,
            radius: r,
            residual: 0,
            print: MouldPrint(color: theme.colors.key, radius: r),
          ),
          child: const SizedBox.expand(),
        ),
        SelectionMark.load || SelectionMark.boss => LayoutBuilder(
          builder: (context, constraints) {
            final size = constraints.biggest;
            final boss = mark == SelectionMark.boss;
            return PolariscopeSurface(
              optics: opticsOf(context),
              mould: Mould(
                ground: Relief.maybeOf(context) ?? theme.colors.stage,
                radius: r,
                residual: boss ? 1.3 : 0,
                thickness: boss ? 1 + kSelectionBossThickness : 1,
                loads: boss ? const [] : [selectionLoad(size)],
              ),
              child: SizedBox.fromSize(size: size),
            );
          },
        ),
      },
    );
  }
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
