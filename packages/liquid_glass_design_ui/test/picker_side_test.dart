import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/glass.dart' show GlassPane;

import 'scene.dart';

// The colour picker of a well on a phone held sideways, against iOS 27's: a sheet 550 wide in the middle, in two columns.
void main() {
  SceneBinding.instance;
  setUpAll(loadGlass);
  const upright = Size(402, 874), side = Size(874, 402);

  Widget page(Size size, {bool mac = false}) => MediaQuery(
    data: MediaQueryData(
      size: size,
      padding: size == side
          ? const EdgeInsets.fromLTRB(62, 0, 62, 21)
          : const EdgeInsets.fromLTRB(0, 62, 0, 34),
    ),
    child: GlassApp(
      home: (mac ? GlassSizes.desktop : GlassSizes.touch)(
        child: Align(
          alignment: Alignment.centerRight,
          child: GlassColorWell(
            title: 'Ink',
            value: const Color(0xFFFF8D28),
            onChanged: (_) {},
          ),
        ),
      ),
    ),
  );

  Future<void> open(WidgetTester t, Size size, {bool mac = false}) async {
    await ready(t, size: size);
    await t.pumpWidget(page(size, mac: mac));
    await t.tap(find.byType(GlassColorWell));
    await t.pumpAndSettle();
  }

  // The glass the picker lies on.
  Rect sheet(WidgetTester t) => t.getRect(
    find
        .ancestor(
          of: find.byType(GlassColorPicker),
          matching: find.byType(GlassPane),
        )
        .first,
  );

  testWidgets('it lies on a sheet in the middle, from the top to the foot', (
    t,
  ) async {
    await open(t, side);
    expect(sheet(t), const Rect.fromLTRB(162, 0, 712, 402));
    // Opaque, as a card on an iPad.
    final seen = await see(t), i = 4 * (seen.width * 380 + 300);
    expect(seen.rgba.sublist(i, i + 3), [243, 244, 242]);
  });

  testWidgets('the opacity and the colours kept stand beside the grid', (
    t,
  ) async {
    await open(t, side);
    final grid = t.getRect(find.byType(GridView)),
        opacity = t.getRect(find.text('OPACITY'));
    expect(grid.left, closeTo(182, .5));
    expect(grid.top, closeTo(121.1, .5));
    expect(grid.width, closeTo(246, .5));
    expect(opacity.left, closeTo(447, 1.5));
    expect(opacity.center.dy, closeTo(129, 1));
  });

  testWidgets('its sliders go on under the foot, and scroll', (t) async {
    await open(t, side);
    await t.tapAt(const Offset(610, 86));
    await t.pumpAndSettle();
    final hex = find.text('FF8D28');
    expect(t.getCenter(hex).dy, closeTo(377, 1.5));
    await t.dragFrom(const Offset(340, 340), const Offset(0, -200));
    await t.pumpAndSettle();
    expect(t.getBottomLeft(hex).dy, lessThan(402 - 21));
    expect(sheet(t), const Rect.fromLTRB(162, 0, 712, 402));
  });

  testWidgets('it stays open as the phone is turned', (t) async {
    await open(t, upright);
    expect(sheet(t).width, 402 - 2 * 8);
    Future<void> turn(Size size) async {
      t.view.physicalSize = size;
      await t.pumpWidget(page(size));
      await t.pumpAndSettle();
    }

    await turn(side);
    expect(sheet(t), const Rect.fromLTRB(162, 0, 712, 402));
    await turn(upright);
    expect(sheet(t).width, 402 - 2 * 8);
    expect(
      t.getTopLeft(find.text('OPACITY')).dy,
      greaterThan(t.getBottomLeft(find.byType(GridView)).dy),
    );
  });

  testWidgets('a low window with a Mac\'s sizes has the popover', (t) async {
    await open(t, side, mac: true);
    expect(find.byType(GlassPopover), findsOne);
    expect(sheet(t).width, lessThan(400));
  });
}
