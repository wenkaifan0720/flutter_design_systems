// A chosen row's plate is latched in and tinted with the accent: its
// subtitle still reads at 4.5:1 on it, by day and by night, in every effect.
import 'package:flutter_test/flutter_test.dart';
import 'package:streamline_ui/streamline_ui.dart';
import 'package:ui_core_test/ui_core_test.dart';

void main() {
  setUpAll(streamlineLoadFonts);

  for (final (name, effects) in const [
    ('vivid', StreamlineEffects.vivid),
    ('standard', StreamlineEffects.standard),
    ('quiet', StreamlineEffects.quiet),
    ('plain', StreamlineEffects.plain),
  ]) {
    for (final brightness in Brightness.values) {
      testWidgets('a chosen row\'s subtitle reads 4.5:1 / $name, '
          '${brightness.name}', (tester) async {
        await tester.pumpWidget(
          StreamlineApp(
            brightness: brightness,
            effects: effects,
            home: Center(
              child: SizedBox(
                width: 360,
                child: StreamlineListTile(
                  title: const Text('Return'),
                  subtitle: const Text('Sunday 18:05'),
                  selected: true,
                  onTap: () {},
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final report = await tester.runDesignCheck(
          DesignContrastCheck(
            label: 'Streamline chosen row, $name ${brightness.name}',
            failUnder: const DesignContrastLevels(words: 4.5),
            pixelRatio: 2,
          ),
          at: find.byType(StreamlineListTile),
        );
        expect(report, hasNoDesignProblems);
      });
    }
  }
}
