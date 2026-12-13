// The forms, lists and pickers sheets lay out without an overflow or an error, on a
// phone and a desktop, by day and by night, at 200% text.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polariscope_ui/polariscope_ui.dart';
import 'package:polariscope_ui_example/sheets/forms.dart';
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
}
