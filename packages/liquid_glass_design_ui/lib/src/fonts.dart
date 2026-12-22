import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawRebuildWhenSystemFontsChangeMixin;

/// Tells the parts below it when a font arrives. A browser fetches the font of a script that the app doesn't bundle, such as Japanese, only
/// once its first words are drawn, so what measured them by then has the wrong width.
class Fonts extends InheritedWidget with RawRebuildWhenSystemFontsChangeMixin {
  /// Creates it.
  const Fonts({super.key, required super.child});

  /// Builds [context] again when a font arrives: for a part that measures words as it is built.
  static void follow(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<Fonts>();

  @override
  bool updateShouldNotify(Fonts oldWidget) => false;
}
