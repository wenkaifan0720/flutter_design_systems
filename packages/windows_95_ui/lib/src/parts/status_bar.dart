import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'title_bar.dart';
import 'window.dart';

/// A part of a [Win95StatusBar].
///
/// {@category Status}
@immutable
class Win95StatusPane {
  /// A pane with [child].
  const Win95StatusPane(this.child, {this.width});

  /// What it says, usually a short [Text]. A [Win95ProgressBar] fills it.
  final Widget child;

  /// Its width, in pixels as large as those of the letters (see [Win95Grid]);
  /// null shares what the others leave.
  final double? width;
}

/// The line at the bottom of a [Win95Window] that says what is going on.
///
/// ```dart
/// Win95StatusBar(
///   panes: [
///     Win95StatusPane(Text('12 tasks')),
///     Win95StatusPane(Text('3 done'), width: 120),
///   ],
/// )
/// ```
///
/// {@category Status}
class Win95StatusBar extends StatelessWidget {
  /// A status bar with [panes].
  const Win95StatusBar({
    super.key,
    required this.panes,
    this.hasSizeGrip,
    this.style,
  });

  /// Its panes, in order.
  final List<Win95StatusPane> panes;

  /// Whether its end shows that the window can be made larger there. Null asks the
  /// [Win95Window] round it, which the user then drags there too.
  final bool? hasSizeGrip;

  /// Its style, over [Win95ThemeData.statusBarStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor` and `textStyle`.
  final Win95Style? style;

  @override
  Widget build(BuildContext context) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final grid = Win95Grid.of(context);
    final look = Win95StyleOf([style, theme.statusBarStyle], const {});
    final words = look.text(theme.textTheme.body);
    final height = 5 + win95LineOf(context, words);
    final window = Win95ActiveWindow.resizesOf(context);
    final hasSizeGrip = this.hasSizeGrip ?? window != null;
    final Widget row = Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, Win95StatusPane(:child, :width)) in panes.indexed) ...[
          if (i > 0) SizedBox(width: grid.size(2)),
          _sized(
            width == null ? null : grid.size(width),
            Win95Paint(
              painter: (canvas) {
                // The last one goes on under the grip, without an end.
                final beyond = hasSizeGrip && i == panes.length - 1 ? 2 : 0;
                canvas.edge(
                  Win95Edge.status,
                  c,
                  area: (
                    x: 0,
                    y: 0,
                    w: canvas.width + beyond,
                    h: canvas.height,
                  ),
                );
              },
              child: child is Text || child is RichText
                  ? win95Padding(
                      context,
                      win95Label(
                        context,
                        child,
                        style: words,
                        color: look.foregroundColor ?? c.text,
                        alignment: AlignmentDirectional.topStart,
                      ),
                      start: 4,
                      top: 2,
                      end: hasSizeGrip && i == panes.length - 1 ? 14 : 2,
                    )
                  : Padding(
                      padding: EdgeInsets.all(grid.size(1)),
                      child: child,
                    ),
            ),
          ),
        ],
      ],
    );
    return Semantics(
      container: true,
      child: Win95Paint(
        painter: (canvas) => canvas.rect(
          0,
          0,
          canvas.width,
          canvas.height,
          look.backgroundColor ?? c.face,
        ),
        foregroundPainter: hasSizeGrip
            ? (canvas) => _grip(canvas, c.face, c.shadow, c.light)
            : null,
        child: SizedBox(
          height: grid.size(height),
          child: ClipRect(
            child: !hasSizeGrip || window == null
                ? row
                : Stack(
                    fit: StackFit.expand,
                    children: [
                      row,
                      PositionedDirectional(
                        end: 0,
                        top: 0,
                        bottom: 0,
                        width: math.max(
                          grid.size(13),
                          RawTapTargets.of(context).sizeOn().width,
                        ),
                        child: Win95WindowHandle(window, (
                          x: Directionality.of(context) == TextDirection.rtl
                              ? -1
                              : 1,
                          y: 1,
                        )),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  static Widget _sized(double? width, Widget child) => width == null
      ? Expanded(child: child)
      : SizedBox(width: width, child: child);

  // Slanted lines in the last twelve pixels.
  static void _grip(Win95Canvas canvas, Color face, Color shade, Color light) {
    final x = canvas.width, y = canvas.height;
    canvas.rect(x - 12, y - 1, 12, 1, face);
    final inks = [face, shade, shade, light];
    for (var k = 0; k < 12; k++) {
      for (var i = 0; i <= k; i++) {
        canvas.rect(x - 1 - k + i, y - 2 - i, 1, 1, inks[k % 4]);
      }
    }
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('panes', panes.length))
      ..add(FlagProperty('hasSizeGrip', value: hasSizeGrip, ifTrue: 'grip'))
      ..add(
        DiagnosticsProperty<Win95Style>('style', style, defaultValue: null),
      );
  }
}
