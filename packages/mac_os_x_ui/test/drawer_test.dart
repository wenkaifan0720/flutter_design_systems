// What a drawer does beside its window, and where there isn't room for both.
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mac_os_x_ui/mac_os_x_ui.dart';

import 'app.dart';

/// An app with a mail window and its mailboxes.
class _Mail extends StatefulWidget {
  const _Mail({this.isAtStart = false, this.isOpen = false});

  final bool isAtStart, isOpen;

  @override
  State<_Mail> createState() => _MailState();
}

class _MailState extends State<_Mail> {
  late bool _open = widget.isOpen;

  @override
  Widget build(BuildContext context) => MacOsXDrawer(
    isOpen: _open,
    onClose: () => setState(() => _open = false),
    isAtStart: widget.isAtStart,
    semanticLabel: 'Mailboxes',
    window: MacOsXWindow(
      title: const Text('Inbox'),
      child: Center(
        child: MacOsXButton(
          onPressed: () => setState(() => _open = !_open),
          child: const Text('Mailbox'),
        ),
      ),
    ),
    child: const Kept<int>(0, _counter),
  );

  static Widget _counter(int value, ValueChanged<int> change) => Align(
    alignment: Alignment.topLeft,
    child: MacOsXButton(
      onPressed: () => change(value + 1),
      child: Text('Sent $value'),
    ),
  );
}

Widget _app(Widget child, {bool reduceMotion = false}) => WidgetsApp(
  color: const Color(0xFFEFEFEF),
  debugShowCheckedModeBanner: false,
  pageRouteBuilder: <T>(settings, page) => PageRouteBuilder<T>(
    settings: settings,
    transitionDuration: Duration.zero,
    pageBuilder: (context, _, _) => page(context),
  ),
  builder: (context, navigator) => MediaQuery(
    data: MediaQuery.of(context).copyWith(disableAnimations: reduceMotion),
    child: MacOsXTheme(data: const MacOsXThemeData.light(), child: navigator!),
  ),
  home: child,
);

