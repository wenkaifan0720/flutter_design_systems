import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// The title of a part of a page, in strong letters.
///
/// A screen reader reads the title as a heading, and a [MacOs9Contents] round the
/// page lists it. For a few controls with a frame
/// round them, use a [MacOs9GroupBox].
///
/// ```dart
/// MacOs9SectionHeader(
///   title: const Text('This week'),
///   trailing: const Text('4 tasks'),
/// )
/// ```
///
/// {@category Containers}
class MacOs9SectionHeader extends StatelessWidget {
  /// A header with [title].
  const MacOs9SectionHeader({
    super.key,
    required this.title,
    this.trailing,
    this.style,
  });

  /// The title.
  final Widget title;

  /// Something at the end, or below the title when there is no space.
  final Widget? trailing;

  /// Its style, over [MacOs9ThemeData.sectionHeaderStyle].
  ///
  /// Uses only `foregroundColor`, `textStyle` and `padding`.
  final MacOs9Style? style;

  @override
  Widget build(BuildContext context) {
    final theme = MacOs9Theme.of(context);
    final c = theme.colors;
    final grid = MacOs9Grid.of(context);
    final look = MacOs9StyleOf([style, theme.sectionHeaderStyle], const {});
    final room =
        look.pixelPadding(grid, Directionality.of(context)) ??
        (left: 0, top: 4, right: 0, bottom: 4);
    final end = trailing;
    final name = switch (title) {
      Text(:final data?) => data,
      Text(:final textSpan?) => textSpan.toPlainText(),
      _ => null,
    };
    final header = Padding(
      padding: EdgeInsets.fromLTRB(
        grid.size(room.left),
        grid.size(room.top),
        grid.size(room.right),
        grid.size(room.bottom),
      ),
      child: RawBesideOrUnder(
        spacing: grid.size(8),
        underSpacing: grid.size(1),
        end: end == null
            ? null
            : macOs9Label(
                end,
                style: theme.textTheme.caption,
                color: c.secondaryText,
              ),
        child: Semantics(
          container: true,
          header: true,
          child: macOs9Label(
            title,
            style: look.text(theme.textTheme.body),
            color: look.foregroundColor ?? c.text,
            maxLines: null,
          ),
        ),
      ),
    );
    // For the contents of a page.
    return name == null
        ? header
        : RawContentsHeading(
            label: name,
            includeSemantics: false,
            child: header,
          );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<MacOs9Style>('style', style, defaultValue: null),
    );
  }
}
