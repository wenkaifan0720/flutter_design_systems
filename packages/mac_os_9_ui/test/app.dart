import 'package:mac_os_9_ui/mac_os_9_ui.dart';
import 'package:flutter_test/flutter_test.dart';

/// An app of nothing but [part], in the left top corner of the window.
Widget app(
  Widget part, {
  Key? key,
  double textScale = 1,
  MacOs9ThemeData? theme,
  bool reduceMotion = false,
}) => WidgetsApp(
  key: key,
  color: const Color(0xFFDDDDDD),
  debugShowCheckedModeBanner: false,
  builder: (context, _) => MediaQuery(
    data: MediaQuery.of(context).copyWith(
      textScaler: TextScaler.linear(textScale),
      disableAnimations: reduceMotion,
    ),
    child: MacOs9Theme(
      data: theme ?? MacOs9ThemeData.light(),
      child: FocusScope(
        autofocus: true,
        child: Overlay.wrap(
          child: ColoredBox(
            color: const Color(0xFFDDDDDD),
            child: Align(alignment: Alignment.topLeft, child: part),
          ),
        ),
      ),
    ),
  ),
);

/// An app with pages that go over each other, which begins with [home].
Widget page(Widget home) => MacOs9App(
  localizationsDelegates: RawWidgetsLocalizations.delegates,
  home: Builder(
    builder: (context) => ColoredBox(
      color: MacOs9Theme.of(context).colors.face,
      child: SizedBox.expand(child: home),
    ),
  ),
);

/// With a mouse and a keyboard.
const desktop = TargetPlatformVariant({TargetPlatform.macOS});

/// With a finger.
const phone = TargetPlatformVariant({TargetPlatform.iOS});

/// With a mouse and with a finger.
const both = TargetPlatformVariant({TargetPlatform.macOS, TargetPlatform.iOS});

/// Keeps a value, as an app does.
class Kept<T> extends StatefulWidget {
  /// Starts with [first].
  const Kept(this.first, this.builder, {super.key, this.width = 160});

  /// The width of the part.
  final double width;

  /// The value at first.
  final T first;

  /// Builds the part.
  final Widget Function(T value, ValueChanged<T> change) builder;

  @override
  KeptState<T> createState() => KeptState<T>();
}

/// The state of a [Kept].
class KeptState<T> extends State<Kept<T>> {
  /// The value now.
  late T value = widget.first;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: widget.width,
    child: widget.builder(value, (next) => setState(() => value = next)),
  );
}

/// The value that the [Kept] in the window has now.
T valueOf<T>(WidgetTester tester) =>
    tester.state<KeptState<T>>(find.byType(Kept<T>)).value;

/// Sets the window to one device pixel for each pixel.
void useWholePixels() => setUp(() {
  final view =
      TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
  view.devicePixelRatio = 1;
  addTearDown(view.reset);
});
