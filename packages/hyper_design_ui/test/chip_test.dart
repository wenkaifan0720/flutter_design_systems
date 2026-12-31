// A chip that does something when pressed, and one that can be removed.
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hyper_design_ui/hyper_design_ui.dart';

void main() {
  for (final direction in TextDirection.values) {
    testWidgets('press it or remove it, ${direction.name}', (t) async {
      final semantics = t.ensureSemantics();
      var shared = 0, removed = 0;
      await t.pumpWidget(
        HyperApp(
          debugShowCheckedModeBanner: false,
          home: Directionality(
            textDirection: direction,
            child: Wrap(
              spacing: 8,
              children: [
                HyperChip(
                  label: const Text('Share'),
                  onPressed: () => shared++,
                ),
                HyperChip(
                  label: const Text('Design'),
                  onPressed: () => shared += 10,
                  onDeleted: () => removed++,
                ),
                HyperChip(
                  label: const Text('Lisbon'),
                  onDeleted: () => removed++,
                ),
                HyperChip(
                  label: const Text('Paused'),
                  enabled: false,
                  onDeleted: () => removed++,
                ),
              ],
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      Finder chip(String name) => find.widgetWithText(HyperChip, name);
      expect(t.getSize(chip('Design')).height, t.getSize(chip('Share')).height);

      await t.tap(find.text('Share'));
      expect((shared, removed), (1, 0));
      await t.tap(find.text('Design'));
      expect((shared, removed), (11, 0));

      // Its button is at the end.
      final box = t.getRect(chip('Design'));
      final end = direction == TextDirection.ltr
          ? box.centerRight - const Offset(16, 0)
          : box.centerLeft + const Offset(16, 0);
      await t.tapAt(end);
      expect((shared, removed), (11, 1));

      final heard = t.getSemantics(find.bySemanticsLabel('Delete Lisbon'));
      expect(heard, isSemantics(isButton: true, isEnabled: true));
      t.binding.renderViews.first.owner!.semanticsOwner!.performAction(
        heard.id,
        SemanticsAction.tap,
      );
      expect((shared, removed), (11, 2));
      expect(
        t.getSemantics(find.bySemanticsLabel('Delete Paused')),
        isSemantics(isButton: true, isEnabled: false),
      );
      semantics.dispose();
    });
  }

  testWidgets('without the space of a remove button it is as before', (
    t,
  ) async {
    await t.pumpWidget(
      const HyperApp(
        debugShowCheckedModeBanner: false,
        home: Center(child: HyperChip(label: Text('Lisbon'))),
      ),
    );
    final chip = t.getRect(find.byType(HyperChip));
    final label = t.getRect(find.text('Lisbon'));
    expect(chip.center.dx, moreOrLessEquals(label.center.dx, epsilon: 0.1));
  });
}
