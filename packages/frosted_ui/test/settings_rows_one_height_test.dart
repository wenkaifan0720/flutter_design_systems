// Rows of a settings group stand at one height: a switch row as tall as a
// value row beside it, under a finger and under a pointer. The switch's
// target reaches into the room above and below the words instead of growing
// the row.
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_ui.dart';
import 'package:ui_core/ui_core.dart';

void main() {
  for (final input in RawInput.values) {
    testWidgets('one height in a group (${input.name})', (tester) async {
      tester.view.physicalSize = const Size(390, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        FrostedApp(
          debugShowCheckedModeBanner: false,
          home: Builder(
            builder: (context) {
              final kit = RawTapTargets.of(context);
              return RawTapTargetScope(
                targets: RawTapTargets(
                  touch: kit.touch,
                  pointer: kit.pointer,
                  input: input,
                ),
                child: Align(
                  alignment: Alignment.topCenter,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: FrostedSettingsGroup(
                      children: [
                        FrostedSwitchRow(
                          label: const Text('Done'),
                          value: false,
                          onChanged: (_) {},
                        ),
                        FrostedSwitchRow(
                          label: const Text('Reminder'),
                          value: true,
                          onChanged: (_) {},
                        ),
                        FrostedValueRow(
                          title: const Text('Reminder time'),
                          value: const Text('09:30'),
                          onPressed: () {},
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      final heights = [
        for (final f in [
          find.byType(FrostedSwitchRow).first,
          find.byType(FrostedSwitchRow).last,
          find.byType(FrostedValueRow),
        ])
          tester.getSize(f).height,
      ];
      expect(heights.toSet(), hasLength(1), reason: '$heights');
    });
  }
}
