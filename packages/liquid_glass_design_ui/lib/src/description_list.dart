import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'lists.dart';

/// One term of a [GlassDescriptionList] and what is said of it.
///
/// ```dart
/// const GlassDescription(term: Text('Length'), detail: Text('5.8 km'))
/// ```
@immutable
class GlassDescription {
  /// Creates a [term] with its [detail].
  const GlassDescription({required this.term, required this.detail});

  /// What is described ("Length").
  final Widget term;

  /// What it is ("5.8 km").
  final Widget detail;
}

/// Terms and their details, a row each on a list's card: the term at the start in the page's ink, the detail at the end in grey, as
/// SwiftUI's LabeledContent sets them in a form.
///
/// Nothing on it is a control, so nothing answers a pointer. At the largest text sizes each detail goes under its term. A screen reader
/// hears each row as one: the term, then its detail.
///
/// ```dart
/// GlassDescriptionList(
///   header: const Text('The path'),
///   items: const [
///     GlassDescription(term: Text('Length'), detail: Text('5.8 km')),
///     GlassDescription(term: Text('Climb'), detail: Text('90 m')),
///   ],
/// )
/// ```
class GlassDescriptionList extends StatelessWidget {
  /// Creates a list of [items].
  const GlassDescriptionList({
    super.key,
    required this.items,
    this.header,
    this.footer,
    this.margin,
    this.brightness,
  });

  /// The terms and their details, in order.
  final List<GlassDescription> items;

  /// A short title above the card, in semibold grey; a screen reader hears it as a heading.
  final Widget? header;

  /// Words under the card, in small grey.
  final Widget? footer;

  /// The room beside the card, as a [GlassListSection]'s.
  final EdgeInsetsGeometry? margin;

  /// Light or dark; the platform's when null.
  final Brightness? brightness;

  @override
  Widget build(BuildContext context) => GlassListSection(
    header: header,
    footer: footer,
    margin: margin,
    brightness: brightness,
    children: [
      for (final item in items)
        GlassListRow(
          title: item.term,
          additionalInfo: item.detail,
          brightness: brightness,
        ),
    ],
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('items', items.length));
  }
}
