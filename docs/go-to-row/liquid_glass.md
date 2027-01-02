# Go to a row in Liquid Glass

A list that scrolls to a row by its index: `rows.show(560)`. The rows may have any height, and those in between aren't built.

**Use it** for a long list that opens at a place or is led to one, such as a chat, a search or the day of today. In a page whose parts are all built, Flutter's Scrollable.ensureVisible is enough.

**Use instead:**

- [Followed list](https://wenkaifan0720.github.io/flutter_design_systems/docs/follow-end/liquid_glass.md) for a list that stays at its newest row by itself.
- [Schedule](https://wenkaifan0720.github.io/flutter_design_systems/docs/schedule/liquid_glass.md) for a calendar that goes to a day.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Open a chat at the first unread message

Not in Liquid Glass: its package doesn't bring the list yet. It is in ui_core, and works the same with Liquid Glass.

## Shared behaviour

- **Going there.** `RawListController(initialIndex: 560)` opens the list at a row. `rows.show(560)` goes to one at once, or in some time with a `duration`. `alignment` puts it at the top (0), in the middle (0.5) or at the bottom (1). Without one, a row that is already in sight isn't moved.
- **What is in sight.** `rows.firstVisible` and `rows.lastVisible` are the first and the last row that show. The controller tells its listeners when they change, for a button such as "3 new messages".
- **Any scroll view.** The list is a sliver. It stands in a `CustomScrollView` or a `NestedScrollView` beside an app bar, other lists and a footer, with your own `ScrollController`, scrollbar and pull to refresh. `reverse`, `shrinkWrap` and a list that runs sideways work too.
- **Bars and ends.** A row goes below a pinned app bar, the notch and the bars that a `RawScrollPadding` tells of. The last rows stop where the list ends, and nothing springs back.
- **Tabs under a head that folds.** In a `NestedScrollView` the head folds as the list goes to a row. Give the `CustomScrollView` of each tab a `PageStorageKey`: a tab that comes back then shows the rows that were read, also when new ones have come in above.
- **Rows that change.** A row above that gets higher, such as with a picture that has loaded, doesn't move what is read. Rows that come in above don't either, if each has a key and `findChildIndexCallback` says where a key is now. At the very beginning of the list a new row is shown.
- **A chat.** Reverse the list: index 0 is then the newest message, at the bottom. An answer that grows there stays in sight, and a reader who has scrolled up isn't moved.
- **Coming from ScrollablePositionedList.** `jumpTo(index: 40)` is `rows.show(40, alignment: 0)`, `scrollTo` is `show` with a `duration`, and the controller stands in place of the `ItemPositionsListener`.
- **Touch and motion.** A finger on the list stops it on its way. From far away the list jumps close to the row and moves the rest. With Reduce Motion it is there at once.
- **Keyboard and focus.** The focus stays where it is. Move it to the row yourself if a key has led there.
- **Screen readers.** Say what was found, such as "Hit 2 of 14"; the list itself says nothing.
