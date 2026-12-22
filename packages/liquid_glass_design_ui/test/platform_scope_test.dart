import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:ui_core/ui_core.dart';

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
        // iOS's indicator: 3 points wide, 3 from the side, black at 35 %; not the desktop's 6-point bar, and no finger takes it.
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
}
