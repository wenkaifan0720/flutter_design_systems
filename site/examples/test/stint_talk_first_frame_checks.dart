// A chat and a project's talk open at what was said last, in their first frame:
// for one frame they showed what was said first, a flicker wherever a page
// doesn't come in slowly over it (on a computer, and with less motion).

import 'package:design_system_examples/generated/studies.dart' as studies;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_core/studio.dart';

import 'looks.dart';

Future<void> _rest(WidgetTester tester) async {
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 400));
  }
}

/// Where the open talk's messages stand. A field's words scroll too.
ScrollPosition? _list(WidgetTester tester) => tester
    .stateList<ScrollableState>(
      find.descendant(
        of: find.byType(TalkView),
        matching: find.byType(Scrollable),
      ),
    )
    .where(
      (list) =>
          list.widget.axisDirection == AxisDirection.down &&
          list.context.findAncestorWidgetOfExactType<EditableText>() == null,
    )
    .firstOrNull
    ?.position;

/// How far over its end the talk is in the first frame that has it. Callbacks
/// run in turn after a frame, so this one sees it before anything moves it.
Future<double> _firstFrame(WidgetTester tester, Future<void> opened) async {
  opened.ignore();
  double? over;
  for (var i = 0; i < 20 && over == null; i++) {
    tester.binding.addPostFrameCallback((_) {
      final list = _list(tester);
      if (list == null || !list.hasContentDimensions) return;
      over = list.maxScrollExtent - list.pixels;
    });
    await tester.pump(const Duration(milliseconds: 16));
  }
  return over!;
}

void main() {
  for (final look in looks) {
    for (final size in const [Size(402, 600), Size(1440, 600)]) {
      testWidgets('$look at ${size.width.round()}: a talk opens at its end', (
        tester,
      ) async {
        tester.view
          ..physicalSize = size
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final app = await tester.runAsync(
          () => studies.openStudy(look, const StintLaunch()),
        );
        await tester.pumpWidget(app!);
        await _rest(tester);
        final host = tester
            .widget<StudioScope>(find.byType(StudioScope).first)
            .host
            .currentState!;
        await host.go(Place.projects);
        await _rest(tester);
        expect(
          await _firstFrame(tester, host.openRoom('guide')),
          closeTo(0, .01),
        );
        await _rest(tester);
        expect(_list(tester)!.maxScrollExtent, isPositive);
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(const Duration(seconds: 1));
      });
    }
  }
}
