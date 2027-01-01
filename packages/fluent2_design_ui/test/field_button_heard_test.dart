// VoiceOver on a Mac comes to a button in a text field: there the text entry
// stands beside it, as a Mac's text field passes on nothing that is in it.
import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

List<SemanticsNode> _all(WidgetTester t) {
  final found = <SemanticsNode>[];
  void visit(SemanticsNode node) {
    if (!node.isMergedIntoParent) found.add(node);
    node.visitChildren((child) {
      visit(child);
      return true;
    });
  }

  visit(t.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!);
  return found;
}

bool _isIn(SemanticsNode node, SemanticsNode other) {
  for (var up = node.parent; up != null; up = up.parent) {
    if (up == other) return true;
  }
  return false;
}

void main() {
  void nothing([Object? _]) {}
  final fields = <String, (Widget, String name, String button)>{
    'a search field': (
      Fluent2SearchBox(
        hintText: 'Search settings',
        value: 'blue',
        onChanged: nothing,
      ),
      'Search settings',
      'Clear',
    ),
    'a search field with suggestions': (
      Fluent2SearchBox(
        hintText: 'Search settings',
        value: 'blue',
        onChanged: nothing,
        suggestions: (_) => const [],
      ),
      'Search settings',
      'Clear',
    ),
    'a search field with a label': (
      Fluent2FormField(
        labelText: 'Setting',
        child: Fluent2SearchBox(value: 'blue', onChanged: nothing),
      ),
      'Setting',
      'Clear',
    ),
    'a text field with a button': (
      Fluent2TextField(
        semanticLabel: 'Folder',
        value: 'Documents',
        onChanged: nothing,
        trailing: Fluent2IconButton(
          const Fluent2Icon(Fluent2Icons.folder),
          semanticLabel: 'Browse',
          onPressed: nothing,
        ),
      ),
      'Folder',
      'Browse',
    ),
    'a password': (
      Fluent2PasswordField(
        semanticLabel: 'Password',
        value: 'secret',
        onChanged: nothing,
      ),
      'Password',
      'Show password',
    ),
  };
  for (final MapEntry(key: name, value: (field, label, button))
      in fields.entries) {
    testWidgets('$name passes on its button', (t) async {
      final semantics = t.ensureSemantics();
      await t.pumpWidget(
        Fluent2App(
          device: Fluent2Device.web,
          home: Center(child: field),
        ),
      );
      await t.pumpAndSettle();
      final entry = _all(t).singleWhere(
        (node) => node.getSemanticsData().flagsCollection.isTextField,
      );
      final other = _all(t)
          .singleWhere((node) => node.getSemanticsData().label == button);
      expect(entry.getSemanticsData().label.split('\n'), contains(label));
      expect(other.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
      expect(
        _isIn(other, entry),
        defaultTargetPlatform != TargetPlatform.macOS,
      );
      semantics.dispose();
    }, variant: TargetPlatformVariant.desktop());
  }

  testWidgets(
    'a search field stays the same one as its button comes and goes',
    (t) async {
      final semantics = t.ensureSemantics();
      final text = TextEditingController();
      addTearDown(text.dispose);
      await t.pumpWidget(
        Fluent2App(
          device: Fluent2Device.web,
          home: Center(child: Fluent2SearchBox(controller: text)),
        ),
      );
      await t.pumpAndSettle();
      int entry() => _all(t)
          .singleWhere(
            (node) => node.getSemanticsData().flagsCollection.isTextField,
          )
          .id;
      final id = entry();
      await t.enterText(find.byType(EditableText), 'blue');
      await t.pumpAndSettle();
      expect(find.semantics.byLabel('Clear'), findsOne);
      expect(entry(), id);
      t.semantics.tap(find.semantics.byLabel('Clear'));
      await t.pumpAndSettle();
      expect(text.text, isEmpty);
      expect(entry(), id);
      semantics.dispose();
    },
    variant: TargetPlatformVariant.desktop(),
  );
}
