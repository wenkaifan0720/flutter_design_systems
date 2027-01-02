import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'panel_looks.dart';
import 'window_looks.dart';

/// A blue box in a page with a title, for things that belong together, such as
/// the tasks of a week or a question that waits for an answer.
///
/// It is as high as its [child]. A [WinXpList] in it has no box of its own.
/// At the side of a window use a [WinXpSidebarBox], which folds up.
///
/// ```dart
/// WinXpCard(
///   title: const Text('Pin asks'),
///   trailing: const Text('9:53 AM'),
///   child: WinXpButton(onPressed: send, child: const Text('Send Now')),
/// )
/// ```
///
/// {@category Containers}
class WinXpCard extends StatelessWidget {
  /// A box with [title] round [child].
  const WinXpCard({
    super.key,
    required this.title,
    this.icon,
    this.trailing,
    this.isMain = false,
    this.style,
    required this.child,
  });

  /// The title, usually a [Text].
  final Widget title;

  /// A picture before the title, 16 pixels large.
  final Widget? icon;

  /// A short text at the end of the title, such as how many there are.
  final Widget? trailing;

  /// Whether it is the one that the user should look at first: its title stands
  /// on a dark ground.
  final bool isMain;

  /// Its style, over [WinXpThemeData.cardStyle].
  ///
  /// Uses only `backgroundColor` for the body, `foregroundColor` and
  /// `textStyle` for the title, and `padding`.
  final WinXpStyle? style;

  /// The content.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = WinXpTheme.of(context);
    final c = theme.colors;
    final grid = WinXpGrid.of(context);
    final touched = WinXpTheme.isTouched(context);
    final look = WinXpStyleOf([style, theme.cardStyle], const {});
    final side = touched ? 12 : 11;
    final room =
        look.pixelPadding(grid, Directionality.of(context)) ??
        (left: side, top: side, right: side, bottom: side);
    final ink = look.foregroundColor ?? (isMain ? c.onTitle : c.onSidebarBox);
    final words = look.text(theme.textTheme.title);
    final line = winXpLineOf(context, words);
    final body = winXpSideBodyLook(c, surface: look.backgroundColor);
    final end = trailing, picture = icon;
    final label = winXpLabel(context, title, style: words, color: ink);
    final height = (touched ? 23 : 12) + line;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          WinXpPaint(
            minSize: (0, height),
            painter: (canvas) => canvas.surface(
              isMain
                  ? winXpMainHeadLook(c, canvas.width)
                  : winXpSideHeadLook(c, canvas.width),
            ),
            child: winXpPadding(
              context,
              Row(
                children: [
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: picture == null
                          ? label
                          : winXpBeside(
                              context,
                              ExcludeSemantics(
                                child: winXpIcon(
                                  context,
                                  picture,
                                  times: winXpTimesOf(context, words),
                                  color: ink,
                                ),
                              ),
                              label,
                              words,
                            ),
                    ),
                  ),
                  if (end != null)
                    winXpPadding(
                      context,
                      winXpLabel(
                        context,
                        end,
                        style: theme.textTheme.caption,
                        color: ink,
                      ),
                      start: 8,
                    ),
                ],
              ),
              start: 12,
              top: (height - line + 1) ~/ 2,
              end: 12,
              bottom: (height - line) ~/ 2,
            ),
          ),
          WinXpPaint(
            painter: (canvas) => canvas.surface(body),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                grid.size(room.left),
                grid.size(room.top),
                grid.size(room.right),
                grid.size(room.bottom),
              ),
              child: WinXpOnCard(
                child: DefaultTextStyle.merge(
                  style: theme.textTheme.body.copyWith(color: c.text),
                  child: child,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('isMain', value: isMain, ifTrue: 'main'))
      ..add(
        DiagnosticsProperty<WinXpStyle>('style', style, defaultValue: null),
      );
  }
}

/// Tells a list or a chart that it stands on a [WinXpCard], whose box is its
/// own.
class WinXpOnCard extends InheritedWidget {
  /// [child] stands on a card.
  const WinXpOnCard({super.key, required super.child});

  /// Whether the widget at [context] does.
  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<WinXpOnCard>() != null;

  @override
  bool updateShouldNotify(WinXpOnCard oldWidget) => false;
}
