import 'package:flutter/widgets.dart';

import '../grid/device_box.dart';
import '../icons/icons.dart';
import '../theme/theme.dart';
import 'common.dart';

/// The [error] under a control, with its icon and the space above it.
Widget pixelErrorLine(BuildContext context, Widget error) {
  final theme = PixelTheme.of(context);
  final c = theme.colors;
  return Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const PixelGapY(2),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ExcludeSemantics(
            child: pixelFirstLine(
              context,
              theme.textTheme.caption,
              PixelIcon(PixelIcons.error, color: c.danger.face),
            ),
          ),
          const PixelGapX(2),
          Expanded(
            child: PixelDeviceBox(
              alignment: AlignmentDirectional.centerStart,
              style: theme.textTheme.caption,
              child: DefaultTextStyle.merge(
                style: theme.textTheme.caption.copyWith(color: c.dangerText),
                child: error,
              ),
            ),
          ),
        ],
      ),
    ],
  );
}
