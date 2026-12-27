# Breadcrumbs

Breadcrumbs show where a page lies and lead back to the levels above it.

**Use them** for a page several levels deep, such as a folder within folders.

**Use instead:**

- [Tree view](https://wenkaifan0720.github.io/flutter_design_systems/docs/tree-view.md) to show the other folders too.
- [Step progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress.md) for the steps of a task.

The code and the parameters below are those of [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md), package [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`. The same page in another look: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/breadcrumbs/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/breadcrumbs/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/breadcrumbs/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/breadcrumbs/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/breadcrumbs/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/breadcrumbs/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/breadcrumbs/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/breadcrumbs/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/breadcrumbs/one_ui.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/breadcrumbs/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/breadcrumbs/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/breadcrumbs/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/breadcrumbs/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/breadcrumbs/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/breadcrumbs/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/breadcrumbs/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/breadcrumbs/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/breadcrumbs/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/breadcrumbs/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/breadcrumbs/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/breadcrumbs/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/breadcrumbs/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/breadcrumbs/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/breadcrumbs/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/breadcrumbs/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/breadcrumbs/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/breadcrumbs/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/breadcrumbs/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/breadcrumbs/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/breadcrumbs/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/breadcrumbs/cupertino.md).

## Go up to a parent folder

```dart
import 'package:appliance_ui/appliance_ui.dart';

class VisitParent extends StatefulWidget {
  const VisitParent({super.key});
  @override
  State<VisitParent> createState() => _VisitParentState();
}

class _VisitParentState extends State<VisitParent> {
  bool inDrafts = true;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 460),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ApplianceBreadcrumb(
          crumbs: [
            ApplianceCrumb(
              Text('Files'),
              onPressed: inDrafts
                  ? () => setState(() => inDrafts = false)
                  : null,
            ),
            if (inDrafts) const ApplianceCrumb(Text('Drafts')),
          ],
        ),
        const SizedBox(height: 12),
        if (inDrafts)
          const Text('Drafts folder')
        else
          ApplianceButton(
            child: Text('Open Drafts'),
            onPressed: () => setState(() => inDrafts = true),
          ),
      ],
    ),
  );
}

void main() => runApp(
  const ApplianceApp(
    home: Center(child: VisitParent()),
  ),
);
```

## Parameters

- `crumbs`: Path from the outermost folder to the current location.

API: [ApplianceBreadcrumb](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/ApplianceBreadcrumb-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to an ancestor and activate it. Once at Files, use Open Drafts to return.
- **Screen readers.** Read the path in order, then inspect which crumbs are links and which identify the current location.
- **Direction and type.** Compare the order and separators in RTL. At 200% text, try both the full trail and its shorter parent view.
