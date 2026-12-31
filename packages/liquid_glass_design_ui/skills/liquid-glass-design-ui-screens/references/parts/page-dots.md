# Page indicator dots: `GlassPageDots`

Page dots show how many pages a short series has, and which is in view.

**Use them** below a few pages people swipe through.

**Use instead:**

- [`GlassPagination`](pagination.md) for a long list.
- [`GlassStepProgress`](step-progress.md) for steps that have names.

## How it is made

`GlassPageDots(…)`

- `required int count`: How many pages there are.
- `required int index`: The current page, from 0.
- `ValueChanged<int>? onChanged`: Called with the page a finger or a key turns to; the dots only show pages when null.
- `GlassPageDotsBackground background = GlassPageDotsBackground.automatic`: When the platter behind the dots shows.
- `Color? color`: The colour of the dots of the other pages.
- `Color? currentColor`: The colour of the current page's dot; white when null.
- `Brightness? brightness`: Light or dark, for the platter; the platform's when null.
- `String? semanticLabel`: What a screen reader calls the dots, which it reads as their position ("2 of 5") and can turn up and down.
- `FocusNode? focusNode`: Its focus; the arrow keys turn the pages while it has it.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

Has to be true: `count >= 0`; `index >= 0 && (index < count || count == 0)`.

## Its pieces

`GlassPageDotsBackground`: `automatic`, `prominent`, `minimal`

## Browse three pages

Choose a dot to move between Cover, Notes and Credits. The mark goes with the page.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class BrowsePages extends StatefulWidget {
  const BrowsePages({super.key});

  @override
  State<BrowsePages> createState() => _BrowsePagesState();
}

class _BrowsePagesState extends State<BrowsePages> {
  int page = 0;
  static const titles = ['Cover', 'Notes', 'Credits'];

  @override
  Widget build(BuildContext context) {
    // The dots are white, for a photo under them; on a plain page they take the text's colour.
    final ink = DefaultTextStyle.of(context).style.color!;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(titles[page]),
        const SizedBox(height: 12),
        GlassPageDots(
          count: titles.length,
          index: page,
          color: ink.withValues(alpha: 0.3),
          currentColor: ink,
          semanticLabel: 'Page',
          onChanged: (next) => setState(() => page = next),
        ),
      ],
    );
  }
}
```
