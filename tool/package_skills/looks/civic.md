---
look: civic
topic: screens
description: >-
  Builds, changes and checks Flutter screens with the civic_ui package, the Civic design system for public services: one
  question to a page, large type, errors said in words, answers checked before they are sent. Which part to use for what,
  its exact names and parameters, how a page is put together on a phone and a desktop, in light and dark, and a checklist
  to finish with. Use it whenever a Flutter app depends on civic_ui or imports package:civic_ui/civic_ui.dart and any
  screen, form, question, application, list, settings page, dialog, navigation or theme is to be made, changed or
  reviewed.
lists:
  CivicTextTheme: context.civicText.bodySmall
  CivicSpacing: CivicSpacing.s24
  CivicTone: CivicTone.success
fontLoader: civicLoadFonts
texts:
  class: CivicLocalizations
  change: pictureMissingLabel
  to: No picture
---

## Intro

Civic is made for services everyone has to use: one thing on a page, in full words and large type, on white cards over a
cool page, with one filled button that says what happens next. Nothing is there for its looks.

## Set up

```sh
flutter pub add civic_ui lucide_icons_flutter
```

```dart
import 'package:civic_ui/civic_ui.dart';

void main() => runApp(
  const CivicApp(
    title: 'Parking permits',
    debugShowCheckedModeBanner: false,
    home: StreetPage(),
  ),
);
```

`CivicApp` is the whole app: light and dark after the device, page motion, toasts, the words of every part. Put no other
app widget around it. For the service's own colour give it
`CivicThemeData.from(action: …, brightness: Brightness.light)` as `theme:` and the same with `Brightness.dark` as
`darkTheme:`: a deep colour in light mode, a pale one in dark mode.

`CivicStyle(depth: …)` is how deep the edge under a button is, in pixels.

Icons are `Icon(LucideIcons.house)` from `package:lucide_icons_flutter/lucide_icons.dart`; most pages need none.

## A page

```dart
class StreetPage extends StatefulWidget {
  const StreetPage({super.key});

  @override
  State<StreetPage> createState() => _StreetPageState();
}

class _StreetPageState extends State<StreetPage> {
  static const zones = {
    'a': ('Zone A, the old town', '€ 120 a year. There is a waiting list.'),
    'b': ('Zone B, the harbour', '€ 80 a year.'),
    'c': ('Zone C, everywhere else', '€ 40 a year.'),
  };
  final first = FocusNode();
  String? zone;
  int tries = 0;

  @override
  void dispose() {
    first.dispose();
    super.dispose();
  }

  void _goOn() {
    if (zone case final chosen?) {
      Navigator.of(context).push(
        CivicPageRoute<void>(builder: (_) => AnswersPage(zones[chosen]!.$1)),
      );
    } else {
      setState(() => tries++);
    }
  }

  @override
  Widget build(BuildContext context) {
    final wrong = tries > 0 && zone == null;
    return CivicScaffold(
      topBar: const CivicTopBar(title: Text('Harbour City')),
      body: CivicPageBody(
        errorSummary: wrong
            ? CivicErrorSummary(
                title: const Text('There is a problem'),
                submission: tries,
                errors: [
                  CivicErrorSummaryItem(
                    text: 'Choose the zone you live in',
                    onPressed: first.requestFocus,
                  ),
                ],
              )
            : null,
        caption: const Text('Question 1 of 3'),
        action: CivicButton(onPressed: _goOn, child: const Text('Continue')),
        children: [
          CivicRadioGroup<String>(
            isPageHeading: true,
            labelText: 'Where do you live?',
            helperText: 'The zone is on the sign at the end of your street.',
            errorText: wrong ? 'Choose the zone you live in' : null,
            groupValue: zone,
            onChanged: (next) => setState(() => zone = next),
            children: [
              for (final MapEntry(key: id, value: (name, price)) in zones.entries)
                CivicRadio(
                  value: id,
                  labelText: name,
                  helperText: price,
                  focusNode: id == 'a' ? first : null,
                ),
            ],
          ),
          const SizedBox(height: CivicSpacing.s24),
          const CivicDetails(
            title: Text('I can’t find the sign'),
            child: Text(
              'Look at the letter on a parking meter near you: it is the same.',
            ),
          ),
        ],
      ),
    );
  }
}

class AnswersPage extends StatelessWidget {
  const AnswersPage(this.zone, {super.key});

  final String zone;

  @override
  Widget build(BuildContext context) => CivicScaffold(
    topBar: const CivicTopBar(title: Text('Harbour City')),
    body: CivicPageBody(
      backLink: CivicBackLink(onPressed: () => Navigator.of(context).pop()),
      title: const Text('Check your answer'),
      action: CivicButton(
        onPressed: () => Navigator.of(context).pushReplacement(
          CivicPageRoute<void>(builder: (_) => const DonePage()),
        ),
        child: const Text('Send the application'),
      ),
      children: [
        CivicSummaryList(
          rows: [
            CivicSummaryRow(
              label: 'Zone',
              value: Text(zone),
              actionLabel: 'Change',
              actionSemanticLabel: 'Change the zone',
              onActionPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ],
    ),
  );
}

class DonePage extends StatelessWidget {
  const DonePage({super.key});

  @override
  Widget build(BuildContext context) => const CivicScaffold(
    topBar: CivicTopBar(title: Text('Harbour City')),
    body: CivicPageBody(
      children: [
        CivicConfirmationPanel(
          title: Text('Application sent'),
          child: Text('Your number is HC 2041'),
        ),
        Text('We write to you within five working days.'),
      ],
    ),
  );
}
```

