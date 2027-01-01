---
look: comic
topic: screens
description: >-
  Builds, changes and checks Flutter screens with the comic_ui package, the Comic design system: a page of inked panels with
  lettered titles, balloons and captions. Which part to use for what, its exact names and parameters, how a page is put
  together on a phone and a desktop, in light and dark, and a checklist to finish with. Use it whenever a Flutter app
  depends on comic_ui or imports package:comic_ui/comic_ui.dart and any screen, form, list, settings page, chat, dialog,
  menu, chart, navigation or theme is to be made, changed or reviewed.
lists:
  ComicTextTheme: theme.type.small
  ComicColors: theme.colors.shade
  ComicSpace: ComicSpace.gap
  ComicSpeaker: ComicSpeaker.narrator
  ComicTone: ComicTone.success
  ComicGlyphs: Icon(ComicGlyphs.star)
width: >-
  On a wide window panels side by side fill the masthead's frame, which is 1312 wide and stands in the middle; a form is
  at most 760 wide.
texts:
  class: ComicLocalizations
  extended: ComicLocalizationsEn
  change: tryAgain
  to: Once more
---

## Intro

Comic is a printed page: panels in black ink on warm paper, titles lettered by hand, dots for shade. Somebody's words stand
in a balloon that points at them, and a yellow box tells when and where.

## Set up

```sh
flutter pub add comic_ui
```

```dart
import 'package:comic_ui/comic_ui.dart';

void main() => runApp(
  const ComicApp(
    title: 'Film Club',
    debugShowCheckedModeBanner: false,
    home: FridayPage(),
  ),
);
```

`ComicApp` is the whole app: light and dark after the device, the paper, the page's turn, toasts, the words of every part.
Put no other app widget around it. For a brand give it `ComicThemeData.from(primary: …)` as `theme:` and the same
with `brightness: Brightness.dark` as `darkTheme:`: the inks, the dots and the status colours follow from it.

`ComicStyle(depth: …)` is how thick the printed shadow is: 1 as Comic is drawn, 0 with none.

Icons are `Icon(ComicGlyphs.star)`.

## A page

```dart
class FridayPage extends StatefulWidget {
  const FridayPage({super.key});

  @override
  State<FridayPage> createState() => _FridayPageState();
}

class _FridayPageState extends State<FridayPage> {
  int place = 0;
  bool coming = false;

  void _answer() {
    setState(() => coming = !coming);
    showComicToast(context, coming ? 'A seat is yours!' : 'Maybe next time');
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 1024;
    final film = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: ComicSpace.gap,
      children: [
        ComicSplash(
          compact: true,
          caption: 'Friday, eight o’clock',
          title: 'Giant moth',
          heroSize: wide ? null : 46,
          art: const ComicArtBand(background: 2),
          burst: ComicCoverBurst(coming ? '4' : '5', over: 'Only', under: 'seats!'),
          facts: const [('94 min', 'no break'), ('1958', 'in colour')],
        ),
        ComicButton.filled(
          expand: true,
          onPressed: _answer,
          child: Text(coming ? 'I can’t after all' : 'Keep me a seat'),
        ),
      ],
    );
    final talk = ComicPanel(
      caption: const Text('In the queue'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: ComicSpace.near,
        children: [
          ComicSpeech(
            person: ComicPerson.seeded('Ada Lund'),
            text: 'Who brings the popcorn?',
          ),
          ComicSpeech(
            person: ComicPerson.seeded('Ben Osei'),
            text: 'I do. Sweet or salty?',
          ),
        ],
      ),
    );
    final crowd = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: ComicSpace.near,
      children: [
        const ComicSectionHeader(Text('Who is coming')),
        ComicListSection(
          children: [
            for (final (name, brings) in const [
              ('Ada Lund', 'Brings the lamp'),
              ('Ben Osei', 'Brings popcorn'),
              ('Chloé Marchand', 'Brings two friends'),
            ])
              ComicListTile(
                leading: ComicPerson.seeded(name),
                title: Text(name),
                subtitle: Text(brings),
              ),
          ],
        ),
      ],
    );
    return ComicAppShell(
      brand: 'Film Club',
      selectedIndex: place,
      onDestinationSelected: (next) => setState(() => place = next),
      destinations: const [
        ComicNavItem(label: 'Friday', short: 'Friday', icon: Icon(ComicGlyphs.star)),
        ComicNavItem(label: 'Films', short: 'Films', icon: Icon(ComicGlyphs.search)),
        ComicNavItem(label: 'Club', short: 'Club', icon: Icon(ComicGlyphs.house)),
      ],
      body: ComicScaffold(
        topBar: const ComicAppBar(title: Text('This Friday')),
        maxWidth: double.infinity,
        body: wide
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: ComicSpace.tier,
                children: [
                  Expanded(flex: 7, child: film),
                  Expanded(
                    flex: 5,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: ComicSpace.tier,
                      children: [talk, crowd],
                    ),
                  ),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: ComicSpace.room,
                children: [film, talk, crowd],
              ),
      ),
    );
  }
}
```

- `ComicAppShell` is the app's frame: its places are a bar at a phone's foot, a rail from 600 wide and the masthead from
  1024. `ComicAppShell.branches` keeps each place's own pages. One act that belongs to every place is its `action:`, a
  `ComicAppAction`.
