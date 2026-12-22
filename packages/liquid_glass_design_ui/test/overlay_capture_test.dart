import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
// ignore: implementation_imports
import 'package:liquid_glass_design_ui/src/page.dart' show PageLayer;

import 'scene.dart';

// What comes and goes in the app's overlay without drawing anything, such as the handles a text field puts there as it takes the focus,
// leaves the glass on the page as it is: nothing it sees has changed, so it is not captured again. What changes under it still is.
// (GlassHost keeps the routes in a boundary of their own.)
void main() {
  SceneBinding.instance;
  final home = GlobalKey(),
      node = FocusNode(),
      text = TextEditingController(text: 'Hurricane Ridge'),
      tint = ValueNotifier(const Color(0xFF3060C0));
  Widget app() => GlassApp(
    debugShowCheckedModeBanner: false,
    home: ValueListenableBuilder(
      key: home,
      valueListenable: tint,
      builder: (context, c, _) => Stack(
        children: [
          Positioned(
            left: 0,
            top: 0,
            right: 0,
            height: 300,
            child: ColoredBox(color: c),
          ),
          for (var i = 0; i < 3; i++)
            Positioned(
              left: 20 + 130.0 * i,
              top: 120,
              width: 110,
              height: 50,
              child: const Glass(child: SizedBox.expand()),
            ),
          Positioned(
            left: 20,
            top: 400,
            width: 300,
            height: 40,
            // A field repaints itself as it takes the focus (its composition callback); a part keeps it in a boundary of its own.
            child: RepaintBoundary(
              child: EditableText(
                controller: text,
                focusNode: node,
                style: const TextStyle(fontSize: 17, color: Color(0xFF000000)),
                cursorColor: const Color(0xFF0088FF),
                backgroundCursorColor: const Color(0xFF888888),
                selectionControls: emptyTextSelectionControls,
              ),
            ),
          ),
        ],
      ),
    ),
  );

  Future<int> captures(WidgetTester t, void Function() change) async {
    final before = PageLayer.captures;
    change();
    for (var i = 0; i < 6; i++) {
      await t.pump(const Duration(milliseconds: 16));
    }
    return PageLayer.captures - before;
  }

  testWidgets(
    'an overlay entry that draws nothing, put in and taken out, leaves the glass as it is',
    (t) async {
      await ready(t);
      await t.pumpWidget(app());
      await t.pumpAndSettle();
      final entry = OverlayEntry(builder: (context) => const SizedBox.shrink());
      expect(
        await captures(t, () => Overlay.of(home.currentContext!).insert(entry)),
        0,
        reason: 'in',
      );
      expect(await captures(t, entry.remove), 0, reason: 'out');
      entry.dispose();
      expect(
        await captures(t, () => tint.value = const Color(0xFFC06030)),
        greaterThan(0),
        reason: 'a change under the glass is still seen',
      );
    },
  );

  testWidgets(
    'a text field taking and losing the focus leaves the glass as it is',
    (t) async {
      await ready(t);
      await t.pumpWidget(app());
      await t.pumpAndSettle();
      expect(await captures(t, node.requestFocus), 0, reason: 'focus');
      expect(await captures(t, node.unfocus), 0, reason: 'unfocus');
    },
  );
}