- `CivicPageBody` is a page that asks or tells one thing: the way back, the summary of errors, the caption, the
  heading, what it holds, and its one `action:`. In an app-sized window the act stands at the foot, on a site under the
  answer. The page scrolls by itself: put no `ListView` and no `Expanded` round it.
- A service is a row of such pages: a start page with `CivicButton.start`, one page for each question, one to check the
  answers, one that says it is done.
- An app with places has `CivicAppShell` round them: a bar at a phone's foot, a rail from 600 wide, a side navigation from
  1024. A place that lists things is a `CivicScreen` with `CivicListGroup`s.
- Another page: `Navigator.of(context).push(CivicPageRoute<void>(builder: (context) => const StreetPage()))`. On a phone
  its `CivicTopBar` takes `leading: CivicTopBar.autoLeading(context)` for the way back, on a site the page has a
  `CivicBackLink`.

## Choices

| A question with up to 7 answers | `CivicRadioGroup` with `isPageHeading: true`, alone on its page | `CivicSelect`: it hides them |
| A question that is answered in words | `CivicTextField` with `isPageHeading: true`, as long as its answer by `widthInCharacters:` | a field as wide as the page |
| A date that one knows (a birthday, a date on a letter) | `CivicDateInput`: three boxes | `CivicDatePicker`: it is for a day to be found |
| What is wrong with a field | `errorText:` of its `CivicTextField`, and the same words in the `CivicErrorSummary` on top | `CivicToast`, `CivicDialog` |
| The facts of one record | `CivicSummaryList` in a `CivicSummaryCard` | `CivicTable` |
| Thousands of rows, or cells that people select, copy and type in as in a spreadsheet | `CivicDataGrid` | `CivicTable` with a field in every cell |
| The answers before they are sent | `CivicSummaryList` with a Change at each `CivicSummaryRow` | sending at once |
| That it is done | `CivicConfirmationPanel` on a page of its own | `CivicToast` |
| Help that few need | `CivicDetails` under the answer | `CivicTooltip` |
| What must not be missed (a fine, a last day) | `CivicWarning` in the text | `CivicToast` |
| Something that stays true for now (offline, unpaid) | `CivicNotificationBanner` over the page's heading | `CivicToast` |
| Going to another page | `CivicLink` | `CivicButton.secondary` |
| How something stands (sent, late) | `CivicTag` with a `tone:` | coloured text |

## Rules

Each rule has a way to check it.

1. **One thing to a page.** A page asks one question or says one thing, and its largest words are that question.
   *Check: say what the page is for in one sentence without "and".*
2. **One filled button.** `CivicButton` says what happens next: Continue, Send the application. Another act is
   `CivicButton.secondary`, of the same height, or a `CivicLink`. *Check: at most one filled button can be seen at a time.*
3. **The button always works.** An answer that is missing is told after the press: first in the `CivicErrorSummary` on top,
   then at its field. *Check: no `CivicButton` gets `onPressed: null`.*
4. **An error says what to do.** "Enter your postcode", not "Invalid input", and the same words in both places. No "please",
   no "oops". *Check: read each error alone; one knows what to type.*
5. **Everyday words, whole sentences.** Short ones, no abbreviations, no words of the office. A heading is a question or a
   plain name. *Check: read the page aloud to somebody who doesn't know the service.*
6. **What is underlined goes somewhere.** A link opens a page, a button does something. *Check: no `CivicLink` saves, sends
   or deletes; no underline on other words.*
7. **Check, then send, then a receipt.** Nothing is sent before the reader has seen all answers and could change each. The
   last page gives a number and says what comes next. *Check: walk from the first question to the end.*
8. **Large type, few sizes.** One `context.civicText.headingXL` to a page, `context.civicText.headingM` for a part of it,
   `context.civicText.body` for all else, `context.civicText.bodySmall` for a help text. *Check: no `TextStyle`, no smaller print.*
9. **One narrow column.** Text and questions keep to the reading column of `CivicPageBody` on every screen, with nothing
   beside them. *Check at 1440: the room on the right is empty.*
10. **Its own distances.** `CivicSpacing.s16` between paragraphs, `CivicSpacing.s24` between fields, `CivicSpacing.s32`
    before an act, `CivicSpacing.s48` between sections. *Check: no other number in a `SizedBox`, a `Padding` or the
    `spacing:` of a `Row` or `Column`.*

## Never

- No picture, no icon and no colour that carries no fact.
- No text that stands in an empty field in place of its label.
- No progress in per cent for a form: "Question 1 of 3" is enough.

## Check

- [ ] The ten rules above, each by its own check.

## Theme

CivicTheme.of(context)

## App in the test

## More parts

### Page
- CivicApp: The app itself: theme, dark theme, toasts, page motion.
- CivicScaffold: A page's frame: its top bar and its body.
- CivicPageBody: A page that asks or tells one thing.
- CivicPageRoute: Pushes a page.
- CivicTopBar: The service's name over every page.
- CivicBackLink: The way back, above a page's heading.

### Questions
- CivicErrorSummary: What has to be put right, over the page's heading.
- CivicFieldset: Several controls under one question.
- CivicDateInput: A date in three boxes.
- CivicConfirmationPanel: Says that it is done.

### Text
- CivicPageHeading: A page's name, with a caption over it.
- CivicWarning: What must not be missed.
- CivicInset: A line set apart from the text.
- CivicNotificationBanner: News over a page.

### Over the page
- showCivicDialog: Shows a dialog and gives back its answer.
- CivicContextMenu: Commands on a right click or a long press.
