// What the part tests share: a host app and the grid checks.
import 'package:flutter_test/flutter_test.dart';
import 'package:pixel_art_ui/pixel_art_ui.dart';

/// [child] in a Pixel app, centred, at [textScale], right to left when
/// [rtl], still when [reduce].
Widget host(
  Widget child, {
  double textScale = 1,
  bool reduce = false,
  bool rtl = false,
  bool night = false,
  AlignmentGeometry alignment = Alignment.center,
}) => Builder(
  builder: (context) => MediaQuery(
    data: MediaQueryData.fromView(View.of(context)).copyWith(
      textScaler: TextScaler.linear(textScale),
      disableAnimations: reduce,
    ),
    child: PixelApp(
      brightness: night ? Brightness.dark : Brightness.light,
      home: Directionality(
        textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
        child: Align(alignment: alignment, child: child),
      ),
    ),
  ),
);

/// Sets the view to [logical] at [dpr] for the test.
void setView(
  WidgetTester tester,
  double dpr, [
  Size logical = const Size(800, 600),
]) {
  tester.view.physicalSize = logical * dpr;
  tester.view.devicePixelRatio = dpr;
  addTearDown(tester.view.reset);
}

/// The densities the grid checks run at.
const dprs = [1.0, 1.25, 1.5, 2.0, 2.625, 3.0, 3.5];

/// Expects every [PixelPaint] under [finder] to be a whole number of art
/// pixels each way at [dpr].
void expectWholeArt(WidgetTester tester, Finder finder, double dpr) {
  final grid = PixelGrid(devicePixelRatio: dpr);
  final paints = find.descendant(
    of: finder,
    matching: find.byType(PixelPaint),
    matchRoot: true,
  );
  expect(paints, findsWidgets);
  for (final element in paints.evaluate()) {
    final size = (element.renderObject! as RenderBox).size;
    for (final extent in [size.width, size.height]) {
      final cells = extent / grid.unit;
      expect(
        (cells - cells.round()).abs(),
        lessThan(1e-6),
        reason: '$extent is not whole art pixels at $dpr (${element.widget})',
      );
    }
  }
}
