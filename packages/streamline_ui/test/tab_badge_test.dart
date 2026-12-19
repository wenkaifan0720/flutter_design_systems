// A tab's own count stands at the end of its words, inside the tab: not
// pinned to the bar's corner, where it reads as the whole bar's.
import 'package:flutter_test/flutter_test.dart';
import 'package:streamline_ui/streamline_ui.dart';

void main() {
  testWidgets('the count stands beside its tab name, inside the bar', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    tester.view.physicalSize = const Size(600, 300);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      StreamlineApp(
        home: Padding(
          padding: const EdgeInsets.all(16),
          child: Align(
            alignment: Alignment.topCenter,
            child: StreamlineTabBar(
              selectedIndex: 0,
              onChanged: (_) {},
              tabs: const [
                StreamlineTab(label: 'Details'),
                StreamlineTab(
                  label: 'Comments',
                  badge: StreamlineBadge(label: '2', semanticLabel: '2 unread'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final bar = tester.getRect(find.byType(StreamlineTabBar));
    // The legend is engraved in capitals.
    final name = tester.getRect(
      find.byWidgetPredicate(
        (w) =>
            w is RichText && w.text.toPlainText().toLowerCase() == 'comments',
      ),
    );
    final badge = tester.getRect(find.byType(StreamlineBadge));
    expect(badge.left - name.right, closeTo(6, 1));
    expect(badge.center.dy, closeTo(name.center.dy, 2));
    expect(badge.right, lessThanOrEqualTo(bar.right));
    expect(badge.top, greaterThanOrEqualTo(bar.top));
    expect(find.bySemanticsLabel(RegExp('^Comments, 2 unread')), findsOne);
    expect(find.bySemanticsLabel('2 unread'), findsNothing);
    semantics.dispose();
  });
}
