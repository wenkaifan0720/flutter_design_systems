// A scroll area on a desktop shows its own bar alone: the app's scroll
// behaviour draws none over the same view (one bar, not two), under
// ExpressiveApp and under a host in another app.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_expressive_ui/material_expressive_ui.dart';
import 'package:ui_core/ui_core.dart';

import 'support/plain_page.dart';

void main() {
  for (final host in ['ExpressiveApp', 'MaterialApp + ExpressiveHost']) {
    testWidgets('a scroll area shows one bar under $host', (tester) async {
      final controller = ScrollController();
      addTearDown(controller.dispose);
      final area = Center(
        child: SizedBox(
          width: 320,
          height: 360,
          child: ExpressiveScrollArea(
            controller: controller,
            semanticLabel: 'Lines',
            child: ListView(
              controller: controller,
              children: [
                for (var i = 0; i < 40; i++)
                  ExpressiveListTile(title: Text('Line $i')),
              ],
            ),
          ),
        ),
      );
      await tester.pumpWidget(
        host == 'ExpressiveApp'
            ? ExpressiveApp(home: area)
            : WidgetsApp(
                color: const Color(0xFF000000),
                pageRouteBuilder: expressivePages,
                builder: (context, child) => ExpressiveHost(child: child!),
                home: area,
              ),
      );
      await tester.pumpAndSettle();
      final view = tester.state<ScrollableState>(
        find.descendant(
          of: find.byType(ExpressiveScrollArea),
          matching: find.byType(Scrollable),
        ),
      );
      var behaviourBars = 0;
      void visit(Element e) {
        if (e.widget is RawScrollbar) behaviourBars++;
        if (e.widget is Scrollable) return;
        e.visitChildren(visit);
      }

      view.context.visitChildElements(visit);
      expect(behaviourBars, 0);
      expect(
        find.ancestor(
          of: find.byType(ListView),
          matching: find.byType(RawScrollArea),
        ),
        findsOneWidget,
      );
    }, variant: TargetPlatformVariant.desktop());
  }
}
