/// A test for a design system's toasts: a toast must be as wide as its message
/// and its action need, up to a maximum width.
///
/// ```dart
/// testToast(
///   app: (home) => PlannerApp(home: home),
///   show: (context, message, action) => showPlannerToast(
///     context,
///     message,
///     actionLabel: action,
///     onAction: () {},
///   ),
///   showWithoutAction: showPlannerToast,
/// );
/// ```
library;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

/// Tests that a toast with a short message is narrower than one with a long
/// message, and that a long message wraps, on a phone and on a computer.
///
/// [app] puts a home page in the design system's app, with its `RawToaster`.
/// [show] shows a toast with a message and an action.
///
/// [oneWidth] returns whether all toasts have the same width in a window, such
/// as `(window) => window < 600` for a bar across a phone.
///
/// [showWithoutAction] shows a toast with a message alone. With it, the test
/// also checks that such a toast has as much room after its text as before its
/// first part, an icon for instance.
void testToast({
  required Widget Function(Widget home) app,
  required void Function(BuildContext context, String message, String action)
  show,
  void Function(BuildContext context, String message)? showWithoutAction,
  bool Function(double window)? oneWidth,
}) {
  for (final window in const [402.0, 1200.0]) {
    if (showWithoutAction != null) {
      testWidgets('a toast without an action has as much room after its text '
          'as before it, in a window ${window.round()} wide', (tester) async {
        tester.view
          ..physicalSize = Size(window, 900)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(app(const SizedBox.expand(key: _page)));
        await tester.pump();
        showWithoutAction(tester.element(find.byKey(_page)), _short);
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        await tester.pump(const Duration(seconds: 1));
        expect(tester.takeException(), isNull);
        final (:before, :after) = _room(tester, _short);
        expect(
          after,
          greaterThanOrEqualTo(before - .5),
          reason:
              'It has $before pixels before its first part and $after after '
              'its text.',
        );
        await tester.pumpWidget(const SizedBox());
      });
    }
    testWidgets('a toast is as wide as its words need, in a window '
        '${window.round()} wide', (tester) async {
      tester.view
        ..physicalSize = Size(window, 900)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      // How far it reaches, from its words to its last key, and how high its
      // words are.
      Future<(double, double)> shown(String message) async {
        await tester.pumpWidget(app(const SizedBox.expand(key: _page)));
        await tester.pump();
        show(tester.element(find.byKey(_page)), message, 'Undo');
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        await tester.pump(const Duration(seconds: 1));
        expect(tester.takeException(), isNull);
        final reach = _reach(tester, message);
        expect(reach.left, greaterThanOrEqualTo(0));
        expect(reach.right, lessThanOrEqualTo(window));
        final toaster = tester.widget<RawToaster>(
          find
              .ancestor(
                of: _said(message).last,
                matching: find.byType(RawToaster),
              )
              .first,
        );
        if (toaster.alignment.resolve(TextDirection.ltr).x == 0) {
          // A sign before its words puts them a little beside it.
          expect(
            reach.center.dx,
            moreOrLessEquals(window / 2, epsilon: 32),
            reason: 'It stands beside the middle.',
          );
        }
        final high = tester.getSize(_said(message).last).height;
        await tester.pumpWidget(const SizedBox());
        return (reach.width, high);
      }

      final (short, line) = await shown(_short);
      final (long, lines) = await shown(_long);
      final (longest, _) = await shown('$_long. $_long');
      expect(lines, greaterThan(line), reason: 'Its words do not wrap.');
      expect(
        longest,
        moreOrLessEquals(long, epsilon: 1),
        reason: 'Its words wrap before the greatest width.',
      );
      if (oneWidth?.call(window) ?? false) {
        expect(short, moreOrLessEquals(long, epsilon: 1));
        return;
      }
      expect(
        long - short,
        greaterThan(4),
        reason: 'There is a hole in a toast with a short word.',
      );
    });
  }
}

const _page = ValueKey<String>('ui_core_test page');

const _short = 'Kept';

const _long =
    'The three new names stay in the field guide, and the captions are set '
    'anew this afternoon';

// As the design system writes it, in capitals too.
Finder _said(String message) => find.textContaining(
  RegExp('^${RegExp.escape(message)}\$', caseSensitive: false),
  findRichText: true,
);

Rect _rectOf(RenderBox box, [Rect? part]) => MatrixUtils.transformRect(
  box.getTransformTo(null),
  part ?? Offset.zero & box.size,
);

// All toasts, the last pointer region under the toaster, from the one that says
// [message].
Element _toasts(WidgetTester tester, String message) {
  Element? toasts;
  var under = false;
  tester.element(_said(message).last).visitAncestorElements((element) {
    if (element.widget is MouseRegion) toasts = element;
    under = element.widget is RawToaster;
    return !under;
  });
  expect(under, isTrue, reason: 'The toast stands under no RawToaster.');
  return toasts!;
}

// The room in the toast that says [message], before the row its text is in, or
// before the text, and after its last letter.
({double before, double after}) _room(WidgetTester tester, String message) {
  final words = tester.element(_said(message).last);
  final text = words.renderObject! as RenderParagraph;
  final letters = _rectOf(
    text,
    text
        .getBoxesForSelection(
          TextSelection(
            baseOffset: 0,
            extentOffset: text.text.toPlainText().length,
          ),
        )
        .map((box) => box.toRect())
        .reduce((a, b) => a.expandToInclude(b)),
  );
  final toasts = _toasts(tester, message);
  final toast = _rectOf(toasts.renderObject! as RenderBox);
  var first = letters;
  words.visitAncestorElements((element) {
    if (element == toasts) return false;
    final row = element.renderObject;
    if (row is RenderFlex && row.direction == Axis.horizontal) {
      first = _rectOf(row);
    }
    return true;
  });
  return switch (Directionality.of(words)) {
    TextDirection.ltr => (
      before: first.left - toast.left,
      after: toast.right - letters.right,
    ),
    TextDirection.rtl => (
      before: toast.right - first.right,
      after: letters.left - toast.left,
    ),
  };
}

// Round all words and keys of the toast that says [message].
Rect _reach(WidgetTester tester, String message) {
  var reach = tester.getRect(_said(message).last);
  void visit(Element element) {
    final box = element.renderObject;
    if (element.widget is RawButton || element.widget is RichText) {
      if (box is RenderBox && box.hasSize) {
        reach = reach.expandToInclude(_rectOf(box));
      }
    }
    element.visitChildren(visit);
  }

  visit(_toasts(tester, message));
  return reach;
}
