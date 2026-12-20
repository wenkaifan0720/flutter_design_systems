// Task details as a Material form: Due date is an outlined field like the
// fields round it, the rows' controls end with the fields' icons and their
// words start on the column's edge, and on a desktop the tabs and their rule
// stand over the form, on its edges.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_material/stint_material.dart';

Future<void> _show(WidgetTester tester, double width) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(width, 2400);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    StintMaterial(
      launch: StintLaunch.fromUri(
        Uri.parse('https://stint.example/?page=detail'),
      ),
      repository: StintRepository(),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  const w = StintWords();
  for (final width in [390.0, 1440.0]) {
    testWidgets('the rows end with the fields\' icons at $width', (
      tester,
    ) async {
      await _show(tester, width);
      final icon = tester
          .getCenter(find.byIcon(Icons.arrow_drop_down).first)
          .dx;
      expect(tester.getCenter(find.byIcon(Icons.calendar_today)).dx, icon);
      final box = tester.getCenter(find.byType(Checkbox)).dx;
      expect(box, icon);
      // The switch's track, 4 inside its box, ends with the checkbox's 18.
      expect(tester.getRect(find.byType(Switch)).right - 4, box + 9);
      // With no container drawn round them, the rows' words start on the
      // column's edge, as the headings do.
      final edge = tester.getTopLeft(find.byType(TextFormField).first).dx;
      expect(tester.getTopLeft(find.text(w.done)).dx, edge);
      expect(tester.getTopLeft(find.text(w.labels)).dx, edge);
    });
  }

  testWidgets('on a desktop the tabs stand over the form, on its edges', (
    tester,
  ) async {
    await _show(tester, 1440);
    final form = tester.getRect(find.byType(TextFormField).first);
    final tabs = tester.getRect(find.byType(TabBar));
    expect(tabs.left, form.left);
    expect(tabs.right, form.right);
    // The form keeps to a line one can read.
    expect(
      tester.getSize(find.byType(TextFormField).first).width,
      lessThanOrEqualTo(720),
    );
  });

  testWidgets('Due date is an outlined field; a press opens the picker', (
    tester,
  ) async {
    await _show(tester, 390);
    final field = find.ancestor(
      of: find.text(w.due),
      matching: find.byType(InputDecorator),
    );
    expect(field, findsOneWidget);
    expect(
      tester.widget<InputDecorator>(field).decoration.border,
      isA<OutlineInputBorder>(),
    );
    await tester.tap(find.byIcon(Icons.calendar_today));
    await tester.pumpAndSettle();
    expect(find.byType(DatePickerDialog), findsOneWidget);
  });
}
