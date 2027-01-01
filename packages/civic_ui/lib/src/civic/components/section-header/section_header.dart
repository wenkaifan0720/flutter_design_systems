import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/content.dart';
import '../../parts/fit_words.dart';
import '../../theme.dart';

/// The heading of a section, optionally with a link or a button at its end.
///
/// ```dart
/// CivicSectionHeader(title: Text('Your permits'), action: CivicLink(onPressed: openAll, child: const Text('View all')))
/// ```
class CivicSectionHeader extends StatelessWidget {
  /// A heading with [title].
  const CivicSectionHeader({
    super.key,
    required this.title,
    this.action,
    this.isLarge = false,
    this.style,
  });

  /// The text.
  final Widget title;

  /// A link or a button at the end, such as "View all".
  final Widget? action;

  /// Whether it is larger, for the main sections of a page.
  final bool isLarge;

  /// Its style, over [CivicThemeData.sectionHeaderStyle].
  ///
  /// Uses only `foreground`, `padding` and `textStyle`.
  final CivicStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final text = context.civicText;
    final so = RawStyleOf([style, t.sectionHeaderStyle], const {});
    final heading = Semantics(
      header: true,
      child: civicFitSlot(
        title,
        style: (isLarge ? text.headingL : text.headingM)
            .copyWith(color: so.foregroundColor)
            .merge(so.textStyle),
        most: isLarge ? CivicLayout.headingScaleMost : double.infinity,
      ),
    );
    final end = action;
    final name = civicTextOf(title);
    final header = Padding(
      padding:
          so.padding(Directionality.of(context)) ??
          const EdgeInsets.only(bottom: CivicSpacing.s12),
      child: end == null
          ? heading
          : Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: CivicSpacing.s16,
              children: [heading, end],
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
    properties
      ..add(DiagnosticsProperty<Widget>('title', title))
      ..add(FlagProperty('isLarge', value: isLarge, ifTrue: 'large'))
      ..add(
        DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null),
      );
  }
}

/// The heading of a page. Use one on a page, at the top of its content.
///
/// ```dart
/// CivicPageHeading(Text('Add a book'), caption: Text('Your reading list'))
/// ```
class CivicPageHeading extends StatelessWidget {
  /// A heading with [title].
  const CivicPageHeading(this.title, {super.key, this.caption, this.style});

  /// The text, which says what the page is for.
  final Widget title;

  /// A smaller text above it, such as the section or the step; null for none.
  final Widget? caption;

  /// Its style, over [CivicThemeData.pageHeadingStyle].
  ///
  /// Uses only `foreground` and `textStyle`.
  final CivicStyle? style;

  @override
  Widget build(BuildContext context) {
    final text = context.civicText;
    final over = caption;
    final so = RawStyleOf([
      style,
      context.civicTheme.pageHeadingStyle,
    ], const {});
    final heading = Semantics(
      header: true,
      child: civicFitSlot(
        title,
        style: text.headingXL
            .copyWith(color: so.foregroundColor)
            .merge(so.textStyle),
        most: CivicLayout.headingScaleMost,
      ),
    );
    if (over == null) return heading;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: CivicSpacing.s8,
      children: [
        civicText(
          over,
          text.headingM.copyWith(
            color: context.civicTheme.textSecondary,
            fontWeight: FontWeight.w400,
          ),
        ),
        heading,
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('title', title))
      ..add(DiagnosticsProperty<Widget>('caption', caption, defaultValue: null))
      ..add(
        DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null),
      );
  }
}
