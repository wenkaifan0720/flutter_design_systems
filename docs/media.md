# Media with fallback

Media with fallback keeps the place of a picture, and fills it when the picture is missing.

**Use it** for covers and photos that may load late or not at all.

**Use instead:**

- [Image viewer](https://wenkaifan0720.github.io/flutter_design_systems/docs/image-viewer.md) to see a picture large.
- [Avatar](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar.md) for a person.
- [Skeleton](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton.md) for a whole part of the page that is still loading.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another design system: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/lacquer.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/keycap.md), [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/mac_os_9.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/terminal.md), [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/windows_95.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/cupertino.md).

## Resize a missing cover

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
              child: AspectRatio(
                aspectRatio: aspect,
                child: AntImage(
                  semanticLabel: 'Route guide cover',
                  images: [
                    RawViewerImage.builder(
                      (_) => const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Color(0xFFBFDDEE), Color(0xFF1F5C73)],
                          ),
                        ),
                      ),
                      size: Size(900 * aspect, 900),
                      title: 'Route guide',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            AntButton(
              onPressed: () => setState(() => square = !square),
              child: Text(square ? 'Wide cover' : 'Square cover'),
            ),
          ],
        ),
      ),
    );
  }
}

void main() => runApp(
  const AntApp(
    home: Center(child: ResizeCover()),
  ),
);
```

## Before and after

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
                AntTheme.of(context).corners.lg,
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
        AntSlider(
          max: 1,
          showTooltip: false,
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
  const AntApp(
    home: Center(child: CompareEdit()),
  ),
);
```

## Parameters

- `images`: The images to turn through when it is open.
- `index`: The index of its image.
- `child`: Shown instead of the image, such as a smaller file.
- `coverText`: A text beside the icon that covers it while it is hovered or focused.
- `onPressed`: Called when pressed; null opens the image large.
- `semanticLabel`: The name for a screen reader; the title of the image when null.

API: [AntImage](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntImage-class.html)

## Shared behaviour

- **Keyboard and focus.** It takes no focus.
- **Screen readers.** Give it a description of the picture. It is read too while the picture is missing.
- **Direction and type.** The frame keeps its proportions, so that nothing moves when the picture comes.
