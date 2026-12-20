import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pixel_art_ui/pixel_art_ui.dart';

// A bar's keys and its title stand on one line: the back arrow's and the
// action's ink middles level with the title's capitals'. The arrow stood 2
// art pixels over them, the key's face centred over its front band.
void main() {
  setUpAll(pixelLoadFonts);

  testWidgets('a bar\'s glyphs stand level with its title\'s capitals', (
    t,
  ) async {
    t.view.physicalSize = const Size(390 * 2, 844 * 2);
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    const boundary = ValueKey('bar');
    await t.pumpWidget(
      PixelApp(
        home: Column(
          children: [
            RepaintBoundary(
              key: boundary,
              child: PixelAppBar(
                title: const Text('Task details'),
                leading: PixelIconButton(
                  flat: true,
                  icon: const PixelIcon(PixelIcons.back),
                  semanticLabel: 'Back',
                  onPressed: () {},
                ),
                actions: [
                  PixelIconButton(
                    flat: true,
                    icon: const PixelIcon(PixelIcons.more),
                    semanticLabel: 'More',
                    onPressed: () {},
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
    final bar = t.getRect(find.byKey(boundary));
    Rect at(Finder f) {
      final r = t.getRect(f).shift(-bar.topLeft);
      return Rect.fromLTRB(r.left * 2, r.top * 2, r.right * 2, r.bottom * 2);
    }

    final glyphs = find.byType(PixelIcon);
    final back = at(glyphs.first), more = at(glyphs.last);
    final words = at(find.text('Task details'));
    final ro = t.renderObject<RenderRepaintBoundary>(find.byKey(boundary));
    final middles = await t.runAsync(() async {
      final image = await ro.toImage(pixelRatio: 2);
      final bytes = (await image.toByteData())!;
      final w = image.width;
      // The ink rows within [box]'s columns, their middle in device pixels.
      double middle(Rect box) {
        int? first, last;
        for (var y = box.top.floor(); y < box.bottom.ceil(); y++) {
          for (var x = box.left.floor(); x < box.right.ceil(); x++) {
            final i = (y * w + x) * 4;
            final sum =
                bytes.getUint8(i) +
                bytes.getUint8(i + 1) +
                bytes.getUint8(i + 2);
            if (sum < 200) {
              first ??= y;
              last = y;
              break;
            }
          }
        }
        return (first! + last! + 1) / 2;
      }

      final result = (
        middle(back),
        middle(more),
        // The capital T alone: the first 7 art pixels of the words.
        middle(Rect.fromLTWH(words.left, words.top, 14, words.height)),
      );
      image.dispose();
      return result;
    });
    final (arrow, dots, caps) = middles!;
    expect(arrow, caps);
    expect(dots, caps);
  });
}
