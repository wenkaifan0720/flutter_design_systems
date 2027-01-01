// A button in a field is heard on a Mac, where nothing in a text field's node is
// passed on: the text entry stands beside it there.
import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

// A field called "Title" whose "Clear" button is there while it has words.
class _Field extends StatefulWidget {
  const _Field({this.always = false});

  final bool always;

  @override
  State<_Field> createState() => _FieldState();
}

class _FieldState extends State<_Field> {
  final _words = TextEditingController();

  @override
  void dispose() {
    _words.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RawInputDecorator(
    labelText: 'Title',
    builder: (context, parts) => parts.control,
    child: RawTextField(
      controller: _words,
      builder: (context, details) => Row(
        children: [
          Expanded(child: details.editableText),
          if (widget.always || !details.isEmpty)
            RawButton(
              semanticLabel: 'Clear',
              onPressed: _words.clear,
              builder: (context, states, _) =>
                  const SizedBox.square(dimension: 24),
            ),
        ],
      ),
    ),
  );
}

List<SemanticsNode> _all(WidgetTester tester) {
  final found = <SemanticsNode>[];
  void visit(SemanticsNode node) {
    if (!node.isMergedIntoParent) found.add(node);
    node.visitChildren((child) {
      visit(child);
      return true;
    });
  }

  visit(
    tester.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!,
  );
  return found;
}

SemanticsNode _entry(WidgetTester tester) => _all(tester)
    .singleWhere((node) => node.getSemanticsData().flagsCollection.isTextField);

SemanticsNode _clear(WidgetTester tester) =>
    _all(tester)
        .singleWhere((node) => node.getSemanticsData().label == 'Clear');

bool _isIn(SemanticsNode node, SemanticsNode other) {
  for (var up = node.parent; up != null; up = up.parent) {
    if (up == other) return true;
  }
  return false;
}

void main() {
  testWidgets(
    'the button is beside the text entry on a Mac, and in it elsewhere',
    (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(harness(const _Field(always: true)));
      final entry = _entry(tester);
      final clear = _clear(tester);
      expect(entry.getSemanticsData().label, 'Title');
      if (defaultTargetPlatform == TargetPlatform.macOS) {
        expect(_isIn(clear, entry), isFalse);
        final group = entry.parent!;
        expect(group, clear.parent);
        // The group has nothing to say, so VoiceOver goes past it.
        expect(group.getSemanticsData().label, isEmpty);
        expect(group.getSemanticsData().actions, 0);
        expect(
          group.debugListChildrenInOrder(
            DebugSemanticsDumpOrder.traversalOrder,
          ),
          [entry, clear],
        );
      } else {
        expect(_isIn(clear, entry), isTrue);
      }
      semantics.dispose();
    },
    variant: TargetPlatformVariant.all(),
  );

  testWidgets(
    'a field stays the same one as its button comes and goes',
    (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(harness(const _Field()));
      final id = _entry(tester).id;
      tester.semantics.tap(find.semantics.byFlag(SemanticsFlag.isTextField));
      await tester.pump();
      expect(_entry(tester).flagsCollection.isFocused.toBoolOrNull(), isTrue);
      tester.testTextInput.enterText('Fig');
      await tester.pump();
      expect(_entry(tester).id, id);
      expect(_entry(tester).getSemanticsData().value, 'Fig');
      tester.semantics.tap(find.semantics.byLabel('Clear'));
      await tester.pump();
      expect(_entry(tester).id, id);
      expect(_entry(tester).getSemanticsData().value, isEmpty);
      expect(_entry(tester).getSemanticsData().label, 'Title');
      semantics.dispose();
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.macOS,
      TargetPlatform.windows,
    }),
  );

  testWidgets('a test finds the entry by its name, as on other systems, and '
      'by its widget', (tester) async {
    await tester.pumpWidget(harness(const _Field(always: true)));
    final entry = _entry(tester);
    expect(find.bySemanticsLabel('Title'), findsOne);
    expect(tester.getSemantics(find.bySemanticsLabel('Title')), entry);
    expect(tester.getSemantics(find.byType(EditableText)), entry);
  }, variant: TargetPlatformVariant.desktop());

  testWidgets('its outline ends where the list it is in cuts it', (
    tester,
  ) async {
    final scroll = ScrollController(initialScrollOffset: 10);
    addTearDown(scroll.dispose);
    await tester.pumpWidget(
      harness(
        Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            height: 200,
            child: ListView(
              controller: scroll,
              children: const [_Field(always: true), SizedBox(height: 400)],
            ),
          ),
        ),
      ),
    );
    final height = tester.getSize(find.byType(RawTextField)).height;
    expect(height, greaterThan(10));
    expect(_entry(tester).rect.height, height - 10);
    for (final by in [20.0, 10.0, 0.0]) {
      scroll.jumpTo(by);
      await tester.pump();
      expect(_entry(tester).rect.height, height - by);
    }
  }, variant: TargetPlatformVariant.desktop());
}
