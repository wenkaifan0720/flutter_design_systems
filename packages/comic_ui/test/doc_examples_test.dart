// Every doc example in the package's lib, compiled and run (ui_core's testDocExamples). Each `/// Example:` (and
// each fenced dart block) is written out below as the body of an entry, so an example that stops compiling fails
// analysis; the first test fails when lib has an example this file lacks; the rest build each widget example in a
// Comic app. An example's free names (a theme `t`, a callback, the caller's controller) are made first, as the
// docs say the caller has them; one that would leave the test (a network picture, an app of its own, a dialog it
// raises at once) is compiled and not run.
// ignore_for_file: unused_local_variable
import 'dart:io' show Directory;
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart' show FontLoader, LogicalKeyboardKey;
import 'package:flutter_test/flutter_test.dart';
import 'package:comic_ui/comic_ui.dart';
// The parts library's own (kept out of the barrel), which its docs show.
import 'package:comic_ui/src/comic/balloons.dart';
import 'package:comic_ui/src/comic/frames.dart';
import 'package:comic_ui/src/comic/layout.dart';
import 'package:comic_ui/src/comic/press.dart';
import 'package:comic_ui/src/comic/styled.dart';

import 'doc_examples.dart';

/// What the caller made for an example, disposed once its tree is gone.
final List<VoidCallback> _disposers = [];

T _own<T extends ChangeNotifier>(T value) {
  _disposers.add(value.dispose);
  return value;
}

/// The page an app's example shows.
class IssuePage extends StatelessWidget {
  /// The page.
  const IssuePage({super.key});

  @override
  Widget build(BuildContext context) => const SizedBox();
}

class IssueRoute<T> extends RawDialogRoute<T> with ComicScreenedRoute<T> {
  IssueRoute({required super.pageBuilder})
    : super(barrierColor: null, barrierLabel: 'Close');
  @override
  Color? get screenColor => const Color(0x99000000);
}

