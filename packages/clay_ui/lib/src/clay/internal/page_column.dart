/// A page's own column, where its `ClayScreen` holds it narrower than the
/// page's column (`ClayScreen.maxWidth`): its top bar reads it, so the
/// bar's title, actions, large title and what stands under it keep to the
/// same column as the body and the footer.
library;

import 'package:flutter/widgets.dart';

/// The widest a page's own column stands, inside its margins, for the top
/// bar over it; null: the page's column.
class ClayPageColumn extends InheritedWidget {
  /// A page whose column is at most [maxWidth] wide, over [child].
  const ClayPageColumn({
    super.key,
    required this.maxWidth,
    required super.child,
  });

  /// The widest the page's own column stands, inside its margins.
  final double? maxWidth;

  /// The column of the page [context] stands on; null: the page's column.
  static double? maxWidthOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ClayPageColumn>()?.maxWidth;

  @override
  bool updateShouldNotify(ClayPageColumn oldWidget) =>
      oldWidget.maxWidth != maxWidth;
}

/// [child], which keeps the page's [margin] on each side, held to a column
/// [maxWidth] wide at the start of the page's column; [child] itself when
/// [maxWidth] is null.
Widget clayOwnColumn({
  required double margin,
  required double? maxWidth,
  double? heightFactor,
  required Widget child,
}) {
  final width = maxWidth;
  if (width == null) return child;
  return Align(
    alignment: AlignmentDirectional.topStart,
    heightFactor: heightFactor,
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: width + 2 * margin),
      child: child,
    ),
  );
}
