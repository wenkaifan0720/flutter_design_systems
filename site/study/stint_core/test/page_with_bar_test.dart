// The bar at a phone's foot, where no shell moves it.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/studio.dart';

const _window = Size(400, 800);
const _bar = ValueKey('bar'), _page = ValueKey('page');
const _button = ValueKey('button');

void main() {
  Future<void> show(
    WidgetTester tester, {
    required bool shown,
    bool typing = false,
    bool clearsKeyboard = false,
    double keyboard = 0,
    bool still = false,
  }) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = _window;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: MediaQuery(
          data: MediaQueryData(
            size: _window,
            padding: EdgeInsets.only(top: 60, bottom: keyboard > 0 ? 0 : 34),
            viewPadding: const EdgeInsets.only(top: 60, bottom: 34),
            viewInsets: EdgeInsets.only(bottom: keyboard),
            disableAnimations: still,
          ),
          child: PageWithBar(
            shown: shown,
            typing: typing,
            clearsKeyboard: clearsKeyboard,
            // 84 high with the safe area under it, and nothing of the one at
            // the window's top.
            bar: const SafeArea(key: _bar, child: SizedBox(height: 50)),
            child: Builder(
              builder: (context) => Stack(
                key: _page,
                children: [
                  Positioned(
                    right: 16,
                    bottom:
                        16 +
                        MediaQuery.viewPaddingOf(context).bottom +
                        PageWithBar.overOf(context),
                    child: const SizedBox.square(key: _button, dimension: 56),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  double pageOf(WidgetTester tester) =>
      tester.getRect(find.byKey(_page)).bottom;

  testWidgets(
    'it slides, the page changes once, and a button above it stands',
    (tester) async {
      await show(tester, shown: true);
      final button = tester.getRect(find.byKey(_button));
      expect(pageOf(tester), 716);
      expect(button.bottom, 700);

      for (final shown in [false, true]) {
        await show(tester, shown: shown);
        final tops = <double>[];
        while (tester.hasRunningAnimations) {
          expect(pageOf(tester), 800);
          expect(tester.getRect(find.byKey(_button)), button);
          tops.add(tester.getRect(find.byKey(_bar)).top);
          await tester.pump(const Duration(milliseconds: 16));
        }
        expect(tops.length, greaterThan(10));
        expect(
          tops,
          [...tops]..sort((a, b) => shown ? b.compareTo(a) : a.compareTo(b)),
        );
        await tester.pump();
        expect(find.byKey(_bar), shown ? findsOneWidget : findsNothing);
        expect(pageOf(tester), shown ? 716 : 800);
      }
      expect(tester.getRect(find.byKey(_button)), button);
    },
  );

  testWidgets('with less motion, and with a keyboard, it changes at once', (
    tester,
  ) async {
    await show(tester, shown: true, still: true);
    await show(tester, shown: false, still: true);
    expect(find.byKey(_bar), findsNothing);
    await show(tester, shown: true, still: true);
    expect(pageOf(tester), 716);
    await show(tester, shown: true, typing: true);
    expect(find.byKey(_bar), findsNothing);
    expect(pageOf(tester), 800);
    await show(tester, shown: true);
    expect(pageOf(tester), 716);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('a page that clears the keyboard ends at the higher of the two', (
    tester,
  ) async {
    for (final (keyboard, foot) in [(0.0, 716), (40.0, 716), (300.0, 500)]) {
      await show(tester, shown: true, clearsKeyboard: true, keyboard: keyboard);
      expect(pageOf(tester), foot);
      expect(tester.getRect(find.byKey(_bar)).bottom, 800);
    }
  });
}
