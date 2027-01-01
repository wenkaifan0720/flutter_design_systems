import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// The title of a section of a page, with something at the end such as a
/// button.
///
/// A screen reader reads the title as a heading.
///
/// ```dart
/// SpectrumSectionHeader(
///   title: const Text('This week'),
///   trailing: SpectrumActionButton(quiet: true, onPressed: showAll, child: const Text('All')),
/// )
/// ```
///
/// {@category Containers}
class SpectrumSectionHeader extends StatelessWidget {
  /// A header with [title].
  const SpectrumSectionHeader({
    super.key,
    required this.title,
    this.trailing,
    this.style,
  });

  /// The title.
  final Widget title;

  /// Something at the end, or below the title when there is no space.
  final Widget? trailing;

  /// Its style, over [SpectrumThemeData.sectionHeaderStyle].
  ///
  /// Uses only `foregroundColor`, `textStyle` and `padding`.
  final SpectrumStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = SpectrumPart(context, [
      style,
      SpectrumTheme.of(context).sectionHeaderStyle,
    ], const {});
    final type = part.type;
    final end = trailing;
    final name = switch (title) {
      Text(:final data?) => data,
      Text(:final textSpan?) => textSpan.toPlainText(),
      _ => null,
    };
    final header = Padding(
      padding: part.padding(const EdgeInsets.symmetric(vertical: 8)),
      child: RawBesideOrUnder(
        spacing: 12,
        underSpacing: 2,
        end: end == null
            ? null
            : DefaultTextStyle(style: type.ui.s, child: end),
        child: Semantics(
          container: true,
          header: true,
          child: DefaultTextStyle(
            style: part.text(type.title.m, part.ink(part.colors.heading)),
            child: title,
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
      DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
    );
  }
}
