# Wizard in Material 3 Expressive

A wizard is a form in steps. Each step has its own fields, and the steps stand above them.

**Use it** for a form that is too long to look over at once, or whose questions depend on earlier answers.

**Use instead:**

- [Form field](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/material_expressive.md) for a form that fits on one page.
- [Step progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/material_expressive.md) for steps without fields, such as an order on its way.
- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/material_expressive.md) for parts that can be done in any order.

Package: [`material_expressive_ui`](https://pub.dev/packages/material_expressive_ui), added with `flutter pub add material_expressive_ui`. Setup, styles and palettes: [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material_expressive.md).

## Create a project

Not in Material 3 Expressive: only Minimal has one so far. Put step progress above a form of your own.

## Shared behaviour

- **Keyboard and focus.** Enter in a field goes to the next step, and the focus to its first field. When something is wrong the focus goes there. After a step back it is on Next.
- **Screen readers.** A new step is read with its name and its place, such as "Step 2 of 3, Client". The steps are buttons where they can be opened.
- **Leaving.** The back button of a phone or a browser goes a step back. On the first step it leaves, and the app can ask before what was typed is lost.
- **Direction and type.** The first step is at the reading start. Where the names of the steps have no room, only the current one is shown.
- **Motion.** With Reduce Motion a step changes without sliding.
