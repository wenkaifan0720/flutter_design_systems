import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_ui.dart';

// A dialog with no acts, its content carrying its own keys, ends at its
// content: the slab's edge under it is the edge at its sides. It kept the
// gap over an empty act bar, 21 more under the content than round it.
void main() {
  testWidgets('no acts: the edge under the content is the side edge', (
    t,
  ) async {
    const content = Key('content');
    await t.pumpWidget(
      FrostedApp(
        debugShowCheckedModeBanner: false,
        theme: FrostedThemeData.opal(),
        home: const FrostedScaffold(
          body: Center(
            child: FrostedDialog(
              title: Text('studio-map-v3.png'),
              content: SizedBox(key: content, height: 80),
              actions: [],
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    final slab = t.getRect(find.byType(FrostedDialog));
    final inside = t.getRect(find.byKey(content));
    expect(slab.bottom - inside.bottom, closeTo(inside.left - slab.left, 1));
  });
}