void main() {
  useWholePixels();

  void size(WidgetTester tester, Size size) {
    tester.view.physicalSize = size;
    addTearDown(tester.view.reset);
  }

  Rect window(WidgetTester tester) => tester.getRect(find.byType(MacOsXWindow));
  Rect drawer(WidgetTester tester) => tester.getRect(
    find
        .ancestor(
          of: find.byType(Kept<int>, skipOffstage: false),
          matching: find.byType(Offstage, skipOffstage: false),
        )
        .first,
  );
  Future<void> press(WidgetTester tester) async {
    await tester.tap(find.text('Mailbox'), kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();
  }

  group('with room for both', () {
    testWidgets('the window makes room for it', (tester) async {
      size(tester, const Size(800, 600));
      await tester.pumpWidget(_app(const _Mail()));
      expect(window(tester), const Rect.fromLTWH(0, 0, 800, 600));
      expect(find.text('Sent 0'), findsNothing);

      await tester.tap(find.text('Mailbox'), kind: PointerDeviceKind.mouse);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 125));
      expect(window(tester).width, closeTo(700, 2));
      await tester.pumpAndSettle();
      expect(window(tester), const Rect.fromLTWH(0, 0, 600, 600));
      // From under the title bar to a little above the lower edge.
      expect(drawer(tester), const Rect.fromLTRB(600, 22, 800, 585));
      await tester.tap(find.text('Sent 0'), kind: PointerDeviceKind.mouse);
      await tester.pump();

      await press(tester);
      expect(window(tester), const Rect.fromLTWH(0, 0, 800, 600));
      await press(tester);
      // What is in it stays as it was.
      expect(find.text('Sent 1'), findsOneWidget);
    }, variant: desktop);

    testWidgets('it can be at the start', (tester) async {
      size(tester, const Size(800, 600));
      await tester.pumpWidget(_app(const _Mail(isAtStart: true, isOpen: true)));
      expect(window(tester), const Rect.fromLTRB(200, 0, 800, 600));
      expect(drawer(tester).left, 0);
      await tester.pumpWidget(
        _app(
          const Directionality(
            textDirection: TextDirection.rtl,
            child: _Mail(isAtStart: true, isOpen: true),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(window(tester), const Rect.fromLTRB(0, 0, 600, 600));
      expect(drawer(tester).right, 800);
    }, variant: desktop);

    testWidgets('Escape is for the app', (tester) async {
      size(tester, const Size(800, 600));
      await tester.pumpWidget(_app(const _Mail(isOpen: true)));
      await tester.tap(find.text('Sent 0'), kind: PointerDeviceKind.mouse);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(window(tester).width, 600);
    }, variant: desktop);
  });

  testWidgets('it is there at once with less motion', (tester) async {
    size(tester, const Size(800, 600));
    await tester.pumpWidget(_app(const _Mail(), reduceMotion: true));
    await tester.tap(find.text('Mailbox'), kind: PointerDeviceKind.mouse);
    await tester.pump();
    expect(window(tester).width, 600);
  }, variant: desktop);

  group('without room for both', () {
    const narrow = Size(402, 800);

    testWidgets('the window moves aside, and a press on it closes', (
      tester,
    ) async {
      size(tester, narrow);
      await tester.pumpWidget(_app(const _Mail()));
      await press(tester);
      expect(window(tester), const Rect.fromLTWH(-200, 0, 402, 800));
      expect(drawer(tester), isA<Rect>());
      expect(drawer(tester).right, 402);
      await tester.tapAt(const Offset(100, 400));
      await tester.pumpAndSettle();
      expect(window(tester), const Rect.fromLTWH(0, 0, 402, 800));
    }, variant: both);

    testWidgets('some of the window always shows', (tester) async {
      size(tester, const Size(240, 400));
      await tester.pumpWidget(_app(const _Mail(isOpen: true)));
      expect(window(tester).right, 56);
      expect(tester.takeException(), isNull);
    }, variant: both);

    testWidgets('the keys are in it, and back where they were', (tester) async {
      size(tester, narrow);
      await tester.pumpWidget(_app(const _Mail()));
      final button = Focus.of(tester.element(find.text('Mailbox')));
      button.requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pumpAndSettle();
      expect(button.hasFocus, isFalse);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(Focus.of(tester.element(find.text('Sent 0'))).hasFocus, isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(window(tester).left, 0);
      expect(button.hasFocus, isTrue);
    }, variant: desktop);

    testWidgets('the back button closes it', (tester) async {
      size(tester, narrow);
      await tester.pumpWidget(_app(const _Mail(isOpen: true)));
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(window(tester).left, 0);
    }, variant: const TargetPlatformVariant({TargetPlatform.android}));

    for (final (way, by, closes) in const [
      ('far', Offset(150, 0), true),
      ('a little', Offset(50, 0), false),
    ]) {
      testWidgets('a finger drags it $way', (tester) async {
        size(tester, narrow);
        await tester.pumpWidget(_app(const _Mail(isOpen: true)));
        final finger = await tester.startGesture(const Offset(100, 400));
        for (var i = 0; i < 10; i++) {
          await finger.moveBy(by / 10, timeStamp: Duration(seconds: i));
          await tester.pump();
        }
        expect(window(tester).left, greaterThan(-200));
        await finger.up(timeStamp: const Duration(seconds: 20));
        await tester.pumpAndSettle();
        expect(window(tester).left, closes ? 0 : -200);
      }, variant: phone);
    }

    testWidgets('a screen reader finds it and the way back alone', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      size(tester, narrow);
      await tester.pumpWidget(_app(const _Mail(isOpen: true)));
      expect(find.bySemanticsLabel('Mailboxes'), findsOneWidget);
      expect(find.bySemanticsLabel('Sent 0'), findsOneWidget);
      expect(find.bySemanticsLabel('Close'), findsOneWidget);
      expect(find.bySemanticsLabel('Mailbox'), findsNothing);
      semantics.dispose();
    }, variant: both);
  });

  testWidgets('a window with a drawer is dragged with it', (tester) async {
    size(tester, const Size(800, 600));
    var place = const Rect.fromLTWH(100, 60, 600, 400);
    await tester.pumpWidget(
      _app(
        StatefulBuilder(
          builder: (context, setState) => Stack(
            children: [
              Positioned.fromRect(
                rect: place,
                child: MacOsXDrawer(
                  isOpen: true,
                  window: MacOsXWindow(
                    title: const Text('Inbox'),
                    place: place,
                    onPlaceChanged: (now) => setState(() => place = now),
                    child: const SizedBox.expand(),
                  ),
                  child: const SizedBox.expand(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.dragFrom(
      const Offset(300, 70),
      const Offset(-40, 30),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pump();
    expect(place, const Rect.fromLTWH(60, 90, 600, 400));
    await tester.dragFrom(
      const Offset(455, 485),
      const Offset(40, 30),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pump();
    expect(place, const Rect.fromLTWH(60, 90, 640, 430));
  }, variant: desktop);
}
