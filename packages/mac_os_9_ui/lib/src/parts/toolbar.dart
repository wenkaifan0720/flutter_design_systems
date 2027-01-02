import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A strip of tools: the arrow keys go through them, and Tab leaves it.
///
/// ```dart
/// MacOs9Toolbar(
///   semanticLabel: 'Text',
///   children: [
///     MacOs9BevelButton(
///       onPressed: toggleBold,
///       isSelected: isBold,
///       child: const Text('Bold'),
///     ),
///     const MacOs9ToolbarDivider(),
///     MacOs9BevelButton(onPressed: clear, child: const Text('Clear')),
///   ],
/// )
/// ```
///
/// What has no room is reached by scrolling, or through what
/// [overflowBuilder] builds, such as a [MacOs9Menu] with the hidden tools.
///
/// {@category Buttons}
class MacOs9Toolbar extends StatelessWidget {
  /// Shows [children] in a strip.
  const MacOs9Toolbar({
    super.key,
    required this.children,
    this.semanticLabel,
    this.direction = Axis.horizontal,
    this.overflowBuilder,
    this.framed = true,
    this.style,
  });

  /// The tools, from the start to the end.
  final List<Widget> children;

  /// What the tools are for, for screen readers.
  final String? semanticLabel;

  /// Whether they stand side by side or one under the other.
  final Axis direction;

  /// Builds the last tool when some have no room, given the places of those
  /// that are hidden.
  final RawToolbarOverflowBuilder? overflowBuilder;

  /// Whether the strip has a background with lines of its own.
  final bool framed;

  /// Its style, over [MacOs9ThemeData.toolbarStyle].
  final MacOs9Style? style;

  @override
  Widget build(BuildContext context) {
    final theme = MacOs9Theme.of(context);
    final c = theme.colors;
    final grid = MacOs9Grid.of(context);
    final look = MacOs9StyleOf([style, theme.toolbarStyle], const {});
    final touched = MacOs9Theme.isTouched(context);
    final gap = grid.size(touched ? 6 : 4);
    final Widget line = switch (overflowBuilder) {
      null => ScrollConfiguration(
        behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
        child: SingleChildScrollView(
          scrollDirection: direction,
          child: Padding(
            // Room for the lines of the focus.
            padding: EdgeInsets.all(grid.size(2)),
            child: Flex(
              direction: direction,
              mainAxisSize: MainAxisSize.min,
              spacing: gap,
              children: children,
            ),
          ),
        ),
      ),
      final overflow => Padding(
        padding: EdgeInsets.all(grid.size(2)),
        child: RawToolbarOverflow(
          direction: direction,
          spacing: gap,
          overflowBuilder: overflow,
          isSeparator: (index) => children[index] is MacOs9ToolbarDivider,
          children: children,
        ),
      ),
    };
    final room =
        look.pixelPadding(grid, Directionality.of(context)) ??
        (left: 3, top: 2, right: 3, bottom: 2);
    return RawToolbar(
      orientation: direction,
      semanticLabel: semanticLabel,
      child: !framed
          ? line
          : MacOs9Paint(
              painter: (canvas) {
                final w = canvas.width, h = canvas.height;
                canvas
                  ..rect(0, 0, w, h, macOs9BoxLine(c))
                  ..rect(1, 1, w - 2, h - 2, look.backgroundColor ?? c.face)
                  ..rect(1, 1, w - 3, 1, c.shades[15])
                  ..rect(1, 1, 1, h - 3, c.shades[15])
                  ..rect(2, h - 2, w - 3, 1, c.shades[10])
                  ..rect(w - 2, 2, 1, h - 4, c.shades[10]);
              },
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  grid.size(room.left),
                  grid.size(room.top),
                  grid.size(room.right),
                  grid.size(room.bottom),
                ),
                child: line,
              ),
            ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        EnumProperty<Axis>(
          'direction',
          direction,
          defaultValue: Axis.horizontal,
        ),
      );
  }
}

/// The line between two groups of tools in a [MacOs9Toolbar].
///
/// {@category Buttons}
class MacOs9ToolbarDivider extends StatelessWidget {
  /// A line across a strip that runs along [direction].
  const MacOs9ToolbarDivider({super.key, this.direction = Axis.horizontal});

  /// How the strip runs.
  final Axis direction;

  @override
  Widget build(BuildContext context) {
    final s = MacOs9Theme.of(context).colors.shades;
    final along = direction == Axis.horizontal;
    final long = MacOs9Theme.isTouched(context) ? 30 : 18;
    return MacOs9Paint(
      size: along ? (6, long) : (long, 6),
      painter: (canvas) => along
          ? (canvas
              ..rect(2, 0, 1, long, s[8])
              ..rect(3, 0, 1, long, s[15]))
          : (canvas
              ..rect(0, 2, long, 1, s[8])
              ..rect(0, 3, long, 1, s[15])),
    );
  }
}
