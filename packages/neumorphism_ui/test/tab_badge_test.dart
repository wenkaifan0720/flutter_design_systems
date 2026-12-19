// A tab's badge stands beside its name, the tab measured with it, and is
// heard after the name.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';

import 'support.dart';

void main() {
  setUpAll(loadNeumorphicFonts);

  testWidgets('the count stands beside the name, which stays whole', (
    tester,
  ) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(390, 300);
    addTearDown(tester.view.reset);
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      NeumorphicApp(
        home: Padding(
          padding: const EdgeInsets.all(20),
          child: Align(
            alignment: AlignmentDirectional.topStart,
            child: NeumorphicTabBar(
              tabs: const [Text('Details'), Text('Comments')],
              badges: const {1: NeumorphicBadge(2, semanticLabel: '2 unread')},
              onChanged: (_) {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final name = tester.getRect(find.text('Comments'));
    final badge = tester.getRect(find.byType(NeumorphicBadge));
    expect(badge.left - name.right, closeTo(6, 1));
    expect(badge.center.dy, closeTo(name.center.dy, 2));
    // Its plate whole, as it stands alone.
    final plate = const NeumorphicBadge(2)
        .plateSize(tester.element(find.byType(NeumorphicBadge)));
    expect(badge.width, closeTo(plate.width, .01));
    expect(badge.height, closeTo(plate.height, .01));
    // On the screen, the name not cut short.
    expect(badge.right, lessThanOrEqualTo(370));
    final words = tester.renderObject<RenderParagraph>(find.text('Comments'));
    expect(words.didExceedMaxLines, isFalse);
    expect(find.bySemanticsLabel(RegExp('^Comments, 2 unread')), findsOne);
    semantics.dispose();
  });
}
