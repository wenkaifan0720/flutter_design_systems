// The size of the components: by the device that the app names, or else by the
// one that it runs on.
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_test/flutter_test.dart';
import 'package:spectrum_ui/spectrum_ui.dart';

void main() {
  void window(WidgetTester tester, Size size) {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  const button = SpectrumButton(onPressed: null, child: Text('Book'));

  double words(WidgetTester tester) => tester
      .renderObject<RenderParagraph>(find.text('Book'))
      .text
      .style!
      .fontSize!;

  const devices = [
    (TargetPlatform.iOS, Size(390, 844), SpectrumDevice.mobile),
    (TargetPlatform.android, Size(844, 390), SpectrumDevice.mobile),
    (TargetPlatform.iOS, Size(834, 1112), SpectrumDevice.mobile),
    (TargetPlatform.macOS, Size(1280, 800), SpectrumDevice.desktop),
    (TargetPlatform.windows, Size(480, 800), SpectrumDevice.desktop),
  ];
  for (final (platform, size, device) in devices) {
    for (final said in [true, false]) {
      testWidgets('${platform.name} at ${size.width}, '
          '${said ? 'adaptive' : 'not said'}: ${device.name}', (tester) async {
        debugDefaultTargetPlatformOverride = platform;
        window(tester, size);
        await tester.pumpWidget(
          Builder(
            builder: (context) => MediaQuery.fromView(
              view: View.of(context),
              child: Builder(
                builder: (context) => SpectrumApp(
                  device: said ? SpectrumDevice.adaptive(context) : null,
                  home: const Center(child: button),
                ),
              ),
            ),
          ),
        );
        expect(
          SpectrumTheme.of(tester.element(find.byType(SpectrumButton))).device,
          device,
        );
        expect(words(tester), device == SpectrumDevice.mobile ? 17 : 14);
        debugDefaultTargetPlatformOverride = null;
      });
    }
  }

  testWidgets('the app says it for its theme, and a part for itself', (
    tester,
  ) async {
    await tester.pumpWidget(
      SpectrumApp(
        theme: SpectrumThemeData.light(device: SpectrumDevice.mobile),
        device: SpectrumDevice.desktop,
        home: const Center(child: button),
      ),
    );
    expect(words(tester), 14);
    await tester.pumpWidget(
      SpectrumApp(
        device: SpectrumDevice.desktop,
        home: Center(
          child: SpectrumTheme(
            data: SpectrumThemeData.light(device: SpectrumDevice.mobile),
            child: button,
          ),
        ),
      ),
    );
    expect(words(tester), 17);
  });

  test('the old name says the same', () {
    // ignore: deprecated_member_use_from_same_package
    final old = SpectrumThemeData.light(scale: SpectrumScale.large);
    expect(old.device, SpectrumDevice.mobile);
    expect(old, SpectrumThemeData.light(device: SpectrumDevice.mobile));
    // ignore: deprecated_member_use_from_same_package
    expect(old.scale, SpectrumScale.large);
    expect(
      // ignore: deprecated_member_use_from_same_package
      old.copyWith(scale: SpectrumScale.medium).device,
      SpectrumDevice.desktop,
    );
    expect(SpectrumThemeData.light().device, isNull);
  });
}
