# Image viewer: `GlassThumbnail`

An image viewer shows a picture over the whole window, opened from its small picture.

**Use it** for photos and drawings people want to see large or look at closely.

**Use instead:**

- [`GlassCarousel`](carousel.md) for pictures people look through on the page itself.

## How it is made

`GlassThumbnail(…)`

- `required List<RawViewerImage> images`: The images the viewer turns through.
- `required int index`: Which of the images this small picture shows.
- `Widget? child`: Your own small picture, in place of the image's.
- `VoidCallback? onPressed`: What a press does; null: it opens the viewer.
- `double cornerRadius = 0`: How round its corners are: 0, as in Photos' grid, unless you say so.
- `String? semanticLabel`: What a screen reader says; null: the image's own label or title, else its place among the images.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

Has to be true: `index >= 0`; `cornerRadius >= 0`.

## Its pieces

`RawViewerImage(imageProvider, …)`: An image for a `RawImageViewerRoute`, with its name and caption.

- `ImageProvider<Object> imageProvider`: Loads the image; null with `RawViewerImage.builder`.
- `String? title`: The name; null for none.
- `String? caption`: A line about the image; null for none.
- `String? semanticLabel`: The description for a screen reader; null uses the `title`.
- `ImageProvider<Object>? thumbnail`: A small copy, for the thumbnail and until the large image has loaded; null uses the image itself.

`RawViewerImage.builder(…)`: An image that `builder` draws at `size`, such as a map. Also takes `WidgetBuilder builder`, `required Size size`. Without `imageProvider`.

## Open a photo

Choose a small picture and it opens out of its place. Go to the next one, look closer, then close the viewer: the picture goes back to where it stands on the page.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class OpenPhotos extends StatelessWidget {
  const OpenPhotos({super.key});

  static final photos = [
    for (final (title, sky, hills) in const [
      ('Morning by the lake', Color(0xFFBFDDEE), Color(0xFF1F5C73)),
      ('Evening in the hills', Color(0xFFFFC9A3), Color(0xFF8A3B4F)),
      ('Meadow in May', Color(0xFFCFE8C6), Color(0xFF2F6B45)),
    ])
      RawViewerImage.builder(
        (context) => CustomPaint(painter: _Hills(sky, hills)),
        size: const Size(1200, 800),
        title: title,
      ),
  ];

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 520),
    child: Row(
      spacing: 12,
      children: [
        for (var i = 0; i < photos.length; i++)
          Expanded(
            child: AspectRatio(
              aspectRatio: 3 / 2,
              child: GlassThumbnail(images: photos, index: i),
            ),
          ),
      ],
    ),
  );
}

/// A picture painted in code. An app shows its own: an AssetImage or a
/// NetworkImage.
class _Hills extends CustomPainter {
  const _Hills(this.sky, this.hills);

  final Color sky, hills;

  @override
  void paint(Canvas canvas, Size size) {
    final Size(:width, :height) = size;
    canvas
      ..drawRect(Offset.zero & size, Paint()..color = sky)
      ..drawCircle(
        Offset(width * .7, height * .32),
        height * .1,
        Paint()..color = const Color(0xFFFFFFFF),
      );
    for (final (top, tone) in const [(.56, .4), (.7, .7), (.84, 1.0)]) {
      final hill = Path()
        ..moveTo(0, height * top)
        ..quadraticBezierTo(
          width * .25,
          height * (top - .2),
          width * .5,
          height * top,
        )
        ..quadraticBezierTo(
          width * .8,
          height * (top + .16),
          width,
          height * (top - .08),
        )
        ..lineTo(width, height)
        ..lineTo(0, height);
      canvas.drawPath(hill, Paint()..color = Color.lerp(sky, hills, tone)!);
    }
  }

  @override
  bool shouldRepaint(_Hills old) => old.sky != sky || old.hills != hills;
}
```
