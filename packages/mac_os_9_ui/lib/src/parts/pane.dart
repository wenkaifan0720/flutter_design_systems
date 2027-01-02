// Only for this package, so its small members go without a comment.
// ignore_for_file: public_member_api_docs

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A raised pane with a hard shadow.
class MacOs9Pane extends StatelessWidget {
  const MacOs9Pane({super.key, required this.layers, required this.child});

  final List<MacOs9Style?> layers;
  final Widget child;

  /// The shadow of a pane, to the right and below.
  static void shadow(MacOs9Canvas canvas, Color color) => canvas
    ..rect(2, canvas.height, canvas.width - 1, 1, color)
    ..rect(canvas.width, 2, 1, canvas.height - 2, color);

  @override
  Widget build(BuildContext context) {
    final theme = MacOs9Theme.of(context);
    final c = theme.colors, s = c.shades;
    final grid = MacOs9Grid.of(context);
    final look = MacOs9StyleOf(layers, const {});
    final side = MacOs9Theme.isTouched(context) ? 14 : 10;
    final room =
        look.pixelPadding(grid, Directionality.of(context)) ??
        (left: side, top: side, right: side, bottom: side);
    return MacOs9Paint(
      painter: (canvas) {
        final w = canvas.width, h = canvas.height;
        shadow(canvas, s[2]);
        canvas
          ..rect(0, 0, w, h, s[0])
          ..rect(1, 1, w - 2, h - 2, look.backgroundColor ?? c.face)
          ..rect(1, 1, w - 3, 1, s[15])
          ..rect(1, 1, 1, h - 3, s[15])
          ..rect(w - 2, 2, 1, h - 3, s[9])
          ..rect(2, h - 2, w - 3, 1, s[9]);
      },
      child: Padding(
        padding: EdgeInsets.all(grid.size(2)),
        child: RawScrollingBody(
          minChildHeight: grid.size(
            3 * macOs9LineOf(context, theme.textTheme.body),
          ),
          childMayScroll: true,
          padding: EdgeInsets.fromLTRB(
            grid.size(room.left - 2),
            grid.size(room.top - 2),
            grid.size(room.right - 2),
            grid.size(room.bottom - 2),
          ),
          child: DefaultTextStyle(
            style: look
                .text(theme.textTheme.body)
                .copyWith(color: look.foregroundColor ?? c.text),
            child: child,
          ),
        ),
      ),
    );
  }
}
