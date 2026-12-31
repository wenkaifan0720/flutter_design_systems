# Image viewer in Liquid Glass

An image viewer shows a picture over the whole window, opened from its small picture.

**Use it** for photos and drawings people want to see large or look at closely.

**Use instead:**

- [Carousel](https://wenkaifan0720.github.io/flutter_design_systems/docs/carousel/liquid_glass.md) for pictures people look through on the page itself.
- [Media with fallback](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/liquid_glass.md) for a picture that stays at its size.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Open a photo

A tap takes the bars away and leaves the picture alone on black. `showGlassImageViewer` opens the viewer from a button of your own and takes your own buttons for its bar.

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

void main() => runApp(
  const GlassApp(
    home: Center(child: OpenPhotos()),
  ),
);
```

## Parameters

- `images`: The images the viewer turns through.
- `index`: Which of the images this small picture shows.
- `child`: Your own small picture, in place of the image's.
- `onPressed`: What a press does; null: it opens the viewer.
- `cornerRadius`: How round its corners are: 0, as in Photos' grid, unless you say so.
- `semanticLabel`: What a screen reader says; null: the image's own label or title, else its place among the images.

API: [GlassThumbnail](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassThumbnail-class.html)

## Shared behaviour

- **Mouse and touch.** Swipe or use the arrow buttons to turn. Pinch, turn the wheel or tap twice to look closer. Pull the picture down to close.
- **Keyboard and focus.** The arrow keys turn, + and − change the size and Escape closes. The focus goes back to the small picture.
- **Screen readers.** The viewer reads each picture’s title and its place in the row.
- **Direction and type.** In right-to-left text the next picture comes from the left. The caption uses the selected text size.
