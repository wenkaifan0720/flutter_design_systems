// The sizes of the components: by the device that the app names. An app that names
// none keeps those of a phone everywhere.
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:we_design_ui/we_design_ui.dart';

void main() {
  void window(WidgetTester tester, Size size) {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  const field = SizedBox(width: 280, child: WeTextField());

  double high(WidgetTester tester) =>
      tester.getSize(find.byType(WeTextField)).height;

  const devices = [
    (TargetPlatform.iOS, Size(390, 844), WeDevice.mobile),
    (TargetPlatform.android, Size(844, 390), WeDevice.mobile),
    (TargetPlatform.iOS, Size(1112, 834), WeDevice.mobile),
    (TargetPlatform.macOS, Size(1280, 800), WeDevice.desktop),
    (TargetPlatform.windows, Size(480, 800), WeDevice.desktop),
  ];
  for (final (platform, size, device) in devices) {
    for (final said in [true, false]) {
      testWidgets('${platform.name} at ${size.width}, '
          '${said ? 'adaptive: ${device.name}' : 'not said'}', (tester) async {
        debugDefaultTargetPlatformOverride = platform;
        window(tester, size);
        await tester.pumpWidget(
          Builder(
            builder: (context) => WeApp(
              device: said ? WeDevice.adaptive(context) : null,
              home: const Center(child: field),
            ),
          ),
        );
        expect(high(tester), said && device == WeDevice.desktop ? 44 : 56);
        debugDefaultTargetPlatformOverride = null;
      });
    }
  }

  testWidgets('the app, the theme and a part', (tester) async {
    Future<double> shown({
      WeDevice? app,
      WeDevice? theme,
      WeDevice? part,
    }) async {
      await tester.pumpWidget(
        WeApp(
          theme: WeThemeData.light(device: theme),
          device: app,
          home: Center(
            child: part == null
                ? field
                : WeTheme(
                    data: WeThemeData.light(device: part),
                    child: field,
                  ),
          ),
        ),
      );
      return high(tester);
    }

    const desktop = WeDevice.desktop, mobile = WeDevice.mobile;
    expect(await shown(theme: desktop), 44);
    expect(await shown(theme: mobile, app: desktop), 44);
    expect(await shown(app: desktop, part: mobile), 56);
  });

  testWidgets('a mouse gets the room of a finger with the mobile one', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    for (final (device, least) in const [
      (WeDevice.desktop, Size(24, 24)),
      (WeDevice.mobile, Size(44, 44)),
    ]) {
      late Size targets;
      await tester.pumpWidget(
        WeApp(
          device: device,
          home: Builder(
            builder: (context) {
              targets = RawTapTargets.of(context).sizeOn();
              return const SizedBox();
            },
          ),
        ),
      );
      expect(targets, least);
    }
    debugDefaultTargetPlatformOverride = null;
  });
}
