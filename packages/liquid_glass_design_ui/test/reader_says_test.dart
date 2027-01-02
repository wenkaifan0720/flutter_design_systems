// What a screen reader is told of errors, menus, the command palette, sheets and groups: by announcements and by the semantics tree.
import 'dart:ui' show Tristate;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

// What was announced since the last time.
List<String> said(WidgetTester t) => [
  for (final one in t.takeAnnouncements()) one.message,
];

Future<void> show(WidgetTester t, Widget child, {GlassDevice? device}) async {
  await t.pumpWidget(
    GlassApp(
      device: device,
      home: Center(child: child),
    ),
  );
  await t.pumpAndSettle();
  // What ui_core tells of by itself on a desktop, once it rests.
  await t.pump(const Duration(milliseconds: 400));
}

Future<void> key(WidgetTester t, LogicalKeyboardKey key) async {
  await t.sendKeyEvent(key);
  await t.pump();
}

SemanticsNode node(WidgetTester t, String label) =>
    t.getSemantics(find.bySemanticsLabel(label));

// The label of the node that has the keyboard, as a screen reader finds it: null if that has no name.
String? focused(WidgetTester t) {
  String? found;
  void walk(SemanticsNode node) {
    final data = node.getSemanticsData();
    if (data.flagsCollection.isFocused == Tristate.isTrue) found = data.label;
    node.visitChildren((child) {
      walk(child);
      return true;
    });
  }

  walk(t.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!);
  return found;
}

