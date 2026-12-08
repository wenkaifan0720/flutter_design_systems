// A press shows on top of a hover. With the pointer already over a control,
// as it is on a desktop, pressing it changes the face again, toward the ink
// (darker by day, lighter by night): part-way through Ledger's motion and
// once it settles. Every control family is pressed here, in both themes.
//
// In a scroll view, as a page holds its controls, ui_core shows the press
// kPressTimeout after the button goes down (a drag may still claim the
// pointer); the faces are read from there.
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'support/plain_page.dart';

const _shot = ValueKey('control');

Widget _host(Widget child, Brightness brightness) => WidgetsApp(
  color: const Color(0xFF000000),
  pageRouteBuilder: ledgerPages,
  debugShowCheckedModeBanner: false,
  builder: (context, page) =>
      LedgerHost(currency: 'USD', brightness: brightness, child: page!),
  // On the page's paper, in a scroll view.
  home: Builder(
    builder: (context) => SingleChildScrollView(
      child: RepaintBoundary(
        key: _shot,
        child: ColoredBox(
          color: context.ledgerTheme.background,
          child: Padding(
            padding: const EdgeInsets.all(40),
            child: SizedBox(
              width: 420,
              child: Align(alignment: Alignment.topLeft, child: child),
            ),
          ),
        ),
      ),
    ),
  ),
);

Future<Uint8List> _pixels(WidgetTester t) async {
  final box = t.renderObject<RenderRepaintBoundary>(find.byKey(_shot));
  return (await t.runAsync(() async {
    final image = await box.toImage();
    final bytes = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    image.dispose();
    return bytes!.buffer.asUint8List();
  }))!;
}

/// How a held picture of a face differs from its hovered one: the largest
/// change of any channel, how many pixels changed by more than 8 of 255,
/// and how much nearer [ink] those pixels came, summed over their channels.
({int most, int changed, int inked}) _held(
  Uint8List hovered,
  Uint8List held,
  Color ink,
) {
  final to = [
    (ink.r * 255).round(),
    (ink.g * 255).round(),
    (ink.b * 255).round(),
  ];
  var most = 0;
  var changed = 0;
  var inked = 0;
  for (var i = 0; i < hovered.length; i += 4) {
    var px = 0;
    var nearer = 0;
    for (var c = 0; c < 3; c++) {
      final d = (hovered[i + c] - held[i + c]).abs();
      if (d > px) px = d;
      nearer += (hovered[i + c] - to[c]).abs() - (held[i + c] - to[c]).abs();
    }
    if (px > most) most = px;
    if (px > 8) {
      changed++;
      inked += nearer;
    }
  }
  return (most: most, changed: changed, inked: inked);
}

/// A press a reader sees: some marks changed by more than 16 of 255 and
/// more than 40 pixels by more than 8, nearer the ink on the whole.
Matcher get _shows => predicate<({int most, int changed, int inked})>(
  (d) => d.most > 16 && d.changed > 40 && d.inked > 0,
  'a change toward the ink of more than 16 over more than 40 pixels',
);

