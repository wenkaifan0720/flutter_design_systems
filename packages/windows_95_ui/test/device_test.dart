// The sizes of the components by device: the one that the app runs on, or the one
// that the app, its theme or a part of it names.
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:windows_95_ui/windows_95_ui.dart';

void main() {
  const desktop = Win95Device.desktop, mobile = Win95Device.mobile;
  final button = Win95Button(onPressed: () {}, child: const Text('Save'));

  setUpAll(win95LoadFonts);

  // How high the button is, and how high its letters are.
  (double, double) sizes(WidgetTester tester) => (
    tester.getSize(find.byType(Win95Button)).height,
    tester
        .renderObject<RenderParagraph>(find.text('Save'))
        .text
        .style!
        .fontSize!,
  );

  const small = (23.0, 11.0), large = (40.0, 15.0);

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
        Win95Device? Function(BuildContext context) of,
      ) async {
        await tester.pumpWidget(
          Builder(
            builder: (context) => Win95App(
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
      expect(await shown(Win95Device.adaptive), own);
      expect(await shown((context) => desktop), small);
      expect(await shown((context) => mobile), large);
      debugDefaultTargetPlatformOverride = null;
    });
  }

  testWidgets('the app, the theme and a part', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    Future<(double, double)> shown({
      Win95Device? app,
      Win95Device? inTheme,
      Win95Device? part,
    }) async {
      await tester.pumpWidget(
        Win95App(
          theme: Win95ThemeData(device: inTheme),
          device: app,
          home: Center(
            child: part == null
                ? button
                : Builder(
                    builder: (context) => Win95Theme(
                      data: Win95Theme.of(context).copyWith(device: part),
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
        child: Win95App(home: Center(child: button)),
      ),
    );
    await tester.pumpAndSettle();
    expect(sizes(tester), (24.0, 11.0));
    debugDefaultTargetPlatformOverride = null;
  });
}
