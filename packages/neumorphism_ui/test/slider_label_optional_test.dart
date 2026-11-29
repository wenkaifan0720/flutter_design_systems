// Inside a labelled form field a slider needs no name of its own: the field's label is its name.
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';

import 'support.dart' show neumorphicApp;

void main() {
  testWidgets("a slider in a labelled field takes the field's label", (
    t,
  ) async {
    final handle = t.ensureSemantics();
    await t.pumpWidget(
      neumorphicApp(
        Padding(
          padding: const EdgeInsets.all(20),
          child: NeumorphicFormField(
            labelText: 'Depth',
            required: true,
            child: NeumorphicSlider(value: .5, onChanged: (_) {}),
          ),
        ),
      ),
    );
    final slider = find.byWidgetPredicate(
      (w) => w is Semantics && w.properties.slider == true,
    );
    final data = t.getSemantics(slider.first).getSemanticsData();
    expect(data.label, startsWith('Depth'));
    expect(data.label.split('Depth'), hasLength(2));
    expect(data.flagsCollection.isSlider, isTrue);
    handle.dispose();
  });
}
