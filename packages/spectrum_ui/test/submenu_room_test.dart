// A submenu with too little room beside its menu, as on a phone: it keeps its own
// width and lies over the menu.
import 'package:spectrum_ui/spectrum_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // The width of the submenu in a window [width] wide.
  Future<Rect> submenu(
    WidgetTester tester,
    double width,
    TextDirection direction,
  ) async {
    tester.view
      ..physicalSize = Size(width, 844)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      SpectrumApp(
        key: UniqueKey(),
        builder: (context, child) =>
            Directionality(textDirection: direction, child: child!),
        home: Align(
          alignment: AlignmentDirectional.topStart,
          child: SpectrumMenu(
            entries: [
              SpectrumMenuEntry(
                label: 'Move this task to',
                children: [
                  SpectrumMenuEntry(label: 'Field guides', onPressed: () {}),
                ],
              ),
            ],
            builder: (context, menu) => SpectrumButton(
              onPressed: menu.toggle,
              child: const Text('More'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Move this task to'));
    await tester.pumpAndSettle();
    return tester.getRect(find.text('Field guides'));
  }

  for (final direction in TextDirection.values) {
    testWidgets('a submenu is as wide on a phone as in a wide window, '
        '${direction.name}', (tester) async {
      final wide = await submenu(tester, 1200, direction);
      final phone = await submenu(tester, 390, direction);
      expect(phone.size, wide.size);
      expect(phone.left, greaterThanOrEqualTo(8));
      expect(phone.right, lessThanOrEqualTo(390 - 8));
    });
  }
}
