import 'package:flutter_test/flutter_test.dart';
import 'package:sketch_ui/sketch_ui.dart';
import 'package:sketch_ui/src/sketch/parts/choice_faces.dart';

// In one group a switch row's switch ends where another row's trailing
// control does: the switch row's end side was 12 to a row's 16.
void main() {
  for (final direction in TextDirection.values) {
    testWidgets(
      'switch and trailing control share an end (${direction.name})',
      (t) async {
        const mark = Key('mark');
        await t.pumpWidget(
          SketchApp(
            home: Directionality(
              textDirection: direction,
              child: Center(
                child: SizedBox(
                  width: 358,
                  child: SketchListGroup(
                    children: [
                      SketchListTile(
                        title: const Text('Done'),
                        trailing: const SizedBox(
                          key: mark,
                          width: 22,
                          height: 22,
                        ),
                        onTap: () {},
                      ),
                      SketchSwitchListTile(
                        title: const Text('Reminder'),
                        value: true,
                        onChanged: (_) {},
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
        final control = t.getRect(find.byKey(mark));
        final knob = t.getRect(find.byType(SketchSwitchIndicator));
        if (direction == TextDirection.ltr) {
          expect(knob.right, control.right);
        } else {
          expect(knob.left, control.left);
        }
      },
    );
  }
}
