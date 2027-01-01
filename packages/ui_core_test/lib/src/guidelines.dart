/// Some of the checks as Flutter's accessibility guidelines, beside
/// `androidTapTargetGuideline` and `labeledTapTargetGuideline`.
///
/// ```dart
/// await expectLater(tester, meetsGuideline(checkableRoleGuideline));
/// ```
///
/// Each checks the screen of every view. For the other checks, or for only one
/// widget, use `tester.runDesignCheck`.
library;

// Flutter keeps MinimumTapTargetGuideline for tests, which is what this is for.
// ignore_for_file: invalid_use_of_visible_for_testing_member

import 'dart:async';

import 'package:flutter/foundation.dart' show precisionErrorTolerance;
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart'
    show RawDateField, RawDateTimeField, RawTimeField, RawTimeRangeField;

import 'checks.dart';

/// A check as an [AccessibilityGuideline]. It fails with the problems that
/// [run] finds in any view.
class DesignCheckGuideline extends AccessibilityGuideline {
  /// Creates a guideline from a check.
  const DesignCheckGuideline({required this.description, required this.run});

  @override
  final String description;

  /// Runs the check on `screen`, the topmost widget of a view.
  final FutureOr<DesignReport> Function(
    WidgetTester tester,
    BuildContext screen,
  )
  run;

  @override
  Future<Evaluation> evaluate(WidgetTester tester) async {
    final problems = <String>[];
    for (final screen in _screens(tester)) {
      problems.addAll((await run(tester, screen)).problems);
    }
    return problems.isEmpty
        ? const Evaluation.pass()
        : Evaluation.fail(problems.join('\n'));
  }
}

/// Flutter's [MinimumTapTargetGuideline], for a screen with a [RawDateField], a
/// [RawTimeField], a [RawDateTimeField] or a [RawTimeRangeField] too.
///
/// In such a field, a day or an hour is narrower than [size], but the whole
/// field is one tap target. So the field must have the [size], and the day or
/// hour isn't checked.
///
/// ```dart
/// await expectLater(
///   tester,
///   meetsGuideline(const DesignTapTargetGuideline(size: Size.square(40))),
/// );
/// ```
///
/// It checks the size that a screen reader sees. [tapTargetReachGuideline]
/// checks where a tap works.
class DesignTapTargetGuideline extends MinimumTapTargetGuideline {
  /// Creates a guideline for the smallest [size]. [link] is shown when it
  /// fails.
  const DesignTapTargetGuideline({
    required super.size,
    super.link =
        'https://www.w3.org/WAI/WCAG22/Understanding/target-size-minimum',
  });

  @override
  Future<Evaluation> evaluate(WidgetTester tester) async {
    var fields = const Evaluation.pass();
    final parts = <SemanticsNode>{};
    for (final element in collectAllElementsFrom(
      tester.binding.rootElement!,
      skipOffstage: false,
    )) {
      if (!_isTyped(element.widget)) continue;
      // A day and a time in one frame are one field, and so are two times.
      if (element.findAncestorWidgetOfExactType<RawDateTimeField>() != null ||
          element.findAncestorWidgetOfExactType<RawTimeRangeField>() != null) {
        continue;
      }
      final box = element.renderObject;
      final field = box?.debugSemantics;
      if (box is! RenderBox || field == null) continue;
      var takesTaps = false;
      bool visit(SemanticsNode node) {
        final data = node.getSemanticsData();
        final flags = data.flagsCollection;
        if (!flags.isButton &&
            !flags.isTextField &&
            data.hasAction(SemanticsAction.tap)) {
          parts.add(node);
          takesTaps = true;
        }
        node.visitChildren(visit);
        return true;
      }

      visit(field);
      if (takesTaps &&
          (box.size.width < size.width - precisionErrorTolerance ||
              box.size.height < size.height - precisionErrorTolerance)) {
        fields += Evaluation.fail(
          '$field: expected a typed field of at least $size, one target for '
          'all its parts, but found ${box.size}\n'
          'See also: $link',
        );
      }
    }
    return fields + await _Others(this, parts).evaluate(tester);
  }
}

bool _isTyped(Widget widget) =>
    widget is RawDateField ||
    widget is RawTimeField ||
    widget is RawDateTimeField ||
    widget is RawTimeRangeField;

// [of], with [parts] left out.
class _Others extends MinimumTapTargetGuideline {
  _Others(this.of, this.parts) : super(size: of.size, link: of.link);

  final MinimumTapTargetGuideline of;
  final Set<SemanticsNode> parts;

  @override
  bool shouldSkipNode(SemanticsNode node) =>
      parts.contains(node) || of.shouldSkipNode(node);
}

// The topmost widget of each view: the one whose box the view holds.
List<BuildContext> _screens(WidgetTester tester) {
  final found = <BuildContext>[];
  final roots = <RenderObject>{};
  for (final element in collectAllElementsFrom(
    tester.binding.rootElement!,
    skipOffstage: false,
  )) {
    final box = element.renderObject;
    if (box is RenderBox && box.parent is RenderView && roots.add(box)) {
      found.add(element);
    }
  }
  return found;
}

