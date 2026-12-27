# Image viewer

An image viewer shows a picture over the whole window, opened from its small picture.

**Use it** for photos and drawings people want to see large or look at closely.

**Use instead:**

- [Carousel](https://wenkaifan0720.github.io/flutter_design_systems/docs/carousel.md) for pictures people look through on the page itself.
- [Media with fallback](https://wenkaifan0720.github.io/flutter_design_systems/docs/media.md) for a picture that stays at its size.

The code and the parameters below are those of [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md), package [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`. The same page in another look: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/image-viewer/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/image-viewer/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/image-viewer/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/image-viewer/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/image-viewer/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/image-viewer/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/image-viewer/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/image-viewer/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/image-viewer/one_ui.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/image-viewer/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/image-viewer/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/image-viewer/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/image-viewer/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/image-viewer/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/image-viewer/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/image-viewer/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/image-viewer/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/image-viewer/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/image-viewer/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/image-viewer/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/image-viewer/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/image-viewer/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/image-viewer/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/image-viewer/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/image-viewer/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/image-viewer/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/image-viewer/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/image-viewer/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/image-viewer/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/image-viewer/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/image-viewer/cupertino.md).

## Open a photo

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
              child: ApplianceThumbnail(images: photos, index: i),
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
  const ApplianceApp(
    home: Center(child: OpenPhotos()),
  ),
);
```

## Parameters

- `images`: The pictures the viewer turns through, from an ImageProvider or a builder.
- `index`: Which of them this small picture shows.
- `child`: Your own small picture, in place of the image’s.
- `onPressed`: What a press does; null opens the viewer.
- `semanticLabel`: What a screen reader says; null reads the picture’s title.

API: [ApplianceThumbnail](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/ApplianceThumbnail-class.html)

## Shared behaviour

- **Mouse and touch.** Swipe or use the arrow buttons to turn. Pinch, turn the wheel or tap twice to look closer. Pull the picture down to close.
- **Keyboard and focus.** The arrow keys turn, + and − change the size and Escape closes. The focus goes back to the small picture.
- **Screen readers.** The viewer reads each picture’s title and its place in the row.
- **Direction and type.** In RTL the next picture comes from the left. The caption uses the selected text size.
