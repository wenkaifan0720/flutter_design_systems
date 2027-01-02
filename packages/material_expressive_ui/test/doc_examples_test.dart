// Every doc example in the look's lib, compiled and run (ui_core 0.2.0's
// template). Each `/// Example:` (a fenced dart block in the package) is
// written out below as the body of an entry, so an example that stops
// compiling fails analysis; the first test fails when lib has an example
// this file lacks; the rest build each widget example (and run each call)
// in an Expressive app.
//
// An example names what its caller has: a value, a callback, a controller.
// Its entry makes them first, as the caller would; a value that changes is
// a StatefulBuilder's, whose `setState` the example calls.
import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart'
    show MaterialApp, PageTransitionsTheme, ThemeData;
import 'package:ui_core/ui_core.dart';
import 'package:material_expressive_ui/material_expressive_ui.dart';
import 'package:material_expressive_ui/src/material_expressive/parts/corners.dart';
import 'package:material_expressive_ui/src/material_expressive/parts/part_style.dart';

import 'doc_examples.dart';
import 'palette_fixtures.dart';
import 'support/plain_page.dart';

/// What the caller made for an example, disposed once its tree is gone.
final List<VoidCallback> _disposers = [];

T _own<T extends ChangeNotifier>(T value) {
  _disposers.add(value.dispose);
  return value;
}

/// Runs [show] (an example that opens a menu, a sheet, a snack bar) once
/// the frame that asked for it is done, as a tap would.
Object? _later(BuildContext context, VoidCallback show) {
  WidgetsBinding.instance.addPostFrameCallback((_) {
    if (context.mounted) show();
  });
  return null;
}

void _nothing() {}

const _destinations = [
  ExpressiveNavItem(Icon(ExpressiveSymbols.home), Text('Home')),
  ExpressiveNavItem(Icon(ExpressiveSymbols.search), Text('Search')),
];

const _week = [
  ExpressiveChartPoint('Mon', 32),
  ExpressiveChartPoint('Tue', 18),
  ExpressiveChartPoint('Wed', 44),
  ExpressiveChartPoint('Thu', 26),
  ExpressiveChartPoint('Fri', 51),
  ExpressiveChartPoint('Sat', 12),
  ExpressiveChartPoint('Sun', 38),
];

typedef Task = ({String title, DateTime due});

