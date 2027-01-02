import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// The title of a section, with something at its end, such as a button. For a screen reader it is a heading.
///
/// ```dart
/// HyperSectionHeader(
///   title: const Text('This week'),
///   trailing: HyperButton.text(onPressed: showAll, child: const Text('All')),
/// )
/// ```
///
/// {@category Containers}
class HyperSectionHeader extends StatelessWidget {
  /// A header with [title].
  const HyperSectionHeader({
    super.key,
    required this.title,
    this.trailing,
    this.capitals = false,
    this.style,
  });

  /// The title.
  final Widget title;

  /// What is at the end. It is below the title where the two don't fit beside each other.
  final Widget? trailing;

  /// Whether its text is in capitals, in scripts that have them.
  final bool capitals;

  /// Its style, over [HyperThemeData.sectionHeaderStyle]: the text and the space around it.
  final HyperStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = HyperPart(context, [
      style,
      HyperTheme.of(context).sectionHeaderStyle,
    ], const {});
    final c = part.colors;
    final type = part.theme.textTheme;
    final end = trailing;
    final header = Padding(
      padding: part.padding(const EdgeInsets.fromLTRB(16, 8, 16, 8)),
      child: RawBesideOrUnder(
        spacing: 12,
        underSpacing: 2,
        end: end == null
            ? null
            : DefaultTextStyle(style: type.secondary, child: end),
        child: Semantics(
          header: true,
          child: DefaultTextStyle(
            style: part.text(type.heading, part.ink(c.label)),
            child: capitals ? _capitals(title) : title,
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

  // The words in capitals; a screen reader hears them as they were given.
  static Widget _capitals(Widget words) {
    if (words is! Text) return words;
    final said = words.data;
    if (said == null) return words;
    return Text(
      said.toUpperCase(),
      key: words.key,
      style: words.style,
      textAlign: words.textAlign,
      maxLines: words.maxLines,
      overflow: words.overflow,
      semanticsLabel: words.semanticsLabel ?? said,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<HyperStyle>('style', style, defaultValue: null),
    );
  }
}
