// The Windows flavour keeps WinUI's behaviour as of microsoft-ui-xaml main (since 8b908ce2): the nav pane's places
// are one Tab stop, and Tab leaves them even when no place is selected (NavigationView, #12824); a press on a tree
// leaf where a branch draws its chevron selects the leaf (TreeView, #12907).
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

Future<void> _pump(WidgetTester t, Widget home) async {
  t.view.physicalSize = const Size(1440, 900);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      builder: (context, route) => Fluent2Host(
        flavor: Fluent2Flavor.windows,
        brightness: Brightness.light,
        child: route!,
      ),
      home: home,
    ),
  );
  await t.pumpAndSettle();
}

void main() {
  testWidgets('Tab leaves the nav pane with no place selected', (t) async {
    final after = FocusNode(debugLabel: 'after');
    addTearDown(after.dispose);
    await _pump(
      t,
      Fluent2AppShell(
        destinations: const [
          Fluent2NavItem(Fluent2Icon(Fluent2Icons.home), 'Home'),
          Fluent2NavItem(Fluent2Icon(Fluent2Icons.settings), 'Settings'),
          Fluent2NavItem(Fluent2Icon(Fluent2Icons.person), 'People'),
        ],
        selectedIndex: -1,
        onDestinationSelected: (_) {},
        body: Center(
          child: Fluent2Button(
            focusNode: after,
            onPressed: () {},
            child: const Text('Open'),
          ),
        ),
      ),
    );
    // Into the places: one stop, on the first.
    var steps = 0;
    while (!_inPlaces(t) && steps++ < 10) {
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pumpAndSettle();
    }
    expect(_inPlaces(t), isTrue, reason: 'Tab reaches the places');
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    await t.pumpAndSettle();
    expect(_inPlaces(t), isFalse, reason: 'one Tab leaves them');
  });

  testWidgets("a press where a branch draws its chevron selects a leaf", (
    t,
  ) async {
    String? chosen;
    await _pump(
      t,
      Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: 320,
          child: Fluent2Tree<String>(
            items: const [
              Fluent2TreeItem(
                'design',
                'Design',
                children: [Fluent2TreeItem('brand', 'Brand.pdf')],
              ),
              Fluent2TreeItem('notes', 'Notes.txt'),
            ],
            initiallyExpanded: const {'design'},
            onChanged: (v) => chosen = v,
          ),
        ),
      ),
    );
    // The leaf's words stand past the chevron's 24 column; press inside it.
    final words = t.getRect(find.text('Notes.txt'));
    await t.tapAt(Offset(words.left - 12, words.center.dy));
    await t.pumpAndSettle();
    expect(chosen, 'notes');
  });
}

/// Whether the keyboard's focus stands on one of the pane's places: a node
/// round one place's words (not a region round them all).
bool _inPlaces(WidgetTester t) {
  final focused = FocusManager.instance.primaryFocus?.context;
  if (focused == null) return false;
  var held = 0;
  for (final words in ['Home', 'Settings', 'People']) {
    for (final e in find.text(words).evaluate()) {
      var inside = false;
      e.visitAncestorElements((a) {
        if (a == focused) inside = true;
        return !inside;
      });
      if (inside) held++;
    }
  }
  return held == 1;
}
