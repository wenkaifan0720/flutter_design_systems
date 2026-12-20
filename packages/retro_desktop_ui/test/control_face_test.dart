import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

// A segment and a chip are buttons: their words are in the face a
// button's are, not the reading face.
void main() {
  testWidgets('segments and chips share the buttons\' face', (t) async {
    await t.pumpWidget(
      RetroDesktopApp(
        debugShowCheckedModeBanner: false,
        home: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              RetroDesktopButton(const Text('Filters'), onPressed: () {}),
              RetroDesktopSegmentedButton<int>(
                label: const Text('View'),
                showLabel: false,
                segments: const [
                  RetroDesktopButtonSegment(0, 'List'),
                  RetroDesktopButtonSegment(1, 'Table'),
                ],
                value: 0,
                onChanged: (_) {},
              ),
              RetroDesktopChip(const Text('Open'), onPressed: () {}),
            ],
          ),
        ),
      ),
    );
    String? face(String words) => t
        .renderObject<RenderParagraph>(find.text(words))
        .text
        .style
        ?.fontFamily;
    final button = face('Filters');
    expect(button, isNotNull);
    expect(face('List'), button);
    expect(face('Open'), button);
  });
}
