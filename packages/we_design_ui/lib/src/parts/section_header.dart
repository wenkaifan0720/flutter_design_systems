import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// The title of a section, with something at its end, such as a count or a
/// button.
///
/// A screen reader reads the title as a heading.
///
/// ```dart
/// WeSectionHeader(
///   title: const Text('This week'),
///   trailing: WeButton.text(onPressed: showAll, child: const Text('All')),
/// )
/// ```
///
/// {@category Containers}
class WeSectionHeader extends StatelessWidget {
  /// A header with [title].
  const WeSectionHeader({
    super.key,
    required this.title,
    this.trailing,
    this.style,
  });

  /// The title.
  final Widget title;

  /// Something at the end, or below the title when there is no space.
  final Widget? trailing;

  /// Its style, over [WeThemeData.sectionHeaderStyle].
  ///
  /// Uses only `foregroundColor`, `textStyle` and `padding`.
  final WeStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = WePart(context, [
      style,
      WeTheme.of(context).sectionHeaderStyle,
    ], const {});
    final type = part.type;
    final end = trailing;
    return weHeading(
      title,
      Padding(
        padding: part.padding(const EdgeInsets.fromLTRB(weSide, 0, weSide, 3)),
        child: RawBesideOrUnder(
          spacing: 12,
          underSpacing: 2,
          end: end == null
              ? null
              : DefaultTextStyle(style: type.secondary, child: end),
          child: Semantics(
            container: true,
            header: true,
            child: DefaultTextStyle(style: weSectionWords(part), child: title),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<WeStyle>('style', style, defaultValue: null),
    );
  }
}

/// The text style of the title of a section.
TextStyle weSectionWords(WePart part) =>
    part.text(part.type.secondary, part.ink(part.colors.inkMuted));

/// For the contents of a page: [header] with the text of its [title].
Widget weHeading(Widget title, Widget header) {
  final name = switch (title) {
    final Text words => words.data ?? words.textSpan?.toPlainText(),
    _ => null,
  };
  return name == null
      ? header
      : RawContentsHeading(label: name, includeSemantics: false, child: header);
}
