import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// Two quick clicks on Back go back two pages with a Mac's sizes, as in SwiftUI's stack on a Mac (clicks .2 s apart).
void main() {
  for (final way in TextDirection.values) {
    testWidgets('two quick clicks on Back go back two pages, ${way.name}', (
      t,
    ) async {
      await ready(t, size: const Size(900, 600));
      final nav = GlobalKey<NavigatorState>();
      Widget page(int n) => Builder(
        builder: (context) => Column(
          children: [
            GlassNavigationBar(
              title: Text('Page $n'),
              leading: [
                if (n > 1)
                  GlassButtonGroup(
                    items: [
                      GlassBarItem.back(
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
              ],
            ),
            Expanded(child: Center(child: Text('$n'))),
          ],
        ),
      );
      await t.pumpWidget(
        GlassApp(
          device: GlassDevice.desktop,
          navigatorKey: nav,
          builder: (context, app) =>
              Directionality(textDirection: way, child: app!),
          home: page(1),
        ),
      );
      for (final apart in [100, 200, 400]) {
        for (var n = 2; n < 5; n++) {
          nav.currentState!.push(GlassPageRoute<void>(builder: (_) => page(n)));
          await t.pumpAndSettle();
        }
        final back = t.getCenter(
          find.byType(GlassButtonGroup).hitTestable().last,
        );
        for (var i = 0; i < 2; i++) {
          final click = await t.startGesture(
            back,
            kind: PointerDeviceKind.mouse,
          );
          await t.pump(const Duration(milliseconds: 40));
          await click.up();
          for (var ms = 40; ms < apart; ms += 10) {
            await t.pump(const Duration(milliseconds: 10));
          }
        }
        await t.pumpAndSettle();
        expect(
          find.text('2').hitTestable(),
          findsOneWidget,
          reason: '$apart ms apart',
        );
        nav.currentState!.popUntil((page) => page.isFirst);
        await t.pumpAndSettle();
      }
    });
  }
}
