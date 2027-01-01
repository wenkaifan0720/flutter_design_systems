import 'package:flutter/widgets.dart';

import 'margin.dart';
import 'sizes.dart';

/// Around the rows of a plain list: they lie on the page itself and go from one side of it to the other, and their words stand in line with
/// a large title. Not exported.
class PlainRows extends InheritedWidget {
  /// Marks [child] as in a plain list.
  const PlainRows({super.key, this.ground = true, required super.child});

  /// Whether the page has a plain list's colour, which goes along with a row that moves; else something shows through its rows.
  final bool ground;

  /// Whether [context] is in one.
  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<PlainRows>() != null;

  /// Whether what is under the rows at [context] is a plain list's colour. True outside one.
  static bool groundOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<PlainRows>()?.ground ?? true;

  /// How far a row's words stand in from the end of what the row lies on.
  static double insetOf(BuildContext context) =>
      of(context) && !GlassSizes.isDesktopOf(context)
      ? sideMargin(context)
      : Sizes.of(context).inset;

  /// How round a section's first and last rows are.
  static double cornerOf(BuildContext context) =>
      of(context) ? 0 : Sizes.of(context).corner;

  /// Whether a chosen row is grey, as on a phone, and not in the accent.
  static bool greyOf(BuildContext context) =>
      of(context) &&
      !GlassSizes.isDesktopOf(context) &&
      (MediaQuery.maybeSizeOf(context)?.shortestSide ?? 0) < 600;

  /// Whether a chosen row is in the accent while the list is edited too, as in an iPad's plain list. Measured on Apple's, as the grey of a
  /// phone's.
  static bool litOf(BuildContext context) =>
      of(context) && !GlassSizes.isDesktopOf(context) && !greyOf(context);

  @override
  bool updateShouldNotify(PlainRows old) => old.ground != ground;
}
