// Every example in the package's docs, compiled here (an example that stops compiling fails analysis) and run where
// it is a widget (testDocExamples, ui_core's template in doc_examples.dart). Generated from lib's examples; the names the examples assume are in doc_example_stubs.dart.
// ignore_for_file: prefer_const_constructors, unnecessary_lambdas, avoid_redundant_argument_values, unused_local_variable, unused_element
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_parts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'doc_example_stubs.dart';
import 'doc_examples.dart';

void main() {
  testDocExamples(
    self: 'test/doc_examples_test.dart',
    skip: const {'ledger_parts.dart'},
    wrap: (child) => MaterialApp(
      debugShowCheckedModeBanner: false,
      // Motion reduced: a loader that runs until its work lands stands still, so each example settles.
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: true),
        child: LedgerHost(
          currency: 'USD',
          brightness: Brightness.light,
          child: child!,
        ),
      ),
      home: Scaffold(body: child),
    ),
    examples: {
      'LedgerKeyEntry': (context) =>
          LedgerKeyEntry(LedgerKeySwatch.pace, 'Budget pace'),
      'LedgerChartKey': (context) => LedgerChartKey(
        entries: const [
          LedgerKeyEntry(LedgerKeySwatch.line, 'Spent, cumulative'),
          LedgerKeyEntry(LedgerKeySwatch.pace, 'Budget pace'),
        ],
      ),
      'LedgerTheme': (context) => LedgerTheme(
        data: LedgerThemeData.light().copyWith(density: RawDensity.compact),
        child: page,
      ),
      'Text': (context) =>
          Text(LedgerFormat.money(context, -1326.44), style: t.amount),
      'Text 2': (context) => Text(
        'The Wren Card balance of ${LedgerFormat.unbroken(LedgerFormat.money(context, -1326.44))} is netted out.',
      ),
      'Text 3': (context) =>
          Text('${LedgerFormat.isolated('+3.86%')} since September'),
      'LedgerInventoryGallery': (context) =>
          LedgerInventoryGallery(inventory: ledgerInventory),
      'LedgerInventoryGallery 2': (context) => const LedgerInventoryGallery(),
      'PageTransitionsTheme': (context) => const PageTransitionsTheme(
        builders: {TargetPlatform.android: LedgerPageTransitions()},
      ),
      'ThemeData': (context) => ThemeData(
        pageTransitionsTheme: const PageTransitionsTheme(
          builders: ledgerPageTransitions,
        ),
      ),
      'LedgerButton': (context) => LedgerButton(
        Text('Export'),
        onPressed: export,
        style: LedgerStyle(
          shape: const WidgetStatePropertyAll(StadiumBorder()),
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: 24),
          ),
        ),
      ),
      'LedgerTheme 2': (context) =>
          LedgerTheme(data: LedgerThemeData.light(), child: page),
      'LedgerThemeData.from': (context) => LedgerThemeData.from(
        paper: const Color(0xFFF4F1EA),
        ink: const Color(0xFF1B2433),
        accent: const Color(0xFF2B4C9B),
        brightness: Brightness.dark,
      ),
      'AnimatedLedgerTheme': (context) => AnimatedLedgerTheme(
        data: night ? LedgerThemeData.dark() : LedgerThemeData.light(),
        child: page,
      ),
      'LedgerNavItem': (context) => LedgerNavItem(
        const Icon(LucideIcons.chartPie),
        'Spending',
        key: ValueKey('open-spending'),
      ),
      'LedgerNavItem.act': (context) => LedgerNavItem.act(
        const Icon(LucideIcons.arrowRightLeft),
        'Move',
        actLabel: 'Move money',
      ),
      'LedgerNavBar': (context) => LedgerNavBar(
        items: tabs,
        selectedIndex: 0,
        onDestinationSelected: select,
      ),
      'LedgerAppShell': (context) => LedgerAppShell(
        destinations: tabs,
        selectedIndex: tab,
        onDestinationSelected: (i) => setState(() => tab = i),
        brand: Text('Quill'),
        body: pages[tab],
      ),
      'LedgerAppShell.branches': (context) => LedgerAppShell.branches(
        destinations: const [
          LedgerNavItem(Icon(LucideIcons.house), 'Home'),
          LedgerNavItem(Icon(LucideIcons.list), 'Activity'),
        ],
        selectedIndex: index,
        onDestinationSelected: (i) => setState(() => index = i),
        brand: Text('Quill'),
        branches: [
          (context) => const HomePage(),
          (context) => const ActivityPage(),
        ],
      ),
      'LedgerShellAction': (context) => LedgerShellAction(
        icon: const Icon(LucideIcons.plus),
        label: 'Add an entry',
        onPressed: (context) => Navigator.of(context).push(entryRoute()),
      ),
      'MaterialApp': (context) => MaterialApp(
        builder: (context, child) =>
            LedgerHost(currency: 'EUR', brightness: appearance, child: child!),
        home: const HomePage(),
      ),
      'LedgerApp': (context) =>
          const LedgerApp(currency: 'EUR', title: 'Quill', home: HomePage()),
      'LedgerApp.router': (context) => LedgerApp.router(
        currency: 'EUR',
        title: 'Quill',
        routerConfig: router,
      ),
      'LedgerPaletteSwatch 2': (context) =>
          LedgerPaletteSwatch(LedgerThemeData.defaultPalette),
      'ScrollConfiguration': (context) => ScrollConfiguration(
        behavior: LedgerScrollBehavior(context.ledgerTheme.textFaint),
        child: page,
      ),
      'LedgerPaletteSwatch': (context) => RadioGroup<String>(
        groupValue: paletteId,
        onChanged: (id) => savePalette(id!),
        child: Column(
          children: [
            for (final palette in palettes)
              LedgerRadio<String>(
                value: palette.id,
                label: Text(palette.label),
                leading: LedgerPaletteSwatch(palette),
              ),
          ],
        ),
      ),
      'LedgerHost.density': (context) => LedgerHost(
        currency: 'EUR',
        density: LedgerDensity.compact,
        child: app,
      ),
      'LedgerHost.currencyOf': (context) =>
          Text(LedgerHost.currencyOf(context)),
      'LedgerLocalizations': (context) => MaterialApp(
        localizationsDelegates: [
          LedgerLocalizations.delegateOf(
            germanWords,
            isSupported: (l) => l.languageCode == 'de',
          ),
          RawWidgetsLocalizations.delegate,
        ],
        home: const HomePage(),
      ),
      'LedgerPreview': (context) => LedgerPreview(
        currency: 'EUR',
        presentation: LedgerPresentation.pushed,
        child: const AccountPage(),
      ),
      'LedgerScreen': (context) => LedgerScreen(
        topBar: const LedgerTopBar(
          title: Text('Goals'),
          meta: Text('Wednesday, October 28'),
        ),
        body: goals,
      ),
      'LedgerScreen.form': (context) => LedgerScreen.form(
        topBar: const LedgerTopBar(title: Text('New entry')),
        footer: save,
        body: form,
      ),
      'LedgerSheetHead': (context) => LedgerSheetHead(
        title: Text('Category'),
        close: LedgerIconButton.outlined(
          const Icon(LucideIcons.x),
          semanticLabel: 'Close',
          size: LedgerIconButtonSize.small,
          onPressed: () {},
        ),
      ),
      'LedgerSheetShell': (context) => LedgerSheetShell(
        title: Text('Add money'),
        foot: [LedgerButton.filled(Text('Confirm'), onPressed: add)],
        children: [amount, from],
      ),
      'LedgerSideBar': (context) => LedgerSideBar(
        items: tabs,
        selectedIndex: 0,
        onDestinationSelected: select,
        brand: Text('Wren'),
      ),
      'LedgerSideBar 2': (context) => LedgerSideBar(
        items: tabs,
        selectedIndex: 0,
        onDestinationSelected: select,
        extended: false,
      ),
      'LedgerLoadingState': (context) =>
          LedgerLoadingState(message: Text('Loading activity')),
      'LedgerErrorState': (context) => LedgerErrorState(
        title: Text('Activity didn’t load'),
        message: Text('Check your connection and try again.'),
        onRetryPressed: reload,
      ),
      'LedgerEmptyState': (context) => LedgerEmptyState(
        title: Text('Nothing for'),
        titleItalic: Text('“sushi”'),
        body: Text('Clear the filters to search all of it.'),
        seal: const LedgerSeal(
          kicker: Text('Search'),
          value: Text('No\nentries'),
          foot: Text('October'),
          tone: LedgerSealTone.plain,
        ),
        actionLabel: Text('Clear filters'),
        actionIcon: const Icon(LucideIcons.x),
        onActionPressed: clear,
      ),
      'LedgerToastCard': (context) => LedgerToastCard(
        Text('Moved to Groceries'),
        actionLabel: Text('Undo'),
        onActionPressed: undo,
      ),
      'LedgerAccount': (context) => LedgerAccount(
        name: 'Maren Holt',
        initials: 'MH',
        meta: 'Since Mar 2023',
        unread: 2,
        onProfilePressed: (context) => open('/profile'),
      ),
      'LedgerAccountScope': (context) =>
          LedgerAccountScope(account: account, child: child),
      'LedgerAccountMarks': (context) => LedgerAccountMarks(account: account),
      'LedgerBack': (context) => LedgerBack(
        label: Text('Activity'),
        onPressed: () => Navigator.of(context).maybePop(),
      ),
      'LedgerBack.close': (context) =>
          LedgerBack.close(onPressed: () => Navigator.of(context).maybePop()),
      'LedgerTopBar': (context) => LedgerTopBar(
        title: Text('Good evening,'),
        titleItalic: Text('Maren'),
        meta: Text('Wednesday, October 28 · 7:40 PM'),
      ),
      'LedgerMemo': (context) => LedgerMemo(
        text: Text('Dining out is\n'),
        over: Text('\$36.40 over'),
        textAfter: Text('\nbudget.'),
        seal: const LedgerSeal(
          kicker: Text('Dining'),
          value: Text('Over'),
          foot: Text('+\$36.40'),
          tone: LedgerSealTone.over,
        ),
        leading: const LedgerMonogram(
          'Blue Fern Café',
          size: LedgerMonogramSize.dense,
        ),
        note: Text('13 visits to Blue Fern Café\ncame to '),
        noteAmount: Text('\$84.25'),
        noteAfter: Text('.'),
        onTap: () {},
      ),
      'LedgerMemoSlip': (context) => LedgerMemoSlip(
        label: Text('On track'),
        note: Text('Flights in March, the rest by May.'),
        actions: [
          LedgerButton(
            Text('Add money'),
            icon: const Icon(LucideIcons.plus),
            onPressed: () {},
          ),
        ],
      ),
      'LedgerDialogLead': (context) => LedgerDialogLead(
        Text(
          'Freezing stops the card, not the account.\nUnfreeze it any time.',
        ),
      ),
      'LedgerDoneHead': (context) => LedgerDoneHead(
        meta: Text('Transfer sent · 9:41 AM'),
        title: Text('\$500.00 is on its way to'),
        emphasis: Text('Savings'),
      ),
      'LedgerBeforeRow': (context) => LedgerBeforeRow(
        title: Text('Saved before Jun 1'),
        value: const LedgerAmount(
          790,
          tone: LedgerTone.moneyIn,
          showSign: true,
        ),
        subtitle: Text('3 contributions'),
      ),
      'LedgerDisclosure': (context) => LedgerDisclosure(
        title: Text('Fees'),
        note: Text(r'$2.40'),
        child: Text('Card fee'),
      ),
      'LedgerTabs': (context) => LedgerTabs(
        tabs: const [Text('Overview'), Text('Entries'), Text('Notes')],
        counts: const [null, 12, 3],
        selectedIndex: tab,
        onSelected: (i) => setState(() => tab = i),
      ),
      'LedgerSplitButton': (context) => LedgerSplitButton(
        Text('Export'),
        onPressed: () {},
        actions: [
          LedgerSplitAction(label: 'As CSV', onPressed: () {}),
          LedgerSplitAction(label: 'As PDF', onPressed: () {}),
        ],
      ),
      'LedgerKbd': (context) =>
          LedgerKbd(const ['⌘', 'K'], semanticLabel: 'Command K'),
      'LedgerKbd 2': (context) => LedgerKbd.shortcut(
        const SingleActivator(LogicalKeyboardKey.keyK, meta: true),
      ),
      'LedgerPagination': (context) =>
          LedgerPagination(page: 2, pageCount: 9, onChanged: (p) {}),
      'LedgerTooltip': (context) => LedgerTooltip(
        message: 'Export as CSV',
        child: LedgerIconButton(
          const Icon(LucideIcons.download),
          semanticLabel: 'Export',
          onPressed: () {},
        ),
      ),
      'LedgerReorderableList': (context) => LedgerReorderableList<String>(
        items: names,
        labelOf: (n) => n,
        onReorder: (from, to) =>
            setState(() => names.insert(to, names.removeAt(from))),
        itemBuilder: (context, n) => Text(n),
      ),
      'LedgerDateRangePicker': (context) => LedgerDateRangePicker(
        firstDate: DateTime(2026),
        lastDate: DateTime(2027),
        value: LedgerDateRange(DateTime(2026, 10, 12), DateTime(2026, 10, 19)),
        onChanged: (r) {},
      ),
      'LedgerProgressBar': (context) =>
          LedgerProgressBar(value: .6, label: Text('Uploading the statement')),
      'LedgerProgressRing': (context) => LedgerProgressRing(
        value: .4,
        label: Text('Saving the budget'),
        showValue: true,
      ),
      'LedgerSkeleton': (context) => LedgerSkeleton(lines: 2, avatar: true),
      'LedgerGlyph': (context) => LedgerGlyph(const Icon(LucideIcons.wallet)),
      'LedgerGlyph 2': (context) => LedgerGlyph(
        const Icon(LucideIcons.arrowRightLeft),
        tone: LedgerGlyphTone.move,
        size: LedgerGlyphSize.dense,
      ),
      'LedgerMonogram': (context) => LedgerMonogram('Blue Fern Café'),
      'LedgerMonogram 2': (context) =>
          LedgerMonogram('Northwind Studio', tone: LedgerMonogramTone.moneyIn),
      'LedgerMonogram 3': (context) => LedgerMonogram(
        'Maren Holt',
        tone: LedgerMonogramTone.inked,
        size: LedgerMonogramSize.member,
      ),
      'LedgerDashedFrame': (context) => LedgerDashedFrame(
        padding: const EdgeInsets.all(18),
        child: Text('New goal'),
      ),
      'LedgerDateTab': (context) => LedgerDateTab(DateTime(2026, 11, 1)),
      'LedgerPill': (context) => LedgerPill(Text('+3.86%')),
      'LedgerPill 2': (context) => LedgerPill(
        Text('Behind'),
        tone: LedgerSealTone.plain,
        size: LedgerPillSize.small,
      ),
      'LedgerTag': (context) => LedgerTag(Text('Pending')),
      'LedgerAvatarStack': (context) => LedgerAvatarStack(
        names: const ['Maren Holt', 'Jonas Ahn', 'Priya Rao', 'Lee Wong'],
        total: 9,
      ),
      'LedgerRangeSlider': (context) => LedgerRangeSlider(
        label: Text('Amount'),
        values: const LedgerRangeValues(20, 180),
        max: 500,
        format: (v) => '\$${v.round()}',
        onChanged: (v) {},
      ),
      'LedgerMenuItem': (context) =>
          LedgerMenuItem(value: 10, label: 'October 2026', amount: 2486.12),
      'LedgerMenuItem 2': (context) => LedgerMenuItem(
        value: 10,
        label: 'October 2026',
        key: const ValueKey('keep-month'),
      ),
      'LedgerMenu': (context) => LedgerMenu<int>(
        head: Text('Spent by month'),
        semanticLabel: 'Months',
        value: 10,
        onChanged: (month) {},
        items: const [
          LedgerMenuItem(value: 10, label: 'October 2026', amount: 2486.12),
          LedgerMenuItem(value: 9, label: 'September 2026', amount: 2310.4),
        ],
      ),
      'LedgerSuggestion': (context) => LedgerSuggestion(
        amount: 275,
        text: Text('Your September and October average, rounded to \$5.'),
        onTap: () {},
      ),
      'LedgerOption': (context) => LedgerOption(
        icon: const Icon(LucideIcons.utensils),
        label: Text('Dining out'),
        selected: true,
        onTap: () {},
      ),
      'LedgerIconChoice': (context) =>
          LedgerIconChoice(LucideIcons.plane, 'plane'),
      'LedgerIconPicker': (context) => LedgerIconPicker(
        choices: const [
          LedgerIconChoice(LucideIcons.plane, 'plane'),
          LedgerIconChoice(LucideIcons.shield, 'shield'),
        ],
        value: LucideIcons.plane,
        onChanged: (glyph) {},
      ),
      'LedgerWay': (context) => LedgerWay(
        icon: const Icon(LucideIcons.arrowRightLeft),
        title: 'Transfer',
        text: 'Between your accounts',
        onTap: () {},
      ),
      'LedgerWays': (context) => LedgerWays(
        ways: const [
          LedgerWay(
            icon: Icon(LucideIcons.arrowRightLeft),
            title: 'Transfer',
            text: 'Between your accounts',
          ),
        ],
      ),
      'LedgerAllocationRow': (context) => LedgerAllocationRow(
        tone: LedgerStackTone.ink,
        name: Text('Stocks'),
        amount: 39432.60,
        share: Text('80.6%'),
      ),
      'LedgerButtonRow': (context) => LedgerButtonRow(
        children: [
          LedgerButton.filled(
            Text('Back to Home'),
            icon: const Icon(LucideIcons.house),
            expand: true,
            onPressed: () {},
          ),
          LedgerButton(
            Text('View transfer'),
            icon: const Icon(LucideIcons.receipt),
            expand: true,
            onPressed: () {},
          ),
        ],
      ),
      'LedgerComposer': (context) => LedgerComposer(
        controller: reply,
        hintText: 'Write a reply',
        onAttachPressed: pick,
        onSubmitted: () => send(reply.text),
      ),
      'LedgerBrandMark': (context) => LedgerBrandMark(),
      'LedgerWordmark': (context) => LedgerWordmark(Text('Wren')),
      'LedgerWordmark 2': (context) =>
          LedgerWordmark(Text('Wren'), size: LedgerWordmarkSize.large),
      'LedgerChip': (context) => LedgerChip(
        Text('Groceries'),
        count: 12,
        selected: filter == 'Groceries',
        onTap: () => pick('Groceries'),
      ),
      'LedgerChipRow': (context) => LedgerChipRow(
        semanticLabel: 'Categories',
        children: [
          for (final c in categories)
            LedgerChip(
              Text(c.name),
              count: c.count,
              selected: picked.contains(c),
              onTap: () => toggle(c),
            ),
        ],
      ),
      'LedgerSideSheet': (context) => LedgerSideSheet(
        title: Text('Filters'),
        onClose: () {},
        child: Text('Money in'),
      ),
      'LedgerTextArea': (context) => LedgerTextArea(
        labelText: 'Memo',
        hintText: 'What it was for',
        maxLength: 280,
      ),
      'LedgerMultiSelect': (context) => LedgerMultiSelect<String>(
        labelText: 'Split with',
        values: const ['Maren'],
        options: const ['Maren', 'Theo', 'Ana'],
        onChanged: (v) {},
      ),
      'LedgerCheckbox': (context) => LedgerCheckbox(
        value: true,
        label: Text('Email me a receipt'),
        onChanged: (v) {},
      ),
      'LedgerRadio': (context) => LedgerRadio<String>(
        value: 'monthly',
        groupValue: plan,
        label: Text('Monthly'),
        onChanged: (v) {},
      ),
      'LedgerGridLine': (context) => LedgerGridLine(2000, '\$2k'),
      'LedgerChartMark': (context) => LedgerChartMark(23, 'Pay +\$3,412.50'),
      'LedgerChartNote': (context) => LedgerChartNote(
        0,
        '**Rent**\n\$1,150.00 · Nov 1',
        lift: 40,
        deskLift: 46,
        deskText: '**Rent** \$1,150.00 · Nov 1',
      ),
      'LedgerNetWorthChart': (context) => LedgerNetWorthChart(
        values: const [61.4, 62.9, 78.18],
        low: 56,
        high: 82,
        grid: const [LedgerGridLine(80, '80k')],
        endLabel: Text('Oct 78.18k'),
      ),
      'LedgerCumulativeChart': (context) => LedgerCumulativeChart(
        cumulative: spent,
        budget: 2700,
        days: 31,
        high: 3000,
        grid: grid,
        budgetLabel: Text('Budget \$2,700'),
        month: DateTime(2026, 10),
      ),
      'LedgerDayBars': (context) => LedgerDayBars(
        values: daily,
        days: 31,
        cap: 190,
        grid: grid,
        month: DateTime(2026, 10),
      ),
      'LedgerMonthLine': (context) => LedgerMonthLine(
        values: balance,
        start: 2479.82,
        days: 31,
        low: 0,
        high: 7400,
        grid: grid,
        endLabel: Text('\$6,248.30'),
        month: DateTime(2026, 10),
      ),
      'LedgerChartBracket': (context) =>
          LedgerChartBracket(2, 11, '2026 to date **\$667.75**'),
      'LedgerMonthBars': (context) => LedgerMonthBars(
        values: interest,
        bracket: const LedgerChartBracket(2, 11, '2026 to date **\$667.75**'),
        marks: const [LedgerChartMark(11, '+\$73.42')],
      ),
      'LedgerStepTotal': (context) => LedgerStepTotal(
        steps: const [(1, 1150), (3, 35)],
        days: 30,
        high: 3000,
        grid: grid,
        month: DateTime(2026, 11),
      ),
      'LedgerGoalChart': (context) => LedgerGoalChart(
        history: saved,
        months: 19,
        target: 4000,
        low: 0,
        high: 4400,
        grid: grid,
        targetLabel: Text('Target \$4,000'),
      ),
      'LedgerSlider': (context) => LedgerSlider(
        label: Text('Monthly budget'),
        value: budget,
        min: 100,
        max: 2000,
        divisions: 19,
        format: (v) => '\$${v.round()}',
        onChanged: (v) => setState(() => budget = v),
      ),
      'LedgerActionSheet': (context) => LedgerActionSheet<String>(
        acts: const [LedgerSheetAct('Download', value: 'download')],
        onSelected: (v) {},
      ),
      'LedgerActionBar': (context) => LedgerActionBar(
        summary: Text('\$1,240.00'),
        detail: Text('Due Nov 1'),
        label: Text('Pay now'),
        onTap: pay,
      ),
      'LedgerSeal': (context) => LedgerSeal(
        kicker: Text('Search'),
        value: Text('No\nentries'),
        foot: Text('October'),
        tone: LedgerSealTone.plain,
      ),
      'LedgerCarousel': (context) => LedgerCarousel(
        semanticLabel: 'Highlights',
        itemCount: 3,
        itemBuilder: (context, i) => Text('Slide $i'),
      ),
      'LedgerCarousel.controller': (context) => LedgerCarousel(
        controller: pager,
        semanticLabel: 'Photos',
        itemCount: 3,
        itemBuilder: (context, index) => Text('Photo $index'),
      ),
      'LedgerPullToRefresh': (context) => LedgerPullToRefresh(
        onRefresh: () async => fetch(),
        child: ListView(children: rows),
      ),
      'LedgerCombobox': (context) => LedgerCombobox<String>(
        labelText: 'Payee',
        options: const ['Blue Fern Café', 'Corner Market'],
        onSelected: (v) {},
      ),
      'LedgerToggleGroup': (context) => LedgerToggleGroup<String>(
        semanticLabel: 'Show',
        options: const ['day', 'week', 'month'],
        labelOf: (v) => v,
        selected: const {'week'},
        onSelectionChanged: (next) {},
      ),
      'LedgerNoteRow': (context) => LedgerNoteRow(
        icon: const Icon(LucideIcons.receipt),
        title: Text('Rent is due in 4 days'),
        body: Text('\$1,150.00 to Linden Court Apartments on Nov 1.'),
        when: Text('9:00 AM'),
        unread: true,
        onTap: () {},
      ),
      'LedgerEffect': (context) => LedgerEffect(
        icon: const Icon(LucideIcons.ban),
        title: Text('Declined'),
        text: Text('New purchases and cash withdrawals.'),
        blocking: true,
      ),
      'LedgerEffects': (context) => LedgerEffects(
        children: [
          LedgerEffect(
            icon: const Icon(LucideIcons.ban),
            title: Text('Declined'),
            text: Text('New purchases and cash withdrawals.'),
            blocking: true,
          ),
          LedgerEffect(
            icon: const Icon(LucideIcons.check),
            title: Text('Still goes through'),
            text: Text('Autopay on Nov 12, refunds and payments.'),
          ),
        ],
      ),
      'LedgerPieChart': (context) => LedgerPieChart(
        label: Text('October by category'),
        format: (v) => LedgerFormat.money(context, v),
        shares: const [
          LedgerShare('Rent', 1150),
          LedgerShare('Groceries', 486),
        ],
      ),
      'LedgerSparkline': (context) => LedgerSparkline(
        label: 'Balance, 30 days',
        values: const [4.2, 4.6, 4.1, 5.0, 6.2],
      ),
      'LedgerPopover': (context) => LedgerPopover(
        semanticLabel: 'How this is worked out',
        title: Text('Safe to spend'),
        anchor: (context, a) =>
            LedgerButton.text(Text('How?'), onPressed: a.toggle),
        child: Text('Your balance less bills due before payday.'),
      ),
      'LedgerInputGroup': (context) => LedgerInputGroup(
        labelText: 'Shop address',
        before: Text('https://'),
        after: Text('.ledger.app'),
        hintText: 'your-shop',
      ),
      'LedgerRegister': (context) => LedgerRegister(
        heads: const ['Time', 'Merchant', 'Category', 'Account', 'Amount'],
        children: [
          for (final d in days)
            LedgerDayGroup(Text(d.label), net: d.net, rows: d.rows),
        ],
      ),
      'LedgerDayGroup': (context) => LedgerDayGroup(
        Text('Today'),
        note: Text('Wed, Oct 28'),
        net: -9.65,
        rows: [
          LedgerTransactionRow(
            title: Text('Blue Fern Café'),
            category: Text('Dining out'),
            when: Text('8:12 AM'),
            account: Text('Checking'),
            amount: -9.65,
          ),
        ],
      ),
      'LedgerTransactionRow': (context) => LedgerTransactionRow(
        title: Text('Blue Fern Café'),
        category: Text('Dining out'),
        when: Text('8:12 AM'),
        account: Text('Wren Card'),
        amount: -6.75,
        pending: true,
        onTap: () {},
      ),
      'LedgerSlip': (context) => LedgerSlip(child: memo),
      'LedgerSlip 2': (context) => LedgerSlip(
        child: Column(
          children: [
            const LedgerSlipBand(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  const LedgerSlipHead(
                    Text('Wren · New goal'),
                    Text('Savings'),
                  ),
                  ...fields,
                ],
              ),
            ),
          ],
        ),
      ),
      'LedgerStub': (context) => LedgerStub(),
      'LedgerSlipHead': (context) =>
          LedgerSlipHead(Text('Wren · New goal'), Text('Savings')),
      'LedgerReceipt': (context) => LedgerReceipt(
        kind: Text('Wren · Transaction'),
        number: Text('No. T280812BLUE'),
        leading: const LedgerMonogram(
          'Blue Fern Café',
          size: LedgerMonogramSize.record,
        ),
        name: Text('Blue Fern Café'),
        subtitle: Text('Dining out · Wren Card ··7730'),
        figure: const LedgerFigure(-6.75),
        seal: const LedgerSeal(
          kicker: Text('Wren Card'),
          value: Text('Pending'),
          foot: Text('Oct 28'),
          tone: LedgerSealTone.plain,
        ),
        details: const [LedgerKeyValue(Text('Status'), Text('Pending'))],
      ),
      'LedgerSwipeAction': (context) => LedgerSwipeAction(
        'Delete',
        icon: const Icon(LucideIcons.trash2),
        tone: LedgerSwipeTone.destructive,
        onPressed: delete,
      ),
      'LedgerSwipeActions': (context) => LedgerSwipeActions(
        trailing: [
          LedgerSwipeAction(
            'Delete',
            icon: const Icon(LucideIcons.trash2),
            tone: LedgerSwipeTone.destructive,
            onPressed: delete,
          ),
        ],
        child: row,
      ),
      'LedgerButton.filled': (context) => LedgerButton.filled(
        Text('Move money'),
        icon: const Icon(LucideIcons.arrowRightLeft),
        onPressed: () {},
      ),
      'LedgerButton 2': (context) => LedgerButton(
        Text('Add money'),
        size: LedgerButtonSize.medium,
        icon: const Icon(LucideIcons.plus),
        onPressed: () {},
      ),
      'LedgerButton.ink': (context) =>
          LedgerButton.ink(Text('Freeze card'), onPressed: () {}),
      'LedgerButton.text': (context) =>
          LedgerButton.text(Text('View all'), onPressed: () {}),
      'LedgerDatePicker': (context) => LedgerDatePicker(
        labelText: 'Due',
        value: due,
        mode: LedgerDatePickerMode.dateAndTime,
        onChanged: setDue,
      ),
      'LedgerDatePicker 2': (context) => LedgerDatePicker(
        labelText: 'Date started',
        value: started,
        onChanged: (d) => setState(() => started = d),
        onClear: () => setState(() => started = null),
      ),
      'LedgerScrollArea': (context) => LedgerScrollArea(
        controller: scroll,
        semanticLabel: 'Terms',
        child: SingleChildScrollView(
          controller: scroll,
          child: const Text('Terms'),
        ),
      ),
      'LedgerStepProgress': (context) => LedgerStepProgress(
        steps: const [Text('Payee'), Text('Amount'), Text('Review')],
        currentStep: 1,
      ),
      'LedgerPageDots': (context) =>
          LedgerPageDots(pageCount: 5, page: 1, onChanged: (i) {}),
      'LedgerFigure': (context) =>
          LedgerFigure(78182.56, size: LedgerFigureSize.hero),
      'LedgerFigure 2': (context) => LedgerFigure(
        3412.50,
        tone: LedgerTone.moneyIn,
        showSign: true,
        size: LedgerFigureSize.receipt,
      ),
      'LedgerAmount': (context) => LedgerAmount(-84.25),
      'LedgerAmount 2': (context) =>
          LedgerAmount(3412.50, tone: LedgerTone.moneyIn, showSign: true),
      'LedgerStatementTotal': (context) =>
          LedgerStatementTotal(title: Text('Net worth'), amount: 78182.56),
      'LedgerLeaderLine': (context) => LedgerLeaderLine(
        start: Text('Checking', style: t.rowTitle),
        end: LedgerAmount(6248.30),
      ),
      'LedgerDivider': (context) => LedgerDivider(label: Text('Earlier')),
      'LedgerFileUpload': (context) => LedgerFileUpload(
        labelText: 'Receipts',
        note: Text('Up to 10 MB each'),
        files: const [LedgerFile('Blue Fern.jpg', bytes: 182000)],
        onPick: () {},
        onRemove: (f) {},
      ),
      'LedgerGauge': (context) => LedgerGauge(
        ratio: 2486.12 / 2700,
        pace: 28 / 31,
        tick: false,
        paceLabel: Text('Pace · day 28'),
        startLabel: Text('\$0'),
        endLabel: Text('\$2,700'),
      ),
      'LedgerStackPart': (context) =>
          LedgerStackPart(39432.60, LedgerStackTone.ink),
      'LedgerStackBar': (context) => LedgerStackBar(
        parts: const [
          LedgerStackPart(80.6, LedgerStackTone.ink),
          LedgerStackPart(15, LedgerStackTone.accent),
          LedgerStackPart(4.4, LedgerStackTone.pale),
        ],
      ),
      'LedgerCodeField': (context) => LedgerCodeField(
        labelText: 'Code from your bank',
        length: 6,
        onCompleted: (code) {},
      ),
      'LedgerAvatar': (context) => LedgerAvatar(
        initials: 'MH',
        semanticLabel: 'Profile and settings',
        onTap: () {},
      ),
      'LedgerPasswordField': (context) => LedgerPasswordField(
        labelText: 'Password',
        helperText: 'At least 12 characters',
        controller: password,
      ),
      'LedgerCommandPalette': (context) => LedgerCommandPalette(
        commands: const [
          LedgerCommand(label: 'New entry', group: 'Entries', shortcut: 'N'),
        ],
      ),
      'LedgerTextField': (context) => LedgerTextField(
        labelText: 'Name',
        hintText: 'As it is on the account',
        controller: name,
      ),
      'LedgerTextField 2': (context) => LedgerTextField(
        labelText: 'Amount',
        prefix: r'$',
        hintText: '0.00',
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
      ),
      'LedgerTextField 3': (context) => LedgerTextField(
        labelText: 'Email',
        errorText: 'Enter an email address',
        onChanged: (v) {},
      ),
      'LedgerCounter': (context) =>
          LedgerCounter(streak, format: (v) => '\$v days'),
      'LedgerSelect': (context) => LedgerSelect<String>(
        labelText: 'Currency',
        value: 'USD',
        items: const [
          LedgerSelectItem(value: 'USD', label: 'US dollar'),
          LedgerSelectItem(value: 'EUR', label: 'Euro'),
        ],
        onChanged: (v) {},
      ),
      'LedgerBreadcrumb': (context) => LedgerBreadcrumb([
        LedgerCrumb('Accounts', onTap: () {}),
        LedgerCrumb('Everyday', onTap: () {}),
        LedgerCrumb('October'),
      ]),
      'LedgerIconButton': (context) => LedgerIconButton(
        const Icon(LucideIcons.search),
        semanticLabel: 'Search',
        onPressed: () {},
      ),
      'LedgerIconButton.outlined': (context) => LedgerIconButton.outlined(
        const Icon(LucideIcons.chevronLeft),
        semanticLabel: 'Back to Home',
        size: LedgerIconButtonSize.small,
        onPressed: () {},
      ),
      'SizedBox': (context) => SizedBox(
        height: LedgerIconButton.sideOf(t, LedgerIconButtonSize.medium),
        child: row,
      ),
      'LedgerBell': (context) => LedgerBell(unread: 1, onPressed: () {}),
      'LedgerBell.outlined': (context) =>
          LedgerBell.outlined(unread: 1, onPressed: () {}),
      'LedgerTimeline': (context) => LedgerTimeline(
        entries: const [
          LedgerTimelineEntry(when: 'Oct 26', title: 'Sent'),
          LedgerTimelineEntry(
            when: 'Oct 28',
            title: 'Cleared',
            state: LedgerTimelineState.current,
          ),
        ],
      ),
      'LedgerCheck': (context) => LedgerCheck(
        value: done,
        semanticLabel: 'Pay rent',
        onChanged: (v) => setState(() => done = v),
      ),
      'LedgerHead': (context) =>
          LedgerHead(Text('Accounts'), note: Text('Balance')),
      'LedgerHead 2': (context) => LedgerHead(
        Text('Upcoming · 15 days'),
        note: Text('All bills'),
        onTap: () => open('/bills'),
      ),
      'LedgerHead.hero': (context) => LedgerHead.hero(
        Text('Net worth'),
        footnote: Text('1'),
        trailing: range,
      ),
      'LedgerMoreLink': (context) => LedgerMoreLink(
        Text('See all 13 visits'),
        onTap: () => open('/activity/search'),
      ),
      'LedgerSection': (context) => LedgerSection(
        head: const LedgerHead(Text('Goals'), note: Text('3 active')),
        child: goals,
      ),
      'LedgerRows': (context) => LedgerRows(
        children: [
          for (final a in accounts)
            LedgerRow(title: Text(a.name), value: LedgerAmount(a.balance)),
        ],
      ),
      'LedgerRow': (context) => LedgerRow(
        leading: const LedgerGlyph(Icon(LucideIcons.wallet)),
        title: Text('Everyday'),
        value: const LedgerAmount(6248.30),
        subtitle: Text('Checking ··4821'),
        subtitleMonospace: true,
      ),
      'LedgerKeyValue': (context) =>
          LedgerKeyValue(Text('Status'), Text('Pending')),
      'LedgerKeyValue 2': (context) =>
          LedgerKeyValue(Text('Account'), Text('··4821'), monospace: true),
      'LedgerFact.money': (context) =>
          LedgerFact.money('Left', 213.88, note: '3 days to go'),
      'LedgerFact': (context) =>
          LedgerFact('Pace', '90%', note: 'Day 28 of 31; 92% spent'),
      'LedgerFacts': (context) => LedgerFacts(
        facts: [
          LedgerFact.money('Left', 213.88, note: '3 days to go'),
          LedgerFact('Pace', '90%', note: 'Day 28 of 31'),
        ],
      ),
      'LedgerNote': (context) => LedgerNote('1', 'Sum of five accounts.'),
      'LedgerNotes': (context) =>
          LedgerNotes(notes: [LedgerNote('1', 'Sum of five accounts.')]),
      'LedgerRecordHead': (context) => LedgerRecordHead(
        leading: const LedgerGlyph(
          Icon(LucideIcons.wallet),
          size: LedgerGlyphSize.record,
        ),
        name: Text('Everyday'),
        subtitle: Text('Checking ··4821'),
      ),
      'LedgerMonthRule': (context) =>
          LedgerMonthRule(Text('September 2026'), note: Text('Last month')),
      'LedgerFlag': (context) =>
          LedgerFlag(Text('Dining out is **over by \$36.40**'), onTap: () {}),
      'LedgerQuickAction': (context) => LedgerQuickAction(
        const Icon(LucideIcons.arrowRightLeft),
        'Transfer',
        onTap: () {},
        key: const ValueKey('home-transfer'),
      ),
      'LedgerQuickActions': (context) => LedgerQuickActions(
        actions: [
          LedgerQuickAction(
            const Icon(LucideIcons.arrowRightLeft),
            'Transfer',
            onTap: () {},
          ),
        ],
      ),
      'LedgerDelta': (context) => LedgerDelta(
        rise: Text('\$2,904.18'),
        words: [Text('this month')],
        pill: LedgerPill(Text('+3.86%')),
      ),
      'LedgerSearchEntry': (context) => LedgerSearchEntry(
        hintText: 'Search entries',
        onTap: () => open('/search'),
        onFilterPressed: openFilters,
        filterCount: 2,
      ),
      'LedgerWeekStrip': (context) => LedgerWeekStrip(
        days: const [
          LedgerDayMark.kept,
          LedgerDayMark.kept,
          LedgerDayMark.missed,
          LedgerDayMark.today,
          LedgerDayMark.upcoming,
          LedgerDayMark.upcoming,
          LedgerDayMark.upcoming,
        ],
        semanticLabel: 'Morning pages this week',
      ),
      'LedgerGuilloche': (context) => LedgerGuilloche(size: 320),
      'LedgerGuillocheBand': (context) => LedgerGuillocheBand(),
      'LedgerCardChip': (context) =>
          LedgerCardChip(width: 42, height: 32, color: Color(0xD1EFE9DD)),
      'LedgerPerforation': (context) => LedgerPerforation(),
      'LedgerWatermark': (context) => LedgerWatermark(),
      'LedgerBanner': (context) => LedgerBanner(
        title: Text('Your October statement is ready'),
        tone: LedgerBannerTone.note,
        actionLabel: Text('Open'),
        onAction: () {},
      ),
      'LedgerSegmentedControl': (context) => LedgerSegmentedControl(
        options: const ['1M', '3M', '1Y', 'All'],
        value: '1Y',
        onChanged: (r) {},
      ),
      'LedgerSegmentedControl 2': (context) =>
          LedgerSegmentedControl<({String short, int months})>(
            options: ranges,
            value: ranges.last,
            labelOf: (r) => r.short,
            onChanged: (r) {},
          ),
      'LedgerFilters': (context) => LedgerFilters(
        semanticLabel: 'Direction',
        options: const ['All', 'Money in', 'Money out'],
        value: 'All',
        onChanged: (f) {},
      ),
      'LedgerFilters 2': (context) =>
          LedgerFilters<({String words, bool? incoming})>(
            semanticLabel: 'Direction',
            options: directions,
            value: directions.first,
            labelOf: (d) => d.words,
            onChanged: (d) {},
          ),
      'LedgerSwitch': (context) =>
          LedgerSwitch(value: true, semanticLabel: 'Bills', onChanged: (on) {}),
      'LedgerToggleRow': (context) => LedgerToggleRow(
        icon: const Icon(LucideIcons.receipt),
        title: Text('Bills'),
        subtitle: Text('A reminder before each bill is due'),
        value: true,
        onChanged: (on) {},
      ),
      'LedgerSettingRow': (context) => LedgerSettingRow(
        icon: const Icon(LucideIcons.gauge),
        title: Text('Monthly limit'),
        value: Text('\$2,000'),
        onTap: () {},
      ),
      'LedgerSettingRow 2': (context) => LedgerSettingRow(
        icon: const Icon(LucideIcons.circleDollarSign),
        title: Text('Currency'),
        value: Text('USD'),
        subtitle: Text('US dollar'),
      ),
      'LedgerSearchField': (context) => LedgerSearchField(
        hintText: 'Search merchants and categories',
        onTap: () => open('/activity/search'),
      ),
      'LedgerField': (context) => LedgerField(
        labelText: 'Note',
        controller: note,
        hintText: 'What it is for',
      ),
      'LedgerField 2': (context) => LedgerField(
        labelText: 'When',
        child: LedgerSegmentedControl(
          options: const ['Today', 'Later'],
          value: when,
          onChanged: pick,
        ),
      ),
      'LedgerField 3': (context) =>
          LedgerField(labelText: 'Note', value: 'November top-up'),
      'LedgerStepper': (context) => LedgerStepper(
        value: 250,
        labelText: 'Monthly budget',
        format: (v) => LedgerFormat.money(context, v, showCents: false),
        onChanged: (v) {},
      ),
      'LedgerStepper 2': (context) => LedgerStepper(
        value: 250,
        labelText: 'Monthly budget',
        format: (v) => LedgerFormat.money(context, v, showCents: false),
        lowerLabel: 'Lower the budget',
        raiseLabel: 'Raise the budget',
        onChanged: (v) {},
      ),
      'LedgerStepper 3': (context) => LedgerStepper(
        value: 110,
        labelText: 'Amount to add',
        step: 1,
        showRings: false,
        format: (v) => LedgerFormat.money(context, v, showCents: false),
      ),
      'LedgerStepper 4': (context) => LedgerStepper(
        size: LedgerStepperSize.field,
        labelText: 'Estimate (minutes)',
        value: 45,
        min: 5,
        max: 480,
        step: 5,
        format: (minutes) => '$minutes minutes',
        onChanged: (v) {},
      ),
      'LedgerBadge': (context) => LedgerBadge(
        count: 3,
        child: LedgerIconButton(
          const Icon(LucideIcons.inbox),
          semanticLabel: 'Inbox',
          onPressed: () {},
        ),
      ),
      'LedgerDataTable': (context) =>
          LedgerDataTable<({String title, String amount})>(
            controller: table,
            cellText: (e, column) => column.id == 'amount' ? e.amount : e.title,
          ),
      'LedgerMedia': (context) => LedgerMedia(
        image: const AssetImage('assets/photos/receipt.jpg'),
        caption: Text('Corner Market, Oct 27'),
        semanticLabel: 'The receipt from Corner Market',
      ),
      'ledgerMarkedOf': (context) => Text.rich(
        ledgerMarkedOf(
          const Text('Spent **\$84.25**'),
          t.bodySmall,
          t.bodySmall.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
      'ledgerWordsOf': (context) => ledgerWordsOf(const Text('Rent')) == 'Rent',
      'ledgerSpanOf': (context) => TextSpan(
        style: t.label,
        children: [ledgerSpanOf(const Text('Due'), upper: true)],
      ),
      'ledgerText': (context) =>
          ledgerText(const Text('Rent'), style: t.rowTitle, maxLines: 1),
      'ledgerSlotProperty': (context) =>
          ledgerSlotProperty('label', const Text('Save')),
    },
  );
}

