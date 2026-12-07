import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/content.dart';
import '../../parts/fit_words.dart';
import '../../theme.dart';

/// A heading over a section of a page, a screen reader's heading, with an
/// [action] at its end (a link: View all, Change). [title] is the medium
/// heading; [isLarge] makes it the large one, for a page's main sections.
///
/// ```dart
/// CivicSectionHeader(title: Text('Your permits'), action: CivicLink(onPressed: openAll, child: const Text('View all')))
/// ```
///
/// Reads [CivicStyle]'s foreground and textStyle (the heading's words) and
/// padding (round it; 12 under it when null): its `style:`, then
/// [CivicThemeData.sectionHeaderStyle].
class CivicSectionHeader extends StatelessWidget {
  /// A section's heading.
  const CivicSectionHeader({
    super.key,
    required this.title,
    this.action,
    this.isLarge = false,
    this.style,
  });

  /// The heading's words, most often a [Text].
  final Widget title;

  /// What stands at the heading's end.
  final Widget? action;

  /// Whether it is the large heading.
  final bool isLarge;

  /// Overrides for this heading's look.
  ///
  /// Reads only `foreground`, `padding` and `textStyle`.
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
    return Padding(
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

/// A page's title: the extra-large heading at the top of a page's content,
/// a screen reader's heading, so a reader who moves by headings lands on it
/// first. One to a page, under the top bar, which names the page's place
/// ("Add"); the heading says what the page is for ("Add a book"). With a
/// [caption], a quieter line over it names the section or the step the page
/// belongs to ("Your reading list"). It takes no space of its own round it:
/// the page's column sets the gap under it.
///
/// Its text grows with the reader's text size, up to the cap Civic's large
/// headings keep, and wrap; a word too long for the width shrinks to fit.
///
/// ```dart
/// CivicPageHeading(Text('Add a book'), caption: Text('Your reading list'))
/// ```
///
/// Reads [CivicStyle]'s foreground and textStyle (the heading's words, not
/// the caption's): its `style:`, then [CivicThemeData.pageHeadingStyle].
class CivicPageHeading extends StatelessWidget {
  /// A page's title saying [title].
  const CivicPageHeading(this.title, {super.key, this.caption, this.style});

  /// The heading's words: what the page is for; most often a [Text].
  final Widget title;

  /// A quieter line over the heading: the section or the step the page
  /// belongs to, most often a [Text]; null shows none.
  final Widget? caption;

  /// Overrides for this heading's look.
  ///
  /// Reads only `foreground` and `textStyle`.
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
