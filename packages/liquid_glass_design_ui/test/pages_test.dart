import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

// The page for a router's list: it moves as GlassPageRoute does, a swipe takes it out of the list, and what is on it can change.
void main() {
  late List<Page<void>> pages;
  late List<Object?> removed;
  late StateSetter set;

  Future<void> show(WidgetTester t) async {
    t.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(390, 844);
    addTearDown(t.view.reset);
    removed = [];
    await t.pumpWidget(
      GlassApp(
        home: StatefulBuilder(
          builder: (context, s) {
            set = s;
            return Navigator(
              pages: [...pages],
              onDidRemovePage: (page) {
                removed.add(page.key);
                pages.remove(page);
              },
            );
          },
        ),
      ),
    );
  }

  GlassPage<void> page(String name, {bool canPop = true}) => GlassPage<void>(
    key: ValueKey(name),
    canPop: canPop,
    child: GlassScope(child: Text(name)),
  );

  testWidgets('comes in from the side and a swipe takes it off the list', (
    t,
  ) async {
    pages = [page('First')];
    await show(t);
    set(() => pages.add(page('Second')));
    await t.pump();
    await t.pump(const Duration(milliseconds: 50));
    expect(t.getTopLeft(find.text('Second')).dx, greaterThan(20));
    await t.pumpAndSettle();
    expect(t.getTopLeft(find.text('Second')).dx, 0);
    await t.timedDragFrom(
      const Offset(5, 400),
      const Offset(300, 0),
      const Duration(milliseconds: 200),
    );
    await t.pumpAndSettle();
    expect(removed, [const ValueKey('Second')]);
    expect(find.text('First'), findsOneWidget);
  });

  testWidgets('stays where it may not be popped', (t) async {
    pages = [page('First'), page('Second', canPop: false)];
    await show(t);
    await t.timedDragFrom(
      const Offset(5, 400),
      const Offset(300, 0),
      const Duration(milliseconds: 200),
    );
    await t.pumpAndSettle();
    expect(removed, isEmpty);
    expect(find.text('Second'), findsOneWidget);
  });

  testWidgets('shows the page put in its place under the same key', (t) async {
    pages = [page('First')];
    await show(t);
    set(
      () => pages = [
        const GlassPage<void>(
          key: ValueKey('First'),
          child: GlassScope(child: Text('Changed')),
        ),
      ],
    );
    await t.pumpAndSettle();
    expect(find.text('Changed'), findsOneWidget);
    expect(find.text('First'), findsNothing);
  });

  for (final asks in const [true, false]) {
    testWidgets(
      'a page ${asks ? 'takes the keyboard as it appears' : 'told not to ask leaves the keyboard where it is'}',
      (t) async {
        final first = FocusNode();
        addTearDown(first.dispose);
        await t.pumpWidget(
          WidgetsApp(
            color: const Color(0xFF000000),
            builder: (context, _) => GlassHost(
              brightness: Brightness.light,
              color: const Color(0xFFFFFFFF),
              child: Column(
                children: [
                  Focus(
                    focusNode: first,
                    autofocus: true,
                    child: const SizedBox.square(dimension: 40),
                  ),
                  Expanded(
                    child: Navigator(
                      onGenerateRoute: (settings) => GlassPageRoute<void>(
                        settings: settings,
                        requestFocus: asks,
                        builder: (context) => const SizedBox(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
        await t.pump();
        expect(first.hasPrimaryFocus, !asks);
      },
    );
  }
}
