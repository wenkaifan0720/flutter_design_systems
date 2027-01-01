import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_test/flutter_test.dart';
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

Future<void> _pump(
  WidgetTester tester,
  Widget bar, {
  Size window = const Size(1000, 600),
  Fluent2Device device = Fluent2Device.windows,
  TextDirection direction = TextDirection.ltr,
  double scale = 1,
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = window;
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  await tester.pumpWidget(
    Fluent2App(
      device: device,
      brightness: Brightness.light,
      home: Directionality(
        textDirection: direction,
        child: Column(
          children: [
            bar,
            const Expanded(child: SizedBox()),
          ],
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Finder _button(String label) => find.byWidgetPredicate(
  (w) => w is Fluent2Pressable && w.semanticLabel == label,
);

Color? _colorOf(WidgetTester tester, String text) =>
    tester.renderObject<RenderParagraph>(find.text(text)).text.style?.color;

void main() {
  testWidgets('has the sizes of Windows', (tester) async {
    await _pump(
      tester,
      Fluent2TitleBar(
        icon: const SizedBox.square(key: ValueKey('icon'), dimension: 32),
        title: const Text('Northwind'),
        subtitle: const Text('Preview'),
        onMinimize: () {},
        onMaximize: () {},
        onClose: () {},
      ),
    );
    expect(tester.getSize(find.byType(Fluent2TitleBar)), const Size(1000, 32));
    final icon = tester.getRect(find.byKey(const ValueKey('icon')));
    expect(icon, const Rect.fromLTWH(16, 8, 16, 16));
    expect(tester.getTopLeft(find.text('Northwind')), const Offset(48, 8));
    expect(
      tester.getTopLeft(find.text('Preview')).dx,
      tester.getTopRight(find.text('Northwind')).dx + 8,
    );
    for (final (i, name) in ['Minimize', 'Maximize', 'Close'].indexed) {
      expect(
        tester.getRect(_button(name)),
        Rect.fromLTWH(1000 - 46.0 * (3 - i), 0, 46, 32),
        reason: name,
      );
    }
  });

  testWidgets('the signs of its buttons have lines of 1, on any screen', (
    tester,
  ) async {
    for (final maximized in [false, true]) {
      await _pump(
        tester,
        Fluent2TitleBar(
          onMinimize: () {},
          onMaximize: () {},
          maximized: maximized,
          onClose: () {},
        ),
      );
      for (final name in [
        'Minimize',
        if (maximized) 'Restore down' else 'Maximize',
        'Close',
      ]) {
        final sign = find.descendant(
          of: _button(name),
          matching: find.byType(CustomPaint),
        );
        expect(
          tester.renderObject(sign.last),
          name == 'Minimize' || name == 'Close'
              ? (paints..line(strokeWidth: 1))
              : (paints..rrect(strokeWidth: 1)),
          reason: name,
        );
      }
    }
  });

  testWidgets('is taller with a control in it', (tester) async {
    await _pump(
      tester,
      Fluent2TitleBar(
        title: const Text('Northwind'),
        actions: const [Fluent2Avatar(name: 'Ada Lovelace')],
        onClose: () {},
      ),
    );
    expect(tester.getSize(find.byType(Fluent2TitleBar)).height, 48);
    expect(tester.getSize(_button('Close')), const Size(46, 48));
    // Some room to take hold of the window.
    expect(tester.getRect(find.byType(Fluent2Avatar)).right, 1000 - 46 - 48);
  });

  testWidgets('grows with the text', (tester) async {
    await _pump(
      tester,
      const Fluent2TitleBar(title: Text('Northwind')),
      scale: 2,
    );
    expect(
      tester.getSize(find.byType(Fluent2TitleBar)).height,
      greaterThanOrEqualTo(tester.getSize(find.text('Northwind')).height + 8),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('has the back button and the menu button at the start', (
    tester,
  ) async {
    final log = <String>[];
    Widget bar({bool canGoBack = true}) => Fluent2TitleBar(
      title: const Text('Northwind'),
      onBack: () => log.add('back'),
      canGoBack: canGoBack,
      onToggle: () => log.add('menu'),
    );
    await _pump(tester, bar());
    expect(tester.getRect(_button('Back')), const Rect.fromLTWH(4, 2, 40, 28));
    expect(
      tester.getRect(_button('Show menu')),
      const Rect.fromLTWH(48, 2, 40, 28),
    );
    expect(tester.getTopLeft(find.text('Northwind')).dx, 104);
    await tester.tap(_button('Back'));
    await tester.tap(_button('Show menu'));
    expect(log, ['back', 'menu']);

    await _pump(tester, bar(canGoBack: false));
    await tester.tap(_button('Back'), warnIfMissed: false);
    expect(log, ['back', 'menu']);
  });

  testWidgets('moves the window by what is empty and by its title', (
    tester,
  ) async {
    final log = <String>[];
    await _pump(
      tester,
      Fluent2TitleBar(
        title: const Text('Northwind'),
        content: Fluent2SearchBox(onChanged: (_) {}),
        onMove: () => log.add('move'),
        onMaximize: () => log.add('maximize'),
        onWindowMenu: () => log.add('menu'),
      ),
    );
    Future<void> drag(Offset at) async {
      await tester.dragFrom(
        at,
        const Offset(30, 10),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pumpAndSettle();
    }

    await drag(tester.getCenter(find.text('Northwind')));
    expect(log, ['move']);
    await drag(const Offset(900, 24));
    expect(log, ['move', 'move']);
    // The field and the buttons keep their own presses.
    await drag(tester.getCenter(find.byType(Fluent2SearchBox)));
    await drag(tester.getCenter(_button('Maximize')));
    expect(log, ['move', 'move']);
    log.clear();

    final title = tester.getCenter(find.text('Northwind'));
    await tester.tapAt(title);
    await tester.pump(const Duration(milliseconds: 60));
    await tester.tapAt(title);
    await tester.pumpAndSettle();
    expect(log, ['maximize']);
    await tester.tapAt(title, buttons: kSecondaryButton);
    await tester.pumpAndSettle();
    expect(log, ['maximize', 'menu']);
  });

  testWidgets('a press on a button of the window does it at once', (
    tester,
  ) async {
    final log = <String>[];
    await _pump(
      tester,
      Fluent2TitleBar(
        onMinimize: () => log.add('minimize'),
        onMaximize: () => log.add('restore'),
        maximized: true,
        onClose: () => log.add('close'),
      ),
    );
    expect(_button('Maximize'), findsNothing);
    for (final name in ['Minimize', 'Restore down', 'Close']) {
      await tester.tap(_button(name));
    }
    expect(log, ['minimize', 'restore', 'close']);
  });

  testWidgets('has no button for what the app can not do', (tester) async {
    await _pump(tester, Fluent2TitleBar(onClose: () {}));
    expect(_button('Minimize'), findsNothing);
    expect(_button('Maximize'), findsNothing);
    expect(_button('Close'), findsOneWidget);
    expect(_button('Back'), findsNothing);
  });

  testWidgets('Tab goes past the buttons of the window', (tester) async {
    await _pump(
      tester,
      Fluent2TitleBar(
        onBack: () {},
        onMinimize: () {},
        onMaximize: () {},
        onClose: () {},
      ),
    );
    for (var i = 0; i < 4; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      final at = FocusManager.instance.primaryFocus!.rect;
      expect(at.left, lessThan(100));
    }
  });

  testWidgets('has its content in the middle of the window', (tester) async {
    Widget bar(String title) => Fluent2TitleBar(
      title: Text(title),
      content: const SizedBox(key: ValueKey('content'), width: 300, height: 32),
      onMinimize: () {},
      onMaximize: () {},
      onClose: () {},
    );
    final content = find.byKey(const ValueKey('content'));
    await _pump(tester, bar('Northwind'));
    expect(tester.getRect(content), const Rect.fromLTWH(350, 8, 300, 32));

    // Beside a long title it stands next to it.
    await _pump(tester, bar('Northwind' * 4), window: const Size(800, 600));
    expect(
      tester.getRect(content).left,
      tester.getRect(find.byType(Text).first).right + 8,
    );

    // In a narrow window the title gives way.
    await _pump(tester, bar('Northwind'), window: const Size(600, 600));
    expect(find.text('Northwind'), findsNothing);
    expect(tester.getSize(content).width, 300);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a search field gets 580 at most', (tester) async {
    Widget bar() => Fluent2TitleBar(
      title: const Text('Northwind'),
      content: Fluent2SearchBox(onChanged: (_) {}),
    );
    await _pump(tester, bar(), window: const Size(1400, 600));
    expect(tester.getSize(find.byType(Fluent2SearchBox)).width, 580);
    await _pump(tester, bar(), window: const Size(360, 600));
    expect(tester.takeException(), isNull);
  });

  testWidgets('a long title ends in dots before the buttons', (tester) async {
    await _pump(
      tester,
      Fluent2TitleBar(title: Text('Northwind' * 20), onClose: () {}),
      window: const Size(400, 600),
    );
    expect(
      tester.getRect(find.byType(Text)).right,
      lessThanOrEqualTo(400 - 46 - 48),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('is the other way round from right to left', (tester) async {
    await _pump(
      tester,
      Fluent2TitleBar(
        title: const Text('Northwind'),
        onBack: () {},
        onMinimize: () {},
        onClose: () {},
      ),
      direction: TextDirection.rtl,
    );
    expect(tester.getRect(_button('Close')).left, 0);
    expect(tester.getRect(_button('Minimize')).left, 46);
    expect(tester.getRect(_button('Back')).right, 996);
    expect(tester.getTopRight(find.text('Northwind')).dx, 952);
  });

  testWidgets('turns pale while another window has the focus', (tester) async {
    await _pump(
      tester,
      Fluent2TitleBar(
        icon: const Fluent2Icon(Fluent2Icons.mail),
        title: const Text('Northwind'),
        onClose: () {},
      ),
    );
    final before = _colorOf(tester, 'Northwind');
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pumpAndSettle();
    expect(_colorOf(tester, 'Northwind'), const Color(0x72000000));
    expect(
      tester
          .widget<Opacity>(
            find
                .ancestor(
                  of: find.byType(Fluent2Icon),
                  matching: find.byType(Opacity),
                )
                .first,
          )
          .opacity,
      .5,
    );
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(_colorOf(tester, 'Northwind'), before);
  });

  testWidgets('the close button is red under the pointer', (tester) async {
    await _pump(tester, Fluent2TitleBar(onMinimize: () {}, onClose: () {}));
    Color fill(String name) => tester
        .widget<Container>(
          find.descendant(of: _button(name), matching: find.byType(Container)),
        )
        .color!;
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: tester.getCenter(_button('Close')));
    await tester.pumpAndSettle();
    expect(fill('Close'), const Color(0xFFC42B1C));
    await mouse.moveTo(tester.getCenter(_button('Minimize')));
    await tester.pumpAndSettle();
    expect(fill('Close').a, 0);
    expect(fill('Minimize'), const Color(0x09000000));
  });

  testWidgets('works over the pages of an app', (tester) async {
    var closed = false;
    await tester.pumpWidget(
      Fluent2App(
        device: Fluent2Device.windows,
        builder: (context, child) => Column(
          children: [
            Fluent2TitleBar(
              title: const Text('Northwind'),
              onClose: () => closed = true,
            ),
            Expanded(child: child!),
          ],
        ),
        home: Builder(
          builder: (context) => Fluent2Button(
            onPressed: () => showFluent2Dialog<void>(
              context,
              builder: (context) => const Fluent2Dialog(title: Text('Sure?')),
            ),
            child: const Text('Ask'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Ask'));
    await tester.pumpAndSettle();
    expect(find.text('Sure?'), findsOneWidget);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: tester.getCenter(_button('Close')));
    await tester.pump(const Duration(seconds: 2));
    expect(tester.takeException(), isNull);
    await tester.tap(_button('Close'));
    expect(closed, isTrue);
  });

  testWidgets('over the pages with an overlay, its buttons tell their names', (
    tester,
  ) async {
    await tester.pumpWidget(
      Fluent2App(
        device: Fluent2Device.windows,
        builder: (context, child) => Overlay.wrap(
          child: Column(
            children: [
              Fluent2TitleBar(
                content: Fluent2SearchBox(onChanged: (_) {}),
                onClose: () {},
              ),
              Expanded(child: child!),
            ],
          ),
        ),
        home: const Text('Page'),
      ),
    );
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: tester.getCenter(_button('Close')));
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text('Close'), findsOneWidget);
    await tester.tap(find.byType(EditableText));
    await tester.enterText(find.byType(EditableText), 'Ada');
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('says its buttons and its title', (tester) async {
    final semantics = tester.ensureSemantics();
    await _pump(
      tester,
      Fluent2TitleBar(title: const Text('Northwind'), onClose: () {}),
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('Close')),
      isSemantics(isButton: true, hasTapAction: true, label: 'Close'),
    );
    expect(find.bySemanticsLabel('Northwind'), findsOneWidget);
    semantics.dispose();
  });
}
