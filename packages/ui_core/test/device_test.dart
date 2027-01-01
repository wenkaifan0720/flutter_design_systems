// RawDevice.of: the platform says whether it is a desktop, in a browser too, and
// the shorter side of the window parts a phone from a tablet.
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

const _touch = TargetPlatformVariant({
  TargetPlatform.android,
  TargetPlatform.iOS,
  TargetPlatform.fuchsia,
});

/// Sets the window's size and returns the devices a page has been built for.
Future<List<RawDevice>> _pump(WidgetTester tester, Size window) async {
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  tester.view.physicalSize = window;
  final built = <RawDevice>[];
  await tester.pumpWidget(
    Builder(
      builder: (context) {
        built.add(RawDevice.of(context));
        return const SizedBox();
      },
    ),
  );
  return built;
}

void main() {
  testWidgets('a phone is a phone upright and on its side', (tester) async {
    expect(await _pump(tester, const Size(390, 844)), [RawDevice.phone]);
    expect(await _pump(tester, const Size(932, 430)), [RawDevice.phone]);
  }, variant: _touch);

  testWidgets('a tablet is a tablet upright and on its side', (tester) async {
    expect(await _pump(tester, const Size(600, 960)), [RawDevice.tablet]);
    expect(await _pump(tester, const Size(1133, 744)), [RawDevice.tablet]);
  }, variant: _touch);

  // Flutter reports iOS for it, by its touch points.
  testWidgets('an iPad whose browser says that it is a Mac is a tablet', (
    tester,
  ) async {
    expect(defaultTargetPlatform, TargetPlatform.iOS);
    expect(await _pump(tester, const Size(1024, 1366)), [RawDevice.tablet]);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('a desktop is a desktop in a window of any size', (tester) async {
    final built = await _pump(tester, const Size(1440, 900));
    tester.view.physicalSize = const Size(360, 640);
    await tester.pump();
    expect(built, [RawDevice.desktop], reason: 'built once: no size matters');
    expect(await _pump(tester, const Size(360, 640)), [RawDevice.desktop]);
  }, variant: TargetPlatformVariant.desktop());

  testWidgets('a folding phone becomes a tablet as it opens', (tester) async {
    final built = await _pump(tester, const Size(412, 915));
    tester.view.physicalSize = const Size(853, 883);
    await tester.pump();
    expect(built, [RawDevice.phone, RawDevice.tablet]);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets('a frame on a desktop shows the design of a phone', (
    tester,
  ) async {
    late RawDevice page, frame;
    await tester.pumpWidget(
      Builder(
        builder: (context) {
          page = RawDevice.of(context);
          return Center(
            child: SizedBox(
              width: 390,
              height: 560,
              child: MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(size: const Size(390, 560)),
                child: RawPlatformScope(
                  platform: TargetPlatform.iOS,
                  child: Builder(
                    builder: (context) {
                      frame = RawDevice.of(context);
                      return const SizedBox();
                    },
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
    expect((page, frame), (RawDevice.desktop, RawDevice.phone));
  }, variant: TargetPlatformVariant.desktop());
}
