# Table of contents

A table of contents lists the headings of a long page, marks the one that is read and goes to any of them. In a wide window the list stands at the side of the page, and in a narrow one a button above it opens the list.

**Use it** for a guide, an article or a page of settings that is several screens long.

**Use instead:**

- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs.md) for sections people look at one at a time.
- [Go to a row](https://wenkaifan0720.github.io/flutter_design_systems/docs/go-to-row.md) for a long list, such as a chat.
- [Accordion](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion.md) for a few sections of which people read one or two.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another design system: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/table-of-contents/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/table-of-contents/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/table-of-contents/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/table-of-contents/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/table-of-contents/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/table-of-contents/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/table-of-contents/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/table-of-contents/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/table-of-contents/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/table-of-contents/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/table-of-contents/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/table-of-contents/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/table-of-contents/lacquer.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/table-of-contents/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/table-of-contents/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/table-of-contents/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/table-of-contents/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/table-of-contents/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/table-of-contents/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/table-of-contents/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/table-of-contents/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/table-of-contents/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/table-of-contents/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/table-of-contents/keycap.md), [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/table-of-contents/mac_os_9.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/table-of-contents/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/table-of-contents/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/table-of-contents/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/table-of-contents/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/table-of-contents/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/table-of-contents/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/table-of-contents/terminal.md), [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/table-of-contents/windows_95.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/table-of-contents/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/table-of-contents/cupertino.md).

## Read a guide

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
    final t = AntTheme.of(context).textTheme;
    return AntAnchor(
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (:level, :title, :text) in guide)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 16, 12, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 8,
                  children: [
                    RawContentsHeading(
                      label: title,
                      level: level,
                      child: Text(
                        title,
                        style: level == 1 ? t.heading4 : t.heading5,
                      ),
                    ),
                    Text(text, style: t.base),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

void main() => runApp(
  const AntApp(
    home: Center(child: ReadGuide()),
  ),
);
```

## Show the sections as tabs

```dart
import 'package:ant_design_ui/ant_design_ui.dart';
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
    final t = AntTheme.of(context).textTheme;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 560),
      child: RawContents(
        topBuilder: (context, contents) => AntTabs(
          tabs: [
            for (final entry in contents.entries) AntTab(label: entry.label),
          ],
          selectedIndex: contents.currentIndex,
          onChanged: (index) => contents.show(contents.entries[index]),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 20),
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
                      child: Text(title, style: t.heading5),
                    ),
                    Text(text, style: t.base),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

void main() => runApp(
  const AntApp(
    home: Center(child: SectionsAsTabs()),
  ),
);
```

## Parameters

- `controller`: Goes to a heading by its id, such as for a link, and knows which one is read.
- `onChanged`: Called with the heading that is read when people rest at another one, such as to put it in the address of the page.
- `maxPageWidth`: How wide the page is at most.
- `child`: The page, with its scroll view.

API: [AntAnchor](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntAnchor-class.html)

## Shared behaviour

- **Mouse and touch.** A wheel scrolls the page over the list too. A press goes to a heading with a short movement, also over hundreds of screens, and the heading stays marked until somebody scrolls. Short sections at the end of a page have their turn too.
- **Keyboard and focus.** Tab comes to the list before the page. Enter goes to a heading and takes the focus along, so that the next Tab is in its section. After a click the focus stays where it is.
- **Screen readers.** The list is a navigation with the name "On this page", in the app's language. Its entries are links, and the one that is read is selected. A double tap goes to the heading and reads on there.
- **Motion.** With Reduce Motion the page is there at once.
- **Direction and type.** The list is at the left in a right-to-left language. Large text makes it wider, and sooner gives way to the button.
- **Long pages.** A page that is built as it is read names its headings by their row, in `headings` of a `RawSliverList`. A `ListView` doesn't know the headings that aren't in sight.
- **Links.** `RawContentsController.show('install')` opens the page at a heading, such as for an address that ends with `#install`, and `onChanged` says where people rest.
