// Marks the ground a ComicLetteringScope letters, for the parts that draw on it.
import 'package:flutter/widgets.dart';

/// Marks [child] as standing on a filled background whose letters a `ComicLetteringScope` chose (a lamp panel, a chosen
/// row): a part popping there keeps that fill behind its words rather than laying its own.
class ComicLettered extends InheritedWidget {
  /// Creates a [ComicLettered].
  const ComicLettered({super.key, required super.child});

  /// Whether [context] stands on a lettered background.
  static bool of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<ComicLettered>() != null;

  @override
  bool updateShouldNotify(ComicLettered oldWidget) => false;
}
