// What is opened from a page comes in over that page, and uncovers it again.
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/src/page_turn.dart';
import 'package:ui_core/ui_core.dart'
    show RawButton, RawListSelection, RawListSelectionItem;

class _Page extends StatelessWidget {
  const _Page(this.name) : super(key: null);

  final String name;

  @override
  Widget build(BuildContext context) => ListView.builder(
    itemBuilder: (_, i) => SizedBox(height: 100, child: Text('$name $i')),
  );
}

class _Tasks extends StatelessWidget {
  const _Tasks(this.app);

  final _App app;

  @override
  Widget build(BuildContext context) => WhatIsOpen(
    changes: app.open,
    opened: () => app.open.value,
    builder: (context, id) => OpensOver(
      place: this,
      opened: id,
      leadsBack: app.leadsBack ? () => true : null,
      close: app.close,
      route: (builder) => PageRouteBuilder<void>(
        pageBuilder: (context, _, _) => builder(context),
        transitionsBuilder: (_, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
      list: (_) => const Text('the board'),
      page: (_, id) => Text('task $id'),
    ),
  );
}

/// A page named [name], opened from the one named [from], to which it leads back.
class _Over extends StatelessWidget {
  _Over(this.at, this.name, this.from) : super(key: ValueKey(name));

  final ValueNotifier<String> at;
  final String name, from;

  @override
  Widget build(BuildContext context) => WhatIsOpen(
    changes: at,
    opened: () => at.value == name ? name : null,
    builder: (context, id) => OpensOver(
      place: this,
      opened: id,
      leadsBack: () => at.value == from,
      close: () => at.value = from,
      route: (builder) => PageRouteBuilder<void>(
        pageBuilder: (context, _, _) => builder(context),
        transitionsBuilder: (_, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
      list: (_) => const Text('the board'),
      page: (_, id) => Text(id),
    ),
  );
}

class _App {
  final place = ValueNotifier('today');
  final open = ValueNotifier<String?>(null);
  bool leadsBack = false;

  void close() {
    open.value = null;
    if (leadsBack) place.value = 'today';
  }
}

void main() {
  Widget appOf(Widget page) => WidgetsApp(
    color: const Color(0xFFFFFFFF),
    pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
      settings: settings,
      pageBuilder: (context, _, _) => builder(context),
    ),
    home: page,
  );

  Future<_App> start(WidgetTester tester, {bool leadsBack = false}) async {
    final app = _App()..leadsBack = leadsBack;
    await tester.pumpWidget(
      appOf(
        ValueListenableBuilder(
          valueListenable: app.place,
          builder: (context, place, _) => PageTurn(
            child: place == 'tasks' ? _Tasks(app) : const _Page('today'),
          ),
        ),
      ),
    );
    return app;
  }

  void open(_App app, [String id = 'one']) {
    app.open.value = id;
    app.place.value = 'tasks';
  }

  Future<void> frames(WidgetTester tester, void Function() check) async {
    for (var frame = 0; frame < 60; frame++) {
      await tester.pump(const Duration(milliseconds: 16));
      check();
    }
  }

  final today = find.text('today 1'), board = find.text('the board');

  testWidgets('it comes in over the page, and has the list under it then', (
    tester,
  ) async {
    final app = await start(tester);
    open(app);
    await tester.pump();
    expect(today, findsOneWidget);
    expect(board, findsNothing);
    await tester.pump(const Duration(milliseconds: 100));
    expect(today, findsOneWidget);
    expect(find.text('task one'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(today, findsNothing);
    app.close();
    await frames(tester, () => expect(today, findsNothing));
    expect(board, findsOneWidget);
    expect(find.text('task one'), findsNothing);
  });

  testWidgets('it uncovers the page it leads back to, as that was', (
    tester,
  ) async {
    final app = await start(tester, leadsBack: true);
    await tester.drag(find.byType(ListView), const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(find.text('today 4'), findsOneWidget);
    expect(find.text('today 0'), findsNothing);
    open(app);
    await frames(tester, () => expect(board, findsNothing));
    expect(find.text('task one'), findsOneWidget);
    app.close();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('today 4'), findsOneWidget);
    expect(find.text('task one'), findsOneWidget);
    await frames(tester, () => expect(board, findsNothing));
    expect(find.text('task one'), findsNothing);
    expect(find.text('today 4'), findsOneWidget);
    expect(find.text('today 0'), findsNothing);
    open(app, 'two');
    await tester.pumpAndSettle();
    expect(find.text('task two'), findsOneWidget);
  });

  testWidgets('the step back of the phone leads there, too', (tester) async {
    final app = await start(tester, leadsBack: true);
    open(app);
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await frames(tester, () => expect(board, findsNothing));
    expect(app.place.value, 'today');
    expect(today, findsOneWidget);
    expect(find.text('task one'), findsNothing);
  });

  testWidgets('what is opened from an opened page leads back to that, and that '
      'to its own', (tester) async {
    final at = ValueNotifier('today');
    addTearDown(at.dispose);
    await tester.pumpWidget(
      appOf(
        ValueListenableBuilder(
          valueListenable: at,
          builder: (context, now, _) => PageTurn(
            child: switch (now) {
              'today' => const _Page('today'),
              'a talk' => _Over(at, now, 'today'),
              _ => _Over(at, now, 'a talk'),
            },
          ),
        ),
      ),
    );
    final talk = find.text('a talk'), task = find.text('a task');
    // Both pages are seen on the way from one to the other, and never the board.
    Future<void> go(String to, Finder from, Finder next) async {
      at.value = to;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(from, findsOneWidget, reason: 'to $to');
      expect(next, findsOneWidget, reason: 'to $to');
      await frames(tester, () => expect(board, findsNothing));
      expect(from, findsNothing, reason: 'to $to');
      expect(next, findsOneWidget, reason: 'to $to');
    }

    await go('a talk', today, talk);
    await go('a task', talk, task);
    await go('a talk', task, talk);
    await go('today', talk, today);
    // Left for another page, nothing stays under that one.
    await go('a talk', today, talk);
    await go('a task', talk, task);
    at.value = 'today';
    await frames(tester, () => expect(board, findsNothing));
    expect(today, findsOneWidget);
    await go('a talk', today, talk);
  });

  testWidgets('what is open from the start stands there at once', (
    tester,
  ) async {
    final app = _App()
      ..open.value = 'one'
      ..place.value = 'tasks';
    await tester.pumpWidget(appOf(PageTurn(child: _Tasks(app))));
    expect(find.text('task one'), findsOneWidget);
    expect(board, findsNothing);
    app.close();
    await tester.pumpAndSettle();
    expect(board, findsOneWidget);
  });

  testWidgets('the next page takes the keyboard, but not from a list that it '
      'follows', (tester) async {
    final place = ValueNotifier('today');
    addTearDown(place.dispose);
    Widget button(String text, VoidCallback act, [FocusNode? focus]) =>
        RawButton(
          focusNode: focus,
          onPressed: act,
          builder: (_, _, _) => Text(text),
        );
    await tester.pumpWidget(
      appOf(
        ValueListenableBuilder(
          valueListenable: place,
          builder: (context, now, _) => Row(
            children: [
              SizedBox(
                width: 200,
                child: Column(
                  children: [
                    button('open today', () => place.value = 'today'),
                    RawListSelection<String>(
                      values: const ['today', 'time', 'team'],
                      selected: {now},
                      onChanged: (chosen) => place.value = chosen.single,
                      child: Column(
                        children: [
                          for (final name in ['today', 'time', 'team'])
                            RawListSelectionItem<String>(
                              value: name,
                              builder: (_, row) =>
                                  button('to $name', row.press, row.focusNode),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: PageTurn(
                  child: KeyedSubtree(key: ValueKey(now), child: _Page(now)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    Future<(String, bool)> after(LogicalKeyboardKey? key) async {
      if (key != null) await tester.sendKeyEvent(key);
      await tester.pumpAndSettle();
      final at = FocusManager.instance.primaryFocus!.context!;
      return (
        place.value,
        at.findAncestorWidgetOfExactType<PageTurn>() != null,
      );
    }

    await tester.tap(find.text('to time'), kind: PointerDeviceKind.mouse);
    expect(await after(null), ('time', false));
    expect(await after(LogicalKeyboardKey.arrowDown), ('team', false));
    expect(await after(LogicalKeyboardKey.arrowUp), ('time', false));
    // From elsewhere, as Search does it, with the focus on another row.
    place.value = 'team';
    expect(await after(null), ('team', true));
    Focus.of(tester.element(find.text('open today'))).requestFocus();
    await tester.pump();
    expect(await after(LogicalKeyboardKey.enter), ('today', true));
  });

  testWidgets('another opened while it stands takes its place', (tester) async {
    final app = await start(tester);
    open(app);
    await tester.pumpAndSettle();
    app.open.value = 'two';
    await tester.pump();
    expect(find.text('task two'), findsOneWidget);
    expect(find.text('task one'), findsNothing);
    expect(board, findsNothing);
  });
}
