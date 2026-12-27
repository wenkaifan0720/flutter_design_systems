# Swap in Liquid Glass

A swap changes a word, an icon or another small piece where it stands, and its width follows.

**Use it** for the answer to a press, right where it was made, such as Copy that turns into Copied. A word that never changes is plain text.

**Use instead:**

- [Toast or snackbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/liquid_glass.md) for an answer that needs more words, or an Undo.
- [Counter](https://wenkaifan0720.github.io/flutter_design_systems/docs/counter/liquid_glass.md) for a number that goes up and down.
- [Work mark](https://wenkaifan0720.github.io/flutter_design_systems/docs/work-mark/liquid_glass.md) for the state of a piece of work.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Follow a maker

Not in Liquid Glass: Liquid Glass has no swap.

## Shared behaviour

- **Keyboard and focus.** The swap itself takes no focus. In a button, the button keeps the focus while its word changes.
- **Screen readers.** Only the new piece can be read or pressed; the old one is gone for a screen reader at once.
- **Motion.** With Reduce Motion the size changes at once.
- **Direction and type.** The two pieces share a baseline, and the text around them moves over as the width changes.