final Map<String, DocExample> _examples = {
  'ExpressiveTextTheme.new': (context) => const ExpressiveTextTheme(
    display: ExpressiveTextTheme.jost,
    text: RawTypeface(family: 'Inter', package: 'brand_fonts'),
  ),
  'ExpressiveGlyphs': (context) => ExpressiveThemeData.baseline().copyWith(
    glyphs: ExpressiveGlyphs.symbols.merge(
      RawGlyphs({RawGlyph.close: (context) => const Text('×')}),
    ),
  ),
  'ExpressiveGlyph': (context) =>
      const ExpressiveGlyph(RawGlyph.close, size: 18),
  'expressiveRadiusOutline': (context) => expressiveRadiusOutline(
    context.expressiveTheme,
    const BorderRadius.all(Radius.circular(12)),
  ),
  'ExpressiveStyleOutline.outlineIn': (context) =>
      const ExpressiveComponentThemeData().outlineIn(
        context.expressiveTheme,
        const {},
      ),
  'ExpressiveThemeData.glyphs': (context) =>
      ExpressiveThemeData.baseline().copyWith(
        glyphs: ExpressiveGlyphs.symbols.merge(
          const RawGlyphs.icons({RawGlyph.close: ExpressiveSymbols.cancel}),
        ),
      ),
  'ExpressiveThemeData.extensions': (context) {
    const brandTokens = BrandTokens(radius: 6);
    return ExpressiveThemeData.baseline().copyWith(
      extensions: RawThemeExtensions([brandTokens]),
    );
  },
  'ExpressiveThemeData.extension': (context) =>
      context.expressiveTheme.extension<BrandTokens>(),
  'ExpressiveChartColors': (context) => ExpressiveThemeData.baseline().copyWith(
    chartColors: const ExpressiveChartColors(band: Color(0xFFE8DEF8)),
  ),
  'ExpressiveContrast.contrastShortfalls': (context) {
    final theme = context.expressiveTheme;
    // The app's own standard: the levels it was asked to meet.
    const textLevel = 7.0;
    const edgeLevel = 3.0;
    return theme.colors.contrastShortfalls(
      content: textLevel,
      boundary: edgeLevel,
    );
  },
  'ExpressiveThemeData.stateLayers': (context) =>
      ExpressiveThemeData.baseline().copyWith(
        stateLayers: ExpressiveStateLayers.tokens.copyWith(hoverOpacity: .04),
      ),
  'ExpressivePageRoute': (context) => _later(
    context,
    () => Navigator.of(
      context,
    ).push(ExpressivePageRoute<void>(builder: (context) => const BookPage())),
  ),
  'ExpressiveThemeData.shapeScheme': (context) =>
      ExpressiveThemeData.baseline().copyWith(
        shapeScheme: ExpressiveThemeData.defaultShapeScheme.copyWith(
          corners: ExpressiveThemeData.defaultShapeScheme.corners.copyWith(
            medium: 16,
          ),
        ),
      ),
  'expressiveOutline': (context) => expressiveOutline(
    context.expressiveTheme,
    const ExpressiveComponentThemeData(),
    const {},
    context.expressiveTheme.shapes.medium,
  ),
  'expressiveCornersOver': (context) => expressiveCornersOver(
    context.expressiveTheme,
    const RawCorners(bottomStart: RawCorner.none, bottomEnd: RawCorner.none),
    context.expressiveTheme.shapes.medium,
  ),
  'ExpressiveCastShadow': (context) => const ExpressiveCastShadow(
    shape: StadiumBorder(),
    elevation: 3,
    child: SizedBox(width: 96, height: 40),
  ),
  'expressiveStyleBounds': (context) =>
      expressiveStyleBounds(const Size(64, 56), fixed: const Size(200, 40)),
  'ExpressiveColorScheme.copyWith': (context) =>
      context.expressiveTheme.colors.copyWith(primary: const Color(0xFF006A60)),
  'ExpressiveComponentThemeData on a theme': (context) {
    final data = ExpressiveThemeData.baseline().copyWith(
      chipTheme: ExpressiveComponentThemeData(
        backgroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? const Color(0xFFFFD8E4)
              : null,
        ),
      ),
    );
    return ExpressiveTheme(
      data: data,
      child: const ExpressiveChip(
        Text('Vegetarian'),
        selected: true,
        onPressed: _nothing,
      ),
    );
  },
  'ExpressiveComponentThemeData on a part': (context) {
    const style = ExpressiveComponentThemeData(
      backgroundColor: WidgetStatePropertyAll(Color(0xff6750a4)),
      shape: WidgetStatePropertyAll(RoundedRectangleBorder()),
    );
    return const ExpressiveFilledButton(
      style: style,
      onPressed: _nothing,
      child: Text('Save'),
    );
  },
  'ExpressiveAppBarScroll': (context) => const ExpressiveAppBar(
    title: Text('Trips'),
    large: true,
    scroll: ExpressiveAppBarScroll(heightOffset: -28),
  ),
  'ExpressiveAppBarAction': (context) {
    void share() {}
    return ExpressiveAppBarAction(
      const Icon(ExpressiveSymbols.share),
      label: 'Share',
      onPressed: share,
    );
  },
  'ExpressiveAppBar': (context) {
    void search() {}
    return ExpressiveAppBar(
      title: const Text('Trips'),
      subtitle: const Text('3 upcoming'),
      large: true,
      collapsing: true,
      actions: [
        ExpressiveAppBarAction(
          const Icon(ExpressiveSymbols.search),
          label: 'Search',
          onPressed: search,
        ),
      ],
    );
  },
  'ExpressiveSearchBar': (context) {
    const veg = false;
    void toggleVeg() {}
    Widget recipeResults(String query) => Text('Recipes for $query');
    return ExpressiveSearchBar(
      hintText: 'Search recipes',
      avatar: const ExpressiveAvatar(name: 'Ana Ruiz'),
      filters: [
        ExpressiveChip(
          const Text('Vegetarian'),
          selected: veg,
          onPressed: toggleVeg,
        ),
      ],
      results: (context, query) => recipeResults(query),
    );
  },
  'ExpressiveSearchField': (context) {
    void filter(String query) {}
    void endSearch() {}
    return ExpressiveSearchField(
      hintText: 'Search messages',
      onChanged: filter,
      onCancel: endSearch,
    );
  },
  'ExpressiveTag': (context) =>
      const ExpressiveTag(Text('New'), tone: ExpressiveTone.primary),
  'ExpressiveButton': (context) {
    void save() {}
    void share() {}
    ExpressiveFilledButton(onPressed: save, child: const Text('Save'));
    ExpressiveFilledButton.tonal(
      size: ExpressiveButtonSize.large,
      onPressed: share,
      child: const Text('Share'),
    );
    return null;
  },
  'ExpressiveFilledButton.styleFrom': (context) {
    void delete() {}
    final c = context.expressiveTheme.colors;
    ExpressiveFilledButton(
      style: ExpressiveFilledButton.styleFrom(
        backgroundColor: c.error,
        foregroundColor: c.onError,
      ),
      onPressed: delete,
      child: const Text('Delete'),
    );
    return null;
  },
  'ExpressiveSegmentedButton': (context) {
    const range = 0;
    void setRange(int value) {}
    return ExpressiveSegmentedButton<int>(
      segments: [
        const ExpressiveButtonSegment(0, Text('Day')),
        const ExpressiveButtonSegment(1, Text('Week')),
      ],
      value: range,
      onChanged: setRange,
    );
  },
  'ExpressiveMultiChoiceSegmentedButton': (context) {
    const amenities = {'wifi'};
    void setAmenities(Set<String> value) {}
    return ExpressiveMultiChoiceSegmentedButton<String>(
      segments: [
        const ExpressiveButtonSegment('wifi', Text('Wi-Fi')),
        const ExpressiveButtonSegment('pool', Text('Pool')),
      ],
      value: amenities,
      onChanged: setAmenities,
    );
  },
  'ExpressiveToggleGroup': (context) {
    const view = 'list';
    void setView(String value) {}
    return ExpressiveToggleGroup<String>(
      label: 'View',
      segments: const [
        ExpressiveButtonSegment(
          'list',
          Text('List'),
          icon: Icon(ExpressiveSymbols.list),
        ),
        ExpressiveButtonSegment(
          'grid',
          Text('Grid'),
          icon: Icon(ExpressiveSymbols.gridView),
        ),
      ],
      value: view,
      onChanged: setView,
    );
  },
  'ExpressiveCard': (context) {
    void open() {}
    return ExpressiveCard.elevated(
      onPressed: open,
      padding: const EdgeInsets.all(ExpressiveSpacing.s16),
      child: const Text('Ridge trail'),
    );
  },
  'ExpressiveCarouselView': (context) {
    const trips = [(photo: 'assets/lisbon.jpg'), (photo: 'assets/porto.jpg')];
    return ExpressiveCarouselView.multiBrowse(
      itemCount: trips.length,
      height: 220,
      itemBuilder: (context, i) =>
          ExpressiveMedia(image: AssetImage(trips[i].photo)),
    );
  },
  'ExpressivePageDots': (context) {
    final controller = _own(ExpressiveCarouselController());
    return ExpressivePageDots(
      pageCount: 5,
      page: controller.currentItem,
      onChanged: controller.animateToItem,
    );
  },
  'ExpressiveChart': (context) {
    const week = _week;
    return const ExpressiveChart.bar(
      points: week,
      highlight: 6,
      semanticLabel: 'Minutes read, last 7 days',
    );
  },
  'ExpressiveLineChart': (context) {
    const pulse = [
      ExpressiveChartPoint('Mon', 64),
      ExpressiveChartPoint('Tue', 71),
      ExpressiveChartPoint('Wed', 78),
    ];
    return const ExpressiveLineChart(
      points: pulse,
      semanticLabel: 'Pulse this week, 64 to 78 beats a minute',
    );
  },
  'ExpressiveAreaChart': (context) {
    final mood = [
      for (var day = 1; day <= 14; day++)
        ExpressiveChartPoint('$day', (day * 7 % 10).toDouble()),
    ];
    return ExpressiveAreaChart(
      points: mood,
      highlight: 11,
      semanticLabel: 'Mood over two weeks',
    );
  },
  'ExpressiveBarChart': (context) {
    const week = _week;
    return const ExpressiveBarChart(
      points: week,
      highlight: 5,
      semanticLabel: 'Minutes read this week',
    );
  },
  'ExpressivePieChart': (context) {
    const spend = [
      ExpressiveChartPoint('Rent', 1400),
      ExpressiveChartPoint('Food', 620),
      ExpressiveChartPoint('Travel', 400),
    ];
    return const ExpressivePieChart(
      points: spend,
      centerValue: '2,420',
      centerLabel: 'Spent in March',
    );
  },
  'ExpressiveSparkline': (context) {
    const pulse = [
      ExpressiveChartPoint('Mon', 64),
      ExpressiveChartPoint('Tue', 71),
      ExpressiveChartPoint('Wed', 78),
    ];
    return const SizedBox(
      width: 88,
      height: 36,
      child: ExpressiveSparkline(points: pulse),
    );
  },
  'ExpressiveChip': (context) {
    var veg = false;
    return StatefulBuilder(
      builder: (context, setState) => ExpressiveChip(
        const Text('Vegetarian'),
        selected: veg,
        onPressed: () => setState(() => veg = !veg),
      ),
    );
  },
  'ExpressiveChipRow': (context) {
    var open = false;
    return StatefulBuilder(
      builder: (context, setState) => ExpressiveChipRow(
        children: [
          ExpressiveChip(
            const Text('Open now'),
            selected: open,
            onPressed: () => setState(() => open = !open),
          ),
        ],
      ),
    );
  },
  'ExpressiveChoiceTile': (context) {
    var source = 'hand';
    return StatefulBuilder(
      builder: (context, setState) => ExpressiveChoiceTile(
        icon: const Icon(ExpressiveSymbols.sync),
        title: const Text('Bluetooth arm cuff'),
        supportingText: const Text('Readings arrive on their own'),
        selected: source == 'cuff',
        onPressed: () => setState(() => source = 'cuff'),
      ),
    );
  },
  'ExpressiveChoiceGroup': (context) {
    var source = 'cuff';
    return StatefulBuilder(
      builder: (context, setState) => ExpressiveChoiceGroup<String>.single(
        value: source,
        onChanged: (v) => setState(() => source = v),
        semanticLabel: 'How readings arrive',
        options: const [
          ExpressiveChoiceOption(
            value: 'cuff',
            title: Text('Bluetooth arm cuff'),
            icon: Icon(ExpressiveSymbols.sync),
          ),
          ExpressiveChoiceOption(
            value: 'hand',
            title: Text('Enter by hand'),
            icon: Icon(ExpressiveSymbols.edit),
          ),
        ],
      ),
    );
  },
  'ExpressiveColorPicker': (context) {
    const brand = Color(0xFF6750A4);
    void setBrand(Color color) {}
    return ExpressiveColorPicker(value: brand, onChanged: setBrand);
  },
  'ExpressiveText': (context) => const ExpressiveText.headline(
    'Morning pages',
    size: ExpressiveTextSize.small,
  ),
  'ExpressiveCounter': (context) {
    const steps = 8421;
    return ExpressiveCounter(
      steps,
      style: context.expressiveTheme.type.displaySmall,
    );
  },
  'ExpressiveStat': (context) => const ExpressiveStat(
    label: Text('Pages this week'),
    value: 42,
    supporting: Text('+6 from last week'),
    trend: ExpressiveTrend.up,
  ),
  'ExpressiveAmount': (context) => const ExpressiveAmount(
    r'$1,299.00',
    size: ExpressiveAmountSize.display,
    was: r'$1,499.00',
  ),
  'ExpressiveRating': (context) =>
      const ExpressiveRating(value: 4.5, size: ExpressiveRatingSize.small),
  'ExpressiveMessageBubble': (context) => const ExpressiveMessageBubble(
    text: Text('See you at the trailhead'),
    side: ExpressiveMessageSide.outgoing,
    timestamp: Text('9:41'),
    status: ExpressiveMessageStatus.read,
  ),
  'ExpressiveDataTable': (context) {
    final orders = _own(
      RawDataTableController<String>(
        rows: ['#4821', '#4822'],
        columns: const [RawDataColumn(id: 'order', label: 'Order')],
      ),
    );
    return ExpressiveDataTable<String>(
      controller: orders,
      cellBuilder: (context, order, column) => Text(order),
    );
  },
  'ExpressiveFilterEditor': (context) {
    var filter = const RawFilterGroup.all([]);
    return StatefulBuilder(
      builder: (context, setState) => ExpressiveFilterEditor(
        fields: <RawFilterField<Task>>[
          RawFilterField.text(
            'title',
            label: 'Title',
            valueOf: (task) => task.title,
          ),
          RawFilterField.date(
            'due',
            label: 'Due date',
            valueOf: (task) => task.due,
          ),
        ],
        filter: filter,
        onChanged: (next) => setState(() => filter = next),
      ),
    );
  },
  'ExpressiveDataGrid': (context) {
    final entries = _own(
      RawDataGridController<({String task, double hours})>(
        rows: [(task: 'Prune', hours: 1.5), (task: 'Repot', hours: 2)],
        columns: [
          RawDataGridColumn.text(
            id: 'task',
            label: 'Task',
            valueOf: (entry) => entry.task,
          ),
        ],
      ),
    );
    return SizedBox(
      height: 300,
      child: ExpressiveDataGrid<({String task, double hours})>(
        controller: entries,
        semanticLabel: 'Time entries',
      ),
    );
  },
  'ExpressiveTimeline': (context) => const ExpressiveTimeline(
    currentStep: 1,
    entries: [
      ExpressiveTimelineEntry(title: Text('Order placed'), time: Text('09:12')),
      ExpressiveTimelineEntry(title: Text('Shipped'), time: Text('14:40')),
    ],
  ),
  'ExpressiveDescriptionList': (context) => const ExpressiveDescriptionList(
    items: [
      ExpressiveDescriptionItem(Text('Order'), Text('#4821')),
      ExpressiveDescriptionItem(Text('Placed'), Text('14 March')),
    ],
  ),
  'ExpressiveBanner': (context) {
    void retry() {}
    return ExpressiveBanner(
      icon: const Icon(ExpressiveSymbols.wifi),
      title: const Text('You are offline'),
      message: const Text('Changes will sync when you reconnect.'),
      actions: [ExpressiveBannerAction(const Text('Retry'), onPressed: retry)],
    );
  },
  'ExpressiveSwap': (context) {
    const copied = false;
    return ExpressiveSwap<bool>(
      value: copied,
      builder: (context, copied) => Text(copied ? 'Copied' : 'Copy'),
    );
  },
  'ExpressiveAnimatedRows': (context) {
    const tasks = ['Water the ferns', 'Order soil'];
    return ExpressiveAnimatedRows<String>(
      items: tasks,
      itemBuilder: (context, task) => Text(task),
      spacing: 12,
    );
  },
  'ExpressiveArrivingText': (context) =>
      ExpressiveArrivingText('The first train leaves at ', done: false),
  'ExpressiveFollowEnd': (context) {
    final scroll = _own(ScrollController());
    final messages = [for (var i = 0; i < 30; i++) Text('Message $i')];
    return ExpressiveFollowEnd(
      controller: scroll,
      child: ListView(controller: scroll, children: messages),
    );
  },
  'ExpressiveWorkMark': (context) =>
      const ExpressiveWorkMark(state: RawWorkState.working),
  'ExpressiveCodeBlock': (context) =>
      ExpressiveCodeBlock('flutter pub add ui_core', label: 'Terminal'),
  'ExpressiveSoundBars': (context) => const ExpressiveSoundBars(
    levels: [.2, .7, .4],
    position: Duration(seconds: 4),
    duration: Duration(seconds: 21),
  ),
  'ExpressiveSkeleton': (context) => const ExpressiveSkeleton.text(lines: 2),
  'ExpressiveLoadingState': (context) => const ExpressiveScaffold(
    body: ExpressiveLoadingState(message: Text('Loading plants')),
  ),
  'ExpressiveErrorState': (context) {
    void reload() {}
    return ExpressiveErrorState(
      title: const Text('Could not load'),
      message: const Text('Check your connection'),
      onRetry: reload,
    );
  },
  'ExpressiveEmptyState': (context) {
    void add() {}
    return ExpressiveEmptyState(
      icon: const Icon(ExpressiveSymbols.inbox),
      title: const Text('Nothing here yet'),
      actionLabel: const Text('Add one'),
      onAction: add,
    );
  },
  'ExpressiveSuccessState': (context) {
    void close() {}
    return ExpressiveSuccessState(
      title: const Text('Table booked'),
      message: const Text('We sent the details to your inbox.'),
      actionLabel: const Text('Done'),
      onAction: close,
    );
  },
  'ExpressiveStatusView': (context) {
    void reload() {}
    return ExpressiveStatusView.error(
      title: const Text('Could not load'),
      message: const Text('Check your connection'),
      onRetry: reload,
    );
  },
  'ExpressiveFileUpload': (context) {
    void pickFiles() {}
    void remove(int index) {}
    const chosen = [ExpressiveChosenFile('receipt.pdf', detail: Text('84 KB'))];
    return ExpressiveFileUpload(
      labelText: 'Drop a receipt here',
      helperText: 'PDF or JPG, up to 10 MB',
      onBrowse: pickFiles,
      files: chosen,
      onRemove: remove,
    );
  },
  'ExpressiveInputGroup': (context) => ExpressiveInputGroup(
    hintText: 'example.com',
    leading: [ExpressiveInputGroup.text('https://')],
  ),
  'ExpressiveFormField': (context) {
    const on = true;
    void setOn(bool value) {}
    return ExpressiveFormField(
      labelText: 'Notify me',
      helperText: 'At most once a day',
      child: ExpressiveSwitch(value: on, onChanged: setOn),
    );
  },
  'ExpressiveListTile': (context) {
    void openWifi() {}
    return ExpressiveListTile(
      title: const Text('Wi-Fi'),
      subtitle: const Text('Home network'),
      leading: const Icon(ExpressiveSymbols.wifi),
      onTap: openWifi,
    );
  },
  'ExpressiveListSection': (context) {
    void openWifi() {}
    void openBluetooth() {}
    return ExpressiveListSection(
      header: const Text('Network'),
      children: [
        ExpressiveListTile(title: const Text('Wi-Fi'), onTap: openWifi),
        ExpressiveListTile(
          title: const Text('Bluetooth'),
          onTap: openBluetooth,
        ),
      ],
    );
  },
  'ExpressiveSectionHeader': (context) =>
      const ExpressiveSectionHeader(Text('Recent')),
  'ExpressiveContents': (context) => const ExpressiveContents(
    child: SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ExpressiveSectionHeader(Text('Install')),
          Text('Add the package.'),
          ExpressiveSectionHeader(Text('Configure')),
          Text('Choose a theme.'),
        ],
      ),
    ),
  ),
  'ExpressiveContents of a long article': (context) => ExpressiveContents(
    child: CustomScrollView(
      slivers: [
        RawSliverList.builder(
          headings: const {
            0: RawContentsEntry('Install'),
            40: RawContentsEntry('Configure'),
          },
          itemCount: 90,
          itemBuilder: (context, index) => Text('Paragraph $index'),
        ),
      ],
    ),
  ),
  'ExpressiveDivider': (context) =>
      const ExpressiveDivider(inset: ExpressiveDividerInset.start),
  'ExpressiveReorderableListView': (context) {
    const tasks = ['Water the fern', 'Repot the cactus'];
    void move(int from, int to) {}
    return ExpressiveReorderableListView(
      itemCount: tasks.length,
      onReorder: move,
      itemBuilder: (context, i) => ExpressiveListTile(
        key: ValueKey(tasks[i]),
        title: Text(tasks[i]),
        trailing: ExpressiveReorderHandle(index: i),
      ),
    );
  },
  'ExpressiveSwipeToDismiss': (context) {
    const mail = (id: 4821, subject: 'Your trip to Porto');
    void archive(Object mail) {}
    return ExpressiveSwipeToDismiss(
      key: ValueKey(mail.id),
      onDismissed: (_) => archive(mail),
      child: ExpressiveListTile(title: Text(mail.subject)),
    );
  },
  'ExpressiveSwipeActions': (context) {
    void delete() {}
    void archive() {}
    return ExpressiveSwipeActions(
      trailing: [
        ExpressiveSwipeAction(
          label: const Text('Delete'),
          icon: const Icon(ExpressiveSymbols.delete),
          isDestructiveAction: true,
          onPressed: delete,
        ),
        ExpressiveSwipeAction(
          label: const Text('Archive'),
          icon: const Icon(ExpressiveSymbols.archive),
          onPressed: archive,
        ),
      ],
      child: const ExpressiveListTile(title: Text('Trip')),
    );
  },
  'ExpressiveDisclosure': (context) => const ExpressiveDisclosure(
    title: Text('Shipping'),
    child: Text('Ships in two days.'),
  ),
  'ExpressiveAccordion': (context) => const ExpressiveAccordion<String>(
    multiple: false,
    children: [
      ExpressiveDisclosure(
        value: 'shipping',
        title: Text('Shipping'),
        child: Text('Ships in two days.'),
      ),
      ExpressiveDisclosure(
        value: 'returns',
        title: Text('Returns'),
        child: Text('Thirty days.'),
      ),
    ],
  ),
  'ExpressiveGrid': (context) {
    const photos = ['Fern', 'Cactus', 'Monstera'];
    Widget photoTile(String photo) => Text(photo);
    return ExpressiveGrid(
      itemCount: photos.length,
      columns: 3,
      itemBuilder: (context, i) => photoTile(photos[i]),
    );
  },
  'ExpressiveLoadingIndicator': (context) => const ExpressiveLoadingIndicator(
    contained: true,
    semanticLabel: 'Loading recipes',
  ),
  'ExpressiveRefreshIndicator': (context) {
    Future<void> reload() async {}
    const tasks = <Widget>[Text('Water the fern')];
    return ExpressiveRefreshIndicator(
      onRefresh: reload,
      child: ListView(children: tasks),
    );
  },
  'ExpressiveTextContextMenu': (context) => const RawTextField(
    contextMenuBuilder: ExpressiveTextContextMenu.editable,
  ),
  'ExpressiveTextSelectionControls': (context) => RawTextField(
    selectionControls: ExpressiveTextSelectionControls.of(
      RawPlatformScope.of(context),
    ),
  ),
  'ExpressiveTextMagnifier': (context) => RawTextField(
    magnifierConfiguration: ExpressiveTextMagnifier.configuration,
  ),
  'ExpressiveMedia': (context) => const ExpressiveMedia(
    image: AssetImage('assets/harbour.jpg'),
    aspectRatio: 16 / 9,
    corner: ExpressiveCorner.extraLarge,
  ),
  'ExpressiveAvatar': (context) => const ExpressiveAvatar(
    name: 'Mara Quist',
    image: AssetImage('assets/mara.jpg'),
    size: ExpressiveAvatarSize.large,
  ),
  'ExpressiveAvatarGroup': (context) => const ExpressiveAvatarGroup(
    members: [
      ExpressiveAvatarGroupMember('Noor Wahid'),
      ExpressiveAvatarGroupMember('Ada Kim'),
      ExpressiveAvatarGroupMember('Jon Ruiz'),
    ],
    total: 7,
  ),
  'showExpressivePopover': (context) => _later(
    context,
    () => showExpressivePopover(
      context,
      builder: (context) => const Text('Saved to your library'),
    ),
  ),
  'showExpressiveMenu': (context) {
    void rename() {}
    return _later(
      context,
      () => showExpressiveMenu(
        context,
        entries: [ExpressiveMenuItem(const Text('Rename'), onPressed: rename)],
      ),
    );
  },
  'ExpressiveMultiSelect': (context) {
    const tags = ['red'];
    void setTags(List<String> value) {}
    return ExpressiveMultiSelect<String>(
      labelText: 'Tags',
      options: const [
        ExpressiveSelectOption('red', 'Red'),
        ExpressiveSelectOption('blue', 'Blue'),
      ],
      values: tags,
      onChanged: setTags,
    );
  },
  'ExpressiveMenuBar': (context) {
    void create() {}
    return ExpressiveMenuBar(
      menus: [
        ExpressiveMenuBarEntry(
          'File',
          children: [
            ExpressiveMenuBarEntry(
              'New',
              onPressed: create,
              shortcut: 'Ctrl N',
            ),
          ],
        ),
      ],
    );
  },
  'showExpressiveNavigationDrawer': (context) {
    const destinations = _destinations;
    const page = 0;
    Future<void> open() async {
      final index = await showExpressiveNavigationDrawer(
        context,
        destinations: destinations,
        selectedIndex: page,
      );
      debugPrint('chose $index');
    }

    return _later(context, () => unawaited(open()));
  },
  'ExpressiveNavigationDrawer': (context) {
    const destinations = _destinations;
    const page = 0;
    void go(int index) {}
    return ExpressiveNavigationDrawer(
      destinations: destinations,
      selectedIndex: page,
      onDestinationSelected: go,
    );
  },
  'ExpressiveScrollArea': (context) {
    final scroll = _own(ScrollController());
    final rows = [for (var i = 0; i < 30; i++) Text('Row $i')];
    return ExpressiveScrollArea(
      controller: scroll,
      child: ListView(controller: scroll, children: rows),
    );
  },
  'ExpressiveResizable': (context) {
    const folders = Text('Folders');
    const messages = Text('Messages');
    return const ExpressiveResizable(
      first: folders,
      second: messages,
      initialFraction: 0.3,
      minFirst: 200,
    );
  },
  'ExpressiveSheet': (context) {
    const filters = Text('Price, rating, distance');
    return _later(
      context,
      () => ExpressiveSheet.show<void>(
        context,
        title: 'Filters',
        builder: (context) => filters,
      ),
    );
  },
  'ExpressiveCalendar': (context) {
    final day = DateTime(2026, 3, 14);
    void setDay(DateTime value) {}
    return ExpressiveCalendar(
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      value: day,
      onChanged: setDay,
    );
  },
  'ExpressiveLinearProgressIndicator': (context) =>
      const ExpressiveLinearProgressIndicator(
        value: 0.4,
        semanticLabel: 'Upload',
      ),
  'ExpressiveMeter': (context) => const ExpressiveMeter(
    label: Text('Storage'),
    value: 148,
    limit: 200,
    note: Text('52 GB left'),
  ),
  'ExpressiveMeter.parts': (context) => ExpressiveMeter.parts(
    const [RawMeterPart('Photos', 84.2), RawMeterPart('Videos', 61)],
    label: const Text('Storage'),
    total: 256,
    freeLabel: 'Free',
    format: (value) => '$value GB',
  ),
  'ExpressiveSlideToConfirm': (context) => ExpressiveSlideToConfirm(
    label: r'Slide to pay $48.00',
    doneLabel: r'Paid $48.00',
    onConfirm: () {},
  ),
  'ExpressiveHoldToConfirm': (context) => ExpressiveHoldToConfirm(
    label: 'Hold to delete',
    isDestructiveAction: true,
    onConfirm: () {},
  ),
  'ExpressiveBoard': (context) => SizedBox(
    height: 400,
    child: ExpressiveBoard<String>(
      columns: const [
        RawBoardColumn(id: 'todo', label: 'To do', items: ['Order paper']),
        RawBoardColumn(id: 'done', label: 'Done', items: []),
      ],
      labelOf: (item) => item,
      itemBuilder: (context, item) => Text(item),
      onMove: (move) {},
    ),
  ),
  'ExpressiveSchedule': (context) => SizedBox(
    height: 600,
    child: ExpressiveSchedule<DateTime>(
      events: [DateTime(2027, 1, 5, 9)],
      slotOf: (start) =>
          RawScheduleSlot(start, start.add(const Duration(hours: 1))),
      labelOf: (start) => 'Review',
      onEventPressed: (start) {},
    ),
  ),
  'ExpressiveScheduleEvent': (context) {
    final bookings = [DateTime(2027, 1, 5, 9)];
    RawScheduleSlot slotOf(DateTime start) =>
        RawScheduleSlot(start, start.add(const Duration(hours: 1)));
    String labelOf(DateTime start) => 'Review';
    return SizedBox(
      height: 600,
      child: ExpressiveSchedule(
        events: bookings,
        slotOf: slotOf,
        labelOf: labelOf,
        eventBuilder: (context, event) =>
            ExpressiveScheduleEvent(event, tone: ExpressiveTone.success),
      ),
    );
  },
  'ExpressiveMentions': (context) {
    final comment = _own(RawMentionsController());
    return ExpressiveMentions(
      triggers: const [
        RawMentionTrigger(
          '@',
          label: 'People',
          options: [RawMentionOption('@Ada Lovelace')],
        ),
      ],
      child: ExpressiveTextArea(semanticLabel: 'Comment', controller: comment),
    );
  },
  'ExpressiveThumbnail': (context) => const AspectRatio(
    aspectRatio: 3 / 2,
    child: ExpressiveThumbnail(
      images: [
        RawViewerImage(
          AssetImage('images/walk.jpg'),
          title: 'A path through birch trees',
        ),
      ],
      index: 0,
    ),
  ),
  'showExpressiveImageViewer': (context) {
    final photos = [
      RawViewerImage.builder(
        (context) => const ColoredBox(color: Color(0xFF406080)),
        size: const Size(300, 200),
        title: 'Lake',
      ),
    ];
    return _later(
      context,
      () => showExpressiveImageViewer(
        context,
        images: photos,
        actionsBuilder: (context, index) => [
          ExpressiveIconButton(
            const Icon(ExpressiveSymbols.share),
            semanticLabel: 'Share',
            onPressed: () {},
          ),
        ],
      ),
    );
  },
  'ExpressiveCircularProgressIndicator': (context) =>
      const ExpressiveCircularProgressIndicator(semanticLabel: 'Syncing'),
  'ExpressiveStepProgress': (context) => const ExpressiveStepProgress(
    count: 3,
    currentStep: 1,
    labels: ['Cart', 'Address', 'Pay'],
  ),
  'ExpressiveScaffold': (context) {
    const sections = <Widget>[Text('Upcoming'), Text('Past')];
    return const ExpressiveScaffold(
      title: Text('Trips'),
      body: Column(children: sections),
    );
  },
  'ExpressiveCombobox.emptyBuilder': (context) =>
      const ExpressiveCombobox<String>(
        options: [],
        emptyBuilder: ExpressiveCombobox.noResults,
      ),
  'ExpressiveCheckbox': (context) {
    var done = false;
    return StatefulBuilder(
      builder: (context, setState) => ExpressiveCheckbox(
        value: done,
        onChanged: (v) => setState(() => done = v),
      ),
    );
  },
  'ExpressiveRadio': (context) {
    var plan = 'yearly';
    return StatefulBuilder(
      builder: (context, setState) => ExpressiveRadio(
        selected: plan == 'monthly',
        onPressed: () => setState(() => plan = 'monthly'),
      ),
    );
  },
  'ExpressiveRadioGroup': (context) {
    var plan = 'monthly';
    return StatefulBuilder(
      builder: (context, setState) => ExpressiveRadioGroup<String>(
        value: plan,
        onChanged: (v) => setState(() => plan = v),
        options: const [
          ExpressiveRadioOption(value: 'monthly', label: Text('Monthly')),
          ExpressiveRadioOption(value: 'yearly', label: Text('Yearly')),
        ],
      ),
    );
  },
  'ExpressivePaletteSwatch': (context) {
    final palettes = testPalettes;
    var paletteId = 'baseline';
    return StatefulBuilder(
      builder: (context, setState) => ExpressiveRadioGroup<String>(
        semanticLabel: 'Colour',
        value: paletteId,
        options: [
          for (final palette in palettes) // the app's, Baseline first
            ExpressiveRadioOption(
              value: palette.id,
              label: Text(palette.label),
              leading: ExpressivePaletteSwatch(palette),
            ),
        ],
        onChanged: (id) => setState(() => paletteId = id),
      ),
    );
  },
  'ExpressiveSwitch': (context) {
    var alerts = true;
    return StatefulBuilder(
      builder: (context, setState) => ExpressiveSwitch(
        value: alerts,
        onChanged: (v) => setState(() => alerts = v),
        checkedIcon: const Icon(ExpressiveSymbols.check),
      ),
    );
  },
  'ExpressiveCheckboxRow': (context) {
    var receipts = true;
    return StatefulBuilder(
      builder: (context, setState) => ExpressiveCheckboxRow(
        label: const Text('Email me receipts'),
        value: receipts,
        onChanged: (v) => setState(() => receipts = v),
      ),
    );
  },
  'ExpressiveFieldset': (context) {
    var messages = true;
    return StatefulBuilder(
      builder: (context, setState) {
        void setMessages(bool v) => setState(() => messages = v);
        return ExpressiveFieldset(
          labelText: 'Notify me',
          children: [
            ExpressiveSwitchRow(
              label: const Text('Messages'),
              value: messages,
              onChanged: setMessages,
              contentPadding: EdgeInsets.zero,
            ),
          ],
        );
      },
    );
  },
  'ExpressiveCheckboxGroup': (context) {
    var toppings = {'Basil'};
    return StatefulBuilder(
      builder: (context, setState) {
        void setToppings(Set<String> v) => setState(() => toppings = v);
        return ExpressiveCheckboxGroup<String>(
          labelText: 'Toppings',
          options: const ['Basil', 'Olives'],
          labelOf: (o) => o,
          value: toppings,
          onChanged: setToppings,
        );
      },
    );
  },
  'ExpressiveRadioRow': (context) {
    var plan = 'yearly';
    return StatefulBuilder(
      builder: (context, setState) => ExpressiveRadioRow(
        label: const Text('Monthly'),
        selected: plan == 'monthly',
        onPressed: () => setState(() => plan = 'monthly'),
      ),
    );
  },
  'ExpressiveSwitchRow': (context) {
    var calling = false;
    return StatefulBuilder(
      builder: (context, setState) => ExpressiveSwitchRow(
        label: const Text('Wi-Fi calling'),
        value: calling,
        onChanged: (v) => setState(() => calling = v),
      ),
    );
  },
  'showExpressiveBottomSheet': (context) => _later(
    context,
    () => showExpressiveBottomSheet<void>(
      context,
      builder: (context) => const ExpressiveListTile(title: Text('Share')),
    ),
  ),
  'ExpressiveSlider': (context) {
    var volume = 0.4;
    return StatefulBuilder(
      builder: (context, setState) => ExpressiveSlider(
        value: volume,
        onChanged: (v) => setState(() => volume = v),
      ),
    );
  },
  'ExpressiveVerticalSlider': (context) {
    var level = 0.6;
    return StatefulBuilder(
      builder: (context, setState) => SizedBox(
        height: 240,
        child: ExpressiveVerticalSlider(
          value: level,
          topToBottom: false,
          onChanged: (v) => setState(() => level = v),
        ),
      ),
    );
  },
  'ExpressiveRangeSlider': (context) {
    var low = 120.0;
    var high = 380.0;
    return StatefulBuilder(
      builder: (context, setState) => ExpressiveRangeSlider(
        start: low,
        end: high,
        min: 0,
        max: 500,
        onChanged: (s, e) => setState(() {
          low = s;
          high = e;
        }),
      ),
    );
  },
  'ExpressiveNumberField': (context) {
    var guests = 2;
    return StatefulBuilder(
      builder: (context, setState) => ExpressiveNumberField(
        value: guests,
        min: 1,
        max: 8,
        labelText: 'Guests',
        onChanged: (v) => setState(() => guests = v),
      ),
    );
  },
  'ExpressiveSplashScreenMark': (context) => const ExpressiveSplashScreenMark(
    wordmark: Text('Steady'),
    background: ExpressiveSplashScreenBackground.primary,
  ),
  'ExpressiveSplashScreenSource': (context) {
    final t = context.expressiveTheme;
    const bigBlock = SizedBox(width: 120, height: 120);
    return ExpressiveSplashScreenSource(
      corner: ExpressiveCorner.extraLarge,
      color: t.colors.primaryContainer,
      child: bigBlock,
    );
  },
  'ExpressiveSplashScreenAnchor': (context) {
    final t = context.expressiveTheme;
    void measure() {}
    return ExpressiveSplashScreenAnchor(
      corner: ExpressiveCorner.full,
      color: t.colors.primary,
      child: ExpressiveFilledButton(
        onPressed: measure,
        child: const Text('Measure now'),
      ),
    );
  },
  'ExpressiveSplashScreen': (context) {
    const session = (isRestoring: false);
    // The app builder's child, which Flutter types as nullable.
    Widget? splashChild() => const Text('Home');
    final child = splashChild();
    return ExpressiveSplashScreen(
      restoring: session.isRestoring,
      restoringLabel: 'Restoring your session',
      mark: const ExpressiveSplashScreenMark(wordmark: Text('Steady')),
      child: child!,
    );
  },
  'ExpressiveTable': (context) => const ExpressiveTable(
    columns: [
      ExpressiveTableColumn(Text('Plant'), flex: 2),
      ExpressiveTableColumn(Text('Water'), numeric: true),
    ],
    rows: [
      ExpressiveTableRow(['Fern', '200 ml']),
      ExpressiveTableRow(['Cactus', '50 ml']),
    ],
  ),
  'ExpressivePasswordField': (context) {
    final password = _own(TextEditingController());
    return ExpressivePasswordField(labelText: 'Password', controller: password);
  },
  'showExpressiveSnackBar': (context) {
    void undo() {}
    return _later(context, () {
      showExpressiveSnackBar(
        context,
        'Message archived',
        actionLabel: 'Undo',
        onAction: undo,
      );
    });
  },
  'ExpressiveBreadcrumb': (context) {
    void goHome() {}
    void goOrders() {}
    return ExpressiveBreadcrumb(
      items: [
        ExpressiveBreadcrumbItem(const Text('Home'), onPressed: goHome),
        ExpressiveBreadcrumbItem(const Text('Orders'), onPressed: goOrders),
        const ExpressiveBreadcrumbItem(Text('#1042')),
      ],
    );
  },
  'ExpressivePagination': (context) {
    var page = 1;
    return StatefulBuilder(
      builder: (context, setState) => ExpressivePagination(
        page: page,
        pageCount: 12,
        onChanged: (p) => setState(() => page = p),
      ),
    );
  },
  'ExpressiveIcon': (context) {
    const liked = true;
    return const ExpressiveIcon(
      ExpressiveSymbols.favorite,
      selected: liked,
      semanticLabel: 'Liked',
    );
  },
  'ExpressiveDensity': (context) => ExpressiveThemeData.baseline().copyWith(
    density: ExpressiveDensity.compact,
  ),
  'ExpressiveMotion.copyWith': (context) => context.expressiveTheme.motion
      .copyWith(scheme: ExpressiveMotionScheme.standard),
  'ExpressiveStyleScope': (context) {
    final resolved = ExpressiveStyleScope.maybeOf(context);
    final padding = resolved?.style.padding?.resolve(resolved.states);
    return padding;
  },
  'ExpressiveContentBorder': (context) {
    const border = ExpressiveContentBorder(
      ExpressiveMaterialShapeBorder(ExpressiveMaterialShape.cookie6Sided),
      inset: 12,
    );
    return border;
  },
  'ExpressiveThemeData.from': (context) {
    final theme = ExpressiveThemeData.from(seed: const Color(0xff00695c));
    final high = ExpressiveThemeData.from(
      seed: const Color(0xff00695c),
      contrastLevel: 1,
    );
    return ExpressiveTheme(
      data: theme,
      child: ExpressiveTheme(
        data: high,
        child: const ExpressiveFilledButton(child: Text('Save')),
      ),
    );
  },
  'ExpressiveThemeData.baseline': (context) {
    final day = ExpressiveThemeData.baseline();
    final highDark = ExpressiveThemeData.baseline(Brightness.dark, 1);
    return ExpressiveTheme(
      data: highDark,
      child: ExpressiveTheme(
        data: day,
        child: const ExpressiveFilledButton(child: Text('Save')),
      ),
    );
  },
  'ExpressiveHost.highContrastLight': (context) {
    const brand = Color(0xff00695c);
    const child = ExpressiveFilledButton(child: Text('Save'));
    return ExpressiveHost(
      theme: ExpressiveThemeData.from(seed: brand),
      highContrastTheme: ExpressiveThemeData.from(
        seed: brand,
        contrastLevel: 1,
      ),
      child: child,
    );
  },
  'ExpressiveHost.density': (context) {
    // The app builder's child.
    Widget app() => const ExpressiveFilledButton(child: Text('Save'));
    final child = app();
    return ExpressiveHost(density: ExpressiveDensity.compact, child: child);
  },
  'ExpressiveHost.platform': (context) {
    // The app builder's child.
    Widget app() => const ExpressiveFilledButton(child: Text('Save'));
    final child = app();
    return ExpressiveHost(platform: TargetPlatform.iOS, child: child);
  },
  'ExpressiveMediaTheme': (context) {
    // The feed the page shows: full-bleed video or photographs.
    const reel = ColoredBox(color: Color(0xFF000000));
    return const ExpressiveMediaTheme(
      child: ExpressiveScaffold(title: Text('Reel'), body: reel),
    );
  },
  'ExpressiveAppShell.branches': (context) {
    var index = 0;
    return StatefulBuilder(
      builder: (context, setState) => ExpressiveAppShell.branches(
        destinations: const [
          ExpressiveNavItem(Icon(ExpressiveSymbols.home), Text('Home')),
          ExpressiveNavItem(Icon(ExpressiveSymbols.search), Text('Search')),
          ExpressiveNavItem(Icon(ExpressiveSymbols.settings), Text('Settings')),
        ],
        selectedIndex: index,
        onDestinationSelected: (i) => setState(() => index = i),
        branches: [
          (context) => const HomePage(),
          (context) => const SearchPage(),
          (context) => const SettingsPage(),
        ],
      ),
    );
  },
  'ExpressiveTextTheme': (context) {
    final type = const ExpressiveTextTheme().copyWith(
      text: const RawTypeface(family: 'Inter'),
    );
    const world = ExpressiveTextTheme(
      text: RawTypeface(
        family: ExpressiveTextTheme.family,
        fallback: ['NotoSansJP', 'NotoSansArabic'],
        capHeight: 0.711,
      ),
    );
    return ExpressiveTheme(
      data: ExpressiveThemeData.baseline().copyWith(type: type),
      child: ExpressiveTheme(
        data: ExpressiveThemeData.baseline().copyWith(type: world),
        child: const ExpressiveFilledButton(child: Text('Save')),
      ),
    );
  },
  'ExpressiveComponentThemeData.layered': (context) {
    final pressedOnly = ExpressiveComponentThemeData(
      backgroundColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.pressed)
            ? const Color(0xff4f378b)
            : null,
      ),
    );
    final style = ExpressiveComponentThemeData.layered([
      pressedOnly,
      const ExpressiveComponentThemeData(
        backgroundColor: WidgetStatePropertyAll(Color(0xff6750a4)),
      ),
    ]);
    return ExpressiveFilledButton(
      onPressed: () {},
      style: style,
      child: const Text('Save'),
    );
  },
  'ExpressiveTheme': (context) => ExpressiveTheme(
    data: ExpressiveThemeData.baseline(Brightness.dark),
    child: const ExpressiveFilledButton(child: Text('Save')),
  ),
  'AnimatedExpressiveTheme': (context) {
    const seed = Color(0xFFC25A1F);
    return AnimatedExpressiveTheme(
      data: ExpressiveThemeData.from(seed: seed),
      child: const ExpressiveFilledButton(child: Text('Save')),
    );
  },
  // Round B parts (5.2.0).
  'ExpressiveRulerPicker': (context) {
    var weight = 72.0;
    return StatefulBuilder(
      builder: (context, setState) => ExpressiveRulerPicker(
        value: weight,
        min: 30,
        max: 200,
        label: 'Weight',
        valueFormat: const RawChartValueFormat(suffix: ' kg'),
        onChanged: (next) => setState(() => weight = next),
      ),
    );
  },
  'ExpressiveDialPicker': (context) {
    var celsius = 21.0;
    return StatefulBuilder(
      builder: (context, setState) => ExpressiveDialPicker(
        value: celsius,
        min: 10,
        max: 30,
        step: 0.5,
        label: 'Thermostat',
        valueFormat: const RawChartValueFormat(
          suffix: ' °C',
          fractionDigits: 1,
        ),
        onChanged: (next) => setState(() => celsius = next),
      ),
    );
  },
  'ExpressiveGauge': (context) => const ExpressiveGauge(
    value: 72,
    max: 120,
    high: 100,
    label: 'Speed',
    valueFormat: RawChartValueFormat(suffix: ' km/h'),
  ),
  'ExpressiveHeatmap': (context) => const ExpressiveHeatmap(
    semanticLabel: 'Commits',
    values: [
      [1, 0, 4],
      [2, 6, null],
    ],
    rowLabels: ['Mon', 'Tue'],
    columnLabels: ['9 AM', '10 AM', '11 AM'],
  ),
  'ExpressiveScatterChart': (context) => const ExpressiveScatterChart(
    semanticLabel: 'Height and weight',
    series: [
      RawChartSeries(
        label: 'Cats',
        points: [RawChartPoint(2.1, 3.9), RawChartPoint(2.6, 4.4)],
      ),
    ],
  ),
  'ExpressiveTour': (context) {
    final searchKey = GlobalKey();
    final screen = Center(
      child: SizedBox(key: searchKey, width: 80, height: 40),
    );
    int? step = 0;
    return StatefulBuilder(
      builder: (context, setState) => ExpressiveTour(
        steps: [
          ExpressiveTourStep(
            target: searchKey,
            title: 'Search',
            description: const Text('Find any note.'),
          ),
        ],
        step: step,
        onStepChanged: (s) => setState(() => step = s),
        child: screen,
      ),
    );
  },
  'ExpressiveTourStep': (context) {
    final searchKey = GlobalKey();
    return ExpressiveTour(
      steps: [
        ExpressiveTourStep(
          target: searchKey,
          title: 'Search',
          description: const Text('Find any note by its words.'),
        ),
      ],
      step: 0,
      onStepChanged: (_) {},
      child: Center(child: SizedBox(key: searchKey, width: 80, height: 40)),
    );
  },
  'ExpressivePhoneField': (context) {
    RawPhoneNumber? phone;
    return StatefulBuilder(
      builder: (context, setState) => ExpressivePhoneField(
        labelText: 'Phone',
        value: phone,
        onChanged: (value) => setState(() => phone = value),
      ),
    );
  },
  'ExpressivePhoneFormField': (context) {
    // ignore: unused_local_variable
    RawPhoneNumber? phone;
    return ExpressivePhoneFormField(
      labelText: 'Phone',
      validator: (number) => number == null ? 'Enter a phone number' : null,
      onSaved: (number) => phone = number,
    );
  },
  'ExpressiveMoneyField': (context) {
    RawMoney? rate;
    return StatefulBuilder(
      builder: (context, setState) => ExpressiveMoneyField(
        labelText: 'Hourly rate',
        value: rate,
        currencies: const ['EUR', 'USD'],
        onChanged: (value) => setState(() => rate = value),
      ),
    );
  },
  'ExpressiveMoneyFormField': (context) {
    // ignore: unused_local_variable
    RawMoney? rate;
    return ExpressiveMoneyFormField(
      labelText: 'Hourly rate',
      currencies: const ['EUR'],
      min: const RawMoney(100, 'EUR'),
      onSaved: (amount) => rate = amount,
    );
  },
  'ExpressiveTimeRangePicker': (context) {
    RawTimeRange? hours;
    return StatefulBuilder(
      builder: (context, setState) => ExpressiveTimeRangePicker(
        label: 'Opening hours',
        value: hours,
        onChanged: (next) => setState(() => hours = next),
      ),
    );
  },
  'ExpressiveDateTimePicker': (context) {
    DateTime? callAt;
    return StatefulBuilder(
      builder: (context, setState) => ExpressiveDateTimePicker(
        label: 'Call at',
        value: callAt,
        firstDate: DateTime(2026),
        lastDate: DateTime(2030),
        onChanged: (next) => setState(() => callAt = next),
      ),
    );
  },
};

