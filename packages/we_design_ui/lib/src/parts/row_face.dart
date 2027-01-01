import 'package:flutter/widgets.dart';

import '../icons/icon_data.dart';
import '../icons/icons.dart';
import '../surface/face.dart';
import '../theme/colors.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'row_layout.dart';
import 'row_place.dart';

// What the rows of a list, a table and a tree share. Not exported.

/// The background of a selected row.
Color weRowChosen(WeColors colors) => colors.line;

/// How a row looks in its states, and when it is [selected].
WeFace weRowFace(
  WePart part, {
  bool selected = false,
  double? radius,
  BorderRadius? corners,
}) => WeFace(
  fill: selected ? weRowChosen(part.colors) : const Color(0x00000000),
  veil: part.veil,
  radius: radius ?? part.corners.control,
  corners: corners,
  // Its neighbours leave no room outside.
  focusGap: -2,
);

/// A row with [lead], a title, a second line, [end] and an arrow.
Widget weRow(
  BuildContext context,
  WePart part, {
  Widget? lead,
  required Widget title,
  Widget? subtitle,
  Widget? end,
  bool arrow = false,
  bool selected = false,
  BorderRadius? corners,
}) {
  final c = part.colors;
  final type = part.type;
  final least = part.look.minimumSize;
  final quiet = part.ink(c.inkMuted);
  final sign = arrow ? WeRowArrow(color: part.iconInk(c.inkFaint)) : null;
  final value = end == null
      ? null
      : weWords(
          end,
          style: type.body.copyWith(
            color: quiet,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
          iconSize: 20,
        );
  Widget row = WeRowLayout(
    lead: lead,
    // 4 more over and under the words than over and under what stands beside them.
    words: Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DefaultTextStyle(
            style: part.text(
              type.body,
              // Not as pale as a button's words.
              part.look.foregroundColor ??
                  (part.isDisabled ? c.inkFaint : c.ink),
            ),
            child: title,
          ),
          if (subtitle != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: DefaultTextStyle(
                style: type.caption.copyWith(color: part.ink(c.inkFaint)),
                child: subtitle,
              ),
            ),
        ],
      ),
    ),
    end: value,
  );
  if (sign != null) {
    row = Row(
      spacing: value == null ? 16 : 10,
      children: [
        Expanded(child: row),
        sign,
      ],
    );
  }
  final face = weRowFace(
    part,
    selected: selected,
    corners: corners ?? WeRowPlace.maybeOf(context)?.resolve(part.direction),
  );
  return WeRowPlace.none(
    child: part.surface(
      face,
      rim: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: least?.width ?? 0,
          minHeight: least?.height ?? part.rowHeight,
        ),
        child: Padding(
          padding: part.padding(
            EdgeInsets.symmetric(horizontal: weSide, vertical: part.rowRoom),
          ),
          child: IconTheme.merge(
            data: IconThemeData(
              color: part.iconInk(c.ink),
              size: part.look.iconSize ?? part.iconSize,
            ),
            child: part.look.backgroundColor == null
                ? row
                : WeOnFill(
                    fill: part.look.backgroundColor,
                    ink: part.ink(c.ink),
                    child: row,
                  ),
          ),
        ),
      ),
    ),
  );
}

/// The arrow at the end of a row that opens something.
class WeRowArrow extends StatelessWidget {
  /// An arrow.
  const WeRowArrow({super.key, this.color});

  /// The colour; that of the icons when null.
  final Color? color;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 12,
    height: 24,
    child: OverflowBox(
      maxWidth: 24,
      child: WeIcon(WeIcons.arrow, applyTextScaling: false, color: color),
    ),
  );
}
