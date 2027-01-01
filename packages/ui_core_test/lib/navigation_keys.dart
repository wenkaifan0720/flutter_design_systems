/// A test for the keyboard, a screen reader and a low window in a design system's
/// navigation bar, rail or sidebar ([testNavigationKeys]).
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

import 'src/internal/opened.dart';

/// Tests that Tab reaches [name] once, at the selected destination, that the arrow keys, Home and End move between the
/// destinations without opening one, that Enter opens the one with the focus, and that a screen reader hears tabs, as in
/// ui_core's `RawAdaptiveShell`. `RawNavigationGroup` does all of this.
///
/// [app] builds the app with the navigation alone or in a scaffold: its labels, the index of the selected one and the
/// callback. Give [axis] for a bar, whose destinations stand side by side. [size] is the window's.
///
/// A rail or a sidebar is also tested with nine destinations in the window of a phone held sideways, in normal and in
/// large text: nothing may run over, and the last destination has to be reached with a finger, with the keyboard and
/// with a screen reader. Put them in a scroll view.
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
  Future<_Navigation> show(
    WidgetTester tester, {
    List<String> labels = _labels,
    Size? window,
    FakeViewPadding notch = FakeViewPadding.zero,
  }) async {
    tester.view
      ..physicalSize = window ?? size
      ..devicePixelRatio = 1
      ..padding = notch
      ..viewPadding = notch;
    addTearDown(tester.view.reset);
    final navigation = _Navigation(tester, labels);
    await tester.pumpWidget(
      StatefulBuilder(
        builder: (context, setState) => app(
          labels,
          navigation.selected,
          (to) => setState(() => navigation.selected = to),
        ),
      ),
    );
    await restOf(tester);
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

  if (axis == Axis.horizontal) return;
  for (final (window, notch) in [
    (const Size(874, 402), 62.0),
    (const Size(667, 375), 0.0),
    if (size.width > 1200) (Size(size.width, 402), 0.0),
  ]) {
    for (final scale in [1.0, 2.0]) {
      testWidgets(
        '${window.width.round()} x ${window.height.round()}, text ${scale.round()}x: '
        'every destination of $name can be reached',
        (tester) async {
          tester.platformDispatcher.textScaleFactorTestValue = scale;
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
          final semantics = tester.ensureSemantics();
          Future<_Navigation> anew() async {
            await tester.pumpWidget(const SizedBox());
            final navigation = await show(
              tester,
              labels: _many,
              window: window,
              notch: FakeViewPadding(
                left: notch,
                right: notch,
                bottom: notch / 3,
              ),
            );
            expect(
              tester.takeException(),
              isNull,
              reason: '${_many.length} destinations run over.',
            );
            return navigation;
          }

          final last = _many.length - 1;
          var navigation = await anew();
          expect(
            navigation.places()[0]!.$2.left,
            greaterThanOrEqualTo(notch),
            reason: 'The notch lies over them.',
          );
          for (var i = 0; navigation.focused == null && i < 30; i++) {
            await navigation.press(LogicalKeyboardKey.tab);
          }
          await navigation.press(LogicalKeyboardKey.end);
          expect(
            navigation.focused,
            last,
            reason: 'End leads to the last one.',
          );
          // A screen reader hears only the part of it that is in sight.
          final whole = FocusManager.instance.primaryFocus!.size;
          expect(
            navigation.sees(last, whole),
            isTrue,
            reason: 'The one with the focus is in sight.',
          );

          navigation = await anew();
          final sideways = navigation.isRow;
          for (var i = 0; i < 30 && !navigation.sees(last, whole); i++) {
            final finger = await tester.startGesture(navigation.grip);
            for (var moved = 0; moved < 6; moved++) {
              await finger.moveBy(
                sideways ? const Offset(-15, 0) : const Offset(0, -15),
              );
              await tester.pump(const Duration(milliseconds: 16));
            }
            await finger.up();
            await restOf(tester);
          }
          expect(
            navigation.sees(last, whole),
            isTrue,
            reason: 'A finger that moves $name leads to the last one.',
          );
          await tester.tapAt(navigation.places()[last]!.$2.center);
          await restOf(tester);
          expect(
            navigation.selected,
            last,
            reason: 'A tap opens the last one.',
          );

          navigation = await anew();
          final node = navigation.places()[last]?.$1;
          expect(
            node,
            isNotNull,
            reason: 'A screen reader hears the last one.',
          );
          node!.owner!.performAction(node.id, SemanticsAction.showOnScreen);
          await restOf(tester);
          expect(
            navigation.sees(last, whole),
            isTrue,
            reason: 'The one a screen reader stands on is in sight.',
          );
          semantics.dispose();
        },
        variant: TargetPlatformVariant.only(TargetPlatform.iOS),
      );
    }
  }
}

class _Navigation {
  _Navigation(this.tester, this.labels);

  final WidgetTester tester;
  final List<String> labels;
  int selected = 1;

  // The roles of the nodes that the tabs are in.
  final Set<SemanticsRole?> around = {};

  // The destinations that a screen reader hears as tabs.
  Map<int, SemanticsData> tabs() => {
    for (final MapEntry(key: i, value: (node, _)) in places().entries)
      i: node.getSemanticsData(),
  };

  // The same, with the place of each in the window.
  Map<int, (SemanticsNode, Rect)> places() {
    final found = <int, (SemanticsNode, Rect)>{};
    around.clear();
    void visit(SemanticsNode node, Matrix4 above) {
      if (node.isMergedIntoParent) return;
      final transform = node.transform;
      final to = transform == null ? above : above.multiplied(transform);
      final data = node.getSemanticsData();
      final i = labels.indexWhere(data.label.contains);
      if (data.role == SemanticsRole.tab && i >= 0) {
        found[i] = (node, MatrixUtils.transformRect(to, node.rect));
        around.add(node.parent?.role);
      }
      node.visitChildren((child) {
        visit(child, to);
        return true;
      });
    }

    for (final view in tester.binding.renderViews) {
      final root = view.owner?.semanticsOwner?.rootSemanticsNode;
      if (root != null) visit(root, Matrix4.identity());
    }
    return found;
  }

  // Whether a destination of the size [whole] is in the window with all of it,
  // and nothing hides it.
  bool sees(int i, Size whole) {
    final (node, place) = places()[i] ?? (null, Rect.zero);
    if (node == null || node.flagsCollection.isHidden) return false;
    final window = (Offset.zero & tester.view.physicalSize).inflate(.5);
    return window.contains(place.topLeft) &&
        window.contains(place.bottomRight) &&
        place.width > whole.width - 1 &&
        place.height > whole.height - 1;
  }

  // Whether they stand side by side, as a look may put them in a low window.
  bool get isRow {
    final all = places();
    return all[1]!.$2.left >= all[0]!.$2.right - 1;
  }

  // Where a finger takes hold of them: the last in sight that is no sliver.
  Offset get grip {
    final all = places();
    final at = all.keys.lastWhere(
      (i) =>
          !all[i]!.$1.flagsCollection.isHidden &&
          all[i]!.$2.shortestSide > 24 &&
          (Offset.zero & tester.view.physicalSize).contains(all[i]!.$2.center),
    );
    return all[at]!.$2.center;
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
    await restOf(tester);
  }
}

const _labels = ['Inbox', 'Drafts', 'Sent'];

const _many = [
  'Inbox',
  'Drafts',
  'Sent',
  'Starred',
  'Snoozed',
  'Archive',
  'Spam',
  'Trash',
  'Settings',
];
