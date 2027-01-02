// The sizes of the components by device: the one that the app runs on, or the one
// that the app, its theme or a part of it names.
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

void main() {
  const desktop = MacOs9Device.desktop, mobile = MacOs9Device.mobile;
  final button = MacOs9Button(onPressed: () {}, child: const Text('Save'));

  setUpAll(macOs9LoadFonts);

  // How high the button is, and how high its letters are.
  (double, double) sizes(WidgetTester tester) => (
    tester.getSize(find.byType(MacOs9Button)).height,
    tester
        .renderObject<RenderParagraph>(find.text('Save'))
        .text
        .style!
        .fontSize!,
  );

  const small = (20.0, 12.0), large = (40.0, 14.0);

  for (final (platform, size, device) in const [
    (TargetPlatform.iOS, Size(390, 844), mobile),
    (TargetPlatform.android, Size(844, 390), mobile),
    (TargetPlatform.iOS, Size(1112, 834), mobile),
    (TargetPlatform.macOS, Size(1280, 800), desktop),
    (TargetPlatform.windows, Size(480, 800), desktop),
  ]) {
    testWidgets('${platform.name} at ${size.width}', (tester) async {
      debugDefaultTargetPlatformOverride = platform;
      tester.view
        ..physicalSize = size
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      Future<(double, double)> shown(
        MacOs9Device? Function(BuildContext context) of,
      ) async {
        await tester.pumpWidget(
          Builder(
            builder: (context) => MacOs9App(
              device: of(context),
              home: Center(child: button),
            ),
          ),
        );
        await tester.pumpAndSettle();
        return sizes(tester);
      }

      final own = device == desktop ? small : large;
      expect(await shown((context) => null), own);
      expect(await shown(MacOs9Device.adaptive), own);
      expect(await shown((context) => desktop), small);
      expect(await shown((context) => mobile), large);
      debugDefaultTargetPlatformOverride = null;
    });
  }

  testWidgets('the app, the theme and a part', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    Future<(double, double)> shown({
      MacOs9Device? app,
      MacOs9Device? inTheme,
      MacOs9Device? part,
    }) async {
      await tester.pumpWidget(
        MacOs9App(
          theme: MacOs9ThemeData(device: inTheme),
          device: app,
          home: Center(
            child: part == null
                ? button
                : Builder(
                    builder: (context) => MacOs9Theme(
                      data: MacOs9Theme.of(context).copyWith(device: part),
                      child: button,
                    ),
                  ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return sizes(tester);
    }

    expect(await shown(inTheme: desktop), small);
    expect(await shown(inTheme: mobile), large);
    expect(await shown(inTheme: mobile, app: desktop), small);
    expect(await shown(app: desktop, part: mobile), large);
    expect(await shown(app: mobile, part: desktop), small);
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('targets of the app do not make a mouse a finger', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    await tester.pumpWidget(
      RawTapTargetScope(
        targets: RawTapTargets.fallback,
        child: MacOs9App(home: Center(child: button)),
      ),
    );
    await tester.pumpAndSettle();
    expect(sizes(tester), (24.0, 12.0));
    debugDefaultTargetPlatformOverride = null;
  });
}
