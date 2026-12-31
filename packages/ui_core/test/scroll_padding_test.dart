import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

// What a list learns about the bars that lie over its page.
void main() {
  // The page fills 400 by 700 from 100 down on a screen of 400 by 800 with a safe area of 40 and 20.
  Widget screen(Widget page, {double from = 0}) => Directionality(
    textDirection: TextDirection.ltr,
    child: MediaQuery(
      data: const MediaQueryData(
        size: Size(400, 800),
        padding: EdgeInsets.only(top: 40, bottom: 20),
      ),
      child: Align(
        alignment: Alignment.topLeft,
        child: Padding(
          padding: EdgeInsets.only(top: from),
          child: SizedBox(width: 400, height: 800 - from, child: page),
        ),
      ),
    ),
  );
  final list = GlobalKey();
  Rect free() => RawScrollPadding.freeOf(list.currentContext!);

  setUp(() {
    final view =
        TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view
      ..physicalSize = const Size(400, 800)
      ..devicePixelRatio = 1;
    addTearDown(view.reset);
  });

  testWidgets(
    'without one the safe area counts, where the list reaches into it',
    (t) async {
      await t.pumpWidget(screen(SizedBox.expand(key: list)));
      expect(free(), const Rect.fromLTRB(0, 40, 400, 780));
      await t.pumpWidget(screen(SizedBox.expand(key: list), from: 100));
      expect(free(), const Rect.fromLTRB(0, 100, 400, 780));
    },
  );

  testWidgets('it counts from the edges of its own page', (t) async {
    const bars = EdgeInsets.only(top: 50, bottom: 30);
    await t.pumpWidget(
      screen(
        RawScrollPadding(
          padding: bars,
          child: SizedBox.expand(key: list),
        ),
        from: 100,
      ),
    );
    expect(free(), const Rect.fromLTRB(0, 150, 400, 770));
    // A list in the middle of the page has no bar over it.
    await t.pumpWidget(
      screen(
        RawScrollPadding(
          padding: bars,
          child: Center(child: SizedBox(key: list, height: 200, width: 300)),
        ),
        from: 100,
      ),
    );
    expect(free(), const Rect.fromLTRB(50, 350, 350, 550));
  });

  testWidgets('a bar that gets lower builds nothing again', (t) async {
    final now = ValueNotifier(const EdgeInsets.only(top: 100));
    addTearDown(now.dispose);
    var builds = 0;
    RawScrollPadding? seen;
    final page = Builder(
      builder: (context) {
        builds++;
        seen = RawScrollPadding.maybeOf(context);
        return SizedBox.expand(key: list);
      },
    );
    Widget round({EdgeInsets? scrolled}) => screen(
      RawScrollPadding(
        padding: const EdgeInsets.only(top: 100),
        scrolled: scrolled,
        current: now,
        child: page,
      ),
    );
    await t.pumpWidget(round(scrolled: const EdgeInsets.only(top: 60)));
    for (final top in [90.0, 80.0, 70.0, 60.0]) {
      now.value = EdgeInsets.only(top: top);
      await t.pump();
      expect(free().top, top);
    }
    expect(builds, 1);
    expect(seen!.scrolled, const EdgeInsets.only(top: 60));
    // Another bar does.
    await t.pumpWidget(round(scrolled: const EdgeInsets.only(top: 50)));
    expect(builds, 2);
    expect(seen!.scrolled, const EdgeInsets.only(top: 50));
  });

  testWidgets('it says in the inspector what is covered', (t) async {
    final said = DiagnosticPropertiesBuilder();
    const RawScrollPadding(
      padding: EdgeInsets.only(top: 56),
      child: SizedBox(),
    ).debugFillProperties(said);
    expect('${said.properties}', contains('56.0'));
  });
}
