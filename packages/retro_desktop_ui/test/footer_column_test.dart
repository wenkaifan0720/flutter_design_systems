// A page's footer keys on a desk end where the page's window ends, under
// the form they act on, not at the far edge of a wide screen; right to left
// they end at its left edge. On a desk of windows they end where the windows
// do, short of the marks' rail. A phone, and a page with no window of its
// own, keep them at the strip's end.
import 'package:flutter_test/flutter_test.dart';
import 'package:retro_desktop_ui/retro_desktop_ui.dart';
import 'package:ui_core/ui_core.dart';

// The demo art is the example's; a test or page that draws it reads it from there.
// ignore: avoid_relative_lib_imports
import '../example/lib/demo_art.dart';
import 'support/plain_page.dart';

void main() {
  setUpAll(retroDesktopLoadFonts);

  Future<void> pumpPage(
    WidgetTester tester,
    Size size, {
    TextDirection direction = TextDirection.ltr,
    bool fullBleed = false,
    Widget? body,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF000000),
        pageRouteBuilder: retroDesktopPages,
        debugShowCheckedModeBanner: false,
        builder: (context, page) => Directionality(
          textDirection: direction,
          child: RetroDesktopHost(brightness: Brightness.light, child: page!),
        ),
        home: RetroDesktopScaffold(
          appBar: const RetroDesktopAppBar(title: Text('Add a book')),
          fullBleed: fullBleed,
          footer: RetroDesktopButton(
            const Text('Save'),
            isDefaultAction: true,
            onPressed: () {},
          ),
          body:
              body ??
              RawForm(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    RetroDesktopTextField(
                      labelText: 'Title',
                      validator: (v) => null,
                    ),
                  ],
                ),
              ),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
  }

  Rect save(WidgetTester tester) =>
      tester.getRect(find.byType(RetroDesktopButton));
  Rect window(WidgetTester tester) =>
      tester.getRect(find.byType(RetroDesktopWindow));

  for (final width in [1024.0, 1440.0, 1920.0]) {
    testWidgets('at ${width.toInt()} the key ends where the window ends', (
      tester,
    ) async {
      await pumpPage(tester, Size(width, 900));
      expect(save(tester).right, closeTo(window(tester).right, 1));
      expect(save(tester).right, lessThan(width - 100));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('right to left at 1440 it ends at the window\'s left edge', (
    tester,
  ) async {
    await pumpPage(tester, const Size(1440, 900), direction: TextDirection.rtl);
    expect(save(tester).left, closeTo(window(tester).left, 1));
    expect(save(tester).left, greaterThan(100));
  });

  RetroDesktopDesktop desk({int span = 12, bool marks = false}) =>
      RetroDesktopDesktop(
        marks: marks
            ? const RetroDesktopDeskMarks(
                marks: [(RetroDesktopDeskMark.bin, 'Bin')],
              )
            : null,
        tiles: [
          RetroDesktopWindowColumn(
            span: span,
            windows: const [
              RetroDesktopWindow(
                title: Text('Add a book'),
                child: Text('Title'),
              ),
            ],
          ),
        ],
      );

  testWidgets('on a desk of one 8-column tile it ends where the tile ends', (
    tester,
  ) async {
    await pumpPage(tester, const Size(1440, 900), body: desk(span: 8));
    expect(save(tester).right, closeTo(window(tester).right, 1));
    expect(save(tester).right, lessThan(1000));
    expect(tester.takeException(), isNull);
  });

  for (final direction in TextDirection.values) {
    testWidgets('beside a desk\'s marks it ends where the windows end '
        '(${direction.name})', (tester) async {
      await pumpPage(
        tester,
        const Size(1440, 900),
        direction: direction,
        body: desk(marks: true),
      );
      if (direction == TextDirection.ltr) {
        expect(save(tester).right, closeTo(window(tester).right, 1));
        expect(save(tester).right, lessThan(1440 - 96));
      } else {
        expect(save(tester).left, closeTo(window(tester).left, 1));
        expect(save(tester).left, greaterThan(96));
      }
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('a phone keeps it at the strip\'s end', (tester) async {
    await pumpPage(tester, const Size(390, 844));
    expect(save(tester).right, closeTo(390 - 12, 1));
  });

  testWidgets('a full-bleed page keeps it at the strip\'s end', (tester) async {
    await pumpPage(tester, const Size(1440, 900), fullBleed: true);
    expect(save(tester).right, closeTo(1440 - 24, 1));
  });
}