// The examples that make an app, not a part: compiled, never run here.

/// ExpressiveThemeData's: an app wearing the baseline in the platform's
/// brightness.
Widget themedApp() => WidgetsApp(
  color: const Color(0xFF6750A4),
  builder: (context, child) => ExpressiveTheme(
    data: ExpressiveThemeData.baseline(
      MediaQuery.platformBrightnessOf(context),
    ),
    child: child!,
  ),
);

/// expressivePageTransitions's: an app on Flutter's own MaterialApp that
/// pushes with the look's transitions.
Widget pagedApp() => MaterialApp(
  theme: ThemeData(
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: expressivePageTransitions,
    ),
  ),
  builder: (context, child) =>
      ExpressiveTheme(data: ExpressiveThemeData.baseline(), child: child!),
);

/// expressiveFontFamily's: Roboto Flex loaded from the app's own bytes.
Future<void> loadOwnFont(Future<ByteData> bytes) async {
  final loader = FontLoader(expressiveFontFamily('RobotoFlex'))..addFont(bytes);
  await loader.load();
}

/// ExpressiveApp's: the smallest app.
void booksMain() {
  runApp(
    const ExpressiveApp(
      home: ExpressiveScaffold(
        topBar: ExpressiveAppBar(title: Text('Books')),
        body: ExpressiveListTile(title: Text('Stoner')),
      ),
    ),
  );
}

