import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../paint/canvas.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// The texts of one row of a list or a table, blue behind while it is chosen.
class MacOsXRowCells extends StatelessWidget {
  /// A row with [cells].
  const MacOsXRowCells({
    super.key,
    required this.isLit,
    this.isDisabled = false,
    required this.layers,
    required this.words,
    this.icon,
    required this.cells,
  });

  /// Whether it is chosen.
  final bool isLit;

  /// Whether nothing can be chosen.
  final bool isDisabled;

  /// The styles of the list, the strongest first.
  final List<MacOsXStyle?> layers;

  /// The text style.
  final TextStyle words;

  /// A picture at the start, 16 pixels large; null for none.
  final Widget? icon;

  /// The texts from the start to the end, and how wide the column of each is; null
  /// for all there is. Numbers stand at the end of theirs.
  final List<({String text, double? width, bool numeric})> cells;

  /// The height of a row with text in [words].
  static double heightOf(BuildContext context, TextStyle words) => math.max(
    (macOsXLineOf(context, words) * 18 / 16).roundToDouble(),
    RawTapTargets.of(context).sizeOn().height,
  );

  @override
  Widget build(BuildContext context) {
    final c = MacOsXTheme.of(context).colors;
    final look = RawStyleOf(layers, {if (isLit) WidgetState.selected});
    final ink = macOsXInk(look.foregroundColor ?? c.text, disabled: isDisabled);
    final scale = macOsXLineOf(context, words) / 16;
    final icon = this.icon;
    Widget cell(({String text, double? width, bool numeric}) cell) => Padding(
      // The words stand a little below the middle.
      padding: EdgeInsets.fromLTRB(3 * scale, 2 * scale, 3 * scale, 0),
      child: Align(
        alignment: cell.numeric
            ? AlignmentDirectional.centerEnd
            : AlignmentDirectional.centerStart,
        child: macOsXLabel(Text(cell.text), style: words, color: ink),
      ),
    );
    return MacOsXPaint(
      painter: (canvas) {
        if (!isLit) return;
        final MacOsXCanvas(size: Size(:width, :height)) = canvas;
        // A line stays free between two rows.
        canvas.rect(
          0,
          0,
          width,
          height - 1,
          look.backgroundColor ?? c.selection,
        );
      },
      child: Row(
        children: [
          if (icon != null)
            Padding(
              padding: EdgeInsetsDirectional.only(start: 3 * scale),
              child: SizedBox.square(
                dimension: 16 * scale,
                child: ExcludeSemantics(child: FittedBox(child: icon)),
              ),
            ),
          for (final (i, each) in cells.indexed)
            if (each.width case final width?)
              SizedBox(
                width: math.max(
                  0,
                  width - (i == 0 && icon != null ? 19 * scale : 0),
                ),
                child: cell(each),
              )
            else
              Expanded(child: cell(each)),
        ],
      ),
    );
  }
}
