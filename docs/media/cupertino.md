# Media with fallback in Cupertino (Flutter)

Media with fallback keeps the place of a picture, and fills it when the picture is missing.

**Use it** for covers and photos that may load late or not at all.

**Use instead:**

- [Image viewer](https://wenkaifan0720.github.io/flutter_design_systems/docs/image-viewer/cupertino.md) to see a picture large.
- [Avatar](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/cupertino.md) for a person.
- [Skeleton](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/cupertino.md) for a whole part of the page that is still loading.

Package: [`cupertino_ui`](https://pub.dev/packages/cupertino_ui), added with `flutter pub add cupertino_ui`. Setup, styles and palettes: [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cupertino.md).

## Resize a missing cover

Cupertino has no media frame.

## Shared behaviour

- **Keyboard and focus.** It takes no focus.
- **Screen readers.** Give it a description of the picture. It is read too while the picture is missing.
- **Direction and type.** The frame keeps its proportions, so that nothing moves when the picture comes.
