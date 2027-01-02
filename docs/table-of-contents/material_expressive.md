# Table of contents in Material 3 Expressive

A table of contents lists the headings of a long page, marks the one that is read and goes to any of them. In a wide window the list stands at the side of the page, and in a narrow one a button above it opens the list.

**Use it** for a guide, an article or a page of settings that is several screens long.

**Use instead:**

- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/material_expressive.md) for sections people look at one at a time.
- [Go to a row](https://wenkaifan0720.github.io/flutter_design_systems/docs/go-to-row/material_expressive.md) for a long list, such as a chat.
- [Accordion](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/material_expressive.md) for a few sections of which people read one or two.

Package: [`material_expressive_ui`](https://pub.dev/packages/material_expressive_ui), added with `flutter pub add material_expressive_ui`. Setup, styles and palettes: [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material_expressive.md).

## Read a guide

Not in Material 3 Expressive: only Minimal has it so far. RawContents of ui_core finds the headings and goes to them; draw the list with your design system's text and colours.

## Shared behaviour

- **Mouse and touch.** A wheel scrolls the page over the list too. A press goes to a heading with a short movement, also over hundreds of screens, and the heading stays marked until somebody scrolls. Short sections at the end of a page have their turn too.
- **Keyboard and focus.** Tab comes to the list before the page. Enter goes to a heading and takes the focus along, so that the next Tab is in its section. After a click the focus stays where it is.
- **Screen readers.** The list is a navigation with the name "On this page", in the app's language. Its entries are links, and the one that is read is selected. A double tap goes to the heading and reads on there.
- **Motion.** With Reduce Motion the page is there at once.
- **Direction and type.** The list is at the left in a right-to-left language. Large text makes it wider, and sooner gives way to the button.
- **Long pages.** A page that is built as it is read names its headings by their row, in `headings` of a `RawSliverList`. A `ListView` doesn't know the headings that aren't in sight.
- **Links.** `RawContentsController.show('install')` opens the page at a heading, such as for an address that ends with `#install`, and `onChanged` says where people rest.
