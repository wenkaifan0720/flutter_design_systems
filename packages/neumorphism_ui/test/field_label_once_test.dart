// A control in a labelled form field is named once: the field's label and the control's own name, in the same words,
// are heard as one name, not twice (a slider, a switch, a rating).
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';

import 'support.dart' show neumorphicApp;

void main() {
  for (final (kind, control) in <(String, Widget Function())>[
    (
      'slider',
      () => NeumorphicSlider(
        semanticLabel: 'Depth',
        value: .5,
        onChanged: (_) {},
      ),
    ),
    (
      'switch',
      () => Align(
        alignment: AlignmentDirectional.centerStart,
        child: NeumorphicSwitch(
          semanticLabel: 'Depth',
          value: false,
          onChanged: (_) {},
        ),
      ),
    ),
    (
      'rating',
      () =>
          NeumorphicRating(semanticLabel: 'Depth', value: 3, onChanged: (_) {}),
    ),
  ]) {
    testWidgets(
      'a labelled $kind that names itself in the label is heard once',
      (t) async {
        final handle = t.ensureSemantics();
        await t.pumpWidget(
          neumorphicApp(
            Padding(
              padding: const EdgeInsets.all(20),
              child: NeumorphicFormField(
                labelText: 'Depth',
                helperText: 'How far the parts stand out',
                child: control(),
              ),
            ),
          ),
        );
        // The node the platform sees: the field's, the control merged into it.
        final heard = <String>[];
        void walk(SemanticsNode node) {
          final data = node.getSemanticsData();
          if (data.hint.contains('How far the parts stand out')) {
            heard.add(data.label);
          }
          if (!node.mergeAllDescendantsIntoThisNode) {
            node.visitChildren((child) {
              walk(child);
              return true;
            });
          }
        }

        walk(t.getSemantics(find.byType(NeumorphicFormField)));
        expect(heard, ['Depth']);
        handle.dispose();
      },
    );
  }
}
