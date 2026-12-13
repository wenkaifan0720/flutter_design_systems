import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../components/button/button.dart';
import '../theme.dart';

/// The sizes an act shows, smallest first.
enum FrostedActSize {
  /// A tile head's or a line's small pill.
  small,

  /// The ordinary button.
  regular,

  /// The wide act of a sheet's or a dialog's foot (48, the larger word).
  wide,
}

/// An act of the look's own, other than a [FrostedButton], that stands in a
/// row of acts: the size it asks for. Plumbing of the components.
abstract interface class FrostedSizedAct {
  /// The size this act asks for on its own.
  FrostedActSize get actSize;
}

/// One row of acts (a sheet's foot, a dialog's pair, a [FrostedButtonRow]):
/// every act in it shows the size the largest of them asks for, so the row
/// shows one top and one bottom whatever each act's variant. A variant
/// differs in its fill, never in the size it shows. Plumbing of the
/// components; pages place a [FrostedButtonRow].
class FrostedActRow extends InheritedWidget {
  /// Every act under [child] shows at least [size].
  const FrostedActRow({required this.size, required super.child, super.key});

  /// The size the row's acts show.
  final FrostedActSize size;

  /// The row's size above [context]; null outside a row.
  static FrostedActSize? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<FrostedActRow>()?.size;

  /// The size [act] asks for on its own.
  static FrostedActSize ask(Widget act) => switch (act) {
    FrostedButton(size: FrostedButtonSize.small) => FrostedActSize.small,
    FrostedButton(expand: true) => FrostedActSize.wide,
    FrostedButton() => FrostedActSize.regular,
    FrostedSizedAct(:final actSize) => actSize,
    _ => FrostedActSize.small,
  };

  /// [acts], each standing at the size the largest of them asks for.
  static List<Widget> wrap(List<Widget> acts) {
    var size = FrostedActSize.small;
    for (final act in acts) {
      final asked = ask(act);
      if (asked.index > size.index) size = asked;
    }
    return [for (final act in acts) FrostedActRow(size: size, child: act)];
  }

  /// What [asked] shows in the row above [context]: the larger of the two.
  static FrostedActSize shown(BuildContext context, FrostedActSize asked) {
    final row = of(context);
    return row == null || row.index <= asked.index ? asked : row;
  }

  @override
  bool updateShouldNotify(FrostedActRow oldWidget) => oldWidget.size != size;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<FrostedActSize>('size', size));
  }
}

/// A sheet's or a dialog's acts, on ui_core's [RawActionBar]: side by side
/// and sharing the row while every act fits its share, each at the size the
/// largest asks for; else stacked, each a wide act across the foot, the
/// confirming one (the last given) on top. Which of the two is the width's
/// alone to say, whatever the bar showed before. Give [acts] in reading
/// order, the dismissive one first. Plumbing of the components.
class FrostedActBar extends StatefulWidget {
  /// A bar of [acts].
  const FrostedActBar(this.acts, {super.key});

  /// The acts, the dismissive one first and the confirming one last.
  final List<Widget> acts;

  @override
  State<FrostedActBar> createState() => _FrostedActBarState();
}

// The bar keeps no state of its own (its layout picks row or stack); it stays
// a StatefulWidget as 5.1 published it.
class _FrostedActBarState extends State<FrostedActBar> {
  @override
  Widget build(BuildContext context) {
    final gap = FrostedBreakpoints.gap(context);
    return _RowOrStack(
      builder: (context, stacked) => RawActionBar(
        expanded: true,
        spacing: gap,
        overflowSpacing: gap,
        children: stacked
            ? [
                for (final act in widget.acts)
                  FrostedActRow(size: FrostedActSize.wide, child: act),
              ]
            : FrostedActRow.wrap(widget.acts),
      ),
    );
  }
}

/// Builds its bar as a row and, where that is wider than its room, as a
/// stack, before either is laid out. A stacked act's word is set larger than
/// a row's, so a stack can't say whether the row would fit: each new room, and
/// each change in the acts, asks the row itself.
class _RowOrStack extends AbstractLayoutBuilder<bool> {
  const _RowOrStack({required this.builder});

  /// Builds the bar, stacked or not.
  @override
  final Widget Function(BuildContext context, bool stacked) builder;

  @override
  _RenderRowOrStack createRenderObject(BuildContext context) =>
      _RenderRowOrStack();

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderRowOrStack renderObject,
  ) => renderObject.askAgain();
}

class _RenderRowOrStack extends RenderProxyBox
    with
        RenderObjectWithLayoutCallbackMixin,
        RenderAbstractLayoutBuilderMixin<bool, RenderBox> {
  bool _stacked = false;

  /// The room and the width of the bar as it stands, when the row was last
  /// asked; null to ask it again.
  (double, double)? _asked;

  void askAgain() => _asked = null;

  @override
  bool get layoutInfo => _stacked;

  double get _width => child?.getMaxIntrinsicWidth(double.infinity) ?? 0;

  @override
  void performLayout() {
    final room = constraints.maxWidth;
    runLayoutCallback();
    // A layout that changes neither (an act's frost forming under a pointer)
    // leaves the answer be: asking builds the row again, and what animates to
    // a new shape in it would start over, and lay this out, for ever.
    if (_asked != (room, _width)) {
      if (_stacked) {
        _stacked = false;
        runLayoutCallback();
      }
      if (_width > room + precisionErrorTolerance) {
        _stacked = true;
        runLayoutCallback();
      }
      _asked = (room, _width);
    }
    super.performLayout();
  }
}
