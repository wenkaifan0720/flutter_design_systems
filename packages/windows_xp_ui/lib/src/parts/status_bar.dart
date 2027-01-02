import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'looks.dart';
import 'title_bar.dart';

/// A part of a [WinXpStatusBar].
///
/// {@category Status}
@immutable
class WinXpStatusPane {
  /// A part with [child].
  const WinXpStatusPane(this.child, {this.width});

  /// What it says, usually a short [Text]. A [WinXpProgressBar] fills it.
  final Widget child;

  /// Its width, in pixels as large as those of the letters (see [WinXpGrid]);
  /// null shares what the others leave.
  final double? width;
}

/// The line at the bottom of a window that says what is going on.
///
/// ```dart
/// WinXpStatusBar(
///   panes: [
///     WinXpStatusPane(Text('12 tasks')),
///     WinXpStatusPane(Text('3 done'), width: 120),
///   ],
/// )
/// ```
///
/// {@category Status}
class WinXpStatusBar extends StatelessWidget {
  /// A status bar with [panes].
  const WinXpStatusBar({
    super.key,
    required this.panes,
    this.hasSizeGrip,
    this.style,
  });

  /// Its parts, in order.
  final List<WinXpStatusPane> panes;

  /// Whether its end has dots, by which the user changes the size of the window.
  /// Null asks the [WinXpWindow] round it.
  final bool? hasSizeGrip;

  /// Its style, over [WinXpThemeData.statusBarStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor` and `textStyle`.
  final WinXpStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = WinXpTheme.of(context);
    final c = theme.colors;
    final grid = WinXpGrid.of(context);
    final look = WinXpStyleOf([style, theme.statusBarStyle], const {});
    final words = look.text(theme.textTheme.body);
    final height = 10 + winXpLineOf(context, words);
    final ground = look.backgroundColor;
    final (shade, light) = winXpColumnLines(c);
    final hasSizeGrip =
        this.hasSizeGrip ?? WinXpActiveWindow.isResizableOf(context);
    final Widget row = Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, WinXpStatusPane(:child, :width)) in panes.indexed)
          _sized(
            width == null ? null : grid.size(width),
            WinXpPaint(
              painter: (canvas) {
                if (i == panes.length - 1) return;
                final x = canvas.width - 2, h = canvas.height - 6;
                canvas
                  ..rect(x, 4, 1, h, shade)
                  ..rect(x + 1, 4, 1, h, light);
              },
              child: child is Text || child is RichText
                  ? winXpPadding(
                      context,
                      winXpLabel(
                        context,
                        child,
                        style: words,
                        color: look.foregroundColor ?? c.text,
                        alignment: AlignmentDirectional.topStart,
                      ),
                      start: i == 0 ? 1 : 3,
                      top: 6,
                      end: hasSizeGrip && i == panes.length - 1 ? 16 : 4,
                    )
                  : winXpPadding(
                      context,
                      child,
                      start: 2,
                      top: 5,
                      end: 4,
                      bottom: 2,
                    ),
            ),
          ),
      ],
    );
    return Semantics(
      container: true,
      child: WinXpPaint(
        painter: (canvas) => ground == null
            ? canvas.surface(winXpStatusLook(c))
            : canvas.rect(0, 0, canvas.width, canvas.height, ground),
        foregroundPainter: hasSizeGrip
            ? (canvas) => _grip(canvas, winXpGripDot(c), winXpLight(c))
            : null,
        child: SizedBox(
          height: grid.size(height),
          child: ClipRect(child: row),
        ),
      ),
    );
  }

  static Widget _sized(double? width, Widget child) => width == null
      ? Expanded(child: child)
      : SizedBox(width: width, child: child);

  // Six dots in the corner, each with light at its foot.
  static void _grip(WinXpCanvas canvas, Color shade, Color light) {
    final w = canvas.width, h = canvas.height;
    for (var row = 0; row < 3; row++) {
      for (var i = 0; i <= 2 - row; i++) {
        final x = w - 4 - 4 * i, y = h - 4 - 4 * row;
        canvas
          ..rect(x + 1, y + 1, 2, 2, light)
          ..rect(x, y, 2, 2, shade);
      }
    }
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('panes', panes.length))
      ..add(
        FlagProperty(
          'hasSizeGrip',
          value: hasSizeGrip,
          ifTrue: 'grip',
          ifFalse: 'no grip',
        ),
      )
      ..add(
        DiagnosticsProperty<WinXpStyle>('style', style, defaultValue: null),
      );
  }
}
