// A spin button keeps its editor as it takes the focus. Built anew, the
// editor took a new node, and on the web the browser's focus left the field
// for the page while Tab had stopped in it.
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'gallery_support.dart' show loadFluent2TestFonts;

/// The node a screen reader has for [focus]: its own, or the one it is merged
/// into, which is the one the browser's focus goes to on the web.
SemanticsNode heardNode(FocusNode focus) {
  RenderObject? box = focus.context!.findRenderObject();
  while (box!.debugSemantics == null) {
    box = box.parent;
  }
  var node = box.debugSemantics!;
  while (node.isMergedIntoParent) {
    node = node.parent!;
  }
  return node;
}

Future<SemanticsNode> tab(WidgetTester tester) async {
  await tester.sendKeyEvent(LogicalKeyboardKey.tab);
  await tester.pump();
  return heardNode(FocusManager.instance.primaryFocus!);
}

void main() {
  setUpAll(loadFluent2TestFonts);

  testWidgets('focus keeps the editor and its node', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF000000),
        localizationsDelegates: const [
          RawWidgetsLocalizations.delegate,
          Fluent2Localizations.delegate,
        ],
        builder: (context, child) => Fluent2Host(child: child!),
        onGenerateRoute: (settings) => PageRouteBuilder<void>(
          settings: settings,
          pageBuilder: (context, _, _) => Center(
            child: Fluent2SpinButton(
              semanticLabel: 'Estimate',
              value: 45,
              min: 5,
              max: 480,
              step: 5,
              format: (v) => '${v.toInt()} min',
              onChanged: (_) {},
            ),
          ),
        ),
      ),
    );
    final editor = tester.state<EditableTextState>(find.byType(EditableText));
    final node = tester.getSemantics(find.byType(EditableText));
    final focused = await tab(tester);
    await tester.pump();
    expect(
      tester.state<EditableTextState>(find.byType(EditableText)),
      same(editor),
    );
    expect(focused, same(node));
    expect(tester.getSemantics(find.byType(EditableText)), same(node));
    expect(editor.widget.focusNode.hasFocus, isTrue);
    semantics.dispose();
  });
}
