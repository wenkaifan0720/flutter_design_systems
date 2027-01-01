// A submenu with too little room on both sides of its menu, as in a narrow
// window: it keeps its own width and lies over the menu. On a phone it is a sheet.
import 'package:ant_design_ui/ant_design_ui.dart';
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
      AntApp(
        key: UniqueKey(),
        builder: (context, child) =>
            Directionality(textDirection: direction, child: child!),
        home: Align(
          alignment: const AlignmentDirectional(-0.4, -1),
          child: AntDropdown(
            items: [
              AntDropdownItem(
                label: 'Move this task to',
                children: [
                  AntDropdownItem(label: 'Field guides', onPressed: () {}),
                ],
              ),
            ],
            builder: (context, menu) =>
                AntButton(onPressed: menu.toggle, child: const Text('More')),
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
    testWidgets('a submenu is as wide in a narrow window as in a wide one, '
        '${direction.name}', (tester) async {
      final wide = await submenu(tester, 1200, direction);
      final narrow = await submenu(tester, 620, direction);
      expect(narrow.size, wide.size);
      expect(narrow.left, greaterThanOrEqualTo(8));
      expect(narrow.right, lessThanOrEqualTo(620 - 8));
    });
  }
}
