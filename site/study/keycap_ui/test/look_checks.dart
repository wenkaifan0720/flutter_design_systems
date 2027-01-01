import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keycap_ui/keycap_parts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_keycap/design/theme.dart';
import 'package:stint_keycap/stint_keycap.dart';

import '../../stint_core/test/support/ends.dart';
import '../../stint_core/test/support/screen.dart';

// What is Keycap's own on the pages: the answers one reaches from the keyboard,
// how its keys stand beside each other, and the styles it can wear.
void main() {
  const w = StintWords();
  final studio = StudioTester(
    (launch, repository) => StintKeycap(launch: launch, repository: repository),
    loadFonts: keycapLoadFonts,
  );

  /// How far the key [of] is down on its switch.
  double travel(WidgetTester tester, Finder of) => tester
      .widget<AnimatedKeycapCap>(
        find.ancestor(of: of, matching: find.byType(AnimatedKeycapCap)).first,
      )
      .decoration
      .travel;

  checkEnds(studio, design: 'keycap_ui');
  checkFacesAtEnds(studio);
  checkBoard(studio);
  checkNewProject(studio);
  checkOpenRow(studio);
  checkOneSize(studio);
  checkPicks(studio);

  testWidgets('the number keys press the answers of the first question', (
    tester,
  ) async {
    await studio.open(tester, 'page=today', width: 1440);
    final first = drawn(w.sendNow);
    expect(first, findsOne);
    expect(
      find.descendant(
        of: find.ancestor(of: first, matching: find.byType(AnimatedKeycapCap)),
        matching: find.text('1'),
      ),
      findsOne,
    );
    await tester.sendKeyDownEvent(LogicalKeyboardKey.digit1);
    await settle(tester);
    expect(travel(tester, first), 1, reason: 'held down with the key');
    expect(drawn(w.slideToSend), findsNothing, reason: 'it answers coming up');
    await tester.sendKeyUpEvent(LogicalKeyboardKey.digit1);
    await settle(tester);
    expect(drawn(w.slideToSend), findsOne);
  });

  testWidgets('a number answers nothing while something else has the keyboard, '
      'with a shortcut, on a phone, or once it is turned off', (tester) async {
    Future<void> one() async {
      await tester.sendKeyEvent(LogicalKeyboardKey.digit1);
      await settle(tester);
      expect(drawn(w.slideToSend), findsNothing);
    }

    await studio.open(tester, 'page=today', width: 402);
    await one();
    await studio.open(tester, 'page=today', width: 1440);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await one();
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await press(tester, w.searchOrAsk);
    await one();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await settle(tester);
    await press(tester, '${w.settings}, Maya Reed');
    await press(tester, 'Answer on Today with the number keys');
    await press(tester, starting(w.nameOf(Place.today)));
    await one();
  });

  /// The key [words] are printed on.
  Rect keyOf(WidgetTester tester, String words) => tester.getRect(
    find
        .ancestor(of: drawn(words), matching: find.byType(AnimatedKeycapCap))
        .first,
  );

  testWidgets('the timer has two keys of one size, both up', (tester) async {
    for (final style in siteStyles.keys) {
      for (final width in [402.0, 1440.0]) {
        await studio.open(tester, 'page=today&preset=$style', width: width);
        for (final turn in [w.stopTimer, w.startTimer]) {
          final why = '$turn in $style at ${width.round()}';
          final one = keyOf(tester, turn), other = keyOf(tester, w.switchTask);
          expect(one.top, other.top, reason: why);
          expect(one.bottom, other.bottom, reason: why);
          expect(one.width, closeTo(other.width, 1), reason: why);
          expect(travel(tester, drawn(turn)), 0, reason: why);
          expect(travel(tester, drawn(w.switchTask)), 0, reason: why);
          if (turn == w.stopTimer) await press(tester, turn);
        }
      }
    }
  });

  testWidgets('no key is lit while the keyboard is not used', (tester) async {
    for (final style in siteStyles.keys) {
      for (final (page, act) in [
        ('today', w.switchTask),
        ('settings', w.density),
      ]) {
        await studio.open(tester, 'page=$page&preset=$style', width: 1440);
        void dark(String when) {
          for (final lit in tester.widgetList<KeycapLit>(
            find.byType(KeycapLit),
          )) {
            expect(lit.lit, isFalse, reason: '$page in $style $when');
          }
          for (final cap in tester.widgetList<KeycapCap>(
            find.byType(KeycapCap),
          )) {
            expect(cap.decoration.focus.a, 0, reason: '$page in $style $when');
          }
        }

        dark('at rest');
        final finger = await tester.press(
          page == 'today' ? drawn(act) : drawn(w.standard),
        );
        await settle(tester);
        dark('with a key held');
        await finger.cancel();
        await settle(tester);
      }
    }
  });

  testWidgets('words are in one place on all keys of a style', (tester) async {
    for (final style in siteStyles.keys) {
      await studio.open(tester, 'page=today&preset=$style', width: 1440);
      double under(String words) =>
          tester.getRect(drawn(words)).center.dy - keyOf(tester, words).top;
      // The full keys, and the shallower ones of an answer that isn't the first.
      for (final keys in [
        [w.switchTask, w.stopTimer, w.sendNow],
        [w.keep, w.putBack],
      ]) {
        final first = under(keys.first);
        for (final words in keys) {
          expect(under(words), closeTo(first, 1), reason: '$words in $style');
        }
      }
      double along(String words) =>
          tester.getRect(drawn(words)).left - keyOf(tester, words).left;
      if (style == 'retro') {
        expect(along(w.sendNow), closeTo(along(w.switchTask), 2));
      }
    }
  });

  testWidgets('a title and its date have their middle on the keys', (
    tester,
  ) async {
    for (final style in siteStyles.keys) {
      for (final width in [402.0, 834.0]) {
        await studio.open(tester, 'page=today&preset=$style', width: width);
        final title = tester.getRect(drawn(w.greeting));
        final date = tester.getRect(
          drawn([w.weekday(studyToday), w.shortDate(studyToday)].join(w.dot)),
        );
        final key = tester.getRect(
          find.ancestor(
            of: find.byIcon(LucideIcons.search),
            matching: find.byType(AnimatedKeycapCap),
          ),
        );
        expect(
          title.expandToInclude(date).center.dy,
          closeTo(key.center.dy, 1),
          reason: '$style at ${width.round()}',
        );
      }
    }
  });

  testWidgets('the keys at the head of a wide page are clear of its edge', (
    tester,
  ) async {
    Rect plus(WidgetTester tester) => tester.getRect(
      find
          .ancestor(
            of: find.byIcon(LucideIcons.plus),
            matching: find.byType(AnimatedKeycapCap),
          )
          .first,
    );
    for (final style in siteStyles.keys) {
      await studio.open(tester, 'page=tasks&preset=$style', width: 1440);
      final add = plus(tester);
      expect(add.top, greaterThanOrEqualTo(12), reason: style);
      final search = tester.getRect(
        find
            .ancestor(
              of: drawn(w.searchOrAsk),
              matching: find.byType(KeycapWell),
            )
            .first,
      );
      expect(search.top - add.bottom, greaterThanOrEqualTo(10), reason: style);
      expect(
        tester.getRect(drawn('Stint')).center.dy,
        closeTo(add.center.dy, 1),
        reason: style,
      );
      expect(keyOf(tester, w.newTask).top, add.top, reason: style);
      expect(keyOf(tester, w.newTask).bottom, add.bottom, reason: style);
      for (final width in [640.0, 834.0, 1024.0]) {
        await studio.open(tester, 'page=today&preset=$style', width: width);
        final search = tester.getRect(
          find.ancestor(
            of: find.byIcon(LucideIcons.search),
            matching: find.byType(AnimatedKeycapCap),
          ),
        );
        expect(search.top, greaterThanOrEqualTo(12), reason: style);
        expect(plus(tester).top, closeTo(search.top, 1), reason: style);
      }
    }
  });

  testWidgets('keys in rows under each other stand apart', (tester) async {
    for (final style in siteStyles.keys) {
      for (final width in [402.0, 1440.0]) {
        await studio.open(
          tester,
          'page=settings&theme=light&preset=$style',
          width: width,
          height: 2000,
        );
        final text = keyOf(tester, w.system),
            density = keyOf(tester, w.standard);
        expect(
          density.top - text.bottom,
          greaterThanOrEqualTo(8),
          reason: '$style at ${width.round()}',
        );
      }
    }
  });

  testWidgets('a face keeps its shape with text twice as large', (
    tester,
  ) async {
    await studio.open(tester, 'page=today&scale=2', width: 1440, height: 1600);
    final faces = find.byType(KeycapAvatar).evaluate();
    expect(faces.length, greaterThan(2));
    for (final face in faces) {
      final size = face.size!, side = (face.widget as KeycapAvatar).size;
      expect(size, Size.square(side), reason: '${face.widget}');
    }
  });

  testWidgets("a task of the plan holds its key down when it is done", (
    tester,
  ) async {
    for (final width in [402.0, 1440.0]) {
      final kept = await studio.open(
        tester,
        'page=today',
        width: width,
        height: 3000,
      );
      final task = kept.snapshot.tasks.firstWhere(
        (task) => task.due == studyToday && !task.done,
      );
      final row = find.byKey(ValueKey('plan-${task.id}'));
      bool down() => tester
          .widget<KeycapToggleKey>(
            find.descendant(of: row, matching: find.byType(KeycapToggleKey)),
          )
          .latched;
      expect(down(), isFalse);
      await tester.tap(row);
      await settle(tester);
      expect(down(), isTrue);
      await tester.tap(row);
      await settle(tester);
      expect(down(), isFalse);
    }
  });
}