/// expressiveLoadFonts's: the fonts loaded into a widget test.
void fontTests() {
  setUpAll(expressiveLoadFonts);
}

/// A page.
class TripPage extends StatelessWidget {
  /// The page.
  const TripPage({super.key});

  @override
  Widget build(BuildContext context) => const ExpressiveScaffold(
    title: Text('Lisbon'),
    body: Text('Three days in May'),
  );
}

// ExpressiveLocalizations's: an app's text, the others in the language of the
// locale.
class AppTexts extends ExpressiveLocalizations {
  AppTexts(super.locale) : super.forLocale();

  @override
  String get tryAgain => 'Once more';
}

// Files whose examples are a library's head, not code to run: the parts
// library's imports. And the media slot the package carries as its own
// copy of ui_core_host's (internal, in no library): its example is
// ui_core_host's.
const Set<String> _heads = {
  'material_expressive_parts.dart',
  'media_slot.dart',
};

/// An Expressive app, its animations held still (a loader turns for ever).
Widget _app(Widget child) => WidgetsApp(
  color: const Color(0xFF000000),
  pageRouteBuilder: expressivePages,
  builder: (context, app) => ExpressiveHost(child: app!),
  home: ExpressiveScaffold(body: TickerMode(enabled: false, child: child)),
);

