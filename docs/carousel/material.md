# Carousel in Material (Flutter)

A carousel shows a short series of items that people move through sideways.

**Use it** for a few things worth a look each, such as the rooms of a house.

**Use instead:**

- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/material.md) for sections people go to by name.
- [Scroll area](https://wenkaifan0720.github.io/flutter_design_systems/docs/scroll-area/material.md) for a long list.
- [Page indicator dots](https://wenkaifan0720.github.io/flutter_design_systems/docs/page-dots/material.md) for the marks alone.

Package: [`material_ui`](https://pub.dev/packages/material_ui), added with `flutter pub add material_ui`. Setup, styles and palettes: [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material.md).

## Browse the rooms

```dart
import 'dart:ui' show PointerDeviceKind;

import 'package:material_ui/material_ui.dart';

class BrowseRooms extends StatelessWidget {
  const BrowseRooms({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SizedBox(
      height: 112,
      // Slides also follow a mouse drag, as they follow a finger.
      child: ScrollConfiguration(
        behavior: ScrollConfiguration.of(context)
            .copyWith(dragDevices: PointerDeviceKind.values.toSet()),
        child: CarouselView(
          itemExtent: 220,
          shrinkExtent: 120,
          backgroundColor: Theme.of(context).colorScheme.secondaryContainer,
          children: const [
            Center(child: Text('Hall')),
            Center(child: Text('Studio')),
            Center(child: Text('Loft')),
          ],
        ),
      ),
    ),
  );
}

void main() => runApp(
  const MaterialApp(
    home: Scaffold(body: Center(child: BrowseRooms())),
  ),
);
```

## Parameters

- `children`: The slides.
- `itemExtent`: The width of a slide in the main position.
- `shrinkExtent`: The narrowest a slide gets as it leaves.
- `controller`: Moves the carousel from code.
- `onTap`: Called with the index of a tapped slide.
- `itemSnapping`: Whether the carousel settles on a whole slide.

API: [CarouselView](https://pub.dev/documentation/material_ui/latest/material_ui/CarouselView-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the slides are one Tab stop: the arrow keys turn them, Home and End go to the first and the last. Buttons and dots, where a design system shows them, are stops of their own.
- **Screen readers.** Each slide is read with its place, such as "Slide 2 of 5". Give every slide something to read: a picture needs a description.
- **Motion.** Slides that turn by themselves wait under a pointer or the keyboard, and stand still with Reduce Motion.
- **Direction and type.** In right-to-left text the next slide comes from the left.
