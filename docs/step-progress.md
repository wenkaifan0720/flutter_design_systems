# Step progress

Step progress shows the steps of a task and which one people are at.

**Use it** for a task of three to six steps in a fixed order, such as a checkout.

**Use instead:**

- [Linear progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress.md) for work the app does by itself.
- [Wizard](https://wenkaifan0720.github.io/flutter_design_systems/docs/wizard.md) for a form in steps.
- [Timeline](https://wenkaifan0720.github.io/flutter_design_systems/docs/timeline.md) for what has already happened.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another design system: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/lacquer.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/keycap.md), [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/mac_os_9.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/terminal.md), [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/windows_95.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/cupertino.md).

## Review an order

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
    constraints: const BoxConstraints(maxWidth: 560),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AntSteps(
            current: step,
            steps: [for (final title in steps) AntStep(title: title)],
          ),
          const SizedBox(height: 12),
          Text('Step ${step + 1}: ${steps[step]}'),
          const SizedBox(height: 12),
          AntButton(
            onPressed: () => setState(() => step = (step + 1) % steps.length),
            child: Text(step == steps.length - 1 ? 'Start again' : 'Continue'),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: ReviewOrder()),
  ),
);
```

## Parameters

- `steps`: The steps, in order.
- `current`: The index of the current step, from 0; the number of steps when all are done.
- `onChanged`: Called with the index of a pressed step, other than the current one; null means they can't be pressed.
- `direction`: Whether they are in a row or one below the other.
- `titleBelow`: Whether the titles are below the numbers instead of beside them.
- `small`: Whether it is smaller; only on a desktop.

API: [AntSteps](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntSteps-class.html)

## Shared behaviour

- **Keyboard and focus.** It takes no focus where it only shows how far one is.
- **Screen readers.** The steps are read with their names. Say the current one in the heading of the page as well.
- **Direction and type.** The first step is at the reading start.
