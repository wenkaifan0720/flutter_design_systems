# Disclosure in Material 3 Expressive

A disclosure hides a detail under a line that opens it.

**Use it** for something only some people need, such as pickup instructions.

**Use instead:**

- [Accordion](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/material_expressive.md) for several of them in a row.
- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/material_expressive.md) for a note that leaves the page as it is.

Package: [`material_expressive_ui`](https://pub.dev/packages/material_expressive_ui), added with `flutter pub add material_expressive_ui`. Setup, styles and palettes: [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material_expressive.md).

## Read pickup instructions

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

class ReadPickup extends StatelessWidget {
  const ReadPickup({super.key});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: const ExpressiveDisclosure(
        title: Text('Pickup instructions'),
        child: Text('Collect your parcel at the front desk.'),
      ),
    ),
  );
}

void main() => runApp(
  const ExpressiveApp(
    home: Center(child: ReadPickup()),
  ),
);
```

## Parameters

- `title`: The title.
- `child`: What it shows when it is open.
- `overline`: A small text above the title.
- `subtitle`: A text below the title.
- `leading`: Something before the title, such as an icon.
- `expanded`: Whether it is open, when you keep that yourself.
- `initiallyExpanded`: Whether it is open at first, when it keeps that itself.
- `onExpansionChanged`: Called with the new value when the user opens or closes it.
- `enabled`: Whether it can be opened and closed.
- `contentPadding`: The space around `child`; that of a row when null.
- `style`: The style of the row and of what it opens, over `ExpressiveThemeData.listTileTheme`.
- `focusNode`: The focus node; null creates one.
- `autofocus`: Whether it takes the focus when it first appears.

API: [ExpressiveDisclosure](https://pub.dev/documentation/material_expressive_ui/latest/material_expressive_ui/ExpressiveDisclosure-class.html)

## Shared behaviour

- **Keyboard and focus.** The heading is a Tab stop, and Enter or Space opens and closes it. If it closes while the focus is inside, the focus goes to the heading.
- **Screen readers.** The heading is read as a button that is open or closed. Closed, what is inside isn’t read.
- **Direction and type.** What is inside follows the reading direction and grows with its text.
