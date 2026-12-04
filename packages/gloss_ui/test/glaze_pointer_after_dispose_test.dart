// A glazed part whose pointer goes up after the part has left the tree: the
// lifted pointer is still delivered to the listener it went down on, and the
// part takes no notice of it once it is gone.
import 'package:flutter_test/flutter_test.dart';
import 'package:gloss_ui/gloss_parts.dart';

void main() {
  testWidgets('a pointer let go after the glaze is gone is ignored', (
    tester,
  ) async {
    final downs = <bool>[];
    await tester.pumpWidget(
      GlossApp(
        home: Center(
          child: SizedBox.square(
            dimension: 80,
            child: GlossGlazePointerBuilder(
              enabled: true,
              builder: (hovered, pressed) {
                downs.add(pressed);
                return const SizedBox.expand();
              },
            ),
          ),
        ),
      ),
    );
    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(GlossGlazePointerBuilder)),
    );
    await tester.pump();
    expect(downs.last, isTrue, reason: 'the press lights the glaze');

    await tester.pumpWidget(const GlossApp(home: SizedBox()));
    await gesture.up();
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets('a rating taken away mid-press lets the press go quietly', (
    tester,
  ) async {
    var shown = true;
    late StateSetter setOuter;
    await tester.pumpWidget(
      GlossApp(
        home: Center(
          child: StatefulBuilder(
            builder: (context, setState) {
              setOuter = setState;
              return shown
                  ? GlossRating(value: 2, onChanged: (_) {})
                  : const SizedBox();
            },
          ),
        ),
      ),
    );
    final star = find.byType(GlossGlazePointerBuilder).first;
    final gesture = await tester.startGesture(tester.getCenter(star));
    await tester.pump();

    setOuter(() => shown = false);
    await tester.pump();
    await gesture.up();
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
