# Step progress

Step progress shows the steps of a task and which one people are at.

**Use it** for a task of three to six steps in a fixed order, such as a checkout.

**Use instead:**

- [Linear progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress.md) for work the app does by itself.
- [Page indicator dots](https://wenkaifan0720.github.io/flutter_design_systems/docs/page-dots.md) for pages without names.
- [Timeline](https://wenkaifan0720.github.io/flutter_design_systems/docs/timeline.md) for what has already happened.

The code and the parameters below are those of [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md), package [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`. The same page in another look: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/one_ui.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/cupertino.md).

## Review an order

```dart
import 'package:appliance_ui/appliance_ui.dart';

class ReviewOrder extends StatefulWidget {
  const ReviewOrder({super.key});
  @override
  State<ReviewOrder> createState() => _ReviewOrderState();
}

class _ReviewOrderState extends State<ReviewOrder> {
  int step = 0;
  static const steps = ['Cart', 'Address', 'Review'];

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 520),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ApplianceStepProgress(
            steps: [for (final step in steps) Text(step)],
            current: step,
          ),
          const SizedBox(height: 12),
          Text('Step ${step + 1}: ${steps[step]}'),
          const SizedBox(height: 12),
          ApplianceButton(
            child: Text(step == steps.length - 1 ? 'Start again' : 'Continue'),
            onPressed: () => setState(() => step = (step + 1) % steps.length),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const ApplianceApp(
    home: Center(child: ReviewOrder()),
  ),
);
```

## Parameters

- `steps`: Step labels in the order they are completed.
- `current`: Zero-based index of the current step.

API: [ApplianceStepProgress](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/ApplianceStepProgress-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Continue and activate it to advance. At Review the same action becomes Start again.
- **Screen readers.** Read the indicator and the current step’s name. The action below it identifies what happens next.
- **Direction and type.** In RTL, inspect the sequence from the reading start. At 200% text compare the step labels with the current-step readout.
