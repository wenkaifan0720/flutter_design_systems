// Marks the ground a ComicLetteringScope letters, for the parts that draw on it and for what opens from them.
import 'package:flutter/widgets.dart';

import '../theme.dart';

/// Marks [child] as standing on a filled background whose letters a `ComicLetteringScope` chose (a lamp panel, a chosen
/// row): a part popping there keeps that fill behind its text rather than laying its own.
class ComicLettered extends InheritedWidget {
  /// Marks [child] as standing on a fill on a page in the theme [page].
  const ComicLettered({
    super.key,
    required ComicThemeData this.page,
    required super.child,
  });

  /// Marks [child] as standing on the page again.
  const ComicLettered.off({super.key, required super.child}) : page = null;

  /// The theme round the fill, or null off it.
  final ComicThemeData? page;

  /// Whether [context] stands on a lettered background.
  static bool of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<ComicLettered>()?.page != null;

  /// The theme of the page the background at [context] stands on, or null when there is none.
  static ComicThemeData? pageOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ComicLettered>()?.page;

  @override
  bool updateShouldNotify(ComicLettered oldWidget) => page != oldWidget.page;
}

/// [child] in the theme [page], for a menu or a panel that opens over the page. Opened from a part on a lettered
/// background ([ComicLettered.pageOf]), it would take that background's letters on a surface of its own. As it is with
/// no [page].
Widget comicOnPage(ComicThemeData? page, Widget child) => page == null
    ? child
    : ComicTheme(
        data: page,
        child: ComicLettered.off(child: child),
      );
