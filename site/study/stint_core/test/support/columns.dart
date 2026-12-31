import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_core/studio.dart';

import 'screen.dart';
import 'sizes.dart';

// How far the first line of a page may stand from its title where nothing is
// drawn at either edge: a title stands after a mark, words on a card further in
// than the title over them.
const _near = 64.0;

// The parts of a page: the open item, the list where it is the page, and the
// page itself where it has no parts. What belongs to a page keeps to the end.
List<Element> _parts() {
  final parts = <Element>[];
  for (final element in find.byType(StintPane).evaluate()) {
    final kind = (element.widget as StintPane).kind;
    if (kind == StintPaneKind.side) continue;
    var whole = true;
    void visit(Element under) {
      if (under.widget case StintPane(:final kind)
          when kind != StintPaneKind.body && kind != StintPaneKind.side) {
        whole = false;
      }
      if (whole) under.visitChildren(visit);
    }

    element.visitChildren(visit);
    final width = (element.renderObject! as RenderBox).size.width;
    if (whole && (kind != StintPaneKind.list || width > 720)) {
      parts.add(element);
    }
  }
  return parts;
}

Rect _placed(RenderBox box) =>
    MatrixUtils.transformRect(box.getTransformTo(null), Offset.zero & box.size);

Rect _round(Iterable<Rect> places) =>
    places.reduce((a, b) => a.expandToInclude(b));

// The words and the signs of a [part], the picture of who a talk is with, and the
// keys one can press in it, without what lies over it, a menu, a dialog, a notice,
// and without the panes in it.
List<(Rect, String?)> _things(WidgetTester tester, Element part) {
  final room = _placed(part.renderObject! as RenderBox);
  final things = <(Rect, String?)>[];
  // The panes in it, and none it lies in.
  final sides = <RenderObject?>{};
  void inIt(Element element) {
    if (element.widget is StintPane) sides.add(element.renderObject);
    element.visitChildren(inIt);
  }

  part.visitChildren(inIt);
  void visit(Element element, Rect shown) {
    final name = '${element.widget.runtimeType}';
    if (name.contains('Toast') && !name.contains('Toaster') ||
        name.contains('SnackBar') ||
        element.widget is StintPane) {
      return;
    }
    if (element.widget is TalkFace) {
      final place = _placed(element.renderObject! as RenderBox);
      if (shown.contains(place.center)) things.add((place, null));
    }
    if (element is RenderObjectElement) {
      switch (element.renderObject) {
        case final RenderAbstractViewport view:
          shown = shown.intersect(_placed(view as RenderBox));
        case final RenderParagraph text when text.hasSize:
          final place = _placed(text), said = text.text.toPlainText();
          if (said.trim().isNotEmpty && shown.contains(place.center)) {
            things.add((place, said));
          }
        case _:
      }
    }
    element.debugVisitOnstageChildren((child) => visit(child, shown));
  }

  part.debugVisitOnstageChildren((child) => visit(child, room));
  bool within(Offset at) {
    var found = false;
    for (final entry in tester.hitTestOnBinding(at).path) {
      RenderObject? target = switch (entry.target) {
        final RenderObject target => target,
        _ => null,
      };
      // Not what stands in a pane of its own at the page's end.
      while (target != null && target != part.renderObject) {
        if (sides.contains(target)) return false;
        target = target.parent;
      }
      found = found || target != null;
    }
    return found;
  }

  for (final node in heard(tester)) {
    final data = node.getSemanticsData();
    if (!data.hasAction(SemanticsAction.tap) &&
            !data.flagsCollection.isTextField ||
        // Scrolled out, it lies under the head.
        data.flagsCollection.isHidden) {
      continue;
    }
    final place = placeOf(node);
    if (room.contains(place.center) &&
        place.width < room.width - 8 &&
        within(place.center)) {
      things.add((place, null));
    }
  }
  return things;
}

// What is wrong with where a [page] stands in a wide [room], where that is far from
// the middle.
String? _aside(Rect room, Rect page) {
  final before = page.left - room.left, after = room.right - page.right;
  if (room.width <= 1300 || (after - before).abs() <= 400) return null;
  return 'stands ${before.round()} from the start and ${after.round()} from the '
      'end of its room';
}

