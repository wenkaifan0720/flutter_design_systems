import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawPalette;

import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'title_bar.dart';

/// A small window in a page, for something that stands out from the rest, such
/// as a question that waits for an answer.
///
/// It is as high as its [child]. For a window on a desktop use a [Win95Window].
///
/// ```dart
/// Win95Card(
///   title: const Text('Pin asks'),
///   trailing: const Text('9:53 AM'),
///   child: Win95Button(onPressed: send, child: const Text('Send Now')),
/// )
/// ```
///
/// {@category Containers}
class Win95Card extends StatelessWidget {
  /// A window with [title] round [child].
  const Win95Card({
    super.key,
    required this.title,
    this.icon,
    this.trailing,
    this.style,
    required this.child,
  });

  /// The title, usually a [Text].
  final Widget title;

  /// A picture before the title, 16 pixels large.
  final Widget? icon;

  /// A short text at the end of the title bar, such as a time.
  final Widget? trailing;

  /// Its style, over [Win95ThemeData.windowStyle].
  ///
  /// Uses only `backgroundColor`, `padding` and, for the title,
  /// `textStyle`.
  final Win95Style? style;

  /// The content.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Win95Theme.of(context);
    final grid = Win95Grid.of(context);
    final layers = [style, theme.windowStyle];
    final look = Win95StyleOf(layers, const {});
    final side = Win95Theme.isTouched(context) ? 7 : 6;
    final room =
        look.pixelPadding(grid, Directionality.of(context)) ??
        (left: side, top: side, right: side, bottom: side);
    final end = trailing;
    final frame = Semantics(
      container: true,
      child: Win95Frame(
        title: end == null
            ? title
            : Row(
                children: [
                  Expanded(
                    child: win95Label(
                      context,
                      title,
                      style: look.text(theme.textTheme.title),
                      color: theme.colors.onTitle,
                    ),
                  ),
                  win95Padding(
                    context,
                    win95Label(
                      context,
                      end,
                      style: theme.textTheme.caption,
                      color: theme.colors.onTitle,
                    ),
                    start: 8,
                    end: 4,
                  ),
                ],
              ),
        icon: icon,
        isActive: true,
        border: 3,
        layers: layers,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            grid.size(room.left),
            grid.size(room.top),
            grid.size(room.right),
            grid.size(room.bottom),
          ),
          child: end == null ? child : Win95Theme(data: theme, child: child),
        ),
      ),
    );
    if (end == null) return frame;
    // The title bar ends in a colour on which [trailing] can be read.
    final colors = theme.colors;
    var last = colors.titleEnd;
    for (var share = .95; share > 0; share -= .05) {
      if (RawPalette.contrastRatio(colors.onTitle, last) >= 4.6) break;
      last = Color.lerp(colors.title, colors.titleEnd, share)!;
    }
    return Win95Theme(
      data: theme.copyWith(colors: colors.copyWith(titleEnd: last)),
      child: frame,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Win95Style>('style', style, defaultValue: null),
    );
  }
}
