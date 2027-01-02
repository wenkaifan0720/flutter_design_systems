---
name: ant-design-ui-screens
description: >-
  Builds, changes and checks Flutter screens with the ant_design_ui package, Ant Design for Flutter: which part to use for what, its exact names and parameters, how a back office, a table, a form or a phone page is put together, in light and dark, and a checklist to finish with. Use it whenever a Flutter app depends on ant_design_ui or imports package:ant_design_ui/ant_design_ui.dart and any screen, form, list, table, settings page, dialog, menu, chart, dashboard, navigation or theme is to be made, changed or reviewed.
metadata:
  install-from: package
---

# Screens with ant_design_ui

Ant Design is made for tools people work with all day: white cards on a pale grey page, thin lines, small close type,
and one blue for what is chosen and for the one thing to do next. With `device: AntDevice.adaptive(context)` on
`AntApp` a phone gets the parts of Ant Design Mobile, a tablet those of Ant Design in their large size and a computer
those of Ant Design, from the same code. Without it the width decides: under 600 the phone's.

## The order of work

1. **Set up** the app once (below).
2. **List what the screen holds**, region by region, before any code. Find each region's part in
   [references/parts.md](references/parts.md), then read that part's file in `references/parts/`: its constructors, its
   parameters and, for most, code that runs. The names there are this version's. Write no name from memory, and read the
   file of a part you add later too: the list alone does not say how a part is written. The examples there show only
   that. How a page looks is said on this page: its distances, its words, and which button is the main one.
3. **Frame** the page: the app's places, then the page with its title and its one main act.
4. **Fill** it with the parts, at first on a phone, 360 wide. Wire every control to real state. Give each region its
   empty, loading and failed state.
5. **Widen** it to 1440: what stood in one column stands in two, and text and fields keep a readable width.
6. **Check** it with the list at the end. Mend what fails and run the list again, until every line passes.

## Set up

```sh
flutter pub add ant_design_ui
```

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

