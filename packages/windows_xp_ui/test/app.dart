import 'package:flutter_test/flutter_test.dart';
import 'package:windows_xp_ui/windows_xp_ui.dart';

/// An app of nothing but [part], in the left top corner of the window.
Widget app(
  Widget part, {
  double textScale = 1,
  bool reduceMotion = false,
  Locale? locale,
  TextDirection textDirection = TextDirection.ltr,
}) => WidgetsApp(
  color: const Color(0xFFECE9D8),
  debugShowCheckedModeBanner: false,
  builder: (context, _) => MediaQuery(
    data: MediaQuery.of(context).copyWith(
      textScaler: TextScaler.linear(textScale),
      disableAnimations: reduceMotion,
    ),
    child: WinXpTheme(
      data: WinXpThemeData.light(),
      child: Localizations.override(
        context: context,
        locale: locale,
        delegates: locale == null ? null : RawWidgetsLocalizations.delegates,
        child: Directionality(
          textDirection: textDirection,
          child: FocusScope(
            autofocus: true,
            child: Overlay.wrap(
              child: Align(alignment: Alignment.topLeft, child: part),
            ),
          ),
        ),
      ),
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
