/// A test that a screen reader hears what opened ([testOpensHeard]).
///
/// ```dart
/// testOpensHeard(
///   app: (home) => PlannerApp(home: home),
///   opens: {
///     'a sheet': (
///       () => Builder(
///         builder: (context) => PlannerButton(
///           onPressed: () => unawaited(
///             showPlannerSheet<void>(
///               context: context,
///               title: const Text('New task'),
///               builder: (context) => const Text('Nothing in it yet.'),
///             ),
///           ),
///           child: const Text('Add'),
///         ),
///       ),
///       'New task',
///     ),
///   },
/// );
/// ```
library;

import 'dart:ui' show Tristate;

import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'src/internal/opened.dart';

/// Tests that a screen reader knows each of [opens] by its name as it opens: a dialog, a sheet, a popover or a page.
///
/// It has to be one page of its own with that name and not "Dialog", nor one page in another of the same name. In a
/// window the focus also has to be on it, or on something in it that has words: a screen reader on a computer reads what
/// has the focus.
///
/// [app] puts a home page in the design system's app. Each of [opens] builds what opens it, a button for most, and gives
/// the name, which is its title for most. The names in [inWindows] and in [onPhones] are tested there alone.
void testOpensHeard({
  required Widget Function(Widget home) app,
  required Map<String, (ValueGetter<Widget>, String)> opens,
  Set<String> inWindows = const {},
  Set<String> onPhones = const {},
}) {
  for (final MapEntry(key: what, value: (opener, name)) in opens.entries) {
    for (final (where, platform, window) in [
      ('in a window', TargetPlatform.macOS, const Size(1200, 900)),
      ('on a phone', TargetPlatform.iOS, const Size(400, 820)),
    ]) {
      final isPhone = platform == TargetPlatform.iOS;
      if ((isPhone ? inWindows : onPhones).contains(what)) continue;
      testWidgets('a screen reader hears $what open, $where', (tester) async {
        tester.view
          ..physicalSize = window
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final semantics = tester.ensureSemantics();
        await tester.pumpWidget(app(Center(child: opener())));
        await restOf(tester);
        final before = {for (final page in _pagesOn(tester)) page.id};
        if (isPhone) {
          await tester.tapAt(controlsOn(tester).first.center);
          await restOf(tester);
        } else {
          await openByKey(tester);
        }

        final pages = [
          for (final page in _pagesOn(tester))
            if (!before.contains(page.id)) page,
        ];
        expect(pages, isNotEmpty, reason: 'It is no page of its own.');
        expect(
          [for (final page in pages) ...page.names],
          [name],
          reason: 'The names a screen reader has for it.',
        );
        if (!isPhone) {
          expect(
            pages.any((page) => page.hasFocus),
            isTrue,
            reason: 'The focus is on nothing in it that has words.',
          );
        }
        await tester.pumpWidget(const SizedBox());
        await restOf(tester);
        semantics.dispose();
      }, variant: TargetPlatformVariant({platform}));
    }
  }
}

// A page as a screen reader has it: the names it is given, without those of the pages in it, and whether the focus is on
// words in it.
class _Page {
  _Page(this.id);

  final int id;
  final List<String> names = [];
  bool hasFocus = false;
}

List<_Page> _pagesOn(WidgetTester tester) {
  final pages = <_Page>[];
  void visit(SemanticsNode node, _Page? page) {
    var inside = page;
    if (!node.isMergedIntoParent) {
      final data = node.getSemanticsData();
      final flags = data.flagsCollection;
      if (flags.scopesRoute) pages.add(inside = _Page(node.id));
      // A title in a page that has the name already is its heading.
      if (flags.namesRoute &&
          data.label.isNotEmpty &&
          (flags.scopesRoute || (inside?.names.isEmpty ?? false))) {
        inside?.names.add(data.label);
      }
      if (flags.isFocused == Tristate.isTrue &&
          [data.label, data.tooltip, data.hint].any((it) => it.isNotEmpty)) {
        inside?.hasFocus = true;
      }
    }
    node.visitChildren((child) {
      visit(child, inside);
      return true;
    });
  }

  for (final view in tester.binding.renderViews) {
    final root = view.owner?.semanticsOwner?.rootSemanticsNode;
    if (root != null) visit(root, null);
  }
  return pages;
}
