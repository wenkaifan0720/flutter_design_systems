# Skeleton in Cupertino (Flutter)

A skeleton shows the shape of content that is still loading.

**Use it** for a page or a list that takes longer than a moment.

**Use instead:**

- [Circular progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/cupertino.md) for a task people started.
- [Empty state](https://wenkaifan0720.github.io/flutter_design_systems/docs/empty-state/cupertino.md) when there is nothing to load yet.
- [Status view](https://wenkaifan0720.github.io/flutter_design_systems/docs/status-view/cupertino.md) when loading failed.

Package: [`cupertino_ui`](https://pub.dev/packages/cupertino_ui), added with `flutter pub add cupertino_ui`. Setup, styles and palettes: [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cupertino.md).

## Load file details

Cupertino has no skeleton.

## Shared behaviour

- **Keyboard and focus.** The skeleton requires no keyboard interaction. Tab to the button to switch between the loading state and the file.
- **Screen readers.** The example names the wait and supplies real text when it finishes. Read both states and check what the look announces for the placeholder.
- **Direction and type.** The file text follows the page direction and can wrap at larger sizes. The placeholder sits in the same content area.
