// A sheet that is opened with a key gives its first control the focus, at a phone's width and in a wide window, and
// gives it back to what opened it.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';

void main() {
  for (final width in [402.0, 1440.0]) {
    testWidgets('the first control of a sheet has the focus, $width wide', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, 900);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        NeumorphicApp(
          home: Center(
            child: Builder(
              builder: (context) => NeumorphicButton(
                onPressed: () => showNeumorphicBottomSheet<void>(
                  context,
                  builder: (context) => const NeumorphicBottomSheet(
                    title: Text('Delivery note'),
                    child: Text('Leave the parcel at the side door.'),
                  ),
                ),
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      // Whether a control of the page or of the sheet has the focus.
      bool focused({required bool inSheet}) {
        final node = FocusManager.instance.primaryFocus!;
        final sheet = node.context!
            .findAncestorWidgetOfExactType<NeumorphicBottomSheet>();
        return node is! FocusScopeNode && (sheet != null) == inSheet;
      }

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(focused(inSheet: false), isTrue);

      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(focused(inSheet: true), isTrue);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(focused(inSheet: false), isTrue);
    });
  }
}