void main() {
  final controls = <String, (Widget, Finder)>{
    'filled button': (
      LedgerButton.filled(const Text('Continue'), onPressed: () {}),
      find.text('Continue'),
    ),
    'ringed button': (
      LedgerButton(const Text('Add money'), onPressed: () {}),
      find.text('Add money'),
    ),
    'ink button': (
      LedgerButton.ink(const Text('Freeze card'), onPressed: () {}),
      find.text('Freeze card'),
    ),
    'text button': (
      LedgerButton.text(const Text('View all'), onPressed: () {}),
      find.text('View all'),
    ),
    'row': (
      LedgerTransactionRow(
        title: const Text('Blue Fern Café'),
        category: const Text('Dining out'),
        when: const Text('8:12 AM'),
        account: const Text('Everyday Card'),
        amount: -6.75,
        onTap: () {},
      ),
      find.text('Blue Fern Café'),
    ),
    'chip': (LedgerChip(const Text('Paid'), onTap: () {}), find.text('Paid')),
    'check': (
      LedgerCheck(value: false, semanticLabel: 'Pay rent', onChanged: (_) {}),
      find.byType(LedgerCheck),
    ),
    'check, ticked': (
      LedgerCheck(value: true, semanticLabel: 'Pay rent', onChanged: (_) {}),
      find.byType(LedgerCheck),
    ),
    'checkbox': (
      LedgerCheckbox(
        value: false,
        label: const Text('Email me a receipt'),
        onChanged: (_) {},
      ),
      find.text('Email me a receipt'),
    ),
    'checkbox, ticked': (
      LedgerCheckbox(
        value: true,
        label: const Text('Email me a receipt'),
        onChanged: (_) {},
      ),
      find.text('Email me a receipt'),
    ),
    'icon button': (
      LedgerIconButton(
        const Icon(LucideIcons.search),
        semanticLabel: 'Search',
        onPressed: () {},
      ),
      find.byIcon(LucideIcons.search),
    ),
    'ringed icon button': (
      LedgerIconButton.outlined(
        const Icon(LucideIcons.chevronLeft),
        semanticLabel: 'Back',
        onPressed: () {},
      ),
      find.byIcon(LucideIcons.chevronLeft),
    ),
    'bell': (LedgerBell(unread: 1, onPressed: () {}), find.byType(LedgerBell)),
    'back': (
      LedgerBack(label: const Text('Activity'), onPressed: () {}),
      find.byType(LedgerBack),
    ),
    'select': (
      LedgerSelect<String>(
        labelText: 'Currency',
        value: 'USD',
        items: const [
          LedgerSelectItem(value: 'USD', label: 'US dollar'),
          LedgerSelectItem(value: 'EUR', label: 'Euro'),
        ],
        onChanged: (_) {},
      ),
      find.text('US dollar'),
    ),
    'multi-select': (
      LedgerMultiSelect<String>(
        labelText: 'Split with',
        values: const ['Maren'],
        options: const ['Maren', 'Theo', 'Ana'],
        onChanged: (_) {},
      ),
      find.byType(LedgerPressable),
    ),
    'page number': (
      LedgerPagination(page: 2, pageCount: 9, onChanged: (_) {}),
      find.text('3'),
    ),
    'page dots': (
      LedgerPageDots(pageCount: 5, page: 1, onChanged: (_) {}),
      find.byType(LedgerPageDots),
    ),
    'disclosure': (
      const LedgerDisclosure(
        title: Text('Fees'),
        note: Text(r'$2.40'),
        child: Text('Card fee'),
      ),
      find.text('Fees'),
    ),
    'crumb': (
      LedgerBreadcrumb([
        LedgerCrumb('Accounts', onTap: () {}),
        LedgerCrumb('Everyday', onTap: () {}),
        const LedgerCrumb('October'),
      ]),
      find.byType(LedgerPressable),
    ),
    'menu item': (
      LedgerMenu<String>(
        head: const Text('Spent by month'),
        semanticLabel: 'Months',
        onChanged: (_) {},
        items: const [
          LedgerMenuItem(
            value: 'October 2026',
            label: 'October 2026',
            amount: 2486.12,
          ),
        ],
      ),
      find.text('October 2026'),
    ),
    'avatar': (
      LedgerAvatar(initials: 'MH', semanticLabel: 'Profile', onTap: () {}),
      find.byType(LedgerAvatar),
    ),
    'file pick': (
      LedgerFileUpload(
        labelText: 'Receipts',
        note: const Text('Up to 10 MB each'),
        files: const [],
        onPick: () {},
      ),
      find.byType(LedgerFileUpload),
    ),
    'search entry': (
      LedgerSearchEntry(hintText: 'Search entries', onTap: () {}),
      find.text('Search entries'),
    ),
    'note row': (
      LedgerNoteRow(
        icon: const Icon(LucideIcons.receipt),
        title: const Text('Rent is due in 4 days'),
        body: const Text('To Linden Court.'),
        when: const Text('9:00 AM'),
        onTap: () {},
      ),
      find.text('Rent is due in 4 days'),
    ),
    'filter': (
      LedgerFilters(
        semanticLabel: 'Direction',
        options: const ['All', 'Money in', 'Money out'],
        value: 'All',
        onChanged: (_) {},
      ),
      find.text('Money in'),
    ),
    'head': (
      LedgerHead(
        const Text('Upcoming'),
        note: const Text('All bills'),
        onTap: () {},
      ),
      find.byType(LedgerPressable),
    ),
    'split button': (
      LedgerSplitButton(
        const Text('Export'),
        onPressed: () {},
        actions: [LedgerSplitAction(label: 'As CSV', onPressed: () {})],
      ),
      find.text('Export'),
    ),
    'split chevron': (
      LedgerSplitButton(
        const Text('Export'),
        onPressed: () {},
        actions: [LedgerSplitAction(label: 'As CSV', onPressed: () {})],
      ),
      find.byIcon(LucideIcons.chevronDown),
    ),
    'slider': (
      LedgerSlider(
        label: const Text('Budget'),
        value: 500,
        max: 2000,
        onChanged: (_) {},
      ),
      find.byType(LedgerSlider),
    ),
    'side bar item': (
      SizedBox(
        height: 400,
        child: LedgerSideBar(
          items: const [
            LedgerNavItem(Icon(LucideIcons.house), 'Home'),
            LedgerNavItem(Icon(LucideIcons.list), 'Register'),
          ],
          selectedIndex: 0,
          onDestinationSelected: (_) {},
        ),
      ),
      find.text('Register'),
    ),
    'radio': (
      LedgerRadio<String>(
        value: 'system',
        groupValue: 'light',
        label: const Text('As the system is'),
        onChanged: (_) {},
      ),
      find.text('As the system is'),
    ),
    'switch': (
      LedgerToggleRow(
        icon: const Icon(LucideIcons.receipt),
        title: const Text('Bills'),
        value: false,
        onChanged: (_) {},
      ),
      find.text('Bills'),
    ),
    'tab': (
      LedgerTabs(
        tabs: const [Text('Entries'), Text('Notes')],
        counts: const [12, 3],
        selectedIndex: 0,
        onSelected: (_) {},
      ),
      find.textContaining('Notes', findRichText: true),
    ),
    'segment': (
      LedgerToggleGroup<String>(
        options: const ['Day', 'Week', 'Month'],
        selected: const {'Day'},
        semanticLabel: 'Range',
        labelOf: (v) => v,
        onSelectionChanged: (_) {},
      ),
      find.text('Week'),
    ),
    'tab bar tab': (
      LedgerNavBar(
        items: const [
          LedgerNavItem(Icon(LucideIcons.house), 'Home'),
          LedgerNavItem(Icon(LucideIcons.list), 'Register'),
          LedgerNavItem(Icon(LucideIcons.plus), 'New entry'),
          LedgerNavItem(Icon(LucideIcons.chartPie), 'Budgets'),
          LedgerNavItem(Icon(LucideIcons.settings), 'Settings'),
        ],
        selectedIndex: 0,
        onDestinationSelected: (_) {},
      ),
      find.text('Register'),
    ),
    'tab bar disc': (
      LedgerNavBar(
        items: const [
          LedgerNavItem(Icon(LucideIcons.house), 'Home'),
          LedgerNavItem(Icon(LucideIcons.list), 'Register'),
          LedgerNavItem(Icon(LucideIcons.plus), 'New entry'),
          LedgerNavItem(Icon(LucideIcons.chartPie), 'Budgets'),
          LedgerNavItem(Icon(LucideIcons.settings), 'Settings'),
        ],
        selectedIndex: 0,
        onDestinationSelected: (_) {},
      ),
      find.byIcon(LucideIcons.plus),
    ),
  };

  for (final brightness in Brightness.values) {
    for (final MapEntry(key: name, value: (control, at)) in controls.entries) {
      testWidgets('$name, ${brightness.name}: a press shows over the hover', (
        t,
      ) async {
        t.view.physicalSize = const Size(600, 900);
        t.view.devicePixelRatio = 1;
        addTearDown(t.view.reset);
        await t.pumpWidget(_host(control, brightness));
        await t.pumpAndSettle();
        final ink = t.element(find.byKey(_shot)).ledgerTheme.textPrimary;
        final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(location: Offset.zero);
        addTearDown(mouse.removePointer);
        final spot = t.getCenter(at.first);
        await mouse.moveTo(spot);
        await t.pumpAndSettle();
        final hovered = await _pixels(t);

        await mouse.down(spot);
        await t.pump(kPressTimeout);
        // Half-way through the motion.
        await t.pump(LedgerMotion.standard.fastDuration ~/ 2);
        final early = _held(hovered, await _pixels(t), ink);
        expect(early, _shows, reason: 'half-way: $early');
        await t.pumpAndSettle();
        final settled = _held(hovered, await _pixels(t), ink);
        expect(settled, _shows, reason: 'settled: $settled');

        await mouse.up();
        await t.pumpAndSettle();
      });
    }
  }
}
