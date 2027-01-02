# Docked panels in Liquid Glass

Docked panels stand side by side, in groups with tabs, and people arrange them as in an editor.

**Use them** for an app that people work in for hours on a wide window, with many things open at once.

**Use instead:**

- [Resizable panels](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/liquid_glass.md) for two views that stay where they are.
- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/liquid_glass.md) for a few views that are always the same.
- [Side sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/side-sheet/liquid_glass.md) for details that come and go.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Arrange the panels

Not in Liquid Glass: only Minimal has them so far.

## Shared behaviour

- **Keyboard and focus.** F6 goes from group to group. The arrow keys go along the tabs, and Enter selects one. Alt+Enter, or Option+Return on a Mac, picks a tab up. The arrow keys take it from place to place, Enter puts it down and Escape puts it back. Delete closes it.
- **Touch.** Hold a tab for a moment to pick it up. A swipe scrolls the tabs.
- **Screen readers.** Each tab says which panel it shows, and offers its places as actions, such as "Left of Map".
- **Narrow windows.** All panels are tabs of one group. With room again they are where they were.
- **Save and bring back.** `toJson` of the `RawDockLayout` writes down where everything is. A panel that isn't shown keeps its state, and `TickerMode.valuesOf(context).enabled` is false in it, so that it can let go of something large such as a video.
- **Ask before closing.** `panels` of the old and the next `RawDockLayout` say what is about to close. Keep the old one until people have answered.
- **Direction and type.** In right-to-left text the first panel is at the right. Tabs grow with larger text.
