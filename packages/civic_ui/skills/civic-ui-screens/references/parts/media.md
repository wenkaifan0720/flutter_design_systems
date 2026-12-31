# Media with fallback: `CivicImage`

Media with fallback keeps the place of a picture, and fills it when the picture is missing.

**Use it** for covers and photos that may load late or not at all.

**Use instead:**

- [`CivicThumbnail`](image-viewer.md) to see a picture large.
- [`CivicAvatar`](avatar.md) for a person.
- [`CivicSkeleton`](skeleton.md) for a whole part of the page that is still loading.

## How it is made

`CivicImage(…)`

- `required ImageProvider<Object>? image`: The picture; null shows the text for a missing one.
- `required String description`: What the picture shows, for a screen reader.
- `Widget? caption`: The text below the picture.
- `double aspectRatio = 3 / 2`: The width divided by the height.
- `Alignment alignment = Alignment.center`: Which part of the picture stays visible when it is cut.
- `String? missingLabel`: The text for a missing picture; `CivicLocalizations.pictureMissingLabel` when null.

Has to be true: `aspectRatio > 0`.

`CivicImage.decorative(…)`: A picture without meaning, which a screen reader skips. Without `description`.

Used with it: [`CivicSegment`](toggle-group.md), [`CivicSegmentedControl`](segmented-control.md), [`CivicSlider`](slider.md).

## Resize a missing cover

A route guide has no cover image. Switch between a wide and a square frame to see how the design system draws its fallback at each size.

```dart
import 'package:civic_ui/civic_ui.dart';

class ResizeCover extends StatefulWidget {
  const ResizeCover({super.key});
  @override
  State<ResizeCover> createState() => _ResizeCoverState();
}

class _ResizeCoverState extends State<ResizeCover> {
  bool wide = true;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 16,
      children: [
        CivicSegmentedControl<bool>(
          labelText: 'Frame',
          segments: const [
            CivicSegment(value: true, label: 'Wide cover'),
            CivicSegment(value: false, label: 'Square cover'),
          ],
          value: wide,
          onChanged: (next) => setState(() => wide = next),
        ),
        SizedBox(
          width: 150,
          child: CivicImage(
            image: null,
            description: 'Route guide cover',
            caption: Text('Route guide'),
            aspectRatio: wide ? 16 / 9 : 1,
          ),
        ),
      ],
    ),
  );
}
```

## Before and after

Drag across the picture, or use the slider below it, to show more of the original or more of the edit. A double tap goes back to the middle. The example puts two pictures of your own over each other.

```dart
import 'package:civic_ui/civic_ui.dart';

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
        const SizedBox(height: 12),
        CivicSlider(
          value: before,
          showLimits: false,
          labelText: 'Show the original',
          valueLabel: (part) => '${(part * 100).round()}%',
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
