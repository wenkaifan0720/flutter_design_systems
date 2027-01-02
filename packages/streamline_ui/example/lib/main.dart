import 'package:streamline_ui/streamline_ui.dart';

import 'changes.dart';
import 'instruments.dart';
import 'presets/streamline_presets.dart';
import 'work.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await streamlineLoadFonts();
  runApp(const Example());
}

/// Streamline's gallery: every part, in light or dark mode.
class Example extends StatelessWidget {
  /// The gallery.
  const Example({super.key});

  // ?preset=brushed draws one of presets/streamline_presets.dart.
  static final StreamlinePreset _preset = streamlinePresets.firstWhere(
    (p) => p.id == Uri.base.queryParameters['preset'],
    orElse: () => streamlinePresets.first,
  );

  @override
  Widget build(BuildContext context) => StreamlineApp(
    title: 'Streamline',
    theme: _preset.theme(Brightness.light),
    darkTheme: _preset.theme(Brightness.dark),
    // ?b=day or ?b=night picks one; the platform's otherwise.
    brightness: switch (Uri.base.queryParameters['b']) {
      'day' => Brightness.light,
      'night' => Brightness.dark,
      _ => null,
    },
    // ?dir=rtl lays the gallery out right to left.
    builder: (context, child) => Uri.base.queryParameters['dir'] == 'rtl'
        ? Directionality(textDirection: TextDirection.rtl, child: child!)
        : child!,
    home: const Gallery(),
  );
}

enum _Fare { economy, comfort, first }

/// The parts, section by section.
class Gallery extends StatefulWidget {
  /// The gallery's page.
  const Gallery({super.key});

  @override
  State<Gallery> createState() => _GalleryState();
}

class _GalleryState extends State<Gallery> {
  bool insured = true;
  bool? meals;
  bool window = true;
  bool quiet = false;
  _Fare fare = _Fare.economy;
  _Fare seat = _Fare.economy;
  int leg = 0;
  double price = 0.4;
  bool direct = true;
  bool lounge = false;
  String? city = 'Lisbon';
  int picked = 1;
  bool working = false;
  Set<int> days = {0, 2};
  Set<String> extras = {'Lounge'};
  double? bags = 2;
  StreamlineRangeValues hours = const StreamlineRangeValues(0.25, 0.7);
  List<String> tags = ['Quiet car', 'Bike'];
  List<String> files = ['ticket-porto.pdf'];
  List<String> stops = ['Lisbon', 'Coimbra', 'Aveiro', 'Porto'];
  int page = 3;
  Set<String> onBoard = {'tea'};
  bool syncing = false;
  double stars = 3.5;
  int slide = 1;
  bool showNotice = true;
  final perks = ['Window seat', 'Dining car', 'Sleeper'];
  String seatClass = 'Standard';
  int place = 0;
  final StreamlineTreeController<String> tree =
      StreamlineTreeController<String>(
        roots: const ['Trips', 'Tickets'],
        childrenOf: (n) => switch (n) {
          'Trips' => const ['Porto', 'Seville'],
          'Tickets' => const ['Rail pass'],
          _ => const [],
        },
      )..expand('Trips');
  int? tourStep;
  final GlobalKey tourTarget = GlobalKey();
  final ScrollController scroller = ScrollController();

  @override
  void dispose() {
    scroller.dispose();
    tree.dispose();
    super.dispose();
  }

  static const places = [
    StreamlineDestination(
      icon: StreamlineIcon(StreamlineIcons.home),
      label: 'Today',
    ),
    StreamlineDestination(
      icon: StreamlineIcon(StreamlineIcons.calendar),
      label: 'Trips',
    ),
    StreamlineDestination(
      icon: StreamlineIcon(StreamlineIcons.user),
      label: 'Account',
    ),
  ];

