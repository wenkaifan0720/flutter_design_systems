// With less motion nothing of Stint's own slides, grows or turns: what comes is
// there at once. Two settings ask for it: an iPhone's own, which Flutter's
// animations know nothing of, and that of Android and the web, with which they
// run in a twentieth of their time, a voice message too.

import 'package:design_system_examples/generated/studies.dart' as studies;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_core/studio.dart';

import 'looks.dart';

const _w = StintWords();

Future<StudioHost> _open(
  WidgetTester tester,
  String look, {
  required bool iPhone,
  double height = 874,
}) async {
  tester.view
    ..physicalSize = Size(402, height)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      FakeAccessibilityFeatures(
        disableAnimations: !iPhone,
        reduceMotion: iPhone,
      );
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  final app = await tester.runAsync(
    () => studies.openStudy(look, const StintLaunch()),
  );
  await tester.pumpWidget(app!);
  await _rest(tester);
  return tester
      .widget<StudioScope>(find.byType(StudioScope).first)
      .host
      .currentState!;
}

Future<void> _rest(WidgetTester tester) async {
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 400));
  }
}

Future<void> _close(WidgetTester tester) async {
  expect(tester.takeException(), isNull);
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 1));
}

/// What moves, or would, once its value changes: its kind and its time. A look's
/// own parts are its package's, a chat's field among them, but how a card comes
/// into a chat is Stint's. An AnimatedSlide is left out: Nothing's bar has one,
/// which stands still then.
Set<String> _moving() => {
  for (final element
      in find
          .byWidgetPredicate(
            (widget) =>
                widget is ImplicitlyAnimatedWidget || widget is AnimatedSize,
          )
          .evaluate())
    if (switch (element.widget) {
          final AnimatedRotation it => it.duration,
          final AnimatedScale it => it.duration,
          final AnimatedAlign it => it.duration,
          final AnimatedPadding it
              when element.findAncestorWidgetOfExactType<Writing>() == null =>
            it.duration,
          final AnimatedPositioned it => it.duration,
          final AnimatedPositionedDirectional it => it.duration,
          final AnimatedSize it => it.duration,
          final TweenAnimationBuilder<double> it when _cards(element) =>
            it.duration,
          _ => Duration.zero,
        }
        case final time when time > Duration.zero)
      '${element.widget.runtimeType}, ${time.inMilliseconds} ms',
};

/// Whether [element] brings a chat's card in.
bool _cards(Element element) => find
    .descendant(
      of: find.byElementPredicate((at) => at == element),
      matching: find.byType(MessageCard),
    )
    .evaluate()
    .isNotEmpty;

/// Where the open chat's messages stand. What is suggested under them scrolls
/// sideways, and a field's words scroll too.
ScrollPosition _list(WidgetTester tester) => tester
    .stateList<ScrollableState>(
      find.descendant(
        of: find.byType(TalkView),
        matching: find.byType(Scrollable),
      ),
    )
    .firstWhere(
      (list) =>
          list.widget.axisDirection == AxisDirection.down &&
          list.context.findAncestorWidgetOfExactType<EditableText>() == null,
    )
    .position;

Talk _quills(StintCrew crew) =>
    crew.chats.firstWhere((talk) => talk.members.contains('quill'));

void main() {
  for (final look in looks) {
    testWidgets('$look: nothing slides, grows or turns', (tester) async {
      final host = await _open(tester, look, iPhone: true);
      final found = <String, Set<String>>{'Today': _moving()};
      for (final place in Place.tabs.skip(1)) {
        await host.go(place);
        await _rest(tester);
        found[_w.nameOf(place)] = _moving();
      }
      final talk = _quills(host.crew);
      await host.openTalk(talk.id);
      await _rest(tester);
      // An answer comes step by step, and a card with the second one.
      final chat = found['a chat'] = {};
      final list = _list(tester);
      Future<void> answered(Future<void> answer) async {
        answer.ignore();
        for (var i = 0; i < 150 && (i < 10 || talk.working); i++) {
          await tester.pump(const Duration(milliseconds: 200));
          list.jumpTo(list.maxScrollExtent);
          chat.addAll(_moving());
        }
        await _rest(tester);
      }

      await answered(host.crew.say(talk, 'Which plates are missing?'));
      await answered(host.crew.ask(talk, host.crew.offersIn(talk).first));
      expect(find.byType(MessageCard), findsWidgets);
      found.removeWhere((_, moving) => moving.isEmpty);
      expect(found, isEmpty);
      await _close(tester);
    });
  }

  if (!looks.contains('material')) return;
  for (final iPhone in [true, false]) {
    final setting = iPhone ? "an iPhone's setting" : 'animations off';
    testWidgets('$setting: a chat is at what was just said', (tester) async {
      // Low enough for the talk to scroll.
      final host = await _open(tester, 'material', iPhone: iPhone, height: 480);
      final talk = _quills(host.crew);
      await host.openTalk(talk.id);
      await _rest(tester);
      final list = _list(tester);
      for (var i = 0; i < 6 && list.maxScrollExtent == 0; i++) {
        host.crew.say(talk, 'Which plates are missing?').ignore();
        await _rest(tester);
      }
      expect(list.maxScrollExtent, isPositive);
      list.jumpTo(0);
      await tester.pump();
      tester.widget<Writing>(find.byType(Writing)).onSend('Which plates?');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 16));
      expect(list.pixels, closeTo(list.maxScrollExtent, 1));
      await _rest(tester);
      await _close(tester);
    });

    testWidgets('$setting: a voice message plays in its own time', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final host = await _open(tester, 'material', iPhone: iPhone);
      final talk = _quills(host.crew);
      await host.openTalk(talk.id);
      host.crew
          .say(talk, 'All there.', voice: const Duration(seconds: 6))
          .ignore();
      await _rest(tester);
      final key = find.descendant(
        of: find.byType(VoiceBars),
        matching: find.byWidgetPredicate(
          (widget) => widget is Semantics && widget.properties.button == true,
        ),
      );
      await tester.tap(key.first);
      await tester.pump();
      String heard() => tester.getSemantics(key.first).label;
      await tester.pump(const Duration(seconds: 4));
      expect(find.byTooltip(_w.pause), findsOneWidget, reason: heard());
      await tester.pump(const Duration(seconds: 3));
      expect(find.byTooltip(_w.pause), findsNothing);
      await _close(tester);
      handle.dispose();
    });
  }
}
