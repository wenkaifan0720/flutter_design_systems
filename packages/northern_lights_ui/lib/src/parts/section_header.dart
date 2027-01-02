import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// The title of a section, with something at its end, such as a button. For a screen reader it is a heading.
///
/// ```dart
/// AuroraSectionHeader(
///   title: const Text('This week'),
///   trailing: AuroraButton.text(onPressed: showAll, child: const Text('All')),
/// )
/// ```
///
/// {@category Containers}
class AuroraSectionHeader extends StatelessWidget {
  /// A header with [title].
  const AuroraSectionHeader({
    super.key,
    required this.title,
    this.trailing,
    this.style,
  });

  /// The title.
  final Widget title;

  /// What is at the end. It is below the title where the two don't fit beside each other.
  final Widget? trailing;

  /// Its style, over [AuroraThemeData.sectionHeaderStyle]: the text and the space around it.
  final AuroraStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = AuroraPart(context, [
      style,
      AuroraTheme.of(context).sectionHeaderStyle,
    ], const {});
    final c = part.colors;
    final type = part.theme.textTheme;
    final end = trailing;
    final header = Padding(
      padding: part.padding(const EdgeInsets.symmetric(vertical: 8)),
      child: RawBesideOrUnder(
        spacing: 12,
        underSpacing: 2,
        end: end == null
            ? null
            : DefaultTextStyle(style: type.secondary, child: end),
        child: Semantics(
          container: true,
          header: true,
          child: DefaultTextStyle(
            style: part.text(type.heading, part.ink(c.ink)),
            child: title,
          ),
        ),
      ),
    );
    // For the contents of a page.
    final name = switch (title) {
      final Text words => words.data ?? words.textSpan?.toPlainText(),
      _ => null,
    };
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
      DiagnosticsProperty<AuroraStyle>('style', style, defaultValue: null),
    );
  }
}
