# Media with fallback in Material (Flutter)

Media with fallback keeps the place of a picture, and fills it when the picture is missing.

**Use it** for covers and photos that may load late or not at all.

**Use instead:**

- [Image viewer](https://wenkaifan0720.github.io/flutter_design_systems/docs/image-viewer/material.md) to see a picture large.
- [Avatar](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/material.md) for a person.
- [Skeleton](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/material.md) for a whole part of the page that is still loading.

Package: [`material_ui`](https://pub.dev/packages/material_ui), added with `flutter pub add material_ui`. Setup, styles and palettes: [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material.md).

## Resize a missing cover

Material has no media frame.

## Shared behaviour

- **Keyboard and focus.** It takes no focus.
- **Screen readers.** Give it a description of the picture. It is read too while the picture is missing.
- **Direction and type.** The frame keeps its proportions, so that nothing moves when the picture comes.
