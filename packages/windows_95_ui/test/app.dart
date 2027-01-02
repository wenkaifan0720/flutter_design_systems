import 'package:windows_95_ui/windows_95_ui.dart';
import 'package:flutter_test/flutter_test.dart';

/// An app of nothing but [part], in the left top corner of the window.
Widget app(
  Widget part, {
  Key? key,
  double textScale = 1,
  Win95Year year = Win95Year.y1998,
  bool reduceMotion = false,
  Locale? locale,
}) => WidgetsApp(
  key: key,
  color: const Color(0xFFC0C0C0),
  debugShowCheckedModeBanner: false,
  builder: (context, _) => MediaQuery(
    data: MediaQuery.of(context).copyWith(
      textScaler: TextScaler.linear(textScale),
      disableAnimations: reduceMotion,
    ),
    child: Win95Theme(
      data: Win95ThemeData(year: year),
      child: Localizations.override(
        context: context,
        locale: locale,
        delegates: locale == null ? null : RawWidgetsLocalizations.delegates,
        child: FocusScope(
          autofocus: true,
          child: Overlay.wrap(
            child: Align(alignment: Alignment.topLeft, child: part),
          ),
        ),
      ),
    ),
  ),
);

/// An app with pages that go over each other, which begins with [home].
Widget page(Widget home) => Win95App(
  localizationsDelegates: RawWidgetsLocalizations.delegates,
  home: Builder(
    builder: (context) => ColoredBox(
      color: Win95Theme.of(context).colors.face,
      child: SizedBox.expand(child: home),
    ),
  ),
);

/// With a mouse and a keyboard.
const desktop = TargetPlatformVariant({TargetPlatform.windows});

/// With a finger.
const phone = TargetPlatformVariant({TargetPlatform.android});

/// With a mouse and with a finger.
const both = TargetPlatformVariant({
  TargetPlatform.windows,
  TargetPlatform.android,
});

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
