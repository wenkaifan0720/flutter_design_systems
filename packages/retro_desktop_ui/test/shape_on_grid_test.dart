// A part's `shape` is held to the look's outlines (RetroDesktopShapes.onGrid): a smooth or large outline keeps the
// part's own, a small round keeps its corners on whole pixels in Platinum and goes square in Chisel, a circle stays a
// circle, a rim is at most 2 wide.
import 'package:flutter_test/flutter_test.dart';
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

void main() {
  final platinum = RetroDesktopShapes.forAppearance(
    RetroDesktopAppearance.platinum,
  );
  final chisel = RetroDesktopShapes.forAppearance(
    RetroDesktopAppearance.chisel,
  );
  const side = BorderSide(width: 5);

  test("no shape is the part's own", () {
    expect(platinum.onGrid(null, platinum.medium), platinum.medium);
  });

  test("a smooth or large outline keeps the part's own, its rim at most 2", () {
    for (final shape in const <OutlinedBorder>[
      StadiumBorder(side: side),
      RoundedRectangleBorder(
        side: side,
        borderRadius: BorderRadius.all(Radius.circular(24)),
      ),
      ContinuousRectangleBorder(side: side),
      RoundedSuperellipseBorder(side: side),
    ]) {
      final held = platinum.onGrid(shape, platinum.medium);
      expect(held.runtimeType, platinum.medium.runtimeType, reason: '$shape');
      expect(held.side.width, 2, reason: '$shape');
    }
  });

  test('a circle stays a circle, as a radio is', () {
    expect(
      platinum.onGrid(const CircleBorder(side: side), platinum.small),
      const CircleBorder(side: BorderSide(width: 2)),
    );
  });

  test("a small round keeps its corners in Platinum, on whole pixels, and goes square in Chisel", () {
    const outer = RoundedRectangleBorder(
      borderRadius: BorderRadius.horizontal(left: Radius.circular(4)),
    );
    expect(platinum.onGrid(outer, platinum.small), outer);
    final snapped = platinum.onGrid(
      const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(5.6)),
      ),
      platinum.small,
    );
    expect(
      (snapped as RoundedRectangleBorder).borderRadius,
      BorderRadius.circular(6),
    );
    expect(chisel.onGrid(outer, chisel.small), isA<RetroDesktopBorder>());
    expect(
      platinum.onGrid(const RoundedRectangleBorder(), platinum.button),
      isA<RetroDesktopBorder>().having((b) => b.cut, 'cut', 0),
    );
  });

  test("a bevel's cut is a whole pixel or two", () {
    final held = platinum.onGrid(
      const RetroDesktopBorder.bevelled(cut: 1.6),
      platinum.small,
    );
    expect((held as RetroDesktopBorder).cut, 2);
    final deep = platinum.onGrid(
      const RetroDesktopBorder.bevelled(cut: 7),
      platinum.small,
    );
    expect((deep as RetroDesktopBorder).cut, 2);
  });
}
