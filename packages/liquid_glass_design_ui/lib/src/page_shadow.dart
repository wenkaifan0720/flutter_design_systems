import 'dart:ui';

/// The shadow round a page that comes out of a card or a button, as one small picture that is stretched to the page.
///
/// Blurred anew at each size on the way it would take a browser a dozen programs, and time in every frame.
abstract final class PageShadow {
  /// How far it is blurred, and how far below the page it lies, in points round a page as large as the screen.
  static const blur = 38.0, below = 16.0;

  // The picture has a pixel for this many points; it ends three times the blur from the shape in it, whose own middle is as far from its sides.
  static const _points = 4.0,
      _sigma = blur / _points,
      _corner = 10.0,
      _reach = 29.0;
  static const _middle = 2 * _reach + _corner;

  /// The picture, to be disposed of by whoever asks for it.
  static Image picture() {
    final record = PictureRecorder();
    Canvas(record).drawRRect(
      RRect.fromLTRBR(
        _reach,
        _reach,
        2 * _middle + 1 - _reach,
        2 * _middle + 1 - _reach,
        const Radius.circular(_corner),
      ),
      Paint()..maskFilter = const MaskFilter.blur(BlurStyle.normal, _sigma),
    );
    final drawn = record.endRecording(), side = (2 * _middle + 1).toInt();
    final image = drawn.toImageSync(side, side);
    drawn.dispose();
    return image;
  }

  /// Draws it round [page] with [picture], as large as round a page of [size] times the screen and as black as [dark], and nothing of it
  /// within [outline], the page's own.
  static void draw(
    Canvas canvas,
    Image picture,
    Rect page,
    Path outline, {
    required double size,
    required double dark,
  }) {
    // Of next to no page there is next to none.
    if (dark <= 0 || size < .02) return;
    final scale = _points * size;
    canvas
      ..save()
      ..clipPath(
        Path.combine(
          PathOperation.difference,
          Path()..addRect(page.inflate(3 * blur + below)),
          outline,
        ),
      )
      ..translate(page.left, page.top + below * size)
      ..scale(scale)
      ..drawImageNine(
        picture,
        const Rect.fromLTWH(_middle, _middle, 1, 1),
        (Offset.zero & page.size / scale).inflate(_reach),
        Paint()
          ..color = Color.fromRGBO(0, 0, 0, dark)
          ..filterQuality = FilterQuality.low,
      )
      ..restore();
  }
}
