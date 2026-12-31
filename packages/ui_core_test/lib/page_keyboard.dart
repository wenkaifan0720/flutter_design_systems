/// Tests for a design system's page and bottom sheet on a phone: the on-screen
/// keyboard must not cover a field or a footer, and a sheet must keep clear of
/// the status bar.
///
/// ```dart
/// testPageKeyboard(
///   app: (home) => PlannerApp(home: home),
///   page: (body) => PlannerPage(body: body),
///   overTabBar: (body) => PlannerShell(body: PlannerPage(body: body)),
///   field: const PlannerField(labelText: 'Comment'),
/// );
/// ```
library;

import 'dart:math' as math;

import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// Tests that a page leaves space for the on-screen keyboard, also above a tab
/// bar, and that a field keeps its focus and its text.
///
/// [app] puts a home page in the design system's app. [page] builds a page
/// round a body, and [overTabBar] the same above a tab bar; the page must not
/// scroll by itself. [field] is a text field.
///
/// [footerPage] builds a page that scrolls, with a footer; null if there is
/// none. The field and the footer can be up to [clearance] above the keyboard.
///
/// Tab must go through a long page to its end before it goes to what is below
/// it. An app does this with a `RawReadingOrderTraversalPolicy`. This is also
/// tested in a wide window, where [overTabBar] can have its navigation beside
/// the page.
void testPageKeyboard({
  required Widget Function(Widget home) app,
  required Widget Function(Widget body) page,
  required Widget Function(Widget body) overTabBar,
  required Widget field,
  Widget Function(Widget body, Widget footer)? footerPage,
  double clearance = 48,
}) {
  for (final (name, make) in [
    ('a page', page),
    ('a page over a tab bar', overTabBar),
  ]) {
    testWidgets('a field at the foot of $name stands over the keyboard', (
      tester,
    ) async {
      await _show(
        tester,
        app(
          make(
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.zero,
                    children: [for (var i = 0; i < 40; i++) Text('Row $i')],
                  ),
                ),
                KeyedSubtree(key: _field, child: field),
              ],
            ),
          ),
        ),
      );
      final line = find.descendant(
        of: find.byKey(_field),
        matching: find.byType(EditableText),
      );
      await tester.enterText(line, 'Half a line');
      await tester.pumpAndSettle();
      final rest = tester.getRect(find.byKey(_field));
      final focus = FocusManager.instance.primaryFocus;

      for (final height in _rise) {
        await _raise(tester, height);
        expect(
          tester.getRect(find.byKey(_field)).bottom,
          lessThanOrEqualTo(_window.height - height + _slack),
          reason: 'A keyboard $height high covers the field.',
        );
      }
      await tester.pumpAndSettle();
      final up = tester.getRect(find.byKey(_field));
      expect(
        up.bottom,
        greaterThanOrEqualTo(_window.height - _keyboard - clearance),
        reason: 'The page makes more room than the keyboard takes.',
      );
      expect(up.height, moreOrLessEquals(rest.height, epsilon: _slack));
      expect(
        FocusManager.instance.primaryFocus,
        same(focus),
        reason: 'The field loses the focus as the keyboard comes up.',
      );
      expect(tester.widget<EditableText>(line).controller.text, 'Half a line');

      await _raise(tester, 0);
      await tester.pumpAndSettle();
      expect(tester.getRect(find.byKey(_field)), rest);
    });
  }

  final longPage =
      footerPage ??
      (body, footer) => page(
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: SingleChildScrollView(child: body)),
            footer,
          ],
        ),
      );
  Widget overBar(Widget body, Widget footer) => overTabBar(
    Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: SingleChildScrollView(child: body)),
        footer,
      ],
    ),
  );
  for (final (name, window, make) in [
    ('on a phone', _window, longPage),
    ('on a computer', const Size(1440, 900), longPage),
    ('on a phone, over a tab bar', _window, overBar),
    ('on a computer, beside the navigation', const Size(1440, 900), overBar),
  ]) {
    testWidgets('Tab goes through a long page before its footer, $name', (
      tester,
    ) async {
      final places = [for (var i = 0; i < 16; i++) 'line $i', 'footer'];
      final nodes = {
        for (final place in places) place: FocusNode(debugLabel: place),
      };
      addTearDown(() {
        for (final node in nodes.values) {
          node.dispose();
        }
      });
      Widget stop(String place) => Focus(
        focusNode: nodes[place],
        child: SizedBox(height: 80, child: Text(place)),
      );
      await _show(
        tester,
        app(
          make(
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final place in places)
                  if (place != 'footer') ...[
                    stop(place),
                    // As much text as fills the window, after one of them.
                    SizedBox(height: place == 'line 7' ? 1000 : 24),
                  ],
              ],
            ),
            stop('footer'),
          ),
        ),
        window: window,
      );
      nodes[places.first]!.requestFocus();
      await tester.pumpAndSettle();
      String? here() => nodes.entries
          .where((entry) => entry.value.hasPrimaryFocus)
          .firstOrNull
          ?.key;
      final way = [here()];
      for (var i = 1; i < places.length; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        way.add(here());
      }
      expect(way, places);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      final back = [here()];
      for (var i = 1; i < places.length; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        back.add(here());
      }
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      expect(back, places.reversed);
    });
  }

  if (footerPage == null) return;
  testWidgets("a page's footer stands over the keyboard, and the line typed "
      'on over the footer', (tester) async {
    await _show(
      tester,
      app(
        footerPage(
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < 40; i++)
                SizedBox(height: 40, child: Text('$i')),
              KeyedSubtree(key: _field, child: field),
            ],
          ),
          const SizedBox(key: _footer, height: 40, child: Text('Save')),
        ),
      ),
    );
    final line = find.descendant(
      of: find.byKey(_field, skipOffstage: false),
      matching: find.byType(EditableText, skipOffstage: false),
      skipOffstage: false,
    );
    await tester.ensureVisible(line);
    await tester.pumpAndSettle();
    await tester.showKeyboard(line);
    for (final height in _rise) {
      await _raise(tester, height);
    }
    await tester.pumpAndSettle();
    final edge = _window.height - _keyboard;
    final foot = tester.getRect(find.byKey(_footer));
    expect(foot.bottom, inInclusiveRange(edge - clearance, edge + _slack));
    expect(
      tester.getRect(line).bottom,
      lessThanOrEqualTo(foot.top + _slack),
      reason: 'The footer covers the line being typed on.',
    );
  });
}

