// A field that may grow from one line starts as tall as a one-line field and
// adds lines as its words fill them; a note box keeps its height from the start.
import 'package:comic_ui/comic_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadComicFonts();
  });

  for (final brightness in Brightness.values) {
    testWidgets('a growing field starts one line tall / $brightness', (
      tester,
    ) async {
      final text = TextEditingController();
      addTearDown(text.dispose);
      tester.view.physicalSize = const Size(600, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        comicApp(
          ComicTheme(
            data: ComicThemeData.offset(brightness),
            child: Center(
              child: SizedBox(
                width: 360,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const ComicTextField(
                      key: Key('one'),
                      hintText: 'Write a comment',
                    ),
                    ComicTextField(
                      key: const Key('grows'),
                      controller: text,
                      hintText: 'Write a comment',
                      minLines: 1,
                      maxLines: 4,
                    ),
                    const ComicTextField(
                      key: Key('note'),
                      hintText: 'Write a comment',
                      maxLines: 4,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      double tall(String k) => tester.getSize(find.byKey(Key(k))).height;
      final one = tall('one');
      expect(tall('grows'), moreOrLessEquals(one, epsilon: 0.5));
      expect(tall('note'), greaterThanOrEqualTo(92));
      text.text = 'one\ntwo\nthree';
      await tester.pump();
      expect(tall('grows'), greaterThan(one + 30));
    });
  }
}
