import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/field_node.dart';

import 'scene.dart';

// A button in a field is heard on a Mac, where nothing in a text field's node is passed on: the words are a node beside it there.
void main() {
  SceneBinding.instance;

  Widget overlaid(Widget child) => Overlay(
    initialEntries: [OverlayEntry(builder: (context) => Center(child: child))],
  );

  List<SemanticsNode> all(WidgetTester t) {
    final found = <SemanticsNode>[];
    void visit(SemanticsNode node) {
      if (!node.isMergedIntoParent) found.add(node);
      node.visitChildren((child) {
        visit(child);
        return true;
      });
    }

    visit(
      t.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!,
    );
    return found;
  }

  SemanticsNode field(WidgetTester t) => all(
    t,
  ).singleWhere((node) => node.getSemanticsData().flagsCollection.isTextField);
  SemanticsNode called(WidgetTester t, String name) =>
      all(t).singleWhere((node) => node.getSemanticsData().label == name);

  testWidgets(
    'the eye of a password is beside its words on a Mac, and in the field elsewhere',
    (t) async {
      final seeing = t.ensureSemantics();
      await ready(t);
      await t.pumpWidget(
        stage(overlaid(const GlassPasswordField(semanticLabel: 'Password'))),
      );
      final words = field(t), eye = called(t, 'Show password');
      expect(words.getSemanticsData().label, 'Password');
      if (defaultTargetPlatform == TargetPlatform.macOS) {
        expect(eye.parent, words.parent);
        expect(words.parent!.getSemanticsData().label, isEmpty);
        expect(words.parent!.getSemanticsData().actions, 0);
        expect(
          words.parent!.debugListChildrenInOrder(
            DebugSemanticsDumpOrder.traversalOrder,
          ),
          [words, eye],
        );
      } else {
        expect(eye.parent, words);
      }
      t.semantics.tap(find.semantics.byLabel('Show password'));
      await t.pump();
      expect(called(t, 'Hide password').id, eye.id);
      expect(field(t).id, words.id);
      seeing.dispose();
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.iOS,
      TargetPlatform.macOS,
      TargetPlatform.windows,
    }),
  );

  // ui_core hides a password from VoiceOver as words with a focus; shown, they are a text field again.
  testWidgets('on a Mac the button stays beside words that are no text field', (
    t,
  ) async {
    final seeing = t.ensureSemantics();
    await ready(t);
    final isField = ValueNotifier(false);
    addTearDown(isField.dispose);
    await t.pumpWidget(
      stage(
        overlaid(
          ValueListenableBuilder(
            valueListenable: isField,
            builder: (context, isField, eye) => FieldNode(
              isOwn: true,
              label: 'Password',
              child: Semantics(textField: isField, focused: false, child: eye),
            ),
            child: Semantics(
              container: true,
              button: true,
              label: 'Show password',
              child: const SizedBox.square(dimension: 20),
            ),
          ),
        ),
      ),
    );
    final words = called(t, 'Password'), eye = called(t, 'Show password');
    expect(eye.parent, words.parent);
    isField.value = true;
    await t.pump();
    expect(field(t).id, isNot(words.id));
    expect(field(t).parent, eye.parent);
    expect(called(t, 'Show password').id, eye.id);
    seeing.dispose();
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets(
    'on a Mac a unit is read with the field, and a button that comes is beside it',
    (t) async {
      final seeing = t.ensureSemantics();
      await ready(t);
      late StateSetter told;
      var clears = false;
      await t.pumpWidget(
        stage(
          overlaid(
            StatefulBuilder(
              builder: (context, setState) {
                told = setState;
                return GlassTextField(
                  semanticLabel: 'Weight',
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('kg'),
                      if (clears)
                        Semantics(
                          container: true,
                          button: true,
                          label: 'Clear',
                          onTap: () {},
                          child: const SizedBox.square(dimension: 20),
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      );
      expect(field(t).getSemanticsData().label, 'Weight\nkg');
      told(() => clears = true);
      await t.pump();
      expect(field(t).getSemanticsData().label, 'Weight\nkg');
      expect(called(t, 'Clear').parent, field(t).parent);
      seeing.dispose();
    },
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
  );

  testWidgets(
    'a field that a list cuts off is outlined as far as it shows, on a Mac too',
    (t) async {
      final seeing = t.ensureSemantics();
      await ready(t);
      final place = ScrollController();
      addTearDown(place.dispose);
      await t.pumpWidget(
        stage(
          overlaid(
            SizedBox(
              width: 300,
              height: 200,
              child: ListView(
                controller: place,
                children: const [
                  GlassPasswordField(semanticLabel: 'Password'),
                  SizedBox(height: 400),
                ],
              ),
            ),
          ),
        ),
      );
      final whole = field(t).rect.size;
      place.jumpTo(10);
      await t.pump();
      expect(field(t).rect.size, Size(whole.width, whole.height - 10));
      place.jumpTo(0);
      await t.pump();
      expect(field(t).rect.size, whole);
      seeing.dispose();
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.iOS,
      TargetPlatform.macOS,
    }),
  );

  testWidgets(
    "an app's test finds the field by its name, on a Mac too",
    (t) async {
      final seeing = t.ensureSemantics();
      await ready(t);
      await t.pumpWidget(
        stage(
          overlaid(
            const Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                GlassPasswordField(semanticLabel: 'Password'),
                GlassTextField(semanticLabel: 'Name'),
              ],
            ),
          ),
        ),
      );
      for (final name in ['Password', 'Name']) {
        final found = find.bySemanticsLabel(name);
        expect(found, findsOneWidget);
        expect(
          t.getSemantics(found),
          isSemantics(label: name, isTextField: true),
        );
        expect(
          find.descendant(of: found, matching: find.byType(EditableText)),
          findsOneWidget,
        );
      }
      seeing.dispose();
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.iOS,
      TargetPlatform.macOS,
    }),
  );
}