/// What is wrong with how the head of the page and what stands under it share a
/// column, in each part of the page.
Iterable<String> columnFaults(WidgetTester tester) sync* {
  for (final part in _parts()) {
    final room = _placed(part.renderObject! as RenderBox);
    String at(double place) => (place - room.left).round().toString();
    final things = _things(tester, part);
    final said = [
      for (final (place, words) in things)
        if (words != null) (place, words),
    ];
    if (said.isEmpty) continue;
    // A page under a dialog is the one before it: nothing in it can be pressed.
    if (!things.any((thing) => thing.$2 == null)) continue;
    final (title, words) = said.reduce((a, b) {
      final over = a.$1.top - b.$1.top;
      return over.abs() < 4
          ? (a.$1.left <= b.$1.left ? a : b)
          : (over < 0 ? a : b);
    });
    final name = '"$words"';

    // A talk and its field, and what stands beside them, begin and end where the
    // head does. The sign at the head's end may have room round it.
    final talks = find
        .descendant(
          of: find.byElementPredicate((element) => element == part),
          matching: find.byType(TalkColumn),
        )
        .evaluate();
    if (talks.isNotEmpty) {
      final column = _round([
        for (final talk in talks)
          _placed(
            find
                    .descendant(
                      of: find.byElementPredicate((e) => e == talk),
                      matching: find.byType(ConstrainedBox),
                    )
                    .evaluate()
                    .first
                    .renderObject!
                as RenderBox,
          ),
      ]);
      // What stands over the talk's own room is the head.
      final top = [
        for (final talk in talks)
          _placed(
            (talk.findAncestorRenderObjectOfType<RenderAbstractViewport>() ??
                    talk.renderObject!)
                as RenderBox,
          ).top,
      ].reduce(math.min);
      final head = _round([
        title,
        for (final (place, _) in things)
          if (place.center.dy < top) place,
      ]);
      final beside = [
        for (final (place, _) in things)
          if (place.center.dy > top && place.left > column.right) place,
      ];
      final whole = beside.isEmpty
          ? column
          : column.expandToInclude(_round(beside));
      // A head without a sign at its end, as the dots are, ends with its words.
      final signed = things.any(
        (thing) =>
            thing.$2 == null &&
            thing.$1.center.dy < top &&
            thing.$1.width < 64 &&
            thing.$1.right > head.right - 1 &&
            // A view's name is none.
            !things.any(
              (said) => said.$2 != null && thing.$1.contains(said.$1.center),
            ),
      );
      if ((whole.left - head.left).abs() > 24 ||
          head.right > whole.right + 28 ||
          signed && head.right < whole.right - 28) {
        yield 'column: the talk under $name stands from ${at(whole.left)} to '
            '${at(whole.right)}, the head from ${at(head.left)} to '
            '${at(head.right)} of ${room.width.round()}';
        continue;
      }
      final page = head.expandToInclude(whole);
      if (_aside(room, page) case final fault?) {
        yield 'column: the page of $name $fault';
      }
      continue;
    }

    final head = _round([
      for (final (place, _) in things)
        if (place.center.dy >= title.top - 8 &&
            place.center.dy <= title.bottom + 8)
          place,
    ]);
    final under = [
      for (final (place, _) in things)
        if (place.top > title.bottom + 8) place,
    ];
    if (under.isEmpty) continue;
    final content = _round(under);
    // A head without anything at its end is as wide as the room lets it be.
    final middle = head.width > room.width / 2
        ? head.center.dx
        : room.center.dx;
    if ((content.left - head.left).abs() > _near &&
        (content.center.dx - middle).abs() > _near) {
      yield 'column: $name begins at ${at(head.left)}, what stands under it '
          'from ${at(content.left)} to ${at(content.right)} of '
          '${room.width.round()}';
      continue;
    }
    final whole = head.expandToInclude(content);
    if (_aside(room, whole) case final fault?) {
      yield 'column: the page of $name $fault';
    }
  }
}

/// In a wide window the head of a page and what stands under it are one column: a
/// talk and its field begin and end where the head does; on the other pages they
/// begin on one line, or what is narrower, a form, stands in the middle; and no
/// page is left at the window's start. Every page and every state one can reach at
/// 2560, every page at 1920, the chats at 1440 too; and, where [fold] names the key
/// that folds the side list, the pages with it folded.
///
/// [unless] holds what a look does otherwise on purpose: a piece of the line that
/// says it, and the reason.
void checkColumns(
  StudioTester studio, {
  Map<String, String> unless = const {},
  Pattern? fold,
}) {
  const w = StintWords();
  testWidgets('what a key at the end of a page opens ends where the key does', (
    tester,
  ) async {
    final faults = <String>[];
    await mouseOn(tester, 2560);
    for (final (name, query, label) in <(String, String, Pattern)>[
      ('the filters', 'tasks', starting(w.filters)),
      ('the dots of a chat', 'chat&id=noor', w.more),
    ]) {
      await studio.open(tester, 'page=$query', width: 2560, height: 1100);
      final key = placeOf(control(label).evaluate().last);
      final page = {for (final word in wordsOn(tester, [])) word.layer};
      await press(tester, label);
      final opened = [
        for (final word in wordsOn(tester, []))
          if (!page.contains(word.layer)) word.box,
      ];
      expect(opened, isNotEmpty, reason: '$name open nothing');
      final place = _round(opened);
      if (place.right > key.right + 1 && !unless.keys.any(name.contains)) {
        faults.add(
          '$name open to ${place.right.round()}, their key ends at '
          '${key.right.round()}',
        );
      }
    }
    expect(faults, isEmpty, reason: faults.join('\n'));
  }, variant: deviceAt(2560));

  testWidgets('head and content share a column in wide windows', (
    tester,
  ) async {
    final faults = <String, List<String>>{};
    await mouseOn(tester, 2560);
    for (final (name, query, presses) in statesOf(w)) {
      void look(String where) {
        for (final fault in columnFaults(tester)) {
          if (unless.keys.any(fault.contains)) continue;
          (faults[fault] ??= []).add('$name$where');
        }
      }

      await studio.open(
        tester,
        'page=$query',
        width: 2560,
        height: 1100,
        step: 300,
      );
      var there = true;
      for (final label in presses) {
        if (control(label).evaluate().isEmpty) {
          there = false;
          break;
        }
        await press(tester, label, step: 300);
      }
      if (!there) continue;
      look(' at 2560');
      if (presses.isNotEmpty) continue;
      // The same page, its window made narrower, and its side list folded.
      for (final width in [1920.0, if (query.startsWith('chat')) 1440.0]) {
        studio.resize(tester, width, 1100);
        await settle(tester, 900, 300);
        look(' at ${width.round()}');
      }
      if (fold != null) {
        studio.resize(tester, 2560, 1100);
        await settle(tester, 900, 300);
        await press(tester, fold, step: 300);
        look(' at 2560, the side list folded');
      }
    }
    expect(
      faults,
      isEmpty,
      reason: [
        for (final MapEntry(key: fault, value: states) in faults.entries)
          '$fault (${states.join('; ')})',
      ].join('\n'),
    );
  }, variant: deviceAt(2560));
}
