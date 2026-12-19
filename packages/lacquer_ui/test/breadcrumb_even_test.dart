// The lozenges stand evenly between the places: the current place stands in
// the room a link's plate takes round its words.
import 'package:flutter_test/flutter_test.dart';
import 'package:lacquer_ui/lacquer_ui.dart';

void main() {
  testWidgets('each place stands as far from its lozenges', (tester) async {
    tester.view
      ..physicalSize = const Size(900, 200)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      LacquerApp(
        home: Align(
          alignment: Alignment.topLeft,
          child: LacquerBreadcrumb(
            crumbs: [
              LacquerCrumb(label: const Text('Tasks'), onPressed: () {}),
              LacquerCrumb(label: const Text('Open studio'), onPressed: () {}),
              const LacquerCrumb(label: Text('Proof')),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final lozenges = [
      for (var i = 0; i < 2; i++)
        tester.getRect(
          find
              .descendant(
                of: find.byType(LacquerBreadcrumb),
                matching: find.byType(CustomPaint),
              )
              .evaluate()
              .map((e) => e.widget as CustomPaint)
              .where((p) => p.size == const Size.square(8))
              .map(find.byWidget)
              .elementAt(i),
        ),
    ];
    final tasks = tester.getRect(find.text('Tasks'));
    final open = tester.getRect(find.text('Open studio'));
    final proof = tester.getRect(find.text('Proof'));
    final before = lozenges[0].left - tasks.right;
    expect(open.left - lozenges[0].right, moreOrLessEquals(before));
    expect(lozenges[1].left - open.right, moreOrLessEquals(before));
    expect(proof.left - lozenges[1].right, moreOrLessEquals(before));
  });
}
