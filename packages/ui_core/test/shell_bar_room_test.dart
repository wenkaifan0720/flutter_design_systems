// The bar's room as it leaves and comes back: the page under it takes one
// size, not a new one in every frame of the bar's spring, and no empty strip
// shows between the two.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

const List<RawNavigationDestination> _destinations = [
  RawNavigationDestination(label: 'Books', icon: Icon(IconData(0xe318))),
  RawNavigationDestination(label: 'Add', icon: Icon(IconData(0xe145))),
];

// Counts how often a page is laid out and painted.
class _Count {
  int layouts = 0;
  int paints = 0;
}

class _Counted extends LeafRenderObjectWidget {
  const _Counted(this.count, {super.key});

  final _Count count;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderCounted(count);
}

class _RenderCounted extends RenderBox {
  _RenderCounted(this.count);

  final _Count count;

  @override
  void performLayout() {
    count.layouts++;
    size = constraints.biggest;
  }

  @override
  void paint(PaintingContext context, Offset offset) => count.paints++;
}

Rect _rect(WidgetTester tester, String key) =>
    tester.getRect(find.byKey(ValueKey(key)));

void main() {
  for (final (name, motion) in [
    ('on its own spring', null),
    (
      'on a spring that runs past',
      const RawMotion.spring(dampingRatio: 0.6, stiffness: 380),
    ),
    ('with no motion', RawMotion.none),
  ]) {
    for (final extendBody in [false, true]) {
      testWidgets('$name${extendBody ? ', over the page' : ''}: a page is laid '
          'out once as the bar leaves and once when it is back', (
        tester,
      ) async {
        tester.view.physicalSize = const Size(390, 700);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final root = _Count(), detail = _Count();
        final keys = [
          for (final _ in _destinations) GlobalKey<NavigatorState>(),
        ];
        // The page's foot: a button that stands clear of the bar.
        Widget page(String name, _Count count) => Builder(
          builder: (context) => Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.paddingOf(context).bottom,
            ),
            child: _Counted(count, key: ValueKey(name)),
          ),
        );
        await tester.pumpWidget(
          harness(
            RawAdaptiveShell.branches(
              mode: RawNavigationMode.bar,
              navigationMotion: motion,
              extendBody: extendBody,
              destinations: _destinations,
              selectedIndex: 0,
              onDestinationSelected: (_) {},
              destinationBuilder: (context, destination, details) =>
                  Text(destination.label),
              navigationBuilder: (context, details) => SizedBox(
                key: const ValueKey('bar'),
                height: 64,
                child: Row(children: details.destinations),
              ),
              navigatorKeys: keys,
              branches: [
                (context) => page('root', root),
                (context) => const SizedBox(),
              ],
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(_rect(tester, 'root').bottom, 636);

        root
          ..layouts = 0
          ..paints = 0;
        keys[0].currentState!
            .push(
              PageRouteBuilder<void>(
                pageBuilder: (context, _, _) => page('detail', detail),
              ),
            )
            .ignore();
        await tester.pump();
        var frames = 0;
        while (tester.binding.hasScheduledFrame && frames < 200) {
          frames++;
          await tester.pump(const Duration(milliseconds: 16));
          if (find.byKey(const ValueKey('detail')).evaluate().isNotEmpty) {
            expect(
              _rect(tester, 'detail').bottom,
              700,
              reason: 'frame $frames',
            );
          }
        }
        expect(_rect(tester, 'bar').top, 700);
        expect(root.layouts, lessThanOrEqualTo(1));
        expect(detail.layouts, lessThanOrEqualTo(2));
        expect(detail.paints, lessThanOrEqualTo(2));

        root
          ..layouts = 0
          ..paints = 0;
        keys[0].currentState!.pop();
        await tester.pump();
        frames = 0;
        while (tester.binding.hasScheduledFrame && frames < 200) {
          frames++;
          await tester.pump(const Duration(milliseconds: 16));
          final bar = _rect(tester, 'bar'), shown = _rect(tester, 'root');
          expect(shown.bottom, anyOf(700, 636), reason: 'frame $frames');
          if (shown.bottom == 636) {
            expect(bar.top, 636, reason: 'the bar is in, frame $frames');
          }
        }
        expect(_rect(tester, 'root').bottom, 636);
        expect(root.layouts, lessThanOrEqualTo(2));
        expect(root.paints, lessThanOrEqualTo(2));
      });
    }
  }

  for (final extendBody in [false, true]) {
    testWidgets('what stands at the page\'s foot rides on the bar'
        '${extendBody ? ', the bar over the page' : ''}', (tester) async {
      tester.view.physicalSize = const Size(390, 700);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final list = _Count();
      final keys = [for (final _ in _destinations) GlobalKey<NavigatorState>()];
      var pressed = 0;
      // A page with a bar along its top, a row of buttons at its foot and a
      // button floating over that.
      Widget page(String name, _Count count) => Builder(
        builder: (context) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.paddingOf(context).bottom,
          ),
          child: Column(
            children: [
              RawToasterKeepClear(
                child: SizedBox(key: ValueKey('$name top'), height: 40),
              ),
              Expanded(
                child: Stack(
                  children: [
                    Positioned.fill(child: _Counted(count)),
                    PositionedDirectional(
                      end: 16,
                      bottom: 16,
                      child: RawToasterKeepClear(
                        child: GestureDetector(
                          onTap: () => pressed++,
                          child: SizedBox(
                            key: ValueKey('$name floating'),
                            width: 56,
                            height: 56,
                            child: const Text('New'),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              RawToasterKeepClear(
                child: SizedBox(key: ValueKey('$name foot'), height: 30),
              ),
            ],
          ),
        ),
      );
      await tester.pumpWidget(
        harness(
          RawToaster(
            toastBuilder: (context, toast) => const SizedBox(),
            child: RawAdaptiveShell.branches(
              mode: RawNavigationMode.bar,
              extendBody: extendBody,
              destinations: _destinations,
              selectedIndex: 0,
              onDestinationSelected: (_) {},
              destinationBuilder: (context, destination, details) =>
                  Text(destination.label),
              navigationBuilder: (context, details) => SizedBox(
                key: const ValueKey('bar'),
                height: 64,
                child: Row(children: details.destinations),
              ),
              navigatorKeys: keys,
              branches: [
                (context) => page('root', list),
                (context) => const SizedBox(),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      void rides(String name, String at) {
        final top = _rect(tester, 'bar').top;
        expect(
          _rect(tester, '$name foot').bottom,
          moreOrLessEquals(top, epsilon: 0.01),
          reason: at,
        );
        expect(
          _rect(tester, '$name floating').bottom,
          moreOrLessEquals(top - 46, epsilon: 0.01),
          reason: at,
        );
        expect(_rect(tester, '$name top').top, 0, reason: at);
      }

      rides('root', 'at rest');
      keys[0].currentState!
          .push(
            PageRouteBuilder<void>(
              // It comes up from the foot.
              transitionsBuilder: (context, animation, _, child) =>
                  SlideTransition(
                    position: animation.drive(
                      Tween(begin: const Offset(0, 1), end: Offset.zero),
                    ),
                    child: child,
                  ),
              pageBuilder: (context, _, _) => page('detail', _Count()),
            ),
          )
          .ignore();
      await tester.pump();
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        rides('root', 'going, frame $i');
        final detail = _rect(tester, 'detail top').top;
        expect(
          _rect(tester, 'detail foot').bottom - detail,
          moreOrLessEquals(_rect(tester, 'bar').top, epsilon: 0.01),
          reason: 'its own page, frame $i',
        );
      }
      await tester.pumpAndSettle();
      rides('detail', 'the bar gone');

      keys[0].currentState!.pop();
      await tester.pump();
      list
        ..layouts = 0
        ..paints = 0;
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        rides('root', 'back, frame $i');
      }
      expect(_rect(tester, 'bar').top, inExclusiveRange(636, 700));
      expect(list.layouts, 0);
      expect(list.paints, lessThanOrEqualTo(1));
      // It is pressed where it shows.
      await tester.pumpAndSettle();
      rides('root', 'back');
      expect(list.layouts, 1);
      pressed = 0;
      await tester.tap(find.byKey(const ValueKey('root floating')));
      expect(pressed, 1);
    });
  }

  testWidgets('a button riding on the bar takes a press where it shows', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    var pressed = 0;
    Widget shell({required bool showNavigation}) => harness(
      RawAdaptiveShell(
        mode: RawNavigationMode.bar,
        showNavigation: showNavigation,
        destinations: _destinations,
        selectedIndex: 0,
        onDestinationSelected: (_) {},
        destinationBuilder: (context, destination, details) =>
            Text(destination.label),
        navigationBuilder: (context, details) =>
            SizedBox(height: 64, child: Row(children: details.destinations)),
        body: Stack(
          children: [
            PositionedDirectional(
              end: 16,
              bottom: 16,
              child: RawToasterKeepClear(
                child: GestureDetector(
                  onTap: () => pressed++,
                  child: const SizedBox(
                    key: ValueKey('floating'),
                    width: 56,
                    height: 20,
                    child: Text('New'),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
    await tester.pumpWidget(shell(showNavigation: true));
    await tester.pumpWidget(shell(showNavigation: false));
    await tester.pump(const Duration(milliseconds: 16));
    final at = _rect(tester, 'floating');
    expect(at.bottom, inExclusiveRange(620, 684));
    await tester.tapAt(at.center);
    expect(pressed, 1);
    await tester.pumpAndSettle();
    expect(_rect(tester, 'floating').bottom, 684);
    await tester.tapAt(_rect(tester, 'floating').center);
    expect(pressed, 2);
  });

  testWidgets('sent away again before it is in, the page keeps its height', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final count = _Count();
    Widget shell({required bool showNavigation}) => harness(
      RawAdaptiveShell(
        mode: RawNavigationMode.bar,
        showNavigation: showNavigation,
        destinations: _destinations,
        selectedIndex: 0,
        onDestinationSelected: (_) {},
        destinationBuilder: (context, destination, details) =>
            Text(destination.label),
        navigationBuilder: (context, details) => SizedBox(
          key: const ValueKey('bar'),
          height: 64,
          child: Row(children: details.destinations),
        ),
        body: _Counted(count, key: const ValueKey('body')),
      ),
    );
    await tester.pumpWidget(shell(showNavigation: false));
    await tester.pumpAndSettle();
    expect(_rect(tester, 'body').height, 700);
    count.layouts = 0;
    for (final shown in [true, false, true, false]) {
      await tester.pumpWidget(shell(showNavigation: shown));
      await tester.pump(const Duration(milliseconds: 60));
      expect(_rect(tester, 'body').height, 700);
    }
    await tester.pumpAndSettle();
    expect(_rect(tester, 'body').height, 700);
    expect(_rect(tester, 'bar').top, 700);
    expect(count.layouts, 0);
  });
}
