import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// A field in an alert has the keyboard as the alert opens, without asking for it, as Apple's on an iPhone and on a Mac.
void main() {
  SceneBinding.instance;
  const all = TargetPlatformVariant({TargetPlatform.macOS, TargetPlatform.iOS});

  for (final suggests in [true, false]) {
    for (final asks in [null, 0, 1]) {
      testWidgets(
        'the ${asks == 1 ? 'one that asks' : 'first field'} has the keyboard${asks == 0 ? ', asking for it too' : ''}, '
        '${suggests ? 'with' : 'without'} an answer the alert suggests',
        (t) async {
          final desk = defaultTargetPlatform == TargetPlatform.macOS;
          await ready(
            t,
            size: desk ? const Size(900, 700) : const Size(402, 800),
          );
          final nodes = [FocusNode(), FocusNode()],
              words = TextEditingController(text: 'Untitled');
          addTearDown(() {
            for (final node in nodes) {
              node.dispose();
            }
            words.dispose();
          });
          late BuildContext page;
          await t.pumpWidget(
            GlassApp(
              debugShowCheckedModeBanner: false,
              home: Builder(
                builder: (context) {
                  page = context;
                  return const SizedBox.expand();
                },
              ),
            ),
          );
          final answer = showGlassAlert(
            page,
            title: 'Rename',
            message: 'Give it another name.',
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final (i, node) in nodes.indexed)
                  GlassTextField(
                    focusNode: node,
                    controller: i == 0 ? words : null,
                    autofocus: i == asks,
                  ),
              ],
            ),
            actions: [
              GlassAlertAction(label: 'Cancel', cancel: true, onPressed: () {}),
              GlassAlertAction(
                label: 'Rename',
                isDefaultAction: suggests,
                value: true,
                onPressed: () {},
              ),
            ],
          );
          await t.pumpAndSettle();
          expect(nodes[asks ?? 0].hasPrimaryFocus, isTrue);
          if (desk && asks != 1) {
            expect(words.selection.textInside(words.text), 'Untitled');
          }
          await t.sendKeyEvent(LogicalKeyboardKey.escape);
          await t.pumpAndSettle();
          expect(await answer, isNull);
          await t.pumpWidget(const SizedBox());
        },
        variant: all,
      );
    }
  }
}
