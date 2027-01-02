import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'spin.dart';

/// How a [Win95TimeField] and a [Win95TimeRangePicker] draw their times.
class Win95TimeParts {
  /// The looks at [context].
  Win95TimeParts.of(BuildContext context, {required this.enabled})
    : _look = Win95StyleOf(
        [Win95Theme.of(context).textFieldStyle],
        {if (!enabled) WidgetState.disabled},
      );

  /// Whether the times can be changed.
  final bool enabled;

  final Win95StyleOf _look;

  Widget _word(BuildContext context, String text, Color color) =>
      ExcludeSemantics(
        child: win95Label(
          context,
          Text(text),
          style: _look.text(Win95Theme.of(context).textTheme.body),
          color: color,
        ),
      );

  Color _ink(BuildContext context) {
    final c = Win95Theme.of(context).colors;
    return _look.foregroundColor ?? (enabled ? c.fieldText : c.disabledText);
  }

  /// What stands between two segments.
  Widget literal(BuildContext context, String text) =>
      _word(context, text, _ink(context));

  /// A part that the user can change, highlighted while it has the focus.
  Widget segment(BuildContext context, RawDateSegmentDetails part) {
    final c = Win95Theme.of(context).colors;
    final focused = part.states.contains(WidgetState.focused);
    return Win95Paint(
      painter: (canvas) {
        if (!focused) return;
        canvas.rect(0, 0, canvas.width, canvas.height, c.selection);
      },
      child: _word(
        context,
        part.text,
        focused
            ? c.onSelection
            : part.isPlaceholder
            ? c.disabledText
            : _ink(context),
      ),
    );
  }

  /// The edge of the field round [parts], with room for its [Win95Spin].
  Widget frame(BuildContext context, Set<WidgetState> states, Widget parts) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final grid = Win95Grid.of(context);
    final room =
        _look.pixelPadding(grid, Directionality.of(context)) ??
        (Win95Theme.isTouched(context)
            ? (left: 12, top: 3, right: 12, bottom: 5)
            : (left: 3, top: 3, right: 3, bottom: 5));
    final (above, below) = win95RoomAbout(
      context,
      win95LineOf(context, _look.text(theme.textTheme.body)),
      room.top,
      room.bottom,
    );
    return Win95Paint(
      minSize: _look.pixelMinimumSize(grid) ?? (21, 21),
      painter: (canvas) => canvas
        ..rect(
          0,
          0,
          canvas.width,
          canvas.height,
          _look.backgroundColor ?? (enabled ? c.field : c.face),
        )
        ..edge(Win95Edge.field, c),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          grid.size(room.left),
          grid.size(above),
          grid.size(room.right),
          grid.size(below),
        ),
        child: Row(
          children: [
            Expanded(
              child: Align(
                alignment: AlignmentDirectional.topStart,
                heightFactor: 1,
                child: parts,
              ),
            ),
            SizedBox(width: Win95Spin.widthOf(context)),
          ],
        ),
      ),
    );
  }

  /// [time] with its segment [at] changed by [by].
  static RawTimeOfDay step(RawTimeOfDay time, RawDateSegmentType at, int by) =>
      switch (at) {
        RawDateSegmentType.minute => time.replacing(
          minute: (time.minute + by) % 60,
        ),
        RawDateSegmentType.second => time.replacing(
          second: (time.second + by) % 60,
        ),
        RawDateSegmentType.dayPeriod => time.replacing(
          hour: (time.hour + 12) % 24,
        ),
        _ => time.replacing(hour: (time.hour + by) % 24),
      };
}
