// The chosen row of a list is heard as selected, as it is drawn chosen.
import 'package:flutter_test/flutter_test.dart';
import 'package:pixel_art_ui/pixel_art_ui.dart';

void main() {
  testWidgets('a chosen row is heard as selected, another not', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      PixelApp(
        home: Center(
          child: SizedBox(
            width: 360,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                PixelListTile(
                  title: const Text('Chosen'),
                  selected: true,
                  onTap: () {},
                ),
                PixelListTile(title: const Text('Other'), onTap: () {}),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      tester.getSemantics(find.text('Chosen')),
      isSemantics(label: 'Chosen', isButton: true, isSelected: true),
    );
    expect(
      tester.getSemantics(find.text('Other')),
      isSemantics(label: 'Other', isButton: true, isSelected: false),
    );
    semantics.dispose();
  });
}
