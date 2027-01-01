# Go to a row

A list that scrolls to a row by its index: `rows.show(560)`. The rows may have any height, and those in between aren't built.

**Use it** for a long list that opens at a place or is led to one, such as a chat, a search or the day of today. In a page whose parts are all built, Flutter's Scrollable.ensureVisible is enough.

**Use instead:**

- [Followed list](../follow-end/) for a list that stays at its newest row by itself.
- [Schedule](../schedule/) for a calendar that goes to a day.

## Open a chat at the first unread message

The chat opens at the first of 40 unread messages in its first frame. Press the button to go to the newest.

## Jump to what a search finds

Search for a letter or two, then go from hit to hit. A hit that is already in sight isn't moved.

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
