// What opens over a page is as high as what is on it. WeUI's list of three
// projects covered the whole phone.

import 'package:design_system_examples/generated/studies.dart' as studies;
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_core/studio.dart';

import 'looks.dart';

/// All the words beside "Ada" on what is open over the page; null for a menu that
/// is no page of its own and stands at what opened it.
Rect? _wordsOver(WidgetTester tester) {
  final over = ModalRoute.of(tester.element(find.text('Ada')));
  if (over == ModalRoute.of(tester.element(find.byType(StintPane).first))) {
    return null;
  }
  Rect? all;
  for (final e in find.byType(RichText).evaluate()) {
    final box = e.renderObject;
    if (ModalRoute.of(e) != over) continue;
    if (box is! RenderBox || !box.hasSize || box.size.isEmpty) continue;
    final at = box.localToGlobal(Offset.zero) & box.size;
    all = all?.expandToInclude(at) ?? at;
  }
  return all;
}

/// What a menu opens at: the words nearest to the middle of the page.
BuildContext _anchor(WidgetTester tester) {
  final window = Offset.zero & tester.view.physicalSize;
  double far(Element e) =>
      (tester.getRect(find.byElementPredicate((it) => it == e)).center -
              window.center)
          .distance;
  return find
      .byType(RichText)
      .evaluate()
      .reduce((a, b) => far(b) < far(a) ? b : a);
}

/// Whose sheet doesn't move up as it grows in a window from 600 wide, as the
/// original's: Ant Design's hangs under the window's top, Fluent's is a panel as
/// high as the window at its side. Mac OS 9's dialog has a fifth of the room over it,
/// so it grows mostly downwards.
const hangs = {'ant', 'fluent2', 'mac_os_9'};

const List<String> names = ['Ada', 'Ben', 'Chloe', 'Dan', 'Eve'];

void main() {
  for (final look in looks) {
    testWidgets('$look: a sheet is as high as what is on it', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      for (final size in const [Size(402, 874), Size(834, 1194)]) {
        tester.view.physicalSize = size;
        final app = await tester.runAsync(
          () => studies.openStudy(look, const StintLaunch(place: Place.time)),
        );
        await tester.pumpWidget(KeyedSubtree(key: UniqueKey(), child: app!));
        Future<void> rest() async {
          for (var i = 0; i < 6; i++) {
            await tester.pump(const Duration(milliseconds: 400));
          }
        }

        await rest();
        final kit = tester
            .widget<StudioScope>(find.byType(StudioScope).first)
            .host
            .currentState!
            .kit;
        List<StudioChoice<int>> choices(int count, {required bool chosen}) => [
          for (final (i, name) in names.take(count).indexed)
            StudioChoice(i, name, chosen: chosen && i == 1),
        ];
        final opens = <String, Future<void> Function(int count)>{
          'one of several': (count) => kit.menu(
            _anchor(tester),
            label: 'People',
            choices: choices(count, chosen: true),
          ),
          'what can be done': (count) => kit.menu(
            _anchor(tester),
            label: 'People',
            choices: choices(count, chosen: false),
          ),
          'a sheet': (count) => kit.sheet<void>(
            _anchor(tester),
            title: 'People',
            builder: (context) => [
              for (final name in names.take(count)) Text(name),
            ],
          ),
        };
        for (final MapEntry(key: name, value: open) in opens.entries) {
          final where = '$name, ${size.width.round()} wide';
          final tops = <double>[];
          for (final count in [2, 5]) {
            open(count).ignore();
            await rest();
            expect(find.text('Ada'), findsOneWidget, reason: where);
            final words = _wordsOver(tester);
            // A menu at what opened it stands there, however many lines it has.
            if (words != null) tops.add(words.top);
            await tester.sendKeyEvent(LogicalKeyboardKey.escape);
            await rest();
            expect(find.text('Ada'), findsNothing, reason: '$where: Escape');
          }
          final still =
              name == 'a sheet' && size.width >= 600 && hangs.contains(look);
          if (tops case [final few, final many] when !still) {
            // At the foot it reaches higher with more on it, in the middle half
            // as much higher; one that takes all the height begins at the top.
            expect(
              many < few - 20 || few > size.height * .3,
              isTrue,
              reason: '$where: its words begin at $few and at $many',
            );
          }
        }
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(const Duration(seconds: 1));
      }
      expect(tester.takeException(), isNull);
      debugDefaultTargetPlatformOverride = null;
    });
  }
}
