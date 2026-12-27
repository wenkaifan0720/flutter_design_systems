# Media with fallback

Media with fallback keeps the place of a picture, and fills it when the picture is missing.

**Use it** for covers and photos that may load late or not at all.

**Use instead:**

- [Image viewer](https://wenkaifan0720.github.io/flutter_design_systems/docs/image-viewer.md) to see a picture large.
- [Avatar](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar.md) for a person.
- [Skeleton](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton.md) for a whole part of the page that is still loading.

The code and the parameters below are those of [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md), package [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`. The same page in another look: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/one_ui.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/cupertino.md).

## Resize a missing cover

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
              child: ApplianceMedia(
                semanticLabel: 'Route guide cover',
                aspectRatio: aspect,
              ),
            ),
            const SizedBox(height: 12),
            ApplianceButton(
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
  const ApplianceApp(
    home: Center(child: ResizeCover()),
  ),
);
```

## Before and after

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
              borderRadius: BorderRadius.circular(10),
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
        ApplianceSlider(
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

void main() => runApp(
  const ApplianceApp(
    home: Center(child: CompareEdit()),
  ),
);
```

## Parameters

- `image`: Supplies the image provider for the picture.
- `semanticLabel`: What it shows, for a screen reader.
- `aspectRatio`: Its width over its height.
- `placeholder`: What shows until the picture loads.
- `style`: Overrides the component’s themed appearance for this instance.

API: [ApplianceMedia](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/ApplianceMedia-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Square cover or Wide cover and activate it to change the frame.
- **Screen readers.** Read the missing cover’s description and the resize action. The description stays the same when the shape changes.
- **Direction and type.** The empty picture keeps its proportions in either direction. Its label and the resize action use the selected text size.
