# Table of contents

A table of contents lists the headings of a long page, marks the one that is read and goes to any of them. In a wide window the list stands at the side of the page, and in a narrow one a button above it opens the list.

**Use it** for a guide, an article or a page of settings that is several screens long.

**Use instead:**

- [Tabs](../tabs/) for sections people look at one at a time.
- [Go to a row](../go-to-row/) for a long list, such as a chat.
- [Accordion](../accordion/) for a few sections of which people read one or two.

## Read a guide

Scroll, and the mark goes along. Press "When something is wrong" in the list: the page goes there. Make the window narrow, and a button with the name of the section takes the place of the list.

The headings of the design system's sections are found by themselves. Put a heading of your own in a `RawContentsHeading`, as here.

## Show the sections as tabs

The same headings, drawn as tabs above the page. They need the width of a phone only. `RawContents` of `ui_core` finds the headings, and what you build above the page shows them.

## Shared behaviour

- **Mouse and touch.** A wheel scrolls the page over the list too. A press goes to a heading with a short movement, also over hundreds of screens, and the heading stays marked until somebody scrolls. Short sections at the end of a page have their turn too.
- **Keyboard and focus.** Tab comes to the list before the page. Enter goes to a heading and takes the focus along, so that the next Tab is in its section. After a click the focus stays where it is.
- **Screen readers.** The list is a navigation with the name "On this page", in the app's language. Its entries are links, and the one that is read is selected. A double tap goes to the heading and reads on there.
- **Motion.** With Reduce Motion the page is there at once.
- **Direction and type.** The list is at the left in a right-to-left language. Large text makes it wider, and sooner gives way to the button.
- **Long pages.** A page that is built as it is read names its headings by their row, in `headings` of a `RawSliverList`. A `ListView` doesn't know the headings that aren't in sight.
- **Links.** `RawContentsController.show('install')` opens the page at a heading, such as for an address that ends with `#install`, and `onChanged` says where people rest.
