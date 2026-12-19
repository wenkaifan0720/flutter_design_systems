// Once the page scrolls, it fades into the ground under its bar rather
// than stopping at an unseen line; at the top of the page there is no fade.
import 'package:clay_ui/clay_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

// The fade's colour at its top edge.
Color? _fadeTop(WidgetTester tester) {
  for (final box in tester.widgetList<DecoratedBox>(
    find.byType(DecoratedBox),
  )) {
    final d = box.decoration;
    if (d is BoxDecoration &&
        d.gradient is LinearGradient &&
        (d.gradient! as LinearGradient).begin == Alignment.topCenter &&
        (d.gradient! as LinearGradient).colors.last.a == 0 &&
        (d.gradient! as LinearGradient).colors.first !=
            (d.gradient! as LinearGradient).colors.last) {
      return (d.gradient! as LinearGradient).colors.first;
    }
  }
  return null;
}

void main() {
  testWidgets('the page fades under the bar once it scrolls', (tester) async {
    tester.view
      ..physicalSize = const Size(390, 844)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    await tester.pumpWidget(
      ClayApp(
        home: ClayScreen(
          scrollController: scroll,
          topBar: const ClayTopBar(title: Text('Task details')),
          body: Column(
            children: [
              for (var i = 0; i < 30; i++)
                SizedBox(height: 60, child: Text('Row $i')),
            ],
          ),
        ),
      ),
    );
    expect(_fadeTop(tester), isNull);
    scroll.jumpTo(120);
    await tester.pump();
    final ground = ClayTheme.of(tester.element(find.byType(ClayScreen)))
        .colors
        .background;
    expect(_fadeTop(tester), ground);
    scroll.jumpTo(0);
    await tester.pump();
    expect(_fadeTop(tester), isNull);
  });
}
