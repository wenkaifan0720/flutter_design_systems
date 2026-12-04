// Every doc example in Minimal's lib, compiled and run: each `/// Example:`
// line and each fenced dart block is written out below as the body of an
// entry, so an example that stops compiling fails analysis; the first test
// fails when lib has an example this file lacks; the rest build each widget
// example, and make each call (a sheet shown, a route pushed) after the
// first frame, in a bare app.
//
// The names an example takes as the caller's own (a callback, a value, its
// setter, a controller) are made here first, as the docs say the caller
// does.

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:minimal_ui/minimal_ui.dart';
import 'package:minimal_ui/minimal_host.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'doc_examples.dart';
import 'support/palettes.dart';

/// What the caller made for an example, disposed once its tree is gone.
final List<VoidCallback> _disposers = [];

T _own<T extends ChangeNotifier>(T value) {
  _disposers.add(value.dispose);
  return value;
}

/// Makes [call] after the first frame (a sheet shown, a route pushed), as a
/// caller's tap would.
Object? _later(FutureOr<void> Function() call) {
  WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_run(call)));
  return null;
}

Future<void> _run(FutureOr<void> Function() call) async => call();

/// A value an example makes and goes on to use.
void _use(Object? value) {}

/// A bare app, its pages under the standard theme.
Widget _wrap(Widget child) => MaterialApp(
  debugShowCheckedModeBanner: false,
  builder: (context, page) =>
      MinimalTheme(data: MinimalThemeData.standard(), child: page!),
  home: Material(type: MaterialType.transparency, child: child),
);

// --- the caller's own -------------------------------------------------------

// What a caller does when a part calls back: any of these takes the value
// it is given, or none.
void add([Object? _]) {}
void archive([Object? _]) {}
void billing([Object? _]) {}
void close([Object? _]) {}
void copy([Object? _]) {}
void create([Object? _]) {}
void day([Object? _]) {}
void delete([Object? _]) {}
void go([Object? _]) {}
void logAll([Object? _]) {}
void open([Object? _]) {}
void openProfile([Object? _]) {}
void openSearch([Object? _]) {}
void pick([Object? _]) {}
void pickGoal([Object? _]) {}
void pickRepeat([Object? _]) {}
void pickStatus([Object? _]) {}
void pickTime([Object? _]) {}
void refund([Object? _]) {}
void remove([Object? _]) {}
void rename([Object? _]) {}
void reset([Object? _]) {}
void setPalette([Object? _]) {}
void restore([Object? _]) {}
void save([Object? _]) {}
void saveAs([Object? _]) {}
void search([Object? _]) {}
void send([Object? _]) {}
void setAnother([Object? _]) {}
void setChosen([Object? _]) {}
void setCity([Object? _]) {}
void setColour([Object? _]) {}
void setDay([Object? _]) {}
void setFilter([Object? _]) {}
void setFormats([Object? _]) {}
void setLabels([Object? _]) {}
void setOn([Object? _]) {}
void setPage([Object? _]) {}
void setPages([Object? _]) {}
void setPart([Object? _]) {}
void setPlan([Object? _]) {}
void setPrice([Object? _]) {}
void setRemindAt([Object? _]) {}
void setRepeat([Object? _]) {}
void setStay([Object? _]) {}
void setTab([Object? _]) {}
void setView([Object? _]) {}
void share([Object? _]) {}
void signIn([Object? _]) {}
void toHabits([Object? _]) {}
void toggle([Object? _]) {}
void verify([Object? _]) {}
void week([Object? _]) {}
void move(int from, int to) {}
Future<void> reload() async {}
void setState(VoidCallback change) => change();

// What a caller holds.
final MinimalThemeData t = MinimalThemeData.standard();
int page = 1;
int place = 0;
bool wide = true;
String title = '';
const int tab = 0;
const int view = 0;
const int filter = 1;
const int streak = 12;
bool done = false;
bool remind = true;
int stars = 3;
const bool showNote = true;
const bool picked = true;
const bool another = false;
const bool on = true;
const bool dark = false;
DateTime remindAt = DateTime(2026, 11, 14, 21, 30);
final RawDateRange stay = RawDateRange(
  DateTime(2026, 11, 14),
  DateTime(2026, 11, 18),
);
const Color colour = Color(0xFF2563EB);
const String plan = 'free';
final RawNamedPalette chosen = minimalPalettes.first;
const String value = 'pro';
const String city = 'Lisbon';
const String sort = 'Name';
const List<MinimalMenuItem> sorts = [
  MinimalMenuItem('Name'),
  MinimalMenuItem('Streak'),
];
const double pages = 20;
const List<String> labels = ['Bug'];
const Set<String> formats = {'b'};
const String repeat = 'daily';
const List<MinimalSelectOption<String>> repeats = [
  MinimalSelectOption('daily', 'Every day'),
  MinimalSelectOption('weekly', 'Every week'),
];
const String part = 'crust';
const List<MinimalSelectOption<String>> parts = [
  MinimalSelectOption('crust', 'Crust'),
  MinimalSelectOption('crumb', 'Crumb'),
];
const List<double> weekly = [3, 5, 4, 6, 7, 5, 8];
const List<double> monthly = [12, 15, 14, 18, 21, 19];
const List<String> months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun'];
final List<int> last84 = [for (var i = 0; i < 84; i++) i % 3];
const List<String> photos = ['hero-bakery'];
const List<MinimalUploadFile> uploads = [
  MinimalUploadFile(name: 'orders.csv', progress: 0.4),
];
const List<String> steps = ['Warm up', 'Run', 'Stretch'];
const Map<String, List<String>> folders = {
  'lib': ['lib/main.dart'],
  'test': [],
};
const List<MinimalNavItem> tabs = [
  MinimalNavItem(Icon(LucideIcons.calendarCheck), 'Today'),
  MinimalNavItem(Icon(LucideIcons.listChecks), 'Habits'),
];
final List<({String name, double total})> orders = [
  (name: 'Hanna Berg', total: 24.5),
  (name: 'Ola Dahl', total: 12),
];
const ({String id, String name, int streak}) habit = (
  id: 'read',
  name: 'Read 20 pages',
  streak: 12,
);
const List<({String id, String name, int streak})> habits = [habit];
const Widget form = Text('Name');
const Widget summary = Text('3 of 5 kept');
const Widget heatmap = Text('Heatmap');
const Widget tile = Text('Read 20 pages');
const Widget list = Text('Issues');
const Widget detail = Text('HAB-4');
const Widget details = Text('2 loaves');
const Widget personCard = Text('Ana Lima');
const Widget moreGlyph = Icon(LucideIcons.ellipsis);
const Widget initials = Text('HB');
const Widget app = Text('App');
const Widget row = Text('Read 20 pages');
const List<Widget> rows = [Text('Reminder'), Text('Repeats')];
const List<Widget> fields = [Text('Name')];
const List<Widget> notes = [Text('Note')];
const List<Widget> messages = [Text('Hi')];
const List<Widget> pills = [Text('Daily')];
late final RouterConfig<Object> router;
late final Future<ByteData> bytes;

