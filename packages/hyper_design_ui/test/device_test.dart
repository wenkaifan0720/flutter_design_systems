// The sizes of the components: by the device that the app names. An app that names
// none keeps those of a phone everywhere.
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hyper_design_ui/hyper_design_ui.dart';

void main() {
  void window(WidgetTester tester, Size size) {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  const field = SizedBox(width: 280, child: HyperTextField());

  double high(WidgetTester tester) =>
      tester.getSize(find.byType(HyperTextField)).height;

  const devices = [
    (TargetPlatform.iOS, Size(390, 844), HyperDevice.mobile),
    (TargetPlatform.android, Size(844, 390), HyperDevice.mobile),
    (TargetPlatform.iOS, Size(1112, 834), HyperDevice.mobile),
    (TargetPlatform.macOS, Size(1280, 800), HyperDevice.desktop),
    (TargetPlatform.windows, Size(480, 800), HyperDevice.desktop),
  ];
  for (final (platform, size, device) in devices) {
    for (final said in [true, false]) {
      testWidgets('${platform.name} at ${size.width}, '
          '${said ? 'adaptive: ${device.name}' : 'not said'}', (tester) async {
        debugDefaultTargetPlatformOverride = platform;
        window(tester, size);
        await tester.pumpWidget(
          Builder(
            builder: (context) => HyperApp(
              device: said ? HyperDevice.adaptive(context) : null,
              home: const Center(child: field),
            ),
          ),
        );
        expect(high(tester), said && device == HyperDevice.desktop ? 46 : 54);
        debugDefaultTargetPlatformOverride = null;
      });
    }
  }

  testWidgets('the app, the theme and a part', (tester) async {
    Future<double> shown({
      HyperDevice? app,
      HyperDevice? theme,
      HyperDevice? part,
      RawDensity? density,
    }) async {
      await tester.pumpWidget(
        HyperApp(
          theme: HyperThemeData.light(device: theme, density: density),
          device: app,
          home: Center(
            child: part == null
                ? field
                : HyperTheme(
                    data: HyperThemeData.light(device: part),
                    child: field,
                  ),
          ),
        ),
      );
      return high(tester);
    }

    const desktop = HyperDevice.desktop, mobile = HyperDevice.mobile;
    expect(await shown(theme: desktop), 46);
    expect(await shown(theme: mobile, app: desktop), 46);
    expect(await shown(app: desktop, part: mobile), 54);
    expect(await shown(app: desktop, density: RawDensity.standard), 54);
    expect(await shown(app: mobile, density: RawDensity.compact), 46);
  });

  testWidgets('a mouse gets the room of a finger with the mobile one', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    for (final (device, least) in const [
      (HyperDevice.desktop, Size(24, 24)),
      (HyperDevice.mobile, Size(44, 44)),
    ]) {
      late Size targets;
      await tester.pumpWidget(
        HyperApp(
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
