import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';

// The arrow keys go through the rows of the side list, past what stands between
// them, and open nothing. Tab stops where it did.
void main() {
  testWidgets('Up, Down, Home and End go through the rows of the side list', (
    tester,
  ) async {
    final nodes = {
      for (final name in ['Today', 'New project', 'Field guide', 'Tally'])
        name: FocusNode(debugLabel: name),
    };
    addTearDown(() {
      for (final node in nodes.values) {
        node.dispose();
      }
    });
    Widget control(String name) => Focus(
      focusNode: nodes[name],
      child: SizedBox(height: 40, child: Text(name)),
    );
    await tester.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF000000),
        home: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 200,
            height: 130,
            child: StintSide(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    StintOpenRow(open: true, child: control('Today')),
                    control('New project'),
                    StintOpenRow(open: false, child: control('Field guide')),
                    const SizedBox(height: 200),
                    StintOpenRow(open: false, child: control('Tally')),
                  ],
                ),
              ),
            ),
          ),
        ),
        pageRouteBuilder: <T>(RouteSettings settings, WidgetBuilder builder) =>
            PageRouteBuilder<T>(
              settings: settings,
              pageBuilder: (context, _, _) => builder(context),
            ),
      ),
    );
    await tester.pumpAndSettle();
    String focused() => FocusManager.instance.primaryFocus!.debugLabel!;
    Future<void> press(LogicalKeyboardKey key) async {
      await tester.sendKeyEvent(key);
      await tester.pumpAndSettle();
    }

    nodes['Today']!.requestFocus();
    await tester.pump();
    for (final (key, name) in [
      (LogicalKeyboardKey.arrowDown, 'Field guide'),
      (LogicalKeyboardKey.arrowDown, 'Tally'),
      (LogicalKeyboardKey.arrowDown, 'Tally'),
      (LogicalKeyboardKey.arrowUp, 'Field guide'),
      (LogicalKeyboardKey.end, 'Tally'),
      (LogicalKeyboardKey.home, 'Today'),
      (LogicalKeyboardKey.arrowUp, 'Today'),
      (LogicalKeyboardKey.tab, 'New project'),
      (LogicalKeyboardKey.arrowDown, 'Field guide'),
    ]) {
      await press(key);
      expect(focused(), name, reason: key.keyLabel);
      expect(
        tester
            .getRect(find.byType(StintSide))
            .contains(tester.getCenter(find.text(name))),
        isTrue,
        reason: '$name is in sight',
      );
    }
  });
}
