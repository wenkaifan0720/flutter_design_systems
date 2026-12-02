// Takes: a small podcast recorder's episode list on Studio, the whole app in
// one file. StudioApp is the app (light, dark or the platform's, in Studio's
// own finish or a teal of the app's own, with the toasts), the shell holds
// three places, a list pushes its detail with StudioPageRoute (Studio's page
// change), a form validates and takes a date, a dialog pops with its answer,
// and settings choose the appearance and the finish, each finish a radio
// with its StudioPaletteSwatch. Copy it, rename it, and grow it.
import 'package:studio_ui/studio_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await studioLoadFonts(); // the bundled faces, before the first frame
  runApp(TakesApp());
}

/// Every screen's measure: on a wide window each page (the list, an episode,
/// the form, settings) stands in the same centred column, so moving between
/// them keeps the bar's back button and the content where they were.
const double pageMeasure = 720;

// ── The data ────────────────────────────────────────────────────────────────

enum Status {
  draft('Draft', StudioTagTone.plain),
  editing('Editing', StudioTagTone.lit),
  published('Published', StudioTagTone.plain);

  const Status(this.label, this.tone);

  final String label;
  final StudioTagTone tone;
}

class Episode {
  Episode({
    required this.title,
    required this.show,
    this.status = Status.draft,
    this.recorded,
    this.explicit = false,
    this.notes = '',
  });

  String title;
  String show;
  Status status;
  DateTime? recorded;
  bool explicit;
  String notes;
}

/// A finish a listener can choose: its name and swatches for the choice, and
/// its theme by day and by night.
@immutable
class Finish {
  /// The finish [label] (stored as [id]) of the [day] and [night] themes.
  Finish(String id, String label, this.day, this.night)
    : palette = RawNamedPalette(
        id: id,
        label: label,
        swatches: [day.colors.indicator, day.colors.panel],
        darkSwatches: [night.colors.indicator, night.colors.panel],
      );

  /// Its name and swatches, for the choice.
  final RawNamedPalette palette;

  /// Its theme by day.
  final StudioThemeData day;

  /// Its theme by night.
  final StudioThemeData night;
}

/// Takes' finishes: Studio's own anodised silver and graphite under amber
/// lamps, and a teal of the app's own, built with StudioThemeData.from.
final finishes = [
  Finish(
    'anodised',
    'Anodised',
    StudioThemeData.light(),
    StudioThemeData.dark(),
  ),
  Finish(
    'teal',
    'Teal',
    StudioThemeData.from(
      indicator: const Color(0xFF2CD4C0),
      finish: const Color(0xFF7FA8AC),
    ),
    StudioThemeData.from(
      indicator: const Color(0xFF2CD4C0),
      finish: const Color(0xFF7FA8AC),
      brightness: Brightness.dark,
    ),
  ),
];

/// The episodes, and the app's appearance: what every page reads and changes.
class Library extends ChangeNotifier {
  final List<Episode> episodes = [
    Episode(
      title: 'Rooms that sound right',
      show: 'Roomtone',
      status: Status.published,
      recorded: DateTime(2026, 10, 14),
      notes:
          'Keep the room hiss at the top. Send the cut to Ana for the intro.',
    ),
    Episode(
      title: 'The quiet booth',
      show: 'Roomtone',
      status: Status.editing,
      recorded: DateTime(2026, 11, 18),
    ),
    Episode(title: 'Tape, again', show: 'Side B'),
    Episode(
      title: 'One take',
      show: 'Side B',
      status: Status.editing,
      recorded: DateTime(2026, 11, 3),
      explicit: true,
    ),
    Episode(
      title: 'Mics on the stairwell',
      show: 'Field Notes',
      status: Status.published,
      recorded: DateTime(2026, 9, 2),
    ),
    Episode(title: 'A bell in the next street', show: 'Field Notes'),
    Episode(
      title: 'Splicing by hand',
      show: 'Side B',
      status: Status.published,
      recorded: DateTime(2026, 8, 21),
    ),
    Episode(title: 'Low end, no room', show: 'Roomtone'),
    Episode(
      title: 'Night bus',
      show: 'Field Notes',
      status: Status.editing,
      recorded: DateTime(2026, 11, 24),
    ),
    Episode(title: 'Second chair', show: 'Side B'),
    Episode(
      title: 'The long fade',
      show: 'Side B',
      status: Status.published,
      recorded: DateTime(2026, 7, 9),
    ),
    Episode(title: 'Wind on the mic', show: 'Field Notes'),
    Episode(title: 'Dead air', show: 'Roomtone'),
  ];