- `ComicScaffold` is every page. Its body scrolls by itself, in the page's margins: put no `ListView` and no `Expanded`
  round it. Panels side by side take `maxWidth: double.infinity` on the `ComicScaffold` and fill the masthead's frame, a
  form takes 760. For a long list set `scroll: false` on it and give it a `ListView.builder`.
- `ComicSplash` opens the page that sells or tells something. With `compact: true` on it the rest of the page still shows. Keep
  its `title:` to two or three short words: a longer one makes a taller panel.
- `device: ComicDevice.adaptive(context)` on `ComicApp` makes controls and rows of a menu 40 high on a computer; without it they are
  48 high on every device. `ComicDevice.mobile` is for a till or a screen on a wall.
- Another page: `Navigator.of(context).push(ComicPageRoute<void>(builder: (context) => const FridayPage()))`. Its
  `ComicAppBar` brings the way back by itself.

## Choices

| What the page is about, told as a picture | one `ComicSplash` with `compact: true` | several large pictures |
| What somebody said (a comment, an answer) | `ComicSpeech`: the person and their balloon | a `ComicPanel` with the name over it |
| A talk of two or more | `ComicMessageBubble`s | `ComicListTile`s |
| When or where it is (Friday, eight o’clock) | `ComicCaption`, or `caption:` of a `ComicPanel` | `ComicTag` |
| One subject with its own content and acts | `ComicPanel` | panels inside panels |
| The one figure that sells (5 seats, 20 % off) | `ComicBurst` | `ComicStat` |
| A headline figure | `ComicStat`; two to four of them in a `Row` | `ComicBurst`: it shouts |
| How something stands (paid, late) | `ComicTag` | coloured text |
| Items of one kind, one under the other | `ComicListTile`s in a `ComicListSection` | a `ComicPanel` for each item |
| A setting with its switch | `ComicSwitchRow` in a `ComicListSection` | `ComicSwitch` set beside a text by hand |
| Fields of a form | `RawForm` round a `Column` with `ComicSpace.wide` between them; `ComicTextField` checks its text, `ComicFormField` goes round a control without a name | labels written by hand |
| An answer that is needed before going on (delete, discard) | `showComicDialog` with a `ComicDialog` | `showComicSheet`, `showComicToast` |

## Rules

Each rule has a way to check it.

1. **Panels in reading order.** A page is a few panels, one for each subject, read from the first to the last without a
   jump. No panel stands in a panel. *Check: follow each `ComicPanel` down, and read the page by its panels alone.*
2. **A balloon speaks.** In a balloon stand words that a person said, and its tail points at them. A help text, an empty
   page's words or a setting has none. *Check: name the speaker of each balloon.*
3. **The yellow box tells.** `ComicCaption` says when or where, or names the panel it stands on, in a few words. It is
   no button and no warning. *Check: no caption is longer than one line.*
4. **One shout.** One `ComicBurst` to a page, and only for what may be missed. Prices, errors and dates to be kept stand
   in plain words. *Check: count the bursts and the exclamation marks; one of each at most.*
5. **One coloured button.** `ComicButton.filled` is the page's one main act, `ComicButton` any other, `ComicButton.text` the
   least. An open dialog or sheet counts as a page. *Check: at most one can be seen at a time.*
6. **Side by side alike.** Buttons side by side have one height and one line of words: only the colour says which is the main
   one. *Check at 360: no button of a pair breaks into two lines.*
7. **Lettered is short.** Titles, buttons and balloons are lettered in capitals by their part: you write normal words. What
   is longer than two lines is `theme.type.body`, a second line `theme.type.small`. Its letters are Latin; a language
   in another script takes the device's. *Check: no `TextStyle`, no words typed in capitals.*
8. **Ink and flat colour.** Colours are printed flat and dots make the shade. *Check: no gradient, no soft shadow, no
   see-through colour in the app.*
9. **Its own distances.** `ComicSpace.gap` in a panel, `ComicSpace.near` between balloons and under a heading,
   `ComicSpace.room` between panels on a phone, `ComicSpace.tier` on a computer. *Check: no other number in a `SizedBox`, a
   `Padding` or the `spacing:` of a `Row` or `Column`.*
10. **Two columns on a computer.** From 1024 wide the splash stands beside the small panels, and both columns start at one
    height. *Check at 1440: no list is as wide as the page.*

## Never

- No joke in an error, a price or a legal text.
- No balloon, burst or star as decoration, and no emoji.
- No round, soft or thin box beside the inked ones.

## Check

- [ ] The ten rules above, each by its own check.

## Theme

ComicTheme.of(context)

## App in the test

## More parts

### Page
- ComicApp: The app itself: theme, dark theme, paper, toasts, the page's turn.
- ComicScaffold: Every page: its bar, its scrolling body, its footer.
- ComicPageRoute: Pushes a page.
- ComicNavItem: A place of the app in its shell.

### Panels
- ComicPanel: A panel in ink, with a caption in its corner.
- ComicSplash: A page's opening panel: picture, title, burst and facts.
- ComicTier: Panels side by side that become one column on a phone.
- ComicArtBand: A drawn ground for a splash.

### Words
- ComicSpeech: A person and what they say.
- ComicBalloon: A balloon alone.
- ComicCaption: The narrator's box.
- ComicBurst: A figure that shouts.
- ComicPerson: A person's picture or letters in a ring.

### Over the page
- showComicDialog: Shows a dialog and gives back its answer.
- ComicSwitchRow: A setting in one row with its switch.
- ComicContextMenu: Commands on a right click or a long press.
