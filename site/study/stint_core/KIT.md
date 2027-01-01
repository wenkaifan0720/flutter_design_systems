# Stint's pages in your look

Stint's pages are written once, in [`package:stint_core/studio.dart`](lib/studio.dart). They say what stands where and what a press does. A look brings its parts, its frame and the three pages where its idea shows most. This page is for whoever brings a look to them.

Read one edition first: [Minimal](../minimal_ui/lib/src/kit.dart) changes the drawing and keeps most defaults, [Terminal](../terminal_ui/lib/src/kit.dart) changes the grid, the rows and the messages too.

## Before the code

Say in one sentence what Stint is in this look: one sheet on hairlines, a screen of panes over a status line. If the sentence would suit another look as well, it is only a colour scheme. Every choice below follows from it. Use a component where the page needs it; no component is owed a place.

## What a look gives

| Part | What it is |
| --- | --- |
| The app: `lib/stint_<look>.dart` | Theme, fonts, language and text size from `StintController.settings`; `StudioKeys`, which hears the keys for Search, Save and Undo and those of your own; a `StudioScope` round the navigator, so that menus and sheets find the studio too |
| The frame: `lib/src/workspace.dart` | A `State` with `StudioHost`: the list beside the page, a rail, a phone's bar, Search, the tour and the signed-out page. `waitingIn` says what to mark, `commands` what Search finds, `beginnings` what New offers |
| The parts: `lib/src/kit.dart` | A `StudioKit`: about eighty small answers, from a page down to a chip, each on the look's own component |
| Its own pages | Today, the overview of Projects and the time sheet. `NeedsYou`, `AtWorkNow`, `TimerRow`, `TeamList` and `WeekReport` are ready to set into them. The timer that runs is on Today and on Time, and on no other page |
| Its tests | Four files, see below |

The kit speaks the app's language, not the look's: `card` is told what the card holds, `button` how much it weighs, `text` what the words are. Inside a page, read `context.kit`, `context.crew`, `context.words` and `context.host`.

## What it may replace

These have an answer already. Replace one only where the look has a better idea.

- **Letters.** `set` is given every text the pages write, for a look that sets its letters on a grid of its own. A look that spends the reader's text size on its type puts a `StintTextSize` round the app.
- **Room.** `down`, `along`, `between`, `gutter`, `columnGap`, `bare` and `open`. A look on a grid rounds them; one whose edges keep room themselves gives no `between`.
- **Width and place.** `fieldsWidth`, `halves`, `beside`. A chat with nothing beside its talk is one column from its name to its field, `talkWidth` wide and in the middle. With `talkBarRunsOn` its page keeps its room, for a look whose bar runs over all of it: the page then holds its own words to `PageColumn.widthOf`.
- **From page to page.** What is opened from a page of another place comes in over that page with your `route`, and a task of a project uncovers the project again. `StintPane.body` sees to it. A look that keeps one place under all it opens puts a `PageTurn` round the page there. What is drawn by the place, such as a title's colour, reads `context.place`: a page on its way out is still of its own.
- **Menus.** `standsAtEnd` says whether what opened a menu stands in the second half of the window: the menu then ends where its key does, so that it stays over the page. A right click opens your `menu` at an anchor without a size, at the pointer: there it begins, or ends where the window has no room for it (`menuAlign`). With `heldInList` and `boardWithMenus` a look opens the menus of rows and cards in a way of its own.
- **Notices.** `notice` gives back what closes it: your package's `RawToastController`, or a `StudioNotice`. The key for Undo needs it.
- **What belongs to a page.** `sided` is given a project's facts or a task's fields beside the page they belong to. Both share the page unless a look sets the side elsewhere, on a sheet of its own in a `StintPane.side`. With `chatsHaveSide`, what a chat is about goes there too. `hasRoomBeside` is told how wide the page is, for a look that wants more room, or no side on a tablet.
- **What can be begun.** With `newBesideBar` a phone has that button beside its bar on every page, so the heads of Tasks and Chats have none of their own. With `newTaskInBar` a project's tasks have theirs in the bar of the page.
- **Forms and filters.** `fields` holds fields that belong together, such as from when to when. `controls` wraps the search and the filters over the tasks, for a look that sets them on a ground of their own. `filterGroups` is given each group of the filters, for a look that lays them out in an order of its own. `form` is given all parts of a form, for a look whose forms are lists of rows; `until` its two ways out and whether it has what it can't do without, for one whose button sleeps until then (pass `sleeps` to the checks).
- **Under the stages.** `under` is given a phone's list of tasks, for a look whose stages float over it.
- **Questions.** `need` wraps each question that waits, for a look whose questions are cards of their own.
- **Who asks, who is at work.** `asks` is given who asks, the question, its facts and its body; with `afterMark` it stands closer to the mark or further off, with `signInset` the sign at the end of its head ends on the edge, not the button round it; `atWork` who is at which task, and for how long.
- **Speech.** `says` is given the words of a message, `thinks` what an agent does for its answer: for a look whose teammates speak in balloons.
- **Rows.** `rule`, `ends`, `over`, `rowMenu`, `swipe`. A sign without a face that ends a line ends on the edge itself: `StintRow.past` lets its slot run over it, and a `StintRoom` instead of the card's or the page's padding hears a press there. On a board's card the face does so with `faceInset`. `checkEnds` in [`ends.dart`](test/support/ends.dart) tries both ends of such a slot; call it from the look's `look_test.dart`. A face that ends a row (`GiveTo`) is drawn over all of its slot and keeps off the edge as far as the row begins from it: `checkFacesAtEnds`. Where neither reaches, in a page's head or in a row of the look's own package, `StintEdgeSign(sign: …)` round the button lets a sign as wide as that end on the edge, or begin there; a `StintEdgeSigns` round the page hears the press past it.
- **What is done.** `settled` is given each list of finished tasks, for a look that tells them apart from the ones still to do.
- **People.** `faces`; `faceOverMarks` is a face's size in a list over one with small project marks, for a look that gives both one width.
- **Answers.** `run`, `answers`. Only an answer that waits for the reader takes the accent.
- **A whole message.** `message` is given the `MessageLine` and may set it as a log, a letter or a card.
- **The host.** `ownDisplay` adds the look's own lines to Settings, `addTime` its own way to enter time. `openTask` is null for a new task that a look writes on a sheet, and `needs` leaves out a question that Maya has put off.