  /// The episode open beside the list, where the window has room for both.
  Episode? selected;

  void select(Episode episode) {
    selected = episode;
    notifyListeners();
  }

  /// The finish, one of [finishes]; an app would store its id and find it
  /// again in the list.
  Finish finish = finishes.first;

  /// Light or dark; null follows the platform.
  Brightness? brightness;

  void save(Episode episode) {
    if (!episodes.contains(episode)) episodes.add(episode);
    notifyListeners();
  }

  void delete(Episode episode) {
    episodes.remove(episode);
    if (selected == episode) selected = null;
    notifyListeners();
  }

  void setAppearance({
    Finish? finish,
    Brightness? brightness,
    bool system = false,
  }) {
    this.finish = finish ?? this.finish;
    this.brightness = system ? null : brightness ?? this.brightness;
    notifyListeners();
  }
}

// ── The app ─────────────────────────────────────────────────────────────────

class TakesApp extends StatelessWidget {
  TakesApp({super.key});

  final Library library = Library();

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: library,
    // The app: the finish by day and by night (moving smoothly between them
    // and between finishes), the toasts, the chassis, Studio's page change
    // and the parts' words in 30 languages.
    builder: (context, _) => StudioApp(
      title: 'Takes',
      debugShowCheckedModeBanner: false,
      theme: library.finish.day,
      darkTheme: library.finish.night,
      brightness: library.brightness,
      supportedLocales: RawWidgetsLocalizations.supportedLocales,
      home: Shell(library: library),
    ),
  );
}

class Shell extends StatefulWidget {
  const Shell({super.key, required this.library});

  final Library library;

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int _place = 0;

  @override
  Widget build(BuildContext context) => StudioAppShell.branches(
    brand: Text('Takes'),
    destinations: const [
      StudioDestination(
        icon: Icon(LucideIcons.listMusic),
        label: Text('Episodes'),
      ),
      StudioDestination(
        icon: Icon(LucideIcons.audioWaveform),
        label: Text('Editing'),
      ),
      StudioDestination(
        icon: Icon(LucideIcons.settings),
        label: Text('Settings'),
      ),
    ],
    selectedIndex: _place,
    onSelected: (index) => setState(() => _place = index),
    // Each place keeps its own pages: an episode opened in Episodes stays
    // open while you look at Settings.
    branches: [
      (context) => EpisodesPage(library: widget.library),
      (context) => EpisodesPage(library: widget.library, only: Status.editing),
      (context) => SettingsPage(library: widget.library),
    ],
  );
}

// ── A list, and its pushed detail ───────────────────────────────────────────

class EpisodesPage extends StatelessWidget {
  const EpisodesPage({super.key, required this.library, this.only});

  final Library library;
  final Status? only;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: library,
    builder: (context, _) {
      final episodes = [
        for (final episode in library.episodes)
          if (only == null || episode.status == only) episode,
      ];
      return LayoutBuilder(
        builder: (context, constraints) {
          // Where there is room for both, the list keeps its column and the
          // open episode's form stands beside it; on a phone a row pushes the
          // episode's page.
          final split =
              episodes.isNotEmpty && constraints.maxWidth >= splitWidth;
          final open = !split
              ? null
              : episodes.contains(library.selected)
              ? library.selected!
              : episodes.first;
          final list = _list(context, episodes, open);
          if (open == null) return list;
          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(width: listWidth, child: list),
              Expanded(
                child: EpisodeForm(
                  key: ObjectKey(open),
                  library: library,
                  episode: open,
                  beside: true,
                ),
              ),
            ],
          );
        },
      );
    },
  );

  /// The width from which the list and the open episode stand side by side.
  static const double splitWidth = 720;

  /// The list's column beside the open episode.
  static const double listWidth = 440;

  Widget _list(BuildContext context, List<Episode> episodes, Episode? open) =>
      StudioScreen(
        maxWidth: pageMeasure,
        topBar: StudioAppBar(
          title: Text(only?.label ?? 'Episodes'),
          actions: [
            StudioIconButton(
              icon: const Icon(LucideIcons.plus),
              tooltip: 'New episode',
              onPressed: () => Navigator.of(context).push(
                StudioPageRoute<void>(
                  builder: (context) => EpisodeForm(library: library),
                ),
              ),
            ),
          ],
        ),
        body: episodes.isEmpty
            ? const StudioStatusView(
                icon: Icon(LucideIcons.mic),
                title: Text('Nothing here yet'),
                message: Text('Episodes you record show up here.'),
              )
            : StudioListGroup(
                children: [
                  for (final episode in episodes)
                    StudioListTile(
                      title: Text(episode.title),
                      subtitle: Text(episode.show),
                      trailing: StudioTag(
                        Text(episode.status.label),
                        tone: episode.status.tone,
                      ),
                      selected: episode == open,
                      showChevron: open == null,
                      onTap: open != null
                          ? () => library.select(episode)
                          : () => Navigator.of(context).push(
                              StudioPageRoute<void>(
                                builder: (context) => EpisodePage(
                                  library: library,
                                  episode: episode,
                                ),
                              ),
                            ),
                    ),
                ],
              ),
      );
}

