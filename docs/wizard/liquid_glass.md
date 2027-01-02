# Wizard in Liquid Glass

A wizard is a form in steps. Each step has its own fields, and the steps stand above them.

**Use it** for a form that is too long to look over at once, or whose questions depend on earlier answers.

**Use instead:**

- [Form field](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/liquid_glass.md) for a form that fits on one page.
- [Step progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/liquid_glass.md) for steps without fields, such as an order on its way.
- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/liquid_glass.md) for parts that can be done in any order.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Create a project

Not in Liquid Glass: only Minimal has one so far. Put step progress above a form of your own.

## Shared behaviour

- **Keyboard and focus.** Enter in a field goes to the next step, and the focus to its first field. When something is wrong the focus goes there. After a step back it is on Next.
- **Screen readers.** A new step is read with its name and its place, such as "Step 2 of 3, Client". The steps are buttons where they can be opened.
- **Leaving.** The back button of a phone or a browser goes a step back. On the first step it leaves, and the app can ask before what was typed is lost.
- **Direction and type.** The first step is at the reading start. Where the names of the steps have no room, only the current one is shown.
- **Motion.** With Reduce Motion a step changes without sliding.
