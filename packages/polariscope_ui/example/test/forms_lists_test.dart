// The forms, lists and pickers sheets lay out without an overflow or an error, on a
// phone and a desktop, by day and by night, at 200% text.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polariscope_ui/polariscope_ui.dart';
import 'package:polariscope_ui_example/sheets/forms.dart';
import 'package:polariscope_ui_example/sheets/gate_more.dart';
import 'package:polariscope_ui_example/sheets/lists.dart';
import 'package:polariscope_ui_example/sheets/pickers.dart';

Future<void> _pump(
  WidgetTester tester,
  Widget screen, {
  required Size size,
  Brightness brightness = Brightness.dark,
  double textScale = 1,
}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    PolariscopeApp(
      brightness: brightness,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      home: screen,
    ),
  );
  await tester.pump(const Duration(milliseconds: 400));
}

void main() {
  const phone = Size(375, 812);
  const desktop = Size(1280, 800);

  for (final (name, sheet) in [
    ('forms', const FormsSheet()),
    ('lists', const ListsSheet()),
    ('pickers', const PickersSheet()),
  ]) {
    testWidgets('the $name sheet, phone and desktop, night and day', (
      tester,
    ) async {
      for (final brightness in Brightness.values) {
        for (final size in [phone, desktop]) {
          await _pump(tester, sheet, size: size, brightness: brightness);
          expect(tester.takeException(), isNull);
        }
      }
    });

    testWidgets('the $name sheet at 200% text', (tester) async {
      for (final size in [phone, desktop]) {
        await _pump(tester, sheet, size: size, textScale: 2);
        expect(tester.takeException(), isNull);
      }
    });
  }

  testWidgets('each gate page fits one phone screen', (tester) async {
    addTearDown(() => debugGateMorePage = null);
    for (final page in ['forms', 'fields', 'dates', 'pickers', 'lists']) {
      debugGateMorePage = page;
      await _pump(
        tester,
        GateMoreSheet(key: ValueKey(page)),
        size: const Size(440, 796),
      );
      expect(tester.takeException(), isNull, reason: page);
    }
  });

  testWidgets('Tab reaches the data table rows after their headings', (
    tester,
  ) async {
    await _pump(tester, const ListsSheet(), size: const Size(1280, 2400));
    Offset? before;
    for (var i = 0; i < 40; i++) {
      final f = FocusManager.instance.primaryFocus;
      if (f?.debugLabel == 'RawDataTable row 0') break;
      before = (f?.context?.findRenderObject() as RenderBox?)?.localToGlobal(
        Offset.zero,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(
      FocusManager.instance.primaryFocus?.debugLabel,
      'RawDataTable row 0',
    );
    final row =
        (FocusManager.instance.primaryFocus!.context!.findRenderObject()!
                as RenderBox)
            .localToGlobal(Offset.zero);
    // The stop before the rows is the heading row, just above them.
    expect(before!.dy, lessThan(row.dy));
    expect(row.dy - before.dy, lessThan(80));
  });
}