/// An app's page, as the docs name one.
class InboxPage extends StatelessWidget {
  /// The inbox.
  const InboxPage({super.key});

  @override
  Widget build(BuildContext context) => const Text('Inbox');
}

class HomePage extends StatelessWidget {
  /// The inbox.
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) => const Text('Home');
}

class BooksPage extends StatelessWidget {
  /// The inbox.
  const BooksPage({super.key});

  @override
  Widget build(BuildContext context) => const Text('Books');
}

class SettingsPage extends StatelessWidget {
  /// The inbox.
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) => const Text('Settings');
}

class BookForm extends StatelessWidget {
  /// The inbox.
  const BookForm({super.key});

  @override
  Widget build(BuildContext context) => const Text('New book');
}

/// An app's page, as the docs name one.
class ShelfPage extends StatelessWidget {
  /// The shelf.
  const ShelfPage({super.key});

  @override
  Widget build(BuildContext context) => const Text('Shelf');
}

/// An app's page, as the docs name one.
class BookPage extends StatelessWidget {
  /// A book.
  const BookPage({super.key});

  @override
  Widget build(BuildContext context) => const Text('Book');
}

/// An app's page, as the docs name one.
class TodayPage extends StatelessWidget {
  /// Today.
  const TodayPage({super.key});

  @override
  Widget build(BuildContext context) => const Text('Today');
}

/// An app's page, as the docs name one.
class HabitPage extends StatelessWidget {
  /// A habit.
  const HabitPage({super.key});

  @override
  Widget build(BuildContext context) => const Text('Habit');
}

/// An app's page, as the docs name one.
class NewHabitPage extends StatelessWidget {
  /// A new habit.
  const NewHabitPage({super.key});

  @override
  Widget build(BuildContext context) => const Text('New habit');
}

/// An app, as the docs name one.
class MyApp extends StatelessWidget {
  /// The app.
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) => const Text('App');
}

