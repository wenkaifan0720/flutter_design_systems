import 'package:flutter/widgets.dart';

import 'sizes.dart';

/// Apple's text styles, for words on a page or on a pane of an app's own: a phone's and an iPad's, or a Mac's, whose words are smaller.
///
/// They say size, weight and the height of a line. The colour comes from what the words lie on. For the stronger form of a title set the
/// weight: `styles.title2.copyWith(fontWeight: FontWeight.bold)`. All of them grow with the text size of the device.
///
/// ```dart
/// Text('Lisbon', style: GlassTextStyles.of(context).headline)
/// ```
@immutable
class GlassTextStyles {
  const GlassTextStyles._({
    required this.largeTitle,
    required this.title,
    required this.title2,
    required this.title3,
    required this.headline,
    required this.body,
    required this.callout,
    required this.subheadline,
    required this.footnote,
    required this.caption,
    required this.caption2,
  });

  /// Those for the parts at [context]: a Mac's where they have a Mac's sizes ([GlassSizes]).
  static GlassTextStyles of(BuildContext context) =>
      GlassSizes.isDesktopOf(context) ? _desktop : _touch;

  // From the Human Interface Guidelines (Typography): iOS at the usual text size, and the built-in styles of macOS.
  static const _touch = GlassTextStyles._(
        largeTitle: TextStyle(
          fontSize: 34,
          height: 41 / 34,
          leadingDistribution: TextLeadingDistribution.even,
          fontWeight: _r,
        ),
        title: TextStyle(
          fontSize: 28,
          height: 34 / 28,
          leadingDistribution: TextLeadingDistribution.even,
          fontWeight: _r,
        ),
        title2: TextStyle(
          fontSize: 22,
          height: 28 / 22,
          leadingDistribution: TextLeadingDistribution.even,
          fontWeight: _r,
        ),
        title3: TextStyle(
          fontSize: 20,
          height: 25 / 20,
          leadingDistribution: TextLeadingDistribution.even,
          fontWeight: _r,
        ),
        headline: TextStyle(
          fontSize: 17,
          height: 22 / 17,
          leadingDistribution: TextLeadingDistribution.even,
          fontWeight: FontWeight.w600,
        ),
        body: TextStyle(
          fontSize: 17,
          height: 22 / 17,
          leadingDistribution: TextLeadingDistribution.even,
          fontWeight: _r,
        ),
        callout: TextStyle(
          fontSize: 16,
          height: 21 / 16,
          leadingDistribution: TextLeadingDistribution.even,
          fontWeight: _r,
        ),
        subheadline: TextStyle(
          fontSize: 15,
          height: 20 / 15,
          leadingDistribution: TextLeadingDistribution.even,
          fontWeight: _r,
        ),
        footnote: TextStyle(
          fontSize: 13,
          height: 18.2 / 13,
          leadingDistribution: TextLeadingDistribution.even,
          fontWeight: _r,
        ),
        caption: TextStyle(
          fontSize: 12,
          height: 16 / 12,
          leadingDistribution: TextLeadingDistribution.even,
          fontWeight: _r,
        ),
        caption2: TextStyle(
          fontSize: 11,
          height: 13 / 11,
          leadingDistribution: TextLeadingDistribution.even,
          fontWeight: _r,
        ),
      ),
      _desktop = GlassTextStyles._(
        largeTitle: TextStyle(
          fontSize: 26,
          height: 32 / 26,
          leadingDistribution: TextLeadingDistribution.even,
          fontWeight: _r,
        ),
        title: TextStyle(
          fontSize: 22,
          height: 26 / 22,
          leadingDistribution: TextLeadingDistribution.even,
          fontWeight: _r,
        ),
        title2: TextStyle(
          fontSize: 17,
          height: 22 / 17,
          leadingDistribution: TextLeadingDistribution.even,
          fontWeight: _r,
        ),
        title3: TextStyle(
          fontSize: 15,
          height: 20 / 15,
          leadingDistribution: TextLeadingDistribution.even,
          fontWeight: _r,
        ),
        headline: TextStyle(
          fontSize: 13,
          height: macLineHeight,
          leadingDistribution: TextLeadingDistribution.even,
          fontWeight: FontWeight.w700,
        ),
        body: TextStyle(
          fontSize: 13,
          height: macLineHeight,
          leadingDistribution: TextLeadingDistribution.even,
          fontWeight: _r,
        ),
        callout: TextStyle(
          fontSize: 12,
          height: 15 / 12,
          leadingDistribution: TextLeadingDistribution.even,
          fontWeight: _r,
        ),
        subheadline: TextStyle(
          fontSize: 11,
          height: 14 / 11,
          leadingDistribution: TextLeadingDistribution.even,
          fontWeight: _r,
        ),
        footnote: TextStyle(
          fontSize: 10,
          height: 13 / 10,
          leadingDistribution: TextLeadingDistribution.even,
          fontWeight: _r,
        ),
        caption: TextStyle(
          fontSize: 10,
          height: 13 / 10,
          leadingDistribution: TextLeadingDistribution.even,
          fontWeight: _r,
        ),
        caption2: TextStyle(
          fontSize: 10,
          height: 13 / 10,
          leadingDistribution: TextLeadingDistribution.even,
          fontWeight: FontWeight.w500,
        ),
      );
  static const _r = FontWeight.w400;

  /// The title of a page: 34 points, on a Mac 26.
  final TextStyle largeTitle;

  /// The first level of titles under it: 28 points, on a Mac 22.
  final TextStyle title;

  /// The second level: 22 points, on a Mac 17.
  final TextStyle title2;

  /// The third level: 20 points, on a Mac 15.
  final TextStyle title3;

  /// The name of a thing, over its text or its controls: 17 points and semibold, on a Mac 13 and bold.
  final TextStyle headline;

  /// Text to read: 17 points, on a Mac 13.
  final TextStyle body;

  /// A remark beside the text: 16 points, on a Mac 12.
  final TextStyle callout;

  /// A line under a headline: 15 points, on a Mac 11.
  final TextStyle subheadline;

  /// A note under a section: 13 points, on a Mac 10.
  final TextStyle footnote;

  /// Words under a picture or a sign: 12 points, on a Mac 10.
  final TextStyle caption;

  /// The smallest of them: 11 points, on a Mac 10 and medium.
  final TextStyle caption2;
}
