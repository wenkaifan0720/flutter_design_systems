// The sizes of the components by device: the one that the app runs on, or the one
// that the app, its theme or a part of it names.
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_ui.dart';

void main() {
  const desktop = FrostedDevice.desktop, mobile = FrostedDevice.mobile;
  const field = SizedBox(
    width: 280,
    child: FrostedButton(onPressed: null, child: Text('Save')),
  );

  double high(WidgetTester tester) =>
      tester.getSize(find.byType(FrostedButton)).height;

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
      Future<double> shown(
        FrostedDevice? Function(BuildContext context) of,
      ) async {
        await tester.pumpWidget(
          Builder(
            builder: (context) => FrostedApp(
              device: of(context),
              home: const Center(child: field),
            ),
          ),
        );
        await tester.pumpAndSettle();
        return high(tester);
      }

      final own = device == desktop ? 36 : 44;
      expect(await shown((context) => null), own);
      expect(await shown(FrostedDevice.adaptive), own);
      expect(await shown((context) => mobile), 44);
      debugDefaultTargetPlatformOverride = null;
    });
  }

  testWidgets('the app, the theme and a part', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    final theme = FrostedThemeData.opal();
    Future<double> shown({
      FrostedDevice? app,
      FrostedDevice? inTheme,
      FrostedDevice? part,
      FrostedDensity? density,
    }) async {
      await tester.pumpWidget(
        FrostedApp(
          theme: theme.copyWith(device: inTheme, density: density),
          brightness: Brightness.light,
          device: app,
          home: Center(
            child: part == null
                ? field
                : Builder(
                    builder: (context) => FrostedTheme(
                      data: FrostedTheme.of(context).copyWith(device: part),
                      child: field,
                    ),
                  ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return high(tester);
    }

    expect(await shown(inTheme: desktop), 36);
    expect(await shown(inTheme: mobile), 44);
    expect(await shown(inTheme: mobile, app: desktop), 36);
    expect(await shown(app: desktop, part: mobile), 44);
    expect(await shown(part: mobile), 44);
    // A density is the last word.
    expect(await shown(app: desktop, density: FrostedDensity.standard), 44);
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('a mouse gets the room of a finger with the mobile one', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    late Size targets;
    Future<void> shown(FrostedDevice? device) async {
      await tester.pumpWidget(
        FrostedApp(
          device: device,
          home: Builder(
            builder: (context) {
              targets = RawTapTargets.of(context).sizeOn();
              return const SizedBox();
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    await shown(null);
    final own = targets;
    await shown(desktop);
    expect(targets, own);
    await shown(mobile);
    expect(targets, const Size.square(40));
    debugDefaultTargetPlatformOverride = null;
  });
}
