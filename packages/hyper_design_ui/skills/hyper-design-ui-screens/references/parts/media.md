# Media with fallback: `HyperMedia`

Media with fallback keeps the place of a picture, and fills it when the picture is missing.

**Use it** for covers and photos that may load late or not at all.

**Use instead:**

- [`HyperThumbnail`](image-viewer.md) to see a picture large.
- [`HyperAvatar`](avatar.md) for a person.
- [`HyperSkeleton`](skeleton.md) for a whole part of the page that is still loading.

## How it is made

`HyperMedia(…)`

- `Widget? child`: The picture; null shows the `placeholderIcon`.
- `double? aspectRatio`: Its width divided by its height; null takes that of the picture.
- `Widget? caption`: The caption.
- `HyperIconData placeholderIcon = HyperIcons.picture`: The icon that is shown while there is no picture.
- `String? semanticLabel`: What the picture shows, for a screen reader.

## Its pieces

`HyperIconData(path, …)`: An icon of HyperOS: rounded lines or a filled shape, in a box of 24 by 24 unless `box` says otherwise.

- `String path`: The path, as in the `d` of an SVG path.
- `Size box = const Size(24, 24)`: The box that the path is in.
- `bool directional = false`: Whether it is mirrored where the text runs from right to left.
- `bool filled = false`: Whether it is a filled shape and not lines.

Used with it: [`HyperButton`](button.md), [`HyperSlider`](slider.md).

## Resize a missing cover

A route guide has no cover image. Switch between a wide and a square frame to see how the design system draws its fallback at each size.

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

class ResizeCover extends StatefulWidget {
  const ResizeCover({super.key});

  @override
  State<ResizeCover> createState() => _ResizeCoverState();
}

class _ResizeCoverState extends State<ResizeCover> {
  bool square = false;

  @override
  Widget build(BuildContext context) {
    final aspect = square ? 1.0 : 16 / 9;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 440),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 156,
              child: HyperMedia(
                semanticLabel: 'Route guide cover',
                aspectRatio: aspect,
              ),
            ),
            const SizedBox(height: 12),
            HyperButton(
              onPressed: () => setState(() => square = !square),
              child: Text(square ? 'Wide cover' : 'Square cover'),
            ),
          ],
        ),
      ),
    );
  }
}
```

## Before and after

Drag across the picture, or use the slider below it, to show more of the original or more of the edit. A double tap goes back to the middle. The example puts two pictures of your own over each other.

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

class CompareEdit extends StatefulWidget {
  const CompareEdit({super.key});
  @override
  State<CompareEdit> createState() => _CompareEditState();
}

class _CompareEditState extends State<CompareEdit> {
  double before = .5;

  void move(double by) {
    final ltr = Directionality.of(context) == TextDirection.ltr;
    setState(() => before = (before + (ltr ? by : -by)).clamp(0, 1));
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          image: true,
          label: 'Hills in the evening, before and after the edit',
          child: AspectRatio(
            aspectRatio: 2,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(
                20 * (HyperTheme.of(context).feel.corners ?? 1),
              ),
              child: LayoutBuilder(
                builder: (context, room) => GestureDetector(
                  onHorizontalDragUpdate: (drag) =>
                      move(drag.delta.dx / room.maxWidth),
                  onDoubleTap: () => setState(() => before = .5),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      const CustomPaint(
                        painter: _Hills(Color(0xFFFFC9A3), Color(0xFF8A3B4F)),
                      ),
                      ClipRect(
                        clipper: _Start(before, Directionality.of(context)),
                        child: const CustomPaint(
                          painter: _Hills(Color(0xFFD5D5D5), Color(0xFF6A6A6A)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        HyperSlider(
          value: before,
          semanticLabel: 'How much of the original to show',
          onChanged: (next) => setState(() => before = next),
        ),
      ],
    ),
  );
}

/// The first [part] of a box, in reading direction.
class _Start extends CustomClipper<Rect> {
  const _Start(this.part, this.direction);

  final double part;
  final TextDirection direction;

  @override
  Rect getClip(Size size) => switch (direction) {
    TextDirection.ltr => Rect.fromLTRB(0, 0, size.width * part, size.height),
    TextDirection.rtl => Rect.fromLTRB(
      size.width * (1 - part),
      0,
      size.width,
      size.height,
    ),
  };

  @override
  bool shouldReclip(_Start old) =>
      old.part != part || old.direction != direction;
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
