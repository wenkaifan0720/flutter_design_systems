// Frosted's small controls stand in their touch targets, as Material pads
// its own (ui_core's RawTapTargetPadding): a 40 bell, a 24 check and a 44 × 26
// switch each lay out at the finger's floor (40; the switch's track is wider,
// 44), the face at its own size in the middle, so the box a screen reader outlines, the area a tap reaches and
// the layout are one; a press in the margin reaches the control, and
// ui_core's tap check and Flutter's tap-target guidelines both pass.
import 'package:flutter/semantics.dart' show SemanticsNode;
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart' show RawTagInput;
import 'package:ui_core_test/ui_core_test.dart';
import 'package:frosted_ui/frosted_ui.dart';

import 'touch_floor.dart';

void main() {
  testWidgets('the bell, a check and a switch stand in their touch targets, '
      'their faces at their own size', (t) async {
    final semantics = t.ensureSemantics();
    t.view.physicalSize = const Size(390, 844);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    var rung = 0;
    final checks = <bool?>[];
    await t.pumpWidget(
      FrostedApp(
        debugShowCheckedModeBanner: false,
        brightness: Brightness.light,
        home: Center(
          key: const Key('page'),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              FrostedBell(unread: 1, onPressed: () => rung++),
              FrostedCheckbox(
                value: false,
                semanticLabel: 'Stretch',
                onChanged: checks.add,
              ),
              FrostedSwitch(
                value: false,
                semanticLabel: 'Alerts',
                onChanged: (_) {},
              ),
            ],
          ),
        ),
      ),
    );
    expect(t.takeException(), isNull);
    final target = Size.square(FrostedThemeData.defaultTapTargets.touch.height);
    // The bell stands at the medium control height (44), over the floor.
    expect(
      t.getSize(find.byType(FrostedBell)),
      Size.square(FrostedControlHeights.look.medium),
    );
    expect(t.getSize(find.byType(FrostedCheckbox)), target);
    // The track is wider than the floor: it keeps its 44.
    expect(t.getSize(find.byType(FrostedSwitch)), Size(44, target.height));
    await expectLater(t, meetsGuideline(touchFloorGuideline));
    await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
    final report = const DesignTapTargetCheck(label: 'Frosted')
        .check(t.element(find.byKey(const Key('page'))));
    expect(report.problems, isEmpty);
    // Edge to edge, a press 2 inside a target's edge reaches that control
    // and never the one beside it.
    final bell = t.getRect(find.byType(FrostedBell));
    await t.tapAt(bell.centerRight - const Offset(2, 0));
    await t.pump();
    expect(rung, 1);
    expect(checks, isEmpty);
    final check = t.getRect(find.byType(FrostedCheckbox));
    await t.tapAt(check.centerLeft + const Offset(2, 0));
    await t.pump();
    expect(checks, [true]);
    expect(rung, 1);
    semantics.dispose();
  });
  // ui_core reads the field's words on a tag input's entry, on one node as
  // high as its line, down to the field's edge, and the entry names nothing
  // itself, so the field's name is read once.
  testWidgets("a multi-select's entry under its tags is one node a touch "
      "target tall, down to the field's edge, its field named once", (t) async {
    final semantics = t.ensureSemantics();
    t.view.physicalSize = const Size(390, 844);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      FrostedApp(
        debugShowCheckedModeBanner: false,
        brightness: Brightness.light,
        home: Align(
          alignment: Alignment.topCenter,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: FrostedMultiSelect<String>(
              labelText: 'Tags',
              options: const ['Design', 'Research', 'Review'],
              values: const ['Design', 'Review'],
              onChanged: (_) {},
            ),
          ),
        ),
      ),
    );
    expect(t.takeException(), isNull);
    final entry = t.getSemantics(find.byType(EditableText));
    expect(entry.getSemanticsData().label, 'Tags');
    expect(
      entry.rect.height,
      greaterThanOrEqualTo(FrostedThemeData.defaultTapTargets.touch.height),
    );
    var bottom = entry.rect.bottomLeft;
    for (SemanticsNode? at = entry; at != null; at = at.parent) {
      if (at.transform case final to?) {
        bottom = MatrixUtils.transformPoint(to, bottom);
      }
    }
    expect(bottom.dy, t.getRect(find.byType(RawTagInput<String>)).bottom);
    await expectLater(t, meetsGuideline(touchFloorGuideline));
    semantics.dispose();
  });
}