void main() {
  tearDown(() {
    for (final dispose in _disposers) {
      dispose();
    }
    _disposers.clear();
  });

  test("the texts' example keeps the others in the reader's language", () {
    final texts = AppTexts(const Locale('de'));
    expect(texts.tryAgain, 'Once more');
    expect(texts.cancel, 'Abbrechen');
    expect(texts.quantity, isNot(ExpressiveLocalizations.english.quantity));
  });

  testDocExamples(
    self: 'test/doc_examples_test.dart',
    examples: _examples,
    wrap: _app,
    skip: _heads,
    lib: [
      'lib/src/material_expressive',
      'lib/src/material_expressive',
    ].firstWhere((path) => Directory(path).existsSync()),
  );
}

/// An app's own token on the theme, for the extensions' examples.
class BrandTokens extends RawThemeExtension<BrandTokens> {
  const BrandTokens({required this.radius});

  final double radius;

  @override
  BrandTokens copyWith({double? radius}) =>
      BrandTokens(radius: radius ?? this.radius);

  @override
  BrandTokens lerp(BrandTokens? other, double t) => other == null
      ? this
      : BrandTokens(radius: radius + (other.radius - radius) * t);
}

/// A page pushed on a route, for the route's example.
class BookPage extends StatelessWidget {
  const BookPage({super.key});

  @override
  Widget build(BuildContext context) => const Text('Stoner');
}

/// A place's first page, for the shell's example.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) => const Text('Home');
}

/// A place's first page, for the shell's example.
class SearchPage extends StatelessWidget {
  const SearchPage({super.key});

  @override
  Widget build(BuildContext context) => const Text('Search');
}

/// A place's first page, for the shell's example.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) => const Text('Settings');
}
