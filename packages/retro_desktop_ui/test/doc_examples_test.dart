// Every example in the look's docs, compiled and run: an example that stops compiling fails analysis, one missing
// from here fails the first test, and each one builds in a Retro Desktop app without an exception. Written out from
// the examples in lib; an example changed in the docs changes here too.
// ignore_for_file: unused_local_variable — an example names values it shows, not all of which it uses.
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:retro_desktop_ui/retro_desktop_parts.dart';
// The look's own inventory, which no library exports: its example runs here all the same.
import 'package:retro_desktop_ui/src/retro_desktop/internal/inventory.dart';

import 'doc_examples.dart';

// What the examples name without making it, everywhere.
const Widget page = SizedBox();
const Widget child = SizedBox();

// A painter an example paints with.
class _Box extends RetroDesktopPixelPainter {
  const _Box();

  @override
  void paint(RetroDesktopPixelGrid px, Size size) {}

  @override
  bool shouldRepaint(_Box old) => false;
}

void main() {
  testDocExamples(
    self: 'test/doc_examples_test.dart',
    lib: 'lib/src/retro_desktop',
    skip: const {'fonts.dart'},
    wrap: (child) => MaterialApp(
      builder: (context, home) => RetroDesktopTheme(
        data: RetroDesktopThemeData.classic(),
        child: home!,
      ),
      home: child,
    ),
    examples: {
      'RetroDesktopPattern': (context) {
        final colors = RetroDesktopThemeData.classic().colors;
        return RetroDesktopThemeData(
          colors: colors,
          desktop: RetroDesktopPattern.bricks,
        );
      },
      'RetroDesktopDesk': (context) =>
          const RetroDesktopDesk(child: Center(child: Text('Nothing open'))),
      'RetroDesktopStrokes': (context) =>
          const RetroDesktopStrokes(regular: 2, heavy: 3),
      'RetroDesktopBorder': (context) => const RetroDesktopBorder(
        cuts: BorderRadius.only(
          topLeft: Radius.circular(4),
          bottomRight: Radius.circular(4),
        ),
      ),
      'RetroDesktopBevel': (context) =>
          const RetroDesktopBevel(depth: 2, hard: true, insetOnPress: true),
      'RetroDesktopTitleBar': (context) => const RetroDesktopTitleBar(
        finish: RetroDesktopTitleFinish.gradient,
        centerTitle: false,
        controls: RetroDesktopTitleControls.buttons,
      ),
      'RetroDesktopAppearance': (context) => RetroDesktopAppearance.platinum
          .copyWith(titleBar: RetroDesktopTitleBar.chisel),
      'RetroDesktopShapes': (context) =>
          RetroDesktopShapes.platinum.copyWith(button: const StadiumBorder()),
      'RetroDesktopShapes.styled': (context) =>
          RetroDesktopTheme.of(context).shapes.styled(
            null,
            RetroDesktopTheme.of(context).shapes.button,
            corners: const RawCorners(topStart: RawCorner.large),
          ),
      'RetroDesktopFocusRing': (context) => const RetroDesktopFocusRing(
        color: Color(0xFF000000),
        width: 3,
        gap: 2,
      ),
      'RetroDesktopWords': (context) => const RetroDesktopWords(
        Text('Save'),
        style: TextStyle(fontSize: 12),
        maxLines: 1,
      ),
      'retroDesktopPlainText': (context) =>
          retroDesktopPlainText(const Text('Save')) == 'Save',
      'retroDesktopWordsOr': (context) => retroDesktopWordsOr(null, 'Name'),
      'retroDesktopPartStyled': (context) => retroDesktopPartStyled(
        context,
        component: RetroDesktopTheme.of(context).ratingTheme,
        child: const Text('5'),
      ),
      'retroDesktopStyleSizes': (context) {
        const RetroDesktopStyle? style = null;
        final theme = RetroDesktopTheme.of(context);
        const Widget face = SizedBox();
        return ConstrainedBox(
          constraints: retroDesktopStyleSizes([
            style,
            theme.tagTheme,
          ], const {}),
          child: face,
        );
      },
      'retroDesktopShapeSet': (context) {
        const RetroDesktopStyle? style = null;
        final theme = RetroDesktopTheme.of(context);
        const states = <WidgetState>{};
        return retroDesktopShapeSet([style, theme.radioTheme], states);
      },
      'retroDesktopStyleBox': (context) {
        const RetroDesktopStyle? style = null;
        final theme = RetroDesktopTheme.of(context);
        const states = <WidgetState>{};
        return SizedBox.fromSize(
          size: retroDesktopStyleBox(
            [style, theme.radioTheme],
            states,
            const Size.square(18),
          ),
        );
      },
      'RetroDesktopTextStyles': (context) => const RetroDesktopTextStyles(
        body: TextStyle(fontSize: 15, height: 1.4),
      ),
      'RetroDesktopButton': (context) => RetroDesktopButton(
        const Text('Save'),
        isDefaultAction: true,
        onPressed: () {},
      ),
      'RetroDesktopLink': (context) =>
          RetroDesktopLink(const Text('Read more'), onPressed: () {}),
      'RetroDesktopButtonGroup': (context) => RetroDesktopButtonGroup(
        items: [
          RetroDesktopButtonGroupItem(
            icon: const Icon(RetroDesktopGlyphs.chevronLeft),
            tooltip: 'Back',
            onPressed: () {},
          ),
          RetroDesktopButtonGroupItem(
            icon: const Icon(RetroDesktopGlyphs.chevronRight),
            tooltip: 'Forward',
            onPressed: () {},
          ),
        ],
      ),
      'RetroDesktopToggleGroup': (context) => RetroDesktopToggleGroup<String>(
        values: const ['b', 'i', 'u'],
        selected: const {'b'},
        labelOf: (v) => v.toUpperCase(),
        multiple: true,
        onChanged: (_) {},
      ),
      'RetroDesktopSplitButton': (context) => RetroDesktopSplitButton(
        label: const Text('Save'),
        onPressed: () {},
        actions: [RawSplitAction(label: 'Save as…', onPressed: () {})],
      ),
      'RetroDesktopMotion': (context) => const RetroDesktopMotion(
        state: RawMotion.timed(
          duration: Duration(milliseconds: 100),
          curve: Curves.easeOut,
        ),
      ),
      'RetroDesktopGlyph': (context) => const RetroDesktopGlyph(RawGlyph.close),
      'RetroDesktopGlyphs.roles': (context) =>
          RetroDesktopThemeData.classic().copyWith(
            glyphs: const RawGlyphs.icons({
              RawGlyph.close: LucideIcons.circleX,
            }),
          ),
      'RetroDesktopPageRoute': (context) => RetroDesktopPageRoute<void>(
        builder: (context) => const Text('Project notes'),
      ),
      'RetroDesktopChart': (context) => const RetroDesktopChart(
        semanticLabel: 'Weekly activity',
        series: [
          RetroDesktopChartSeries('Visits', [12, 18, 9]),
        ],
        labels: ['Mon', 'Tue', 'Wed'],
      ),
      'RetroDesktopSparkline': (context) => const RetroDesktopSparkline(
        semanticLabel: 'Visits this week',
        values: [3, 5, 4, 8, 6, 9, 7],
      ),
      'RetroDesktopLineChart': (context) => const RetroDesktopLineChart(
        semanticLabel: 'Visits',
        series: [
          RetroDesktopChartSeries('Visits', [9, 15, 22, 12]),
        ],
        labels: ['Mon', 'Tue', 'Wed', 'Thu'],
      ),
      'RetroDesktopBarChart': (context) => const RetroDesktopBarChart(
        semanticLabel: 'Files',
        series: [
          RetroDesktopChartSeries('Documents', [4, 8, 6, 12]),
        ],
        labels: ['Mon', 'Tue', 'Wed', 'Thu'],
      ),
      'RetroDesktopAreaChart': (context) => const RetroDesktopAreaChart(
        semanticLabel: 'Disk used',
        series: [
          RetroDesktopChartSeries('Disk used', [12, 15, 21, 24, 30]),
        ],
        labels: ['Jan', 'Feb', 'Mar', 'Apr', 'May'],
      ),
      'RetroDesktopPieChart': (context) => const RetroDesktopPieChart(
        semanticLabel: 'Storage',
        series: [
          RetroDesktopChartSeries('Storage', [52, 28, 20]),
        ],
        labels: ['Documents', 'Pictures', 'Other'],
      ),
      'RetroDesktopSystemMark': (context) =>
          const RetroDesktopSystemMark(size: 24),
      'RetroDesktopNavigationBar': (context) => RetroDesktopNavigationBar(
        items: const [
          RetroDesktopNavItem(
            label: 'Files',
            short: 'Files',
            icon: Icon(RetroDesktopGlyphs.folder),
          ),
        ],
        onDestinationSelected: (_) {},
      ),
      'RetroDesktopDeskStrip': (context) => const RetroDesktopDeskStrip(
        items: [
          RetroDesktopStripItem(
            'Sunrise 07:22',
            icon: Icon(RetroDesktopGlyphs.sunrise),
            highlighted: true,
          ),
          RetroDesktopStripItem(
            'SW 24 km/h',
            icon: Icon(RetroDesktopGlyphs.wind),
          ),
        ],
      ),
      'RetroDesktopTab': (context) => const RetroDesktopTab(
        Icon(RetroDesktopGlyphs.calendarDays),
        'Today',
        ValueKey('open-today'),
      ),
      'RetroDesktopScaffold': (context) {
        const Widget hero = SizedBox();
        const Widget list = SizedBox();
        return const RetroDesktopScaffold(
          appBar: RetroDesktopAppBar(title: Text('Today')),
          body: RetroDesktopDesktop(
            active: 'Today',
            tiles: [
              RetroDesktopWindowColumn(
                span: 8,
                windows: [
                  RetroDesktopWindow(title: Text('Today'), child: hero),
                ],
              ),
              RetroDesktopWindowColumn(
                span: 4,
                windows: [
                  RetroDesktopWindow(title: Text('Recent'), child: list),
                ],
              ),
            ],
          ),
        );
      },
      'RetroDesktopBackButton': (context) =>
          RetroDesktopBackButton(onPressed: () => Navigator.maybePop(context)),
      'RetroDesktopAppBar': (context) => RetroDesktopAppBar(
        title: const Text('Build plan'),
        leading: RetroDesktopAppBar.autoLeading(
          context,
          key: const ValueKey('back'),
        ),
      ),
      'RetroDesktopMedia': (context) => const RetroDesktopMedia(
        slotId: 'workshop-bench',
        aspect: 4 / 3,
        semanticLabel: 'The bench',
      ),
      'RetroDesktopPictureCard': (context) {
        void open() {}
        return RetroDesktopPictureCard(
          slotId: 'item-1',
          title: const Text('First piece'),
          subtitle: const Text('Oak'),
          trailing: const RetroDesktopFlag(Text('new')),
          onPressed: open,
        );
      },
      'RetroDesktopLoadingState': (context) =>
          const RetroDesktopLoadingState(title: Text('Opening documents')),
      'RetroDesktopErrorState': (context) {
        void retry() {}
        return RetroDesktopErrorState(
          title: const Text('Could not load'),
          message: const Text('Check your connection.'),
          onRetry: retry,
        );
      },
      'SizedBox': (context) =>
          SizedBox(height: RetroDesktopChromeMetrics.targetOf(context)),
      'RetroDesktopStyle': (context) => const RetroDesktopStyle(
        fill: WidgetStatePropertyAll(Color(0xFFE0E0E0)),
      ),
      'RetroDesktopStyleOf': (context) {
        const RetroDesktopStyle? style = null;
        final theme = RetroDesktopTheme.of(context);
        const states = <WidgetState>{};
        return RetroDesktopStyleOf([style, theme.buttonTheme], states).fill;
      },
      'RetroDesktopIconButton': (context) => RetroDesktopIconButton(
        const Icon(RetroDesktopGlyphs.tag),
        semanticLabel: 'Tag',
        onPressed: () {},
      ),
      'RetroDesktopTriangleMark': (context) =>
          const RetroDesktopTriangleMark(AxisDirection.right),
      'RetroDesktopPopupButton': (context) => RetroDesktopPopupButton(
        const Text('Workshop'),
        icon: const Icon(RetroDesktopGlyphs.notebook),
        onPressed: () {},
      ),
      'RetroDesktopTextField': (context) => const RetroDesktopTextField(
        hintText: 'Search 40 notes',
        leading: Icon(RetroDesktopGlyphs.search),
        trailing: RetroDesktopKbd('/'),
      ),
      'RetroDesktopKbd': (context) => const RetroDesktopKbd('Ctrl+S'),
      'RetroDesktopCheckbox': (context) {
        bool? done = false;
        void setState(VoidCallback change) => change();
        return RetroDesktopCheckbox(
          value: done,
          onChanged: (v) => setState(() => done = v),
          semanticLabel: 'Option',
        );
      },
      'RetroDesktopCheckRow': (context) {
        var on = false;
        void setState(VoidCallback change) => change();
        return RetroDesktopCheckRow(
          label: const Text('Sync on start'),
          subtitle: 'Over any network',
          value: on,
          onChanged: (v) => setState(() => on = v),
        );
      },
      'RetroDesktopChip': (context) => RetroDesktopChip(
        const Text('walnut'),
        leading: const Text('#'),
        onPressed: () {},
      ),
      'RetroDesktopFlag': (context) =>
          const RetroDesktopFlag(Text('2 days late')),
      'RetroDesktopFlag with a glyph': (context) => const RetroDesktopFlag(
        Text('Overdue'),
        icon: Icon(RetroDesktopGlyphs.clock),
      ),
      'RetroDesktopShapes.onGrid': (context) => RetroDesktopTheme.of(context)
          .shapes
          .onGrid(
            const StadiumBorder(),
            RetroDesktopTheme.of(context).shapes.small,
          ),
      'RetroDesktopPriority': (context) => const RetroDesktopPriority(1),
      'RetroDesktopLinearProgressIndicator': (context) =>
          const RetroDesktopLinearProgressIndicator(
            value: .6,
            label: Text('Uploading files'),
          ),
      'RetroDesktopDisclosure': (context) {
        const Widget table = SizedBox();
        return const RetroDesktopDisclosure(
          subtitle: Text('18 parts'),
          title: Text('Cut list'),
          child: table,
        );
      },
      'RetroDesktopToaster': (context) {
        const Widget app = SizedBox();
        return const RetroDesktopToaster(child: app);
      },
      'RetroDesktopChoiceBox': (context) => RetroDesktopChoiceBox(
        onPressed: () {},
        selected: true,
        child: const Text('Today'),
      ),
      'RetroDesktopChoices': (context) => RetroDesktopChoices(
        options: const [
          RetroDesktopChoice('All'),
          RetroDesktopChoice('Near mint', subtitle: 'Sharp corners'),
        ],
        onChanged: (v) {},
        value: 'All',
      ),
      'RetroDesktopNumberField': (context) => RetroDesktopNumberField(
        value: 2,
        unit: 'coats',
        onChanged: (_) {
          (() {})();
        },
      ),
      'RetroDesktopGroupBox': (context) {
        const Widget list = SizedBox();
        return const RetroDesktopGroupBox(
          title: Text('Checklist'),
          icon: Icon(RetroDesktopGlyphs.listChecks),
          count: Text('6 of 10'),
          child: list,
        );
      },
      'RetroDesktopTabBar': (context) {
        const Widget list = SizedBox();
        return RetroDesktopTabBar(
          tabs: const [Text('Today'), Text('Later')],
          onChanged: (i) {},
          selectedIndex: 0,
          counts: const ['6', '5'],
          child: list,
        );
      },
      // A TextField stands on a Material.
      'TextField': (context) => Material(
        child: TextField(
          selectionControls: RetroDesktopTextSelectionControls.of(
            Theme.of(context).platform,
          ),
        ),
      ),
      'TextField 2': (context) => const Material(
        child: TextField(
          contextMenuBuilder: RetroDesktopTextContextMenu.editable,
        ),
      ),
      'RetroDesktopSearchField': (context) => RetroDesktopSearchField(
        hintText: 'Search documents',
        onChanged: (_) {},
      ),
      'RetroDesktopInputOtp': (context) => RetroDesktopInputOtp(
        labelText: 'Verification code',
        length: 6,
        onCompleted: (_) {},
      ),
      'RetroDesktopSelect': (context) => RetroDesktopSelect(
        labelText: 'Sort by',
        value: 'name',
        options: const [
          RetroDesktopOption('name', 'Name'),
          RetroDesktopOption('date', 'Date'),
        ],
        onChanged: (_) {},
      ),
      'RetroDesktopSwitch': (context) => RetroDesktopSwitch(
        value: true,
        semanticLabel: 'Notifications',
        onChanged: (_) {},
      ),
      'RetroDesktopSwitchRow': (context) => RetroDesktopSwitchRow(
        label: const Text('Notifications'),
        value: true,
        subtitle: 'Show desktop alerts',
        onChanged: (_) {},
      ),
      'RetroDesktopRadioGroup': (context) => RetroDesktopRadioGroup(
        labelText: 'Appearance',
        value: 'day',
        options: const [
          RetroDesktopRadio('day', 'Day'),
          RetroDesktopRadio('night', 'Night'),
        ],
        onChanged: (_) {},
      ),
      'RetroDesktopSegmentedButton': (context) => RetroDesktopSegmentedButton(
        label: const Text('View'),
        value: 'list',
        segments: const [
          RetroDesktopButtonSegment('list', 'List'),
          RetroDesktopButtonSegment('grid', 'Grid'),
        ],
        onChanged: (_) {},
      ),
      'RetroDesktopSlider': (context) => RetroDesktopSlider(
        label: const Text('Volume'),
        value: .5,
        onChanged: (_) {},
      ),
      'RetroDesktopTextArea': (context) => const RetroDesktopTextArea(
        labelText: 'Notes',
        hintText: 'Anything the courier should know',
        lines: 4,
      ),
      'RetroDesktopPasswordField': (context) =>
          RetroDesktopPasswordField(labelText: 'Password', onChanged: (_) {}),
      'RetroDesktopInputGroup': (context) => const RetroDesktopInputGroup(
        labelText: 'Site',
        prefix: 'https://',
        suffix: '.example.com',
        hintText: 'studio',
      ),
      'RetroDesktopCombobox': (context) => RetroDesktopCombobox<String>(
        labelText: 'Country',
        options: const ['Austria', 'Belgium', 'Chile'],
        onSelected: (_) {},
      ),
      'RetroDesktopFormField': (context) => const RetroDesktopFormField(
        labelText: 'Email',
        helperText: 'We send the receipt here',
        required: true,
        child: RetroDesktopTextField(hintText: 'name@example.com'),
      ),
      'Text': (context) => Text(RetroDesktopFormat.number(context, 1200)),
      'RetroDesktopFormat.mediumDate': (context) =>
          Text(RetroDesktopFormat.mediumDate(context, DateTime(2026, 10, 2))),
      'RetroDesktopDateField': (context) => StatefulBuilder(
        builder: (context, setState) {
          DateTime? started;
          return RetroDesktopDateField(
            labelText: 'Started',
            hintText: 'Not yet',
            value: started,
            onChanged: (day) => setState(() => started = day),
          );
        },
      ),
      'RetroDesktopWindowScope': (context) => const RetroDesktopWindowScope(
        active: true,
        compact: false,
        child: Text('Active pane'),
      ),
      'RetroDesktopWindow': (context) {
        const Widget list = SizedBox();
        return const RetroDesktopWindow(
          title: Text('Recent'),
          icon: Icon(RetroDesktopGlyphs.fileText),
          info: Text('6 of 40'),
          status: [Text('Synced')],
          child: RetroDesktopWell(child: list),
        );
      },
      'RetroDesktopWell': (context) {
        const rows = <Widget>[Text('One'), Text('Two')];
        return const RetroDesktopWell(child: RetroDesktopList(children: rows));
      },
      'RetroDesktopToolbar': (context) => RetroDesktopToolbar(
        children: [
          const Expanded(child: RetroDesktopTextField(hintText: 'Search')),
          RetroDesktopButton(
            const Text('New'),
            isDefaultAction: true,
            icon: const Icon(RetroDesktopGlyphs.plus),
            onPressed: () {},
          ),
        ],
      ),
      'RetroDesktopToolRule': (context) => const RetroDesktopToolRule(),
      'RetroDesktopToolNote': (context) => const RetroDesktopToolNote(
        'Synced',
        icon: Icon(RetroDesktopGlyphs.cloudCheck),
      ),
      'RetroDesktopDeskIcon': (context) {
        void open() {}
        void select() {}
        return RetroDesktopDeskIcon(
          'Documents',
          art: const RetroDesktopSystemMark(size: 40),
          selected: true,
          onPressed: select,
          onOpen: open,
        );
      },
      'RetroDesktopWindowShade': (context) {
        void open() {}
        return RetroDesktopWindowShade(
          title: const Text('Inbox · 18 open'),
          icon: const Icon(RetroDesktopGlyphs.inbox),
          onPressed: open,
        );
      },
      'RetroDesktopAlert': (context) => RetroDesktopAlert(
        icon: const Icon(RetroDesktopGlyphs.alarmClock),
        title: const Text('Due at 14:00'),
        body: const Text('The next step wants a warm room.'),
        meta: const Text('in 4 h'),
        actions: [
          RetroDesktopButton(const Text('Snooze'), onPressed: () {}),
          RetroDesktopButton(
            const Text('Open'),
            isDefaultAction: true,
            onPressed: () {},
          ),
        ],
      ),
      'RetroDesktopDesktop': (context) {
        const Widget list = SizedBox();
        const Widget other = SizedBox();
        return const RetroDesktopDesktop(
          active: 'Today',
          tiles: [
            RetroDesktopWindowColumn(
              span: 8,
              windows: [RetroDesktopWindow(title: Text('Today'), child: list)],
            ),
            RetroDesktopWindowColumn(
              span: 4,
              windows: [
                RetroDesktopWindow(title: Text('Recent'), child: other),
              ],
            ),
          ],
        );
      },
      'RetroDesktopText': (context) {
        final t = RetroDesktopTheme.of(context);
        return RetroDesktopText(
          'Read *The Lamp Room*, ch. 3 to 4',
          style: t.textTheme.row,
        );
      },
      'RetroDesktopEyebrow': (context) =>
          const RetroDesktopEyebrow('Good morning · 09:20'),
      'RetroDesktopHeadline': (context) =>
          const RetroDesktopHeadline('4 left today'),
      'RetroDesktopSectionHeader': (context) => const RetroDesktopSectionHeader(
        Text('Storage and sync'),
        subtitle: Text('All changes saved'),
        trailing: RetroDesktopButton(
          Text('Manage'),
          size: RetroDesktopButtonSize.small,
        ),
      ),
      'RetroDesktopPartHead': (context) => const RetroDesktopPartHead(
        Text('Next 12 hours'),
        subtitle: Text('sky, °C, rain %'),
        isExpanded: true,
      ),
      'RetroDesktopLabel': (context) => const RetroDesktopLabel('Notebook'),
      'RetroDesktopMonogram': (context) => const RetroDesktopMonogram('AC'),
      'RetroDesktopDataTable': (context) {
        final orders = RawDataTableController<Map<String, String>>(
          rows: const [
            {'id': '1', 'item': 'Chair'},
          ],
          columns: const [RawDataColumn(id: 'item', label: 'Item')],
        );
        addTearDown(orders.dispose);
        return RetroDesktopDataTable<Map<String, String>>(
          controller: orders,
          cellText: (row, column) => row[column.id] ?? '',
        );
      },
      'RetroDesktopScrollArea': (context) {
        const rows = <Widget>[Text('One'), Text('Two')];
        final scroll = ScrollController();
        addTearDown(scroll.dispose);
        return RetroDesktopScrollArea(
          controller: scroll,
          child: ListView(controller: scroll, children: rows),
        );
      },
      'RetroDesktopResizable': (context) {
        const Widget folders = SizedBox();
        const Widget files = SizedBox();
        return const RetroDesktopResizable(
          first: folders,
          second: files,
          minFirst: 160,
          minSecond: 240,
        );
      },
      'RetroDesktopReorderableListView': (context) {
        const steps = ['Sand', 'Prime', 'Paint'];
        return RetroDesktopReorderableListView<String>(
          items: steps,
          labelOf: (s) => s,
          itemBuilder: (context, s) => Text(s),
          onReorder: (from, to) {},
        );
      },
      'RetroDesktopTreeView': (context) {
        final tree = RawTreeController<String>(
          roots: const ['Documents'],
          childrenOf: (name) => const [],
        );
        addTearDown(tree.dispose);
        return RetroDesktopTreeView<String>(
          controller: tree,
          labelOf: (name) => name,
        );
      },
      'RetroDesktopTimeline': (context) => const RetroDesktopTimeline(
        entries: [
          RetroDesktopTimelineEntry('Ordered', time: '9:02', done: true),
          RetroDesktopTimelineEntry('Packed', current: true),
          RetroDesktopTimelineEntry('Delivered'),
        ],
      ),
      'RetroDesktopTag': (context) => const RetroDesktopTag(
        Text('Draft'),
        icon: Icon(RetroDesktopGlyphs.tag),
      ),
      'RetroDesktopStatusView': (context) => RetroDesktopStatusView(
        status: RetroDesktopStatus.error,
        title: const Text('Could not load'),
        onRetry: () {},
      ),
      'RetroDesktopUtility': (context) => const RetroDesktopUtility(
        'Synced 09:18',
        icon: Icon(RetroDesktopGlyphs.cloudCheck),
        highlighted: true,
      ),
      'RetroDesktopChromeScope': (context) => const RetroDesktopChromeScope(
        brand: 'Workspace',
        nav: [
          RetroDesktopNavItem(
            label: 'Files',
            short: 'Files',
            icon: Icon(RetroDesktopGlyphs.folder),
          ),
        ],
        active: 0,
        child: Text('Files'),
      ),
      'RetroDesktopHost': (context) =>
          const RetroDesktopHost(child: Text('Workspace')),
      'RetroDesktopHost 2': (context) => WidgetsApp(
        color: RetroDesktopThemeData.classic().colors.highlight,
        pageRouteBuilder: <T>(settings, builder) =>
            RetroDesktopPageRoute<T>(settings: settings, builder: builder),
        builder: (context, child) => RetroDesktopHost(child: child!),
        home: const Text('Shelf'),
      ),
      'RetroDesktopScrollBehavior': (context) => ScrollConfiguration(
        behavior: const RetroDesktopScrollBehavior(),
        child: ListView(children: const [Text('Stoner')]),
      ),
      'RetroDesktopApp': (context) => const RetroDesktopApp(
        title: 'Shelf',
        home: Center(child: Text('Stoner')),
      ),
      'RetroDesktopApp 2': (context) => const RetroDesktopApp(
        palette: RetroDesktopThemeData.defaultPalette,
        home: Text('Shelf'),
      ),
      'RetroDesktopPaletteSwatch': (context) =>
          const RetroDesktopPaletteSwatch(RetroDesktopThemeData.defaultPalette),
      'RetroDesktopThemeData': (context) => RetroDesktopThemeData(
        colors: RetroDesktopThemeData.classic().colors.copyWith(
          desktop: const Color(0xFF2F7F86),
        ),
      ),
      'RetroDesktopThemeData.fromPalette': (context) =>
          RetroDesktopThemeData.fromPalette(
            RetroDesktopThemeData.defaultPalette,
            Brightness.dark,
          ),
      'RetroDesktopAppAction': (context) {
        void add() {}
        return RetroDesktopNavigationBar(
          items: const [
            RetroDesktopNavItem(
              label: 'Files',
              short: 'Files',
              icon: Icon(RetroDesktopGlyphs.folder),
            ),
          ],
          onDestinationSelected: (_) {},
          action: RetroDesktopAppAction(
            icon: const Icon(RetroDesktopGlyphs.plus),
            label: 'Add',
            onPressed: add,
          ),
        );
      },
      'RetroDesktopAppShell': (context) {
        var place = 0;
        void setState(VoidCallback change) => change();
        return RetroDesktopAppShell.branches(
          brand: 'Shelf',
          destinations: const [
            RetroDesktopNavItem(
              label: 'Books',
              short: 'Books',
              icon: Icon(RetroDesktopGlyphs.folder),
            ),
            RetroDesktopNavItem(
              label: 'Settings',
              short: 'Settings',
              icon: Icon(RetroDesktopGlyphs.settings),
            ),
          ],
          selectedIndex: place,
          onDestinationSelected: (index) => setState(() => place = index),
          branches: [
            (context) => const Text('Books'),
            (context) => const Text('Settings'),
          ],
        );
      },
      'RetroDesktopPreview': (context) =>
          const RetroDesktopPreview(child: Text('A page preview')),
      'RetroDesktopScaffold 2': (context) => const RetroDesktopScaffold(
        scroll: false,
        appBar: RetroDesktopAppBar(title: Text('Components')),
        body: RetroDesktopInventoryGallery(),
      ),
      'RetroDesktopReach': (context) =>
          const RetroDesktopReach(child: Text('Reachable control')),
      'RetroDesktopFill': (context) => const RetroDesktopFill(
        maxWidth: 480,
        child: Text('Readable content'),
      ),
      'RetroDesktopColumn': (context) => const RetroDesktopColumn(
        gap: 12,
        children: [Text('First'), Text('Second')],
      ),
      'RetroDesktopEqualRow': (context) => const RetroDesktopEqualRow(
        flex: [1, 1],
        gap: 12,
        children: [Text('Left'), Text('Right')],
      ),
      'RetroDesktopRow': (context) => const RetroDesktopRow(
        spans: [1, 2],
        children: [Text('Label'), Text('Value')],
      ),
      'RetroDesktopFitRow': (context) => const RetroDesktopFitRow(
        fill: 0,
        children: [Text('A growing title'), Text('Detail')],
      ),
      'RetroDesktopAutoRow': (context) =>
          const RetroDesktopAutoRow(children: [Text('First'), Text('Second')]),
      'RetroDesktopGridOf': (context) => const RetroDesktopGridOf(
        columns: 2,
        children: [Text('First'), Text('Second')],
      ),
      'RetroDesktopSplit': (context) => RetroDesktopSplit(
        start: const Text('Main content'),
        end: const Text('Details'),
      ),
      'RetroDesktopBalancedText': (context) => RetroDesktopBalancedText(
        'A carefully balanced heading',
        style: RetroDesktopTheme.of(context).textTheme.head,
      ),
      'RetroDesktopBeside': (context) => RetroDesktopBeside(
        object: const Icon(RetroDesktopGlyphs.folder),
        child: const RetroDesktopDescriptionList([
          RetroDesktopFact('Holds', '1.4 GB'),
        ]),
      ),
      'MaterialApp': (context) {
        const Widget home = SizedBox();
        return const MaterialApp(
          localizationsDelegates: [RetroDesktopLocalizations.delegate],
          home: home,
        );
      },
      'RetroDesktopNavigationDrawer': (context) => RetroDesktopNavigationDrawer(
        items: const [
          RetroDesktopNavItem(
            label: 'Files',
            short: 'Files',
            icon: Icon(RetroDesktopGlyphs.folder),
          ),
        ],
        onDestinationSelected: (_) {},
      ),
      'RetroDesktopNavigationRail': (context) => RetroDesktopNavigationRail(
        items: const [
          RetroDesktopNavItem(
            label: 'Files',
            short: 'Files',
            icon: Icon(RetroDesktopGlyphs.folder),
          ),
        ],
        onDestinationSelected: (_) {},
      ),
      'RetroDesktopPageDots': (context) => RetroDesktopPageDots(
        count: 3,
        selectedIndex: 1,
        semanticLabel: 'Introduction pages',
        onChanged: (_) {},
      ),
      'RetroDesktopStepProgress': (context) => const RetroDesktopStepProgress(
        count: 4,
        currentStep: 1,
        name: 'Installation',
      ),
      'RetroDesktopDatePicker': (context) => RetroDesktopDatePicker(
        value: DateTime(2026, 11, 6),
        onChanged: (_) {},
      ),
      'RetroDesktopTimePicker': (context) => RetroDesktopTimePicker(
        value: const RetroDesktopTime(9, 30),
        onChanged: (_) {},
      ),
      'RetroDesktopRangeSlider': (context) => RetroDesktopRangeSlider(
        label: const Text('Price'),
        values: const RawRangeValues(20, 80),
        max: 100,
        onChanged: (_) {},
      ),
      'RetroDesktopColorPicker': (context) => RetroDesktopColorPicker(
        value: RetroDesktopTheme.of(context).colors.highlight,
        onChanged: (color) {},
      ),
      'RetroDesktopCalendar': (context) => RetroDesktopCalendar(
        firstDate: DateTime(2026),
        lastDate: DateTime(2027),
        value: DateTime(2026, 11, 6),
        onChanged: (day) {},
      ),
      'RetroDesktopDateRangePicker': (context) => RetroDesktopDateRangePicker(
        labelText: 'Stay',
        firstDate: DateTime(2026),
        lastDate: DateTime(2027),
        onChanged: (_) {},
      ),
      'RetroDesktopPixelPaint': (context) {
        const painter = _Box();
        return const RetroDesktopPixelPaint(
          painter: painter,
          child: SizedBox(width: 80, height: 40),
        );
      },
      'RetroDesktopPressable': (context) {
        const Widget tile = SizedBox();
        void open() {}
        return RetroDesktopPressable(
          label: 'Open',
          onPressed: open,
          child: tile,
        );
      },
      'RetroDesktopHighlight': (context) {
        const Widget face = SizedBox();
        return RetroDesktopHighlight(
          shape: RetroDesktopTheme.of(context).shapes.small,
          focused: true,
          child: face,
        );
      },
      'RetroDesktopDialog': (context) => const RetroDesktopDialog(
        title: Text('Save changes?'),
        message: Text('Your document has changed.'),
        actions: [
          RetroDesktopDialogAction(
            Text('Save'),
            value: true,
            isDefaultAction: true,
          ),
        ],
      ),
      'RetroDesktopBottomSheet': (context) => const RetroDesktopBottomSheet(
        title: Text('Details'),
        child: Text('Document details'),
      ),
      'RetroDesktopMenu': (context) => RetroDesktopMenu(
        semanticLabel: 'Document actions',
        items: const [
          RetroDesktopMenuItem('open', 'Open'),
          RetroDesktopMenuItem('rename', 'Rename'),
        ],
        onSelected: (_) {},
      ),
      'RetroDesktopTooltipFace': (context) =>
          const RetroDesktopTooltipFace(message: 'Save this document'),
      'RetroDesktopTooltip': (context) => RetroDesktopTooltip(
        message: 'Save this document',
        child: RetroDesktopButton(
          const Text('Save'),
          isDefaultAction: true,
          onPressed: () {},
        ),
      ),
      'RetroDesktopSnackBar': (context) => RetroDesktopSnackBar(
        const Text('Document saved'),
        actionLabel: const Text('Undo'),
        onAction: () {},
      ),
      'RetroDesktopMenuAnchor': (context) => RetroDesktopMenuAnchor(
        items: const [RetroDesktopMenuItem('open', 'Open')],
        builder: (context, open) =>
            RetroDesktopButton(const Text('Actions'), onPressed: open),
        onSelected: (_) {},
      ),
      'RetroDesktopDialogAction': (context) => const RetroDesktopDialogAction(
        Text('Save'),
        value: true,
        isDefaultAction: true,
      ),
      'RetroDesktopMenuBar': (context) => RetroDesktopMenuBar(
        menus: [
          RawMenuEntry(
            label: 'File',
            children: [
              RawMenuEntry(label: 'New', shortcut: 'Ctrl+N', onPressed: () {}),
            ],
          ),
        ],
      ),
      'RetroDesktopSheet': (context) {
        const Widget filters = SizedBox();
        return const RetroDesktopSheet(title: Text('Filters'), child: filters);
      },
      'RetroDesktopActionSheet': (context) => RetroDesktopActionSheet(
        title: const Text('Project notes'),
        actions: [
          RetroDesktopActionSheetAction('Duplicate', onPressed: () {}),
          RetroDesktopActionSheetAction(
            'Delete',
            destructive: true,
            onPressed: () {},
          ),
        ],
        cancelLabel: const Text('Cancel'),
        onCancel: () {},
      ),
      'RetroDesktopPopover': (context) => RetroDesktopPopover(
        label: const Text('Share'),
        content: (context) => const Text('Anyone with the link can view'),
      ),
      'RetroDesktopWell 2': (context) {
        const rows = <Widget>[Text('One'), Text('Two')];
        return const RetroDesktopWell(child: RetroDesktopList(children: rows));
      },
      'RetroDesktopListTile': (context) => RetroDesktopListTile(
        title: const Text('Port Linden'),
        subtitle: const Text('Cloudy'),
        figure: const Text('10°'),
        leading: const Icon(RetroDesktopGlyphs.cloud),
        onPressed: () {},
      ),
      'RetroDesktopTaskRow': (context) => RetroDesktopTaskRow(
        title: const Text('Renew the card'),
        subtitle: const Text('Home · due Tue'),
        overdue: '1 day late',
        priority: 3,
        onChanged: (v) {},
      ),
      'RetroDesktopDescriptionList': (context) =>
          const RetroDesktopDescriptionList([
            RetroDesktopFact(
              'Wind',
              'SW 24 km/h',
              icon: Icon(RetroDesktopGlyphs.wind),
            ),
          ], leaders: true),
      'RetroDesktopStats': (context) => const RetroDesktopStats([
        ('Open tasks', '18', null),
        ('Rain today', '6.4', 'mm'),
      ]),
      'RetroDesktopReadings': (context) => const RetroDesktopReadings([
        ('High', '11°', null),
        ('Rain today', '6.4', 'mm'),
      ]),
      'RetroDesktopMeasures': (context) => const RetroDesktopMeasures([
        ('PM2.5', '6', 'µg/m³'),
        ('NO₂', '17', 'µg/m³'),
      ]),
      'RetroDesktopSections': (context) {
        const Widget gauge = SizedBox();
        const Widget tree = SizedBox();
        return const RetroDesktopSections(
          children: [
            RetroDesktopSectionHeader(Text('Storage')),
            gauge,
            RetroDesktopDivider.etched(),
            tree,
          ],
        );
      },
      'RetroDesktopAvatar': (context) =>
          const RetroDesktopAvatar('AL', name: 'Alex Lee'),
      'RetroDesktopAvatarGroup': (context) => const RetroDesktopAvatarGroup(
        children: [
          RetroDesktopAvatar('AL', name: 'Alex Lee'),
          RetroDesktopAvatar('JM', name: 'Jo Morgan'),
        ],
      ),
      'RetroDesktopPicture': (context) => const RetroDesktopPicture(
        semanticLabel: 'Document preview',
        child: Text('Preview'),
      ),
      'RetroDesktopSurface': (context) =>
          const RetroDesktopSurface(child: Text('A desktop plate')),
      'RetroDesktopCard': (context) => const RetroDesktopCard(
        title: Text('Documents'),
        child: Text('Three documents'),
      ),
      'RetroDesktopListSection': (context) => const RetroDesktopListSection(
        title: Text('Preferences'),
        children: [
          RetroDesktopListTile(title: Text('Appearance')),
          RetroDesktopListTile(title: Text('Notifications')),
        ],
      ),
      'RetroDesktopDivider': (context) =>
          const RetroDesktopDivider(indent: 12, endIndent: 12),
      'RetroDesktopAmount': (context) => const RetroDesktopAmount(
        '42',
        label: Text('Storage used'),
        unit: Text('MB'),
      ),
      'RetroDesktopMeter': (context) =>
          const RetroDesktopMeter(label: Text('Storage used'), value: .65),
      'RetroDesktopThumbGauge': (context) =>
          const RetroDesktopThumbGauge(share: .28),
      'RetroDesktopGaugeBlock': (context) => const RetroDesktopGaugeBlock(
        value: '1.38 GB',
        of: 'of 5 GB',
        share: .28,
        endLabel: Text('28%'),
        footStart: Text('Used'),
        footEnd: Text('3.62 GB free'),
      ),
      'RetroDesktopMonthHead': (context) => RetroDesktopMonthHead(
        const Text('November 2026'),
        onPrevious: () {},
        onToday: () {},
        onNext: () {},
      ),
      'RetroDesktopMonthGrid': (context) => const RetroDesktopMonthGrid(
        year: 2026,
        month: 11,
        today: 11,
        days: {
          11: RetroDesktopDayMarks(remaining: 4, completed: 1),
          9: RetroDesktopDayMarks(remaining: 1, overdue: true),
        },
      ),
      'RetroDesktopLegend': (context) => const RetroDesktopLegend([
        (RetroDesktopLegendMark.solid, 'open'),
        (RetroDesktopLegendMark.outline, 'done'),
      ]),
      'RetroDesktopPixelSky': (context) => const RetroDesktopPixelSky(
        kinds: [
          RetroDesktopSkyCondition.rain,
          RetroDesktopSkyCondition.cloud,
          RetroDesktopSkyCondition.sun,
        ],
        height: 72,
      ),
      'RetroDesktopHourStrip': (context) => const RetroDesktopHourStrip(
        hours: [
          RetroDesktopHour(
            label: 'Now',
            icon: Icon(RetroDesktopGlyphs.cloudRain),
            value: 8,
            reading: '8°',
            kind: RetroDesktopSkyCondition.rain,
            share: .6,
            shareLabel: '60',
          ),
        ],
      ),
      'RetroDesktopRangeShape': (context) => const RetroDesktopRangeShape(
        days: [
          RetroDesktopDayRange(
            weekday: 'Mon',
            date: '16',
            icon: Icon(RetroDesktopGlyphs.cloudRain),
            low: 7,
            high: 12,
            share: .95,
            warn: true,
          ),
        ],
        keyLabel: Text('Rain chance, rain mm'),
        dry: Text('dry'),
        wet: Text('wet'),
      ),
      'RetroDesktopHatchBars': (context) => const RetroDesktopHatchBars(
        values: [.8, 1.4, 0, 0],
        max: 1.5,
        axis: ['1.5', '1.0', '0.5', '0'],
        labels: ['09', '', '', '12'],
        notes: [RetroDesktopBarNote(1, '1.4 at 10:00')],
      ),
      'RetroDesktopDayBars': (context) => const RetroDesktopDayBars(
        values: [41, 52, 47],
        labels: ['Thu\n5', 'Fri\n6', 'Sat\n7'],
        limit: 50,
        max: 62,
      ),
      'RetroDesktopScaleBar': (context) => const RetroDesktopScaleBar(
        at: .14,
        bands: ['Good\n0–50', 'Fair\n51–100', 'Poor\n101+'],
        fine: '* for sensitive groups',
      ),
      'RetroDesktopSpanBar': (context) => const RetroDesktopSpanBar(
        from: .31,
        to: .68,
        at: .39,
        fromLabel: Text('07:22'),
        toLabel: Text('16:21'),
        startLabel: Text('00'),
        endLabel: Text('24'),
      ),
      'RetroDesktopEmpty': (context) => const RetroDesktopEmpty(
        title: Text('Nothing here yet'),
        body: Text('Notes you file here show up in this window.'),
      ),
      'RetroDesktopListTable': (context) => const RetroDesktopListTable(
        columns: [
          RetroDesktopListTableColumn('Name'),
          RetroDesktopListTableColumn('Edited', width: 100, sorted: true),
        ],
        rows: [
          RetroDesktopListTableRow(
            title: 'A note',
            subtitle: 'Where it is',
            cells: [('09:14', 'today')],
          ),
        ],
        total: 40,
      ),
      'RetroDesktopTable': (context) => const RetroDesktopTable(
        columns: [
          RetroDesktopTableColumn('Part'),
          RetroDesktopTableColumn('Qty', width: 40, figures: true),
        ],
        rows: [
          ['Leg', '4'],
          ['Wedge', '8'],
        ],
        total: ['Total', '12'],
      ),
      'RetroDesktopFolderGrid': (context) => const RetroDesktopFolderGrid(
        items: [
          RetroDesktopFolder(
            'Workshop',
            icon: Icon(RetroDesktopGlyphs.hammer),
            subtitle: '9 notes',
            selected: true,
          ),
        ],
      ),
      'RetroDesktopFileGrid': (context) => const RetroDesktopFileGrid(
        items: [RetroDesktopFile('plan.pdf', kind: 'PDF', subtitle: '2 pages')],
      ),
      'RetroDesktopTreeBars': (context) => const RetroDesktopTreeBars(
        rows: [
          RetroDesktopTreeRow(
            'Pictures',
            '538 MB',
            share: .39,
            isExpanded: true,
          ),
          RetroDesktopTreeRow('Scans', '412 MB', share: .3, level: 1),
        ],
        totalName: Text('Total'),
        total: '950 MB',
      ),
      'RetroDesktopChecklist': (context) => const RetroDesktopChecklist(
        title: Text('Checklist'),
        items: [
          RetroDesktopCheckItem('Cut the legs', value: true),
          RetroDesktopCheckItem(
            'Glue up',
            isCurrent: true,
            chips: ['today 14:00'],
            selectedChip: 'today 14:00',
          ),
        ],
      ),
      'RetroDesktopDocument': (context) => const RetroDesktopDocument(
        path: ['Notes', 'Workshop'],
        title: Text('Build plan'),
        meta: [('Edited', 'today 09:14')],
        tags: ['walnut'],
        paragraphs: ['Seat first, then the legs.'],
      ),
      'RetroDesktopDayTile': (context) => const RetroDesktopDayTile(
        month: Text('NOV'),
        year: '2026',
        day: '11',
        weekday: Text('Wednesday'),
      ),
      'RetroDesktopBigFigure': (context) =>
          const RetroDesktopBigFigure('8', unit: Text('°')),
      'RetroDesktopHeroHeader': (context) => const RetroDesktopHeroHeader(
        object: RetroDesktopDayTile(month: Text('NOV'), day: '11'),
        eyebrow: Text('Good morning'),
        title: Text('4 left today'),
        progress: .2,
        progressLabel: '1 of 5 done',
        stats: [('Open', '18', null)],
      ),
      'RetroDesktopFigureHero': (context) => const RetroDesktopFigureHero(
        value: '8',
        unit: Text('°'),
        title: Text('Showers'),
        subtitle: Text('Clearing by 14:00'),
        reads: [('High', '11°', null)],
        summary: 'Dry and bright from 14:00.',
      ),
      'RetroDesktopReadingHead': (context) => const RetroDesktopReadingHead(
        value: '28',
        title: Text('Good'),
        subtitle: Text('Main pollutant: ozone.'),
      ),
      'RetroDesktopBanner': (context) => const RetroDesktopBanner(
        title: Text('Saved'),
        message: Text('Your changes are ready.'),
        tone: RetroDesktopTone.success,
      ),
      'RetroDesktopBadge': (context) =>
          const RetroDesktopBadge(3, semanticLabel: 'Unread messages'),
      'RetroDesktopCircularProgressIndicator': (context) =>
          const RetroDesktopCircularProgressIndicator(
            value: .6,
            semanticLabel: 'Upload',
          ),
      'RetroDesktopSkeleton': (context) => const RetroDesktopSkeleton(
        lines: 3,
        semanticLabel: 'Loading messages',
      ),
      'RetroDesktopSuccessState': (context) {
        const Widget files = SizedBox();
        return const RetroDesktopSuccessState(
          title: Text('All done'),
          message: Text('Your files are saved.'),
        );
      },
      'RetroDesktopEmptyState': (context) => const RetroDesktopEmptyState(
        title: Text('No documents'),
        message: Text('Create a document to get started.'),
      ),
      'PageTransitionsTheme': (context) =>
          const PageTransitionsTheme(builders: retroDesktopPageTransitions),
      'RetroDesktopTheme': (context) =>
          RetroDesktopTheme(data: RetroDesktopThemeData.classic(), child: page),
      'AnimatedRetroDesktopTheme': (context) => AnimatedRetroDesktopTheme(
        data: RetroDesktopThemeData.classic(Brightness.dark),
        child: page,
      ),
      'RetroDesktopOnHighlight': (context) =>
          const RetroDesktopOnHighlight(child: Text('Selected item')),
      'Padding': (context) => const Padding(
        padding: EdgeInsets.all(RetroDesktopSpacing.s6),
        child: child,
      ),
      'RetroDesktopBreadcrumb': (context) => RetroDesktopBreadcrumb(
        items: [
          RetroDesktopBreadcrumbItem('Everything', onPressed: () {}),
          const RetroDesktopBreadcrumbItem('Letters'),
        ],
      ),
      'RetroDesktopPagination': (context) =>
          RetroDesktopPagination(count: 12, page: 3, onChanged: (_) {}),
      'RetroDesktopRating': (context) => RetroDesktopRating(
        semanticLabel: 'Your rating',
        value: 4,
        onChanged: (_) {},
      ),
      'RetroDesktopFileUpload': (context) => RetroDesktopFileUpload(
        semanticLabel: 'Attachments',
        onChoose: () {},
        files: const ['notes.txt'],
      ),
    },
  );
}
