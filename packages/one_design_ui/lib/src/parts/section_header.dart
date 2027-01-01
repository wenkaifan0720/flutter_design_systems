import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'kit.dart' show OneDivider;

/// The title of a section, with a dotted line after it or something at its end, such as a button. For a screen reader
/// it is a heading.
///
/// ```dart
/// OneSectionHeader(
///   title: const Text('This week'),
///   trailing: OneButton.text(
///     size: OneButtonSize.small,
///     onPressed: showAll,
///     child: const Text('View all'),
///   ),
/// )
/// ```
///
/// {@category Containers}
class OneSectionHeader extends StatelessWidget {
  /// A header with [title].
  const OneSectionHeader({
    super.key,
    required this.title,
    this.trailing,
    this.dotted = false,
    this.style,
  });

  /// The title.
  final Widget title;

  /// What is at the end. It is below the title where the two don't fit beside each other.
  final Widget? trailing;

  /// Whether there is a dotted line from the title to the end.
  final bool dotted;

  /// Its style, over [OneThemeData.sectionHeaderStyle]: the text and the space around it.
  final OneStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = OnePart(context, [
      style,
      OneTheme.of(context).sectionHeaderStyle,
    ], const {});
    final c = part.colors;
    final type = part.theme.textTheme;
    final end = trailing;
    final name = Semantics(
      header: true,
      child: DefaultTextStyle(
        style: part.text(type.heading, part.ink(c.inkMuted)),
        child: title,
      ),
    );
    final header = Padding(
      padding: part.padding(const EdgeInsets.fromLTRB(18, 16, 18, 8)),
      child: dotted && end == null
          ? Row(
              spacing: 12,
              children: [
                Flexible(flex: 0, child: name),
                const Expanded(child: OneDivider.dotted()),
              ],
            )
          : RawBesideOrUnder(
              spacing: 12,
              underSpacing: 2,
              end: end == null
                  ? null
                  : DefaultTextStyle(style: type.secondary, child: end),
              child: name,
            ),
    );
    // For the contents of a page.
    final label = switch (title) {
      final Text words => words.data ?? words.textSpan?.toPlainText(),
      _ => null,
    };
    return label == null
        ? header
        : RawContentsHeading(
            label: label,
            includeSemantics: false,
            child: header,
          );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<OneStyle>('style', style, defaultValue: null),
    );
  }
}
