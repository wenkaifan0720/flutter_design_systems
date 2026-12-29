# Button in Adobe Spectrum

A button runs an action on the current screen.

**Use it** for what people do here, named with a verb, such as Save a draft.

**Use instead:**

- [Link](https://wenkaifan0720.github.io/flutter_design_systems/docs/link/spectrum.md) to take people to another page.
- [Icon button](https://wenkaifan0720.github.io/flutter_design_systems/docs/icon-button/spectrum.md) where there is no room for words and everyone knows the symbol.
- [Split button](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/spectrum.md) for an action that comes in a few variants.

Package: [`spectrum_ui`](https://pub.dev/packages/spectrum_ui), added with `flutter pub add spectrum_ui`. Setup, styles and palettes: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/spectrum.md).

## Save a draft

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

class SaveDraft extends StatefulWidget {
  const SaveDraft({super.key});
  @override
  State<SaveDraft> createState() => _SaveDraftState();
}

class _SaveDraftState extends State<SaveDraft> {
  bool saved = false;

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.center,
    spacing: 12,
    runSpacing: 12,
    children: [
      SpectrumButton(
        variant: SpectrumButtonVariant.accent,
        onPressed: saved ? null : () => setState(() => saved = true),
        child: Text(saved ? 'Draft saved' : 'Save draft'),
      ),
      SpectrumButton(
        variant: SpectrumButtonVariant.secondary,
        onPressed: saved ? () => setState(() => saved = false) : null,
        child: const Text('Reset'),
      ),
    ],
  );
}

void main() => runApp(
  const SpectrumApp(
    home: Center(child: SaveDraft()),
  ),
);
```

## Parameters

- `onPressed`: Called when the button is pressed. Null disables it.
- `child`: The label, usually a `Text`.
- `icon`: An icon before the label, usually a `SpectrumIcon`.
- `onLongPress`: Called when the button is held down.
- `variant`: What the button is for: `accent` for the one main action of a page, `primary` and `secondary` for others, `negative` for one that deletes.
- `fillStyle`: Filled, or with an outline. When null, the theme's `outlinedButtons` says it.
- `size`: How large it is, from `SpectrumSize.xs` to `SpectrumSize.xl`.
- `pending`: Whether the action is still running. A ring takes the place of the words after a second, and presses are ignored.

API: [SpectrumButton](https://pub.dev/documentation/spectrum_ui/latest/spectrum_ui/SpectrumButton-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab moves the focus to a button that is on. Enter or Space presses it. One that is off is passed over.
- **Screen readers.** A button is read with its words, and as dimmed while it is off. Give one that only shows an icon a name.
- **Direction and type.** Buttons in a row follow the reading direction. At larger text sizes they can wrap onto lines of their own.
