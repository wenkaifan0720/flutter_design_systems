# Breadcrumbs

Breadcrumbs show where a page lies and lead back to the levels above it.

**Use them** for a page several levels deep, such as a folder within folders.

**Use instead:**

- [Tree view](https://wenkaifan0720.github.io/flutter_design_systems/docs/tree-view.md) to show the other folders too.
- [Step progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress.md) for the steps of a task.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another design system: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/breadcrumbs/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/breadcrumbs/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/breadcrumbs/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/breadcrumbs/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/breadcrumbs/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/breadcrumbs/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/breadcrumbs/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/breadcrumbs/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/breadcrumbs/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/breadcrumbs/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/breadcrumbs/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/breadcrumbs/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/breadcrumbs/lacquer.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/breadcrumbs/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/breadcrumbs/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/breadcrumbs/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/breadcrumbs/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/breadcrumbs/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/breadcrumbs/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/breadcrumbs/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/breadcrumbs/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/breadcrumbs/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/breadcrumbs/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/breadcrumbs/keycap.md), [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/breadcrumbs/mac_os_9.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/breadcrumbs/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/breadcrumbs/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/breadcrumbs/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/breadcrumbs/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/breadcrumbs/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/breadcrumbs/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/breadcrumbs/terminal.md), [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/breadcrumbs/windows_95.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/breadcrumbs/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/breadcrumbs/cupertino.md).

## Go up to a parent folder

A step with a `menu` opens a list of the pages beside it.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
        AntBreadcrumb(
          items: [
            AntBreadcrumbItem(
              label: 'Files',
              onPressed: inDrafts
                  ? () => setState(() => inDrafts = false)
                  : null,
            ),
            if (inDrafts) const AntBreadcrumbItem(label: 'Drafts'),
          ],
        ),
        const SizedBox(height: 12),
        if (inDrafts)
          const Text('Drafts folder')
        else
          AntButton(
            onPressed: () => setState(() => inDrafts = true),
            child: const Text('Open Drafts'),
          ),
      ],
    ),
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: VisitParent()),
  ),
);
```

## Parameters

- `items`: The pages, starting with the first.
- `separator`: What is between two pages; a slash when null.
- `semanticLabel`: The name for a screen reader.

API: [AntBreadcrumb](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntBreadcrumb-class.html)

## Shared behaviour

- **Keyboard and focus.** Each crumb that leads somewhere is a Tab stop, and Enter follows it. The page you are on is no link.
- **Screen readers.** The crumbs are read in order, from the top of the site to the page you are on.
- **Direction and type.** The trail runs from the reading start, and its separators turn with it. Where the whole trail doesn’t fit, some design systems leave out its middle or show the page above alone.