`openAt` opens a menu at any place, for a look whose menu comes with a button of its own.

If a page can't be said with the kit, add a member with a default that leaves the other looks as they are. A page never asks which look it is in.

## In which order

1. The app and the frame, with every place reachable at 402, 834 and 1440.
2. `text`, `sign`, `face`, `page`, `row`, `list`, `card` and `button`. Most of Tasks and Projects stands now. Stay here until a list and a task look right; the rest inherits it.
3. The talk: `talkPage`, `talkFrame`, `field`, `bubble`, and `message` if the look has its own idea of one, or `wrote` if it only marks the name over what an agent has written.
4. Fields, menus, sheets and notices: a new task, a new project, the filters.
5. The board, then the figures of the report.
6. Today, Projects and the time sheet, last, when the parts are known.
7. Languages, large text, the look's styles, 1920 wide.

## What to check

An edition's `test/stint_test.dart` runs these one after the other.

| Check | What it asks |
| --- | --- |
| `walk_checks.dart` with [`checkWalk`](test/support/walk.dart) | Every page and what opens over it, once: nothing overflows, no word breaks, no figure is cut, nothing is in English in another language, every control answers at its middle, and what can be pressed is still there in large letters. Windows, text sizes, languages, light and dark, density, styles and palettes are dealt out, so that any two of them come together |
| `crew_checks.dart` with [`checkCrew`](test/support/crew.dart) | Questions, chats, projects and the board, by hand, by key and by screen reader |
| `pages_checks.dart` with [`checkPages`](test/support/pages.dart) | The timer, the plan, the time sheet, a task, the filters, Settings and the tour; and a page that can't be read |
| the same file: [`checkFieldEdges`](test/support/field_edges.dart) | The field of a talk, of a project's room and of a task's comments is painted from one edge of what is said over it to the other, within a point. `fieldInset` holds the widths at which a look's stands further in, by how much, and why; `fieldGlow` how far a light round it shines past those edges |
| the same file: [`checkSizes`](test/support/sizes.dart) | On every page and in every state one can reach: a key in a line of words has the size of the words; in one row all keys have one height, and so have all keys of one kind on a page; lists in one column share their edges, marks on one line and words on another; words under each other begin on one line to within half a point, or clearly on two; a notice is no wider than its words need, stands in the middle of the page and lies over no key. `sizesUnless` holds what a look does otherwise on purpose: a piece of the line that says it, and the reason. `roles` may give the look's own table of sizes: then every word on a page has one of them. With `--dart-define=SHEET=<folder>` it writes down every word with its size, weight and line, every key with its height and every row with its edges, a file for each width |
| the same file: [`checkColumns`](test/support/columns.dart) | In a window 1440, 1920 and 2560 wide the head of a page and what stands under it are one column; a talk and its field begin and end where the head does, and no page is left at the window's start. What a key at the end of a page opens ends where the key does. `columnsUnless` holds the exceptions, `fold` names the key that folds the side list |
| the same file: [`checkSwitches`](test/support/switches.dart) | A switch between the views of a page changes what stands under it and nothing else, in every frame. `switchesUnless` holds the exceptions |
| the same file: [`checkMenus`](test/support/menus.dart) | A right click on a task or a chat opens its menu at the pointer and inside the window, and the key for Undo does what the button on a notice does |
| the same file: [`checkEscape`](test/support/turns.dart) | A task opened with the mouse closes with Escape, wherever the focus stands |
| the same file: [`checkTurns`](test/support/turns.dart) | A task, a chat or a project opened from any page, closed again, and a place chosen while one is open: in every frame only the page one leaves and the page one goes to are drawn. `turnsUnless` holds the exceptions |
| `resize_checks.dart` | A window that changes comes to rest |
| `look_checks.dart` | What is this look's own: the one or two rules its idea stands on |

These find everything by what a screen reader hears, so they are the same in every look. Give the look a line in [`stint_times.txt`](../../tool/stint_times.txt) too: `stint_gate.sh` runs what is written there. A look that frames things also registers [`checkContainers`](test/support/containers.dart), which finds a frame in a frame.

Then look at it, in the browser, in both themes: is the first thing on each page the thing to do? Do edges line up? Is anything drawn twice, cut off, or there only to be shown?
