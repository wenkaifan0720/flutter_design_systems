import 'package:flutter_test/flutter_test.dart';
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:fluent2_design_ui/src/fluent2_design/components/tag/tag.dart';

// A chosen tag is the brand fill alone, as a chosen segment is. Its brand
// stroke matched the fill by day and drew a lighter ring round it by night,
// a ring no other chosen part has. An outline tag keeps its stroke.
void main() {
  for (final b in Brightness.values) {
    test('a chosen tag is its fill alone (${b.name})', () {
      final t = Fluent2ThemeData.lapis(b);
      for (final look in [
        Fluent2TagAppearance.filled,
        Fluent2TagAppearance.brand,
      ]) {
        final chosen = Fluent2TagColors.of(
          t,
          look,
          Fluent2Press.rest,
          selected: true,
        );
        expect(chosen.stroke, t.colors.transparentStroke, reason: look.name);
      }
      final outline = Fluent2TagColors.of(
        t,
        Fluent2TagAppearance.outline,
        Fluent2Press.rest,
        selected: true,
      );
      expect(outline.stroke, t.colors.brandStroke1);
    });
  }
}
