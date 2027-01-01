// The sizes of the components: by the device that the app names. An app that names
// none keeps those of a phone everywhere.
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:one_design_ui/one_design_ui.dart';

void main() {
  void window(WidgetTester tester, Size size) {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  const field = SizedBox(width: 280, child: OneListTile(title: Text('Hall')));

  double high(WidgetTester tester) =>
      tester.getSize(find.byType(OneListTile)).height;

  const devices = [
    (TargetPlatform.iOS, Size(390, 844), OneDevice.mobile),
    (TargetPlatform.android, Size(844, 390), OneDevice.mobile),
    (TargetPlatform.iOS, Size(1112, 834), OneDevice.mobile),
    (TargetPlatform.macOS, Size(1280, 800), OneDevice.desktop),
    (TargetPlatform.windows, Size(480, 800), OneDevice.desktop),
  ];
  for (final (platform, size, device) in devices) {
    for (final said in [true, false]) {
      testWidgets('${platform.name} at ${size.width}, '
          '${said ? 'adaptive: ${device.name}' : 'not said'}', (tester) async {
        debugDefaultTargetPlatformOverride = platform;
        window(tester, size);
        await tester.pumpWidget(
          Builder(
            builder: (context) => OneApp(
              device: said ? OneDevice.adaptive(context) : null,
              home: const Center(child: field),
            ),
          ),
        );
        expect(high(tester), said && device == OneDevice.desktop ? 44 : 52);
        debugDefaultTargetPlatformOverride = null;
      });
    }
  }

  testWidgets('the app, the theme and a part', (tester) async {
    Future<double> shown({
      OneDevice? app,
      OneDevice? theme,
      OneDevice? part,
      RawDensity? density,
    }) async {
      await tester.pumpWidget(
        OneApp(
          theme: OneThemeData.light(device: theme, density: density),
          device: app,
          home: Center(
            child: part == null
                ? field
                : OneTheme(
                    data: OneThemeData.light(device: part),
                    child: field,
                  ),
          ),
        ),
      );
      return high(tester);
    }

    const desktop = OneDevice.desktop, mobile = OneDevice.mobile;
    expect(await shown(theme: desktop), 44);
    expect(await shown(theme: mobile, app: desktop), 44);
    expect(await shown(app: desktop, part: mobile), 52);
    expect(await shown(app: desktop, density: RawDensity.standard), 52);
    expect(await shown(app: mobile, density: RawDensity.compact), 44);
  });

  testWidgets('a mouse gets the room of a finger with the mobile one', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    for (final (device, least) in const [
      (OneDevice.desktop, Size(24, 24)),
      (OneDevice.mobile, Size(44, 44)),
    ]) {
      late Size targets;
      await tester.pumpWidget(
        OneApp(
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
