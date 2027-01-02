import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// The title of a section, with something at its end, such as a button. For a screen reader it is a heading.
///
/// ```dart
/// NothingSectionHeader(
///   title: const Text('This week'),
///   trailing: NothingButton.text(onPressed: showAll, child: const Text('All')),
/// )
/// ```
///
/// {@category Containers}
class NothingSectionHeader extends StatelessWidget {
  /// A header with [title].
  const NothingSectionHeader({
    super.key,
    required this.title,
    this.trailing,
    this.style,
  });

  /// The title.
  final Widget title;

  /// What is at the end. It is below the title where the two don't fit beside each other.
  final Widget? trailing;

  /// Its style, over [NothingThemeData.sectionHeaderStyle]: the text and the space around it.
  final NothingStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = NothingPart(context, [
      style,
      NothingTheme.of(context).sectionHeaderStyle,
    ], const {});
    final type = part.type;
    final end = trailing;
    return nothingHeading(
      title,
      Padding(
        padding: part.padding(
          EdgeInsets.fromLTRB(8, 9, 8, part.isCompact ? 9 : 16),
        ),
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
              style: nothingSectionWords(part),
              child: title,
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<NothingStyle>('style', style, defaultValue: null),
    );
  }
}

/// The style of a section's title.
TextStyle nothingSectionWords(NothingPart part) => part.text(
  part.type.label.copyWith(height: part.type.secondary.height),
  part.ink(part.colors.inkMuted),
);

/// For the contents of a page: [header] with the text of its [title].
Widget nothingHeading(Widget title, Widget header) {
  final name = switch (title) {
    final Text words => words.data ?? words.textSpan?.toPlainText(),
    _ => null,
  };
  return name == null
      ? header
      : RawContentsHeading(label: name, includeSemantics: false, child: header);
}
