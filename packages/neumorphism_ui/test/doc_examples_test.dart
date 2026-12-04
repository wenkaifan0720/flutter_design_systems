// Every doc example in lib, compiled and run (ui_core's testDocExamples, test/doc_examples.dart). Each `/// Example:`
// line and each fenced dart block is written out below as the body of an entry, so an example that stops compiling
// fails analysis; the first test fails when lib has an example this file lacks; the rest build each widget example,
// open each route after the first frame, and run each call, in the look's test app. What an example names as the
// caller's own (a callback, a controller, a value) is made first, as the caller would; a controller is disposed
// once its tree is gone.
import 'package:material_ui/material_ui.dart';

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';
import 'package:neumorphism_ui/neumorphism_host.dart';
// ignore: unnecessary_import
import 'package:neumorphism_ui/src/neumorphism/helpers/part_layout.dart';
import 'package:neumorphism_ui/src/neumorphism/styled.dart'
    show NeumorphicStatesScope, neumorphicRim;
// The parts the main library leaves to the look's own parts, which their docs still show.
import 'package:neumorphism_ui/src/neumorphism/chart.dart' show NeumorphicChart;
import 'package:neumorphism_ui/src/neumorphism/controls.dart'
    show NeumorphicTapFace;
import 'package:neumorphism_ui/src/neumorphism/helpers/moulded.dart'
    show neumorphicStateInk, neumorphicStyleOf;
import 'package:neumorphism_ui/src/neumorphism/helpers/out_of_use.dart'
    show NeumorphicOutOfUse;
import 'package:neumorphism_ui/src/neumorphism/ornaments.dart'
    show NeumorphicEngraved, NeumorphicMark;

import 'doc_examples.dart';
import 'palettes.dart';
import 'support.dart';
// The demo art is the example's; a test or page that draws it reads it from there.
// ignore: avoid_relative_lib_imports
import '../example/lib/demo_art.dart';

/// The lib the examples are read from: the look's source folder, or the package's lib once exported.
final _lib = Directory('lib/src/neumorphism').existsSync()
    ? 'lib/src/neumorphism'
    : 'lib';

/// The files whose examples are not run here: shell.dart's need the go_router shell of a generated app, which the
/// package leaves out; the package's parts library shows its imports, not code to run.
const _skip = {'shell.dart', 'neumorphism_parts.dart'};

/// What the caller made for an example, disposed once its tree is gone.
final List<VoidCallback> _disposers = [];

T _own<T extends ChangeNotifier>(T value) {
  _disposers.add(value.dispose);
  return value;
}

/// What an example keeps, held so the analyzer sees it used.
void _keep(Object? _) {}

/// The caller's own state, as a State's fields would be.
var rating = 4;
var page = 1;
var pressed = true;
VoidCallback? onPressed;
String? title;
DateTime? started;
var saved = 'pompeii';

/// The caller's own page and the app's tree a host stands over.
const Widget child = Text('Home');

class BooksPage extends StatelessWidget {
  const BooksPage({super.key});

  @override
  Widget build(BuildContext context) => const Text('Books');
}

/// The caller's setState, outside a State.
void setState(VoidCallback change) => change();

/// The caller's app, for the example that starts one.
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) => const SizedBox();
}

// neumorphicLoadFonts: compiled, not run (it starts an app).
Future<void> _compiled1(BuildContext context) async {
  WidgetsFlutterBinding.ensureInitialized();
  await neumorphicLoadFonts();
  runApp(const MyApp());
}

// NeumorphicAvatar: compiled, not run (it loads a picture from the network).
Future<void> _compiled2(BuildContext context) async {
  const url = 'https://example.com/nia.png';
  const NeumorphicAvatar('NW', name: 'Nia Walker', image: NetworkImage(url));
}

