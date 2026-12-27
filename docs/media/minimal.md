# Media with fallback in Minimal

Media with fallback keeps the place of a picture, and fills it when the picture is missing.

**Use it** for covers and photos that may load late or not at all.

**Use instead:**

- [Image viewer](https://wenkaifan0720.github.io/flutter_design_systems/docs/image-viewer/minimal.md) to see a picture large.
- [Avatar](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/minimal.md) for a person.
- [Skeleton](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/minimal.md) for a whole part of the page that is still loading.

Package: [`minimal_ui`](https://pub.dev/packages/minimal_ui), added with `flutter pub add minimal_ui`. Setup, styles and palettes: [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal.md).

## Resize a missing cover

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
              child: MinimalMedia(
                const MinimalPlaceholderImage(MinimalMediaKind.travel, 1),
                width: 156,
                height: 156 / aspect,
                semanticLabel: 'Route guide cover',
              ),
            ),
            const SizedBox(height: 12),
            MinimalButton(
              child: Text(square ? 'Wide cover' : 'Square cover'),
              onPressed: () => setState(() => square = !square),
            ),
          ],
        ),
      ),
    );
  }
}

void main() => runApp(
  const MinimalApp(
    home: Center(child: ResizeCover()),
  ),
);
```

## Before and after

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
              borderRadius: BorderRadius.circular(8),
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
        MinimalSlider(
          value: before,
          label: Text('Original'),
          format: (part) => '${(part * 100).round()}%',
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

void main() => runApp(
  const MinimalApp(
    home: Center(child: CompareEdit()),
  ),
);
```

## Parameters

- `src`: The placeholder picture shown while the photo loads, if it fails, or when there is none; null shows a quiet abstract one.
- `width`: Its width; null fills the available width.
- `height`: Sets the height of the media frame.
- `radius`: Sets the frame’s corner radius.
- `shape`: Chooses the outline of the component.
- `fit`: How a photograph sits in its frame. The placeholder always covers its box.
- `semanticLabel`: What the image shows, for a screen reader. Null leaves the image decorative (silent).
- `photo`: The photograph, in the photo form (MinimalMedia.photo).

API: [MinimalMedia](https://pub.dev/documentation/minimal_ui/latest/minimal_ui/MinimalMedia-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Square cover or Wide cover and activate it to change the frame.
- **Screen readers.** Read the missing cover’s description and the resize action. The description stays the same when the shape changes.
- **Direction and type.** The empty picture keeps its proportions in either direction. Its label and the resize action use the selected text size.