/// Asks first, then deletes [episode] and says so; [leave] pops the episode's own
/// page after.
Future<void> deleteEpisode(
  BuildContext context,
  Library library,
  Episode episode, {
  bool leave = false,
}) async {
  // The dialog pops with the answer: true to delete, false or null to keep.
  final sure = await showStudioDialog<bool>(
    context: context,
    isAlert: true,
    builder: (context) => StudioDialog(
      title: Text('Delete "${episode.title}"?'),
      content: const Text('Its takes go with it. This cannot be undone.'),
      actions: [
        StudioButton(
          Text('Keep'),
          onPressed: () => Navigator.of(context).pop(false),
        ),
        StudioButton.lit(
          Text('Delete'),
          isDestructiveAction: true,
          onPressed: () => Navigator.of(context).pop(true),
        ),
      ],
    ),
  );
  if (sure != true || !context.mounted) return;
  library.delete(episode);
  if (leave) Navigator.of(context).pop();
  showStudioToast(context, 'Deleted "${episode.title}"');
}

class EpisodePage extends StatelessWidget {
  const EpisodePage({super.key, required this.library, required this.episode});

  final Library library;
  final Episode episode;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: library,
    builder: (context, _) {
      final recorded = episode.recorded;
      return StudioScreen(
        maxWidth: pageMeasure,
        topBar: StudioAppBar(
          title: Text(episode.title),
          actions: [
            StudioIconButton(
              icon: const Icon(LucideIcons.pencil),
              tooltip: 'Edit',
              onPressed: () => Navigator.of(context).push(
                StudioPageRoute<void>(
                  builder: (context) =>
                      EpisodeForm(library: library, episode: episode),
                ),
              ),
            ),
          ],
        ),
        body: StudioDescriptionList(
          entries: [
            StudioDescription(Text('Show'), Text(episode.show)),
            StudioDescription(Text('Status'), Text(episode.status.label)),
            StudioDescription(
              Text('Recorded'),
              Text(
                recorded == null
                    ? 'Not yet'
                    : RawWidgetsLocalizations.of(context)
                          .formatMediumDate(recorded),
              ),
            ),
            StudioDescription(
              Text('Explicit'),
              Text(episode.explicit ? 'Yes' : 'No'),
            ),
          ],
        ),
        footer: StudioButton(
          Text('Delete'),
          isDestructiveAction: true,
          onPressed: () =>
              deleteEpisode(context, library, episode, leave: true),
        ),
      );
    },
  );
}

// ── A form ──────────────────────────────────────────────────────────────────

class EpisodeForm extends StatefulWidget {
  const EpisodeForm({
    super.key,
    required this.library,
    this.episode,
    this.beside = false,
  });

  final Library library;

  /// The episode to edit; null adds one.
  final Episode? episode;

  /// Whether the form stands beside the list (saving keeps it open) rather
  /// than on a page of its own (saving goes back).
  final bool beside;

  @override
  State<EpisodeForm> createState() => _EpisodeFormState();
}

class _EpisodeFormState extends State<EpisodeForm> {
  late final Episode _draft = Episode(
    title: widget.episode?.title ?? '',
    show: widget.episode?.show ?? '',
    status: widget.episode?.status ?? Status.draft,
    recorded: widget.episode?.recorded,
    explicit: widget.episode?.explicit ?? false,
  );
  late final _notes = TextEditingController(text: widget.episode?.notes);

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  void _save() {
    final episode = widget.episode ?? Episode(title: '', show: '');
    episode
      ..title = _draft.title
      ..show = _draft.show
      ..status = _draft.status
      ..recorded = _draft.recorded
      ..explicit = _draft.explicit
      ..notes = _notes.text.trim();
    widget.library.save(episode);
    if (!widget.beside) Navigator.of(context).pop();
    showStudioToast(context, 'Saved "${episode.title}"');
  }

