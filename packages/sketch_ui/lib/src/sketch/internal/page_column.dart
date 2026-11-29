/// The column a [SketchScreen] holds its page to, for the top bar over it.
library;

import 'package:flutter/widgets.dart';

/// The widest a page's content stands ([maxWidth], inside the page's
/// margins), told to the top bar over it so its title and its keys keep to
/// the same column.
class SketchPageColumn extends InheritedWidget {
  /// A page held to [maxWidth].
  const SketchPageColumn({
    super.key,
    required this.maxWidth,
    required super.child,
  });

  /// The widest the page's content stands.
  final double maxWidth;

  /// The column of the page at [context], or null outside a page.
  static double? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SketchPageColumn>()?.maxWidth;

  @override
  bool updateShouldNotify(SketchPageColumn old) => maxWidth != old.maxWidth;
}
