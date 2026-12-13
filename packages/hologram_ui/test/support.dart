// What the tests share: Sora loaded (flutter_test draws its own font until a
// test loads one) and a host app with the view's text scale, direction and
// Reduce Motion set.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hologram_ui/hologram_ui.dart';

/// Loads Sora under the family the text theme names.
Future<void> loadSora() => (FontLoader(
  'packages/hologram_ui/Sora',
)..addFont(rootBundle.load('assets/fonts/Sora.ttf'))).load();

/// [child] in a [HologramApp], centred.
Widget host(
  Widget child, {
  double textScale = 1,
  bool reduce = false,
  TextDirection direction = TextDirection.ltr,
  Brightness brightness = Brightness.dark,
  HologramEffects? effects,
}) => MediaQuery(
  data: MediaQueryData(
    size: const Size(800, 600),
    textScaler: TextScaler.linear(textScale),
    disableAnimations: reduce,
  ),
  child: HologramApp(
    brightness: brightness,
    effects: effects,
    builder: (context, child) =>
        Directionality(textDirection: direction, child: child!),
    home: Center(child: child),
  ),
);

/// Pumps [child] in a [host] and lets it settle.
Future<void> pumpHost(
  WidgetTester tester,
  Widget child, {
  double textScale = 1,
  bool reduce = false,
  TextDirection direction = TextDirection.ltr,
}) async {
  await tester.pumpWidget(
    host(child, textScale: textScale, reduce: reduce, direction: direction),
  );
  await tester.pumpAndSettle();
}