  /// Puts every field back to the episode as saved.
  void _revert(BuildContext context) {
    final episode = widget.episode!;
    StudioForm.reset(context);
    _notes.text = episode.notes;
    setState(() {
      _draft
        ..status = episode.status
        ..recorded = episode.recorded
        ..explicit = episode.explicit;
    });
  }

  @override
  Widget build(BuildContext context) => StudioForm(
    // Called once every field is fine, after each field's onSaved.
    onSubmit: _save,
    child: StudioScreen(
      maxWidth: pageMeasure,
      topBar: StudioAppBar(
        title: Text(
          widget.beside
              ? widget.episode!.title
              : widget.episode == null
              ? 'New episode'
              : 'Edit',
        ),
        // Beside the list the open episode's Delete stands in its bar; on a phone
        // the episode's own page has it.
        actions: [
          if (widget.beside)
            StudioIconButton(
              icon: const Icon(LucideIcons.trash2),
              tooltip: 'Delete',
              onPressed: () =>
                  deleteEpisode(context, widget.library, widget.episode!),
            ),
        ],
      ),
      // The form's column: every field the column's width, 16 apart.
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: StudioSpacing.regular,
        children: [
          StudioTextFormField(
            labelText: 'Title',
            initialValue: _draft.title,
            validator: (value) =>
                (value ?? '').trim().isEmpty ? 'Enter the title' : null,
            onSaved: (value) => _draft.title = value!.trim(),
          ),
          StudioTextFormField(
            labelText: 'Show',
            initialValue: _draft.show,
            onSaved: (value) => _draft.show = value!.trim(),
          ),
          StudioSelect<Status>(
            labelText: 'Status',
            value: _draft.status,
            items: [
              for (final status in Status.values)
                StudioSelectItem(value: status, label: status.label),
            ],
            onChanged: (value) => setState(() => _draft.status = value),
          ),
          StudioDatePicker(
            labelText: 'Recorded',
            hintText: 'Not yet',
            value: _draft.recorded,
            firstDate: DateTime(2020),
            lastDate: DateTime.now(),
            onChanged: (value) => setState(() => _draft.recorded = value),
          ),
          StudioCheckRow(
            label: Text('Explicit'),
            value: _draft.explicit,
            onChanged: (value) => setState(() => _draft.explicit = value),
          ),
          StudioTextField(
            labelText: 'Notes',
            controller: _notes,
            minLines: 3,
            maxLines: 6,
          ),
        ],
      ),
      // Under the form: submit checks every field, shows what is wrong and
      // moves focus to the first, or saves.
      footer: Builder(
        builder: (context) => widget.beside
            ? Row(
                mainAxisAlignment: MainAxisAlignment.end,
                spacing: StudioSpacing.small,
                children: [
                  StudioButton(
                    Text('Cancel'),
                    onPressed: () => _revert(context),
                  ),
                  StudioButton.lit(
                    Text('Save'),
                    onPressed: () => StudioForm.submit(context),
                  ),
                ],
              )
            : StudioButton.lit(
                Text('Save'),
                onPressed: () => StudioForm.submit(context),
              ),
      ),
    ),
  );
}

// ── Settings ────────────────────────────────────────────────────────────────

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key, required this.library});

  final Library library;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: library,
    builder: (context, _) => StudioScreen(
      maxWidth: pageMeasure,
      topBar: const StudioAppBar(title: Text('Settings')),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: StudioSpacing.large,
        children: [
          StudioFormField(
            labelText: 'Appearance',
            child: StudioRadioGroup<String>(
              direction: Axis.horizontal,
              options: const ['system', 'light', 'dark'],
              labelOf: (value) => switch (value) {
                'light' => 'Light',
                'dark' => 'Dark',
                _ => 'System',
              },
              value: library.brightness?.name ?? 'system',
              onChanged: (value) => value == 'system'
                  ? library.setAppearance(system: true)
                  : library.setAppearance(
                      brightness: Brightness.values.byName(value),
                    ),
            ),
          ),
          // The finishes, one choice to a screen reader, each by its name
          // and its StudioPaletteSwatch.
          StudioFormField(
            labelText: 'Finish',
            child: StudioRadioGroup<Finish>(
              options: finishes,
              labelOf: (finish) => finish.palette.label,
              secondaryOf: (finish) =>
                  StudioPaletteSwatch(palette: finish.palette),
              value: library.finish,
              onChanged: (value) => library.setAppearance(finish: value),
            ),
          ),
        ],
      ),
    ),
  );
}
