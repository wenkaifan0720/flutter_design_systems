# Navigation drawer in Cupertino (Flutter)

A navigation drawer lists the places of an app at the side, with room for full names.

**Use it** for many places, or places in groups.

**Use instead:**

- [Navigation rail](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/cupertino.md) for a few places with short names.
- [Bottom navigation bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/cupertino.md) on a phone, for three to five places.
- [Tree view](https://wenkaifan0720.github.io/flutter_design_systems/docs/tree-view/cupertino.md) for folders within folders.

Package: [`cupertino_ui`](https://pub.dev/packages/cupertino_ui), added with `flutter pub add cupertino_ui`. Setup, styles and palettes: [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cupertino.md).

## Choose from a sidebar

Cupertino has no navigation drawer.

## Shared behaviour

- **Keyboard and focus.** A drawer that opens over the page takes the focus, and Escape closes it. The focus then goes back to where it was.
- **Screen readers.** Each place is read with its label and whether it is open.
- **Direction and type.** The drawer stands at the reading start, on the right in right-to-left text.
