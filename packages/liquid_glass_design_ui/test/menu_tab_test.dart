import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// Tab in an open menu goes from row to row and closes nothing; in a Mac's menu it does nothing.
void main() {
  SceneBinding.instance;
  for (final desk in [false, true]) {
    for (final held in [false, true]) {
      testWidgets(
        'Tab leaves ${desk ? "a Mac's" : "an iPad's"} ${held ? 'context menu' : 'menu'} open',
        (t) async {
          await ready(t, size: const Size(900, 700));
          final chosen = <String>[];
          final items = [
            for (final name in ['Copy', 'Share', 'Delete'])
              GlassMenuItem(label: name, onPressed: () => chosen.add(name)),
          ];
          const face = SizedBox(width: 120, height: 40, child: Text('Open'));
          await t.pumpWidget(
            GlassApp(
              debugShowCheckedModeBanner: false,
              home: Center(
                child: held
                    ? GlassContextMenu(items: items, child: face)
                    : GlassMenu(items: items, child: face),
              ),
            ),
          );
          await t.pumpAndSettle();
          if (held) {
            await t.tap(
              find.text('Open'),
              kind: PointerDeviceKind.mouse,
              buttons: kSecondaryButton,
            );
          } else {
            await t.sendKeyEvent(LogicalKeyboardKey.tab);
            await t.sendKeyEvent(LogicalKeyboardKey.space);
          }
          await t.pumpAndSettle();
          expect(find.text('Share'), findsOneWidget);
          await t.sendKeyEvent(LogicalKeyboardKey.home);
          await t.sendKeyEvent(LogicalKeyboardKey.tab);
          await t.pumpAndSettle();
          expect(find.text('Share'), findsOneWidget);
          await t.sendKeyEvent(LogicalKeyboardKey.enter);
          await t.pumpAndSettle();
          expect(find.text('Share'), findsNothing);
          expect(chosen, [desk ? 'Copy' : 'Share']);
        },
        variant: TargetPlatformVariant.only(
          desk ? TargetPlatform.macOS : TargetPlatform.iOS,
        ),
      );
    }
  }
}