/// The examples that are an app, a route, a call or a statement: compiled, never run.
Future<void> _compiledOnly(BuildContext context) async {
  final loader = FontLoader(ledgerFontFamily('PlexMono'))..addFont(bytes);
  await loader.load();
  Future<void> main() async {
    WidgetsFlutterBinding.ensureInitialized();
    await ledgerLoadFonts();
    runApp(const MyApp());
  }

  final look = LedgerStyleOf([style, t.components.chip], states);
  final paper = look.fill ?? t.surface;
  final theme = LedgerThemeData.light().copyWith(
    components: const LedgerComponentThemes(
      chip: LedgerStyle(shape: WidgetStatePropertyAll(StadiumBorder())),
    ),
  );
  show(
    MaterialApp(
      builder: (context, child) => LedgerTheme(
        data: MediaQuery.platformBrightnessOf(context) == Brightness.dark
            ? LedgerThemeData.dark()
            : LedgerThemeData.light(),
        child: child!,
      ),
      home: const AccountsPage(),
    ),
  );
  show(
    MaterialApp.router(
      builder: (context, child) => LedgerHost(currency: 'USD', child: child!),
    ),
  );
  show(LedgerHost.navigatorOf(context).push(route));
  show(LedgerPage<void>(name: 'account', child: const AccountPage()));
  final picked = await LedgerSheet.show<String>(
    context,
    title: 'Category',
    builder: (context) => [options],
  );
  show(
    LedgerSheetPage<void>(
      name: 'goal-new',
      drawer: true,
      child: const NewGoalPage(),
    ),
  );
  LedgerToast.show(
    context,
    'Moved to Groceries',
    actionLabel: 'Undo',
    onActionPressed: undo,
  );
  show(LedgerToaster(child: app));
  final applied = await LedgerSideSheet.show<bool>(
    context,
    title: 'Filters',
    builder: (context) => filters,
  );
  final act = await LedgerActionSheet.show<String>(
    context,
    title: 'Receipt',
    acts: const [
      LedgerSheetAct('Delete', value: 'delete', isDestructiveAction: true),
    ],
  );
  final ok = await LedgerDialog.show(
    context,
    title: 'Delete this entry?',
    body: 'It leaves your records for good.',
    type: LedgerDialogType.destructive,
    confirmLabel: 'Delete',
  );
  final choice = await LedgerDialog.showActions<String>(
    context,
    title: 'Unsaved changes',
    body: 'Save your changes before leaving?',
    actions: const [
      LedgerDialogAction('Cancel'),
      LedgerDialogAction(
        'Discard',
        value: 'discard',
        isDestructiveAction: true,
      ),
      LedgerDialogAction('Save changes', value: 'save', isDefaultAction: true),
    ],
  );
  show(
    LedgerDialogAction('Save changes', value: 'save', isDefaultAction: true),
  );
  show(ledgerStep(context.ledgerTheme, RawCorner.medium));
  show(
    Navigator.of(context)
        .push(LedgerPageRoute<void>(builder: (context) => const AccountPage())),
  );
  show(
    LedgerThemeData.fromPalette(
      const RawNamedPalette(
        id: 'harbour',
        label: 'Harbour',
        swatches: [Color(0xFF1F4E86), Color(0xFFECE2C8)],
        darkSwatches: [Color(0xFF6891CE), Color(0xFF0F1E33)],
      ),
      Brightness.light,
    ),
  );
  show(
    ledgerRadius(
      t,
      LedgerStyleOf([style, t.components.slip], states),
      RawCorner.medium,
    ),
  );
  show(ledgerInset(BorderRadius.circular(999), 3, TextDirection.ltr));
  show(
    LedgerThemeData.light(
      shapeScheme: LedgerThemeData.defaultShapeScheme.copyWith(
        corners: LedgerThemeData.defaultShapeScheme.corners.copyWith(
          medium: 10,
        ),
      ),
    ),
  );
  show(LedgerLeader(style: LedgerLeaderStyle.dashes, pitch: 6));
  show(LedgerRules(underlineTotals: true, margin: true));
  show(
    LedgerPaper(
      grain: LedgerPaperGrain.laid,
      guilloche: LedgerGuillocheForm.wave,
    ),
  );
  show(LedgerStamp(shape: LedgerStampShape.oval, wear: .4, tilt: 0));
  show(
    LedgerThemeData.light().copyWith(
      marks: const LedgerMarks(
        leader: LedgerLeader.dashes,
        slipEdge: LedgerSlipEdge.pinked,
      ),
    ),
  );
  show(
    LedgerThemeData.light().copyWith(
      typeface: LedgerTypeface.standard.copyWith(
        serif: const RawTypeface(family: 'Fraunces', capHeight: .7),
      ),
    ),
  );
  show(LedgerThemeData.light().copyWith(motion: LedgerMotion.off));
  show(
    LedgerThemeData.light().copyWith(
      typeface: const LedgerTypeface(
        sans: RawTypeface(family: 'Manrope', capHeight: .72),
      ),
    ),
  );
  show(
    LedgerThemeData.light().copyWith(
      glyphs: const RawGlyphs.icons({
        RawGlyph.close: IconData(0xe16a, fontFamily: 'MaterialIcons'),
      }),
    ),
  );
  show(
    LedgerThemeData.light().copyWith(
      marks: const LedgerMarks(leader: LedgerLeader.dashes),
    ),
  );
  show(
    ledgerOwnRadius(
      t,
      LedgerStyleOf([style], const {}),
      RawCorner.full,
      BorderRadius.circular(9),
    ),
  );
  show(ledgerNested(BorderRadius.circular(12), 2, TextDirection.ltr));
}
