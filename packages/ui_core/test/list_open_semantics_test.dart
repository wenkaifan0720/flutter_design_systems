// The text field of a combobox and of a tag input says whether its list is open,
// once: a design system that says it round the field keeps one node.
import 'dart:ui' show Tristate;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

void main() {
  RawTextField entry(RawComboboxField field, {bool enabled = true}) =>
      RawTextField(
        controller: field.controller,
        focusNode: field.focusNode,
        onEditingComplete: field.submit,
        enabled: enabled,
      );

  Widget combobox(Widget Function(RawComboboxField field) field) =>
      RawCombobox<String>(
        options: const ['Hall', 'Garden'],
        fieldBuilder: (context, details) => field(details),
        optionBuilder: (context, option, _) => Text(option),
      );

  Future<void> show(WidgetTester tester, Widget home) => tester.pumpWidget(
    WidgetsApp(
      color: const Color(0xFFFFFFFF),
      builder: (context, _) => Overlay.wrap(
        child: Align(alignment: Alignment.topCenter, child: home),
      ),
    ),
  );

  // Every node that says whether something is open, with whether it is the field.
  List<(bool, Tristate)> said(WidgetTester tester) {
    final found = <(bool, Tristate)>[];
    void visit(SemanticsNode node) {
      final flags = node.getSemanticsData().flagsCollection;
      if (!node.isMergedIntoParent && flags.isExpanded != Tristate.none) {
        found.add((flags.isTextField, flags.isExpanded));
      }
      node.visitChildren((child) {
        visit(child);
        return true;
      });
    }

    visit(
      tester
          .binding
          .renderViews
          .first
          .owner!
          .semanticsOwner!
          .rootSemanticsNode!,
    );
    return found;
  }

  for (final (name, field) in [
    ('a combobox', () => combobox(entry)),
    (
      'a combobox that says it round the field',
      () => combobox(
        (field) => Semantics(expanded: field.isOpen, child: entry(field)),
      ),
    ),
    (
      'a combobox that says it in the frame of its field',
      () => combobox(
        (field) => RawTextField(
          controller: field.controller,
          focusNode: field.focusNode,
          onEditingComplete: field.submit,
          builder: (context, details) =>
              Semantics(expanded: field.isOpen, child: details.editableText),
        ),
      ),
    ),
    (
      'a tag input',
      () => RawTagInput<String>(
        values: const [],
        options: const ['Hall', 'Garden'],
        onChanged: (_) {},
        fieldBuilder: (context, field) => entry(field),
        tagBuilder: (context, value, _) => Text(value),
        optionBuilder: (context, option, _) => Text(option),
      ),
    ),
  ]) {
    testWidgets('$name says it on its text field alone', (tester) async {
      final semantics = tester.ensureSemantics();
      await show(tester, field());
      expect(said(tester), [(true, Tristate.isFalse)]);
      await tester.tap(find.byType(EditableText));
      await tester.pumpAndSettle();
      expect(find.text('Garden'), findsOneWidget);
      expect(said(tester), [(true, Tristate.isTrue)]);
      semantics.dispose();
    });
  }

  testWidgets('a disabled field and one without a list say nothing', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await show(tester, combobox((field) => entry(field, enabled: false)));
    expect(said(tester), isEmpty);
    await show(tester, const RawTextField());
    expect(said(tester), isEmpty);
    semantics.dispose();
  });
}
