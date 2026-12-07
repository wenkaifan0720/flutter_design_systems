// ignore_for_file: avoid_relative_lib_imports
import 'package:clay_ui/clay_parts.dart';
import 'package:flutter_test/flutter_test.dart';

import '../example/lib/presets/clay_presets.dart';

void main() {
  test(
    'a pill switches at halfway in either direction while finite radii blend',
    () {
      final face = ClaySurfaceDecoration.raised(
        ClayThemeData.clay(Brightness.light).colors,
        radius: 8,
      );
      final pill = face.copyWith(
        radius: double.infinity,
        shape: const StadiumBorder(),
      );
      expect(
        ClaySurfaceDecoration.lerp(face, face.copyWith(radius: 16), .5).radius,
        12,
      );
      for (final (start, end) in [(face, pill), (pill, face)]) {
        expect(
          ClaySurfaceDecoration.lerp(start, end, .49).radius,
          start.radius,
        );
        expect(ClaySurfaceDecoration.lerp(start, end, .5).radius, end.radius);
        expect(ClaySurfaceDecoration.lerp(start, end, .5).shape, end.shape);
      }
    },
  );
  for (final brightness in Brightness.values) {
    testWidgets(
      'every pair of presets switches on a running screen by ${brightness.name}',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final preset = ValueNotifier(clayPresets.first);
        addTearDown(preset.dispose);
        const action = ValueKey('save');
        await tester.pumpWidget(
          ValueListenableBuilder<ClayPreset>(
            valueListenable: preset,
            builder: (context, selected, child) {
              final theme = selected.theme(brightness);
              return ClayApp(
                theme: theme,
                darkTheme: theme,
                brightness: brightness,
                home: child!,
              );
            },
            child: ClayScreen(
              body: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ClayButton.filled(
                      key: action,
                      onPressed: () {},
                      child: const Text('Save'),
                    ),
                    ClayButton(onPressed: () {}, child: const Text('Cancel')),
                    ClayChip(
                      label: const Text('Today'),
                      selected: true,
                      onSelected: (_) {},
                    ),
                    ClayGroup(
                      children: [
                        ClayListTile(title: const Text('Walk'), onTap: () {}),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final mountedKey = tester.element(find.byKey(action));
        Future<void> switchTo(ClayPreset next) async {
          preset.value = next;
          await tester.pump();
          expect(tester.takeException(), isNull, reason: next.name);
          await tester.pump(const Duration(milliseconds: 32));
          expect(tester.takeException(), isNull, reason: next.name);
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: next.name);
          expect(tester.element(find.byKey(action)), same(mountedKey));
        }

        for (final start in clayPresets) {
          for (final end in clayPresets.where((p) => p != start)) {
            await switchTo(start);
            await switchTo(end);
          }
        }
      },
    );
  }
}
