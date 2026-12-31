// A list whose rows can be moved has one line between two rows, also with tiles in it, which have a line of their own.
import 'dart:ui' show ImageByteFormat;

import 'package:comic_ui/comic_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('one line between two tiles', (tester) async {
    await tester.pumpWidget(
      ComicApp(
        home: Center(
          child: SizedBox(
            width: 400,
            child: RepaintBoundary(
              child: ComicReorderableListView<String>(
                items: const ['Park', 'Market', 'Pier'],
                labelOf: (stop) => stop,
                onReorder: (_, _) {},
                shrinkWrap: true,
                itemBuilder: (context, stop) => ComicListTile(
                  title: Text(stop),
                  subtitle: const Text('Make first'),
                  onTap: () {},
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final list = tester.renderObject<RenderRepaintBoundary>(
      find
          .ancestor(
            of: find.byType(ComicReorderableListView<String>),
            matching: find.byType(RepaintBoundary),
          )
          .first,
    );
    // Down the list, right of the words: each change from nothing to something is a line.
    final lines = await tester.runAsync(() async {
      final image = await list.toImage();
      final pixels = (await image.toByteData(format: ImageByteFormat.rawRgba))!;
      var count = 0, drawn = false;
      for (var y = 0; y < image.height; y++) {
        final here = pixels.getUint8((y * image.width + 300) * 4 + 3) != 0;
        if (here && !drawn) count++;
        drawn = here;
      }
      image.dispose();
      return count;
    });
    expect(lines, 2);
  });
}
