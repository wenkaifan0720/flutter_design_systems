# Grouped list in Adobe Spectrum

A grouped list puts rows that belong together under one name.

**Use it** for settings and other short lists.

**Use instead:**

- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/spectrum.md) for one long list without groups.
- [Card](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/spectrum.md) for content that isn’t a list.
- [Section header](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/spectrum.md) for a name above anything else.

Package: [`spectrum_ui`](https://pub.dev/packages/spectrum_ui), added with `flutter pub add spectrum_ui`. Setup, styles and palettes: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/spectrum.md).

## Choose a delivery channel

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

class ChooseChannel extends StatefulWidget {
  const ChooseChannel({super.key});

  @override
  State<ChooseChannel> createState() => _ChooseChannelState();
}

class _ChooseChannelState extends State<ChooseChannel> {
  String channel = 'Email';

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SpectrumSectionHeader(title: Text('Delivery')),
          SpectrumList(
            semanticLabel: 'Delivery',
            children: [
              SpectrumListTile(
                title: const Text('Email'),
                isSelected: channel == 'Email',
                onPressed: () => setState(() => channel = 'Email'),
              ),
              SpectrumListTile(
                title: const Text('Post'),
                isSelected: channel == 'Post',
                onPressed: () => setState(() => channel = 'Post'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text('Deliver by $channel'),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const SpectrumApp(
    home: Center(child: ChooseChannel()),
  ),
);
```

## Parameters

- `children`: The rows, usually `SpectrumListTile`s.
- `quiet`: Whether there is no frame round the rows.
- `semanticLabel`: The name of the list, for a screen reader.

API: [SpectrumList](https://pub.dev/documentation/spectrum_ui/latest/spectrum_ui/SpectrumList-class.html)

## Parameters of SpectrumSectionHeader

- `title`: The title above the list.

API: [SpectrumSectionHeader](https://pub.dev/documentation/spectrum_ui/latest/spectrum_ui/SpectrumSectionHeader-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab through the two actions and activate a channel. The current choice appears below the rows.
- **Screen readers.** Read the two choices in order, then continue to the line that names the chosen channel.
- **Direction and type.** The choices keep their vertical order in RTL. At larger text sizes check that both actions remain readable.