void main() {
  tearDown(() {
    for (final dispose in _disposers) {
      dispose();
    }
    _disposers.clear();
  });

  test('the examples compiled but not run are here', () {
    expect(_compiled1, isA<Function>());
    expect(_compiled2, isA<Function>());
  });

  testDocExamples(
    self: 'test/doc_examples_test.dart',
    examples: {
      'NeumorphicHost over an app': (context) => MaterialApp(
        builder: (context, child) => NeumorphicHost(child: child!),
        home: const BooksPage(),
      ),
      'NeumorphicApp': (context) =>
          const NeumorphicApp(title: 'Shelf', home: BooksPage()),
      'NeumorphicPageRoute': (context) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          Navigator.of(context).push(
            NeumorphicPageRoute<void>(builder: (context) => const BooksPage()),
          );
        });
        return null;
      },
      'NeumorphicHost by night': (context) => MaterialApp(
        builder: (context, child) =>
            NeumorphicHost(brightness: Brightness.dark, child: child!),
        home: const Text('Home'),
      ),
      'NeumorphicTextFormField': (context) => NeumorphicTextFormField(
        labelText: 'Title',
        validator: (v) => (v ?? '').trim().isEmpty ? 'Enter the title' : null,
        onSaved: (v) => title = v!,
      ),
      'NeumorphicDateField': (context) => NeumorphicDateField(
        labelText: 'Started',
        value: started,
        lastDate: DateTime.now(),
        onChanged: (day) => setState(() => started = day),
      ),
      'NeumorphicAppShell': (context) => NeumorphicAppShell(
        header: const NeumorphicBrandRow(name: Text('Shelf')),
        destinations: const [
          NeumorphicDestination(
            label: Text('Books'),
            icon: Icon(NeumorphicGlyphs.house),
          ),
          NeumorphicDestination(
            label: Text('Settings'),
            icon: Icon(NeumorphicGlyphs.settings),
          ),
        ],
        branches: [
          (context) => const Text('Books'),
          (context) => const Text('Settings'),
        ],
      ),

      'NeumorphicButtonGroup': (context) {
        void back() {}
        void on() {}
        return NeumorphicButtonGroup(
          semanticLabel: 'Week',
          items: [
            NeumorphicButtonGroupItem(
              label: const Text('Previous'),
              onPressed: back,
            ),
            NeumorphicButtonGroupItem(label: const Text('Next'), onPressed: on),
          ],
        );
      },
      'NeumorphicKbd': (context) => const NeumorphicKbd(['Ctrl', 'K']),
      'NeumorphicToggleGroup': (context) => NeumorphicToggleGroup<String>(
        semanticLabel: 'Text',
        items: const [
          NeumorphicButtonSegment('b', label: Text('Bold')),
          NeumorphicButtonSegment('i', label: Text('Italic')),
        ],
        selected: const {'b'},
        onChanged: (next) {},
      ),
      'NeumorphicSplitButton': (context) {
        void save() {}
        void copy() {}
        return NeumorphicSplitButton(
          label: const Text('Save'),
          onPressed: save,
          actions: [
            NeumorphicSplitAction(
              label: const Text('Save as copy'),
              onPressed: copy,
            ),
          ],
        );
      },
      'NeumorphicCalendar': (context) {
        final dates = _own(
          RawCalendarController(
            firstDate: DateTime(2026, 11),
            lastDate: DateTime(2027, 10, 31),
          ),
        );
        return NeumorphicCalendar(controller: dates);
      },
      'NeumorphicCalendar on its own controller': (context) =>
          NeumorphicCalendar(
            firstDate: DateTime(2026),
            lastDate: DateTime(2026, 12, 31),
            onChanged: (day) {},
          ),
      'NeumorphicDateRangePicker': (context) {
        final stay = _own(
          RawCalendarController(
            firstDate: DateTime(2026, 11),
            lastDate: DateTime(2027, 10, 31),
            mode: RawCalendarMode.range,
          ),
        );
        return NeumorphicDateRangePicker(controller: stay);
      },
      'NeumorphicDateRangePicker on its own controller': (context) =>
          NeumorphicDateRangePicker(
            firstDate: DateTime(2026),
            lastDate: DateTime(2026, 12, 31),
            onChanged: (range) {},
          ),
      'showNeumorphicDateRangePicker': (context) {
        final today = DateTime(2026, 11, 14);
        final nextYear = DateTime(2027, 11, 14);
        WidgetsBinding.instance.addPostFrameCallback((_) async {
          final stay = await showNeumorphicDateRangePicker(
            context,
            firstDate: today,
            lastDate: nextYear,
          );
          _keep(stay);
        });
        return null;
      },
      'NeumorphicChart': (context) => const NeumorphicChart(
        semanticLabel: 'Hours slept',
        series: [
          NeumorphicChartSeries('Sleep', [7, null, 8]),
        ],
      ),
      'NeumorphicPieChart': (context) => const NeumorphicPieChart(
        semanticLabel: 'Where the time went',
        slices: [NeumorphicPieSlice('Work', 6), NeumorphicPieSlice('Rest', 2)],
      ),
      'NeumorphicSparkline': (context) => const NeumorphicSparkline(
        semanticLabel: 'Steps this week',
        values: [4.2, 6.1, 5.0, 7.3],
      ),
      'NeumorphicLineChart': (context) => const NeumorphicLineChart(
        semanticLabel: 'Hours slept',
        series: [
          NeumorphicChartSeries('Sleep', [7, 6.5, 8]),
        ],
        labels: ['Mon', 'Tue', 'Wed'],
      ),
      'NeumorphicBarChart': (context) => const NeumorphicBarChart(
        semanticLabel: 'Visits',
        series: [
          NeumorphicChartSeries('Visits', [12, 18, 9]),
        ],
        labels: ['Mon', 'Tue', 'Wed'],
      ),
      'NeumorphicAreaChart': (context) => const NeumorphicAreaChart(
        semanticLabel: 'Energy used',
        series: [
          NeumorphicChartSeries('kWh', [3.2, 4.1, 2.8]),
        ],
        labels: ['Mon', 'Tue', 'Wed'],
      ),
      'NeumorphicBrandRow': (context) =>
          const NeumorphicBrandRow(name: Text('Your home')),
      'NeumorphicRailSet': (context) => const NeumorphicRailSet(
        label: Text('People'),
        children: [
          NeumorphicWhoRow(initials: 'MA', name: Text('A name'), isFirst: true),
        ],
      ),
      'NeumorphicRailLink': (context) => NeumorphicRailLink(
        label: const Text('A destination'),
        figure: const Text('21.0'),
        live: true,
        selected: true,
        onPressed: () {},
      ),
      'NeumorphicNavigationDrawer': (context) {
        const destinations = [
          NeumorphicNavItem(
            label: Text('Home'),
            icon: Icon(NeumorphicGlyphs.house),
          ),
          NeumorphicNavItem(
            label: Text('Rooms'),
            icon: Icon(NeumorphicGlyphs.info),
          ),
        ];
        const selected = 0;
        void open(int index) {}
        return NeumorphicNavigationDrawer(
          items: destinations,
          selectedIndex: selected,
          onDestinationSelected: open,
        );
      },
      'NeumorphicNavigationRail': (context) {
        const destinations = [
          NeumorphicNavItem(
            label: Text('Home'),
            icon: Icon(NeumorphicGlyphs.house),
          ),
          NeumorphicNavItem(
            label: Text('Rooms'),
            icon: Icon(NeumorphicGlyphs.info),
          ),
        ];
        const selected = 0;
        void open(int index) {}
        return NeumorphicNavigationRail(
          items: destinations,
          selectedIndex: selected,
          onDestinationSelected: open,
        );
      },
      'NeumorphicNavigationBar': (context) => NeumorphicNavigationBar(
        items: const [
          NeumorphicNavItem(
            label: Text('Home'),
            icon: Icon(NeumorphicGlyphs.house),
          ),
        ],
        onDestinationSelected: (index) {},
      ),
      'NeumorphicTab': (context) => const NeumorphicTab(
        Icon(NeumorphicGlyphs.house),
        'Today',
        ValueKey('open-today'),
      ),
      'NeumorphicScaffold': (context) {
        const a = Text('Left');
        const b = Text('Right');
        return const NeumorphicScaffold(
          topBar: NeumorphicAppBar(title: Text('A page')),
          body: NeumorphicSections(
            children: [
              NeumorphicRow(spans: [7, 5], children: [a, b]),
            ],
          ),
        );
      },
      'NeumorphicSections': (context) {
        const a = Text('Left');
        const b = Text('Right');
        return const NeumorphicSections(
          children: [
            NeumorphicPageHead(title: Text('A page')),
            NeumorphicRow(spans: [7, 5], children: [a, b]),
          ],
        );
      },
      'NeumorphicBackButton': (context) =>
          NeumorphicBackButton(onPressed: () {}),
      'NeumorphicAppBar': (context) => NeumorphicAppBar(
        title: const Text('A page'),
        leading: NeumorphicAppBar.autoLeading(
          context,
          key: const ValueKey('back'),
        ),
      ),
      'NeumorphicMedia': (context) => const NeumorphicMedia(
        slotId: 'item-1',
        aspect: 1,
        semanticLabel: 'A piece',
      ),
      'NeumorphicMedia (2)': (context) => const NeumorphicMedia(
        glyph: Icon(NeumorphicGlyphs.lamp),
        semanticLabel: 'A lamp',
      ),
      'NeumorphicPictureCard': (context) {
        void open() {}
        return NeumorphicPictureCard(
          slotId: 'item-1',
          title: const Text('First piece'),
          subtitle: const Text('Kind A'),
          trailing: const NeumorphicTag(label: Text('New')),
          onPressed: open,
        );
      },
      'NeumorphicPictureCard (2)': (context) => const NeumorphicPictureCard(
        glyph: Icon(NeumorphicGlyphs.armchair),
        title: Text('A chair'),
        figure: Text('62'),
      ),
      'NeumorphicLoadingState': (context) =>
          const NeumorphicLoadingState(semanticLabel: 'Loading rooms'),
      'NeumorphicErrorState': (context) {
        void retry() {}
        return NeumorphicErrorState(
          title: const Text('Could not load'),
          message: const Text('Check your connection.'),
          onRetry: retry,
        );
      },
      'NeumorphicDataTable': (context) {
        final bookings = _own(
          RawDataTableController<Map<String, String>>(
            rows: [
              {'name': 'Morgan', 'time': '09:00'},
            ],
            columns: const [
              RawDataColumn(id: 'name', label: 'Name'),
              RawDataColumn(id: 'time', label: 'Time'),
            ],
          ),
        );
        return NeumorphicDataTable<Map<String, String>>(
          semanticLabel: 'Bookings',
          controller: bookings,
          cell: (booking, column) => booking[column.id] ?? '',
        );
      },
      'NeumorphicScrollArea': (context) {
        final rows = [for (var i = 0; i < 20; i++) Text('Note $i')];
        return NeumorphicScrollArea(
          semanticLabel: 'Notes',
          child: ListView(children: rows),
        );
      },
      'NeumorphicResizable': (context) {
        const list = Text('List');
        const detail = Text('Detail');
        return const NeumorphicResizable(
          first: list,
          second: detail,
          minFirst: 240,
          minSecond: 320,
        );
      },
      'NeumorphicReorderableListView': (context) {
        final stops = ['Home', 'Work'];
        void move(int from, int to) {}
        return NeumorphicReorderableListView<String>(
          items: stops,
          labelOf: (s) => s,
          onReorder: move,
          itemBuilder: (context, stop) => Text(stop),
        );
      },
      'NeumorphicSwipeActions': (context) {
        void remove() {}
        const row = SizedBox(height: 64, child: Text('A row'));
        return NeumorphicSwipeActions(
          endActions: [
            RawSwipeAction(
              label: 'Delete',
              isDestructiveAction: true,
              onPressed: remove,
            ),
          ],
          child: row,
        );
      },
      'NeumorphicTreeView': (context) {
        final places = _own(
          RawTreeController<String>(
            roots: const ['Home'],
            childrenOf: (place) => const [],
          ),
        );
        void open(String place) {}
        return NeumorphicTreeView<String>(
          controller: places,
          labelOf: (place) => place,
          onActivate: open,
        );
      },
      'NeumorphicStyle': (context) => NeumorphicChip(
        label: const Text('Jazz'),
        onPressed: () {},
        style: NeumorphicStyle(
          shape: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.pressed)
                ? const NeumorphicStadiumBorder()
                : const NeumorphicRoundedBorder(radius: 12),
          ),
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: 20),
          ),
        ),
      ),
      'NeumorphicTap': (context) {
        void open() {}
        const tile = Text('A tile');
        return NeumorphicTap(
          onPressed: open,
          semanticLabel: 'Open',
          child: tile,
        );
      },
      'NeumorphicTapFace': (context) {
        const states = <WidgetState>{};
        const cell = (border: NeumorphicStadiumBorder());
        const label = Text('Label');
        return NeumorphicTapFace(
          states: states,
          shape: cell.border,
          child: label,
        );
      },
      'NeumorphicButton': (context) => NeumorphicButton(
        icon: const Icon(NeumorphicGlyphs.arrowRight),
        onPressed: () {},
        child: const Text('Open'),
      ),
      'NeumorphicButton.filled': (context) => NeumorphicButton.filled(
        icon: const Icon(NeumorphicGlyphs.power),
        onPressed: () {},
        child: const Text('Turn off'),
      ),
      'NeumorphicButton.text': (context) {
        void skip() {}
        return NeumorphicButton.text(
          onPressed: skip,
          child: const Text('Skip for now'),
        );
      },
      'NeumorphicLink': (context) =>
          NeumorphicLink(onPressed: () {}, child: const Text('Details')),
      'NeumorphicRoundButton': (context) => NeumorphicRoundButton(
        const Icon(NeumorphicGlyphs.plus),
        size: 52,
        semanticLabel: 'Up',
        onPressed: () {},
      ),
      'NeumorphicRoundButton.filled': (context) => NeumorphicRoundButton.filled(
        const Icon(NeumorphicGlyphs.power),
        semanticLabel: 'Turn off',
        onPressed: () {},
      ),
      'NeumorphicIconButton': (context) {
        void add() {}
        return NeumorphicIconButton(
          const Icon(NeumorphicGlyphs.plus),
          semanticLabel: 'Add',
          onPressed: add,
        );
      },
      'NeumorphicChip': (context) => const NeumorphicChip(
        label: Text('All secure'),
        icon: Icon(NeumorphicGlyphs.shieldCheck),
        live: true,
      ),
      'NeumorphicLatchGroup': (context) => NeumorphicLatchGroup(
        options: const [
          NeumorphicLatch(label: Text('Day')),
          NeumorphicLatch(label: Text('Week')),
        ],
        value: 'Day',
        onChanged: (v) {},
      ),
      'NeumorphicFieldBox': (context) =>
          const NeumorphicFieldBox(child: Text('A custom input')),
      'NeumorphicTextField': (context) => const NeumorphicTextField(
        hintText: 'A name',
        trailing: Icon(NeumorphicGlyphs.search, size: 18),
      ),
      'NeumorphicSendButton': (context) =>
          NeumorphicSendButton(onPressed: () {}),
      'NeumorphicSelectField': (context) => NeumorphicSelectField(
        value: const Text('Every day'),
        onPressed: () {},
      ),
      'NeumorphicChoiceBox': (context) => NeumorphicChoiceBox(
        selected: true,
        onPressed: () {},
        child: const Text('Morning'),
      ),
      'NeumorphicChoices': (context) => NeumorphicChoices(
        options: const [
          NeumorphicChoice(label: Text('All')),
          NeumorphicChoice(label: Text('Some'), note: Text('A small note')),
        ],
        value: 'All',
        onChanged: (v) {},
      ),
      'NeumorphicNumberField': (context) => NeumorphicNumberField(
        value: 2,
        min: 1,
        unit: const Text('people'),
        onChanged: (value) {},
      ),
      'NeumorphicSwitch': (context) =>
          NeumorphicSwitch(value: true, onChanged: (v) {}),
      'NeumorphicSwitchRow': (context) => NeumorphicSwitchRow(
        label: const Text('Reminders'),
        subtitle: const Text('On, at 09:00'),
        value: true,
        onChanged: (v) {},
      ),
      'NeumorphicSlider': (context) => NeumorphicSlider(
        semanticLabel: 'Level',
        value: .3,
        onChanged: (v) {},
      ),
      'NeumorphicProgress': (context) => const NeumorphicProgress(
        value: .21,
        start: Text('0:25:12'),
        end: Text('1:58:00'),
      ),
      'NeumorphicTextSelectionControls': (context) => TextField(
        selectionControls: NeumorphicTextSelectionControls.of(
          Theme.of(context).platform,
        ),
      ),
      'NeumorphicTextContextMenu': (context) => const TextField(
        contextMenuBuilder: NeumorphicTextContextMenu.editable,
      ),
      'NeumorphicSearchField': (context) {
        void filter(String query) {}
        return NeumorphicSearchField(
          hintText: 'Search the shelf',
          onChanged: filter,
        );
      },
      'NeumorphicTextArea': (context) {
        void saveDraft(String text) {}
        return NeumorphicTextArea(labelText: 'Notes', onChanged: saveDraft);
      },
      'NeumorphicInputOtp': (context) {
        void verify(String code) {}
        return NeumorphicInputOtp(
          labelText: 'Verification code',
          length: 6,
          onCompleted: verify,
        );
      },
      'NeumorphicSelect': (context) {
        const space = 'quiet';
        void choose(String value) {}
        return NeumorphicSelect<String>(
          labelText: 'Space',
          options: const [
            NeumorphicMenuItem('quiet', label: Text('Quiet room')),
          ],
          value: space,
          onChanged: choose,
        );
      },
      'NeumorphicCheckbox': (context) {
        const agreed = true;
        void change(bool? value) {}
        return NeumorphicCheckbox(
          value: agreed,
          semanticLabel: 'Agree',
          onChanged: change,
        );
      },
      'NeumorphicCheckbox.round': (context) {
        const done = false;
        void change(bool? value) {}
        return NeumorphicCheckbox.round(value: done, onChanged: change);
      },
      'NeumorphicCheckRow': (context) {
        const remember = false;
        void change(bool? value) {}
        return NeumorphicCheckRow(
          label: const Text('Remember this'),
          value: remember,
          onChanged: change,
        );
      },
      'NeumorphicRadio': (context) => const NeumorphicRadio(
        'next',
        label: Text('Next day'),
        note: Text('Tomorrow by 18:00'),
        trailingText: Text('£6.00'),
      ),
      'NeumorphicRadioGroup': (context) {
        const time = 'day';
        void choose(String value) {}
        return NeumorphicRadioGroup<String>(
          semanticLabel: 'Time',
          options: const [
            NeumorphicRadio('day', label: Text('Day')),
            NeumorphicRadio('night', label: Text('Night')),
          ],
          value: time,
          onChanged: choose,
        );
      },
      'NeumorphicPaletteSwatch': (context) {
        const paletteId = 'porcelain';
        const palettes = neumorphicPalettes;
        void setPalette(String id) {}
        return NeumorphicRadioGroup<String>(
          semanticLabel: 'Palette',
          value: paletteId,
          onChanged: setPalette,
          options: [
            for (final palette in palettes)
              NeumorphicRadio(
                palette.id,
                label: Text(palette.label),
                suffix: NeumorphicPaletteSwatch(palette),
              ),
          ],
        );
      },
      'NeumorphicSegmentedButton': (context) {
        const period = 'day';
        void choose(String value) {}
        return NeumorphicSegmentedButton<String>(
          semanticLabel: 'Period',
          segments: const [
            NeumorphicButtonSegment('day', label: Text('Day')),
            NeumorphicButtonSegment('week', label: Text('Week')),
          ],
          value: period,
          onChanged: choose,
        );
      },
      'NeumorphicRating': (context) => NeumorphicRating(
        semanticLabel: 'Your rating',
        value: 4,
        onChanged: (stars) => setState(() => rating = stars),
      ),
      'NeumorphicFileUpload': (context) {
        void pick() {}
        const names = ['Lease.pdf'];
        void remove(int index) {}
        return NeumorphicFileUpload(
          hint: const Text('PDF or image, up to 10 MB'),
          onPressed: pick,
          files: names,
          onRemove: remove,
        );
      },
      'NeumorphicPasswordField': (context) {
        void setPassword(String password) {}
        return NeumorphicPasswordField(
          labelText: 'Password',
          onChanged: setPassword,
        );
      },
      'NeumorphicInputGroup': (context) {
        final site = _own(TextEditingController());
        return NeumorphicInputGroup(
          labelText: 'Website',
          prefix: 'https://',
          suffix: '.com',
          controller: site,
        );
      },
      'NeumorphicCombobox': (context) {
        const towns = ['Leeds', 'York'];
        void setTown(String town) {}
        return NeumorphicCombobox<String>(
          labelText: 'Town',
          options: towns,
          onSelected: setTown,
        );
      },
      'NeumorphicMultiSelect': (context) {
        const guests = ['Ada'];
        void setGuests(List<String> guests) {}
        const people = ['Ada', 'Ben'];
        return NeumorphicMultiSelect<String>(
          labelText: 'Guests',
          values: guests,
          onChanged: setGuests,
          options: people,
        );
      },
      'NeumorphicFormField': (context) {
        final email = _own(TextEditingController());
        return NeumorphicFormField(
          labelText: 'Email',
          helperText: 'The receipt goes here',
          required: true,
          child: NeumorphicTextField(controller: email),
        );
      },
      'NeumorphicRangeSlider': (context) {
        void setPrice(RawRangeValues values) {}
        return NeumorphicRangeSlider(
          labelText: 'Price',
          values: const RawRangeValues(60, 140),
          max: 300,
          onChanged: setPrice,
        );
      },
      'NeumorphicColorPicker': (context) {
        final colour = _own(RawColorController());
        return NeumorphicColorPicker(controller: colour);
      },
      'NeumorphicColorPicker on its own controller': (context) =>
          NeumorphicColorPicker(
            initialColor: NeumorphicTheme.of(context).colors.accent,
            onChanged: (colour) {},
          ),
      'NeumorphicFlatScope': (context) => NeumorphicFlatScope(
        child: NeumorphicButton(onPressed: () {}, child: const Text('Save')),
      ),
      'NeumorphicSurface': (context) => const NeumorphicSurface(
        cast: NeumorphicSurfaceLevel.part,
        padding: EdgeInsets.all(16),
        child: Text('Raised content'),
      ),
      'NeumorphicSlab': (context) => const NeumorphicSlab(
        child: NeumorphicKvRow(
          label: Text('A label'),
          value: Text('A value'),
          isFirst: true,
        ),
      ),
      'NeumorphicWell': (context) => const NeumorphicWell(
        padding: EdgeInsets.all(14),
        child: NeumorphicStepRow(time: Text('09:00'), title: Text('A step')),
      ),
      'NeumorphicText': (context) => const NeumorphicText(
        'Lights on: *5 of 9*',
        style: TextStyle(fontSize: 16),
      ),
      'NeumorphicEyebrow': (context) => const NeumorphicEyebrow('TODAY'),
      'NeumorphicSectionHeader': (context) => const NeumorphicSectionHeader(
        title: Text('This week'),
        subtitle: Text('3 of 7 done'),
      ),
      'NeumorphicCard': (context) => const NeumorphicCard(
        title: Text('This week'),
        subtitle: Text('3 of 7 done'),
        children: [
          NeumorphicKvRow(
            label: Text('A label'),
            value: Text('A value'),
            isFirst: true,
          ),
        ],
      ),
      'NeumorphicWallSet': (context) => const NeumorphicWallSet(
        title: Text('Modes'),
        subtitle: Text('Next at 22:30'),
        child: NeumorphicPushGroup(items: []),
      ),
      'NeumorphicSubHead': (context) => const NeumorphicSubHead(
        title: Text('Rooms'),
        subtitle: Text('Three available'),
      ),
      'NeumorphicPageHead': (context) => const NeumorphicPageHead(
        overline: Text('Today, 13:05'),
        title: Text('A page'),
        subtitle: Text('4 items'),
      ),
      'NeumorphicLabel': (context) => const NeumorphicLabel('EMAIL'),
      'NeumorphicStatus': (context) =>
          const NeumorphicStatus(label: Text('On, 30%'), live: true),
      'NeumorphicTag': (context) => const NeumorphicTag(label: Text('New')),
      'NeumorphicDivider': (context) => const NeumorphicDivider(space: 24),
      'NeumorphicListSection': (context) {
        void open() {}
        return NeumorphicListSection(
          label: const Text('Account'),
          children: [
            NeumorphicListTile(title: const Text('Profile'), onPressed: open),
          ],
        );
      },
      'NeumorphicDisclosure': (context) {
        const details = 'Breakfast and parking.';
        return const NeumorphicDisclosure(
          title: Text('What is included?'),
          child: Text(details),
        );
      },
      'NeumorphicTable': (context) => const NeumorphicTable(
        columns: [
          NeumorphicTableColumn(label: Text('Item')),
          NeumorphicTableColumn(label: Text('Paid'), numeric: true),
        ],
        rows: [
          NeumorphicTableRow(['Dinner', '84.00']),
        ],
      ),
      'NeumorphicChromeScope': (context) => const NeumorphicChromeScope(
        brand: NeumorphicBrand(name: Text('Home')),
        nav: [],
        selectedIndex: 0,
        child: Text('Page content'),
      ),
      'NeumorphicHost': (context) =>
          const NeumorphicHost(child: Text('Themed content')),
      'NeumorphicPreview': (context) => const NeumorphicPreview(
        child: NeumorphicScaffold(body: Text('A preview')),
      ),
      'NeumorphicThemeData.shapeScheme': (context) =>
          NeumorphicThemeData.porcelain().copyWith(
            shapeScheme: NeumorphicThemeData.defaultShapeScheme.copyWith(
              corners: NeumorphicThemeData.defaultShapeScheme.corners.copyWith(
                medium: 16,
              ),
              depth: .75,
            ),
          ),
      'NeumorphicShapes': (context) {
        final well = NeumorphicTheme.of(context).shapes
            .corner(NeumorphicTheme.of(context).shapes.well);
        return well;
      },
      'NeumorphicDensity': (context) {
        final theme = NeumorphicThemeData.porcelain().copyWith(
          density: NeumorphicDensity.compact,
        );
        return theme;
      },
      'NeumorphicTypeface': (context) {
        final theme = NeumorphicThemeData.porcelain().copyWith(
          typeface: const NeumorphicTypeface.app(
            display: 'Brand Display',
            text: 'Brand Text',
          ),
        );
        return theme;
      },
      'NeumorphicMotion': (context) {
        final theme = NeumorphicThemeData.porcelain();
        return theme.copyWith(
          motion: const NeumorphicMotion(raise: Duration(milliseconds: 260)),
        );
      },
      'NeumorphicFill': (context) =>
          const NeumorphicFill(maxWidth: 640, child: Text('A bounded column')),
      'NeumorphicGrow': (context) => const NeumorphicColumn(
        children: [NeumorphicGrow(child: Text('Fills spare height'))],
      ),
      'NeumorphicColumn': (context) => const NeumorphicColumn(
        gap: 16,
        children: [Text('First'), Text('Second')],
      ),
      'NeumorphicEqualRow': (context) => const NeumorphicEqualRow(
        flex: [1, 1],
        gap: 12,
        children: [Text('Left'), Text('Right')],
      ),
      'NeumorphicRow': (context) => const NeumorphicRow(
        spans: [8, 4],
        children: [Text('Main'), Text('Aside')],
      ),
      'NeumorphicFitRow': (context) => const NeumorphicFitRow(
        fill: 1,
        children: [Icon(NeumorphicGlyphs.house), Text('The flexible label')],
      ),
      'NeumorphicGridOf': (context) => const NeumorphicGridOf(
        columns: 2,
        children: [Text('First'), Text('Second')],
      ),
      'NeumorphicSplit': (context) => NeumorphicSplit(
        start: const Text('Title'),
        end: const Text('Details'),
      ),
      'NeumorphicBeside': (context) => NeumorphicBeside(
        object: const NeumorphicMonogram('AB'),
        child: const NeumorphicKvRow(
          label: Text('A word'),
          value: Text('A value'),
          isFirst: true,
        ),
      ),
      'NeumorphicLocalizations': (context) {
        const home = Text('Home');
        return const MaterialApp(
          localizationsDelegates: [NeumorphicLocalizations.delegate],
          home: home,
        );
      },
      'NeumorphicTabBar': (context) {
        const index = 0;
        void select(int index) {}
        return NeumorphicTabBar(
          tabs: const [Text('Today'), Text('Week')],
          selectedIndex: index,
          onChanged: select,
        );
      },
      'NeumorphicPageDots': (context) {
        void jump(int page) {}
        return NeumorphicPageDots(
          count: 4,
          selectedIndex: page,
          semanticLabel: 'Introduction',
          onChanged: jump,
        );
      },
      'NeumorphicStepProgress': (context) => const NeumorphicStepProgress(
        count: 4,
        currentStep: 1,
        name: Text('Choose a space'),
      ),
      'NeumorphicPagination': (context) => NeumorphicPagination(
        count: 12,
        page: page,
        onChanged: (next) => setState(() => page = next),
      ),
      'NeumorphicBreadcrumb': (context) {
        void home() {}
        void rooms() {}
        return NeumorphicBreadcrumb(
          crumbs: [
            NeumorphicCrumb(label: const Text('Home'), onPressed: home),
            NeumorphicCrumb(label: const Text('Rooms'), onPressed: rooms),
            const NeumorphicCrumb(label: Text('Kitchen')),
          ],
        );
      },
      'NeumorphicCarouselView': (context) {
        const rooms = ['Kitchen', 'Study'];
        return NeumorphicCarouselView(
          semanticLabel: 'Rooms',
          height: 220,
          children: [
            for (final room in rooms) NeumorphicPictureCard(title: Text(room)),
          ],
        );
      },
      'NeumorphicCarouselView.controller': (context) {
        final pager = _own(RawCarouselController());
        return NeumorphicCarouselView(
          controller: pager,
          semanticLabel: 'Photos',
          children: const [Text('One'), Text('Two'), Text('Three')],
        );
      },
      'NeumorphicLed': (context) => const NeumorphicLed(),
      'NeumorphicLiveText': (context) => const NeumorphicLiveText(
        'On, 30%',
        icon: Icon(NeumorphicGlyphs.flame),
      ),
      'NeumorphicShapeMark': (context) =>
          const NeumorphicShapeMark(NeumorphicMarkShape.ring),
      'NeumorphicMonogram': (context) =>
          const NeumorphicMonogram('MA', led: true),
      'NeumorphicIconWell': (context) =>
          const NeumorphicIconWell(Icon(NeumorphicGlyphs.lock), live: true),
      'NeumorphicBrandMark': (context) => const NeumorphicBrandMark(size: 36),
      'NeumorphicMark': (context) => const NeumorphicMark(size: 44),
      'NeumorphicEngraved': (context) => const NeumorphicEngraved(),
      'NeumorphicPopover': (context) => NeumorphicPopover(
        semanticLabel: 'Opening hours',
        trigger: (context, toggle) =>
            NeumorphicButton(onPressed: toggle, child: const Text('Hours')),
        content: const Text('Nine to six'),
      ),
      'NeumorphicHoverCard': (context) {
        void openMarta() {}
        return NeumorphicHoverCard(
          content: const Text('Host since 2019'),
          child: NeumorphicLink(
            onPressed: openMarta,
            child: const Text('Marta'),
          ),
        );
      },
      'NeumorphicSheet': (context) {
        void apply() {}
        const filters = Text('Filters');
        return NeumorphicSheet(
          title: const Text('Filters'),
          actions: [
            NeumorphicButton.filled(
              onPressed: apply,
              child: const Text('Show 12 rooms'),
            ),
          ],
          child: filters,
        );
      },
      'showNeumorphicSheet': (context) {
        const filters = Text('Filters');
        WidgetsBinding.instance.addPostFrameCallback((_) {
          showNeumorphicSheet<void>(
            context,
            builder: (context, close) => NeumorphicSheet(
              title: const Text('Filters'),
              onClose: close,
              child: filters,
            ),
          );
        });
        return null;
      },
      'NeumorphicCommand': (context) {
        void book() {}
        return NeumorphicCommand(
          commands: [
            RawCommand(
              label: 'New booking',
              group: 'Bookings',
              onPressed: book,
            ),
          ],
        );
      },
      'showNeumorphicCommand': (context) {
        final commands = [RawCommand(label: 'New booking', onPressed: () {})];
        WidgetsBinding.instance.addPostFrameCallback((_) {
          showNeumorphicCommand(context, commands: commands);
        });
        return null;
      },
      'NeumorphicMenuBar': (context) {
        void create() {}
        return NeumorphicMenuBar(
          menus: [
            RawMenuEntry(
              label: 'File',
              children: [RawMenuEntry(label: 'New', onPressed: create)],
            ),
          ],
        );
      },
      'NeumorphicContextMenu': (context) {
        void rename() {}
        return NeumorphicContextMenu(
          menuChildren: [RawMenuEntry(label: 'Rename', onPressed: rename)],
          child: const Text('Hall lamp'),
        );
      },
      'NeumorphicToaster': (context) {
        const child = Text('Content');
        return const NeumorphicToaster(child: child);
      },
      'NeumorphicDatePicker': (context) {
        final date = DateTime(2026, 11, 14);
        void chooseDate(DateTime date) {}
        return NeumorphicDatePicker(value: date, onChanged: chooseDate);
      },
      'NeumorphicTimePicker': (context) {
        const time = NeumorphicTime(9, 30);
        void choose(NeumorphicTime time) {}
        return NeumorphicTimePicker(
          value: time,
          minuteStep: 15,
          onChanged: choose,
        );
      },
      'showNeumorphicDatePicker': (context) {
        final selected = DateTime(2026, 11, 14);
        WidgetsBinding.instance.addPostFrameCallback((_) async {
          final date = await showNeumorphicDatePicker(context, value: selected);
          _keep(date);
        });
        return null;
      },
      'showNeumorphicTimePicker': (context) {
        const selected = NeumorphicTime(9, 30);
        WidgetsBinding.instance.addPostFrameCallback((_) async {
          final time = await showNeumorphicTimePicker(context, value: selected);
          _keep(time);
        });
        return null;
      },
      'showNeumorphicDialog': (context) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          showNeumorphicDialog<bool>(
            context,
            builder: (context) => NeumorphicDialog(
              title: const Text('Keep this?'),
              actions: [
                NeumorphicButton.filled(
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text('Keep'),
                ),
              ],
            ),
          );
        });
        return null;
      },
      'NeumorphicDialog': (context) {
        void save() {}
        return NeumorphicDialog(
          title: const Text('Save changes?'),
          message: const Text('Your changes will be kept.'),
          actions: [
            NeumorphicButton.filled(onPressed: save, child: const Text('Save')),
          ],
        );
      },
      'showNeumorphicBottomSheet': (context) {
        const filters = Text('Filters');
        WidgetsBinding.instance.addPostFrameCallback((_) {
          showNeumorphicBottomSheet<void>(
            context,
            builder: (context) => const NeumorphicBottomSheet(
              title: Text('Filters'),
              child: filters,
            ),
          );
        });
        return null;
      },
      'NeumorphicBottomSheet': (context) {
        void apply() {}
        const filters = Text('Filters');
        return NeumorphicBottomSheet(
          title: const Text('Filters'),
          actions: [
            NeumorphicButton.filled(
              onPressed: apply,
              child: const Text('Apply'),
            ),
          ],
          child: filters,
        );
      },
      'NeumorphicMenu': (context) {
        void choose(String value) {}
        return NeumorphicMenu<String>(
          items: const [NeumorphicMenuItem('copy', label: Text('Copy'))],
          onSelected: choose,
        );
      },
      'showNeumorphicMenu': (context) {
        const rect = Rect.fromLTWH(100, 100, 40, 40);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          showNeumorphicMenu<String>(
            context,
            anchor: rect,
            items: const [NeumorphicMenuItem('copy', label: Text('Copy'))],
          );
        });
        return null;
      },
      'NeumorphicTooltipFace': (context) =>
          const NeumorphicTooltipFace(message: 'Share this view'),
      'showNeumorphicTooltip': (context) {
        const rect = Rect.fromLTWH(100, 100, 40, 40);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          final tip = showNeumorphicTooltip(
            context,
            message: 'Share',
            anchor: rect,
          );
          _keep(tip);
        });
        return null;
      },
      'NeumorphicTooltip': (context) {
        void share() {}
        return NeumorphicTooltip(
          message: 'Share',
          child: NeumorphicRoundButton(
            const Icon(NeumorphicGlyphs.info),
            semanticLabel: 'Share',
            onPressed: share,
          ),
        );
      },
      'NeumorphicSnackBar': (context) {
        void undo() {}
        return NeumorphicSnackBar(
          message: const Text('Saved'),
          tone: NeumorphicTone.success,
          actionLabel: const Text('Undo'),
          onAction: undo,
        );
      },
      'showNeumorphicSnackBar': (context) {
        void undo() {}
        WidgetsBinding.instance.addPostFrameCallback((_) {
          showNeumorphicSnackBar(
            context,
            message: 'Saved',
            actionLabel: 'Undo',
            onAction: undo,
          );
        });
        return null;
      },
      'NeumorphicTimelineStop': (context) => const NeumorphicTimelineStop(
        time: Text('19:45'),
        title: Text('Doors open'),
        state: NeumorphicStepStatus.live,
      ),
      'NeumorphicTimeline': (context) => const NeumorphicTimeline(
        stops: [
          NeumorphicTimelineStop(time: Text('18:00'), title: Text('Booked')),
          NeumorphicTimelineStop(
            time: Text('19:45'),
            title: Text('Seated'),
            state: NeumorphicStepStatus.live,
          ),
        ],
      ),
      'NeumorphicDescriptionList': (context) =>
          const NeumorphicDescriptionList([
            NeumorphicDescription(term: Text('Table'), details: Text('12')),
            NeumorphicDescription(term: Text('Guests'), details: Text('4')),
          ]),
      'NeumorphicMeter': (context) => const NeumorphicMeter(
        label: Text('Storage'),
        value: 42,
        max: 50,
        high: 45,
        valueLabel: Text('42 of 50 GB'),
      ),
      'NeumorphicStatusView': (context) {
        void retry() {}
        return NeumorphicStatusView.error(
          title: const Text('Could not load'),
          message: const Text('Check your connection.'),
          onAction: retry,
        );
      },
      'NeumorphicRuled': (context) =>
          const NeumorphicRuled(child: Text('A row')),
      'NeumorphicList': (context) => const NeumorphicList(
        children: [
          NeumorphicKvRow(label: Text('A'), value: Text('1'), isFirst: true),
          NeumorphicKvRow(label: Text('B'), value: Text('2')),
        ],
      ),
      'NeumorphicKvRow': (context) => const NeumorphicKvRow(
        label: Text('A label'),
        value: Text('A value'),
        isFirst: true,
      ),
      'NeumorphicTotalRow': (context) =>
          const NeumorphicTotalRow(label: Text('Total'), value: Text('1,204')),
      'NeumorphicStepRow': (context) => const NeumorphicStepRow(
        time: Text('19:45'),
        title: Text('A step, now'),
        value: Text('21.5'),
        state: NeumorphicStepStatus.live,
      ),
      'NeumorphicWhoRow': (context) => const NeumorphicWhoRow(
        initials: 'MA',
        name: Text('A name'),
        note: Text('Here since 17:40'),
        led: true,
        isFirst: true,
      ),
      'NeumorphicListTile': (context) => NeumorphicListTile(
        title: const Text('A title'),
        subtitle: const Text('A small line'),
        leading: const NeumorphicIconWell(
          Icon(NeumorphicGlyphs.lock),
          live: true,
        ),
        trailing: const NeumorphicStatus(label: Text('Held')),
        action: NeumorphicButton(onPressed: () {}, child: const Text('Open')),
      ),
      'NeumorphicTodoRow': (context) => NeumorphicTodoRow(
        title: const Text('A thing to do'),
        note: const Text('Due today'),
        live: true,
        onChanged: (v) {},
      ),
      'NeumorphicLevelRow': (context) => NeumorphicLevelRow(
        icon: const Icon(NeumorphicGlyphs.lamp),
        title: const Text('A lamp'),
        state: const Text('On, 30%'),
        value: true,
        level: .3,
        figure: const Text('30%'),
        onChanged: (v) {},
        onLevelChanged: (v) {},
      ),
      'NeumorphicStats': (context) => const NeumorphicStats([
        NeumorphicStat(
          label: Text('Using now'),
          value: Text('1.8'),
          unit: Text('kW'),
        ),
        NeumorphicStat(
          label: Text('Made'),
          value: Text('3.0'),
          unit: Text('kWh'),
        ),
      ]),
      'NeumorphicFigure': (context) => const NeumorphicFigure(
        value: Text('17.8'),
        unit: Text('kWh used'),
        delta: Text('9% below yesterday'),
        icon: Icon(NeumorphicGlyphs.trendingDown),
      ),
      'NeumorphicNudge': (context) => NeumorphicNudge(
        title: const Text('This has been on since 16:10.'),
        note: const Text('Nobody is using it.'),
        icon: const Icon(NeumorphicGlyphs.lamp),
        action: NeumorphicButton.filled(
          icon: const Icon(NeumorphicGlyphs.power),
          onPressed: () {},
          child: const Text('Turn off'),
        ),
      ),
      'NeumorphicFormGroup': (context) {
        const ways = [
          NeumorphicButtonSegment('card', label: Text('Card')),
          NeumorphicButtonSegment('bank', label: Text('Bank')),
        ];
        const way = 'card';
        void setWay(String way) {}
        return NeumorphicFormGroup(
          labelText: 'Pay with',
          child: NeumorphicSegmentedButton<String>(
            semanticLabel: 'Pay with',
            segments: ways,
            value: way,
            onChanged: setWay,
          ),
        );
      },
      'NeumorphicEmptyState': (context) => const NeumorphicEmptyState(
        title: Text('Nothing here yet'),
        body: Text('It will show up here when the first one comes in.'),
      ),
      'NeumorphicBorder': (context) {
        final border = const NeumorphicCircleBorder().fit(
          const Size.square(40),
        );
        final padding = border.dimensions;
        return padding;
      },
      'NeumorphicRoundedBorder': (context) => const NeumorphicRoundedBorder(
        borderRadius: BorderRadiusDirectional.only(
          topStart: Radius.circular(20),
          bottomEnd: Radius.circular(8),
        ),
      ),
      'NeumorphicShapes.nested': (context) {
        final cell = NeumorphicShapes.nested(
          const NeumorphicRoundedBorder(radius: 12),
          4,
        );
        _keep(cell);
        return null;
      },
      'NeumorphicThemeData.shapeRanges': (context) => NeumorphicThemeData
          .shapeRanges
          .contains(NeumorphicThemeData.defaultShapeScheme),
      'NeumorphicStadiumBorder': (context) =>
          const NeumorphicStadiumBorder(maxRadius: 24),
      'NeumorphicCircleBorder': (context) =>
          const NeumorphicCircleBorder(diameter: 48),
      'NeumorphicCellBorder': (context) =>
          // The middle of three equal cells, 100 wide, in a 300 x 48 capsule bank.
          const NeumorphicCellBorder(
            bank: NeumorphicStadiumBorder(),
            reach: EdgeInsets.only(left: 100, right: 100),
          ),
      'NeumorphicActionSheet': (context) {
        void act(String choice) {}
        return NeumorphicActionSheet<String>(
          title: const Text('This booking'),
          actions: const [
            NeumorphicActionSheetAction('move', label: Text('Move it')),
            NeumorphicActionSheetAction(
              'cancel',
              label: Text('Cancel it'),
              destructive: true,
            ),
          ],
          onSelected: act,
        );
      },
      'showNeumorphicActionSheet': (context) {
        const actions = [
          NeumorphicActionSheetAction('move', label: Text('Move it')),
        ];
        WidgetsBinding.instance.addPostFrameCallback((_) async {
          final choice = await showNeumorphicActionSheet<String>(
            context,
            title: 'This booking',
            actions: actions,
          );
          _keep(choice);
        });
        return null;
      },
      'NeumorphicAvatarGroup': (context) => const NeumorphicAvatarGroup([
        NeumorphicFace('NW', name: 'Nia Walker'),
        NeumorphicFace('AK', name: 'Amir Khan'),
      ]),
      'NeumorphicStatesScope': (context) {
        final states = NeumorphicStatesScope.of(context);
        return states;
      },
      'AnimatedNeumorphicShape': (context) {
        const fill = Color(0xFFE6E9EF);
        return AnimatedNeumorphicShape(
          shape: pressed
              ? const NeumorphicStadiumBorder()
              : const NeumorphicRoundedBorder(),
          builder: (context, shape) => DecoratedBox(
            decoration: ShapeDecoration(color: fill, shape: shape!),
          ),
        );
      },
      'RawStyleOf': (context) {
        final style = NeumorphicTheme.of(context).cardStyle;
        const states = <WidgetState>{};
        final colors = NeumorphicTheme.of(context).colors;
        final look = RawStyleOf([
          style,
          NeumorphicTheme.of(context).chipStyle,
        ], states);
        final fill = look.fill ?? colors.faceStart;
        return fill;
      },
      'neumorphicStateInk': (context) {
        final style = NeumorphicTheme.of(context).textFieldStyle;
        final theme = NeumorphicTheme.of(context);
        const states = {WidgetState.error};
        final look = neumorphicStateInk(
          neumorphicStyleOf([style, theme.textFieldStyle], states),
          theme.colors,
        );
        return look;
      },
      'neumorphicRim': (context) {
        final style = NeumorphicTheme.of(context).cardStyle;
        final theme = NeumorphicTheme.of(context);
        final look = RawStyleOf([style, theme.cardStyle], const {});
        final rim = neumorphicRim(theme, look, theme.colors.edge);
        return rim;
      },
      'NeumorphicBanner': (context) => const NeumorphicBanner(
        message: Text('Your card expires soon.'),
        title: Text('Renew your card'),
        tone: NeumorphicTone.warning,
      ),
      'NeumorphicCircularProgressIndicator': (context) =>
          const NeumorphicCircularProgressIndicator(
            value: .4,
            semanticLabel: 'Uploading',
            size: 32,
          ),
      'NeumorphicLinearProgressIndicator': (context) =>
          const NeumorphicLinearProgressIndicator(
            value: .4,
            label: Text('Uploading'),
            note: Text('4 of 10 files'),
          ),
      'NeumorphicSkeleton': (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: true),
        child: const NeumorphicSkeleton.lines(3),
      ),
      'NeumorphicSuccessState': (context) {
        final nextButton = NeumorphicButton.filled(
          onPressed: () {},
          child: const Text('Next'),
        );
        return NeumorphicSuccessState(
          title: const Text('All set'),
          message: const Text('Your changes are saved.'),
          action: nextButton,
        );
      },
      'NeumorphicBadge': (context) => const NeumorphicBadge(
        3,
        semanticLabel: '3 unread',
        child: Icon(NeumorphicGlyphs.bell),
      ),
      'neumorphicPageTransitions': (context) {
        const home = Text('Home');
        return MaterialApp(
          theme: ThemeData(
            pageTransitionsTheme: const PageTransitionsTheme(
              builders: neumorphicPageTransitions,
            ),
          ),
          home: home,
        );
      },
      'NeumorphicThemeData': (context) => NeumorphicThemeData(
        colors: NeumorphicThemeData.porcelain().colors,
        relief: const NeumorphicReliefStyle(form: NeumorphicForm.convex),
      ),
      'NeumorphicThemeData.glyphs': (context) =>
          NeumorphicThemeData.porcelain().copyWith(
            glyphs: NeumorphicThemeData.lucide.merge(
              const RawGlyphs.icons({
                RawGlyph.more: NeumorphicGlyphs.ellipsisVertical,
              }),
            ),
          ),
      'NeumorphicReliefStyle': (context) =>
          NeumorphicThemeData.porcelain().copyWith(
            relief: const NeumorphicReliefStyle(
              form: NeumorphicForm.convex,
              intensity: 1.2,
              light: AlignmentDirectional.topEnd,
            ),
          ),
      'NeumorphicReliefStyle.slot': (context) => const NeumorphicStyle(
        slots: {
          NeumorphicReliefStyle.slot: WidgetStatePropertyAll(
            NeumorphicReliefStyle(form: NeumorphicForm.dome),
          ),
        },
      ),
      'NeumorphicReliefStyle.asStyle': (context) => NeumorphicButton(
        style: const NeumorphicReliefStyle(form: NeumorphicForm.convex)
            .asStyle(),
        onPressed: () {},
        child: const Text('Play'),
      ),
      'NeumorphicThemeData.from': (context) {
        final theme = NeumorphicThemeData.from(
          ground: const Color(0xFFE8E3ED),
          pigment: const Color(0xFF7542A3),
        );
        return theme;
      },
      'NeumorphicThemeData.pageTransitionBuilders': (context) {
        const home = Text('Home');
        return MaterialApp(
          theme: ThemeData(
            pageTransitionsTheme: PageTransitionsTheme(
              builders: NeumorphicThemeData.porcelain().pageTransitionBuilders,
            ),
          ),
          home: home,
        );
      },
      'NeumorphicTheme': (context) {
        const home = Text('Home');
        return NeumorphicTheme(
          data: NeumorphicThemeData.porcelain(),
          child: home,
        );
      },
      'NeumorphicWheelPicker': (context) {
        const guests = 2;
        void setGuests(int guests) {}
        return NeumorphicWheelPicker<int>(
          semanticLabel: 'Guests',
          items: const [1, 2, 3, 4, 5, 6],
          value: guests,
          onChanged: setGuests,
        );
      },
      'NeumorphicOutOfUse': (context) {
        const face = Text('Face');
        return NeumorphicOutOfUse(off: onPressed == null, child: face);
      },
      'NeumorphicGableArt': (context) => const NeumorphicGableArt(),
      'NeumorphicLegend': (context) => const NeumorphicLegend([
        NeumorphicLegendItem('Used'),
        NeumorphicLegendItem('Made', kind: NeumorphicLegendSwatch.live),
      ]),
      'NeumorphicTwoWayBars': (context) => const NeumorphicTwoWayBars(
        above: [.6, .5, 1.1],
        below: {1: .3},
        slots: 24,
        now: 2.5,
        labels: {0: '00', 6: '06', 12: '12'},
        nowLabel: '02:30',
        keys: [
          NeumorphicLegendItem('Used'),
          NeumorphicLegendItem('Made', kind: NeumorphicLegendSwatch.live),
        ],
      ),
      'NeumorphicColumnBars': (context) => const NeumorphicColumnBars(
        values: [23.9, 22.1, 17.8],
        labels: ['Mon', 'Tue', 'Wed'],
        now: 2,
        nowLabel: 'Today',
        forecast: 20.6,
      ),
      'NeumorphicStepLine': (context) => const NeumorphicStepLine(
        readings: [(0, 18.6), (12, 17.6), (20, 21)],
        steps: [(0, 17), (6.5, 20.5), (24, 17)],
        now: 20,
        xMax: 24,
        yMin: 16,
        yMax: 22,
        yTicks: [17, 19, 21],
        yLabel: '°',
        xLabels: [(0, '00'), (12, '12'), (24, '24')],
      ),
      'NeumorphicShareBars': (context) => const NeumorphicShareBars(
        rows: [
          NeumorphicShare('A kind', '9.4', .53),
          NeumorphicShare('Another', '3.1', .17),
        ],
      ),
      'NeumorphicDayTray': (context) => const NeumorphicDayTray(
        from: 8,
        to: 18,
        now: '13:05',
        events: [
          NeumorphicTrayEvent(
            start: '09:00',
            end: '10:00',
            title: 'A thing',
            detail: '09:00 to 10:00',
            mark: NeumorphicMarkShape.solid,
          ),
        ],
      ),
      'NeumorphicMonth': (context) => const NeumorphicMonth(
        year: 2026,
        month: 11,
        today: 11,
        marked: {2, 3, 4, 9},
      ),
      'NeumorphicPushGroup': (context) => const NeumorphicPushGroup(
        items: [
          NeumorphicPush(
            icon: Icon(NeumorphicGlyphs.sun),
            label: 'Day',
            note: 'Ran 06:45',
          ),
          NeumorphicPush(
            icon: Icon(NeumorphicGlyphs.moon),
            label: 'Night',
            note: 'Since 22:30',
            selected: true,
          ),
        ],
      ),
      'NeumorphicNote': (context) => const NeumorphicNote(
        icon: Icon(NeumorphicGlyphs.zap),
        title: 'A short note about the page.',
      ),
      'NeumorphicDial': (context) => NeumorphicDial(
        value: 21.5,
        min: 10,
        max: 30,
        now: 21,
        label: 'Rising to',
        labelIcon: const Icon(NeumorphicGlyphs.flame),
        figure: '21.5°',
        sub: 'Now 21.0°',
        onDecrease: () {},
        onIncrease: () {},
      ),
      'NeumorphicSpanDial': (context) => const NeumorphicSpanDial(
        start: '12:30',
        end: '13:15',
        elapsed: 35,
        total: 45,
        tag: '13:05',
        figure: '10',
        unit: 'min left',
        title: 'A thing that is on now',
        note: 'A place',
      ),
      'NeumorphicMiniDial': (context) => const NeumorphicMiniDial(
        value: 21.5,
        min: 10,
        max: 30,
        now: 21,
        figure: '21.0°',
        live: true,
      ),
      'NeumorphicGauge': (context) => const NeumorphicGauge(
        value: 21.5,
        min: 10,
        max: 30,
        now: 21,
        figure: '21.0°',
        name: 'A zone',
        note: 'Rising to 21.5°',
        noteIcon: Icon(NeumorphicGlyphs.flame),
        live: true,
      ),
      'NeumorphicKnob': (context) => const NeumorphicKnob(value: .38),
      'NeumorphicKnobRow': (context) =>
          const NeumorphicKnobRow(value: .38, label: 'Level', figure: '38%'),
      'NeumorphicHeroBand': (context) => const NeumorphicHeroBand(
        object: NeumorphicMiniDial(value: 40, figure: '40'),
        overline: 'Now',
        title: 'A title',
        body: 'A line about it',
      ),
      'NeumorphicRelief': (context) => const NeumorphicRelief(
        title: '14',
        subtitle: 'A place',
        count: '*5 of 9* on',
        courses: [
          NeumorphicCourse('Upper', [
            NeumorphicBay(name: 'A room', figure: '18.2', note: 'Off'),
          ]),
        ],
      ),
    },
    wrap: (child) => neumorphicApp(NeumorphicToaster(child: child)),
    skip: _skip,
    lib: _lib,
  );
}
