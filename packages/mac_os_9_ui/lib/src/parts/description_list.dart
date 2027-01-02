import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// One line of a [MacOs9DescriptionList].
///
/// {@category Lists}
@immutable
class MacOs9Description {
  /// Says what [label] is: [value].
  const MacOs9Description({required this.label, required this.value});

  /// What it is about, such as "Kind". The colon comes by itself.
  final String label;

  /// What there is to say, usually a [Text].
  final Widget value;
}

/// What is known about one thing, line by line: a name on the left and what it
/// is on the right, as the window with the facts of a file has it.
///
/// ```dart
/// MacOs9DescriptionList(
///   entries: const [
///     MacOs9Description(label: 'Room', value: Text('Hall')),
///     MacOs9Description(label: 'Day', value: Text('Monday')),
///   ],
/// )
/// ```
///
/// {@category Lists}
class MacOs9DescriptionList extends StatelessWidget {
  /// Draws [entries], one below the other.
  const MacOs9DescriptionList({super.key, required this.entries, this.style});

  /// The lines.
  final List<MacOs9Description> entries;

  /// How the values look where they differ from
  /// [MacOs9ThemeData.descriptionListStyle].
  final MacOs9Style? style;

  @override
  Widget build(BuildContext context) {
    final theme = MacOs9Theme.of(context);
    final c = theme.colors;
    final grid = MacOs9Grid.of(context);
    final look = MacOs9StyleOf([style, theme.descriptionListStyle], const {});
    final names = theme.textTheme.list.copyWith(fontWeight: FontWeight.w700);
    final values = look.text(theme.textTheme.list);
    final widest = entries.fold(
      0,
      (width, one) =>
          math.max(width, macOs9WidthOf(context, '${one.label}:', names)),
    );
    return LayoutBuilder(
      builder: (context, box) {
        // The names never take more than half of the line.
        final wide = box.maxWidth.isFinite
            ? math.min(widest, (box.maxWidth / grid.unit).floor() ~/ 2)
            : widest;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: grid.size(MacOs9Theme.isTouched(context) ? 8 : 4),
          children: [
            for (final entry in entries)
              MergeSemantics(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: grid.size(wide),
                      child: macOs9Label(
                        Text('${entry.label}:'),
                        style: names,
                        color: c.text,
                        maxLines: null,
                        textAlign: TextAlign.end,
                        alignment: AlignmentDirectional.topEnd,
                      ),
                    ),
                    SizedBox(width: grid.size(6)),
                    Expanded(
                      child: macOs9Label(
                        entry.value,
                        style: values,
                        color: look.foregroundColor ?? c.text,
                        maxLines: null,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        IterableProperty<String>('entries', entries.map((one) => one.label)),
      )
      ..add(
        DiagnosticsProperty<MacOs9Style>('style', style, defaultValue: null),
      );
  }
}
