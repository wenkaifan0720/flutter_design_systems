# Wizard

A wizard is a form in steps. Each step has its own fields, and the steps stand above them.

**Use it** for a form that is too long to look over at once, or whose questions depend on earlier answers.

**Use instead:**

- [Form field](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field.md) for a form that fits on one page.
- [Step progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress.md) for steps without fields, such as an order on its way.
- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs.md) for parts that can be done in any order.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another design system: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/wizard/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/wizard/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/wizard/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/wizard/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/wizard/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/wizard/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/wizard/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/wizard/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/wizard/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/wizard/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/wizard/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/wizard/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/wizard/lacquer.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/wizard/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/wizard/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/wizard/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/wizard/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/wizard/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/wizard/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/wizard/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/wizard/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/wizard/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/wizard/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/wizard/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/wizard/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/wizard/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/wizard/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/wizard/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/wizard/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/wizard/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/wizard/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/wizard/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/wizard/cupertino.md).

## Create a project

Not in Ant Design: only Minimal has one so far. Put step progress above a form of your own.

## Shared behaviour

- **Keyboard and focus.** Enter in a field goes to the next step, and the focus to its first field. When something is wrong the focus goes there. After a step back it is on Next.
- **Screen readers.** A new step is read with its name and its place, such as "Step 2 of 3, Client". The steps are buttons where they can be opened.
- **Leaving.** The back button of a phone or a browser goes a step back. On the first step it leaves, and the app can ask before what was typed is lost.
- **Direction and type.** The first step is at the reading start. Where the names of the steps have no room, only the current one is shown.
- **Motion.** With Reduce Motion a step changes without sliding.
