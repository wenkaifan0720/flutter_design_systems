// What a screen reader in a browser hears of a menu: the menu, and each button
// in it as an item, checked or not where it is one of these. An empty menu, a
// popover that Tab goes through, and any other platform keep what they had.
import 'dart:ui' show CheckedState;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

void main() {
  // The roles on the screen in the order of the tree, with the name and, where
  // it has one, whether it is checked.
  List<String> roles(WidgetTester tester) {
    final found = <String>[];
    void visit(SemanticsNode node) {
      final data = node.getSemanticsData();
      if (!node.isMergedIntoParent && !data.flagsCollection.isHidden) {
        final checked = switch (data.flagsCollection.isChecked) {
          CheckedState.isTrue => ' on',
          CheckedState.isFalse => ' off',
          _ => '',
        };
        if (data.role != SemanticsRole.none) {
          found.add('${data.role.name} ${data.label}$checked');
        } else if (data.flagsCollection.isButton) {
          found.add('button ${data.label}$checked');
        }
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

  Widget row(
    String label, {
    bool? checked,
    bool isRadio = false,
    bool? chosen,
    bool? expanded,
    VoidCallback? onPressed,
  }) => RawMenuRow(
    onPressed: onPressed ?? () {},
    semanticLabel: label,
    checked: checked,
    isRadio: isRadio,
    semanticSelected: chosen,
    expanded: expanded,
    builder: (context, states) => SizedBox(height: 24, child: Text(label)),
  );

  Widget button(String label, VoidCallback onPressed) => RawButton(
    onPressed: onPressed,
    semanticLabel: label,
    builder: (context, states, _) => Text(label),
  );

  Widget menu(Widget content, {bool? tabCloses}) => RawPopover(
    arrowKeyNavigation: true,
    tabCloses: tabCloses,
    semanticLabel: 'More',
    anchorBuilder: (context, anchor) => button('Open', anchor.toggle),
    overlayBuilder: (context, info) => content,
  );

  Future<void> show(WidgetTester tester, Widget home) => tester.pumpWidget(
    WidgetsApp(
      color: const Color(0xFFFFFFFF),
      builder: (context, _) => Overlay.wrap(
        child: Align(alignment: Alignment.topCenter, child: home),
      ),
    ),
  );

  void inBrowser(String name, Future<void> Function(WidgetTester tester) body) {
    testWidgets(name, (tester) async {
      final semantics = tester.ensureSemantics();
      debugRawWebSemanticsOverride = true;
      try {
        await body(tester);
        await tester.pumpWidget(const SizedBox());
      } finally {
        debugRawWebSemanticsOverride = null;
        semantics.dispose();
      }
    });
  }

  final rows = Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      row('Rename'),
      row('Wrap', checked: false),
      row('By name', chosen: true),
      row('By date', chosen: false),
      row('Share', expanded: false),
      const Text('Two people have it'),
    ],
  );

  inBrowser('a menu and its items', (tester) async {
    await show(tester, menu(rows));
    expect(roles(tester), ['button Open']);
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(roles(tester), [
      'menu More',
      'menuItem Rename',
      'menuItemCheckbox Wrap off',
      'menuItemRadio By name on',
      'menuItemRadio By date off',
      'menuItem Share',
    ]);
  });

  inBrowser('a choice of one', (tester) async {
    await show(
      tester,
      menu(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            row('Small', checked: true, isRadio: true),
            row('Large', checked: false, isRadio: true),
          ],
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(roles(tester), [
      'menu More',
      'menuItemRadio Small on',
      'menuItemRadio Large off',
    ]);
  });

  testWidgets('a choice of one outside a browser, from a RawMenuEntry', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await show(
      tester,
      RawMenuBar(
        menus: [
          RawMenuEntry(
            label: 'View',
            children: [
              for (final size in ['Small', 'Large'])
                RawMenuEntry(
                  label: size,
                  checked: size == 'Small',
                  isRadio: true,
                  onPressed: () {},
                ),
              RawMenuEntry(label: 'Wrap', checked: true, onPressed: () {}),
            ],
          ),
        ],
        itemBuilder: (context, entry, level, states) =>
            SizedBox(height: 24, child: Text(entry.label)),
        surfaceBuilder: (context, info, items) =>
            Column(mainAxisSize: MainAxisSize.min, children: items),
      ),
    );
    await tester.tap(find.text('View'));
    await tester.pumpAndSettle();
    Matcher choice({required bool chosen, required bool ofOne}) => isSemantics(
      hasCheckedState: true,
      isChecked: chosen,
      isInMutuallyExclusiveGroup: ofOne,
    );
    for (final (label, chosen, ofOne) in [
      ('Small', true, true),
      ('Large', false, true),
      ('Wrap', true, false),
    ]) {
      expect(
        tester.getSemantics(find.bySemanticsLabel(label)),
        choice(chosen: chosen, ofOne: ofOne),
        reason: label,
      );
    }
    semantics.dispose();
  });

  testWidgets('outside a browser the rows are buttons', (tester) async {
    final semantics = tester.ensureSemantics();
    await show(tester, menu(rows));
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(roles(tester), [
      'button Rename',
      'button By name',
      'button By date',
      'button Share',
    ]);
    semantics.dispose();
  });

  inBrowser('a menu that loads is a menu once it has an item', (tester) async {
    final items = ValueNotifier(const <String>[]);
    addTearDown(items.dispose);
    await show(
      tester,
      menu(
        ListenableBuilder(
          listenable: items,
          builder: (context, _) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (items.value.isEmpty)
                const SizedBox.square(dimension: 24)
              else
                for (final item in items.value) row(item),
            ],
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(roles(tester), isEmpty);
    items.value = const ['Rename'];
    await tester.pumpAndSettle();
    expect(roles(tester), ['menu More', 'menuItem Rename']);
    items.value = const [];
    await tester.pumpAndSettle();
    expect(roles(tester), isEmpty);
  });

  inBrowser('a menu that fades in is a menu once it shows', (tester) async {
    final fade = AnimationController(
      vsync: tester,
      duration: const Duration(milliseconds: 100),
    );
    addTearDown(fade.dispose);
    await show(
      tester,
      menu(FadeTransition(opacity: fade, child: row('Rename'))),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(roles(tester), isEmpty);
    fade.forward();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(roles(tester), ['menu More', 'menuItem Rename']);
    fade.reverse();
    await tester.pumpAndSettle();
    expect(roles(tester), isEmpty);
  });

  inBrowser('a popover that Tab goes through is no menu', (tester) async {
    await show(tester, menu(row('Rename'), tabCloses: false));
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(roles(tester), ['button Rename']);
  });

  inBrowser('a popover from an item is no part of the menu', (tester) async {
    await show(
      tester,
      menu(
        RawPopover(
          anchorBuilder: (context, anchor) =>
              row('Share', onPressed: anchor.toggle),
          overlayBuilder: (context, info) => button('Copy the link', () {}),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Share'));
    await tester.pumpAndSettle();
    expect(
      roles(tester),
      unorderedEquals(['menu More', 'menuItem Share', 'button Copy the link']),
    );
  });

  inBrowser('a select', (tester) async {
    await show(
      tester,
      RawSelect<String>(
        options: const ['Hall', 'Garden'],
        value: 'Garden',
        onChanged: (_) {},
        semanticLabel: 'Room',
        fieldBuilder: (context, field) => button('Room', field.toggle!),
        optionBuilder: (context, option, _) =>
            SizedBox(height: 24, child: Text(option)),
      ),
    );
    await tester.tap(find.text('Room'));
    await tester.pumpAndSettle();
    expect(roles(tester), [
      'menu Room',
      'menuItemRadio Hall off',
      'menuItemRadio Garden on',
    ]);
  });

  inBrowser('a menu bar', (tester) async {
    await show(
      tester,
      RawMenuBar(
        semanticLabel: 'Note',
        menus: [
          RawMenuEntry(
            label: 'Edit',
            children: [RawMenuEntry(label: 'Undo', onPressed: () {})],
          ),
        ],
        itemBuilder: (context, entry, level, states) =>
            SizedBox(height: 24, child: Text(entry.label)),
        surfaceBuilder: (context, info, items) =>
            Column(mainAxisSize: MainAxisSize.min, children: items),
      ),
    );
    expect(roles(tester), ['menuBar Note', 'menuItem Edit']);
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    expect(roles(tester), containsAllInOrder(['menu Edit', 'menuItem Undo']));
  });

  inBrowser('the options of a field in a menu are no items', (tester) async {
    await show(
      tester,
      menu(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            row('Rename'),
            SizedBox(
              width: 200,
              child: RawCombobox<String>(
                options: const ['Hall', 'Garden'],
                fieldBuilder: (context, field) => RawTextField(
                  controller: field.controller,
                  focusNode: field.focusNode,
                  onEditingComplete: field.submit,
                ),
                optionBuilder: (context, option, _) => Text(option),
              ),
            ),
          ],
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(EditableText));
    await tester.pumpAndSettle();
    expect(find.text('Garden'), findsOneWidget);
    expect(roles(tester).where((role) => role.startsWith('menuItem')), [
      'menuItem Rename',
    ]);
  });
}