void main() {
  const desktops = TargetPlatformVariant({
    TargetPlatform.macOS,
    TargetPlatform.windows,
    TargetPlatform.linux,
  });

  testWidgets(
    'an error that comes under a field is read once, one that stands from the start is not',
    variant: desktops,
    (t) async {
      Widget field(String? error) => SizedBox(
        width: 300,
        child: GlassTextField(hintText: 'Email', errorText: error),
      );
      await show(t, field('Missing'));
      expect(said(t), isEmpty);
      await show(t, field(null));
      expect(said(t), isEmpty);
      await show(t, field('No @ in it'));
      expect(said(t), ['No @ in it']);
    },
  );

  testWidgets(
    'the arrow keys in a menu of a Mac go from name to name',
    variant: desktops,
    (t) async {
      await show(
        t,
        GlassMenu(
          semanticLabel: 'More',
          items: [
            GlassMenuItem(label: 'Copy', onPressed: () {}),
            GlassMenuItem(label: 'Pinned', checked: true, onPressed: () {}),
            GlassMenuItem.submenu(
              label: 'Move to',
              items: [GlassMenuItem(label: 'Archive', onPressed: () {})],
            ),
          ],
          child: const Text('Open'),
        ),
        device: GlassDevice.desktop,
      );
      await t.tap(find.text('Open'), kind: PointerDeviceKind.mouse);
      await t.pumpAndSettle();
      expect(focused(t), 'More');
      await key(t, LogicalKeyboardKey.arrowDown);
      expect(focused(t), 'Copy');
      await key(t, LogicalKeyboardKey.arrowDown);
      expect(focused(t), 'Pinned');
      await key(t, LogicalKeyboardKey.arrowDown);
      await key(t, LogicalKeyboardKey.arrowRight);
      await t.pumpAndSettle();
      expect(focused(t), 'Archive');
      // Flutter passes on no role there: a button can be pressed, and what is checked says so.
      SemanticsFlags flags(String label) =>
          node(t, label).getSemanticsData().flagsCollection;
      expect(flags('Copy').isButton, true);
      expect(flags('Pinned').isButton, false);
    },
  );

  testWidgets('a menu without a name of its own has one', (t) async {
    await show(
      t,
      GlassMenu(
        items: [GlassMenuItem(label: 'Copy', onPressed: () {})],
        child: const Text('Open'),
      ),
      device: GlassDevice.desktop,
    );
    await t.tap(find.text('Open'), kind: PointerDeviceKind.mouse);
    await t.pumpAndSettle();
    expect(focused(t), 'Popup menu');
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets(
    'the command palette says how many it found and what the arrows mark',
    (t) async {
      await show(
        t,
        GlassCommandPalette(
          commands: [
            for (final name in ['New note', 'New folder', 'Print'])
              GlassCommand(label: name, onPressed: () {}),
          ],
        ),
      );
      said(t);
      await t.enterText(find.byType(EditableText), 'new');
      await t.pump();
      // With the one that Return takes.
      expect(said(t), ['2 results. New note']);
      await t.enterText(find.byType(EditableText), 'new ');
      await t.pump();
      expect(said(t), isEmpty);
      await key(t, LogicalKeyboardKey.arrowDown);
      expect(said(t), ['New folder']);
    },
  );

  testWidgets('a search field keeps its name while somebody types', (t) async {
    await show(
      t,
      const SizedBox(width: 300, child: GlassSearchField(hintText: 'Mail')),
    );
    for (final words in ['', 'a', '']) {
      await t.enterText(find.byType(EditableText), words);
      await t.pumpAndSettle();
      final data = t.getSemantics(find.byType(EditableText)).getSemanticsData();
      expect('${data.label}${data.hint}'.trim(), 'Mail', reason: '"$words"');
      expect(data.value, words);
    }
  });

  for (final (what, open) in <(String, Widget Function(String?))>[
    (
      'sheet',
      (name) => GlassSheet(
        open: true,
        semanticLabel: name,
        content: (context) => const Text('Inside'),
        child: const Text('Page'),
      ),
    ),
    (
      'popover',
      (name) => GlassPopover(
        open: true,
        semanticLabel: name,
        content: (context) => const Text('Inside'),
        child: const Text('Page'),
      ),
    ),
  ]) {
    testWidgets('a $what is a page with its name', (t) async {
      await show(t, const SizedBox());
      said(t);
      await show(t, open('Comments'));
      final flags = node(t, 'Comments').getSemanticsData().flagsCollection;
      expect((flags.scopesRoute, flags.namesRoute), (true, true));
      expect(find.bySemanticsLabel('Inside'), findsOneWidget);
      await show(t, open(null));
      expect(find.bySemanticsLabel('Inside'), findsOneWidget);
    });
  }

  testWidgets('a sheet over a page that can be used is no page of its own', (
    t,
  ) async {
    // On a phone: a wide window's sheet has no heights.
    t.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(390, 844);
    addTearDown(t.view.reset);
    await show(
      t,
      GlassSheet(
        open: true,
        semanticLabel: 'Places',
        heights: const [.4],
        undimmedUpTo: .4,
        content: (context) => const Text('Inside'),
        child: const Text('Page'),
      ),
    );
    final flags = node(t, 'Places').getSemanticsData().flagsCollection;
    expect((flags.scopesRoute, flags.namesRoute), (false, false));
    expect(find.bySemanticsLabel('Page'), findsOneWidget);
  });

  testWidgets("a section's note is read after its fields, not as their name", (
    t,
  ) async {
    await show(
      t,
      ListView(
        children: const [
          GlassListSection(
            footer: Text('For example, Field notes.'),
            children: [GlassTextField(hintText: 'Project name')],
          ),
        ],
      ),
    );
    final note = node(t, 'For example, Field notes.'), all = note.parent!;
    expect(all.label, isEmpty);
    final order = all.debugListChildrenInOrder(
      DebugSemanticsDumpOrder.traversalOrder,
    );
    expect(order.last, note);
    expect(order, hasLength(2));
  });

  testWidgets('a tag field says its error on its text field', (t) async {
    Widget field(String? error) => SizedBox(
      width: 360,
      child: GlassTagInput<String>(
        values: const ['Lisbon', 'Oslo'],
        onChanged: (_) {},
        semanticLabel: 'Cities',
        errorText: error,
      ),
    );
    await show(t, field(null));
    await show(t, field('Two at most'));
    var node = t.getSemantics(find.byType(EditableText));
    while (node.isMergedIntoParent) {
      node = node.parent!;
    }
    final data = node.getSemanticsData();
    expect(data.flagsCollection.isTextField, true);
    expect(data.label, contains('Cities'));
    expect(data.hint, 'Two at most');
  });

  testWidgets('the question names a group of radio buttons', (t) async {
    await show(
      t,
      GlassRadioGroup<int>(
        groupValue: 1,
        onChanged: (_) {},
        label: const Text('Delivery'),
        children: const [
          GlassRadio(value: 1, label: Text('Pickup')),
          GlassRadio(value: 2, label: Text('Post')),
        ],
      ),
    );
    final group = node(t, 'Delivery');
    expect(group.childrenCount, 2);
  });

  testWidgets('the grabber of a row says so as the keys come to it', (t) async {
    await show(
      t,
      SizedBox(
        width: 400,
        child: GlassReorderableSection<String>(
          items: const ['Park', 'Lake'],
          labelOf: (place) => place,
          onReorder: (from, to) {},
          itemBuilder: (context, place, handle) =>
              GlassListRow(title: Text(place), trailing: handle),
        ),
      ),
    );
    await key(t, LogicalKeyboardKey.tab);
    await t.pump();
    expect(said(t), ['Reorder, Park']);
    await key(t, LogicalKeyboardKey.tab);
    await t.pump();
    expect(said(t), ['Reorder, Lake']);
  });
}
