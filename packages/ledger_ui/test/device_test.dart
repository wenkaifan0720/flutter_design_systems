// The sizes of the components by device: the one that the app runs on, or the one
// that the app, its theme or a part of it names.
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_ui.dart';

void main() {
  const desktop = LedgerDevice.desktop, mobile = LedgerDevice.mobile;
  const field = SizedBox(width: 280, child: LedgerTextField());

  double high(WidgetTester tester) =>
      tester.getSize(find.byType(LedgerTextField)).height;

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
        LedgerDevice? Function(BuildContext context) of,
      ) async {
        await tester.pumpWidget(
          Builder(
            builder: (context) => LedgerApp(
              currency: 'EUR',
              device: of(context),
              home: const Center(child: field),
            ),
          ),
        );
        await tester.pumpAndSettle();
        return high(tester);
      }

      final own = device == desktop ? 40 : 48;
      expect(await shown((context) => null), own);
      expect(await shown(LedgerDevice.adaptive), own);
      expect(await shown((context) => mobile), 48);
      debugDefaultTargetPlatformOverride = null;
    });
  }

  testWidgets('the app, the theme and a part', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    final theme = LedgerThemeData.light();
    Future<double> shown({
      LedgerDevice? app,
      LedgerDevice? inTheme,
      LedgerDevice? part,
      LedgerDensity? density,
    }) async {
      await tester.pumpWidget(
        LedgerApp(
          currency: 'EUR',
          theme: theme.copyWith(device: inTheme, density: density),
          brightness: Brightness.light,
          device: app,
          home: Center(
            child: part == null
                ? field
                : Builder(
                    builder: (context) => LedgerTheme(
                      data: LedgerTheme.of(context).copyWith(device: part),
                      child: field,
                    ),
                  ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return high(tester);
    }

    expect(await shown(inTheme: desktop), 40);
    expect(await shown(inTheme: mobile), 48);
    expect(await shown(inTheme: mobile, app: desktop), 40);
    expect(await shown(app: desktop, part: mobile), 48);
    expect(await shown(part: mobile), 48);
    // A density is the last word.
    expect(await shown(app: desktop, density: LedgerDensity.standard), 48);
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('a mouse gets the room of a finger with the mobile one', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    late Size targets;
    Future<void> shown(LedgerDevice? device) async {
      await tester.pumpWidget(
        LedgerApp(
          currency: 'EUR',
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
