// Scripts Pixel's faces do not draw fall back to the platform's fonts, or to
// an app's own faces given to Pixel's type the Flutter way, as fallback
// families after Pixel's own Unifont grid.
import 'package:flutter_test/flutter_test.dart';
import 'package:pixel_art_ui/pixel_art_ui.dart';

const _cjk = 'My Pixel CJK';

String _grid(int size) => pixelRegisteredFamily('Pixel Art Unifont $size');

void main() {
  test('a pixel face names no fallback but its own Unifont grid', () {
    expect(PixelFace.ten.fallback, [_grid(10)]);
    expect(PixelFace.twelve.fallback, [_grid(12)]);
    final body = PixelTextTheme.standard()
        .resolve(const PixelGrid(devicePixelRatio: 2), 1)
        .body;
    expect(body.fontFamilyFallback, [_grid(10)]);
  });

  test("an app's fallback faces follow the grid at every text size", () {
    final type = PixelTextTheme.standard().apply(
      fontFamilyFallback: const [_cjk],
    );
    final grid = const PixelGrid(devicePixelRatio: 2);
    expect(type.resolve(grid, 1).body.fontFamilyFallback, [_grid(10), _cjk]);
    // At 130 % the body climbs to the 12-pixel face: its grid, then the app's.
    final climbed = type.resolve(grid, 1.3).body;
    expect(climbed.fontFamily, pixelRegisteredFamily('Pixel Art 12'));
    expect(climbed.fontFamilyFallback, [_grid(12), _cjk]);
  });

  testWidgets("an app's fallback faces reach every style through its theme", (
    tester,
  ) async {
    late PixelTextTheme type;
    await tester.pumpWidget(
      PixelApp(
        theme: PixelThemeData.day().copyWith(
          textTheme: PixelTextTheme.standard().apply(
            fontFamilyFallback: const [_cjk],
          ),
        ),
        home: Builder(
          builder: (context) {
            type = PixelTheme.of(context).textTheme;
            return const SizedBox();
          },
        ),
      ),
    );
    for (final style in [
      type.display,
      type.headline,
      type.title,
      type.body,
      type.label,
      type.caption,
    ]) {
      expect(style.fontFamilyFallback, [
        _grid(PixelFace.ofFamily(style.fontFamily)!.em),
        _cjk,
      ]);
    }
  });
}
