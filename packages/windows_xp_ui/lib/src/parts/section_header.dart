import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'window_looks.dart';

/// The title of a part of a page, with a blue line below it that fades out.
///
/// A screen reader reads the title as a heading. For a few controls with a frame
/// round them, use a [WinXpGroupBox].
///
/// ```dart
/// WinXpSectionHeader(
///   title: const Text('This week'),
///   trailing: const Text('4 tasks'),
/// )
/// ```
///
/// {@category Containers}
class WinXpSectionHeader extends StatelessWidget {
  /// A header with [title].
  const WinXpSectionHeader({
    super.key,
    required this.title,
    this.trailing,
    this.style,
  });

  /// The title.
  final Widget title;

  /// Something at the end, or below the title when there is no space.
  final Widget? trailing;

  /// Its style, over [WinXpThemeData.sectionHeaderStyle].
  ///
  /// Uses only `backgroundColor`, which the line ends in, `foregroundColor`,
  /// `textStyle` and `padding`.
  final WinXpStyle? style;

  // How far the line goes, in pixels.
  static const int _line = 300;

  @override
  Widget build(BuildContext context) {
    final theme = WinXpTheme.of(context);
    final c = theme.colors;
    final grid = WinXpGrid.of(context);
    final look = WinXpStyleOf([style, theme.sectionHeaderStyle], const {});
    final room =
        look.pixelPadding(grid, Directionality.of(context)) ??
        (left: 13, top: 4, right: 13, bottom: 1);
    final end = trailing;
    final rule = winXpRuleLook(c, look.backgroundColor ?? c.field);
    return WinXpPaint(
      painter: (canvas) => canvas.surface(
        rule,
        area: (
          x: 0,
          y: canvas.height - 1,
          w: math.min(_line, canvas.width),
          h: 1,
        ),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          grid.size(room.left),
          grid.size(room.top),
          grid.size(room.right),
          grid.size(room.bottom + 1),
        ),
        child: RawBesideOrUnder(
          spacing: grid.size(8),
          underSpacing: grid.size(1),
          end: end == null
              ? null
              : winXpLabel(
                  context,
                  end,
                  style: theme.textTheme.caption,
                  color: c.secondaryText,
                ),
          child: Semantics(
            container: true,
            header: true,
            child: winXpLabel(
              context,
              title,
              style: look.text(theme.textTheme.title),
              color: look.foregroundColor ?? c.text,
              maxLines: null,
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<WinXpStyle>('style', style, defaultValue: null),
    );
  }
}
