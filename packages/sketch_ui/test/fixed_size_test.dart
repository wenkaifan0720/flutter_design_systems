// A `fixedSize` in a style is the size of one thing.
import 'package:flutter_test/flutter_test.dart';
import 'package:sketch_ui/sketch_ui.dart';

void main() {
  Future<void> show(WidgetTester t, Widget child) async {
    await t.pumpWidget(
      SketchApp(
        debugShowCheckedModeBanner: false,
        home: Center(child: SizedBox(width: 360, child: child)),
      ),
    );
    await t.pumpAndSettle();
  }

  testWidgets('in a swipe row it is the width of an action', (t) async {
    await show(
      t,
      Align(
        child: SketchSwipeRow(
          style: SketchStyle.from(fixedSize: const Size.fromWidth(120)),
          endActions: [SketchSwipeAction(label: 'Delete', onPressed: () {})],
          child: const SizedBox(
            width: 300,
            height: 60,
            child: Text('Pack the tent'),
          ),
        ),
      ),
    );
    expect(t.getSize(find.byType(SketchSwipeRow)).width, 300);
    final row = t.getRect(find.byType(SketchSwipeRow));
    await t.drag(find.text('Pack the tent'), const Offset(-110, 0));
    await t.pumpAndSettle();
    expect(
      t.getCenter(find.text('Delete')).dx,
      moreOrLessEquals(row.right - 60, epsilon: 1),
    );
  });

  testWidgets('in a number field it is the size of the field', (t) async {
    await show(
      t,
      Align(
        child: SketchNumberField(
          value: 3,
          onChanged: (_) {},
          semanticLabel: 'Guests',
          style: SketchStyle.from(fixedSize: const Size(180, 52)),
        ),
      ),
    );
    expect(t.takeException(), isNull);
    final number = t.getCenter(find.byType(EditableText));
    final field = t.getCenter(find.byType(SketchNumberField));
    expect(number.dx, moreOrLessEquals(field.dx, epsilon: 1));
    expect(t.getSize(find.byType(EditableText)).width, greaterThan(60));
  });
}
