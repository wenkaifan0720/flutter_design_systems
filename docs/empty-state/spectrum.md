# Empty state in Adobe Spectrum

An empty state says what belongs in a place that has nothing in it yet.

**Use it** for a list before its first item, with a way to add one.

**Use instead:**

- [Status view](https://wenkaifan0720.github.io/flutter_design_systems/docs/status-view/spectrum.md) when something went wrong.
- [Skeleton](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/spectrum.md) while the content is loading.

Package: [`spectrum_ui`](https://pub.dev/packages/spectrum_ui), added with `flutter pub add spectrum_ui`. Setup, styles and palettes: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/spectrum.md).

## Start a reading list

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

class StartList extends StatefulWidget {
  const StartList({super.key});
  @override
  State<StartList> createState() => _StartListState();
}

class _StartListState extends State<StartList> {
  bool added = false;
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: added
          ? Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('A Field Guide'),
                const SizedBox(height: 12),
                SpectrumButton(
                  onPressed: () => setState(() => added = false),
                  child: const Text('Remove book'),
                ),
              ],
            )
          : SpectrumIllustratedMessage(
              illustration: const SpectrumIllustration(
                SpectrumIllustrations.document,
              ),
              title: const Text('No books yet'),
              message: const Text('Books you save will appear here.'),
              actions: [
                SpectrumButton(
                  variant: SpectrumButtonVariant.accent,
                  onPressed: () => setState(() => added = true),
                  child: const Text('Add book'),
                ),
              ],
            ),
    ),
  );
}

void main() => runApp(
  const SpectrumApp(
    home: Center(child: StartList()),
  ),
);
```

## Parameters

- `title`: What happened, in a few words.
- `message`: What to do next.
- `illustration`: The picture above the words, usually a `SpectrumIllustration`.
- `actions`: Buttons under the message.
- `size`: How large the picture and the words are.
- `direction`: The picture above the words, or beside them.

API: [SpectrumIllustratedMessage](https://pub.dev/documentation/spectrum_ui/latest/spectrum_ui/SpectrumIllustratedMessage-class.html)

## Shared behaviour

- **Keyboard and focus.** Its action is a Tab stop.
- **Screen readers.** The heading is read before the text and the action. Say in it what is missing, such as "No books yet".
- **Direction and type.** The words follow the reading direction and wrap.
