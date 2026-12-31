/// The label over a field, for the widgets of this package. Not exported.
library;

import 'package:flutter/widgets.dart';

import 'cut.dart';
import 'label.dart';
import 'theme.dart';

/// The line of a [CyberdeckFieldLabel], without the space below it.
Widget cyberdeckFieldLabelLine(
  BuildContext context,
  Widget label, {
  bool enabled = true,
  bool isError = false,
}) {
  final theme = CyberdeckTheme.of(context);
  final c = theme.colors;
  final pipColor = !enabled
      ? c.textFaint
      : (isError ? c.danger : cyberdeckRailColor(c));
  return Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      ExcludeSemantics(
        child: CustomPaint(
          size: const Size.square(6),
          painter: _LabelDiamondPainter(pipColor),
        ),
      ),
      const SizedBox(width: CyberdeckSpacing.small),
      Flexible(
        child: cyberdeckText(
          context,
          label,
          caps: true,
          inherit: false,
          style: cyberdeckLabelStyle(context, theme.textTheme.caption).copyWith(
            color: !enabled ? c.textFaint : (isError ? c.danger : c.textMuted),
          ),
        ),
      ),
    ],
  );
}

class _LabelDiamondPainter extends CustomPainter {
  const _LabelDiamondPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    paintCyberdeckDiamond(
      canvas,
      Offset(size.width / 2, size.height / 2),
      size.width / 2,
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_LabelDiamondPainter old) => old.color != color;
}
