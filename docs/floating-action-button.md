# Floating action button

A floating action button stays within reach while the page scrolls.

**Use it** for the one thing people most often start on this screen, such as a new note.

**Use instead:**

- [Button](https://wenkaifan0720.github.io/flutter_design_systems/docs/button.md) for every other action.
- [App bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar.md) for an action on the page itself, such as saving it.

The code and the parameters below are those of [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md), package [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`. The same page in another look: [Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/floating-action-button/carbon.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/floating-action-button/civic.md), [Fluent 2](https://wenkaifan0720.github.io/flutter_design_systems/docs/floating-action-button/fluent2.md), [Frosted](https://wenkaifan0720.github.io/flutter_design_systems/docs/floating-action-button/frosted.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/floating-action-button/liquid_glass.md), [Material Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/floating-action-button/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/floating-action-button/minimal.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/floating-action-button/backlit.md), [Brutal](https://wenkaifan0720.github.io/flutter_design_systems/docs/floating-action-button/brutal.md), [Clay](https://wenkaifan0720.github.io/flutter_design_systems/docs/floating-action-button/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/floating-action-button/gloss.md), [Lacquer](https://wenkaifan0720.github.io/flutter_design_systems/docs/floating-action-button/lacquer.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/floating-action-button/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/floating-action-button/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/floating-action-button/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/floating-action-button/comic.md), [Cyberdeck](https://wenkaifan0720.github.io/flutter_design_systems/docs/floating-action-button/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/floating-action-button/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/floating-action-button/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/floating-action-button/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/floating-action-button/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/floating-action-button/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/floating-action-button/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/floating-action-button/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/floating-action-button/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/floating-action-button/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/floating-action-button/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/floating-action-button/cupertino.md).

## Create a note

Not in Appliance: A floating action button is Material vocabulary; an appliance has one signal key in its panel for the main action (ApplianceButton.filled), where the hand expects it

## Shared behaviour

- **Keyboard and focus.** Tab to the creation action and activate it. Focus stays on the button for the next note.
- **Screen readers.** The plus has the name “Add note”. The count is separate text at the start of the view.
- **Direction and type.** The button sits at the lower right in LTR and the lower left in RTL. Try larger type to see the space around its label.
