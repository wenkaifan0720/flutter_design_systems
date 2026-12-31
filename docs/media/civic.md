# Media with fallback in Civic

Media with fallback keeps the place of a picture, and fills it when the picture is missing.

**Use it** for covers and photos that may load late or not at all.

**Use instead:**

- [Image viewer](https://wenkaifan0720.github.io/flutter_design_systems/docs/image-viewer/civic.md) to see a picture large.
- [Avatar](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/civic.md) for a person.
- [Skeleton](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/civic.md) for a whole part of the page that is still loading.

Package: [`civic_ui`](https://pub.dev/packages/civic_ui), added with `flutter pub add civic_ui`. Setup, styles and palettes: [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/civic.md).

## Resize a missing cover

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

void main() => runApp(
  const CivicApp(
    home: Center(child: ResizeCover()),
  ),
);
```

## Before and after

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

void main() => runApp(
  const CivicApp(
    home: Center(child: CompareEdit()),
  ),
);
```

## Parameters

- `image`: The picture; null shows the text for a missing one.
- `description`: What the picture shows, for a screen reader.
- `caption`: The text below the picture.
- `aspectRatio`: The width divided by the height.
- `missingLabel`: The text for a missing picture; `CivicLocalizations.pictureMissingLabel` when null.

API: [CivicImage](https://pub.dev/documentation/civic_ui/latest/civic_ui/CivicImage-class.html)

## Shared behaviour

- **Keyboard and focus.** It takes no focus.
- **Screen readers.** Give it a description of the picture. It is read too while the picture is missing.
- **Direction and type.** The frame keeps its proportions, so that nothing moves when the picture comes.
