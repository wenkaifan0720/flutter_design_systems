// The timer that runs is read and stopped on Today and on Time, and no other page
// shows it: Time is one press away from everywhere.
import 'dart:ui' show Rect, Size;

import 'package:design_system_examples/generated/studies.dart' as studies;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_core/studio.dart';

import 'looks.dart';

const _w = StintWords();

final _time = RegExp(r'\d+:\d\d:\d\d');

/// The buttons that stop the timer, by what they are called.
List<SemanticsNode> _stops() => [
  for (final node in find.semantics.byPredicate((_) => true).evaluate())
    if (node.getSemanticsData() case final data
        when !node.isMergedIntoParent &&
            data.flagsCollection.isButton &&
            [
              data.label,
              data.tooltip,
            ].any((name) => name.toLowerCase() == _w.stopTimer.toLowerCase()))
      node,
];

/// Whether the page says how long the timer has run.
bool _tells() => find.semantics
    .byPredicate((node) {
      final data = node.getSemanticsData();
      return data.identifier == 'stint-elapsed' || _time.hasMatch(data.label);
    })
    .evaluate()
    .isNotEmpty;

Rect _boxOf(SemanticsNode node) {
  var box = node.rect;
  for (SemanticsNode? at = node; at != null; at = at.parent) {
    if (at.transform case final transform?) {
      box = MatrixUtils.transformRect(transform, box);
    }
  }
  return box;
}

Future<void> _rest(WidgetTester tester) async {
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 400));
  }
}

void main() {
  for (final look in looks) {
    // Its own tests ask it.
    if (look == 'liquid_glass') continue;
    for (final (device, size) in const [
      ('phone', Size(402, 874)),
      ('tablet', Size(834, 1112)),
      ('desktop', Size(1440, 900)),
    ]) {
      testWidgets('$look, $device: the timer is on Today and Time alone', (
        tester,
      ) async {
        final semantics = tester.ensureSemantics();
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
        for (final place in [
          Place.tasks,
          Place.projects,
          Place.chats,
          Place.settings,
          Place.today,
          Place.time,
        ]) {
          await host.go(place);
          await _rest(tester);
          final has = place == Place.today || place == Place.time;
          expect(_stops(), hasLength(has ? 1 : 0), reason: place.name);
          expect(_tells(), has, reason: place.name);
        }

        // The button keeps to its row, whose end is the card's or the page's.
        final row = find.byType(TimerRow);
        if (row.evaluate().isNotEmpty) {
          final end = tester.getRect(row).right;
          expect(_boxOf(_stops().single).right, lessThanOrEqualTo(end + .5));
        }

        // From the keyboard, which goes on to what stands under it.
        tester.binding.performSemanticsAction(
          SemanticsActionEvent(
            type: SemanticsAction.focus,
            nodeId: _stops().single.id,
            viewId: tester.view.viewId,
          ),
        );
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await _rest(tester);
        expect(host.c.data.timer, isNull);
        expect(_stops(), isEmpty);
        final focus = FocusManager.instance.primaryFocus!;
        expect(focus, isNot(isA<FocusScopeNode>()));
        expect(focus.context!.mounted, isTrue);
        semantics.dispose();
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(const Duration(seconds: 1));
      });
    }
  }
}