/// Tests that a bottom sheet with a long form keeps clear of a phone's status
/// bar, and that the keyboard doesn't cover its field.
///
/// [app] puts a home page in the design system's app. [open] opens the bottom
/// sheet with what `builder` builds, which contains [field], a text field. A
/// tap in the status bar must close the sheet.
///
/// ```dart
/// testSheetKeyboard(
///   app: (home) => PlannerApp(home: home),
///   open: (context, builder) => showPlannerSheet<void>(
///     context: context,
///     title: const Text('New task'),
///     builder: builder,
///   ),
///   field: const PlannerField(labelText: 'Title'),
/// );
/// ```
void testSheetKeyboard({
  required Widget Function(Widget home) app,
  required void Function(BuildContext context, WidgetBuilder builder) open,
  required Widget field,
}) {
  testWidgets('a sheet with a long form keeps clear of the status bar, and its '
      'field of the keyboard', (tester) async {
    await _show(tester, app(const SizedBox.expand(key: _page)));
    open(
      tester.element(find.byKey(_page)),
      (_) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          KeyedSubtree(key: _field, child: field),
          for (var i = 0; i < 40; i++) SizedBox(height: 40, child: Text('$i')),
        ],
      ),
    );
    await tester.pumpAndSettle();

    void keepsClear() {
      for (final element in find.byType(RichText).evaluate()) {
        final box = element.renderObject! as RenderBox;
        final hit = find
            .byElementPredicate((other) => other == element)
            .hitTestable();
        if (hit.evaluate().isEmpty) continue;
        expect(
          box.localToGlobal(Offset.zero).dy,
          greaterThanOrEqualTo(_top - _slack),
          reason:
              '"${(element.widget as RichText).text.toPlainText()}" stands '
              'under the status bar.',
        );
      }
    }

    keepsClear();
    final line = find.descendant(
      of: find.byKey(_field),
      matching: find.byType(EditableText),
    );
    await tester.showKeyboard(line);
    for (final height in _rise) {
      await _raise(tester, height);
    }
    await tester.pumpAndSettle();
    keepsClear();
    expect(
      tester.getRect(line).bottom,
      lessThanOrEqualTo(_window.height - _keyboard + _slack),
      reason: 'The keyboard covers the field.',
    );

    await _raise(tester, 0);
    await tester.pumpAndSettle();
    await tester.tapAt(Offset(_window.width / 2, _top - 6));
    await tester.pumpAndSettle();
    expect(
      find.byKey(_field),
      findsNothing,
      reason: 'The sheet stands in the status bar.',
    );
  });
}

const _field = ValueKey<String>('ui_core_test field');
const _page = ValueKey<String>('ui_core_test page');
const _footer = ValueKey<String>('ui_core_test footer');
const _window = Size(402, 874);
const double _home = 34;
const double _top = 62;
const double _keyboard = 328;
const double _slack = .5;

// The keyboard on its way up, as an iPhone tells it.
const List<double> _rise = [20, 90, 200, 300, _keyboard];

Future<void> _show(
  WidgetTester tester,
  Widget app, {
  Size window = _window,
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = window
    ..padding = const FakeViewPadding(top: _top, bottom: _home)
    ..viewPadding = const FakeViewPadding(top: _top, bottom: _home);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(app);
  await tester.pumpAndSettle();
}

// One frame with a keyboard [height] high: what it covers of the home
// indicator's room is no padding any more.
Future<void> _raise(WidgetTester tester, double height) async {
  tester.view
    ..viewInsets = FakeViewPadding(bottom: height)
    ..padding = FakeViewPadding(top: _top, bottom: math.max(0, _home - height));
  await tester.pump();
}
