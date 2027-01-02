# Table of contents in Retro Desktop

A table of contents lists the headings of a long page, marks the one that is read and goes to any of them. In a wide window the list stands at the side of the page, and in a narrow one a button above it opens the list.

**Use it** for a guide, an article or a page of settings that is several screens long.

**Use instead:**

- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/retro_desktop.md) for sections people look at one at a time.
- [Go to a row](https://wenkaifan0720.github.io/flutter_design_systems/docs/go-to-row/retro_desktop.md) for a long list, such as a chat.
- [Accordion](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/retro_desktop.md) for a few sections of which people read one or two.

Package: [`retro_desktop_ui`](https://pub.dev/packages/retro_desktop_ui), added with `flutter pub add retro_desktop_ui`. Setup, styles and palettes: [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/retro_desktop.md).

## Read a guide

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

void main() => runApp(
  const RetroDesktopApp(
    home: Center(child: ReadGuide()),
  ),
);
```

## Show the sections as tabs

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

void main() => runApp(
  const RetroDesktopApp(
    home: Center(child: SectionsAsTabs()),
  ),
);
```

## Parameters

- `controller`: Goes to a heading by its id, such as for a link, and knows which one is read.
- `onChanged`: Called with the heading that is read when people rest at another one, such as to put it in the address of the page.
- `maxPageWidth`: How wide the page is at most.
- `child`: The page, with its scroll view.

API: [RetroDesktopContents](https://pub.dev/documentation/retro_desktop_ui/latest/retro_desktop_ui/RetroDesktopContents-class.html)

## Shared behaviour

- **Mouse and touch.** A wheel scrolls the page over the list too. A press goes to a heading with a short movement, also over hundreds of screens, and the heading stays marked until somebody scrolls. Short sections at the end of a page have their turn too.
- **Keyboard and focus.** Tab comes to the list before the page. Enter goes to a heading and takes the focus along, so that the next Tab is in its section. After a click the focus stays where it is.
- **Screen readers.** The list is a navigation with the name "On this page", in the app's language. Its entries are links, and the one that is read is selected. A double tap goes to the heading and reads on there.
- **Motion.** With Reduce Motion the page is there at once.
- **Direction and type.** The list is at the left in a right-to-left language. Large text makes it wider, and sooner gives way to the button.
- **Long pages.** A page that is built as it is read names its headings by their row, in `headings` of a `RawSliverList`. A `ListView` doesn't know the headings that aren't in sight.
- **Links.** `RawContentsController.show('install')` opens the page at a heading, such as for an address that ends with `#install`, and `onChanged` says where people rest.
