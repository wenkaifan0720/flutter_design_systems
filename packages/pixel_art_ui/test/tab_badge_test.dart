// A tab's own count stands at the end of its words, inside the tab: not
// pinned to the bar's corner, where it reads as the whole bar's. The tab is
// as tall with it as without, so the bar keeps its height when it goes.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pixel_art_ui/pixel_art_ui.dart';

void main() {
  testWidgets('the count stands beside its tab name, inside the bar', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    tester.view.physicalSize = const Size(600, 300);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      PixelApp(
        home: Padding(
          padding: const EdgeInsets.all(12),
          child: Align(
            alignment: Alignment.topCenter,
            child: PixelTabBar(
              expand: true,
              selectedIndex: 0,
              onChanged: (_) {},
              tabs: const [
                PixelTab(label: Text('Details')),
                PixelTab(
                  label: Text('Comments'),
                  badge: PixelBadge(label: '2', semanticLabel: '2 unread'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final bar = tester.getRect(find.byType(PixelTabBar));
    final name = tester.getRect(find.text('Comments'));
    final badge = tester.getRect(find.byType(PixelBadge));
    expect(badge.left - name.right, inInclusiveRange(0, 12));
    expect(badge.center.dy, closeTo(name.center.dy, 3));
    // Inside the bar, clear of the screen's edge.
    expect(badge.right, lessThanOrEqualTo(bar.right));
    expect(badge.top, greaterThanOrEqualTo(bar.top));
    final words = tester.renderObject<RenderParagraph>(find.text('Comments'));
    expect(words.didExceedMaxLines, isFalse);
    expect(find.bySemanticsLabel(RegExp(r'Comments\s+2 unread')), findsOne);
    semantics.dispose();
  });

  testWidgets('the bar keeps its height when the count goes', (tester) async {
    tester.view.physicalSize = const Size(600, 300);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    Future<Rect> bar({required bool counted}) async {
      await tester.pumpWidget(
        PixelApp(
          home: Align(
            alignment: Alignment.topCenter,
            child: PixelTabBar(
              expand: true,
              selectedIndex: 0,
              onChanged: (_) {},
              tabs: [
                const PixelTab(label: Text('Details')),
                PixelTab(
                  label: const Text('Comments'),
                  badge: counted
                      ? const PixelBadge(label: '2', semanticLabel: '2 unread')
                      : null,
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return tester.getRect(find.byType(PixelTabBar));
    }

    final counted = await bar(counted: true);
    final badge = tester.getRect(find.byType(PixelBadge));
    final words = tester.getRect(find.text('Comments'));
    expect(badge.center.dy, closeTo(words.center.dy, 1));
    expect(badge.top, greaterThanOrEqualTo(counted.top));
    expect(badge.bottom, lessThanOrEqualTo(counted.bottom));
    expect((await bar(counted: false)).height, counted.height);
  });
}
