# Dialog

A dialog puts one message or decision in front of the screen, which waits until it is closed.

**Use it** when the app needs an answer before anything else, such as before deleting a file.

**Use instead:**

- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover.md) for a note about one thing on the screen.
- [Bottom sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet.md) for a short task or a few details, above all on a phone.
- [Toast or snackbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast.md) to say that something is done.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another look: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/cupertino.md).

## Read draft details

Escape closes the dialog, and the focus returns to the button that opened it.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class DraftDetails extends StatelessWidget {
  const DraftDetails({super.key});

  @override
  Widget build(BuildContext context) => AntButton(
    onPressed: () => showAntModal<void>(
      context: context,
      builder: (dialogContext) => AntModal(
        title: const Text('Draft details'),
        actions: [
          AntButton(
            type: AntButtonType.primary,
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Done'),
          ),
        ],
        child: const Text('Only visible to you until you publish'),
      ),
    ),
    child: const Text('View draft details'),
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: DraftDetails()),
  ),
);
```

## Parameters

- `context`: The context of the page it opens over.
- `builder`: Builds the `AntModal`.
- `barrierDismissible`: Whether a press outside closes it.
- `semanticLabel`: Its name for a screen reader, where it has no title.

API: [showAntModal](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/showAntModal.html)

## Parameters of AntModal

- `title`: What it is about.
- `child`: What it says, or the form.
- `actions`: Its buttons, the main one last.
- `width`: How wide it is on a computer.
- `closable`: Whether a cross closes it.

API: [AntModal](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntModal-class.html)

## Parameters of showAntConfirm

- `title`: The question.
- `content`: More about it.
- `okLabel`: The words of the button that agrees.
- `cancelLabel`: The words of the button that does not.
- `danger`: Whether agreeing destroys something: that button is red.

API: [showAntConfirm](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/showAntConfirm.html)

## Shared behaviour

- **Keyboard and focus.** A modal route keeps Tab and Shift+Tab inside while it is open. Escape dismisses this example and returns focus to the opener.
- **Screen readers.** The route identifies itself as a dialog. Its heading names the message and its action supplies an explicit way out.
- **Direction and type.** The reading direction and text scale carry into the overlay. On a narrow screen with larger text the heading, body and action stay together.
