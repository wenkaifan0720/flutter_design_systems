// What one writes in a chat stands on one line with the button beside it: both have one
// middle, at a finger's sizes and at a pointer's, in letters of the usual size and of
// twice that. With more lines the button keeps to the last, or in IBM's Carbon to the
// first.

import 'package:design_system_examples/generated/studies.dart' as studies;
import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_core/studio.dart';

import '../../study/stint_core/test/support/screen.dart';
import 'looks.dart';

/// The systems whose buttons may have a row of their own under the words: always, as
/// more lines come, or where the hint takes two.
const _ownRow = {'ant', 'fluent2', 'liquid_glass', 'spectrum', 'terminal'};

void main() {
  for (final look in looks) {
    for (final (size, letters) in const [
      (Size(402, 874), 1.0),
      (Size(402, 874), 2.0),
      (Size(1440, 900), 1.0),
      (Size(1440, 900), 2.0),
    ]) {
      testWidgets(
        '$look at ${size.width.round()}, letters $letters times as large',
        (tester) async {
          tester.view
            ..physicalSize = size
            ..devicePixelRatio = 1;
          tester.platformDispatcher.textScaleFactorTestValue = letters;
          addTearDown(tester.view.reset);
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
          final heardIt = tester.ensureSemantics();
          final app = await tester.runAsync(
            () =>
                studies.openStudy(look, const StintLaunch(place: Place.chats)),
          );
          await tester.pumpWidget(app!);
          await settle(tester);
          final scope = tester.widget<StudioScope>(
            find.byType(StudioScope).first,
          );
          final chat = scope.notifier!.chats.firstWhere(
            (talk) => talk.members.length == 2,
          );
          await scope.host.currentState!.openTalk(chat.id);
          await settle(tester);

          final words = tester
              .state<EditableTextState>(find.byType(EditableText).last)
              .widget
              .controller;
          for (final written in const ['', 'One', 'One\nTwo\nThree']) {
            words.text = written;
            await settle(tester);
            final field = tester
                .state<EditableTextState>(find.byType(EditableText).last)
                .renderEditable;
            final half = field.preferredLineHeight / 2;
            final line = field
                .localToGlobal(
                  Offset(0, look == 'carbon' ? half : field.size.height - half),
                )
                .dy;
            final start = field.localToGlobal(Offset.zero).dx;
            final beside = [
              for (final node in heard(tester))
                if (node.getSemanticsData() case final said
                    when said.hasAction(SemanticsAction.tap) &&
                        !said.flagsCollection.isTextField)
                  if (placeOf(node) case final place
                      when place.top < line &&
                          place.bottom > line &&
                          // The list of chats is further off.
                          place.center.dx > start - 48)
                    place.center.dy,
            ];
            if (!_ownRow.contains(look)) {
              expect(beside, isNotEmpty, reason: '"$written"');
            }
            // Letters may stand up to a pixel off the middle, for the eye, and twice
            // that at twice their size.
            for (final button in beside) {
              expect(
                button,
                moreOrLessEquals(line, epsilon: letters),
                reason: '"$written"',
              );
            }
          }
          heardIt.dispose();
          await tester.pumpWidget(const SizedBox());
          await tester.pump(const Duration(seconds: 1));
        },
        variant: deviceAt(size.width),
      );
    }
  }
}
