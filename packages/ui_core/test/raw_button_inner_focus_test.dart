// A control that holds another (a row with its menu key at the end) shows
// its focus only while it holds the focus itself: with the key focused, the
// key shows its ring and the row none, so one mark stands on the page.
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

void main() {
  testWidgets('a row shows no focus while its menu key has it', (tester) async {
    var row = <WidgetState>{};
    var key = <WidgetState>{};
    final rowNode = FocusNode(), keyNode = FocusNode();
    addTearDown(rowNode.dispose);
    addTearDown(keyNode.dispose);
    await tester.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF000000),
        pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
          settings: settings,
          pageBuilder: (context, _, _) => builder(context),
        ),
        home: Center(
          child: RawButton(
            focusNode: rowNode,
            onPressed: () {},
            mergeSemantics: false,
            builder: (context, states, _) {
              row = states;
              return SizedBox(
                width: 300,
                height: 48,
                child: Row(
                  children: [
                    const Expanded(child: Text('Proof the map')),
                    RawButton(
                      focusNode: keyNode,
                      onPressed: () {},
                      builder: (context, states, _) {
                        key = states;
                        return const SizedBox.square(dimension: 40);
                      },
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
    // The keyboard moves the focus: the row, then its key, then back.
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(rowNode.hasPrimaryFocus, isTrue);
    expect(row, contains(WidgetState.focused));
    expect(key, isNot(contains(WidgetState.focused)));

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(keyNode.hasPrimaryFocus, isTrue);
    expect(key, contains(WidgetState.focused));
    expect(row, isNot(contains(WidgetState.focused)));

    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await tester.pump();
    expect(rowNode.hasPrimaryFocus, isTrue);
    expect(row, contains(WidgetState.focused));
    expect(key, isNot(contains(WidgetState.focused)));
  });

  testWidgets('a button given no node still tells its own focus', (
    tester,
  ) async {
    var outer = <WidgetState>{};
    await tester.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF000000),
        pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
          settings: settings,
          pageBuilder: (context, _, _) => builder(context),
        ),
        home: Center(
          child: RawButton(
            onPressed: () {},
            builder: (context, states, _) {
              outer = states;
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(width: 40, height: 40),
                  RawButton(
                    onPressed: () {},
                    builder: (context, states, _) =>
                        const SizedBox.square(dimension: 40),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(outer, contains(WidgetState.focused));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(outer, isNot(contains(WidgetState.focused)));
  });
}