final Map<String, DocExample> _examples = {
  'MinimalButton': (context) => const MinimalButton(
    onPressed: save,
    style: MinimalStyle(
      shape: WidgetStatePropertyAll(StadiumBorder()),
      padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 20)),
    ),
    child: Text('Save'),
  ),
  'MinimalThemeData': (context) {
    final theme = MinimalThemeData.standard().copyWith(
      components: const MinimalComponentThemes(
        chip: MinimalStyle(shape: WidgetStatePropertyAll(StadiumBorder())),
      ),
    );
    _use(theme);
    return null;
  },
  'MinimalActionBar': (context) => const MinimalActionBar(
    summary: Text('3 of 5 kept'),
    detail: Text('Two to go'),
    label: Text('Log all'),
    onPressed: logAll,
  ),
  'showMinimalActionSheet': (context) => _later(
    () => showMinimalActionSheet(
      context,
      title: const Text('Photo'),
      actions: [
        const MinimalActionSheetAction(Text('Share'), onPressed: share),
        const MinimalActionSheetAction(
          Text('Delete'),
          destructive: true,
          onPressed: delete,
        ),
      ],
    ),
  ),
  'MinimalTimeline': (context) => MinimalTimeline(
    entries: [
      MinimalActivity(at: DateTime(2026, 8, 28, 7, 12), text: 'Marked done'),
    ],
  ),
  'MinimalActivity': (context) => MinimalActivity(
    at: DateTime(2026, 8, 27, 7, 40),
    text: 'Marked done',
    detail: 'note added',
  ),
  'MinimalAvatar': (context) => const MinimalAvatar('Hanna Berg', size: 24),
  'MinimalAvatarGroup': (context) => const MinimalAvatarGroup([
    'Hanna Berg',
    'Oskar Lind',
    'Ines Duarte',
  ], max: 3),
  'MinimalBadge': (context) =>
      const MinimalBadge(count: 3, child: MinimalIcon(LucideIcons.bell)),
  'MinimalBanner': (context) => const MinimalBanner(
    tone: MinimalTone.warning,
    title: Text('Your trial ends Friday'),
    message: Text('Add a card to keep your projects.'),
    actions: [
      MinimalButton(
        size: MinimalButtonSize.small,
        onPressed: billing,
        child: Text('Add card'),
      ),
    ],
  ),
  'MinimalBreadcrumbItem': (context) =>
      const MinimalBreadcrumbItem('HAB-4', mono: true),
  'MinimalBreadcrumb': (context) => const MinimalBreadcrumb(
    crumbs: [
      MinimalBreadcrumbItem('Habits', onPressed: toHabits),
      MinimalBreadcrumbItem('HAB-4', mono: true),
    ],
  ),
  'MinimalButton 2': (context) =>
      const MinimalButton(onPressed: create, child: Text('Create habit')),
  'MinimalButtonGroup': (context) => const MinimalButtonGroup(
    items: [
      MinimalButtonGroupItem(label: Text('Day'), onPressed: day),
      MinimalButtonGroupItem(label: Text('Week'), onPressed: week),
    ],
  ),
  'MinimalCalendar': (context) {
    final day = DateTime(2026, 11, 14);
    return MinimalCalendar(
      firstDate: DateTime(2026),
      lastDate: DateTime(2027),
      value: day,
      onChanged: setDay,
    );
  },
  'MinimalDateRangePicker': (context) => MinimalDateRangePicker(
    labelText: 'Stay',
    firstDate: DateTime(2026),
    lastDate: DateTime(2027),
    value: stay,
    onChanged: setStay,
  ),
  'MinimalCard': (context) => const MinimalCard(child: summary),
  'MinimalCarouselView': (context) => MinimalCarouselView(
    height: 220,
    children: [for (final slot in photos) MinimalMedia.media(slot)],
  ),
  'MinimalCarouselView.controller': (context) {
    final pager = _own(RawCarouselController());
    return MinimalCarouselView(
      controller: pager,
      children: const [Text('One'), Text('Two'), Text('Three')],
    );
  },
  'MinimalBarChart': (context) =>
      const MinimalBarChart([4, 9, 6, 12], labels: ['M', 'T', 'W', 'T']),
  'MinimalSparkline': (context) =>
      MinimalSparkline(weekly, height: 26, color: t.success),
  'MinimalCheckbox': (context) => MinimalCheckbox(
    value: done,
    semanticLabel: 'Meditate',
    onChanged: (v) => setState(() => done = v),
  ),
  'MinimalCheckMark': (context) => const MinimalCheckMark(value: picked),
  'MinimalChip': (context) => MinimalChip(
    const Text('Open'),
    count: 2,
    selected: filter == 1,
    onPressed: () => setFilter(1),
  ),
  'MinimalChipRow': (context) {
    final filters = [(name: 'Open', count: 2), (name: 'Done', count: 5)];
    final on = filters.first;
    return MinimalChipRow(
      children: [
        for (final f in filters)
          MinimalChip(
            Text(f.name),
            count: f.count,
            selected: f == on,
            onPressed: () => pick(f),
          ),
      ],
    );
  },
  'MinimalCodeBlock': (context) => const MinimalCodeBlock(
    'curl -X POST https://api.example.com/v1/orders',
    label: 'bash',
  ),
  'MinimalKbd': (context) => MinimalKbd.chord('⌘ K'),
  'MinimalKbd 2': (context) => MinimalKbd.shortcut(
    const SingleActivator(LogicalKeyboardKey.keyK, meta: true),
  ),
  'MinimalColorPicker': (context) => const MinimalColorPicker(
    value: colour,
    onChanged: setColour,
    swatches: [Color(0xFF2563EB), Color(0xFF16A34A)],
  ),
  'MinimalCombobox': (context) => const MinimalCombobox<String>(
    labelText: 'City',
    options: ['Lisbon', 'London', 'Lyon'],
    value: city,
    onSelected: setCity,
  ),
  'MinimalMultiSelect': (context) => const MinimalMultiSelect<String>(
    labelText: 'Labels',
    values: labels,
    options: ['Bug', 'Design', 'Docs'],
    onChanged: setLabels,
  ),
  'MinimalCommandItem': (context) => const MinimalCommandItem(
    'New habit',
    icon: Icon(LucideIcons.plus),
    group: 'Habits',
    shortcut: 'N',
    onSelected: create,
  ),
  'MinimalCommand': (context) => _later(
    () => MinimalCommand.show(
      context,
      actions: [
        const MinimalCommandItem(
          'New habit',
          icon: Icon(LucideIcons.plus),
          shortcut: 'N',
          onSelected: create,
        ),
      ],
    ),
  ),
  'MinimalComposer': (context) {
    final draft = _own(TextEditingController());
    return MinimalComposer(controller: draft, onSend: send);
  },
  'MinimalComposerAction': (context) =>
      const MinimalComposerAction(onPressed: send),
  'MinimalComposerLayout': (context) => MinimalComposerLayout(
    composer: const MinimalComposer(onSend: send),
    bodyBuilder: (context, bottomInset) => ListView(
      padding: EdgeInsets.only(bottom: bottomInset),
      children: messages,
    ),
  ),
  'MinimalCounter': (context) =>
      MinimalCounter(streak, textStyle: t.giant, format: (v) => '${v}d'),
  'MinimalDataColumn': (context) =>
      MinimalDataColumn<({String name, double total})>(
        'Total',
        value: (o) => '\$${o.total}',
        sortKey: (o) => o.total,
        numeric: true,
      ),
  'MinimalDataTable': (context) =>
      MinimalDataTable<({String name, double total})>(
        rows: orders,
        columns: [
          MinimalDataColumn('Customer', value: (o) => o.name, sortable: true),
          MinimalDataColumn(
            'Total',
            value: (o) => '\$${o.total}',
            sortKey: (o) => o.total,
            numeric: true,
          ),
        ],
        pageSize: 10,
        onSelectionChanged: setChosen,
      ),
  'MinimalDatePicker': (context) => MinimalDatePicker(
    labelText: 'Reminder',
    value: remindAt,
    mode: MinimalDatePickerMode.time,
    onChanged: setRemindAt,
  ),
  'showMinimalDialog': (context) => _later(() async {
    final sure = await showMinimalDialog<bool>(
      context,
      builder: (context) => const MinimalDialog(
        title: Text('Delete habit?'),
        message: Text('Its history goes too.'),
        confirmLabel: Text('Delete'),
        cancelLabel: Text('Keep'),
        destructive: true,
      ),
    );
    _use(sure);
  }),
  'showMinimalDialog 2': (context) => _later(() async {
    final sure =
        await showMinimalDialog<bool>(
          context,
          isAlert: true,
          builder: (context) => const MinimalDialog(
            title: Text('Archive habit?'),
            confirmLabel: Text('Archive'),
            cancelLabel: Text('Keep'),
          ),
        ) ??
        false;
    _use(sure);
  }),
  'MinimalDisclosure': (context) => const MinimalDisclosure(
    title: Text('Advanced'),
    child: Text('Webhooks, API keys and audit logs.'),
  ),
  'MinimalDivider': (context) => const MinimalDivider(label: Text('or')),
  'MinimalCircularProgressIndicator': (context) => const TickerMode(
    enabled: false,
    child: MinimalCircularProgressIndicator(semanticLabel: 'Syncing'),
  ),
  'MinimalSkeleton': (context) =>
      const TickerMode(enabled: false, child: MinimalSkeleton.text(lines: 3)),
  'MinimalMeter': (context) => const MinimalMeter(
    label: Text('Storage'),
    value: 7.2,
    max: 10,
    valueLabel: '7.2 of 10 GB',
    warningAt: 0.8,
  ),
  'MinimalFileUpload': (context) => const MinimalFileUpload(
    title: 'Drop a CSV here, or browse',
    link: 'browse',
    hint: 'Up to 10 MB',
    onBrowse: pick,
    files: uploads,
    onRemove: remove,
  ),
  'MinimalFilter': (context) => MinimalFilter(
    const Text('Open'),
    count: 2,
    selected: view == 1,
    onPressed: () => setView(1),
  ),
  'MinimalFilterBar': (context) {
    final filters = [(label: 'Open', count: 2), (label: 'Done', count: 5)];
    return MinimalFilterBar(
      children: [
        for (final (i, f) in filters.indexed)
          MinimalFilter(
            Text(f.label),
            count: f.count,
            selected: i == view,
            onPressed: () => setView(i),
          ),
      ],
    );
  },
  'MinimalFormSection': (context) => const MinimalFormSection(
    title: 'Schedule',
    footer: Text('Reminders follow your device time zone.'),
    children: rows,
  ),
  'MinimalFormRow': (context) => const MinimalFormRow(
    label: Text('Remind me'),
    icon: Icon(LucideIcons.bell),
    trailing: MinimalSwitch(value: on, onChanged: setOn),
  ),
  'MinimalInputRow': (context) {
    final name = _own(TextEditingController());
    return MinimalInputRow(
      labelText: 'Name',
      controller: name,
      hintText: 'Stretch before bed',
    );
  },
  'MinimalFormField': (context) => const MinimalFormField(
    labelText: 'Plan',
    helperText: 'You can change it later',
    group: true,
    child: MinimalRadioGroup<String>(
      value: plan,
      onChanged: setPlan,
      options: [
        MinimalRadioOption(value: 'free', label: Text('Free')),
        MinimalRadioOption(value: 'pro', label: Text('Pro')),
      ],
    ),
  ),
  'MinimalForm': (context) => const MinimalForm(
    onSubmitted: save,
    child: Column(children: fields),
  ),
  'MinimalSectionHeader': (context) =>
      const MinimalSectionHeader('Morning', count: Text('2/3')),
  'MinimalHeatmap': (context) => MinimalHeatmap(levels: last84, today: 81),
  'MaterialApp': (context) =>
      () => MaterialApp(
        builder: (context, child) =>
            MinimalHost(density: MinimalDensity.compact, child: child!),
        home: const HomePage(),
      ),
  'MinimalHost.density': (context) => MaterialApp(
    builder: (context, child) =>
        MinimalHost(density: MinimalDensity.compact, child: child!),
    home: const HomePage(),
  ),
  'MinimalAppShell': (context) => MinimalAppShell.branches(
    destinations: [
      const MinimalNavItem(Icon(LucideIcons.bookOpen), 'Books'),
      const MinimalNavItem(Icon(LucideIcons.settings), 'Settings'),
    ],
    selectedIndex: place,
    onDestinationSelected: (index) => setState(() => place = index),
    branches: [
      (context) => const BooksPage(),
      (context) => const SettingsPage(),
    ],
  ),
  'MinimalAppShell.onExtendedChanged': (context) => MinimalAppShell(
    destinations: [
      const MinimalNavItem(Icon(LucideIcons.bookOpen), 'Books'),
      const MinimalNavItem(Icon(LucideIcons.settings), 'Settings'),
    ],
    selectedIndex: place,
    onDestinationSelected: go,
    extended: wide,
    onExtendedChanged: (value) => setState(() => wide = value),
    body: const BooksPage(),
  ),
  'MinimalShellAction': (context) {
    _use(
      MinimalShellAction(
        icon: const Icon(LucideIcons.plus),
        label: 'Add a book',
        onPressed: (context) => Navigator.of(
          context,
        ).push(MaterialPageRoute<void>(builder: (context) => const BookForm())),
      ),
    );
    return null;
  },
  'MinimalForm, a column': (context) => MinimalForm(
    onSubmitted: save,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: MinimalSpacing.s16,
      children: [
        MinimalTextFormField(
          labelText: 'Title',
          required: true,
          validator: (value) =>
              (value ?? '').trim().isEmpty ? 'Enter a title' : null,
        ),
      ],
    ),
  ),
  'MinimalForm, Save in a Builder': (context) {
    final titleController = _own(TextEditingController());
    return MinimalForm(
      onSubmitted: save,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: MinimalSpacing.s16,
        children: [
          MinimalTextFormField(
            controller: titleController,
            labelText: 'Title',
            required: true,
          ),
          Builder(
            builder: (context) => MinimalButton(
              onPressed: () => MinimalForm.submit(context),
              child: const Text('Save'),
            ),
          ),
        ],
      ),
    );
  },
  'MinimalForm, emptied after a save': (context) {
    final titleController = _own(TextEditingController());
    return MinimalForm(
      child: Builder(
        builder: (context) => MinimalButton(
          onPressed: () {
            if (MinimalForm.submit(context)) {
              MinimalForm.reset(context);
              titleController.clear();
            }
          },
          child: const Text('Add'),
        ),
      ),
    );
  },
  'MinimalPaletteSwatch': (context) {
    final palettes = minimalPalettes;
    return MinimalRadioGroup<RawNamedPalette>(
      value: chosen,
      onChanged: setPalette,
      options: [
        for (final palette in palettes)
          MinimalRadioOption(
            value: palette,
            label: Text(palette.label),
            secondary: MinimalPaletteSwatch(palette),
          ),
      ],
    );
  },
  'MinimalPageRoute': (context) => _later(
    () => Navigator.of(context)
        .push(MinimalPageRoute<void>(builder: (context) => const BookPage())),
  ),
  'MinimalApp': (context) =>
      () => const MinimalApp(title: 'Shelf', home: ShelfPage()),
  'MinimalApp.router': (context) =>
      () => MinimalApp.router(title: 'Shelf', routerConfig: router),
  'MinimalTextFormField': (context) => MinimalTextFormField(
    labelText: 'Title',
    required: true,
    validator: (value) => (value ?? '').trim().isEmpty ? 'Enter a title' : null,
    onSaved: (value) => title = value!,
  ),
  'MinimalAppBar': (context) => const MinimalAppBar(
    title: 'Today',
    actions: [
      MinimalIconButton(
        Icon(LucideIcons.search),
        semanticLabel: 'Search',
        onPressed: search,
      ),
    ],
  ),
  'MinimalListTile': (context) => const MinimalListTile(
    title: Text('Notifications'),
    leading: MinimalIconTile(Icon(LucideIcons.bell)),
  ),
  'MinimalPlaceholderImage': (context) =>
      const MinimalPlaceholderImage(MinimalMediaKind.product, 3),
  'MinimalMedia': (context) =>
      const MinimalMedia.media('hero-bakery', height: 180),
  'MinimalTextField': (context) {
    final name = _own(TextEditingController());
    return MinimalTextField(
      labelText: 'Name',
      hintText: 'Stretch before bed',
      controller: name,
    );
  },
  'MinimalInputGroup': (context) {
    final site = _own(TextEditingController());
    return MinimalInputGroup(
      labelText: 'Website',
      prefixText: 'https://',
      suffixText: '.com',
      controller: site,
    );
  },
  'MinimalPasswordField': (context) {
    final password = _own(TextEditingController());
    return MinimalPasswordField(
      labelText: 'Password',
      controller: password,
      onSubmitted: (_) => signIn(),
    );
  },
  'MinimalInputOtp': (context) => const MinimalInputOtp(
    length: 6,
    labelText: 'Code from your email',
    onCompleted: verify,
  ),
  'MinimalLink': (context) =>
      const MinimalLink(Text('Forgot password?'), onPressed: reset),
  'MinimalReorderableListView': (context) => MinimalReorderableListView<String>(
    items: steps,
    labelOf: (s) => s,
    onReorder: move,
    itemBuilder: (context, s) => Text(s),
  ),
  'MinimalRefreshIndicator': (context) => MinimalRefreshIndicator(
    onRefresh: reload,
    child: ListView(children: rows),
  ),
  'MinimalTreeView': (context) => MinimalTreeView<String>(
    roots: const ['lib', 'test'],
    childrenOf: (path) => folders[path] ?? const <String>[],
    labelOf: (path) => path,
    onActivate: open,
  ),
  'MinimalListTile 2': (context) => const MinimalListTile(
    icon: Icon(LucideIcons.circleDashed),
    title: Text('Drink water'),
    meta: Text('10d'),
    onTap: open,
  ),
  'MinimalListSection': (context) => MinimalListSection(
    children: [
      for (final h in habits)
        MinimalListTile(title: Text(h.name), meta: Text('${h.streak}d')),
    ],
  ),
  'Image': (context) =>
      Image(image: MinimalMediaSource.image('hero-bakery'), fit: BoxFit.cover),
  'MinimalMediaSource': (context) =>
      MinimalMediaSource.reference = (context, value) =>
          value.startsWith('https:')
          ? (slot: null, image: NetworkImage(value))
          : null,
  'MinimalMediaImage': (context) =>
      const MinimalMediaImage(slotId: 'face-hanna', fallback: initials),
  'MinimalMenuItem': (context) => const MinimalMenuItem(
    'Rename',
    icon: Icon(LucideIcons.pencil),
    shortcut: SingleActivator(LogicalKeyboardKey.keyR),
    onPressed: rename,
  ),
  'MinimalMenu': (context) => const MinimalMenu(
    semanticLabel: 'Habit actions',
    items: [MinimalMenuItem('Rename', onPressed: rename)],
    child: moreGlyph,
  ),
  'MinimalMenu 2': (context) => const MinimalMenu.button(
    Icon(LucideIcons.arrowDownUp),
    text: Text('Sort: $sort'),
    semanticLabel: 'Sort habits',
    items: sorts,
  ),
  'MinimalMenuEntry': (context) => const MinimalMenuEntry(
    'File',
    children: [
      MinimalMenuEntry(
        'New',
        shortcut: SingleActivator(LogicalKeyboardKey.keyN, meta: true),
        onPressed: create,
      ),
    ],
  ),
  'MinimalMenuBar': (context) => const MinimalMenuBar(
    menus: [
      MinimalMenuEntry(
        'File',
        children: [
          MinimalMenuEntry('New', onPressed: create),
          MinimalMenuEntry('Open…', onPressed: open),
        ],
      ),
    ],
  ),
  'MinimalMetaRow': (context) => const MinimalMetaRow(
    leading: Text('1047'),
    middle: Text('Hanna Berg · 3 loaves'),
    trailing: Text('09:30'),
  ),
  'MinimalNavItem': (context) =>
      const MinimalNavItem.media(Icon(LucideIcons.play), 'Watch'),
  'MinimalNavigationBar': (context) => const MinimalNavigationBar(
    items: [
      MinimalNavItem(Icon(LucideIcons.calendarCheck), 'Today'),
      MinimalNavItem(Icon(LucideIcons.listChecks), 'Habits'),
    ],
    selectedIndex: tab,
    onDestinationSelected: go,
  ),
  'MinimalNavigationRail': (context) => const MinimalNavigationRail(
    destinations: [
      MinimalNavItem(Icon(LucideIcons.inbox), 'Inbox'),
      MinimalNavItem(Icon(LucideIcons.folder), 'Projects'),
    ],
    selectedIndex: tab,
    onDestinationSelected: setTab,
  ),
  'MinimalNavigationDrawer': (context) => MinimalNavigationDrawer(
    sections: [
      const MinimalNavigationSection(
        destinations: [
          MinimalNavItem(Icon(LucideIcons.inbox), 'Inbox'),
          MinimalNavItem(Icon(LucideIcons.listTodo), 'My issues'),
        ],
      ),
    ],
    selectedIndex: page,
    onDestinationSelected: setPage,
  ),
  'showMinimalSheet': (context) {
    const filters = Text('Filters');
    return _later(
      () => showMinimalSheet<void>(
        context,
        title: const Text('Filters'),
        builder: (context) => filters,
      ),
    );
  },
  'showMinimalSheet 2': (context) => _later(() async {
    await showMinimalSheet<void>(
      context,
      title: const Text('Order #1042'),
      builder: (context) => details,
      trailing: const MinimalSheetAction(Text('Refund'), onPressed: refund),
    );
  }),
  'MinimalPopover': (context) {
    const filters = Text('Filters');
    return MinimalPopover(
      anchor: (context, toggle, open) => MinimalButton(
        variant: MinimalButtonVariant.secondary,
        onPressed: toggle,
        child: const Text('Filters'),
      ),
      content: (context, close) => filters,
    );
  },
  'MinimalHoverCard': (context) => const MinimalHoverCard(
    card: personCard,
    child: MinimalLink(Text('@ana'), onPressed: openProfile),
  ),
  'MinimalPage': (context) =>
      const MinimalPage<void>(key: ValueKey('habit'), child: HabitPage()),
  'MinimalSheetPage': (context) => const MinimalSheetPage<void>(
    key: ValueKey('new-habit'),
    child: NewHabitPage(),
  ),
  'MinimalPagination': (context) => MinimalPagination(
    page: page,
    pageCount: 12,
    onPageChanged: (p) => setState(() => page = p),
  ),
  'MinimalPageDots': (context) {
    final controller = _own(PageController());
    return MinimalPageDots(
      pageCount: 4,
      page: page,
      onPageChanged: controller.jumpToPage,
    );
  },
  'MinimalStepProgress': (context) =>
      const MinimalStepProgress(steps: ['Account', 'Plan', 'Pay'], current: 1),
  'MinimalScrollArea': (context) =>
      const MinimalScrollArea(height: 240, child: Column(children: notes)),
  'MinimalResizable': (context) => const MinimalResizable(
    first: list,
    second: detail,
    initialFraction: 0.35,
    minFirst: 220,
    minSecond: 320,
  ),
  'MinimalSelectOption': (context) => const MinimalSelectOption(
    'evening',
    'Evening',
    icon: Icon(LucideIcons.moon),
  ),
  'MinimalSelect': (context) => const MinimalSelect(
    labelText: 'Repeats',
    value: repeat,
    options: repeats,
    onChanged: setRepeat,
  ),
  'MinimalPressable': (context) =>
      MinimalPressable(onPressed: open, shape: t.shapes.medium, child: tile),
  'MinimalHitTarget': (context) =>
      const MinimalHitTarget(line: 28, child: Row(children: pills)),
  'MinimalPreview': (context) => MinimalPreview(
    light: MinimalThemeData.standard(Brightness.light),
    dark: MinimalThemeData.standard(Brightness.dark),
    tabs: tabs,
    child: const TodayPage(),
  ),
  'MinimalLinearProgressIndicator': (context) =>
      const MinimalLinearProgressIndicator(
        value: 0.62,
        semanticLabel: 'Upload',
      ),
  'MinimalDescriptionList': (context) => const MinimalDescriptionList(
    properties: [
      MinimalProperty(
        icon: Icon(LucideIcons.bell),
        label: 'Reminder',
        value: '07:00',
        mono: true,
      ),
    ],
  ),
  'MinimalProperty': (context) => const MinimalProperty(
    icon: Icon(LucideIcons.circleDot),
    label: 'Status',
    value: 'Active',
    tone: MinimalTone.success,
    onPressed: pickStatus,
  ),
  'MinimalPropertyPill': (context) => const MinimalPropertyPill(
    icon: Icon(LucideIcons.bell),
    label: '21:30',
    name: 'Reminder',
    mono: true,
    hasValue: true,
    onPressed: pickTime,
  ),
  'MinimalPropertyBar': (context) => const MinimalPropertyBar(
    pills: [
      MinimalPropertyPill(
        icon: Icon(LucideIcons.repeat),
        label: 'Every evening',
        hasValue: true,
        onPressed: pickRepeat,
      ),
      MinimalPropertyPill(
        icon: Icon(LucideIcons.target),
        label: 'Goal',
        onPressed: pickGoal,
      ),
    ],
  ),
  'MinimalRadio': (context) => MinimalRadio(
    selected: plan == 'pro',
    semanticLabel: 'Pro',
    onPressed: () => setPlan('pro'),
  ),
  'MinimalRadio.mark': (context) =>
      const MinimalRadio.mark(selected: value == plan),
  'MinimalRadioGroup': (context) => const MinimalRadioGroup<String>(
    value: plan,
    onChanged: setPlan,
    options: [
      MinimalRadioOption(value: 'free', label: Text('Free')),
      MinimalRadioOption(value: 'pro', label: Text('Pro')),
    ],
  ),
  'MinimalRangeSlider': (context) => MinimalRangeSlider(
    label: const Text('Price'),
    values: const RawRangeValues(20, 80),
    min: 0,
    max: 200,
    format: (v) => '\$${v.round()}',
    onChanged: setPrice,
  ),
  'MinimalRating': (context) => MinimalRating(
    value: stars.toDouble(),
    onChanged: (v) => setState(() => stars = v),
    semanticLabel: 'Your rating',
  ),
  'MinimalReveal': (context) => const MinimalReveal(
    visible: showNote,
    child: MinimalListTile(title: Text('Note')),
  ),
  'Navigator': (context) => _later(
    () =>
        Navigator.of(context)
            .push(MinimalFadeRoute<void>(builder: (_) => const InboxPage())),
  ),
  'MinimalScaffold': (context) => const MinimalScaffold(
    topBar: MinimalAppBar(title: 'Today', subtitle: 'Fri 28 Aug'),
    padding: EdgeInsets.zero,
    body: Column(children: rows),
  ),
  'MinimalSearchField': (context) {
    void filter(String query) {}
    return MinimalSearchField(
      hintText: 'Search habits',
      onChanged: filter,
      clearable: true,
    );
  },
  'MinimalSearchEntry': (context) => const MinimalSearchEntry(
    label: 'Search habits',
    shortcut: '/',
    onPressed: openSearch,
  ),
  'MinimalSection': (context) => const MinimalSection(
    title: 'Last 12 weeks',
    count: Text('71 / 84'),
    child: heatmap,
  ),
  'MinimalSegmentBar': (context) => const MinimalSegmentBar(
    value: 3,
    total: 5,
    label: 'done',
    showPercent: true,
  ),
  'MinimalWeekDots': (context) => const MinimalWeekDots(
    completedDays: [false, true, true, true, true, false, false],
    currentDay: 4,
  ),
  'MinimalSegmentedButton': (context) {
    const view = 'week';
    return const MinimalSegmentedButton<String>(
      segments: [
        MinimalButtonSegment('week', Text('Week')),
        MinimalButtonSegment('month', Text('Month')),
      ],
      value: view,
      onChanged: setView,
    );
  },
  'MinimalButtonSegment': (context) => const MinimalButtonSegment(
    'board',
    Text('Board'),
    icon: Icon(LucideIcons.kanban),
  ),
  'MinimalChoiceRow': (context) => const MinimalSelectionGroup(
    value: repeat,
    onChanged: setRepeat,
    children: [
      MinimalChoiceRow(value: 'daily', title: Text('Every day')),
      MinimalChoiceRow(value: 'weekly', title: Text('Once a week')),
    ],
  ),
  'MinimalSelectionGroup': (context) => const MinimalSelectionGroup(
    value: part,
    onChanged: setPart,
    children: [
      MinimalChoiceRow(value: 'am', title: Text('Morning')),
      MinimalChoiceRow(value: 'pm', title: Text('Evening')),
    ],
  ),
  'MinimalLineChart': (context) => const MinimalLineChart(
    series: [MinimalChartSeries('Signups', weekly)],
    labels: ['M', 'T', 'W', 'T', 'F', 'S', 'S'],
  ),
  'MinimalAreaChart': (context) => MinimalAreaChart(
    series: const [MinimalChartSeries('Revenue', monthly)],
    labels: months,
    format: (v) => '\$${v.round()}',
  ),
  'MinimalPieChart': (context) => const MinimalPieChart(
    slices: [
      MinimalChartSlice('Design', 42),
      MinimalChartSlice('Build', 31),
      MinimalChartSlice('Ops', 12),
    ],
    centerLabel: 'Hours',
  ),
  'MinimalSheetAction': (context) => const MinimalSheetAction(
    Text('Create habit'),
    onPressed: create,
    isDefaultAction: true,
  ),
  'MinimalScaffold 2': (context) => const MinimalScaffold(
    topBar: MinimalAppBar(title: 'New habit'),
    footer: MinimalSheetFooter(
      accessory: MinimalSwitch(
        value: another,
        onChanged: setAnother,
        label: Text('Create another'),
        showLabel: true,
      ),
      leading: MinimalSheetAction.cancel(Text('Cancel')),
      trailing: MinimalSheetAction(
        Text('Create habit'),
        onPressed: create,
        isDefaultAction: true,
      ),
    ),
    body: form,
  ),
  'MinimalBottomSheet': (context) => const MinimalBottomSheet(
    title: Text('New habit'),
    subtitle: Text('Habits'),
    floating: true,
    trailing: MinimalSheetAction(
      Text('Create habit'),
      onPressed: create,
      isDefaultAction: true,
    ),
    child: form,
  ),
  'showMinimalBottomSheet': (context) => _later(() async {
    await showMinimalBottomSheet<void>(
      context,
      title: const Text('New habit'),
      subtitle: const Text('Habits'),
      trailing: const MinimalSheetAction(
        Text('Create habit'),
        onPressed: create,
        isDefaultAction: true,
      ),
      builder: (context) => form,
    );
  }),
  'MinimalSignInButton': (context) =>
      const MinimalSignInButton('apple', onPressed: signIn),
  'MinimalSignInStack': (context) =>
      const MinimalSignInStack(['apple', 'google', 'email'], onPressed: signIn),
  'MinimalSlider': (context) => const MinimalSlider(
    label: Text('Daily reading goal'),
    value: pages,
    min: 10,
    max: 50,
    divisions: 8,
    unit: 'pages',
    onChanged: setPages,
  ),
  'MinimalSplitButton': (context) => const MinimalSplitButton(
    'Save',
    onPressed: save,
    actions: [
      MinimalMenuItem('Save as…', onPressed: saveAs),
      MinimalMenuItem('Save a copy', onPressed: copy),
    ],
  ),
  'MinimalStat': (context) => const MinimalStat(
    label: 'Kept',
    value: '23/28',
    delta: '4',
    deltaUp: true,
  ),
  'MinimalStatRow': (context) {
    const streak = Text('12d');
    const kept = Text('71%');
    return const MinimalStatRow(children: [streak, kept]);
  },
  'MinimalStatRow 2': (context) {
    const revenue = Text('€1,284');
    const orders = Text('42');
    const late = Text('3');
    return const MinimalStatRow.joined(children: [revenue, orders, late]);
  },
  'MinimalScaffold 3': (context) => const TickerMode(
    enabled: false,
    child: MinimalScaffold(
      body: MinimalLoadingState(message: Text('Loading habits')),
    ),
  ),
  'MinimalErrorState': (context) => const MinimalErrorState(
    title: Text('Could not sync'),
    message: Text('Check your connection and try again.'),
    onRetry: reload,
  ),
  'MinimalEmptyState': (context) => const MinimalEmptyState(
    icon: Icon(LucideIcons.inbox),
    title: Text('No habits yet'),
    body: Text('Habits you add show up here.'),
    actionLabel: Text('New habit'),
    onAction: add,
  ),
  'MinimalStatusView': (context) => const MinimalStatusView.success(
    title: Text('Invite sent'),
    message: Text('Ana will get an email in a minute.'),
    actionLabel: Text('Done'),
    onAction: close,
  ),
  'MinimalStatusIcon': (context) =>
      MinimalStatusIcon(MinimalTaskStatus.done, onPressed: () => toggle(habit)),
  'MinimalPriorityIcon': (context) =>
      const MinimalPriorityIcon(MinimalPriority.high),
  'MinimalStatusBadge': (context) =>
      const MinimalStatusBadge(Text('Late'), tone: MinimalTone.warning),
  'MinimalNumberField': (context) {
    const pages = 20;
    return const MinimalNumberField(
      value: pages,
      min: 5,
      max: 50,
      step: 5,
      unit: 'pages',
      labelText: 'Pages',
      onChanged: setPages,
    );
  },
  'MinimalSwipeAction': (context) => const MinimalSwipeAction(
    'Archive',
    icon: Icon(LucideIcons.archive),
    onPressed: archive,
  ),
  'MinimalSwipeActions': (context) => const MinimalSwipeActions(
    trailing: [
      MinimalSwipeAction(
        'Delete',
        destructive: true,
        icon: Icon(LucideIcons.trash2),
        onPressed: delete,
      ),
    ],
    child: row,
  ),
  'MinimalDismissible': (context) => MinimalDismissible(
    key: ValueKey(habit.id),
    onDismissed: () => remove(habit),
    child: row,
  ),
  'MinimalColumn': (context) =>
      const MinimalColumn('Qty', width: 44, numeric: true, sortable: true),
  'MinimalCell': (context) =>
      const MinimalCell.badge('Ready', tone: MinimalTone.success),
  'MinimalTableRow': (context) => const MinimalTableRow([
    MinimalCell('1039'),
    MinimalCell('Jonas Weber'),
  ], faded: true),
  'MinimalTable': (context) {
    final orders = [(id: '1047', name: 'Hanna Berg', qty: 3)];
    return MinimalTable(
      columns: const [
        MinimalColumn('#', width: 40, mono: true),
        MinimalColumn('Customer'),
        MinimalColumn('Qty', width: 38, numeric: true),
      ],
      rows: [
        for (final o in orders)
          MinimalTableRow([
            MinimalCell(o.id),
            MinimalCell(o.name, strong: true),
            MinimalCell('${o.qty}'),
          ]),
      ],
      onRowPressed: open,
    );
  },
  'MinimalTabBar': (context) => const MinimalTabBar(
    tabs: [Text('Overview'), Text('Activity'), Text('Notes')],
    counts: [null, 12, 3],
    selectedIndex: tab,
    onChanged: go,
  ),
  'MinimalTabBar.controller': (context) {
    final tabs = _own(RawTabController(length: 2, vsync: const TestVSync()));
    return MinimalTabBar(
      tabs: const [Text('Overview'), Text('Activity')],
      controller: tabs,
    );
  },
  'MinimalTag': (context) =>
      const MinimalTag(Text('Overdue'), tone: MinimalTone.destructive),
  'MinimalTag 2': (context) =>
      const MinimalTag(Text('Bug'), dot: MinimalTone.destructive),
  'MinimalTextArea': (context) {
    final notes = _own(TextEditingController());
    return MinimalTextArea(
      labelText: 'Notes',
      hintText: 'Anything the team should know',
      controller: notes,
    );
  },
  'MinimalTimePicker': (context) => MinimalTimePicker(
    labelText: 'Remind me at',
    value: remindAt,
    onChanged: (v) => setState(() => remindAt = v),
  ),
  'showMinimalSnackBar': (context) => _later(() async {
    showMinimalSnackBar(
      context,
      'Habit archived',
      actionLabel: 'Undo',
      onAction: restore,
    );
  }),
  'MinimalToaster': (context) => const MinimalToaster(child: app),
  'MinimalSnackBar': (context) => const MinimalSnackBar(
    Text('Habit archived'),
    icon: Icon(LucideIcons.archive),
    actionLabel: 'Undo',
    onAction: restore,
  ),
  'MinimalSwitch': (context) => MinimalSwitch(
    value: remind,
    label: const Text('Reminders'),
    onChanged: (v) => setState(() => remind = v),
  ),
  'MinimalToggleItem': (context) => const MinimalToggleItem(
    'bold',
    icon: Icon(LucideIcons.bold),
    semanticLabel: 'Bold',
  ),
  'MinimalToggleGroup': (context) => const MinimalToggleGroup<String>(
    items: [
      MinimalToggleItem(
        'b',
        icon: Icon(LucideIcons.bold),
        semanticLabel: 'Bold',
      ),
      MinimalToggleItem(
        'i',
        icon: Icon(LucideIcons.italic),
        semanticLabel: 'Italic',
      ),
    ],
    selected: formats,
    multiSelectionEnabled: true,
    onSelectionChanged: setFormats,
  ),
  'MinimalTooltip': (context) => const MinimalTooltip(
    message: 'Archive',
    child: MinimalIconButton(
      Icon(LucideIcons.archive),
      semanticLabel: 'Archive',
      onPressed: archive,
    ),
  ),
  'MinimalAppBar 2': (context) => const MinimalAppBar(
    title: 'Today',
    subtitle: 'Fri 28 Aug',
    actions: [
      MinimalIconButton(
        Icon(LucideIcons.search),
        semanticLabel: 'Search',
        onPressed: search,
      ),
      MinimalIconButton(
        Icon(LucideIcons.plus),
        semanticLabel: 'New habit',
        variant: MinimalIconButtonVariant.primary,
        onPressed: add,
      ),
    ],
  ),
  'main': (context) {
    Future<void> main() async {
      WidgetsFlutterBinding.ensureInitialized();
      await minimalLoadFonts();
      runApp(const MyApp());
    }

    return main;
  },
  'Text': (context) => Text(
    MinimalFormat.money(context, 128400, symbol: '€', cents: false),
    style: t.giant,
  ),
  'MinimalThemeData 2': (context) {
    final theme = MinimalThemeData.standard().copyWith(
      density: MinimalDensity.compact,
    );
    _use(theme);
    return null;
  },
  'MinimalThemeData 3': (context) {
    final theme = MinimalThemeData.standard().copyWith(
      typeface: MinimalTypeface.app(sans: 'Inter', mono: 'JetBrainsMono'),
    );
    _use(theme);
    return null;
  },
  'Text 2': (context) => Text(MinimalLocalizations.of(context).back),
  'MaterialApp 2': (context) =>
      () => MaterialApp(
        localizationsDelegates: [
          MinimalLocalizations.delegateOf(
            const MinimalLocalizationsEn(),
            isSupported: (l) => l.languageCode == 'en',
          ),
          RawWidgetsLocalizations.delegate,
        ],
      ),
  'MaterialApp 5': (context) =>
      () => const MaterialApp(
        localizationsDelegates: [
          MinimalLocalizations.delegate,
          RawWidgetsLocalizations.delegate,
        ],
      ),
  'MinimalThemeData 4': (context) {
    final softer = MinimalThemeData.standard().copyWith(
      shapeScheme: const MinimalShapes(radius: 12).scheme,
    );
    _use(softer);
    return null;
  },
  'MinimalCardTreatment': (context) {
    _use(
      MinimalThemeData.standard().copyWith(
        cardTreatment: MinimalCardTreatment.raised,
      ),
    );
    return null;
  },
  'MinimalGlyphs': (context) {
    _use(
      MinimalThemeData.standard().copyWith(
        glyphs: MinimalGlyphs.lucide.merge(
          RawGlyphs({RawGlyph.close: (context) => const Text('×')}),
        ),
      ),
    );
    return null;
  },
  'MinimalGlyph': (context) => const MinimalGlyph(RawGlyph.close, size: 16),
  'MinimalMotion': (context) {
    _use(
      MinimalThemeData.standard().copyWith(
        motion: const MinimalMotion(base: Duration(milliseconds: 200)),
      ),
    );
    return null;
  },
  'MinimalElevation': (context) {
    _use(
      MinimalThemeData.standard().copyWith(elevation: MinimalElevation.none),
    );
    return null;
  },
  'MinimalDividers': (context) {
    _use(
      MinimalThemeData.standard().copyWith(
        dividers: const MinimalDividers.none(gap: 8),
      ),
    );
    return null;
  },
  'MinimalThemeData.shapeScheme': (context) {
    final square = MinimalThemeData.standard().copyWith(
      shapeScheme: const MinimalShapes(radius: 0).scheme,
    );
    _use(square);
    return null;
  },
  'MinimalIcon': (context) =>
      MinimalIcon(LucideIcons.bell, color: t.foreground),
  'MinimalThemeData 5': (context) {
    final t = MinimalThemeData.standard();
    final quieter = t.copyWith(
      colors: t.colors.copyWith(border: const Color(0xFFF0F0F2)),
    );
    _use(t);
    _use(quieter);
    return null;
  },
  'MinimalThemeData 6': (context) {
    final t = MinimalThemeData.standard();
    final own = t.copyWith(
      typeface: MinimalTypeface.app(sans: 'Inter', mono: 'JetBrainsMono'),
    );
    _use(t);
    _use(own);
    return null;
  },
  'MinimalThemeData 7': (context) {
    final night = MinimalThemeData.from(
      primary: const Color(0xFFFF8A5C),
      brightness: Brightness.dark,
    );
    final mine = night.copyWith(
      shapeScheme: const MinimalShapes(radius: 12).scheme,
      density: MinimalDensity.compact,
      components: const MinimalComponentThemes(
        chip: MinimalStyle(shape: WidgetStatePropertyAll(StadiumBorder())),
      ),
    );
    _use(night);
    _use(mine);
    return null;
  },
  'MinimalThemeData 8': (context) {
    final brand = MinimalThemeData.from(
      primary: const Color(0xFF7A1F5C),
      neutral: const Color(0xFF8B7355),
      brightness: Brightness.dark,
    );
    _use(brand);
    return null;
  },
  'MaterialApp 3': (context) =>
      () => MaterialApp(
        builder: (context, child) => MinimalTheme(
          data: MinimalThemeData.standard(
            MediaQuery.platformBrightnessOf(context),
          ),
          child: child!,
        ),
        home: const InboxPage(),
      ),
  'MaterialApp 4': (context) =>
      () => MaterialApp(
        theme: ThemeData(
          pageTransitionsTheme: const PageTransitionsTheme(
            builders: minimalPageTransitions,
          ),
        ),
        builder: (context, child) =>
            MinimalTheme(data: MinimalThemeData.standard(), child: child!),
        home: const InboxPage(),
      ),
  'AnimatedMinimalTheme': (context) {
    const page = Text('Page');
    return AnimatedMinimalTheme(
      data: MinimalThemeData.standard(
        dark ? Brightness.dark : Brightness.light,
      ),
      child: page,
    );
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
    wrap: _wrap,
    // The inventory's example is ui_core's own gallery, which ui_core's
    // examples test runs; the package's tests reach the look's libraries.
    // The parts library's header is the exporter's import note (where a
    // copied part's imports come from), not an example.
    skip: const {'inventory.dart', 'minimal_parts.dart'},
  );
}
