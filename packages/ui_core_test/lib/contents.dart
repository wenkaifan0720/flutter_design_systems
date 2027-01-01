/// Tests of the list "On this page" ([testContents]).
///
/// ```dart
/// testContents(
///   app: (home) => PlannerApp(home: home),
///   contents: (page) => PlannerContents(child: page),
///   heading: PlannerSectionTitle.new,
///   pagePadding: 16,
/// );
/// ```
library;

import 'dart:ui' show Tristate;

import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// Tests a list of the headings of a page, such as one drawn with `RawContents`
/// of ui_core: where it stands on a computer and on a phone, in both reading
/// directions, that it marks what is read and goes there by mouse, finger and
/// keys, what a screen reader hears, and that large text has room.
///
/// [app] puts a home page in the design system's app. [contents] puts the list
/// beside a page, and [heading] builds a title that the list finds by itself.
/// [pagePadding] is the space that the design system's pages have beside their
/// text on a phone. [widthStep] is for a design system that stands on a grid,
/// such as the cells of a terminal: its list ends within a step of the edge.
void testContents({
  required Widget Function(Widget home) app,
  required Widget Function(Widget page) contents,
  required Widget Function(String title) heading,
  required double pagePadding,
  double widthStep = 1,
}) {
  Future<void> show(
    WidgetTester tester,
    Size window, {
    TextDirection textDirection = TextDirection.ltr,
    double textScale = 1,
    bool isInset = false,
  }) async {
    final padding = EdgeInsets.symmetric(horizontal: pagePadding);
    tester.view
      ..physicalSize = window
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      app(
        Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(textScale)),
            child: Directionality(
              textDirection: textDirection,
              child: Padding(
                padding: isInset ? padding : EdgeInsets.zero,
                child: contents(
                  SingleChildScrollView(
                    child: Padding(
                      padding: isInset ? EdgeInsets.zero : padding,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (final title in _titles) ...[
                            heading(title),
                            const Text('What it does.'),
                            const SizedBox(height: 700),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  for (final textDirection in TextDirection.values) {
    final isLtr = textDirection == TextDirection.ltr;

    testWidgets(
      'the contents stand beside a wide page, ${textDirection.name}',
      (tester) async {
        final semantics = tester.ensureSemantics();
        await show(tester, const Size(1280, 800), textDirection: textDirection);
        expect(
          _links(),
          _titles,
          reason: 'The links that a screen reader has.',
        );
        expect(_read(), _titles.first);
        final link = _rectOf(tester, _link(_titles[1])),
            page = tester.getRect(find.byType(SingleChildScrollView).first);
        expect(
          isLtr ? link.left >= page.right : link.right <= page.left,
          isTrue,
          reason: 'The list at $link is on the page at $page.',
        );
        await tester.tapAt(link.center, kind: PointerDeviceKind.mouse);
        await tester.pumpAndSettle();
        expect(_read(), _titles[1], reason: 'A click marks it.');
        expect(
          _rectOf(tester, _headingOf(_titles[1])).top,
          inInclusiveRange(0, 200),
          reason: 'A click goes to the heading.',
        );
        semantics.dispose();
      },
    );

    testWidgets(
      'a button opens them above a narrow page, ${textDirection.name}',
      (tester) async {
        final semantics = tester.ensureSemantics();
        await show(tester, const Size(390, 760), textDirection: textDirection);
        expect(_links(), isEmpty);
        final button = _button();
        expect(button.getSemanticsData().label, contains(_titles.first));
        expect(
          button.getSemanticsData().flagsCollection.isExpanded,
          Tristate.isFalse,
        );
        final words = tester.getRect(find.text(_name));
        expect(
          isLtr ? words.left : 390 - words.right,
          moreOrLessEquals(pagePadding, epsilon: 1),
          reason: 'The text in the button begins where that of the page does.',
        );
        await tester.tapAt(_rectOf(tester, button).center);
        await tester.pumpAndSettle();
        expect(_links(), _titles);
        expect(_read(), _titles.first);
        final link = _rectOf(tester, _link(_titles[1]));
        expect(link.left, inInclusiveRange(pagePadding, pagePadding + 16));
        expect(
          390 - link.right,
          moreOrLessEquals(link.left, epsilon: widthStep),
          reason: 'The list has the edges of the page.',
        );
        expect(link.height, greaterThanOrEqualTo(24));
        await tester.tapAt(link.center);
        await tester.pumpAndSettle();
        expect(_links(), isEmpty, reason: 'It closes as it goes there.');
        expect(_button().getSemanticsData().label, contains(_titles[1]));
        semantics.dispose();
      },
    );
  }

  testWidgets('the contents have the edges of a page inset by its scaffold', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await show(tester, const Size(390, 760), isInset: true);
    expect(
      tester.getRect(find.text(_name)).left,
      moreOrLessEquals(pagePadding, epsilon: 1),
      reason: 'The text in the button begins where that of the page does.',
    );
    await tester.tapAt(_rectOf(tester, _button()).center);
    await tester.pumpAndSettle();
    final link = _rectOf(tester, _link(_titles[1]));
    expect(link.left, inInclusiveRange(pagePadding, pagePadding + 16));
    expect(
      390 - link.right,
      moreOrLessEquals(link.left, epsilon: widthStep),
      reason: 'The list has the edges of the page.',
    );
    semantics.dispose();
  });

  testWidgets('the keys open the contents and go to a heading', (tester) async {
    final semantics = tester.ensureSemantics();
    await show(tester, const Size(390, 760));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(_links(), _titles);
    for (var i = 0; i < _titles.length && !_hasFocus(_titles[1]); i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
    }
    expect(_hasFocus(_titles[1]), isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(_links(), isEmpty);
    expect(_button().getSemanticsData().label, contains(_titles[1]));
    semantics.dispose();
  });

  testWidgets('the contents have room for large text', (tester) async {
    final semantics = tester.ensureSemantics();
    for (final width in [320.0, 390.0, 1280.0]) {
      await show(tester, Size(width, 760), textScale: 2);
      if (_links().isEmpty) {
        await tester.tapAt(_rectOf(tester, _button()).center);
        await tester.pumpAndSettle();
      }
      expect(_links(), _titles, reason: 'In a window of $width.');
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
    }
    semantics.dispose();
  });
}

const List<String> _titles = [
  'Account',
  'Display',
  'Notifications from people outside your team',
  'Billing',
];

const String _name = 'On this page';

List<SemanticsNode> _nodes(bool Function(SemanticsNode node) test) =>
    find.semantics.byPredicate(test).evaluate().toList();

Iterable<SemanticsNode> _linkNodes() => _nodes(
  (node) =>
      node.flagsCollection.isLink &&
      _titles.contains(node.getSemanticsData().label),
);

List<String> _links() => [
  for (final node in _linkNodes()) node.getSemanticsData().label,
];

SemanticsNode _link(String title) =>
    _linkNodes().singleWhere((node) => node.getSemanticsData().label == title);

// The title of the link that is marked as the one that is read.
String _read() => _linkNodes()
    .singleWhere((node) => node.flagsCollection.isSelected == Tristate.isTrue)
    .getSemanticsData()
    .label;

bool _hasFocus(String title) =>
    _link(title).flagsCollection.isFocused == Tristate.isTrue;

SemanticsNode _button() => _nodes(
  (node) =>
      node.flagsCollection.isButton &&
      node.getSemanticsData().label.startsWith(_name),
).single;

SemanticsNode _headingOf(String title) => _nodes(
  (node) =>
      !node.flagsCollection.isLink && node.getSemanticsData().label == title,
).first;

Rect _rectOf(WidgetTester tester, SemanticsNode node) {
  var rect = node.rect;
  for (SemanticsNode? at = node; at != null; at = at.parent) {
    final transform = at.transform;
    if (transform != null) rect = MatrixUtils.transformRect(transform, rect);
  }
  return rect;
}
