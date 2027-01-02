import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// The title of a page or of a part of it, over what it is about.
///
/// A screen reader reads the title as a heading.
///
/// ```dart
/// MacOsXSectionHeader(
///   title: const Text('Good morning, Maya'),
///   trailing: const Text('Fri, Nov 20'),
/// )
/// ```
///
/// {@category Containers}
class MacOsXSectionHeader extends StatelessWidget {
  /// A header with [title].
  const MacOsXSectionHeader({
    super.key,
    required this.title,
    this.trailing,
    this.style,
  });

  /// The title.
  final Widget title;

  /// Something at the end, or below the title when there is no space.
  final Widget? trailing;

  /// Its style, over [MacOsXThemeData.sectionHeaderStyle].
  ///
  /// Uses only `foregroundColor`, `textStyle` and `padding`.
  final MacOsXStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = MacOsXTheme.of(context);
    final c = theme.colors;
    final look = RawStyleOf([style, theme.sectionHeaderStyle], const {});
    final end = trailing;
    return Padding(
      padding:
          look.padding(Directionality.of(context)) ??
          const EdgeInsets.fromLTRB(2, 6, 2, 6),
      child: RawBesideOrUnder(
        spacing: 12,
        underSpacing: 2,
        end: end == null
            ? null
            : macOsXLabel(end, style: theme.textTheme.caption, color: c.text),
        child: Semantics(
          container: true,
          header: true,
          child: macOsXLabel(
            title,
            style: theme.textTheme.title
                .copyWith(shadows: macOsXCut(c))
                .merge(look.textStyle),
            color: look.foregroundColor ?? c.text,
            maxLines: null,
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<MacOsXStyle>('style', style, defaultValue: null),
    );
  }
}
