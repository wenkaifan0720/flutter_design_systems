// The rows of a CyberdeckDataFrame, which has no padding of its own: its
// rows carry its inset and share its trailing column.

import 'package:flutter/widgets.dart';

import 'theme.dart';

/// Marks the rows of a `CyberdeckDataFrame`. The frame has no padding of its
/// own, so a row in it stands [rowInset] in from both its sides, its words and
/// its control clear of the edge and the corner clamps, and its trailing
/// column takes [trailingWidth].
class CyberdeckDataFrameScope extends InheritedWidget {
  /// Marks [child] as a frame's rows.
  const CyberdeckDataFrameScope({
    super.key,
    required this.trailingWidth,
    required super.child,
  });

  /// The width the rows' trailing column shares, or null.
  final double? trailingWidth;

  /// How far a row's words and control stand in from a frame's sides: a list
  /// row's inset.
  static const double rowInset = CyberdeckSpacing.regular;

  /// The trailing column width of the frame round [context], or null.
  static double? trailingWidthOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<CyberdeckDataFrameScope>()
      ?.trailingWidth;

  /// [rowInset] for a row in a frame; 0 elsewhere, where a row's words stand
  /// on the edge of the labels round it, as among a form's fields.
  static double insetOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<CyberdeckDataFrameScope>() ==
          null
      ? 0
      : rowInset;

  @override
  bool updateShouldNotify(CyberdeckDataFrameScope old) =>
      old.trailingWidth != trailingWidth;
}
