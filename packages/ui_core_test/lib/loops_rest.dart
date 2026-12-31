/// A test for a design system's parts that move without an end: they must rest while nobody sees them, so that they use no
/// battery.
///
/// ```dart
/// testLoopsRest(
///   app: (home) => PlannerApp(home: home),
///   parts: {
///     'spinner': () => const PlannerSpinner(),
///     'progress bar': () => const PlannerProgressBar(value: null),
///     'skeleton': () => const PlannerSkeleton(),
///   },
/// );
/// ```
library;

import 'dart:typed_data' show Uint8List;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// Tests that each of the [parts] asks for no frames while it is out of sight, and that it is where it would be when it
/// comes back.
///
/// Name the parts that move for as long as they are there, such as a spinner, a progress bar without a value and a
/// skeleton. [app] puts a home page in the design system's app.
///
/// Out of sight is scrolled away, in a list or in a [SingleChildScrollView], in a tab that doesn't show, and on a page
/// under another. What the app moves itself, such as its background, doesn't count.
void testLoopsRest({
  required Widget Function(Widget home) app,
  required Map<String, Widget Function()> parts,
}) {
  for (final MapEntry(key: name, value: part) in parts.entries) {
    group(name, () {
      testWidgets('it rests while it is scrolled away', (tester) async {
        for (final list in [true, false]) {
          final own = await _alone(tester, app);
          final scroll = ScrollController();
          await tester.pumpWidget(app(_page(scroll, [part()], list: list)));
          expect(
            await _frames(tester),
            greaterThan(own),
            reason: 'It moves while it is in sight',
          );
          scroll.jumpTo(3000);
          expect(
            await _frames(tester),
            lessThanOrEqualTo(own),
            reason:
                'Frames for it in a second, scrolled away in '
                '${list ? 'a list' : 'a SingleChildScrollView'}',
          );
          scroll.jumpTo(0);
          expect(
            await _frames(tester),
            greaterThan(own),
            reason: 'It moves again when it is back',
          );
          await _clear(tester);
          scroll.dispose();
        }
      });

      testWidgets('it rests in a tab that does not show', (tester) async {
        final own = await _alone(tester, app);
        final shown = ValueNotifier(1);
        await tester.pumpWidget(
          app(
            ValueListenableBuilder(
              valueListenable: shown,
              builder: (context, shown, child) => IndexedStack(
                index: shown,
                children: [const SizedBox.expand(), child!],
              ),
              child: _held(part()),
            ),
          ),
        );
        expect(await _frames(tester), greaterThan(own));
        shown.value = 0;
        expect(await _frames(tester), lessThanOrEqualTo(own));
        shown.value = 1;
        expect(await _frames(tester), greaterThan(own));
        await _clear(tester);
        shown.dispose();
      });

      testWidgets('it rests on a page under another', (tester) async {
        final own = await _alone(tester, app);
        await tester.pumpWidget(app(_held(part())));
        expect(await _frames(tester), greaterThan(own));
        final navigator = tester.state<NavigatorState>(
          find.byType(Navigator).first,
        );
        navigator
            .push(
              PageRouteBuilder<void>(
                pageBuilder: (context, _, _) => const SizedBox.expand(),
              ),
            )
            .ignore();
        expect(await _frames(tester), lessThanOrEqualTo(own));
        navigator.pop();
        expect(await _frames(tester), greaterThan(own));
        await _clear(tester);
      });

      testWidgets('back in sight it is where it would be', (tester) async {
        // Two at the same place, of which one is scrolled away for a time.
        final stays = ScrollController(), leaves = ScrollController();
        final seen = GlobalKey(), gone = GlobalKey();
        await tester.pumpWidget(
          app(
            Stack(
              children: [
                for (final (scroll, key) in [(stays, seen), (leaves, gone)])
                  _page(scroll, [
                    RepaintBoundary(key: key, child: part()),
                  ], list: true),
              ],
            ),
          ),
        );
        await _frames(tester);
        leaves.jumpTo(3000);
        await _frames(tester);
        leaves.jumpTo(0);
        // The first frame finds it back in sight, and the next ones move it.
        for (var i = 0; i < 6; i++) {
          await tester.pump(_frame);
        }
        expect(await _picture(tester, gone), await _picture(tester, seen));
        await _clear(tester);
        stays.dispose();
        leaves.dispose();
      });
    });
  }
}

const _frame = Duration(microseconds: 16667);
const double _wide = 240;

Widget _held(Widget part) => Align(
  alignment: AlignmentDirectional.topStart,
  child: SizedBox(width: _wide, child: part),
);

// The parts at the top of a page that is much higher than the window. They stay
// though they are far away.
Widget _page(
  ScrollController scroll,
  List<Widget> parts, {
  required bool list,
}) {
  final children = [for (final part in parts) _held(part)];
  const more = SizedBox(height: 5000);
  return list
      ? ListView(
          controller: scroll,
          padding: EdgeInsets.zero,
          // The newer scrollCacheExtent isn't in every Flutter this supports.
          // ignore: deprecated_member_use
          cacheExtent: 1e6,
          children: [...children, more],
        )
      : SingleChildScrollView(
          controller: scroll,
          child: Column(children: [...children, more]),
        );
}

// The frames that the app asks for in a second by itself.
Future<int> _alone(
  WidgetTester tester,
  Widget Function(Widget home) app,
) async {
  await tester.pumpWidget(app(const SizedBox.expand()));
  final frames = await _frames(tester);
  await _clear(tester);
  return frames;
}

// The frames asked for in a second of 60, after a second in which what just
// changed comes to rest.
Future<int> _frames(WidgetTester tester) async {
  final binding = tester.binding as AutomatedTestWidgetsFlutterBinding;
  var asked = 0;
  for (var i = 0; i < 120; i++) {
    await binding.delayed(_frame);
    if (!binding.hasScheduledFrame) continue;
    if (i >= 60) asked++;
    await tester.pump();
  }
  return asked;
}

Future<Uint8List> _picture(WidgetTester tester, GlobalKey key) async {
  final box = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  return (await tester.runAsync(() async {
    final image = await box.toImage();
    final bytes = await image.toByteData();
    image.dispose();
    return Uint8List.sublistView(bytes!);
  }))!;
}

Future<void> _clear(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 1));
}
