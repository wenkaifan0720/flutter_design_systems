// The sizes of the components by device: as large as for a finger on every device,
// unless the app, its theme or a part of it names another.
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:streamline_ui/streamline_ui.dart';

void main() {
  const desktop = StreamlineDevice.desktop, mobile = StreamlineDevice.mobile;
  const field = SizedBox(width: 280, child: StreamlineTextField());
  final low = closeTo(42, .1), tall = closeTo(50, .1);

  double high(WidgetTester tester) =>
      tester.getSize(find.byType(StreamlineTextField)).height;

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
        StreamlineDevice? Function(BuildContext context) of,
      ) async {
        await tester.pumpWidget(
          Builder(
            builder: (context) => StreamlineApp(
              device: of(context),
              home: const Center(child: field),
            ),
          ),
        );
        await tester.pumpAndSettle();
        return high(tester);
      }

      expect(await shown((context) => null), tall);
      expect(
        await shown(StreamlineDevice.adaptive),
        device == desktop ? low : tall,
      );
      expect(await shown((context) => mobile), tall);
      debugDefaultTargetPlatformOverride = null;
    });
  }

  testWidgets('the app, the theme and a part', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    final theme = StreamlineThemeData.light();
    Future<double> shown({
      StreamlineDevice? app,
      StreamlineDevice? inTheme,
      StreamlineDevice? part,
      StreamlineDensity? density,
    }) async {
      await tester.pumpWidget(
        StreamlineApp(
          theme: theme.copyWith(device: inTheme, density: density),
          brightness: Brightness.light,
          device: app,
          home: Center(
            child: part == null
                ? field
                : Builder(
                    builder: (context) => StreamlineTheme(
                      data: StreamlineTheme.of(context).copyWith(device: part),
                      child: field,
                    ),
                  ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return high(tester);
    }

    expect(await shown(inTheme: desktop), low);
    expect(await shown(inTheme: mobile), tall);
    expect(await shown(inTheme: mobile, app: desktop), low);
    expect(await shown(app: desktop, part: mobile), tall);
    expect(await shown(part: desktop), low);
    // A density is the last word.
    expect(
      await shown(app: desktop, density: StreamlineDensity.standard),
      tall,
    );
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('a mouse gets the room of a finger with the mobile one', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    late Size targets;
    Future<void> shown(StreamlineDevice? device) async {
      await tester.pumpWidget(
        StreamlineApp(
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
    expect(targets, const Size.square(36));
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('a field is as high with a tag as without', (tester) async {
    for (final device in StreamlineDevice.values) {
      Future<double> high(List<String> tags) async {
        await tester.pumpWidget(
          StreamlineApp(
            device: device,
            home: Center(
              child: SizedBox(
                width: 320,
                child: StreamlineTagInput<String>(
                  values: tags,
                  options: const ['Work', 'Home'],
                  onChanged: (_) {},
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        return tester.getSize(find.byType(StreamlineTagInput<String>)).height;
      }

      expect(
        await high(const ['Work']),
        closeTo(await high(const []), .1),
        reason: device.name,
      );
    }
  });
}
