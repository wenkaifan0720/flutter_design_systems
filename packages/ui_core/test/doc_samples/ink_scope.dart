// A sample from the package's README or doc/recipes.md, compiled here;
// readme_samples_test.dart checks the docs show it as written.
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// Carries Ink's text style to its parts, and has them measure their words
/// again when a font arrives.
class InkScope extends InheritedTheme
    with RawRebuildWhenSystemFontsChangeMixin {
  const InkScope({super.key, required this.label, required super.child});

  final TextStyle label;

  static TextStyle of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<InkScope>()!.label;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      InkScope(label: label, child: child);

  @override
  bool updateShouldNotify(InkScope oldWidget) => label != oldWidget.label;
}
