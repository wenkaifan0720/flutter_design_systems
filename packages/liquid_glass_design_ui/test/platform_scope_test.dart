import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

// A phone's look in a desktop's browser: the platform in force is the scope's, not the device's.
void main() {
  for (final device in [TargetPlatform.macOS, TargetPlatform.windows]) {
    testWidgets(
      'on ${device.name}, under an iOS scope, a glass app scrolls as on iOS, with its indicator and no desktop bar',
      (t) async {
        debugDefaultTargetPlatformOverride = device;
        late ScrollBehavior behavior;
        late BuildContext at;
        await t.pumpWidget(
          RawPlatformScope(
            platform: TargetPlatform.iOS,
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: ScrollConfiguration(
                behavior: const GlassScrollBehavior(),
                child: Builder(
                  builder: (context) {
                    behavior = ScrollConfiguration.of(context);
                    at = context;
                    return const SizedBox();
                  },
                ),
              ),
            ),
          ),
        );
        expect(behavior.getPlatform(at), TargetPlatform.iOS);
        expect(
          behavior.getScrollPhysics(at),
          isA<GlassBouncingScrollPhysics>(),
        );
        const child = SizedBox();
        final details = ScrollableDetails.vertical(
          controller: ScrollController(),
        );
        // iOS's indicator: 3 points wide, 3 from the side, black at 35 %; not the desktop's 6-point bar. Only a finger that rests on it takes it (indicator_test).
        final bar = behavior.buildScrollbar(at, child, details);
        expect(bar, isA<RawScrollbar>());
        bar as RawScrollbar;
        expect(
          (
            bar.thickness,
            bar.crossAxisMargin,
            bar.mainAxisMargin,
            bar.interactive,
          ),
          (3, 3, 3, false),
        );
        expect(bar.thumbColor, const Color(0x59000000));
        debugDefaultTargetPlatformOverride = null;
      },
    );
  }

  testWidgets(
    'with no scope the device decides: a Mac scrolls with its thin bar',
    (t) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      late Widget built;
      await t.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Builder(
            builder: (context) {
              built = const GlassScrollBehavior().buildScrollbar(
                context,
                const SizedBox(),
                ScrollableDetails.vertical(controller: ScrollController()),
              );
              return const SizedBox();
            },
          ),
        ),
      );
      expect(built, isA<RawScrollbar>());
      debugDefaultTargetPlatformOverride = null;
    },
  );

  testWidgets(
    "under an iOS scope with a Mac's design, a mouse drags the bar as on a Mac",
    (t) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      final controller = ScrollController();
      addTearDown(controller.dispose);
      await t.pumpWidget(
        RawPlatformScope(
          platform: TargetPlatform.iOS,
          child: GlassApp(
            device: GlassDevice.desktop,
            home: ListView.builder(
              controller: controller,
              itemCount: 100,
              itemExtent: 40,
              itemBuilder: (context, i) => Text('$i'),
            ),
          ),
        ),
      );
      controller.jumpTo(400);
      await t.pump();
      await t.pump(const Duration(milliseconds: 300));
      final page = t.getRect(find.byType(ListView));
      // On the bar, whose top is a tenth of the way down.
      final mouse = await t.startGesture(
        page.topRight + Offset(-3, page.height * .1 + 12),
        kind: PointerDeviceKind.mouse,
      );
      await t.pump();
      for (var i = 0; i < 10; i++) {
        await mouse.moveBy(const Offset(0, 10));
        await t.pump(const Duration(milliseconds: 16));
      }
      await mouse.up();
      await t.pumpAndSettle();
      // The list goes as far as the bar, each by its own length.
      expect(controller.offset, closeTo(400 + 100 / page.height * 4000, 40));
      debugDefaultTargetPlatformOverride = null;
    },
  );
}
