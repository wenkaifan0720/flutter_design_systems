---
look: ant
topic: screens
description: >-
  Builds, changes and checks Flutter screens with the ant_design_ui package, Ant Design for Flutter: which part to use
  for what, its exact names and parameters, how a back office, a table, a form or a phone page is put together, in light
  and dark, and a checklist to finish with. Use it whenever a Flutter app depends on ant_design_ui or imports
  package:ant_design_ui/ant_design_ui.dart and any screen, form, list, table, settings page, dialog, menu, chart,
  dashboard, navigation or theme is to be made, changed or reviewed.
lists:
  AntColors: theme.colors.textTertiary
  AntTone: theme.colors.primary.base
  AntTextTheme: theme.textTheme.heading4
  AntMetrics: theme.metrics.lg
  AntHue: AntHue.purple
  AntStatus: AntStatus.success
  AntIcons: AntIcon(AntIcons.plusOutlined)
fontLoader: antLoadFonts
systemTypeface: true
---

## Intro

Ant Design is made for tools people work with all day: white cards on a pale grey page, thin lines, small close type,
and one blue for what is chosen and for the one thing to do next. With `device: AntDevice.adaptive(context)` on
`AntApp` a phone gets the parts of Ant Design Mobile, a tablet those of Ant Design in their large size and a computer
those of Ant Design, from the same code. Without it the width decides: under 600 the phone's.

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

## Choices

| The app's 2 to 5 main places | `AntLayout` with an `AntSider` and its `AntMenu`, and an `AntTabBar` for the phone | `AntTabs`, or a menu that a phone hides behind a button |
| The same facts of several records | on a computer `AntTable`, or `AntDataTable` to sort, choose or page; on a phone `AntList(inset: true)` with the main facts in each row | the table on a phone, or rows spaced into columns by hand |
| Thousands of rows, or cells that people select, copy and type in as in a spreadsheet | `AntDataGrid` | `AntDataTable` with a field in every cell |
| Meetings, bookings or shifts, by days and hours | `AntSchedule`, in an `AntCard` on a computer | an `AntCalendar` with a list under it |
| An act on one row of a table | `AntLink` in the last column; more than two behind an `AntDropdown` | a filled `AntButton` in every row |
| Acts on the rows that are chosen | `AntActionBar` | buttons that stand there while nothing is chosen |
| Filters over a table | `AntSearch`, `AntSelect` and `AntDateRangePicker` in one `Wrap` over the table, in its card | a panel of filters beside it |
| An answer that is needed before going on (delete, discard) | `showAntConfirm`, with `danger: true` where something is lost | `showAntModal` built by hand, `showAntMessage` |
| A short task or form that leaves the page in place | `showAntModal` with an `AntModal`: in the middle of a computer, from the foot of a phone | `showAntPopup` on a computer |
| A short look at an item, over the page | `showAntDrawer` with an `AntDrawer` | `showAntModal` |
| Fields of a form | `AntForm`: one size and one gap for all; a control without a `labelText:` stands in an `AntField` in it | a `Column` of fields with gaps of your own |
| A setting with its switch | `AntListItem` with an `AntSwitch` as `extra:`, in an `AntList(inset: true)` or an `AntCard` | `AntSwitch` set beside a text by hand |
| How something stands (paid, late, failed) | `AntTag` with a `status:` and a word | coloured text |
| A figure of the page | `AntStatistic`, several of them beside each other in one `AntCard` | large text of your own |

## Rules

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

- No shadow under a card and no coloured card: the line round it and the grey behind it are enough.
- No filled icons in a menu or a button; they are for signs.
- No capitals for labels, no emoji in place of an icon.

## Check

- [ ] The eight rules above, each by its own check.

## Theme

AntTheme.of(context)

## App in the test

## More parts

### Page
- AntApp: The app itself: theme, dark theme, page motion, messages. AntApp.router takes a router.
- AntHost: Round every page of an app that stands on another app widget.
- AntPageRoute: Pushes a page.
- AntPage: A page in a router's list of pages.
- AntMenu: The app's places in an AntSider, or along the top.
- AntNavBarAction: An icon to press in an AntNavBar.
- showAntConfirm: Asks before something is done that can't be undone; gives true, false or null.
- AntActionBar: What can be done with the rows that are chosen, at the foot of a table.

### Forms
- AntForm: The fields of a form, evenly spaced and of one size.
- AntField: A name and a line of help round a control that has none of its own.
- AntUploadList: The files that were taken, on their way or there.
- AntUploadPictures: The pictures that were taken, in small squares.
- AntHoldToConfirm: A button that has to be held, for a step that should never happen by accident.
- AntColorPanel: All colours, open on the page.

### People and agents
- AntSender: The field where someone writes to a person or an agent.
- AntContextMenu: Commands on a right click or a long press.
