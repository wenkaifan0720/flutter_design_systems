// The sizes of the components by device: as large as for a finger on every device,
// unless the app, its theme or a part of it names another.
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:comic_ui/comic_ui.dart';

void main() {
  const desktop = ComicDevice.desktop, mobile = ComicDevice.mobile;
  const field = SizedBox(width: 280, child: ComicTextField());
  final low = closeTo(40, .1), tall = closeTo(48, .1);

  double high(WidgetTester tester) =>
      tester.getSize(find.byType(ComicTextField)).height;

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
        ComicDevice? Function(BuildContext context) of,
      ) async {
        await tester.pumpWidget(
          Builder(
            builder: (context) => ComicApp(
              device: of(context),
              home: const Center(child: field),
            ),
          ),
        );
        await tester.pumpAndSettle();
        return high(tester);
      }

      expect(await shown((context) => null), tall);
      expect(await shown(ComicDevice.adaptive), device == desktop ? low : tall);
      expect(await shown((context) => mobile), tall);
      debugDefaultTargetPlatformOverride = null;
    });
  }

  testWidgets('the app, the theme and a part', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    final theme = ComicThemeData.offset();
    Future<double> shown({
      ComicDevice? app,
      ComicDevice? inTheme,
      ComicDevice? part,
      ComicDensity? density,
    }) async {
      await tester.pumpWidget(
        ComicApp(
          theme: theme.copyWith(device: inTheme, density: density),
          brightness: Brightness.light,
          device: app,
          home: Center(
            child: part == null
                ? field
                : Builder(
                    builder: (context) => ComicTheme(
                      data: ComicTheme.of(context).copyWith(device: part),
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
    expect(await shown(app: desktop, density: ComicDensity.standard), tall);
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('a mouse gets the room of a finger with the mobile one', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    late Size targets;
    Future<void> shown(ComicDevice? device) async {
      await tester.pumpWidget(
        ComicApp(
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

  // Its tags stand over the line that one types in.
  testWidgets('the line under the tags is no higher than a field', (
    tester,
  ) async {
    Future<double> high(List<String> tags) async {
      await tester.pumpWidget(
        ComicApp(
          device: desktop,
          home: Center(
            child: SizedBox(
              width: 320,
              child: ComicMultiSelect<String>(
                values: tags,
                options: const ['Work', 'Home'],
                onChanged: (_) {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return tester.getSize(find.byType(ComicMultiSelect<String>)).height;
    }

    final alone = await high(const []);
    final tag = (await high(const ['Work'])) - alone;
    // The room over the tag, and the tag.
    expect(tag, closeTo(10.5 + 32, .1));
  });
}
