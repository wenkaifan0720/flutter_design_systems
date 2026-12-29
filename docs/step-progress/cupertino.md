# Step progress in Cupertino (Flutter)

Step progress shows the steps of a task and which one people are at.

**Use it** for a task of three to six steps in a fixed order, such as a checkout.

**Use instead:**

- [Linear progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/cupertino.md) for work the app does by itself.
- [Page indicator dots](https://wenkaifan0720.github.io/flutter_design_systems/docs/page-dots/cupertino.md) for pages without names.
- [Timeline](https://wenkaifan0720.github.io/flutter_design_systems/docs/timeline/cupertino.md) for what has already happened.

Package: [`cupertino_ui`](https://pub.dev/packages/cupertino_ui), added with `flutter pub add cupertino_ui`. Setup, styles and palettes: [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cupertino.md).

## Review an order

Cupertino has no step indicator.

## Shared behaviour

- **Keyboard and focus.** It takes no focus where it only shows how far one is.
- **Screen readers.** The steps are read with their names. Say the current one in the heading of the page as well.
- **Direction and type.** The first step stands at the reading start.
