# Table of contents: `RetroDesktopContents`

A table of contents lists the headings of a long page, marks the one that is read and goes to any of them. In a wide window the list stands at the side of the page, and in a narrow one a button above it opens the list.

**Use it** for a guide, an article or a page of settings that is several screens long.

**Use instead:**

- [`RetroDesktopTabBar`](tabs.md) for sections people look at one at a time.
- [`RawSliverList`](go-to-row.md) for a long list, such as a chat.
- [`RetroDesktopAccordion`](accordion.md) for a few sections of which people read one or two.

## How it is made

`RetroDesktopContents(…)`

- `RawContentsController? controller`: Goes to a heading by its id, such as for a link, and knows which one is read.
- `ValueChanged<RawContentsEntry>? onChanged`: Called with the heading that is read when people rest at another one, such as to put it in the address of the page.
- `double maxPageWidth = 720`: How wide the page is at most.
- `required Widget child`: The page, with its scroll view.

## Its pieces

`RawContentsController()`: Goes to a heading of a `RawContents`, and knows which one is read.

`RawContentsEntry(label, …)`: A heading in the contents of a page.

- `String label`: What the contents call it.
- `String? id`: Names it for `RawContentsController.show`, such as the end of a link.
- `int level = 1`: How deep it is: 1 for a section of the page, 2 for a part of a section.

Has to be true: `level >= 1`.

Used with it: [`RetroDesktopAppBar`](app-bar.md), [`RetroDesktopScaffold`](page.md), [`RetroDesktopTabBar`](tabs.md), [`RetroDesktopWindow`](page.md).

## Read a guide

Scroll, and the mark goes along. Press "When something is wrong" in the list: the page goes there. Make the window narrow, and a button with the name of the section takes the place of the list.

The headings of the design system's sections are found by themselves. Put a heading of your own in a `RawContentsHeading`, as here.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class ReadGuide extends StatelessWidget {
  const ReadGuide({super.key});

  static const guide = [
    (
      level: 1,
      title: 'Start a timer',
      text:
          'Choose a project and press Start. The timer goes on when you close '
          'the app, and on your other devices too. Stop it when you take a '
          'break: the pause is no work, and your client sees that.',
    ),
    (
      level: 1,
      title: 'Write time down later',
      text:
          'Nobody starts a timer every time. In the evening, look at the day '
          'and fill its gaps while you still know what was in them.',
    ),
    (
      level: 2,
      title: 'From your calendar',
      text:
          'Each meeting of the day is a suggestion. Accept it with one press, '
          'and change its project or its length first if they are wrong.',
    ),
    (
      level: 2,
      title: 'On the way',
      text:
          'On a phone, hold the plus to say what you did. "Two hours for '
          'Lisbon, yesterday" is enough.',
    ),
    (
      level: 1,
      title: 'Send an invoice',
      text:
          'An invoice takes the open hours of a project. Look through them, '
          'round them if you agreed on it, and send it. What is on an invoice '
          'can no longer be changed.',
    ),
    (
      level: 2,
      title: 'Different rates',
      text:
          'A project has one rate, and a person or a task can have another. '
          'The rate of the task counts before that of the person.',
    ),
    (
      level: 1,
      title: 'When something is wrong',
      text:
          'Undo takes back the last change, also that of a whole week. For '
          'anything older, the history of a project has every change and who '
          'made it.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final t = RetroDesktopTheme.of(context).textTheme;
    return RetroDesktopScaffold(
      appBar: const RetroDesktopAppBar(title: Text('Guide')),
      scroll: false,
      body: RetroDesktopContents(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (:level, :title, :text) in guide)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 8,
                    children: [
                      RawContentsHeading(
                        label: title,
                        level: level,
                        child: Text(title, style: level == 1 ? t.head : t.sub),
                      ),
                      Text(text, style: t.body),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
```

## Show the sections as tabs

The same headings, drawn as tabs above the page. They need the width of a phone only. `RawContents` of `ui_core` finds the headings, and what you build above the page shows them.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';
import 'package:ui_core/ui_core.dart';

class SectionsAsTabs extends StatelessWidget {
  const SectionsAsTabs({super.key});

  static const sections = [
    (
      title: 'Room',
      text:
          'Twenty people sit round one table, or forty in rows. The windows '
          'look to the harbour and open. Blinds and a screen come down at the '
          'press of one button, and the floor is level from the street to the '
          'last seat.',
    ),
    (
      title: 'Prices',
      text:
          'A morning is €120, a whole day €200. Evenings and weekends are '
          '€160. Clubs of the quarter pay half. The price has the cleaning in '
          'it, and no deposit is asked.',
    ),
    (
      title: 'Food',
      text:
          'The bakery next door brings bread, soup and coffee for €14 a '
          'person. You can also bring your own, or cook: the kitchen has four '
          'plates, an oven and dishes for forty.',
    ),
    (
      title: 'Getting here',
      text:
          'Tram 4 stops at the door. Two parking places are free for people '
          'who need them; the next garage is at the station, five minutes on '
          'foot.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final t = RetroDesktopTheme.of(context).textTheme;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 560),
      child: RetroDesktopWindow(
        title: const Text('Harbour room'),
        fills: true,
        child: RawContents(
          topBuilder: (context, contents) => RetroDesktopTabBar(
            tabs: [for (final entry in contents.entries) Text(entry.label)],
            selectedIndex: contents.currentIndex,
            onChanged: (index) => contents.show(contents.entries[index]),
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 24,
              children: [
                for (final (:title, :text) in sections)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 8,
                    children: [
                      RawContentsHeading(
                        label: title,
                        child: Text(title, style: t.sub),
                      ),
                      Text(text, style: t.body),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
```
