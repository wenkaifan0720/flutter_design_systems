import 'dart:math' as math;

import 'package:hologram_ui/hologram_ui.dart';

/// [en], or [ar] when the gallery speaks Arabic (`?lang=ar`): every sample
/// in the gallery is written in both, so a right-to-left view reads as an
/// Arabic app would.
String say(BuildContext context, String en, String ar) =>
    Localizations.localeOf(context).languageCode == 'ar' ? ar : en;

/// A duration or another figure kept in reading order inside right-to-left
/// text.
String ltr(String s) => '\u2066$s\u2069';

/// A page of the gallery: a scrolling column padded clear of the system's
/// bars, so nothing is cut off at the safe area's edge.
class SheetPage extends StatelessWidget {
  /// A page of [children].
  const SheetPage({super.key, required this.children});

  /// The page's sections.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => ListView(
    padding:
        const EdgeInsets.fromLTRB(24, 24, 24, 64) +
        MediaQuery.paddingOf(context),
    children: children,
  );
}

/// A named group of parts, laid out in a wrapping row, or one under another
/// when [wrap] is false.
class SheetSection extends StatelessWidget {
  /// The section [name] over [children].
  const SheetSection(
    this.name,
    this.children, {
    super.key,
    this.wrap = true,
    this.cross = WrapCrossAlignment.start,
  });

  /// The heading.
  final String name;

  /// The parts.
  final List<Widget> children;

  /// Whether the parts wrap in a row.
  final bool wrap;

  /// How the parts of a row line up across it.
  final WrapCrossAlignment cross;

  @override
  Widget build(BuildContext context) {
    final t = HologramTheme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(name, style: t.heading),
          const SizedBox(height: 14),
          if (wrap)
            Wrap(
              spacing: 14,
              runSpacing: 14,
              crossAxisAlignment: cross,
              children: children,
            )
          else
            ...children,
        ],
      ),
    );
  }
}

/// A column of parts that grows with the reader's text, up to the page's
/// width.
class SheetColumn extends StatelessWidget {
  /// [children] one under another, [width] wide at 100 % text.
  const SheetColumn(this.children, {super.key, this.width = 320});

  /// The parts.
  final List<Widget> children;

  /// The width at 100 % text.
  final double width;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: math.min(
      MediaQuery.textScalerOf(context).scale(width),
      MediaQuery.sizeOf(context).width - 48,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, c) in children.indexed) ...[
          if (i > 0) const SizedBox(height: 14),
          c,
        ],
      ],
    ),
  );
}
