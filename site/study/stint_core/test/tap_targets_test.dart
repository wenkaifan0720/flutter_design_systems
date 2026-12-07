import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';
import 'package:ui_core/ui_core.dart' show RawTapTargetScope, RawTapTargets;

void main() {
  RawTapTargets? inside;

  Widget app(RawTapTargets look, StintSettings settings) => RawTapTargetScope(
    targets: look,
    child: StintTapTargets(
      settings: settings,
      child: Builder(
        builder: (context) {
          inside = RawTapTargets.of(context);
          return const SizedBox();
        },
      ),
    ),
  );

  testWidgets(
    'hands the look\'s floors over and raises a touch floor under 40',
    (tester) async {
      const fluent = RawTapTargets(
        touch: Size.square(24),
        pointer: Size.square(24),
      );
      final settings = StintSettings(const StintLaunch());
      addTearDown(settings.dispose);
      await tester.pumpWidget(app(fluent, settings));
      await tester.pump();
      expect(settings.lookTargets, fluent);
      expect(inside, fluent);
      expect(settings.raisesTargets, isFalse);

      settings.largerTargets = true;
      await tester.pump();
      expect(inside!.touch, largerTouchFloor);
      expect(inside!.pointer, const Size.square(24));
      expect(settings.raisesTargets, isTrue);
      expect(settings.targets.touch, largerTouchFloor);

      settings.largerTargets = false;
      await tester.pump();
      expect(inside, fluent);
    },
  );

  testWidgets('keeps the app\'s state while the floor is raised and lowered', (
    tester,
  ) async {
    const fluent = RawTapTargets(
      touch: Size.square(24),
      pointer: Size.square(24),
    );
    final settings = StintSettings(const StintLaunch());
    addTearDown(settings.dispose);
    final states = <State>{};
    await tester.pumpWidget(
      RawTapTargetScope(
        targets: fluent,
        child: StintTapTargets(settings: settings, child: _Probe(states.add)),
      ),
    );
    for (final on in [true, false, true]) {
      settings.largerTargets = on;
      await tester.pump();
    }
    expect(states, hasLength(1));
  });

  testWidgets('keeps a touch floor at 40 or above', (tester) async {
    const compose = RawTapTargets(
      touch: Size.square(48),
      pointer: Size.square(48),
    );
    final settings = StintSettings(const StintLaunch())..largerTargets = true;
    addTearDown(settings.dispose);
    await tester.pumpWidget(app(compose, settings));
    await tester.pump();
    expect(inside, compose);
    expect(settings.raisesTargets, isFalse);
    expect(settings.targets, compose);
  });
}

class _Probe extends StatefulWidget {
  const _Probe(this.created);

  final void Function(State) created;

  @override
  State<_Probe> createState() => _ProbeState();
}

class _ProbeState extends State<_Probe> {
  @override
  void initState() {
    super.initState();
    widget.created(this);
  }

  @override
  Widget build(BuildContext context) => const SizedBox();
}
