// The sizes of the components: by the device that the app names, or else by the
// one that it runs on, and never by the width of the window.
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nothing_ui/nothing_ui.dart';

void main() {
  void window(WidgetTester tester, Size size) {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  const field = SizedBox(width: 280, child: NothingTextField());

  double high(WidgetTester tester) =>
      tester.getSize(find.byType(NothingTextField)).height;

  const devices = [
    (TargetPlatform.iOS, Size(390, 844), NothingDevice.mobile),
    (TargetPlatform.android, Size(844, 390), NothingDevice.mobile),
    (TargetPlatform.iOS, Size(1112, 834), NothingDevice.mobile),
    (TargetPlatform.macOS, Size(1280, 800), NothingDevice.desktop),
    (TargetPlatform.windows, Size(480, 800), NothingDevice.desktop),
  ];
  for (final (platform, size, device) in devices) {
    for (final said in [true, false]) {
      testWidgets('${platform.name} at ${size.width}, '
          '${said ? 'adaptive' : 'not said'}: ${device.name}', (tester) async {
        debugDefaultTargetPlatformOverride = platform;
        window(tester, size);
        await tester.pumpWidget(
          Builder(
            builder: (context) => NothingApp(
              device: said ? NothingDevice.adaptive(context) : null,
              home: const Center(child: field),
            ),
          ),
        );
        expect(high(tester), device == NothingDevice.mobile ? 56 : 44);
        debugDefaultTargetPlatformOverride = null;
      });
    }
  }

  testWidgets('the app, a part, and a density over both', (tester) async {
    Future<double> shown({
      NothingDevice? app,
      NothingDevice? theme,
      NothingDevice? part,
      NothingDensity? density,
    }) async {
      await tester.pumpWidget(
        NothingApp(
          theme: NothingThemeData.light(device: theme, density: density),
          device: app,
          home: Center(
            child: part == null
                ? field
                : NothingTheme(
                    data: NothingThemeData.light(device: part),
                    child: field,
                  ),
          ),
        ),
      );
      return high(tester);
    }

    const desktop = NothingDevice.desktop, mobile = NothingDevice.mobile;
    expect(await shown(theme: desktop), 44);
    expect(await shown(theme: mobile, app: desktop), 44);
    expect(await shown(app: desktop, part: mobile), 56);
    expect(await shown(app: mobile, density: NothingDensity.compact), 44);
  });

  testWidgets('a mouse gets the room of a finger with the mobile one', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    for (final (device, least) in const [
      (NothingDevice.desktop, Size(24, 24)),
      (NothingDevice.mobile, Size(40, 36)),
    ]) {
      late Size targets;
      await tester.pumpWidget(
        NothingApp(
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