final Map<String, DocExample> _examples = {
  'ComicLink': (context) {
    void open([Object? a, Object? b]) {}
    return ComicLink(const Text('Read the issue'), onPressed: open);
  },
  'ComicBalloon': (context) => const ComicBalloon(
    Text('Bringing the first-aid kit.'),
    by: Text('Pat, 09:20'),
  ),
  'ComicThought': (context) => const ComicThought(Text('Who has the tent?')),
  'ComicBurstLedger': (context) =>
      const ComicBurstLedger(child: ComicBurst(number: '12')),
  'ComicBurst': (context) =>
      const ComicBurst(number: '23', over: 'In', under: 'days!'),
  'ComicPop': (context) => const ComicPop('4', width: 40, height: 34),
  'ComicStamp': (context) => const ComicStamp('Paid'),
  'ComicPaletteSwatch': (context) {
    const saved = 'offset';
    const ownPalettes = <RawNamedPalette>[];
    void choose(String? id) {}
    return ComicRadioGroup<String>(
      labelText: 'Palette',
      options: [
        for (final palette in [ComicThemeData.defaultPalette, ...ownPalettes])
          ComicRadio(
            palette.id,
            palette.label,
            leading: ComicPaletteSwatch(palette),
          ),
      ],
      groupValue: saved,
      onChanged: choose,
    );
  },
  'ComicChart': (context) => const ComicChart(
    semanticLabel: 'Weekly pages',
    series: [
      ComicChartSeries('Pages', [12, 18, 16]),
    ],
  ),
  'ComicLineChart': (context) => const ComicLineChart(
    semanticLabel: 'Pages read',
    labels: ['Mon', 'Tue', 'Wed'],
    series: [
      ComicChartSeries('You', [12, 18, 16]),
    ],
  ),
  'ComicAreaChart': (context) => const ComicAreaChart(
    semanticLabel: 'Visitors',
    labels: ['Wk 1', 'Wk 2'],
    series: [
      ComicChartSeries('Visitors', [310, 402]),
    ],
  ),
  'ComicBarChart': (context) => const ComicBarChart(
    semanticLabel: 'Orders',
    labels: ['Wk 1', 'Wk 2'],
    series: [
      ComicChartSeries('Online', [42, 51]),
    ],
  ),
  'ComicSparkline': (context) => const ComicSparkline(
    semanticLabel: 'Sales this week',
    values: [3, 5, 4, 8, 7],
  ),
  'ComicLogo': (context) => const ComicLogo('Saucepot!'),
  'ComicGroupChip': (context) => ComicGroupChip(
    'The Six',
    people: const [ComicPerson(initials: 'AB', size: 26)],
    onPressed: () {},
  ),
  'ComicNavigationBar': (context) {
    void select([Object? a, Object? b]) {}
    return ComicNavigationBar(
      destinations: const [
        ComicNavItem(
          label: 'Home',
          short: 'Home',
          icon: Icon(ComicGlyphs.house),
        ),
      ],
      selectedIndex: 0,
      onDestinationSelected: select,
    );
  },
  'ComicAppShell': (context) {
    var place = 0;
    void setState(VoidCallback change) => change();
    return ComicAppShell.branches(
      destinations: const [
        ComicNavItem(
          label: 'Home',
          short: 'Home',
          icon: Icon(ComicGlyphs.house),
        ),
        ComicNavItem(
          label: 'Alerts',
          short: 'Alerts',
          icon: Icon(ComicGlyphs.bell),
        ),
      ],
      selectedIndex: place,
      onDestinationSelected: (index) => setState(() => place = index),
      branches: [
        (context) => const Text('Home'),
        (context) => const Text('Alerts'),
      ],
    );
  },
  'ComicAppAction': (context) {
    void add() {}
    return ComicNavigationBar(
      destinations: const [
        ComicNavItem(
          label: 'Home',
          short: 'Home',
          icon: Icon(ComicGlyphs.house),
        ),
      ],
      action: ComicAppAction(
        icon: const Icon(ComicGlyphs.plus),
        label: 'Add',
        onPressed: add,
      ),
    );
  },
  'ComicThemeData (palette)': (context) => ComicTheme(
    data: ComicThemeData(
      palette: ComicThemeData.defaultPalette,
      brightness: Brightness.dark,
    ),
    child: const Text('Offset by night'),
  ),
  'ComicHost (palette)': (context) => WidgetsApp(
    color: ComicThemeData.defaultPalette.swatches.first,
    pageRouteBuilder: <T>(settings, builder) =>
        ComicPageRoute<T>(settings: settings, builder: builder),
    builder: (context, child) =>
        ComicHost(palette: ComicThemeData.defaultPalette, child: child!),
    home: const Text('Home'),
  ),
  'ComicThemeData.defaultPalette': (context) => const ComicApp(
    palette: ComicThemeData.defaultPalette,
    home: Text('Shelf'),
  ),
  'ComicThemeData.fromPalette': (context) => ComicThemeData.fromPalette(
    ComicThemeData.defaultPalette,
    Brightness.dark,
  ),
  'ComicApp': (context) => const ComicApp(
    home: ComicScaffold(
      topBar: ComicAppBar(title: Text('Books')),
      body: Text('Stoner'),
    ),
  ),
  'ComicDevice': (context) => ComicApp(
    device: ComicDevice.adaptive(context),
    home: const Text('Books'),
  ),
  'ComicPageRoute': (context) {
    void example() {
      Navigator.of(context).push(
        ComicPageRoute<void>(
          builder: (context) => const ComicScaffold(
            topBar: ComicAppBar(title: Text('Stoner')),
            body: Text('John Williams'),
          ),
        ),
      );
    }

    return example;
  },
  'ComicScaffold': (context) {
    const a = Text('A');
    const b = Text('B');
    return const ComicScaffold(
      topBar: ComicAppBar(title: Text('Your stay')),
      body: ComicSections(
        children: [
          ComicTier(children: [a, b]),
        ],
      ),
    );
  },
  'ComicSections': (context) {
    const a = Text('A');
    const b = Text('B');
    const c = Text('C');
    const d = Text('D');
    const e = Text('E');
    return const ComicSections(
      children: [
        ComicTier(children: [a, b]),
        ComicSectionHeader(Text('Coming up')),
        ComicTier(children: [c, d, e]),
      ],
    );
  },
  'ComicBackButton': (context) =>
      ComicBackButton(onPressed: () => Navigator.of(context).maybePop()),
  'ComicAppBar': (context) => ComicAppBar(
    title: const Text('The plan'),
    leading: ComicAppBar.autoLeading(context, key: const ValueKey('back')),
    actions: [
      const ComicIconButton(Icon(ComicGlyphs.share2), semanticLabel: 'Share'),
    ],
  ),
  'ComicMedia': (context) => const ComicMedia(
    image: AssetImage('images/first.png'),
    aspect: 1,
    semanticLabel: 'First piece',
  ),
  'ComicPictureCard': (context) => ComicPictureCard(
    image: const AssetImage('images/first.png'),
    title: const Text('First piece'),
    subtitle: const Text('Kind A'),
    trailing: const ComicTag(Text('New')),
    onPressed: () {},
  ),
  'ComicLoadingState': (context) =>
      const ComicLoadingState(semanticLabel: 'Loading issue'),
  'ComicErrorState': (context) => ComicErrorState(
    title: const Text('Could not load'),
    message: const Text('Check your connection.'),
    onRetry: () {},
  ),
  'ComicChip': (context) => ComicChip(
    const Text('Jazz'),
    onPressed: () {},
    style: ComicStyle(
      shape: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.pressed)
            ? const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(8)),
              )
            : const RoundedRectangleBorder(),
      ),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: 20),
      ),
    ),
  ),
  'ComicButton': (context) => ComicButton.filled(
    icon: const Icon(ComicGlyphs.plus),
    onPressed: () {},
    child: const Text('New plan'),
  ),
  'ComicIconButton': (context) => ComicIconButton(
    const Icon(ComicGlyphs.bell),
    semanticLabel: 'Alerts',
    onPressed: () {},
  ),
  'ComicTextField': (context) =>
      ComicTextField(hintText: 'Your name', onChanged: (text) {}),
  'ComicSendButton': (context) => ComicSendButton(onPressed: () {}),
  'ComicSelectField': (context) => ComicSelectField(
    labelText: 'Account',
    value: 'Current ··3108',
    helperText: 'Change',
    onPressed: () {},
  ),
  'ComicDateField': (context) {
    DateTime? started;
    void setState(VoidCallback change) => change();
    return ComicDateField(
      labelText: 'Started',
      value: started,
      onChanged: (day) => setState(() => started = day),
    );
  },
  'ComicChip (2)': (context) =>
      ComicChip(const Text('Fish'), selected: true, onPressed: () {}),
  'ComicCheckbox': (context) => ComicCheckbox(
    semanticLabel: 'Keep issue',
    value: true,
    onChanged: (v) {},
  ),
  'ComicChoiceBox': (context) => ComicChoiceBox(
    selected: true,
    onPressed: () {},
    child: const Text('Mild'),
  ),
  'ComicChoices': (context) => ComicChoices(
    options: const [
      ComicChoice('All'),
      ComicChoice('Mild', note: 'For everyone'),
    ],
    value: 'All',
    onChanged: (v) {},
  ),
  'ComicNumberField': (context) =>
      ComicNumberField(value: 6, unit: 'servings', onChanged: (_) {}),
  'ComicSwitch': (context) {
    var on = true;
    void setState(VoidCallback fn) => fn();
    return ComicSwitch(value: on, onChanged: (v) => setState(() => on = v));
  },
  'RawTextField': (context) => RawTextField(
    selectionControls: ComicTextSelectionControls.forPlatform(
      defaultTargetPlatform,
    ),
  ),
  'RawTextField (2)': (context) =>
      const RawTextField(contextMenuBuilder: ComicTextContextMenu.editable),
  'RawTextField (3)': (context) => const RawTextField(
    magnifierConfiguration: ComicTextMagnifier.configuration,
  ),
  'ComicTextArea': (context) {
    void save([Object? a, Object? b]) {}
    return ComicTextArea(labelText: 'Notes', onChanged: save);
  },
  'ComicSearchField': (context) {
    void search([Object? a, Object? b]) {}
    return ComicSearchField(hintText: 'Search issues', onChanged: search);
  },
  'ComicSelect': (context) {
    void change([Object? a, Object? b]) {}
    return ComicSelect<String>(
      labelText: 'Format',
      options: const [ComicSelectOption('print', 'Print')],
      value: 'print',
      onChanged: change,
    );
  },
  'ComicCheckRow': (context) {
    void change([Object? a, Object? b]) {}
    return ComicCheckRow(
      label: const Text('Keep a copy'),
      value: true,
      onChanged: change,
    );
  },
  'ComicCheckboxGroup': (context) {
    var pulls = <String>{};
    void setState(VoidCallback change) => change();
    return ComicCheckboxGroup<String>(
      label: const Text('Pull list'),
      options: const ['Monthly', 'Annuals'],
      labelOf: (v) => v,
      value: pulls,
      onChanged: (next) => setState(() => pulls = next),
    );
  },
  'ComicRadioGroup': (context) {
    void change([Object? a, Object? b]) {}
    return ComicRadioGroup<String>(
      labelText: 'Format',
      options: const [
        ComicRadio('print', 'Print'),
        ComicRadio('digital', 'Digital'),
      ],
      groupValue: 'print',
      onChanged: change,
    );
  },
  'ComicRadio': (context) {
    void change([Object? a, Object? b]) {}
    return ComicRadioGroup<String>(
      labelText: 'Format',
      options: const [ComicRadio('print', 'Print', note: 'Posted each month')],
      groupValue: 'print',
      onChanged: change,
    );
  },
  'ComicSegmentedButton': (context) {
    void change([Object? a, Object? b]) {}
    return ComicSegmentedButton<String>(
      semanticLabel: 'View',
      segments: const [
        ComicButtonSegment('all', 'All'),
        ComicButtonSegment('saved', 'Saved'),
      ],
      value: 'all',
      onChanged: change,
    );
  },
  'ComicFileUpload': (context) {
    const files = [ComicDroppedFile('cover.png', progress: .5)];
    void pick([Object? a, Object? b]) {}
    void remove([Object? a, Object? b]) {}
    return ComicFileUpload(
      labelText: 'Cover art',
      files: files,
      onChoose: pick,
      onRemove: remove,
    );
  },
  'FontLoader': (context) {
    Future<void> example() async {
      final bytes = Future.value(ByteData(0));
      final loader = FontLoader(comicFontFamily('ShantellSans'))
        ..addFont(bytes);
      await loader.load();
    }

    return example;
  },
  'Future': (context) {
    void tests() {
      setUpAll(comicLoadFonts);
    }

    return tests;
  },
  'ComicCaption': (context) => const ComicCaption(
    Text('Meanwhile, by the lake'),
    icon: Icon(ComicGlyphs.mapPin),
  ),
  'ComicPanel': (context) => const ComicPanel(
    caption: Text('Coming up'),
    captionIcon: Icon(ComicGlyphs.calendar),
    child: ComicListTile(isFirst: true, title: Text('Fri 4 Dec')),
  ),
  'ComicPanelSwitcher': (context) {
    final issue = (id: 7, title: 'No. 7', blurb: 'The lake, at night.');
    return ComicPanelSwitcher(
      child: ComicPanel(
        key: ValueKey(issue.id),
        caption: Text(issue.title),
        child: Text(issue.blurb),
      ),
    );
  },
  'ComicTier': (context) {
    const a = Text('A');
    const b = Text('B');
    return const ComicTier(
      spans: [5, 3],
      phone: ComicTierLayout.pairs,
      children: [
        ComicPanel(child: a),
        ComicPanel(child: b),
      ],
    );
  },
  'ComicPanelStack': (context) {
    const a = Text('A');
    const b = Text('B');
    return const ComicPanelStack(
      children: [
        ComicPanel(child: a),
        ComicPanel(child: b),
      ],
    );
  },
  'ComicWell': (context) => const ComicWell(child: Text('30 min')),
  'ComicCompactScope': (context) =>
      const ComicCompactScope(on: true, child: ComicBurst(number: '12')),
  'ComicLetters': (context) => const ComicLetters('All six of us!'),
  'ComicSectionHeader': (context) => const ComicSectionHeader(
    Text('Coming up'),
    note: Text('Next three weeks'),
  ),
  'ComicPanelHead': (context) => ComicPanelHead(
    const Text('Who owes who'),
    sub: const Text('Since the last settle-up'),
    more: const Text('See all'),
    onMore: () {},
  ),
  'ComicStars': (context) => const ComicStars(4),
  'ComicMoreLink': (context) =>
      ComicMoreLink(const Text('See all'), onPressed: () {}),
  'ComicLabel': (context) => const ComicLabel(Text('How many')),
  'ComicTag': (context) => const ComicTag(
    Text('Booked'),
    tone: ComicSpeaker.narrator,
    icon: Icon(ComicGlyphs.check),
  ),
  'ComicIndicia': (context) => const ComicIndicia(
    Text('Published on every first Friday. No refunds on the cake.'),
    lead: Text('Volume 1, number 27.'),
  ),
  'ComicRating': (context) {
    var rating = 3;
    void setState(VoidCallback fn) => fn();
    return ComicRating(
      semanticLabel: 'Rate this issue',
      value: 3,
      onChanged: (v) => setState(() => rating = v),
    );
  },
  'ComicCard': (context) => const ComicCard(
    title: Text('This issue'),
    children: [
      ComicGrow(child: Text('Twelve pages')),
      ComicButton.text(child: Text('Read')),
    ],
  ),
  'ComicListSection': (context) => const ComicListSection(
    children: [
      ComicListTile(title: Text('First')),
      ComicListTile(title: Text('Second')),
    ],
  ),
  'ComicDisclosure': (context) => const ComicDisclosure(
    title: Text('More about this issue'),
    child: Text('The full story'),
  ),
  'ComicAccordion': (context) => const ComicAccordion<String>(
    multiple: false,
    initiallyExpanded: {'cast'},
    children: [
      ComicDisclosure(
        value: 'cast',
        title: Text('The cast'),
        child: Text('Six heroes and a cat.'),
      ),
      ComicDisclosure(
        value: 'run',
        title: Text('The run'),
        child: Text('Twelve issues, monthly.'),
      ),
    ],
  ),
  'ComicTable': (context) => const ComicTable(
    columns: [Text('Issue'), Text('Pages')],
    rows: [
      [Text('Twelve'), Text('24')],
      [Text('Thirteen'), Text('32')],
    ],
  ),
  'ComicChromeScope': (context) {
    const page = Text('A page');
    return const ComicChromeScope(
      brand: ComicBrand(name: 'The Issue'),
      nav: [],
      active: 0,
      child: page,
    );
  },
  'ComicHost': (context) {
    const page = Text('A page');
    return ComicHost(light: ComicThemeData.offset(), child: page);
  },
  'ComicButtonGroup': (context) {
    void copy([Object? a, Object? b]) {}
    void paste([Object? a, Object? b]) {}
    return ComicButtonGroup(
      semanticLabel: 'Text',
      items: [
        ComicButtonGroupItem('Copy', onPressed: copy),
        ComicButtonGroupItem('Paste', onPressed: paste),
      ],
    );
  },
  'ComicToggleGroup': (context) {
    var on = {'Bold'};
    void setState(VoidCallback fn) => fn();
    return ComicToggleGroup<String>(
      semanticLabel: 'Style',
      values: const ['Bold', 'Italic'],
      selected: on,
      multiSelectionEnabled: true,
      labelOf: (v) => v,
      onSelectionChanged: (next) => setState(() => on = next),
    );
  },
  'ComicSplitButton': (context) {
    void copy([Object? a, Object? b]) {}
    void save([Object? a, Object? b]) {}
    return ComicSplitButton(
      const Text('Save'),
      onPressed: save,
      actions: [ComicSplitAction('Save as copy', onPressed: copy)],
    );
  },
  'ComicKbd': (context) => const ComicKbd(['Ctrl', 'K']),
  'ComicPasswordField': (context) {
    final password = _own(TextEditingController());
    void signIn() {}
    return ComicPasswordField(
      labelText: 'Password',
      controller: password,
      onSubmitted: (_) => signIn(),
    );
  },
  'ComicInputGroup': (context) => const ComicInputGroup(
    labelText: 'Weight',
    leading: [Icon(ComicGlyphs.search)],
    trailing: [Text('kg')],
    keyboardType: TextInputType.number,
  ),
  'ComicMultiSelect': (context) {
    var genres = ['Noir'];
    void setState(VoidCallback fn) => fn();
    return ComicMultiSelect<String>(
      labelText: 'Genres',
      values: genres,
      options: const ['Noir', 'Western', 'Horror'],
      onChanged: (next) => setState(() => genres = next),
    );
  },
  'ComicRangeSlider': (context) {
    var price = const RawRangeValues(20, 80);
    void setState(VoidCallback fn) => fn();
    return ComicRangeSlider(
      label: 'Price',
      values: const RawRangeValues(20, 80),
      max: 100,
      onChanged: (next) => setState(() => price = next),
    );
  },
  'ComicCalendar': (context) {
    void setState(VoidCallback fn) => fn();
    final calendar = _own(
      RawCalendarController(
        firstDate: DateTime(2026),
        lastDate: DateTime(2030),
      ),
    );
    return ComicCalendar(
      controller: calendar,
      onChanged: (day) => setState(() {}),
    );
  },
  'ComicDateRangePicker': (context) {
    var stay = RawDateRange(DateTime(2026, 5, 1), DateTime(2026, 5, 4));
    void setState(VoidCallback fn) => fn();
    return ComicDateRangePicker(
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      value: stay,
      onChanged: (next) => setState(() => stay = next),
    );
  },
  'showComicDateRangePicker': (context) {
    Future<void> example() async {
      final stay = await showComicDateRangePicker(
        context,
        firstDate: DateTime(2026),
        lastDate: DateTime(2030),
      );
    }

    return example;
  },
  'ComicWheelPicker': (context) {
    var copies = 2;
    void setState(VoidCallback fn) => fn();
    return ComicWheelPicker<int>(
      semanticLabel: 'Copies',
      values: const [1, 2, 3, 4, 5],
      value: copies,
      labelOf: (n) => '$n',
      onChanged: (n) => setState(() => copies = n),
    );
  },
  'ComicInputOtp': (context) {
    void verify([Object? a, Object? b]) {}
    return ComicInputOtp(
      labelText: 'Verification code',
      length: 6,
      onCompleted: verify,
    );
  },
  'showComicSheet': (context) {
    void example() {
      showComicSheet<void>(
        context,
        builder: (_) => const ComicSheet(
          title: Text('Filters'),
          child: Text('Only unread'),
        ),
      );
    }

    return example;
  },
  'ComicSheet': (context) =>
      const ComicSheet(title: Text('Filters'), child: Text('Only unread')),
  'ComicPopover': (context) => ComicPopover(
    anchorBuilder: (context, a) =>
        ComicButton(onPressed: a.toggle, child: const Text('Filter')),
    builder: (context, close) => const Text('Only unread'),
  ),
  'ComicHoverCard': (context) {
    void open([Object? a, Object? b]) {}
    return ComicHoverCard(
      card: const Text('Inker, issue 12 on'),
      child: ComicLink(const Text('Ada'), onPressed: open),
    );
  },
  'ComicDivider': (context) => const ComicDivider(label: Text('or')),
  'ComicTimeline': (context) => const ComicTimeline(
    entries: [
      ComicTimelineEntry(Text('Pencilled'), time: Text('Mon')),
      ComicTimelineEntry(
        Text('Coloured'),
        time: Text('Today'),
        step: ComicTimelineStatus.current,
      ),
    ],
  ),
  'ComicDescriptionList': (context) => const ComicDescriptionList(
    entries: [
      ComicDescriptionItem(Text('Writer'), Text('Ana Ruiz')),
      ComicDescriptionItem(Text('Pages'), Text('24')),
    ],
  ),
  'ComicStatusView': (context) {
    void reload([Object? a, Object? b]) {}
    return ComicStatusView.error(
      title: const Text('The issue did not load'),
      onRetry: reload,
    );
  },
  'ComicActionSheet': (context) => ComicActionSheet<String>(
    title: const Text('Issue 12'),
    actions: const [ComicSheetAction('Share', value: 'share')],
    onSelected: (v) {},
  ),
  'showComicActionSheet': (context) {
    Future<void> example() async {
      final choice = await showComicActionSheet<String>(
        context,
        title: const Text('Issue 12'),
        actions: const [
          ComicSheetAction(
            'Delete',
            value: 'delete',
            isDestructiveAction: true,
          ),
        ],
      );
    }

    return example;
  },
  'ComicMenuBar': (context) => ComicMenuBar(
    menus: [
      RawMenuEntry(
        label: 'File',
        children: [
          RawMenuEntry(
            label: 'New',
            shortcut: ComicKbd.labelOf(
              context,
              const SingleActivator(LogicalKeyboardKey.keyN, control: true),
            ),
          ),
        ],
      ),
    ],
  ),
  'ComicKbd.labelOf': (context) => RawMenuEntry(
    label: 'New',
    shortcut: ComicKbd.labelOf(
      context,
      const SingleActivator(LogicalKeyboardKey.keyN, control: true),
    ),
  ),
  'ComicCommand': (context) {
    void create([Object? a, Object? b]) {}
    return ComicCommand(
      commands: [
        RawCommand(label: 'New issue', group: 'Issues', onPressed: create),
      ],
    );
  },
  'showComicCommand': (context) {
    void example() {
      void create([Object? a, Object? b]) {}
      showComicCommand(
        context,
        commands: [RawCommand(label: 'New issue', onPressed: create)],
      );
    }

    return example;
  },
  'ComicDataTable': (context) {
    final issues = _own(
      RawDataTableController<Map<String, String>>(
        rows: const [
          {'issue': 'Twelve'},
        ],
        columns: const [
          RawDataColumn<Map<String, String>>(id: 'issue', label: 'Issue'),
        ],
      ),
    );
    return ComicDataTable<Map<String, String>>(
      controller: issues,
      cellBuilder: (context, row, column) => Text(row[column.id] ?? ''),
    );
  },
  'ComicScrollArea': (context) {
    final rows = [const Text('One'), const Text('Two')];
    final scroll = _own(ScrollController());
    return ComicScrollArea(
      controller: scroll,
      child: ListView(controller: scroll, children: rows),
    );
  },
  'ComicResizable': (context) {
    const list = Text('List');
    const detail = Text('Detail');
    return const ComicResizable(
      first: list,
      second: detail,
      minFirst: 200,
      minSecond: 280,
    );
  },
  'ComicReorderableListView': (context) {
    final names = ['Ana', 'Ben'];
    void move(int from, int to) {}
    return ComicReorderableListView<String>(
      items: names,
      labelOf: (n) => n,
      onReorder: move,
      itemBuilder: (context, n) => Text(n),
    );
  },
  'ComicSwipeActions': (context) {
    const row = Text('A row');
    void remove([Object? a, Object? b]) {}
    return ComicSwipeActions(
      endActions: [
        RawSwipeAction(
          label: 'Delete',
          data: ComicGlyphs.trash2,
          onPressed: remove,
          isDestructiveAction: true,
        ),
      ],
      child: row,
    );
  },
  'ComicRefreshIndicator': (context) {
    final rows = [const Text('One'), const Text('Two')];
    Future<void> load() async {}
    return ComicRefreshIndicator(
      onRefresh: load,
      child: ListView(children: rows),
    );
  },
  'ComicTreeView': (context) {
    final tree = _own(
      RawTreeController<String>(
        roots: const ['Issues'],
        childrenOf: (node) => node == 'Issues' ? const ['Twelve'] : const [],
      ),
    );
    void open([Object? a, Object? b]) {}
    return ComicTreeView<String>(
      controller: tree,
      labelOf: (n) => n,
      onActivate: open,
    );
  },
  'ComicThemeData': (context) {
    void example() {
      final rounder = ComicThemeData(
        shapeScheme: comicShapeScheme.copyWith(
          corners: comicShapeScheme.corners.copyWith(
            extraSmall: 6,
            small: 6,
            medium: 10,
            large: 14,
          ),
          stroke: 3,
          depth: 1.25,
        ),
      );
    }

    return example;
  },
  'ComicThemeData (2)': (context) {
    void example() {
      final theme = ComicThemeData.offset().copyWith(
        density: ComicDensity.compact,
      );
    }

    return example;
  },
  'ComicThemeData (3)': (context) {
    void example() {
      final theme = ComicThemeData.offset().copyWith(
        typeface: const ComicTypeface(
          display: ComicTypeface.shantellSans,
          text: ComicTypeface.shantellSans,
        ),
      );
    }

    return example;
  },
  'ComicGlyphs.roles': (context) {
    void example() {
      final theme = ComicThemeData(
        glyphs: RawGlyphs({RawGlyph.close: (context) => const Text('×')}),
      );
    }

    return example;
  },
  'Padding': (context) => const Padding(
    padding: EdgeInsets.all(ComicSpace.near),
    child: Text('Issue 12'),
  ),
  'ComicFill': (context) =>
      const ComicFill(maxWidth: 400, child: Text('A page-width figure')),
  'ComicColumn': (context) => const ComicColumn(
    children: [
      Text('Heading'),
      ComicGrow(child: Text('Body')),
    ],
  ),
  'ComicColumn (2)': (context) =>
      const ComicColumn(gap: 12, children: [Text('Heading'), Text('Body')]),
  'ComicEqualRow': (context) =>
      const ComicEqualRow(flex: [1, 1], children: [Text('One'), Text('Two')]),
  'ComicRow': (context) =>
      const ComicRow(spans: [6, 6], children: [Text('Left'), Text('Right')]),
  'ComicFitRow': (context) => const ComicFitRow(
    fill: 1,
    children: [Icon(ComicGlyphs.house), Text('A label')],
  ),
  'ComicAutoRow': (context) =>
      const ComicAutoRow(children: [Text('One'), Text('Two')]),
  'ComicGridOf': (context) =>
      const ComicGridOf(columns: 2, children: [Text('One'), Text('Two')]),
  'ComicSplit': (context) =>
      ComicSplit(start: const Text('Heading'), end: const Text('Detail')),
  'ComicBalancedText': (context) => ComicBalancedText(
    'A balanced headline',
    style: ComicTheme.of(context).type.title,
  ),
  'ComicBeside': (context) => ComicBeside(
    object: const ComicPerson(initials: 'AB'),
    child: const ComicKvRow(Text('Issue'), Text('12'), isFirst: true),
  ),
  'MaterialApp': (context) {
    void example() {
      const home = Text('Home');
      const MaterialApp(
        localizationsDelegates: [ComicLocalizations.delegate],
        home: home,
      );
    }

    return example;
  },
  'ComicNavigationDrawer': (context) {
    const destinations = [
      ComicNavItem(label: 'Home', short: 'Home', icon: Icon(ComicGlyphs.house)),
    ];
    void select([Object? a, Object? b]) {}
    return ComicNavigationDrawer(
      destinations: destinations,
      selectedIndex: 0,
      onDestinationSelected: select,
    );
  },
  'ComicTabBar': (context) {
    void select([Object? a, Object? b]) {}
    return ComicTabBar(tabs: ['All', 'Saved'], selectedIndex: 0, onTap: select);
  },
  'ComicPageDots': (context) {
    void select([Object? a, Object? b]) {}
    return ComicPageDots(
      pageCount: 4,
      selectedIndex: 1,
      semanticLabel: 'Pages',
      onPageChanged: select,
    );
  },
  'ComicContents': (context) => const ComicContents(
    child: SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ComicSectionHeader(Text('Install')),
          Text('Add the package.'),
          ComicSectionHeader(Text('Configure')),
          Text('Choose a theme.'),
        ],
      ),
    ),
  ),
  'ComicContents 2': (context) => ComicContents(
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
  'ComicStepProgress': (context) => const ComicStepProgress(
    count: 3,
    currentStep: 1,
    name: Text('Your order'),
  ),
  'ComicNavigationRail': (context) {
    const destinations = [
      ComicNavItem(label: 'Home', short: 'Home', icon: Icon(ComicGlyphs.house)),
    ];
    void select([Object? a, Object? b]) {}
    return ComicNavigationRail(
      destinations: destinations,
      selectedIndex: 0,
      onDestinationSelected: select,
    );
  },
  'ComicBreadcrumb': (context) {
    void shop([Object? a, Object? b]) {}
    void comics([Object? a, Object? b]) {}
    return ComicBreadcrumb([
      ComicCrumb('Shop', onPressed: shop),
      ComicCrumb('Comics', onPressed: comics),
      const ComicCrumb('Issue 12'),
    ]);
  },
  'ComicPagination': (context) {
    var page = 2;
    void setState(VoidCallback fn) => fn();
    return ComicPagination(
      pageCount: 12,
      page: 2,
      onPageChanged: (i) => setState(() => page = i),
    );
  },
  'ComicPerson': (context) => const ComicPerson(initials: 'AB', size: 36),
  'ComicPeople': (context) => const ComicPeople([
    ComicPerson(initials: 'AB', size: 28),
    ComicPerson(initials: 'CD', size: 28),
  ]),
  'ComicLineup': (context) => const ComicLineup([
    ComicCast('Sam', isCurrentUser: true),
    ComicCast('Alex'),
  ]),
  'ComicDatePicker': (context) {
    final day = DateTime(2026, 5, 1);
    final opens = DateTime(2026);
    final closes = DateTime(2027);
    void select([Object? a, Object? b]) {}
    return ComicDatePicker(
      value: day,
      firstDate: opens,
      lastDate: closes,
      onChanged: select,
    );
  },
  'ComicTimePicker': (context) {
    void select([Object? a, Object? b]) {}
    return ComicTimePicker(
      value: const ComicTime(19, 30),
      minuteStep: 15,
      onChanged: select,
    );
  },
  'ComicTimeRangePicker': (context) {
    RawTimeRange? hours;
    void setState(VoidCallback change) {}
    return ComicTimeRangePicker(
      labelText: 'Doors',
      value: hours,
      onChanged: (next) => setState(() => hours = next),
    );
  },
  'showComicDatePicker': (context) {
    Future<void> example() async {
      final selected = DateTime(2026, 5, 1);
      final day = await showComicDatePicker(context, value: selected);
    }

    return example;
  },
  'showComicTimePicker': (context) {
    Future<void> example() async {
      final time = await showComicTimePicker(
        context,
        value: const ComicTime(19, 30),
      );
    }

    return example;
  },
  'ComicStateLerp': (context) {
    const colour = Color(0xFF000000);
    const icon = ComicGlyphs.house;
    return ComicStateLerp<Color?>(
      value: colour,
      lerp: Color.lerp,
      builder: (context, colour, _) => Icon(icon, color: colour),
    );
  },
  'ComicStateDecoration': (context) {
    const label = Text('Save');
    const shape = RoundedRectangleBorder();
    const fill = Color(0xFFFFFFFF);
    return const ComicStateDecoration(
      decoration: ShapeDecoration(color: fill, shape: shape),
      child: label,
    );
  },
  'ComicPressable': (context) {
    const tile = Text('Issue 12');
    void open([Object? a, Object? b]) {}
    return ComicPressable(
      onPressed: open,
      semanticLabel: 'Issue 12',
      child: tile,
    );
  },
  'ComicHighlight': (context) {
    final theme = ComicTheme.of(context);
    const indicator = SizedBox(width: 20, height: 20);
    const states = <WidgetState>{};
    return ComicHighlight(
      states: states,
      shape: theme.shapes.small,
      child: indicator,
    );
  },
  'ComicPlated': (context) {
    final theme = ComicTheme.of(context);
    const part = SizedBox(width: 40, height: 24);
    const states = <WidgetState>{};
    return ComicPlated(
      down: states.pressed,
      shape: theme.shapes.small,
      child: part,
    );
  },
  'ComicScreened': (context) {
    const field = Text('A field');
    const enabled = true;
    return const ComicScreened(on: !enabled, child: field);
  },
  'ComicBenDay': (context) {
    final t = ComicTheme.of(context);
    return ComicBenDay(color: t.colors.dotTint, pitch: 9, radius: 2.4);
  },
  'ComicCoverPrint': (context) => const ComicCoverPrint(
    child: ComicLettering('Volume one', style: ComicLetteringStyle.title),
  ),
  'ComicActionLines': (context) {
    final t = ComicTheme.of(context);
    const drawing = SizedBox(width: 40, height: 40);
    return ComicActionLines(color: t.colors.ray, child: drawing);
  },
  'ComicLettering': (context) {
    final t = ComicTheme.of(context);
    return ComicLettering(
      'Volume one',
      size: 60,
      fill: t.colors.paper,
      style: ComicLetteringStyle.title,
    );
  },
  'ComicSfx': (context) {
    final t = ComicTheme.of(context);
    return ComicSfx('Krash!', size: 32, fill: t.colors.sfxOn(2));
  },
  'showComicNavigationDrawer': (context) {
    void example() {
      const items = [
        ComicNavItem(
          label: 'Home',
          short: 'Home',
          icon: Icon(ComicGlyphs.house),
        ),
      ];
      const at = 0;
      showComicNavigationDrawer<int>(
        context,
        builder: (context) => ComicNavigationDrawer(
          destinations: items,
          selectedIndex: at,
          onDestinationSelected: (i) => Navigator.of(context).pop(i),
        ),
      );
    }

    return example;
  },
  'showComicDialog': (context) {
    void example() {
      showComicDialog<void>(
        context,
        builder: (_) => const ComicDialog(title: Text('Keep this issue?')),
      );
    }

    return example;
  },
  'ComicDialog': (context) {
    void remove([Object? a, Object? b]) {}
    return ComicDialog(
      title: const Text('Remove issue?'),
      message: const Text('This cannot be undone.'),
      actions: [
        ComicButton.filled(onPressed: remove, child: const Text('Remove')),
      ],
    );
  },
  'showComicBottomSheet': (context) {
    void example() {
      showComicBottomSheet<void>(
        context,
        builder: (_) => const ComicBottomSheet(
          title: Text('Details'),
          child: Text('Issue 12'),
        ),
      );
    }

    return example;
  },
  'ComicBottomSheet': (context) =>
      const ComicBottomSheet(title: Text('Details'), child: Text('Issue 12')),
  'ComicMenu': (context) {
    void save([Object? a, Object? b]) {}
    return ComicMenu<String>(
      items: const [ComicMenuItem('save', 'Save')],
      onSelected: save,
    );
  },
  'showComicMenu': (context) {
    Future<void> example() async {
      const rect = Rect.fromLTWH(100, 100, 40, 40);
      final value = await showComicMenu(
        context,
        anchor: rect,
        items: const [ComicMenuItem('save', 'Save')],
      );
    }

    return example;
  },
  'ComicMenuAnchor': (context) => ComicMenuAnchor<String>(
    items: const [ComicMenuItem('save', 'Save')],
    builder: (context, open) =>
        ComicButton.filled(onPressed: open, child: const Text('More')),
  ),
  'ComicTooltipBox': (context) =>
      const ComicTooltipBox(message: 'Save this issue'),
  'showComicTooltip': (context) {
    void example() {
      const rect = Rect.fromLTWH(100, 100, 40, 40);
      showComicTooltip(context, message: 'Save this issue', anchor: rect);
    }

    return example;
  },
  'ComicTooltip': (context) {
    void save([Object? a, Object? b]) {}
    return ComicTooltip(
      message: 'Save this issue',
      child: ComicIconButton(
        const Icon(ComicGlyphs.bookmark),
        semanticLabel: 'Save',
        onPressed: save,
      ),
    );
  },
  'ComicSnackBar': (context) {
    void undo([Object? a, Object? b]) {}
    return ComicSnackBar(
      const Text('Saved to your collection'),
      actionLabel: 'Undo',
      onAction: undo,
    );
  },
  'showComicSnackBar': (context) {
    void example() {
      void undo([Object? a, Object? b]) {}
      showComicSnackBar(context, 'Saved', actionLabel: 'Undo', onAction: undo);
    }

    return example;
  },
  'ComicToast': (context) =>
      const ComicToast(Text('Link copied'), tone: ComicTone.success),
  'showComicToast': (context) {
    void example() {
      showComicToast(context, 'Link copied', tone: ComicTone.success);
    }

    return example;
  },
  'ComicCombobox': (context) {
    void pick([Object? a, Object? b]) {}
    return ComicCombobox<String>(
      labelText: 'City',
      options: const ['Lisbon', 'London', 'Lyon'],
      onSelected: pick,
    );
  },
  'ComicScreenScrim': (context) {
    const animation = AlwaysStoppedAnimation<double>(1);
    return ComicScreenScrim(
      animation: animation,
      color: ComicTheme.of(context).colors.scrim,
    );
  },
  'ComicRuled': (context) => const ComicRuled(child: Text('A row')),
  'ComicList': (context) => const ComicList(
    children: [
      ComicKvRow(Text('Fat'), Text('12 g')),
      ComicKvRow(Text('Salt'), Text('1 g')),
    ],
  ),
  'ComicKvRow': (context) =>
      const ComicKvRow(Text('Protein'), Text('26 g'), share: Text('52%')),
  'ComicTotalRow': (context) =>
      const ComicTotalRow(Text('Your share'), Text('€145 each')),
  'ComicListTile': (context) => ComicListTile(
    title: const Text('Bring the tent'),
    subtitle: const Text('Sat 09:00'),
    leading: const ComicPerson(initials: 'AB', size: 28),
    trailing: const ComicTag(Text('Packed')),
    action: ComicButton(
      size: ComicButtonSize.small,
      onPressed: () {},
      child: const Text('Open'),
    ),
  ),
  'ComicTimedRow': (context) => const ComicTimedRow(
    Text('19:30'),
    title: Text('Doors'),
    subtitle: Text('Bring a coat'),
    trailing: ComicPerson(initials: 'AB', size: 30),
  ),
  'ComicSwitchRow': (context) {
    var on = true;
    void setState(VoidCallback fn) => fn();
    return ComicSwitchRow(
      label: const Text('Reminders'),
      note: const Text('The evening before'),
      value: on,
      onChanged: (v) => setState(() => on = v),
    );
  },
  'ComicFacts': (context) => const ComicFacts([
    ('162 km', 'by road'),
    ('Sleeps 6', '3 bedrooms'),
    ('€145', 'each'),
  ]),
  'ComicFormField': (context) => const ComicFormField(
    Text('Your name'),
    child: ComicTextField(hintText: 'Name'),
  ),
  'ComicTheme (shapes)': (context) => ComicTheme.of(context).shapes.medium,
  'ComicAvatar': (context) {
    void example() {
      const url = 'https://example.com/portrait.png';
      const ComicAvatar('NW', name: 'Nia Walker', image: NetworkImage(url));
    }

    return example;
  },
  'ComicAvatarGroup': (context) => const ComicAvatarGroup([
    ComicAvatarGroupMember('NW'),
    ComicAvatarGroupMember('AK'),
  ], semanticLabel: 'Contributors'),
  'ComicMeter': (context) => const ComicMeter(
    label: Text('Capacity'),
    value: 35,
    max: 100,
    unit: 'pages',
  ),
  'ComicCarouselView': (context) {
    final picks = [
      (image: const AssetImage('images/first.png'), title: 'First piece'),
    ];
    return ComicCarouselView(
      semanticLabel: 'This week',
      children: [
        for (final p in picks)
          ComicPictureCard(image: p.image, title: Text(p.title)),
      ],
    );
  },
  'ComicCarouselView.controller': (context) {
    final pager = _own(RawCarouselController());
    return ComicCarouselView(
      controller: pager,
      semanticLabel: 'Photos',
      children: const [Text('One'), Text('Two'), Text('Three')],
    );
  },
  'ComicBar': (context) => const ComicBar(
    value: 5,
    of: 6,
    fill: ComicBarFill.leading,
    label: 'Pages drawn',
    figure: '5 of 6',
  ),
  'ComicBarList': (context) => const ComicBarList(
    of: 27,
    entries: [
      ComicBarEntry('Sam', 25),
      ComicBarEntry('You', 24, isCurrentUser: true),
    ],
  ),
  'ComicTally': (context) => const ComicTally(
    question: 'Which weekend?',
    subtitle: '5 of 6 voted',
    of: 6,
    options: [
      ComicVote('The first', count: 5, isLeading: true, stamp: 'Leads'),
      ComicVote('The second', count: 2),
    ],
    waiting: 'Waiting on one',
    yours: 'You picked 1',
  ),
  'ComicFlow': (context) => const ComicFlow(
    into: 'Sam',
    intoPerson: ComicPerson(initials: 'SD', size: 64),
    intoFigure: '+€317',
    from: [
      ComicFlowFrom('You', 19, figure: '€19', isCurrentUser: true),
      ComicFlowFrom('Alex', 133, figure: '€133'),
    ],
  ),
  'ComicShares': (context) => const ComicShares(
    stamp: 'Paid',
    parts: [
      ComicShare('Rent', 540, figure: '€540', fill: ComicShareFill.lamp),
      ComicShare('Food', 156, figure: '€156'),
    ],
  ),
  'ComicUnits': (context) => const ComicUnits([
    ComicUnitColumn('Oct', 2),
    ComicUnitColumn('Nov', 3, now: true),
  ]),
  'ComicPieChart': (context) => const ComicPieChart(
    centre: '417',
    unit: 'kcal',
    slices: [
      ComicSlice('Carbs', 200, figure: '200', share: '48%'),
      ComicSlice('Fat', 99, figure: '99', share: '24%'),
    ],
  ),
  'ComicSegments': (context) =>
      const ComicSegments([8, 5, 2, 5, 45, 5], long: 4),
  'ComicProgressCells': (context) =>
      const ComicProgressCells(total: 8, completed: 4, started: 2),
  'ComicCover': (context) => const ComicCover(
    masthead: 'Huzzah!',
    subtitle: 'The first',
    emphasis: 'issue!',
    issue: ComicCoverBox('No. 27', 'plans so far'),
    cast: [ComicCast('Sam'), ComicCast('You', isCurrentUser: true)],
  ),
  'ComicSplash': (context) => const ComicSplash(
    title: 'The long weekend',
    caption: 'Meanwhile, by the lake',
    art: ComicArtBand(background: 2, leading: Icon(ComicGlyphs.house)),
    burst: ComicCoverBurst('23', over: 'In', under: 'days!'),
    facts: [('162 km', 'by road'), ('Sleeps 6', 'three rooms')],
  ),
  'ComicEmptyState': (context) => const ComicEmptyState(
    title: Text('All caught up'),
    body: Text('No new messages.'),
  ),
  'ComicArtBand': (context) => const ComicArtBand(
    background: 2,
    leading: Icon(ComicGlyphs.house),
    sfx: 'Crunch!',
  ),
  'ComicEventPanel': (context) => const ComicEventPanel(
    when: 'Sat 14 Nov',
    title: 'Morning walk',
    where: 'From the station',
    leading: Icon(ComicGlyphs.house),
    people: [ComicPerson(initials: 'AB', size: 24)],
    tally: '5 in',
  ),
  'ComicMarkPanel': (context) => const ComicMarkPanel(
    date: 'Sun 8 Nov',
    leading: Icon(ComicGlyphs.house),
    sfx: 'Munch!',
    title: 'Brunch',
    words: 'Two breakfasts. Both for one.',
  ),
  'ComicStepPanel': (context) => const ComicStepPanel(
    number: '1',
    leading: Icon(ComicGlyphs.house),
    sfx: 'Sizzle!',
    words: 'Soften the onions.',
    action: ComicButton(size: ComicButtonSize.small, child: Text('8 min')),
  ),
  'ComicVoicePanel': (context) => const ComicVoicePanel(
    time: 'Tue 21:16',
    words: 'Booked for the fourth.',
    name: 'Sam',
  ),
  'ComicChapterPanel': (context) => const ComicChapterPanel(
    caption: 'Chapter 1',
    title: 'The drive',
    art: ComicArtBand(background: 2, leading: Icon(ComicGlyphs.house)),
    children: [ComicTimedRow(Text('16:00'), title: Text('Leave'), inset: 14)],
  ),
  'ComicSpeech': (context) => const ComicSpeech(
    person: ComicPerson(initials: 'AB', size: 48),
    text: 'Chili is on me.',
    author: 'Sam · 21:20',
  ),
  'ComicReply': (context) => ComicReply(
    person: const ComicPerson(initials: 'Me', size: 44),
    hintText: 'Say something…',
    onSend: () {},
  ),
  'ComicClaim': (context) => const ComicClaim(
    before: 'You owe Sam',
    figure: '€19',
    note: 'Your share of Saturday.',
    person: ComicPerson(initials: 'SD', size: 56),
  ),
  'ComicFigures': (context) => const ComicFigures([
    ('20 min', 'Prep'),
    ('1 h 10', 'Cook'),
    ('1 h 30', 'Total'),
  ], highlightLast: true),
  'ComicAmountRow': (context) => const ComicAmountRow(
    '2 tsp',
    'smoked paprika',
    note: 'or sweet',
    isFirst: true,
  ),
  'ComicLedgerRow': (context) => const ComicLedgerRow(
    date: 'Tue 10 Nov',
    title: 'Birch Cabin',
    subtitle: '€90 each',
    value: '€540',
    isFirst: true,
  ),
  'ComicSlider': (context) {
    const budget = 200.0;
    void select([Object? a, Object? b]) {}
    return ComicSlider(
      label: 'Budget',
      value: budget,
      max: 500,
      divisions: 10,
      onChanged: select,
    );
  },
  'comicInsetShape': (context) {
    final theme = ComicTheme.of(context);
    return comicInsetShape(theme.shapes.medium, 3);
  },
  'comicCappedShape': (context) {
    final theme = ComicTheme.of(context);
    return comicCappedShape(theme.shapes.small, 7);
  },
  'comicOutsetShape': (context) {
    final theme = ComicTheme.of(context);
    return comicOutsetShape(theme.shapes.small, theme.focus.gap);
  },
  'AnimatedComicShape': (context) {
    const fill = Color(0xFFFFFFFF);
    final pressed = !context.mounted;
    return AnimatedComicShape(
      shape: pressed
          ? const RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(8)),
            )
          : const RoundedRectangleBorder(),
      builder: (context, shape) => DecoratedBox(
        decoration: ShapeDecoration(color: fill, shape: shape!),
      ),
    );
  },
  'ComicStyleOf': (context) {
    void example() {
      const states = <WidgetState>{};
      const style = ComicStyle();
      final colors = ComicTheme.of(context).colors;
      final look = ComicStyleOf([
        style,
        ComicTheme.of(context).components.chipStyle,
      ], states);
      final fill = look.backgroundColor ?? colors.card;
    }

    return example;
  },
  'ComicStyleOf (2)': (context) {
    void example() {
      final theme = ComicTheme.of(context);
      const style = ComicStyle();
      final look = ComicStyleOf([style, theme.components.cardStyle], const {});
      final rim = comicBorderSide(theme, look, theme.colors.outline);
    }

    return example;
  },
  'ComicToneMark': (context) => const ComicToneMark(ComicTone.warning),
  'ComicBanner': (context) =>
      const ComicBanner(Text('Your issue is ready'), tone: ComicTone.success),
  'ComicCircularProgressIndicator': (context) =>
      const ComicCircularProgressIndicator(
        value: .6,
        semanticLabel: 'Uploading',
      ),
  'ComicLinearProgressIndicator': (context) =>
      const ComicLinearProgressIndicator(
        value: .4,
        semanticLabel: 'Reading progress',
      ),
  'ComicSkeleton': (context) => const ComicSkeleton(width: 160, height: 20),
  'ComicBadge': (context) =>
      const ComicBadge(12, semanticLabel: 'Unread issues'),
  'ComicSuccessState': (context) => const ComicSuccessState(
    title: Text('All set'),
    message: Text('Your issue is saved'),
  ),
  'ComicThemeData (5)': (context) {
    void example() {
      final dark = ComicThemeData.offset(Brightness.dark);
      final other = dark.copyWith(
        colors: dark.colors.copyWith(primary: const Color(0xFF7B3FF2)),
      );
    }

    return example;
  },
  'ComicThemeData (6)': (context) => ComicThemeData.from(
    primary: const Color(0xffa32d67),
    caption: const Color(0xffffdf57),
    shade: const Color(0xff325e98),
  ),
  'MaterialApp (2)': (context) {
    void example() {
      MaterialApp(
        builder: (context, child) => ComicTheme(
          data: ComicThemeData.offset(MediaQuery.platformBrightnessOf(context)),
          child: child!,
        ),
        home: const IssuePage(),
      );
    }

    return example;
  },
  'ComicTheme': (context) => ComicTheme(
    data: ComicThemeData.offset(Brightness.dark),
    child: const ComicPanel(child: Text('Meanwhile...')),
  ),
  'AnimatedComicTheme': (context) {
    const page = Text('A page');
    final dark = Theme.of(context).brightness == Brightness.dark;
    return AnimatedComicTheme(
      data: ComicThemeData.offset(dark ? Brightness.dark : Brightness.light),
      child: page,
    );
  },
  'comicPageTransitions': (context) {
    void example() {
      MaterialApp(
        theme: ThemeData(
          pageTransitionsTheme: const PageTransitionsTheme(
            builders: comicPageTransitions,
          ),
        ),
        home: const Text('The first page'),
      );
    }

    return example;
  },
  'ComicPen': (context) {
    void example() {
      final theme = ComicThemeData(
        pen: const ComicPen(kind: ComicPenKind.brush, weight: 3),
      );
    }

    return example;
  },
  'ComicThemeData.pen': (context) {
    void example() {
      final brushed = ComicThemeData(
        pen: const ComicPen(kind: ComicPenKind.brush, weight: 3),
      );
    }

    return example;
  },
  'ComicPenBorder': (context) => DecoratedBox(
    decoration: ShapeDecoration(
      shape: ComicPenBorder(
        border: RoundedRectangleBorder(
          side: const BorderSide(width: 3),
          borderRadius: BorderRadius.circular(12),
        ),
        pen: ComicPen.brush,
      ),
    ),
  ),
  'ComicScreen': (context) {
    void example() {
      final manga = ComicThemeData(
        screen: const ComicDots(pitch: 5, radius: 1.2),
      );
      final noir = ComicThemeData(screen: const ComicCrosshatch());
    }

    return example;
  },
  'ComicPrint': (context) {
    void example() {
      final pulp = ComicThemeData(
        print: const ComicPrint(depth: 1.4, misregister: Offset(1.5, -1)),
      );
    }

    return example;
  },
  'ComicBalloonBorder': (context) => const ComicBalloon(
    Text('Back in five.'),
    style: ComicStyle(
      shape: WidgetStatePropertyAll(
        ComicBalloonBorder(
          form: ComicBalloonForm.cloud,
          side: BorderSide(width: 2.5),
        ),
      ),
    ),
  ),
  'ComicComponentThemes (parts)': (context) {
    void example() {
      final theme = ComicThemeData(
        components: const ComicComponentThemes(
          filledButtonStyle: ComicStyle(
            padding: WidgetStatePropertyAll(
              EdgeInsets.symmetric(horizontal: 28),
            ),
          ),
          cardStyle: ComicStyle(
            padding: WidgetStatePropertyAll(EdgeInsets.all(24)),
          ),
        ),
      );
    }

    return example;
  },
  'ComicThemeData.copyWith': (context) {
    void example() {
      ComicThemeData.offset().copyWith(
        shapes: const ComicShapes(small: StadiumBorder()),
      );
    }

    return example;
  },
  'ComicDotsScope': (context) =>
      const ComicDotsScope(child: Text('On the tinted panel')),
  'ComicLetteringScope': (context) =>
      const ComicLetteringScope(Color(0xFFFFFFFF), child: Text('On the lamp')),
  'ComicGauge': (context) => const ComicGauge(
    value: 72,
    max: 120,
    high: 100,
    label: 'Speed',
    valueFormat: RawChartValueFormat(suffix: ' km/h'),
  ),
  'ComicHeatmap': (context) => const ComicHeatmap(
    semanticLabel: 'Glasses by hour',
    rowLabels: ['Mon', 'Tue'],
    columnLabels: ['8 AM', '12 PM', '4 PM'],
    values: [
      [1, 3, 2],
      [0, 4, null],
    ],
  ),
  'ComicScatter': (context) => ComicScatter(
    semanticLabel: 'Steps by sleep',
    formatX: (h) => '$h h',
    series: const [
      RawChartSeries(
        label: 'Days',
        points: [
          RawChartPoint(6, 4200),
          RawChartPoint(7.5, 8100),
          RawChartPoint(8, 9600),
        ],
      ),
    ],
  ),
  'ComicRulerPicker': (context) {
    var kg = 68.0;
    void setState(VoidCallback change) => change();
    return ComicRulerPicker(
      value: kg,
      min: 30,
      max: 200,
      semanticLabel: 'Weight',
      format: (v, l) => '${l.formatFigure(v)} kg',
      onChanged: (v) => setState(() => kg = v),
    );
  },
  'ComicTour': (context) {
    final searchKey = GlobalKey();
    int? step;
    void setState(VoidCallback change) => change();
    const page = SizedBox();
    return ComicTour(
      steps: [
        ComicTourStep(
          target: searchKey,
          title: 'Search',
          body: 'Find any task by its words.',
        ),
      ],
      step: step,
      onStepChanged: (s) => setState(() => step = s),
      child: page,
    );
  },
  'ComicDialPicker': (context) {
    var degrees = 21.0;
    void setState(VoidCallback change) => change();
    return ComicDialPicker(
      value: degrees,
      min: 10,
      max: 30,
      step: 0.5,
      label: 'Living room',
      format: (v, l) => '${l.formatFigure(v)} °C',
      onChanged: (v) => setState(() => degrees = v),
    );
  },
  'ComicDateTimePicker': (context) => ComicDateTimePicker(
    labelText: 'Call starts',
    value: DateTime(2026, 11, 12, 9),
    firstDate: DateTime(2026, 11),
    lastDate: DateTime(2030),
    onChanged: (when) {},
  ),
  'ComicStat': (context) => const ComicStat(
    label: 'Revenue',
    value: '\$12,400',
    change: '12%',
    trend: RawStatTrend.up,
    comparison: 'vs last month',
  ),
  'ComicMessageBubble': (context) {
    final sentAt = DateTime(2026, 12, 10, 18);
    return ComicMessageBubble(
      side: RawChatSide.outgoing,
      text: 'See you at six',
      time: sentAt,
      status: RawChatStatus.read,
    );
  },
  'ComicContextMenu': (context) {
    void copy() {}
    const bubble = Text('See you at six');
    return ComicContextMenu(
      entries: [RawMenuEntry(label: 'Copy', onPressed: copy)],
      child: bubble,
    );
  },
  'ComicSwap': (context) {
    const copied = false;
    return ComicSwap<bool>(
      value: copied,
      builder: (context, copied) => Text(copied ? 'Copied' : 'Copy'),
    );
  },
  'ComicAnimatedRows': (context) {
    const tasks = ['Read the draft', 'Answer it'];
    return ComicAnimatedRows<String>(
      items: tasks,
      itemBuilder: (context, task) => Text(task),
      spacing: 12,
    );
  },
  'ComicCounter': (context) => const ComicCounter(value: 1204),
  'ComicArrivingText': (context) =>
      ComicArrivingText('The first train leaves at ', done: false),
  'ComicFollowEnd': (context) {
    final scroll = _own(ScrollController());
    const unread = 2;
    const messages = [Text('Two seats are free.'), Text('Take both.')];
    return ComicFollowEnd(
      controller: scroll,
      newCount: unread,
      child: ListView(controller: scroll, children: messages),
    );
  },
  'ComicWorkMark': (context) =>
      const ComicWorkMark(state: RawWorkState.working),
  'ComicCodeBlock': (context) =>
      ComicCodeBlock('flutter pub add ui_core', label: 'Terminal'),
  'ComicSoundBars': (context) => const ComicSoundBars(
    levels: [.2, .7, .4],
    position: Duration(seconds: 4),
    duration: Duration(seconds: 21),
  ),
  // confirm.dart
  'ComicSlideToConfirm': (context) => ComicSlideToConfirm(
    label: r'Slide to pay $48.00',
    doneLabel: r'Paid $48.00',
    onConfirm: () {},
  ),
  'ComicHoldToConfirm': (context) => ComicHoldToConfirm(
    label: 'Hold to delete',
    isDestructiveAction: true,
    onConfirm: () {},
  ),
  // mentions.dart
  'ComicMentions': (context) {
    final comment = _own(RawMentionsController());
    return ComicMentions(
      triggers: const [
        RawMentionTrigger(
          '@',
          label: 'People',
          options: [RawMentionOption('@Ada Lovelace')],
        ),
      ],
      child: ComicTextField(labelText: 'Comment', controller: comment),
    );
  },
  // board.dart
  'ComicBoard': (context) => SizedBox(
    height: 400,
    child: ComicBoard<String>(
      columns: const [
        RawBoardColumn(id: 'todo', label: 'To do', items: ['Order paper']),
        RawBoardColumn(id: 'done', label: 'Done', items: []),
      ],
      labelOf: (item) => item,
      itemBuilder: (context, item) => Text(item),
      onMove: (move) {},
    ),
  ),
  // image_viewer.dart
  'ComicThumbnail': (context) => const AspectRatio(
    aspectRatio: 3 / 2,
    child: ComicThumbnail(
      images: [
        RawViewerImage(
          AssetImage('images/walk.jpg'),
          title: 'A path through birch trees',
        ),
      ],
      index: 0,
    ),
  ),
  'showComicImageViewer': (context) {
    void example() {
      showComicImageViewer(
        context,
        images: const [
          RawViewerImage(
            AssetImage('images/walk.jpg'),
            title: 'A path through birch trees',
          ),
        ],
      );
    }

    return example;
  },
};

void main() {
  tearDown(() {
    for (final dispose in _disposers) {
      dispose();
    }
    _disposers.clear();
  });

  testDocExamples(
    self: 'test/doc_examples_test.dart',
    examples: _examples,
    // In an app that vendors Comic, its lib is design_system/, beside ui_core's
    // and the app's.
    lib: Directory('lib/design_system').existsSync()
        ? 'lib/design_system'
        : 'lib',
    // art.dart and shell.dart stay with the vendored copy (the package leaves
    // them out), so their examples can't be written out in the package's copy
    // of this file. media_slot.dart is the package's private copy of the slot
    // resolver, whose example is ui_core_host's.
    skip: const {
      'comic_parts.dart',
      'art.dart',
      'shell.dart',
      'media_slot.dart',
    },
    wrap: (child) => TickerMode(
      enabled: false,
      child: MaterialApp(
        home: ComicHost(light: ComicThemeData.offset(), child: child),
      ),
    ),
  );
}

/// An app's own words for one text, the others in the user's language.
class AppTexts extends ComicLocalizationsEn {
  AppTexts(super.locale) : super.forLocale();

  @override
  String get tryAgain => 'Once more';
}
