import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_streamline/stint_streamline.dart';
import 'package:streamline_ui/streamline_ui.dart';

import '../../stint_core/test/support/ends.dart';
import '../../stint_core/test/support/screen.dart';

// What is Streamline's own on the pages: Today is the cab of an express, with
// the timer as its speedometer, the plan as its line of stops and the questions
// as a signal at stop.
void main() {
  const w = StintWords();
  final studio = StudioTester(
    (launch, repository) =>
        StintStreamline(launch: launch, repository: repository),
    loadFonts: streamlineLoadFonts,
  );

  checkEnds(studio, design: 'streamline_ui');
  checkFacesAtEnds(studio);
  checkBoard(studio);
  checkNewProject(studio);
  checkOpenRow(studio);

  // In a low window the projects and the chats have no room at the side.
  testWidgets('a chat has its mark at the side in the lowest window', (
    tester,
  ) async {
    for (final height in [520.0, 650.0]) {
      await studio.open(
        tester,
        'page=chat&id=pin',
        width: 1280,
        height: height,
      );
      final row = find.byWidgetPredicate(
        (widget) => widget is StintOpenRow && widget.open,
      );
      final places = tester.widget<StreamlineScaffold>(
        find.byType(StreamlineScaffold).first,
      );
      expect(
        places.selectedIndex >= 0,
        row.evaluate().isEmpty,
        reason: 'at $height',
      );
    }
  });

  testWidgets('every open row at the side is pressed in', (tester) async {
    for (final theme in ['light', 'dark']) {
      final grounds = <String, Color>{};
      for (final (page, name) in [
        ('tasks', w.nameOf(Place.tasks)),
        ('project&id=guide', 'Field guide'),
        ('chat&id=pin', 'Pin'),
        ('settings', w.settings),
      ]) {
        await studio.open(tester, 'page=$page&theme=$theme', width: 1440);
        final row = [
          for (final text in drawn(name).evaluate())
            tester.getRect(find.byWidget(text.widget).first),
        ].firstWhere((place) => place.left < 200);
        // After the name, before a count.
        grounds[page] = colorsIn(
          await pictured(tester),
          Rect.fromLTWH(200, row.center.dy, 1, 1),
        ).single;
      }
      final first = grounds.values.first;
      for (final MapEntry(key: page, value: ground) in grounds.entries) {
        expect(
          (ground.r - first.r).abs() +
              (ground.g - first.g).abs() +
              (ground.b - first.b).abs(),
          lessThan(.04),
          reason: '$page, $theme: $grounds',
        );
      }
    }
  });

  // Until all is still an agent would be through with its work.
  Future<void> moment(WidgetTester tester) async {
    await tester.pump();
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 300));
    }
  }

  Rect row(WidgetTester tester, String task) =>
      tester.getRect(find.byKey(ValueKey('plan-$task')));

  /// The train's own sign, in the line and not in the bar or the side.
  Finder train() => find.descendant(
    of: find.byWidgetPredicate((w) => '${w.runtimeType}' == '_Route'),
    matching: find.byWidgetPredicate((w) => '${w.runtimeType}' == '_Train'),
  );

  testWidgets('the train stands at the stop that runs, and rides to the next', (
    tester,
  ) async {
    for (final width in [402.0, 834.0, 1440.0]) {
      final kept = await studio.open(
        tester,
        'page=today',
        width: width,
        height: 2400,
      );
      expect(kept.snapshot.timer?.taskId, 'ST-101');
      expect(
        tester.getCenter(train()).dy,
        moreOrLessEquals(row(tester, 'ST-101').center.dy, epsilon: 1),
      );
      await tester.tap(find.bySemanticsLabel(w.switchTask));
      await moment(tester);
      await tester.enterText(
        find.byType(EditableText).last,
        'Edit the walking route',
      );
      await moment(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      // On its way it is between the two, and there is one of it.
      expect(train(), findsOneWidget);
      final from = row(tester, 'ST-101').center.dy;
      final to = row(tester, 'ST-102').center.dy;
      expect(
        tester.getCenter(train()).dy,
        inExclusiveRange(from + 2, to - 2),
        reason: 'at $width',
      );
      await moment(tester);
      expect(tester.getCenter(train()).dy, moreOrLessEquals(to, epsilon: 1));
      expect(tester.takeException(), isNull);
      await tester.pump(const Duration(seconds: 10));
    }
  });

  // In the side the red 3 lay on the T of Today.
  testWidgets('a count in the side ends where the other counts do, clear of '
      'the names', (tester) async {
    for (final more in ['', '&lang=ar', '&lang=es', '&scale=2']) {
      for (final width in [1024.0, 1440.0]) {
        await studio.open(tester, 'page=today$more', width: width);
        final side = find.byWidgetPredicate(
          (w) => '${w.runtimeType}' == '_Counted',
        );
        final where = '$more at ${width.round()}';
        expect(side, findsWidgets, reason: where);
        for (final e in side.evaluate()) {
          final badge = tester.getRect(
            find.descendant(
              of: find.byElementPredicate((it) => it == e),
              matching: find.byType(StreamlineBadge),
            ),
          );
          final row = find.ancestor(
            of: find.byElementPredicate((it) => it == e),
            matching: find.byType(Row),
          );
          final name = tester.renderObject<RenderParagraph>(
            find
                .descendant(of: row.first, matching: find.byType(RichText))
                .last,
          );
          final rtl = more == '&lang=ar';
          final box = name.localToGlobal(Offset.zero) & name.size;
          final width = name.getMaxIntrinsicWidth(double.infinity);
          final words = Rect.fromLTWH(
            rtl ? box.right - width : box.left,
            box.top,
            width,
            box.height,
          );
          expect(
            rtl ? words.left - badge.right : badge.left - words.right,
            greaterThan(8),
            reason: where,
          );
          expect(
            badge.center.dy,
            moreOrLessEquals(words.center.dy, epsilon: 2),
          );
          // The unread of the chats end on the same line.
          final unread = [
            for (final it
                in find
                    .descendant(
                      of: find.byWidgetPredicate(
                        (w) => '${w.runtimeType}' == '_Link',
                      ),
                      matching: find.byType(Text),
                    )
                    .evaluate())
              if (RegExp(r'^[\d٠-٩]+$')
                  .hasMatch((it.widget as Text).data ?? ''))
                tester.getRect(find.byElementPredicate((e) => e == it)),
          ];
          for (final other in unread) {
            expect(
              rtl ? badge.left : badge.right,
              moreOrLessEquals(rtl ? other.left : other.right, epsilon: 1),
              reason: where,
            );
          }
        }
      }
    }
  });

  testWidgets('the rail runs through the middle of every stop', (tester) async {
    for (final query in ['page=today', 'page=today&lang=ar']) {
      await studio.open(tester, query, width: 402, height: 2600);
      for (final id in ['ST-101', 'ST-102']) {
        final stop = find.byKey(ValueKey('plan-$id'));
        final mark = find.descendant(
          of: stop,
          matching: find.byWidgetPredicate(
            (w) => const {'_Train', '_StopMark'}.contains('${w.runtimeType}'),
          ),
        );
        final paint = find
            .descendant(of: stop, matching: find.byType(CustomPaint))
            .evaluate()
            .map((e) => e.widget as CustomPaint)
            .firstWhere((p) => '${p.painter.runtimeType}' == '_RailPainter');
        final at = (paint.painter! as dynamic).at as double;
        final row = tester.getRect(stop);
        expect(
          query.contains('ar') ? row.right - at : row.left + at,
          moreOrLessEquals(tester.getCenter(mark).dx, epsilon: .6),
          reason: '$id, $query',
        );
      }
    }
  });

  testWidgets('the signal is at stop until every question is answered', (
    tester,
  ) async {
    await studio.open(tester, 'page=today', width: 402, height: 2600);
    List<bool> lamps() => [
      for (final lamp
          in find
              .byWidgetPredicate((w) => '${w.runtimeType}' == '_Lamp')
              .evaluate()
              .take(2))
        (lamp.widget as dynamic).lit as bool,
    ];
    expect(lamps(), [true, false]);
    for (final answer in [w.putBack, w.saveBoth, 'Ask the Trust first']) {
      await tester.tap(find.bySemanticsLabel(answer).first);
      await moment(tester);
    }
    expect(lamps(), [false, true]);
    expect(find.text(w.nothingNeedsYou), findsOneWidget);
    // The notices go by themselves.
    await tester.pump(const Duration(seconds: 10));
    await moment(tester);
  });

  testWidgets('everybody at work is on the board, and a row opens its task', (
    tester,
  ) async {
    for (final width in [402.0, 1440.0]) {
      await studio.open(tester, 'page=today', width: width, height: 2800);
      final board = find.byWidgetPredicate(
        (w) => '${w.runtimeType}' == '_BoardRow',
      );
      expect(board, findsNWidgets(7));
      await tester.tap(
        find.descendant(
          of: board,
          matching: find.text('Check the specimen captions'),
        ),
      );
      await moment(tester);
      expect(find.bySemanticsLabel(w.taskDetail), findsWidgets);
      expect(tester.takeException(), isNull);
    }
  });
}