/// Checkboxes, radio buttons and switches tell a screen reader what they are
/// ([DesignCheckableCheck]).
const AccessibilityGuideline checkableRoleGuideline = DesignCheckGuideline(
  description:
      'Each checkbox, radio and switch says what it is: no button beside a '
      'checked or toggled state, and a radio says whether it is checked.',
  run: _checkable,
);

/// A screen reader reaches each control in a field and reads the label once
/// ([DesignFieldSemanticsCheck]). It checks fields built with a
/// `RawInputDecorator`, and date and time fields.
const AccessibilityGuideline fieldSemanticsGuideline = DesignCheckGuideline(
  description:
      "Each control inside a field has a node of its own that takes a tap, "
      "and the field's label is read once.",
  run: _fieldSemantics,
);

/// Each text field has a name for a screen reader ([DesignTextFieldNameCheck]).
const AccessibilityGuideline textFieldNameGuideline = DesignCheckGuideline(
  description:
      'Each text field says a name (a label, a hint or a tooltip) on its own '
      'node.',
  run: _textFieldName,
);

/// Each tap target is large enough where a tap really works
/// ([DesignTapTargetCheck]). Flutter's own guidelines look only at the size
/// that a screen reader sees.
const AccessibilityGuideline tapTargetReachGuideline = DesignCheckGuideline(
  description:
      'Each tap target takes a tap over at least the minimum size for its '
      'input, and a screen reader outlines no more than a tap reaches.',
  run: _tapTarget,
);

/// The mouse cursor over each control says that it can be used
/// ([DesignCursorCheck]).
const AccessibilityGuideline cursorGuideline = DesignCheckGuideline(
  description:
      'Each control shows the click cursor where it takes a click, and a '
      'text field the text cursor.',
  run: _cursor,
);

/// Each label and icon is centred vertically in its control
/// ([DesignLabelCheck]). Load the app's fonts first.
const AccessibilityGuideline labelPlacementGuideline = DesignCheckGuideline(
  description:
      "Each control's text and icon sit on the middle of its visible box, as "
      'they are drawn.',
  run: _label,
);

/// A screen reader reads each tooltip together with its control
/// ([DesignTooltipNodeCheck]).
const AccessibilityGuideline tooltipNodeGuideline = DesignCheckGuideline(
  description:
      "Each tooltip is on its control's own node, so a screen reader reads "
      'them as one.',
  run: _tooltipNode,
);

/// Each open list is below its field if there is enough space
/// ([DesignListSideCheck]).
const AccessibilityGuideline listSideGuideline = DesignCheckGuideline(
  description:
      'Each open list that asks for below opens below its field while the '
      'room below holds it.',
  run: _listSide,
);

/// Each open popover, menu, sheet and dialog fits on the screen, with nothing
/// cut off ([DesignOverlayCheck]).
const AccessibilityGuideline overlayGuideline = DesignCheckGuideline(
  description:
      'Each open popover, menu, list, sheet and dialog stands on the screen, '
      'nothing in it cut.',
  run: _overlay,
);

/// No row or column overflows ([DesignOverflowCheck]). Check it with larger
/// text too.
const AccessibilityGuideline overflowGuideline = DesignCheckGuideline(
  description: 'No row or column holds more than it has room for.',
  run: _overflow,
);

/// A screen reader reaches each control on its own, such as a menu button in a
/// row ([DesignControlNodesCheck]).
const AccessibilityGuideline controlNodesGuideline = DesignCheckGuideline(
  description:
      'Each control keeps a node of its own that a tap through the semantics '
      'tree reaches.',
  run: _controlNodes,
);

DesignReport _controlNodes(WidgetTester tester, BuildContext screen) =>
    const DesignControlNodesCheck(label: 'Screen').check(screen);

DesignReport _overlay(WidgetTester tester, BuildContext screen) =>
    const DesignOverlayCheck(label: 'Screen').check(screen);

DesignReport _overflow(WidgetTester tester, BuildContext screen) =>
    const DesignOverflowCheck(label: 'Screen').check(screen);

DesignReport _tooltipNode(WidgetTester tester, BuildContext screen) =>
    const DesignTooltipNodeCheck(label: 'Screen').check(screen);

DesignReport _listSide(WidgetTester tester, BuildContext screen) =>
    const DesignListSideCheck(label: 'Screen').check(screen);

DesignReport _checkable(WidgetTester tester, BuildContext screen) =>
    const DesignCheckableCheck(label: 'Screen').check(screen);

DesignReport _fieldSemantics(WidgetTester tester, BuildContext screen) =>
    const DesignFieldSemanticsCheck(label: 'Screen').check(screen);

DesignReport _textFieldName(WidgetTester tester, BuildContext screen) =>
    const DesignTextFieldNameCheck(label: 'Screen').check(screen);

DesignReport _tapTarget(WidgetTester tester, BuildContext screen) =>
    const DesignTapTargetCheck(label: 'Screen').check(screen);

DesignReport _cursor(WidgetTester tester, BuildContext screen) =>
    const DesignCursorCheck(label: 'Screen').check(screen);

Future<DesignReport> _label(WidgetTester tester, BuildContext screen) =>
    const DesignLabelCheck(label: 'Screen')
        .check(screen, runAsync: tester.runAsync);
