import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/src/studio/filters.dart';
import 'package:stint_core/src/studio/names_rows.dart';
import 'package:stint_core/stint_core.dart';

import 'screen.dart';

/// The old and the new name of a plant stand apart in a row: where a look set no
/// room between the columns, "Polygonum amphibium" ran into "Persicaria amphibia".
Iterable<String> namesTogether(WidgetTester tester) sync* {
  for (final rows in find.byType(NamesRows).evaluate()) {
    final words = _words(rows.renderObject!);
    for (final (i, (one, at)) in words.indexed) {
      for (final (other, there) in words.skip(i + 1)) {
        // Of one name, or on another line.
        if (one == other ||
            (at.center.dy - there.center.dy).abs() >
                math.min(at.height, there.height) / 2) {
          continue;
        }
        final apart = at.left < there.left
            ? there.left - at.right
            : at.left - there.right;
        if (apart < 7.5) {
          yield '"$one" and "$other" stand ${apart.toStringAsFixed(1)} apart';
        }
      }
    }
  }
}

// The words of [box] and where each is drawn, with the name it is of.
List<(String, Rect)> _words(RenderObject box) {
  final words = <(String, Rect)>[];
  void look(RenderObject part) {
    if (part is RenderParagraph) {
      final text = part.text.toPlainText();
      for (final word in RegExp(r'\S+').allMatches(text)) {
        for (final piece in part.getBoxesForSelection(
          TextSelection(baseOffset: word.start, extentOffset: word.end),
        )) {
          words.add((
            text,
            MatrixUtils.transformRect(
              part.getTransformTo(null),
              piece.toRect(),
            ),
          ));
        }
      }
    }
    part.visitChildren(look);
  }

  look(box);
  return words;
}

/// The fields of Filters stand in one column, or in two of which neither is half as
/// high as the other: Assignee alone stood beside a column of projects and labels,
/// with a hole under it.
Iterable<String> holesInFilters(WidgetTester tester) sync* {
  for (final row in find.byKey(FilterFields.columns).evaluate()) {
    final [one, other] = [
      for (final column in (row.widget as Row).children)
        tester.getSize(find.byWidget(column)).height,
    ];
    if (math.min(one, other) <= math.max(one, other) / 2) {
      yield 'Filters has a hole: its columns are $one and $other high';
    }
  }
}

/// The one button at the end of a new task: on a phone it is as wide as the page, and
/// from 600 wide as wide as its words, at the end. In Civic it was as wide as its
/// words on a phone too.
Iterable<String> createFaults(
  WidgetTester tester, {
  required StintWords w,
  required String design,
  required double width,
}) sync* {
  for (final node in control(w.createTask).evaluate()) {
    if (!node.getSemanticsData().flagsCollection.isButton) continue;
    final at = placeOf(node), rtl = w.language == StintLanguage.ar;
    final end = rtl ? at.left : width - at.right;
    final right = width >= 600
        ? at.width < 240 &&
              (rtl ? width - at.center.dx : at.center.dx) > width / 2
        : design == 'liquid_glass_design_ui'
        // iOS ends a sheet with a check at the end of its bar.
        ? end < 40
        : at.width > width * .85;
    if (!right) {
      yield 'the button of a new task is at ${at.left} to ${at.right}';
    }
  }
}