  Widget section(
    String title,
    List<Widget> children, {
    WrapCrossAlignment align = WrapCrossAlignment.center,
  }) {
    final theme = StreamlineTheme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 34),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            theme.textTheme.caps(title, Localizations.maybeLocaleOf(context)),
            style: theme.textTheme.overline,
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 18,
            runSpacing: 18,
            crossAxisAlignment: align,
            children: children,
          ),
        ],
      ),
    );
  }

  Widget keys() => Wrap(
    spacing: 14,
    runSpacing: 14,
    children: [
      StreamlineButton.primary(onPressed: () {}, child: const Text('Book')),
      StreamlineButton(onPressed: () {}, child: const Text('Later')),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final theme = StreamlineTheme.of(context);
    final cities = [
      for (final c in const ['Lisbon', 'Porto', 'Seville', 'Marseille'])
        StreamlineSelectItem(value: c, label: c),
    ];
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(28, 32, 28, 48),
      child: Align(
        alignment: AlignmentDirectional.topStart,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Streamline Chrome', style: theme.textTheme.display),
              const SizedBox(height: 28),
              section('Buttons', [
                StreamlineButton.primary(
                  onPressed: () {},
                  child: const Text('Book seat'),
                ),
                StreamlineButton(onPressed: () {}, child: const Text('Later')),
                StreamlineButton.chrome(
                  onPressed: () {},
                  child: const Text('Depart'),
                ),
                StreamlineButton.text(
                  onPressed: () {},
                  child: const Text('Details'),
                ),
                StreamlineButton(
                  isDestructiveAction: true,
                  onPressed: () {},
                  child: const Text('Cancel trip'),
                ),
                StreamlineButton.primary(
                  icon: const StreamlineIcon(StreamlineIcons.plus),
                  small: true,
                  onPressed: () {},
                  child: const Text('Add'),
                ),
                const StreamlineButton.primary(
                  onPressed: null,
                  child: Text('Sold out'),
                ),
                StreamlineIconButton(
                  icon: const StreamlineIcon(StreamlineIcons.search),
                  semanticLabel: 'Search',
                  onPressed: () {},
                ),
                StreamlineIconButton(
                  icon: const StreamlineIcon(StreamlineIcons.plus),
                  semanticLabel: 'Add',
                  primary: true,
                  onPressed: () {},
                ),
                StreamlineIconButton(
                  icon: const StreamlineIcon(StreamlineIcons.more),
                  semanticLabel: 'More',
                  flat: true,
                  onPressed: () {},
                ),
              ]),
              section('Groups, split key, toolbar, link', [
                StreamlineButtonGroup(
                  semanticLabel: 'Seats',
                  items: [
                    StreamlineButtonGroupItem(
                      label: 'Window',
                      onPressed: () {},
                    ),
                    StreamlineButtonGroupItem(label: 'Aisle', onPressed: () {}),
                    const StreamlineButtonGroupItem(
                      label: 'Middle',
                      onPressed: null,
                    ),
                  ],
                ),
                StreamlineSplitButton.primary(
                  label: 'Book',
                  onPressed: () {},
                  menuLabel: 'More ways to book',
                  actions: [
                    StreamlineSplitAction(
                      label: 'Book return',
                      onPressed: () {},
                    ),
                    StreamlineSplitAction(label: 'Hold seat', onPressed: () {}),
                  ],
                ),
                StreamlineToolbar(
                  semanticLabel: 'Ticket',
                  children: [
                    StreamlineIconButton(
                      icon: const StreamlineIcon(StreamlineIcons.edit),
                      semanticLabel: 'Edit',
                      flat: true,
                      onPressed: () {},
                    ),
                    StreamlineIconButton(
                      icon: const StreamlineIcon(StreamlineIcons.copy),
                      semanticLabel: 'Copy',
                      flat: true,
                      onPressed: () {},
                    ),
                    const StreamlineToolbarDivider(),
                    StreamlineIconButton(
                      icon: const StreamlineIcon(StreamlineIcons.trash),
                      semanticLabel: 'Delete',
                      flat: true,
                      onPressed: () {},
                    ),
                  ],
                ),
                StreamlineFloatingActionButton(
                  icon: const StreamlineIcon(StreamlineIcons.plus),
                  semanticLabel: 'New trip',
                  onPressed: () {},
                ),
                StreamlineFloatingActionButton(
                  icon: const StreamlineIcon(StreamlineIcons.plus),
                  label: const Text('New trip'),
                  onPressed: () {},
                ),
                StreamlineLink(
                  onPressed: () {},
                  child: const Text('Conditions of carriage'),
                ),
              ]),
              section('Toggle group, checkbox group', [
                StreamlineToggleGroup<int>(
                  semanticLabel: 'Days',
                  options: [
                    for (final (i, d) in const [
                      'Mon',
                      'Tue',
                      'Wed',
                      'Thu',
                      'Fri',
                    ].indexed)
                      StreamlineToggleOption(value: i, label: d),
                  ],
                  selected: days,
                  onSelectionChanged: (v) => setState(() => days = v),
                ),
                StreamlineCheckboxGroup<String>(
                  legendText: 'Extras',
                  options: const ['Lounge', 'Meals', 'Wi-Fi'],
                  labelOf: (s) => s,
                  value: extras,
                  selectAllLabel: 'All extras',
                  onChanged: (v) => setState(() => extras = v),
                ),
              ], align: WrapCrossAlignment.start),
              section('Tooltip, popover, sheets', [
                StreamlineTooltip(
                  message: 'Refresh times',
                  child: StreamlineIconButton(
                    icon: const StreamlineIcon(StreamlineIcons.refresh),
                    semanticLabel: 'Refresh',
                    onPressed: () {},
                  ),
                ),
                StreamlinePopover(
                  semanticLabel: 'Fare rules',
                  builder: (context, anchor) => StreamlineButton(
                    onPressed: anchor.toggle,
                    child: const Text('Rules'),
                  ),
                  content: (context, close) => const Text(
                    'Changes are free until noon on the day of travel.',
                  ),
                ),
                StreamlineHoverCard(
                  card: (context) =>
                      const Text('Santa Apolónia, platform 4. Opens 05:40.'),
                  child: Text('Santa Apolónia', style: theme.textTheme.body),
                ),
                Builder(
                  builder: (context) => StreamlineButton(
                    onPressed: () => showStreamlineBottomSheet<void>(
                      context: context,
                      title: const Text('Seat 14A'),
                      footer: [
                        StreamlineButton.primary(
                          onPressed: () => Navigator.of(context).pop(),
                          child: const Text('Keep'),
                        ),
                      ],
                      builder: (context) => const Text(
                        'Window, facing forward, near the buffet car.',
                      ),
                    ),
                    child: const Text('Sheet'),
                  ),
                ),
                Builder(
                  builder: (context) => StreamlineButton(
                    onPressed: () => showStreamlineSideSheet<void>(
                      context: context,
                      title: const Text('Filters'),
                      builder: (context) =>
                          const Text('Direct trains only, before noon.'),
                    ),
                    child: const Text('Side sheet'),
                  ),
                ),
                Builder(
                  builder: (context) => StreamlineButton(
                    onPressed: () => showStreamlineActionSheet(
                      context: context,
                      title: const Text('Trip to Porto'),
                      actions: [
                        StreamlineSheetAction('Share', onPressed: () {}),
                        StreamlineSheetAction('Change seat', onPressed: () {}),
                        StreamlineSheetAction(
                          'Cancel trip',
                          isDestructiveAction: true,
                          onPressed: () {},
                        ),
                      ],
                    ),
                    child: const Text('Action sheet'),
                  ),
                ),
              ]),
              section('Catalin and enamel: the standard reflection', [keys()]),
              section('Catalin and enamel: no reflection', [
                StreamlineTheme(
                  data: theme.copyWith(
                    effects: theme.effects.copyWith(glossReflection: 0),
                  ),
                  child: keys(),
                ),
              ]),
              section('Checkbox, radio, switch', [
                StreamlineCheckbox(
                  value: insured,
                  onChanged: (v) => setState(() => insured = v!),
                  label: const Text('Insurance'),
                ),
                StreamlineCheckbox(
                  value: meals,
                  tristate: true,
                  onChanged: (v) => setState(() => meals = v),
                  label: const Text('Meals'),
                ),
                const StreamlineCheckbox(
                  value: true,
                  onChanged: null,
                  label: Text('Off'),
                ),
                RadioGroup<_Fare>(
                  groupValue: fare,
                  onChanged: (f) => setState(() => fare = f!),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      StreamlineRadio(
                        value: _Fare.economy,
                        label: Text('Economy'),
                      ),
                      SizedBox(width: 14),
                      StreamlineRadio(value: _Fare.first, label: Text('First')),
                    ],
                  ),
                ),
                StreamlineSwitch(
                  value: window,
                  onChanged: (v) => setState(() => window = v),
                  label: const Text('Window seat'),
                ),
                StreamlineSwitch(
                  value: quiet,
                  onChanged: (v) => setState(() => quiet = v),
                  label: const Text('Quiet car'),
                ),
                const StreamlineSwitch(value: true, onChanged: null),
              ]),
              section('Slider', [
                SizedBox(
                  width: 320,
                  child: StreamlineSlider(
                    value: price,
                    onChanged: (v) => setState(() => price = v),
                    semanticLabel: 'Highest fare',
                  ),
                ),
                const SizedBox(
                  width: 220,
                  child: StreamlineSlider(value: 0.7, onChanged: null),
                ),
              ]),
              section('Segmented and tabs', [
                StreamlineSegmentedButton<_Fare>(
                  options: const [
                    StreamlineToggleOption(
                      value: _Fare.economy,
                      label: 'Economy',
                    ),
                    StreamlineToggleOption(
                      value: _Fare.comfort,
                      label: 'Comfort',
                    ),
                    StreamlineToggleOption(value: _Fare.first, label: 'First'),
                  ],
                  value: seat,
                  onChanged: (f) => setState(() => seat = f),
                ),
                SizedBox(
                  width: 380,
                  child: StreamlineTabBar(
                    tabs: const [
                      StreamlineTab(label: 'Outbound'),
                      StreamlineTab(label: 'Return'),
                    ],
                    selectedIndex: leg,
                    onChanged: (i) => setState(() => leg = i),
                  ),
                ),
              ]),
              section('Chips', [
                StreamlineChip(
                  label: 'Direct only',
                  selected: direct,
                  onSelected: (v) => setState(() => direct = v),
                ),
                StreamlineChip(
                  label: 'Lounge',
                  selected: lounge,
                  onSelected: (v) => setState(() => lounge = v),
                ),
                StreamlineChip(label: 'Lisbon', onDeleted: () {}),
              ]),
              section('Fields', [
                const SizedBox(
                  width: 300,
                  child: StreamlineTextField(
                    label: 'From',
                    hintText: 'City or station',
                    helperText: 'Where the trip starts',
                  ),
                ),
                const SizedBox(
                  width: 300,
                  child: StreamlineTextField(
                    label: 'Passport number',
                    errorText: 'Nine letters and figures',
                  ),
                ),
                const SizedBox(
                  width: 240,
                  child: StreamlineTextField(
                    label: 'Carriage',
                    hintText: 'Given at boarding',
                    enabled: false,
                  ),
                ),
                // The menu key stands on the line of the select's window.
                Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Flexible(
                      child: SizedBox(
                        width: 260,
                        child: StreamlineSelect<String>(
                          label: 'To',
                          items: cities,
                          value: city,
                          onChanged: (c) => setState(() => city = c),
                        ),
                      ),
                    ),
                    const SizedBox(width: 18),
                    StreamlineMenu(
                      entries: [
                        StreamlineMenuEntry(label: 'Rename', onPressed: () {}),
                        StreamlineMenuEntry(
                          label: 'Duplicate',
                          onPressed: () {},
                        ),
                        const StreamlineMenuEntry.divider(),
                        StreamlineMenuEntry(
                          label: 'Delete',
                          isDestructiveAction: true,
                          onPressed: () {},
                        ),
                      ],
                      builder: (context, anchor) => StreamlineButton(
                        onPressed: anchor.toggle,
                        child: const Text('Menu'),
                      ),
                    ),
                  ],
                ),
              ], align: WrapCrossAlignment.start),
              section('Card, list rows, readout, dialog, toast, progress', [
                _Pair(
                  first: StreamlineCard(
                    padding: const EdgeInsets.all(8),
                    child: Column(
                      children: [
                        for (final (i, (t, s)) in const [
                          ('Departure', 'Friday 10:40'),
                          ('Return', 'Sunday 18:05'),
                          ('Seat', 'Car 4, window'),
                        ].indexed) ...[
                          if (i > 0)
                            const StreamlineDivider(indent: 14, endIndent: 14),
                          StreamlineListTile(
                            leading: StreamlineSocket(
                              StreamlineIcon(
                                i == 2
                                    ? StreamlineIcons.user
                                    : StreamlineIcons.calendar,
                              ),
                            ),
                            title: Text(t),
                            subtitle: Text(s),
                            selected: picked == i,
                            onTap: () => setState(() => picked = i),
                          ),
                        ],
                      ],
                    ),
                  ),
                  second: StreamlineCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('On a card', style: theme.textTheme.heading),
                        const SizedBox(height: 14),
                        const StreamlineReadout(child: Text('01:42:05')),
                        const SizedBox(height: 14),
                        Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            StreamlineButton.primary(
                              onPressed: () => showStreamlineDialog<void>(
                                context: context,
                                builder: (ctx) => StreamlineDialog(
                                  title: const Text('Book this seat?'),
                                  content: const Text(
                                    'Car 4, window, Friday 10:40 to Porto. '
                                    'You can change it until boarding.',
                                  ),
                                  actions: [
                                    StreamlineButton.text(
                                      onPressed: () => Navigator.pop(ctx),
                                      child: const Text('Not now'),
                                    ),
                                    StreamlineButton.primary(
                                      onPressed: () => Navigator.pop(ctx),
                                      child: const Text('Book'),
                                    ),
                                  ],
                                ),
                              ),
                              child: const Text('Dialog'),
                            ),
                            StreamlineButton(
                              onPressed: () => showStreamlineToast(
                                context,
                                const Text('Seat booked'),
                                actionLabel: const Text('Undo'),
                                onAction: () {},
                              ),
                              child: const Text('Toast'),
                            ),
                            StreamlineSwitch(
                              value: window,
                              onChanged: (v) => setState(() => window = v),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        const StreamlineProgressBar(
                          value: 0.62,
                          semanticLabel: 'Boarding',
                        ),
                        const SizedBox(height: 14),
                        // The chase runs only while asked for, so the page
                        // is still at rest.
                        StreamlineChip(
                          label: 'Working',
                          selected: working,
                          onSelected: (v) => setState(() => working = v),
                        ),
                        if (working) ...[
                          const SizedBox(height: 14),
                          const StreamlineProgressBar(semanticLabel: 'Loading'),
                        ],
                      ],
                    ),
                  ),
                ),
              ]),
              section('Search, password, number, code, combobox', [
                const SizedBox(
                  width: 320,
                  child: StreamlineSearchField(hintText: 'Stations'),
                ),
                const SizedBox(
                  width: 320,
                  child: StreamlinePasswordField(label: 'Password'),
                ),
                SizedBox(
                  width: 220,
                  child: StreamlineNumberField(
                    label: 'Bags',
                    value: bags,
                    min: 0,
                    max: 6,
                    onChanged: (v) => setState(() => bags = v),
                  ),
                ),
                const StreamlineOtpField(label: 'Code from the text'),
                SizedBox(
                  width: 320,
                  child: StreamlineCombobox<String>(
                    label: 'To',
                    options: const ['Lisbon', 'Porto', 'Seville', 'Marseille'],
                    displayStringForOption: (s) => s,
                    onSelected: (_) {},
                  ),
                ),
              ], align: WrapCrossAlignment.start),
              section('Input group, multi-select, list group', [
                const SizedBox(
                  width: 320,
                  child: StreamlineInputGroup(
                    label: 'Fare',
                    prefix: '€',
                    suffix: 'per seat',
                    hintText: '0.00',
                    keyboardType: TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                  ),
                ),
                SizedBox(
                  width: 320,
                  child: StreamlineMultiSelect<String>(
                    label: 'On board',
                    hintText: 'Nothing',
                    items: const [
                      StreamlineSelectItem(value: 'tea', label: 'Tea'),
                      StreamlineSelectItem(value: 'meal', label: 'Meal'),
                      StreamlineSelectItem(value: 'paper', label: 'Paper'),
                    ],
                    values: onBoard,
                    onChanged: (v) => setState(() => onBoard = v),
                  ),
                ),
                SizedBox(
                  width: 340,
                  child: StreamlineListGroup(
                    header: StreamlineSectionHeader(
                      title: 'Upcoming',
                      trailing: StreamlineLink(
                        onPressed: () {},
                        child: const Text('All'),
                      ),
                    ),
                    footer: const Text('Times are local.'),
                    children: [
                      StreamlineListTile(
                        title: const Text('Porto'),
                        subtitle: const Text('Friday 10:40'),
                        onTap: () {},
                      ),
                      StreamlineListTile(
                        title: const Text('Seville'),
                        subtitle: const Text('Monday 07:15'),
                        onTap: () {},
                      ),
                    ],
                  ),
                ),
              ], align: WrapCrossAlignment.start),
              section('Radio group, step progress, tree', [
                StreamlineRadioGroup<String>(
                  legendText: 'Fare',
                  options: const ['Standard', 'First', 'Sleeper'],
                  labelOf: (f) => f,
                  groupValue: seatClass,
                  onChanged: (f) => setState(() => seatClass = f),
                ),
                const SizedBox(
                  width: 340,
                  child: StreamlineStepProgress(
                    steps: ['Route', 'Seats', 'Pay', 'Board'],
                    current: 2,
                  ),
                ),
                SizedBox(
                  width: 280,
                  child: StreamlineTree<String>(
                    controller: tree,
                    labelOf: (n) => n,
                    semanticLabel: 'Files',
                    iconOf: (n, {required expanded}) => StreamlineIcon(
                      tree.hasChildren(n)
                          ? StreamlineIcons.folder
                          : StreamlineIcons.file,
                    ),
                  ),
                ),
              ], align: WrapCrossAlignment.start),
              section('Badges, keyboard keys, spinner', [
                const StreamlineBadge(
                  label: '3',
                  semanticLabel: '3 unread',
                  child: StreamlineIcon(StreamlineIcons.bell),
                ),
                const StreamlineBadge(
                  semanticLabel: 'New',
                  tone: StreamlineTone.info,
                  child: StreamlineIcon(StreamlineIcons.comment),
                ),
                for (final tone in StreamlineTone.values)
                  StreamlineBadge(label: '${tone.index + 8}', tone: tone),
                const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    StreamlineKbd('Ctrl', semanticLabel: 'Control'),
                    SizedBox(width: 4),
                    StreamlineKbd('K'),
                  ],
                ),
                const StreamlineKbd('\u2318', semanticLabel: 'Command'),
                // Shown only while syncing: nothing moves at rest.
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    StreamlineButton(
                      onPressed: () => setState(() => syncing = !syncing),
                      child: Text(syncing ? 'Stop sync' : 'Sync'),
                    ),
                    if (syncing) ...const [
                      SizedBox(width: 14),
                      StreamlineSpinner(semanticLabel: 'Syncing'),
                      SizedBox(width: 14),
                      StreamlineSpinner(size: 22),
                    ],
                  ],
                ),
              ]),
              section('Tags, avatars, rating, page dots', [
                for (final t in perks)
                  StreamlineTag(
                    label: t,
                    onDeleted: () => setState(() => perks.remove(t)),
                  ),
                const StreamlineTag(
                  label: 'Boarding',
                  tone: StreamlineTone.success,
                ),
                const StreamlineTag(
                  label: 'Delayed',
                  tone: StreamlineTone.warning,
                ),
                const StreamlineTag(
                  label: 'Cancelled',
                  tone: StreamlineTone.danger,
                ),
                const StreamlineTag(
                  label: 'Express',
                  icon: StreamlineIcon(StreamlineIcons.timer),
                  tone: StreamlineTone.info,
                ),
                const StreamlineAvatar(
                  initials: 'AL',
                  semanticLabel: 'Ada Lund',
                ),
                const StreamlineAvatarGroup(
                  max: 3,
                  semanticLabel: 'Ada, Ben, Cleo and 2 more',
                  children: [
                    StreamlineAvatar(initials: 'AL'),
                    StreamlineAvatar(initials: 'BK'),
                    StreamlineAvatar(initials: 'CM'),
                    StreamlineAvatar(initials: 'DN'),
                    StreamlineAvatar(initials: 'EO'),
                  ],
                ),
                StreamlineRating(
                  value: stars,
                  allowHalf: true,
                  semanticLabel: 'Your rating',
                  onChanged: (v) => setState(() => stars = v),
                ),
                const StreamlineRating(
                  value: 4,
                  readOnly: true,
                  size: 20,
                  onChanged: null,
                  semanticLabel: 'Rated 4 of 5',
                ),
                StreamlinePageDots(
                  pageCount: 5,
                  page: slide,
                  onPageChanged: (i) => setState(() => slide = i),
                ),
              ]),
              section('Carousel', [
                SizedBox(
                  width: 440,
                  child: StreamlineCarousel(
                    height: 180,
                    semanticLabel: 'Carriages',
                    itemCount: 4,
                    itemBuilder: (context, i) => ColoredBox(
                      color: const [
                        Color(0xFF2E5E8C),
                        Color(0xFF285F4F),
                        Color(0xFF8A4500),
                        Color(0xFF5B3A6E),
                      ][i],
                      child: Center(
                        child: Text(
                          const [
                            'Observation car',
                            'Dining car',
                            'Sleeper',
                            'Lounge',
                          ][i],
                          style: StreamlineTheme.of(context).textTheme.title
                              .copyWith(color: const Color(0xFFFFF4DC)),
                        ),
                      ),
                    ),
                  ),
                ),
              ]),
              section('Banner, meter, skeleton, description list', [
                SizedBox(
                  width: 520,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 14,
                    children: [
                      if (showNotice)
                        StreamlineBanner(
                          tone: StreamlineTone.warning,
                          title: const Text('Line closed at Fenwick'),
                          message: const Text(
                            'Coaches run between Fenwick and Dorley until '
                            'Sunday.',
                          ),
                          actions: [
                            StreamlineButton(
                              onPressed: () {},
                              child: const Text('See coaches'),
                            ),
                          ],
                          onDismiss: () => setState(() => showNotice = false),
                        )
                      else
                        StreamlineButton(
                          onPressed: () => setState(() => showNotice = true),
                          child: const Text('Show the notice'),
                        ),
                      const StreamlineBanner(
                        tone: StreamlineTone.danger,
                        message: Text('Your seat could not be held.'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(
                  width: 260,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 12,
                    children: [
                      Text('Seats taken'),
                      StreamlineMeter(
                        value: 0.42,
                        semanticLabel: 'Seats taken',
                      ),
                      Text('Water tank'),
                      StreamlineMeter(
                        value: 0.18,
                        low: 0.25,
                        high: 0.75,
                        optimum: 0.9,
                        semanticLabel: 'Water tank',
                      ),
                    ],
                  ),
                ),
                const SizedBox(
                  width: 260,
                  child: Row(
                    spacing: 12,
                    children: [
                      StreamlineSkeleton.circle(),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 8,
                          children: [
                            StreamlineSkeleton(width: 140),
                            StreamlineSkeleton(),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(
                  width: 420,
                  child: StreamlineDescriptionList(
                    items: [
                      StreamlineDescription('Departs', Text('Fenwick, 08:40')),
                      StreamlineDescription('Arrives', Text('Dorley, 11:05')),
                      StreamlineDescription('Carriage', Text('C, seat 14')),
                    ],
                  ),
                ),
              ], align: WrapCrossAlignment.start),
              section('Stat tiles', [
                const SizedBox(
                  width: 200,
                  child: StreamlineStat(
                    label: 'On time',
                    value: '94%',
                    change: '3%',
                    trend: StreamlineStatTrend.up,
                    comparison: 'vs last week',
                    history: [88, 90, 89, 92, 91, 94],
                  ),
                ),
                const SizedBox(
                  width: 200,
                  child: StreamlineStat(
                    label: 'Minutes late',
                    value: '42 min',
                    change: '12 min',
                    trend: StreamlineStatTrend.up,
                    increaseIsPositive: false,
                    comparison: 'vs last week',
                  ),
                ),
                const SizedBox(
                  width: 160,
                  child: StreamlineStat(
                    label: 'Seats sold',
                    value: '12,480',
                    footnote: 'This month',
                  ),
                ),
              ], align: WrapCrossAlignment.start),
              section('Status view, pull to refresh', [
                SizedBox(
                  width: 380,
                  child: StreamlineStatusView(
                    title: const Text('No trips yet'),
                    message: const Text('Trips you book show here.'),
                    icon: const StreamlineIcon(StreamlineIcons.calendar),
                    actions: [
                      StreamlineButton.primary(
                        onPressed: () {},
                        child: const Text('Book a trip'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(
                  width: 300,
                  child: StreamlineStatusView(
                    compact: true,
                    tone: StreamlineTone.danger,
                    title: Text('Could not load the timetable'),
                    message: Text('Check the connection and try again.'),
                  ),
                ),
                const SizedBox(
                  width: 300,
                  child: StreamlineStatusView(
                    compact: true,
                    tone: StreamlineTone.success,
                    title: Text('Seat booked'),
                  ),
                ),
                SizedBox(
                  width: 320,
                  height: 260,
                  child: StreamlineRefreshIndicator(
                    onRefresh: () =>
                        Future.delayed(const Duration(milliseconds: 1500)),
                    child: ListView(
                      children: [
                        for (final city in const [
                          'Lisbon',
                          'Porto',
                          'Coimbra',
                          'Faro',
                          'Braga',
                          'Evora',
                        ])
                          StreamlineListTile(title: Text(city), onTap: () {}),
                      ],
                    ),
                  ),
                ),
              ], align: WrapCrossAlignment.start),
              section('Navigation bar and rail', [
                SizedBox(
                  width: 390,
                  child: StreamlineNavigationBar(
                    destinations: places,
                    selectedIndex: place,
                    onDestinationSelected: (i) => setState(() => place = i),
                  ),
                ),
                SizedBox(
                  height: 300,
                  child: StreamlineNavigationRail(
                    destinations: places,
                    selectedIndex: place,
                    onDestinationSelected: (i) => setState(() => place = i),
                  ),
                ),
              ], align: WrapCrossAlignment.start),
              section('Range, tags, file upload', [
                SizedBox(
                  width: 320,
                  child: StreamlineRangeSlider(
                    values: hours,
                    onChanged: (v) => setState(() => hours = v),
                    startLabel: 'Earliest',
                    endLabel: 'Latest',
                  ),
                ),
                SizedBox(
                  width: 320,
                  child: StreamlineTagInput<String>(
                    label: 'Extras',
                    values: tags,
                    options: const ['Quiet car', 'Bike', 'Pet', 'Meal'],
                    onCreate: (s) => s,
                    onChanged: (v) => setState(() => tags = v),
                  ),
                ),
                SizedBox(
                  width: 320,
                  child: StreamlineFileUpload(
                    label: 'Tickets',
                    buttonLabel: 'Choose file',
                    message: 'or drop a PDF here',
                    files: files,
                    onPressed: () =>
                        setState(() => files = [...files, 'receipt.pdf']),
                    onRemoved: (i) =>
                        setState(() => files = [...files]..removeAt(i)),
                  ),
                ),
              ], align: WrapCrossAlignment.start),
              for (final (title, sample) in changeSamples)
                section(title, [SizedBox(width: 440, child: sample)]),
              for (final (title, width, sample) in workSamples)
                section(title, [SizedBox(width: width, child: sample)]),
              section('Accordion, disclosure, media, split view, scroll area', [
                SizedBox(
                  width: 360,
                  child: StreamlineAccordion<String>(
                    initiallyExpanded: const {'bags'},
                    children: const [
                      StreamlineDisclosure(
                        value: 'bags',
                        title: Text('Luggage'),
                        trailing: Text('2'),
                        child: Text('Two cases and a bag you can carry.'),
                      ),
                      StreamlineDisclosure(
                        value: 'pets',
                        title: Text('Pets'),
                        child: Text('Small pets travel free in a carrier.'),
                      ),
                      StreamlineDisclosure(
                        value: 'bikes',
                        title: Text('Bikes'),
                        enabled: false,
                        child: Text('Bikes ride in car 1.'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(
                  width: 300,
                  child: StreamlineDisclosure(
                    title: Text('Fare rules'),
                    child: Text('Change free until boarding.'),
                  ),
                ),
                const SizedBox(
                  width: 240,
                  child: StreamlineMedia(
                    aspectRatio: 4 / 3,
                    caption: 'Santa Apolónia, platform 3',
                  ),
                ),
                const SizedBox(
                  width: 140,
                  child: StreamlineMedia(porthole: true),
                ),
                SizedBox(
                  width: 420,
                  height: 160,
                  child: StreamlineSplitView(
                    semanticLabel: 'Resize the panes',
                    first: Center(
                      child: Text('Trips', style: theme.textTheme.label),
                    ),
                    second: Center(
                      child: Text('Details', style: theme.textTheme.label),
                    ),
                  ),
                ),
                SizedBox(
                  width: 260,
                  height: 160,
                  child: StreamlineScrollArea(
                    controller: scroller,
                    alwaysShown: true,
                    child: ListView(
                      controller: scroller,
                      padding: const EdgeInsetsDirectional.only(end: 18),
                      children: [
                        for (final s in const [
                          'Lisbon 08:10',
                          'Coimbra 09:52',
                          'Aveiro 10:31',
                          'Porto 11:15',
                          'Braga 12:02',
                          'Viana 12:48',
                          'Valença 13:30',
                        ])
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Text(s),
                          ),
                      ],
                    ),
                  ),
                ),
              ], align: WrapCrossAlignment.start),
              section('Reorder, swipe actions', [
                SizedBox(
                  width: 340,
                  child: StreamlineCard(
                    padding: const EdgeInsets.all(8),
                    child: StreamlineReorderableList<String>(
                      items: stops,
                      labelOf: (s) => s,
                      onReorder: (from, to) => setState(() {
                        final stop = stops.removeAt(from);
                        stops.insert(to, stop);
                      }),
                    ),
                  ),
                ),
                SizedBox(
                  width: 340,
                  child: StreamlineCard(
                    padding: const EdgeInsets.all(8),
                    child: StreamlineSwipeActions(
                      endActions: [
                        StreamlineSwipeAction(
                          label: 'Archive',
                          leading: const StreamlineIcon(
                            StreamlineIcons.archive,
                          ),
                          onPressed: () {},
                        ),
                        StreamlineSwipeAction(
                          label: 'Delete',
                          isDestructiveAction: true,
                          leading: const StreamlineIcon(StreamlineIcons.trash),
                          onPressed: () {},
                        ),
                      ],
                      child: const StreamlineListTile(
                        title: Text('Porto, Friday'),
                        subtitle: Text('Swipe for more'),
                      ),
                    ),
                  ),
                ),
              ], align: WrapCrossAlignment.start),
              section('On this page', const [_Contents()]),
              section('Breadcrumb, pagination, menu bar, palette, tour', [
                StreamlineBreadcrumb(
                  crumbs: [
                    StreamlineCrumb(label: 'Trips', onPressed: () {}),
                    StreamlineCrumb(label: 'Porto', onPressed: () {}),
                    const StreamlineCrumb(label: 'Tickets'),
                  ],
                ),
                StreamlinePagination(
                  page: page,
                  count: 12,
                  onChanged: (p) => setState(() => page = p),
                ),
                StreamlineMenuBar(
                  menus: [
                    StreamlineMenuEntry(
                      label: 'Trip',
                      children: [
                        StreamlineMenuEntry(
                          label: 'New trip',
                          shortcut: '⌘N',
                          onPressed: () {},
                        ),
                        StreamlineMenuEntry(
                          label: 'Share',
                          children: [
                            StreamlineMenuEntry(
                              label: 'By mail',
                              onPressed: () {},
                            ),
                            StreamlineMenuEntry(
                              label: 'Copy link',
                              onPressed: () {},
                            ),
                          ],
                        ),
                        const StreamlineMenuEntry.divider(),
                        StreamlineMenuEntry(
                          label: 'Close',
                          shortcut: '⌘W',
                          onPressed: () {},
                        ),
                      ],
                    ),
                    StreamlineMenuEntry(
                      label: 'View',
                      children: [
                        StreamlineMenuEntry(label: 'Map', onPressed: () {}),
                        StreamlineMenuEntry(label: 'Times', onPressed: () {}),
                      ],
                    ),
                  ],
                ),
                StreamlineContextMenu(
                  entries: [
                    StreamlineMenuEntry(label: 'Copy', onPressed: () {}),
                    StreamlineMenuEntry(
                      label: 'Delete',
                      isDestructiveAction: true,
                      onPressed: () {},
                    ),
                  ],
                  child: StreamlineCard(
                    child: Text(
                      'Right-click or hold',
                      style: theme.textTheme.small,
                    ),
                  ),
                ),
                StreamlineButton(
                  onPressed: () => showStreamlineCommandPalette(
                    context,
                    commands: [
                      StreamlineCommand(
                        label: 'Book a seat',
                        group: 'Trips',
                        shortcut: '⌘B',
                        onPressed: () {},
                      ),
                      StreamlineCommand(
                        label: 'Find a train',
                        group: 'Trips',
                        onPressed: () {},
                      ),
                      StreamlineCommand(
                        label: 'Night',
                        group: 'Theme',
                        onPressed: () {},
                      ),
                    ],
                  ),
                  child: const Text('Palette'),
                ),
                StreamlineTour(
                  steps: [
                    StreamlineTourStep(
                      target: tourTarget,
                      title: const Text('Start a tour'),
                      body: const Text('Each step shows one part.'),
                    ),
                    const StreamlineTourStep(title: Text('That is all')),
                  ],
                  step: tourStep,
                  onStepChanged: (s) => setState(() => tourStep = s),
                  child: StreamlineButton(
                    key: tourTarget,
                    onPressed: () => setState(() => tourStep = 0),
                    child: const Text('Tour'),
                  ),
                ),
              ]),
              const Instruments(),
            ],
          ),
        ),
      ),
    );
  }
}

/// Two cards side by side at one height where both fit, else one over the
/// other.
class _Pair extends StatelessWidget {
  const _Pair({required this.first, required this.second});

  final Widget first;
  final Widget second;

  static const double _width = 420;
  static const double _gap = 18;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      if (box.maxWidth < 2 * _width + _gap) {
        return ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _width),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              first,
              const SizedBox(height: _gap),
              second,
            ],
          ),
        );
      }
      return IntrinsicHeight(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(width: _width, child: first),
            const SizedBox(width: _gap),
            SizedBox(width: _width, child: second),
          ],
        ),
      );
    },
  );
}

const _guide = [
  (
    'Before you leave',
    'Tickets and passports in one place. The taxi comes at seven.',
  ),
  (
    'On the train',
    'Coach four, by the window. The bar opens after the first stop.',
  ),
  (
    'Arriving in Porto',
    'Take the blue line to Trindade. The flat is two streets from there.',
  ),
  (
    'On the way back',
    'The keys go in the box beside the door. Leave before eleven.',
  ),
];

/// The headings of a long page, and which of them is read.
class _Contents extends StatelessWidget {
  const _Contents();

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 300,
    child: StreamlineContents(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            for (final (title, text) in _guide) ...[
              StreamlineSectionHeader(title: title),
              Text(text),
              const SizedBox(height: 40),
            ],
          ],
        ),
      ),
    ),
  );
}
