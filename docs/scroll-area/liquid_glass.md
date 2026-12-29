# Scroll area in Liquid Glass

A scroll area keeps long content in a part of the page that scrolls by itself.

**Use it** when what is around it has to stay in view.

**Use instead:**

- [Pagination](https://wenkaifan0720.github.io/flutter_design_systems/docs/pagination/liquid_glass.md) for a long list in numbered pages.
- [Carousel](https://wenkaifan0720.github.io/flutter_design_systems/docs/carousel/liquid_glass.md) for a few items people look at one at a time.
- [Followed list](https://wenkaifan0720.github.io/flutter_design_systems/docs/follow-end/liquid_glass.md) for rows that keep coming at the end, such as a chat.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Browse the stops

Not in Liquid Glass: Liquid Glass scrolls with the platform’s own bars and bounce, set once by GlassApp; there is no separate scroll area.

## Shared behaviour

- **Keyboard and focus.** An area with nothing to press in it is a Tab stop: the arrow keys, Page Up, Page Down, Home and End scroll it.
- **Screen readers.** Give the area a name. It scrolls along as its content is read.
- **Direction and type.** With larger text less of the content fits, and there is more to scroll.
