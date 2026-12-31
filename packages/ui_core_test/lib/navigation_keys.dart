/// A test for the keyboard and a screen reader in a design system's navigation
/// bar, rail or sidebar ([testNavigationKeys]).
///
/// ```dart
/// testNavigationKeys(
///   'the rail',
///   app: (labels, selected, onSelected) => PlannerApp(
///     home: PlannerRail(
///       labels: labels,
///       selectedIndex: selected,
///       onDestinationSelected: onSelected,
///     ),
///   ),
/// );
/// ```
library;

import 'dart:ui' show Tristate;

import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// Tests that Tab reaches [name] once, at the selected destination, that the arrow keys, Home and End move between the
/// destinations without opening one, that Enter opens the one with the focus, and that a screen reader hears tabs, as in
/// ui_core's `RawAdaptiveShell`. `RawNavigationGroup` does all of this.
///
/// [app] builds the app with the navigation alone or in a scaffold: its labels, the index of the selected one and the
/// callback. Give [axis] for a bar, whose destinations stand side by side. [size] is the window's.
void testNavigationKeys(
  String name, {
  required Widget Function(
    List<String> labels,
    int selected,
    ValueChanged<int> onSelected,
  )
  app,
  Axis axis = Axis.vertical,
  Size size = const Size(1200, 800),
}) {
  Future<_Navigation> show(WidgetTester tester) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final navigation = _Navigation(tester);
    await tester.pumpWidget(
      StatefulBuilder(
        builder: (context, setState) => app(
          _labels,
          navigation.selected,
          (to) => setState(() => navigation.selected = to),
        ),
      ),
    );
    await navigation.rest();
    return navigation;
  }

  testWidgets(
    'the keyboard in $name: one Tab stop, the arrow keys move, Enter opens',
    (tester) async {
      final semantics = tester.ensureSemantics();
      final navigation = await show(tester);
      final stops = <int>{};
      for (var i = 0; i < 20; i++) {
        await navigation.press(LogicalKeyboardKey.tab);
        if (navigation.focused case final at?) {
          if (!stops.add(at)) break;
        }
      }
      expect(stops, {
        1,
      }, reason: 'Tab reaches $name once, at the selected destination.');
      for (var i = 0; navigation.focused == null && i < 20; i++) {
        await navigation.press(LogicalKeyboardKey.tab);
      }

      final (forward, back) = axis == Axis.vertical
          ? (LogicalKeyboardKey.arrowDown, LogicalKeyboardKey.arrowUp)
          : (LogicalKeyboardKey.arrowRight, LogicalKeyboardKey.arrowLeft);
      for (final (key, to) in [
        (forward, 2),
        (back, 1),
        (LogicalKeyboardKey.home, 0),
        (LogicalKeyboardKey.end, 2),
      ]) {
        await navigation.press(key);
        expect(navigation.focused, to, reason: '${key.keyLabel} in $name');
        expect(
          navigation.selected,
          1,
          reason: '${key.keyLabel} opens a destination.',
        );
      }
      await navigation.press(LogicalKeyboardKey.enter);
      expect(navigation.selected, 2, reason: 'Enter opens the destination.');
      semantics.dispose();
    },
    variant: TargetPlatformVariant.only(TargetPlatform.windows),
  );

  testWidgets('a screen reader hears tabs in $name', (tester) async {
    final semantics = tester.ensureSemantics();
    final navigation = await show(tester);
    final tabs = navigation.tabs();
    expect(tabs.keys, unorderedEquals([0, 1, 2]), reason: 'Three tabs.');
    for (final MapEntry(key: i, value: tab) in tabs.entries) {
      expect(
        tab.flagsCollection.isSelected,
        i == 1 ? Tristate.isTrue : Tristate.isFalse,
        reason: '${_labels[i]} says whether it is the selected one.',
      );
      expect(tab.label, '${_labels[i]}\nTab ${i + 1} of 3');
    }
    if (axis == Axis.horizontal) {
      expect(navigation.around, {
        SemanticsRole.tabBar,
      }, reason: 'The tabs are in a tab bar.');
    }
    semantics.dispose();
  });
}

class _Navigation {
  _Navigation(this.tester);

  final WidgetTester tester;
  int selected = 1;

  // The roles of the nodes that the tabs are in.
  final Set<SemanticsRole?> around = {};

  // The destinations that a screen reader hears as tabs.
  Map<int, SemanticsData> tabs() {
    final found = <int, SemanticsData>{};
    around.clear();
    bool visit(SemanticsNode node) {
      if (node.isMergedIntoParent) return true;
      final data = node.getSemanticsData();
      final i = _labels.indexWhere(data.label.contains);
      if (data.role == SemanticsRole.tab && i >= 0) {
        found[i] = data;
        around.add(node.parent?.role);
      }
      node.visitChildren(visit);
      return true;
    }

    for (final view in tester.binding.renderViews) {
      final root = view.owner?.semanticsOwner?.rootSemanticsNode;
      if (root != null) visit(root);
    }
    return found;
  }

  // The destination that has the focus.
  int? get focused {
    for (final MapEntry(key: i, value: tab) in tabs().entries) {
      if (tab.flagsCollection.isFocused == Tristate.isTrue) return i;
    }
    return null;
  }

  Future<void> press(LogicalKeyboardKey key) async {
    await tester.sendKeyEvent(key);
    await rest();
  }

  Future<void> rest() async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
  }
}

const _labels = ['Inbox', 'Drafts', 'Sent'];
