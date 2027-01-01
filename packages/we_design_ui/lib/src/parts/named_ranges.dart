import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icon_data.dart';
import '../icons/icons.dart';
import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/theme.dart';
import 'chip.dart';
import 'common.dart';
import 'edge_fade.dart';

/// A calendar with ranges to choose by name, beside or above its months.
class WeNamedRanges extends StatelessWidget {
  /// A [calendar] with its [ranges].
  const WeNamedRanges({
    super.key,
    required this.controller,
    required this.ranges,
    required this.months,
    required this.width,
    required this.onChanged,
    required this.calendar,
  });

  /// The selected days and the month that is shown.
  final RawCalendarController controller;

  /// The ranges.
  final List<RawNamedDateRange> ranges;

  /// How many months are shown.
  final int months;

  /// The greatest width of the months.
  final double width;

  /// Called with the pressed range.
  final ValueChanged<RawDateRange> onChanged;

  /// The months.
  final Widget calendar;

  static const double _list = 224;

  /// The width of the list beside the months.
  static const double room = _list + 2 * weSide;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final beside = box.maxWidth >= width + room;
      final list = RawNamedDateRanges(
        controller: controller,
        months: months,
        ranges: ranges,
        onChanged: onChanged,
        direction: beside ? Axis.vertical : Axis.horizontal,
        spacing: beside ? 0 : 8,
        rangeBuilder: beside ? _row : _chip,
      );
      if (!beside) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            WeEdgeFade(child: list),
            calendar,
          ],
        );
      }
      return Stack(
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(width: _list, child: list),
              const SizedBox(width: 2 * weSide),
              Flexible(child: calendar),
            ],
          ),
          const PositionedDirectional(
            start: _list + weSide,
            top: 0,
            bottom: 0,
            child: WeHairline(direction: Axis.vertical),
          ),
        ],
      );
    },
  );

  Widget _row(
    BuildContext context,
    RawNamedDateRangeDetails range,
  ) => RawButton(
    focusNode: range.focusNode,
    onPressed: range.onPressed,
    selected: range.selected,
    semanticSelected: range.selected,
    builder: (context, states, _) {
      final part = WePart(context, [WeTheme.of(context).listTileStyle], states);
      return WePressable(
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // The words stand on the line of what is over and under the
            // calendar; the grey of a row reaches the edge beside them.
            PositionedDirectional(
              start: -weSide,
              end: -weSide,
              top: 0,
              bottom: 0,
              child: WeSurface(
                face: part.face(
                  WeFace(veil: part.veil, radius: 0, focusGap: -2),
                  rim: false,
                ),
                child: const SizedBox.expand(),
              ),
            ),
            if (range.label != ranges.first.label)
              const PositionedDirectional(
                start: 0,
                end: -weSide,
                top: 0,
                child: WeHairline(),
              ),
            ConstrainedBox(
              constraints: BoxConstraints(minHeight: part.menuHeight),
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: part.rowRoom),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        range.label,
                        style: part.text(
                          part.type.body,
                          part.ink(part.colors.ink),
                        ),
                      ),
                    ),
                    if (range.selected)
                      WeIcon(WeIcons.done, size: 20, color: part.colors.accent),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    },
  );

  static Widget _chip(BuildContext context, RawNamedDateRangeDetails range) =>
      WeChip(
        label: Text(range.label),
        selected: range.selected,
        enabled: range.onPressed != null,
        onSelected: (_) => range.onPressed?.call(),
        focusNode: range.focusNode,
      );
}
