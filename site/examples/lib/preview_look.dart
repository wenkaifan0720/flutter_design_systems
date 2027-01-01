import 'package:flutter/widgets.dart';
import 'package:stint_core/stint_core.dart' show StyleFonts;

/// The route table and application theme of one deferred example library.
class PreviewLook {
  const PreviewLook(
    this.name,
    this.wrapTheme,
    this.examples, {
    this.toEdges = const {},
    this.android = false,
    this.styleFonts,
  });

  final String name;
  final Widget Function(
    Brightness,
    String?,
    String?,
    GlobalKey<NavigatorState>,
    TransitionBuilder,
    Widget,
  )
  wrapTheme;
  final Map<String, WidgetBuilder> examples;

  /// The components that reach the sides of a phone's window: the look's
  /// "toEdges" in looks.json.
  final Set<String> toEdges;

  /// Whether the look comes from Android, so that its phone is an Android one:
  /// "phone": "android" in looks.json. Any other look's is an iPhone.
  final bool android;

  /// The typefaces of the look's styles, where they have some: the look's
  /// "styleFonts" in looks.json.
  final StyleFonts? styleFonts;
}

/// An example that is loaded once it is shown: "apart" in its component.json.
class LoadedExample extends StatefulWidget {
  const LoadedExample(this.load, this.builder, {super.key});

  final Future<void> Function() load;
  final WidgetBuilder builder;

  @override
  State<LoadedExample> createState() => _LoadedExampleState();
}

class _LoadedExampleState extends State<LoadedExample> {
  late final Future<void> _loaded = widget.load();

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: _loaded,
    builder: (context, loaded) =>
        loaded.connectionState == ConnectionState.done && !loaded.hasError
        ? widget.builder(context)
        : const SizedBox.shrink(),
  );
}
