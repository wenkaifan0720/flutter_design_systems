// What the system's settings ask for and Flutter doesn't tell: who reads them
// is built again when they change, and Windows' switch for animations counts as
// the user's Reduce Motion.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/src/internal/route_spring.dart' show motionModeNow;
import 'package:ui_core/ui_core.dart';

void main() {
  tearDown(() => RawSystemSettings.debugOverride = null);

  testWidgets("with Windows' animations off, motion is reduced, and who asks "
      'hears each change once', (tester) async {
    final heard = <bool>[], built = <bool>[];
    late BuildContext page;
    await tester.pumpWidget(
      _Told(
        told: (context) => heard.add(rawReduceMotionOf(context)),
        child: Builder(
          builder: (context) {
            page = context;
            built.add(RawMotionPolicy.of(context).reduceMotion);
            return const SizedBox();
          },
        ),
      ),
    );
    expect([heard, built], everyElement([false]));
    for (final off in [true, false]) {
      heard.clear();
      built.clear();
      RawSystemSettings.debugOverride = RawSystemSettings(reduceMotion: off);
      // Nothing else asks for a frame.
      await tester.pump();
      expect([heard, built], everyElement([off]));
      // A dialog and a sheet ask as they open, without hearing of a change.
      expect(
        motionModeNow(page),
        off ? RawMotionMode.reduced : RawMotionMode.full,
      );
      expect(tester.binding.hasScheduledFrame, isFalse);
    }
  });

  testWidgets("an app can't give back the motion, and its own off stays", (
    tester,
  ) async {
    RawSystemSettings.debugOverride = const RawSystemSettings(
      reduceMotion: true,
    );
    for (final (app, mode) in [
      (RawMotionMode.full, RawMotionMode.reduced),
      (RawMotionMode.off, RawMotionMode.off),
    ]) {
      late RawMotionMode found;
      await tester.pumpWidget(
        RawMotionScope(
          mode: app,
          child: Builder(
            builder: (context) {
              found = RawMotionScope.of(context);
              return const SizedBox();
            },
          ),
        ),
      );
      expect(found, mode);
    }
  });

  testWidgets('who reads the settings is built again when one changes', (
    tester,
  ) async {
    final built = <RawSystemSettings>[], heard = <RawSystemSettings>[];
    void hear() => heard.add(RawSystemSettings.listenable.value);
    RawSystemSettings.listenable.addListener(hear);
    addTearDown(() => RawSystemSettings.listenable.removeListener(hear));
    await tester.pumpWidget(
      Builder(
        builder: (context) {
          built.add(RawSystemSettings.of(context));
          return const SizedBox();
        },
      ),
    );
    const solid = RawSystemSettings(reduceTransparency: true),
        strong = RawSystemSettings(
          reduceTransparency: true,
          highContrast: true,
        );
    for (final settings in [solid, solid, strong]) {
      RawSystemSettings.debugOverride = settings;
      await tester.pump();
    }
    expect(built, [const RawSystemSettings(), solid, strong]);
    expect(heard, [solid, strong]);
    // They are the test's until it gives them back, also when the app returns.
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pump();
    expect(built, hasLength(3));
    RawSystemSettings.debugOverride = null;
    await tester.pump();
    expect(built.last, const RawSystemSettings());
  });

  testWidgets('a test reads nothing of the machine it runs on', (tester) async {
    expect(RawSystemSettings.listenable.value, const RawSystemSettings());
  }, variant: TargetPlatformVariant.all());
}

// Tells of each change of what its [told] reads.
class _Told extends StatefulWidget {
  const _Told({required this.told, required this.child});

  final void Function(BuildContext context) told;
  final Widget child;

  @override
  State<_Told> createState() => _ToldState();
}

class _ToldState extends State<_Told> {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    widget.told(context);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
