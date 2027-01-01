// A tooltip shows its words, plain or rich, and says the plain ones.
import 'package:ant_design_ui/ant_design_ui.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

void main() {
  for (final (name, tooltip) in const [
    ('a message', AntTooltip(message: 'Change the words', child: Text('Edit'))),
    (
      'a rich message',
      AntTooltip(
        richMessage: Text.rich(TextSpan(text: 'Change the words')),
        child: Text('Edit'),
      ),
    ),
  ]) {
    testWidgets('a tooltip with $name shows it under a pointer', (
      tester,
    ) async {
      await show(tester, tooltip);
      expect(find.text('Change the words'), findsNothing);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(tester.getCenter(find.text('Edit')));
      await tester.pumpAndSettle(const Duration(seconds: 1));
      expect(find.text('Change the words'), findsOneWidget);
      await mouse.moveTo(Offset.zero);
      await tester.pumpAndSettle(const Duration(seconds: 1));
      expect(find.text('Change the words'), findsNothing);
      await mouse.removePointer();
    });
  }

  testWidgets('one line stands in the middle of a phone\'s box', (
    tester,
  ) async {
    await show(
      tester,
      const AntTooltip(message: 'Rename', child: Text('Edit')),
      theme: AntThemeData.light(device: AntDevice.mobile),
    );
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: tester.getCenter(find.text('Edit')));
    await tester.pumpAndSettle(const Duration(seconds: 1));
    final words = find.text('Rename');
    final lines = tester.renderObject<RenderParagraph>(words);
    final line = lines
        .getBoxesForSelection(
          const TextSelection(baseOffset: 0, extentOffset: 6),
        )
        .single
        .toRect()
        .shift(lines.localToGlobal(Offset.zero));
    final box = find.ancestor(of: words, matching: find.byType(AntSurface));
    expect(
      line.center.dy,
      moreOrLessEquals(tester.getCenter(box.first).dy, epsilon: .5),
    );
    await mouse.removePointer();
  });

  testWidgets('a screen reader says a tooltip that has a message', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await show(
      tester,
      const AntTooltip(message: 'Change the words', child: Text('Edit')),
    );
    expect(
      tester.getSemantics(find.text('Edit')),
      isSemantics(tooltip: 'Change the words'),
    );
    semantics.dispose();
  });

  // A press without a pointer, as a screen reader's, hides no tooltip by
  // itself, and the mouse still rests on the button.
  for (final (name, open) in <(String, void Function(BuildContext))>[
    ('a menu on a page of its own', (context) => _MenuPage.open(context)),
    (
      'a dialog',
      (context) => showAntModal<void>(
        context: context,
        builder: (_) => const AntModal(child: Text('Delete')),
      ),
    ),
  ]) {
    testWidgets('a tooltip goes at once as its button opens $name', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await show(
        tester,
        Builder(
          builder: (context) => AntTooltip(
            message: 'Task actions',
            child: AntButton.icon(
              icon: const AntIcon(AntIcons.ellipsisOutlined),
              semanticLabel: 'More',
              onPressed: () => open(context),
            ),
          ),
        ),
      );
      final button = find.byType(AntButton), tip = find.text('Task actions');
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(tester.getCenter(button));
      await tester.pumpAndSettle(const Duration(seconds: 1));
      expect(tip, findsOneWidget);
      tester.binding.performSemanticsAction(
        SemanticsActionEvent(
          type: SemanticsAction.tap,
          viewId: tester.view.viewId,
          nodeId: tester.getSemantics(button).id,
        ),
      );
      await tester.pump();
      await tester.pump();
      // Its own way out, a tenth of a second, and no wait before it.
      await tester.pump(const Duration(milliseconds: 110));
      await tester.pump();
      expect(tip, findsNothing);
      await tester.pumpAndSettle(const Duration(seconds: 1));
      expect(find.text('Delete'), findsOneWidget);
      expect(tip, findsNothing);
      semantics.dispose();
    });
  }
}

// A menu that an app opens over its page, not from the button itself.
class _MenuPage extends PopupRoute<void> {
  static void open(BuildContext context) =>
      Navigator.of(context, rootNavigator: true).push(_MenuPage());

  @override
  Color? get barrierColor => null;

  @override
  bool get barrierDismissible => true;

  @override
  String get barrierLabel => 'Task actions, menu';

  @override
  Duration get transitionDuration => Duration.zero;

  @override
  Widget buildPage(BuildContext context, _, _) =>
      const Center(child: Text('Delete'));
}
