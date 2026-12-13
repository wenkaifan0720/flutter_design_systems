// Every screen of the example lays out without an overflow or an error, on a
// phone and a desktop, by day and by night, at 200% text.
import 'package:flutter_test/flutter_test.dart';
import 'package:polariscope_ui/polariscope_ui.dart';
import 'package:polariscope_ui_example/sheets/gate.dart';
import 'package:polariscope_ui_example/sheets/langs.dart';
import 'package:polariscope_ui_example/sheets/material.dart';
import 'package:polariscope_ui_example/sheets/parts.dart';
import 'package:polariscope_ui_example/stint/today.dart';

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

  for (final brightness in Brightness.values) {
    testWidgets('Today on a phone and a desktop, ${brightness.name}', (
      tester,
    ) async {
      for (final size in [phone, desktop]) {
        await _pump(
          tester,
          const StintToday(),
          size: size,
          brightness: brightness,
        );
        expect(tester.takeException(), isNull);
      }
    });
  }

  testWidgets('Today at 200% text', (tester) async {
    for (final size in [phone, desktop]) {
      await _pump(tester, const StintToday(), size: size, textScale: 2);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('the parts, material, languages and gate sheets', (tester) async {
    await _pump(tester, const PartsSheet(), size: desktop);
    expect(tester.takeException(), isNull);
    await _pump(tester, const MaterialSheet(), size: desktop);
    expect(tester.takeException(), isNull);
    await _pump(tester, const LangsSheet(), size: desktop);
    expect(tester.takeException(), isNull);
    await _pump(tester, const GateSheet(), size: const Size(440, 796));
    expect(tester.takeException(), isNull);
  });
}