void main() => runApp(
  const AntApp(
    title: 'Orders',
    debugShowCheckedModeBanner: false,
    home: OrdersPage(),
  ),
);
```

`AntApp` is the whole app: light and dark after the device, the page motion, the messages, the words of every part. Put
no other app widget around it. For another main colour give it two themes: `AntThemeData.light(primary: AntHue.purple.color)`
as `theme:` and `AntThemeData.dark(primary: AntHue.purple.color)` as `darkTheme:`. Any colour will do; its lighter and
darker steps are worked out from it. For pages with very many rows add `density: AntDensity.compact` to both.

The words are in the device's own typeface. Icons are `AntIcon(AntIcons.plusOutlined)`: the outlined ones nearly
everywhere, the filled ones for signs such as done or failed.

## A page

```dart
class OrdersPage extends StatefulWidget {
  const OrdersPage({super.key});

  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage> {
  static const places = [
    ('Orders', AntIcons.shoppingOutlined),
    ('Products', AntIcons.appstoreOutlined),
    ('Customers', AntIcons.teamOutlined),
  ];
  static const orders = [
    ('1042', 'Mira Okafor', '3 items', '€ 128.00'),
    ('1041', 'Jonas Lind', '1 item', '€ 24.50'),
    ('1040', 'Studio Hafen', '12 items', '€ 960.00'),
  ];
  int place = 0;
  final sent = <String>{'1041'};

  Future<void> _send(String order) async {
    final sure = await showAntConfirm(
      context: context,
      title: Text('Send order $order?'),
      content: const Text('The customer gets an e-mail with the tracking code.'),
      okLabel: 'Send',
      cancelLabel: 'Not now',
    );
    if (sure != true || !mounted) return;
    setState(() => sent.add(order));
    showAntMessage(
      context,
      Text('Order $order is sent'),
      type: AntMessageType.success,
    );
  }

  Widget _state(String order) => sent.contains(order)
      ? const AntTag(status: AntStatus.success, child: Text('Sent'))
      : const AntTag(status: AntStatus.warning, child: Text('To send'));

  @override
  Widget build(BuildContext context) {
    final theme = AntTheme.of(context);
    final phone = theme.isMobile;
    final narrow = MediaQuery.sizeOf(context).width < 992;
    Widget column(Widget child) => Align(
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 1200 + 2 * theme.metrics.lg),
        child: child,
      ),
    );
    final figures = [
      const AntStatistic(title: 'Orders today', value: '18'),
      AntStatistic(title: 'To send', value: '${orders.length - sent.length}'),
      const AntStatistic(title: 'Taken today', value: '€ 2,310'),
    ];
    final list = phone
        ? AntList(
            inset: true,
            children: [
              for (final (id, name, items, sum) in orders)
                AntListItem(
                  title: Text(name),
                  description: Text('$id · $items · $sum'),
                  extra: _state(id),
                  onPressed: sent.contains(id) ? null : () => _send(id),
                ),
            ],
          )
        : AntCard(
            title: const Text('Latest orders'),
            extra: AntLink(onPressed: () {}, child: const Text('All orders')),
            child: AntTable(
              semanticLabel: 'Latest orders',
              columns: const [
                AntTableColumn(title: Text('Order')),
                AntTableColumn(title: Text('Customer')),
                AntTableColumn(title: Text('State')),
                AntTableColumn(title: Text('Sum'), numeric: true),
                AntTableColumn(title: Text('Action')),
              ],
              rows: [
                for (final (id, name, _, sum) in orders)
                  [
                    Text(id),
                    Text(name),
                    _state(id),
                    Text(sum),
                    AntLink(
                      onPressed: sent.contains(id) ? null : () => _send(id),
                      child: const Text('Send'),
                    ),
                  ],
              ],
            ),
          );
    return AntLayout(
      sider: AntSider(
        collapsed: narrow,
        header: const SizedBox(
          height: 64,
          child: Center(child: AntIcon(AntIcons.shopOutlined, size: 28)),
        ),
        child: AntMenu<int>(
          collapsed: narrow,
          semanticLabel: 'Places',
          value: place,
          onChanged: (next) => setState(() => place = next),
          items: [
            for (final (i, (name, icon)) in places.indexed)
              AntMenuItem(value: i, label: name, icon: AntIcon(icon)),
          ],
        ),
      ),
      header: ColoredBox(
        color: theme.colors.container,
        child: column(
          AntNavBar(
            title: Text(places[place].$1),
            actions: [
              AntButton(
                type: AntButtonType.primary,
                icon: const AntIcon(AntIcons.plusOutlined),
                onPressed: () {},
                child: const Text('New order'),
              ),
            ],
          ),
        ),
      ),
      navBar: AntNavBar(
        title: Text(places[place].$1),
        actions: [
          AntNavBarAction(
            icon: const AntIcon(AntIcons.plusOutlined),
            semanticLabel: 'New order',
            onPressed: () {},
          ),
        ],
      ),
      tabBar: AntTabBar(
        selectedIndex: place,
        onChanged: (next) => setState(() => place = next),
        items: [
          for (final (name, icon) in places)
            AntTabBarItem(label: name, icon: AntIcon(icon)),
        ],
      ),
      child: SingleChildScrollView(
        child: column(
          Padding(
            padding: phone ? EdgeInsets.zero : EdgeInsets.all(theme.metrics.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: phone ? 0 : theme.metrics.base,
              children: [
                Padding(
                  padding: phone
                      ? const EdgeInsets.fromLTRB(12, 12, 12, 0)
                      : EdgeInsets.zero,
                  child: AntCard(
                    child: Wrap(
                      spacing: theme.metrics.xl,
                      runSpacing: theme.metrics.base,
                      children: figures,
                    ),
                  ),
                ),
                list,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
```

- `AntLayout` is the frame of every page of the app. On a computer it shows `sider:` and `header:`, on a phone `navBar:`
  and `tabBar:`; give it all four, and a page that was pushed only `header:` and `navBar:`. It paints the grey page and
  keeps clear of the clock, the home bar and the keyboard. It does not scroll: its `child` does.
- Where a place has pages of its own to open, `AntLayout.branches` makes the side and the bar from one list of `items:`
  and takes a first page for each place in `branches:`. Each place keeps the pages opened in it, and on a phone each page
  brings its own `AntNavBar`. On a computer a page opened with `AntPageRoute` has "Back" at its head by itself; an
  `AntBreadcrumb` or an `AntNavBar` on the page takes its place.
- Under 992 the side is drawn in to its icons: `collapsed:` on `AntSider` and on `AntMenu`, both from one value.
- The `header:` of `AntLayout` and its `child:` hold to one column at most 1200 wide, so that title, buttons and cards
  keep one edge on a wide window. The header's ground goes on to both sides.
- `AntTheme.of(context).isMobile` says which parts show. Ask it, not the window's width, where the two need different
  content: a table there, a list here.
- On a phone `AntList(inset: true)` brings its own 12 round it, so the scroll view there has no padding and a card
  beside the list gets the same 12.
- The page's main act is a button in the `actions:` of the header's `AntNavBar`, and on a phone an `AntNavBarAction` in
  the bar's. A form's stands under its last field.
- Another page: `Navigator.of(context).push(AntPageRoute<void>(builder: (context) => const OrdersPage()))`. Its
  `AntNavBar` shows the way back by itself.
- A form that belongs to the page opens in `showAntModal` with an `AntForm` in the `AntModal`. A page that is one form
  is an `AntCard` at most 760 wide.

## Which part

| You need | Use | Not |
| --- | --- | --- |
| One of 2 to 5 short values that change what is shown (week, month, year) | `AntSegmented` | `AntTabs`: each tab is a section of its own |
| Two or more sections of one page | `AntTabs` | `AntSegmented` |
| The app's 2 to 5 main places | `AntLayout` with an `AntSider` and its `AntMenu`, and an `AntTabBar` for the phone | `AntTabs`, or a menu that a phone hides behind a button |
| One of a few options in a form, each worth reading | `AntRadioGroup` | `AntSelect`: it hides them |
| One of about 5 to 15 fixed options in a form | `AntSelect` | `AntDropdown`: it runs commands and keeps no value |
| One of many options, or one that is looked up | `AntAutoComplete` | `AntSelect`: too long to scan |
| Several options of a list | `AntCheckboxGroup`, or `AntMultiSelect` when there are many | a column of `AntSwitch` |
| A setting that takes effect at once | `AntSwitch` | `AntCheckbox` |
| A yes or no that is sent with a form | `AntCheckbox` | `AntSwitch` |
| A condition that narrows a list, on or off | `AntCheckableTag` | `AntTabs`, `AntButton` |
| Conditions that people put together, each a field, a comparison and a value | `AntFilterEditor` | a `showAntModal` with a field for every fact |
| Items of one kind, one under the other | `AntListItem` in a `AntList` | a `AntCard` for each item |
| One subject with its own content and acts | `AntCard` | cards inside cards |
| The facts of one record | `AntDescriptions` | `AntTable` |
| The same facts of several records | on a computer `AntTable`, or `AntDataTable` to sort, choose or page; on a phone `AntList(inset: true)` with the main facts in each row | the table on a phone, or rows spaced into columns by hand |
| A figure that changes while it is read | `AntCounter` | a text that jumps |
| A headline figure | `AntStatistic` | large text in a `AntCard` |
| Commands on one thing | `AntDropdown` from its button; `showAntActionSheet` on a phone | `AntSelect`, or a row of buttons on every item |
| An answer that is needed before going on (delete, discard) | `showAntConfirm`, with `danger: true` where something is lost | `showAntModal` built by hand, `showAntMessage` |
| A short task or form that leaves the page in place | `showAntModal` with an `AntModal`: in the middle of a computer, from the foot of a phone | `showAntPopup` on a computer |
| A list and the details of one item, on a desktop | two `Expanded` in a `Row`; the main button is in the details | `showAntDrawer`: it is for a short look at an item |
| A short look at an item, over the page | `showAntDrawer` with an `AntDrawer` | `showAntModal` |
| A few words or one small control beside what they explain | `AntPopover` | `showAntModal` |
| The name of an icon | `AntTooltip` | `AntPopover` |
| "Saved", "Deleted" with an Undo | `showAntMessage` | `showAntModal`; `AntAlert` |
| An answer where the act was made (Copy to Copied) | `AntSwap` in the button | `showAntMessage` |
| Something that stays true for now (offline, unpaid) | `AntAlert` | `showAntMessage`: it is gone in seconds |
| What is wrong with a field | the field's own error text | `showAntMessage`, `showAntModal` |
| Rows that come and go while the list is open | `AntAnimatedRows` | rows that jump |
| A chat, a log or a feed that grows at its end | `AntFollowEnd` round the list | scrolling to the end by hand |
| Words that come in pieces | `AntArrivingText` | a new text at every piece |
| A list with nothing in it yet | `AntEmpty`, with the first act on it | a blank space |
| A search or a filter that finds nothing | `AntEmpty` that names what was looked for, with a button that clears the search | a blank space, a plain text |
| Something this person may not see or change | `AntEmpty` that says who can, with the next step on its button; a single setting stays in view, disabled, with the reason below it | `AntResult` with an error: nothing is broken |
| A list that is loading | `AntSkeleton` in rows as high as the real ones, so that the page doesn't jump | a `AntSpin` on an empty page |
| A region that is loading or has failed | `AntResult`, or `AntSkeleton` in the shape of what comes | `AntSpin` alone |
| How far a task has come | `AntProgress` | `AntMeter` |
| How each of several pieces of work stands (a step, an upload) | `AntWorkMark` in its row or its `AntTimeline` | a `AntSpin` in every row |
| How much of a limit is used | `AntMeter`, `AntGauge` | `AntProgress` |
| Values over time | `AntLineChart`; `AntAreaChart` for a running total | `AntBarChart` with 30 bars |
| Amounts side by side | `AntBarChart` | `AntPieChart` |
| Shares of a whole, up to 6 | `AntPieChart` | more shares than that: `AntBarChart` shows them |
| A trend inside a row or a tile | `AntSparkline` | `AntLineChart` |
| Thousands of rows, or cells that people select, copy and type in as in a spreadsheet | `AntDataGrid` | `AntDataTable` with a field in every cell |
| Meetings, bookings or shifts, by days and hours | `AntSchedule`, in an `AntCard` on a computer | an `AntCalendar` with a list under it |
| An act on one row of a table | `AntLink` in the last column; more than two behind an `AntDropdown` | a filled `AntButton` in every row |
| Acts on the rows that are chosen | `AntActionBar` | buttons that stand there while nothing is chosen |
| Filters over a table | `AntSearch`, `AntSelect` and `AntDateRangePicker` in one `Wrap` over the table, in its card | a panel of filters beside it |
| Fields of a form | `AntForm`: one size and one gap for all; a control without a `labelText:` stands in an `AntField` in it | a `Column` of fields with gaps of your own |
| A setting with its switch | `AntListItem` with an `AntSwitch` as `extra:`, in an `AntList(inset: true)` or an `AntCard` | `AntSwitch` set beside a text by hand |
| How something stands (paid, late, failed) | `AntTag` with a `status:` and a word | coloured text |
| A figure of the page | `AntStatistic`, several of them beside each other in one `AntCard` | large text of your own |

Every part, by group, is in [references/parts.md](references/parts.md). A part missing there is missing in the package:
build it from the parts that exist, in the theme's colours and text styles. Paint one only for a shape that nothing else
shows, such as a tide or the plan of a garden. [references/drawing.md](references/drawing.md) says how, so that it looks
like Ant Design's own. A painting goes by that page, its distances and its fills too: the rules and the searches below are
for all other code.

**What can be pressed and is missing there** you make yourself. `RawButton` is a press area that draws nothing: it works
with a finger, a mouse, the keyboard and a screen reader, and gives your builder its states. `AntSurface` draws the box
that an `AntFace` describes, with its focus ring, and fades to a new one by itself.
[references/parts/a-component-of-your-own.md](references/parts/a-component-of-your-own.md) shows one whole, and what
each of these takes.

## On every screen

- **Width.** On a wide window the content is at most 1200 wide and stands in the middle, a form at most 760.
  Nothing is stretched to fill the room that is left.
- **One line, one height.** A field, a select and a button beside each other have the same size.
- **A dialog** stands in the middle of a computer's window. What rises from the foot is for a phone.
- **A phone's edges.** No word and no control lies under the clock or the home bar, or behind the keyboard: the page's
  bars see to it, and a page without them stands in a `SafeArea`.
- **Languages.** Name the languages the app speaks in `supportedLocales:` of `AntApp`. The parts' own words and the
  direction of reading then follow the device; without it a reader of Arabic gets the page from left to right.
- **Days and numbers** are written by `RawWidgetsLocalizations.of(context)` in the reader's language:
  `formatMediumDate(…)` ("Nov 26, 2026"), `formatNarrowWeekday(…)` and `formatShortWeekday(…)` for the letters over a
  week, `relativeDayLabel(…)` ("Today") and `formatDecimal(…)`. A screen reader gets `formatFullDate(…)`, with the day of
  the week.
- **The hand.** A mouse shows it over everything that can be pressed. The parts do so by themselves, and so does a press
  area of the package. Where you catch a tap yourself, set `SystemMouseCursors.click`.
- **The app's own colours** (a brand's, a project's, a person's) stay as they are given: not tinted, not darkened.

## A text in other words

The parts speak 30 languages. To say one of their texts in other words and keep all others in the reader's language,
extend `DefaultRawWidgetsLocalizations` and give `AppTextsDelegate()` to `localizationsDelegates:` of `AntApp`:

```dart
import 'package:flutter/foundation.dart' show SynchronousFuture;

class AppTexts extends DefaultRawWidgetsLocalizations {
  AppTexts(super.locale) : super.forLocale();

  @override
  String get searchFieldLabel => 'Find';
}

class AppTextsDelegate extends LocalizationsDelegate<RawWidgetsLocalizations> {
  const AppTextsDelegate();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<RawWidgetsLocalizations> load(Locale locale) =>
      SynchronousFuture(AppTexts(locale));

  @override
  bool shouldReload(AppTextsDelegate old) => false;
}
```

## What makes a screen Ant Design

Each rule has a way to check it.

1. **White on grey.** The page is the pale grey of `AntLayout`, and what belongs together stands on one white `AntCard`,
   its name in `title:` and the act on all of it in `extra:`. Only a page's own name may stand on the grey. No card
   stands in a card; inside one, an `AntDivider` parts two things. *Check: every table, form and figure lies on white.*
2. **One blue button.** One `AntButton` of `AntButtonType.primary` to a page, for what the page is for. The others
   keep the plain edge, or are `AntButtonType.text` among tools. An open dialog counts as a page.
   *Check: count the `AntButtonType.primary` that can be seen at a time.*
3. **Blue means chosen or pressable.** `theme.colors.primary` is for the main act, the open place, a chosen row, a link.
   Green, orange and red say how something stands and come only through
   `AntTag(status: …)`, `AntAlert(status: …)` and `AntButton(danger: true)`. The hues of `AntHue`
   are for a tag's kind. *Check: no icon, title or figure is coloured for its looks.*
4. **Small and close.** Words are `theme.textTheme.base`, a page's name `theme.textTheme.heading4`, a part's
   `theme.textTheme.heading5`, a note `theme.textTheme.small` in `theme.colors.textTertiary`.
   *Check: no `theme.textTheme.heading1` or `theme.textTheme.heading2` on a page people work in, and no `TextStyle`.*
5. **Two sets of parts.** A phone gets a bar over the page, places at the foot, rows in place of a table, and cards
   `theme.metrics.sm` from the edge. *Check at 360: no side menu, no table that scrolls sideways.*
6. **Its own distances.** `theme.metrics.lg` round the page and `theme.metrics.base` between cards on a computer,
   `theme.metrics.sm` for both on a phone; `theme.metrics.xs` between buttons. `AntCard` and `AntForm` bring their
   own. *Check: no other number in a `SizedBox`, a `Padding` or the `spacing:` of a `Row` or `Column`.*
7. **Buttons where the eye is.** Under a form they begin at its left edge, the main one first. In an `AntModal` they are
   its `actions:`, the main one last. *Check: no button is centred or as wide as a computer's card.*
8. **It answers.** What went well is a `showAntMessage`, gone by itself; what stays true is an `AntAlert` over the
   content; what is wrong with a field is its `errorText:`, as in `AntInput`. *Check: every act on the page answers in
   one of these ways, and none in two.*

## Never

- No Material and no Cupertino: no import of `material.dart`, `cupertino.dart`, `material_ui` or `cupertino_ui`, so no
  `Scaffold`, `Card`, `ListTile`, `Icons`, `Colors` or `showDialog`. `package:ant_design_ui/ant_design_ui.dart` brings
  Flutter's widgets with it. `DateUtils`, `TimeOfDay` and `showDatePicker` are Material's as well: a day without its
  time is `DateTime(day.year, day.month, day.day)`.
- No class of your own called `Category`, `Visibility`, `Action` or `Page`: Flutter has these names already, and the code
  no longer compiles. `ExpenseCategory` is clear as well.
- No copy by hand of a part that exists: no `GestureDetector` or `Container` made into a button, a chip, a card, a tag or
  a bar. The part brings the keyboard, the screen reader, the states and the touch size; the copy brings none.
- No colour, shadow, gradient, corner, font size or font weight of your own where the theme has one.
- No shadow under a card and no coloured card: the line round it and the grey behind it are enough.
- No filled icons in a menu or a button; they are for signs.
- No capitals for labels, no emoji in place of an icon.

## Check until every line passes

Run these, and look at the pictures the test draws:

```sh
dart format lib test
flutter analyze
grep -rnE "material\.dart|cupertino\.dart|material_ui|cupertino_ui" lib
grep -rnE "Color\(0x|Color\.from|(^|[^A-Za-z])Colors\.|BoxShadow|BackdropFilter|Gradient\(|TextStyle\(|fontSize:|fontWeight:" lib
flutter test test/screens_test.dart
```

`test/screens_test.dart` is [assets/screens_test.dart](assets/screens_test.dart), copied into the app with your screens
listed in it. It draws each one as a phone, 360 wide, and as a computer, 1440 wide, in light and dark, left to right and
right to left, with text at 100 % and 200 %, and fails when something overflows. The pictures are in `build/screens/`:
one of the window and, where the page is longer, one of the whole page (`…_whole.png`). The test also prints two things
to read: the words that are cut short or broken in two, and the controls in the order that Tab reaches them.

- [ ] `flutter analyze` prints "No issues found".
- [ ] Both searches print nothing. (One colour is fine: the brand's, given to the theme. So is what a painting takes from
      [references/drawing.md](references/drawing.md).)
- [ ] The test passes for every screen in each of its states (loading, empty, failed), and for every sheet and dialog of
      your own.
- [ ] Light and dark: every word and every icon can be read.
- [ ] No word is "broken in two" in what the test prints, and "cut short" stands only beside text that can be read whole
      somewhere else. At 200 % no button or field covers another.
- [ ] Right to left: rows, icons and margins are mirrored. No `left:`, `right:`, `centerLeft` or `EdgeInsets.fromLTRB`
      with two different sides; use `EdgeInsetsDirectional`, `AlignmentDirectional` and `PositionedDirectional`.
- [ ] 360 wide: nothing scrolls sideways that shouldn't. 1440 wide: no field, no row and no button runs the whole
      window's width.
- [ ] Keyboard: the test prints every control, in reading order and with a name that says what it does. Enter or Space
      works it, Escape closes what opened.
- [ ] Every icon alone on a button has its name in `semanticLabel`.
- [ ] What you painted yourself: nothing else shows it, and beside a chart of ant_design_ui it looks like one of them.
- [ ] The eight rules above, each by its own check.

Tell the user what you built, which data is made up, and any line of this list that does not pass.
