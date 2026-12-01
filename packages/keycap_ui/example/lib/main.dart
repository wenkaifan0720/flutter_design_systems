// Shelf: a reading list in Keycap, one file to copy as the start of an app. KeycapApp mounts Keycap over the navigator
// (light, dark or the platform's, in Keycap's own colourway or Shelf's); KeycapScaffold.branches holds three places;
// the list pushes a book's page, which asks before it removes it; the form checks its fields and takes a date; settings
// choose the appearance and the colourway. Run the gallery of every part with `flutter run -t lib/gallery.dart`.
import 'package:keycap_ui/keycap_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // The faces before the first frame, so the words never show in a fallback face.
  await keycapLoadFonts();
  runApp(const ShelfApp());
}

/// Where a book stands: waiting, being read, or read to the end.
enum Status {
  /// Not begun.
  toRead('To read'),

  /// Begun and not yet finished.
  reading('Reading'),

  /// Read to the end.
  read('Read');

  const Status(this.label);

  /// Its name on a tag and in the form.
  final String label;
}

/// A book on the shelf.
@immutable
class Book {
  /// A book called [title], by [author], begun on [started] (null: not yet).
  const Book(
    this.title,
    this.author, {
    this.status = Status.toRead,
    this.started,
    this.favourite = false,
    this.notes = '',
  });

  /// Its title.
  final String title;

  /// Who wrote it.
  final String author;

  /// Where it stands.
  final Status status;

  /// When reading began; null while it waits.
  final DateTime? started;

  /// Whether it is one of the reader's favourites.
  final bool favourite;

  /// What the reader wrote about it.
  final String notes;
}

/// Light, dark, or the platform's.
enum Appearance {
  /// The platform's.
  system('System', null),

  /// Always light.
  light('Light', Brightness.light),

  /// Always dark.
  dark('Dark', Brightness.dark);

  const Appearance(this.label, this.brightness);

  /// Its name in the settings.
  final String label;

  /// The brightness it pins; null follows the platform.
  final Brightness? brightness;
}

// The colourways

/// Shelf's own colourway by id: none for Keycap's own (classic), a teal
/// accent key on sea-grey alphas for Shelf's.
const Map<String, (Color, Color)> _colourways = {
  'shelf': (Color(0xFF0E7C86), Color(0xFFE6F1F3)),
};

/// [palette]'s theme by [brightness]: Keycap's own, or Shelf's, built with
/// [KeycapThemeData.from] from its accent key and its alphas.
KeycapThemeData shelfTheme(RawNamedPalette palette, Brightness brightness) {
  final way = _colourways[palette.id];
  return way == null
      ? KeycapThemeData.of(brightness)
      : KeycapThemeData.from(
          brightness: brightness,
          accent: way.$1,
          alpha: way.$2,
        );
}

RawNamedPalette _named(String id, String label) {
  final bare = RawNamedPalette(
    id: id,
    label: label,
    swatches: const [],
    darkSwatches: const [],
  );
  final day = shelfTheme(bare, Brightness.light).colors;
  final night = shelfTheme(bare, Brightness.dark).colors;
  return RawNamedPalette(
    id: id,
    label: label,
    // The accent key, a modifier and an alpha: what the swatch draws.
    swatches: [day.accent.top, day.modifier.top, day.alpha.top],
    darkSwatches: [night.accent.top, night.modifier.top, night.alpha.top],
  );
}

/// The colourways the settings offer, Keycap's own first.
final List<RawNamedPalette> shelfPalettes = [
  _named('classic', 'Classic'),
  _named('shelf', 'Teal'),
];

/// The app: its appearance, its colourway and the shelf, above the three places.
class ShelfApp extends StatefulWidget {
  /// Creates the app.
  const ShelfApp({super.key});

  @override
  State<ShelfApp> createState() => _ShelfAppState();
}

class _ShelfAppState extends State<ShelfApp> {
  Appearance mode = Appearance.system;
  RawNamedPalette palette = shelfPalettes.first;
  int place = 0;
  final books = <Book>[
    Book(
      'Stoner',
      'John Williams',
      status: Status.read,
      started: DateTime(2026, 9, 2),
      favourite: true,
      notes: 'A quiet life, told without a wasted word. Lend it to Sam.',
    ),
    Book(
      'The Remains of the Day',
      'Kazuo Ishiguro',
      status: Status.reading,
      started: DateTime(2026, 11, 18),
    ),
    const Book('Middlemarch', 'George Eliot'),
    Book(
      'Pachinko',
      'Min Jin Lee',
      status: Status.reading,
      started: DateTime(2026, 11, 3),
    ),
    Book(
      'Piranesi',
      'Susanna Clarke',
      status: Status.read,
      started: DateTime(2026, 7, 14),
      favourite: true,
    ),
    const Book('The Overstory', 'Richard Powers'),
    Book(
      'Beloved',
      'Toni Morrison',
      status: Status.read,
      started: DateTime(2026, 5, 21),
    ),
    const Book('A Gentleman in Moscow', 'Amor Towles'),
    Book(
      'Small Things Like These',
      'Claire Keegan',
      status: Status.reading,
      started: DateTime(2026, 11, 24),
    ),
    const Book('Never Let Me Go', 'Kazuo Ishiguro'),
    Book(
      'The Left Hand of Darkness',
      'Ursula K. Le Guin',
      status: Status.read,
      started: DateTime(2026, 3, 9),
    ),
    const Book('Gilead', 'Marilynne Robinson'),
    const Book('The Dispossessed', 'Ursula K. Le Guin'),
  ];

  /// The book open beside the list, where the window has room for both.
  Book? selected;

  @override
  Widget build(BuildContext context) => KeycapApp(
    title: 'Shelf',
    debugShowCheckedModeBanner: false,
    // ui_core's 30 languages: a device in one of them hears the parts' shared words (Cancel, Close, Today) in it, and
    // in Arabic or Hebrew the app reads right to left.
    supportedLocales: RawWidgetsLocalizations.supportedLocales,
    // The theme by day and by night in the colourway, easing between them; null follows the platform.
    theme: shelfTheme(palette, Brightness.light),
    darkTheme: shelfTheme(palette, Brightness.dark),
    brightness: mode.brightness,
    home: KeycapScaffold.branches(
      header: const ShelfName(),
      destinations: const [
        KeycapDestination(
          icon: Icon(LucideIcons.bookOpen),
          label: Text('Books'),
        ),
        KeycapDestination(
          icon: Icon(LucideIcons.plus),
          label: Text('Add a book'),
        ),
        KeycapDestination(
          icon: Icon(LucideIcons.settings),
          label: Text('Settings'),
        ),
      ],
      selectedIndex: place,
      onDestinationSelected: (index) => setState(() => place = index),
      branches: [
        (context) => BooksPage(
          books: books,
          onRemove: (book) => setState(() => books.remove(book)),
          selected: selected,
          onSelect: (book) => setState(() => selected = book),
          onSave: (old, next) => setState(() {
            books[books.indexOf(old)] = next;
            selected = next;
          }),
        ),
        (context) =>
            AddBookPage(onAdd: (book) => setState(() => books.add(book))),
        (context) => SettingsPage(
          mode: mode,
          palette: palette,
          onMode: (next) => setState(() => mode = next),
          onPalette: (next) => setState(() => palette = next),
        ),
      ],
    ),
  );
}

/// The app's name at the head of the side column on a desk.
class ShelfName extends StatelessWidget {
  /// The name.
  const ShelfName({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    return Semantics(
      header: true,
      child: Text(
        'Shelf',
        style: theme.textTheme.title.copyWith(color: theme.colors.ink),
      ),
    );
  }
}

/// The widest a page's content stands here: on a desk a list, a book's page or a form reads in one column at the
/// page's start (a form's measure) rather than across the window; on a phone it is the page's width.
const double pageColumn = 720;

/// The shelf: a row a book, each opening its page.
class BooksPage extends StatelessWidget {
  /// The shelf of [books]; [onRemove] takes one off.
  const BooksPage({
    super.key,
    required this.books,
    required this.onRemove,
    required this.onSave,
    this.selected,
    required this.onSelect,
  });

  /// The books, in order.
  final List<Book> books;

  /// Takes a book off the shelf.
  final ValueChanged<Book> onRemove;

  /// Puts the edited book in place of the one it was.
  final void Function(Book old, Book next) onSave;

  /// The book open beside the list; null opens the first.
  final Book? selected;

  /// Opens a book beside the list.
  final ValueChanged<Book> onSelect;

  /// The width from which the list and the open book stand side by side.
  static const double splitWidth = 720;

  /// The list's column beside the open book.
  static const double listWidth = 440;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      // Where there is room for both, the list keeps its column and the
      // open book's form stands beside it; on a phone a row pushes the
      // book's page.
      final split = books.isNotEmpty && constraints.maxWidth >= splitWidth;
      final open = !split
          ? null
          : books.contains(selected)
          ? selected!
          : books.first;
      final list = _list(context, open);
      if (open == null) return list;
      return Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(width: listWidth, child: list),
          Expanded(
            child: BookForm(
              key: ObjectKey(open),
              book: open,
              onSave: (next) => onSave(open, next),
              onRemove: onRemove,
            ),
          ),
        ],
      );
    },
  );

  Widget _list(BuildContext context, Book? open) => KeycapScreen(
    topBar: const KeycapAppBar(title: Text('Books')),
    maxWidth: pageColumn,
    body: KeycapListGroup(
      children: [
        for (final book in books)
          KeycapListTile(
            title: Text(book.title),
            subtitle: Text(book.author),
            // A row's name reads its tag: "Piranesi, Susanna Clarke, Read".
            trailing: StatusTag(book),
            selected: book == open,
            onTap: open != null
                ? () => onSelect(book)
                : () => Navigator.of(context).push(
                    KeycapPageRoute<void>(
                      builder: (context) =>
                          BookPage(book: book, onRemove: onRemove),
                    ),
                  ),
          ),
      ],
    ),
  );
}

/// The open book's form, beside the list: its fields checked on Save, the first wrong one focused; Cancel puts every
/// field back to the book as saved.
class BookForm extends StatefulWidget {
  /// The form for [book]; [onSave] takes the edited book.
  const BookForm({
    super.key,
    required this.book,
    required this.onSave,
    required this.onRemove,
  });

  /// The book edited.
  final Book book;

  /// Takes the edited book.
  final ValueChanged<Book> onSave;

  /// Takes the book off the shelf, after asking.
  final ValueChanged<Book> onRemove;

  @override
  State<BookForm> createState() => _BookFormState();
}

class _BookFormState extends State<BookForm> {
  final form = GlobalKey<RawFormState>();
  late final title = TextEditingController(text: widget.book.title),
      author = TextEditingController(text: widget.book.author),
      notes = TextEditingController(text: widget.book.notes);
  late Status status = widget.book.status;
  late DateTime? started = widget.book.started;
  late bool favourite = widget.book.favourite;

  @override
  void dispose() {
    title.dispose();
    author.dispose();
    notes.dispose();
    super.dispose();
  }

  void _save() {
    final next = Book(
      title.text.trim(),
      author.text.trim(),
      status: status,
      started: started,
      favourite: favourite,
      notes: notes.text.trim(),
    );
    widget.onSave(next);
    showKeycapToast(context, Text('Saved ${next.title}'));
  }

  void _revert() {
    final book = widget.book;
    form.currentState!.reset();
    title.text = book.title;
    author.text = book.author;
    notes.text = book.notes;
    setState(() {
      status = book.status;
      started = book.started;
      favourite = book.favourite;
    });
  }

  @override
  Widget build(BuildContext context) => KeycapScreen(
    topBar: KeycapAppBar(
      title: Text(widget.book.title),
      // The open book's Remove stands in its bar; on a phone the book's own
      // page has it.
      actions: [
        KeycapIconButton(
          icon: const Icon(LucideIcons.trash2),
          semanticLabel: 'Remove',
          onPressed: () => removeBook(context, widget.book, widget.onRemove),
        ),
      ],
    ),
    maxWidth: pageColumn,
    footer: Row(
      mainAxisAlignment: MainAxisAlignment.end,
      spacing: KeycapSpacing.small,
      children: [
        KeycapButton(onPressed: _revert, child: const Text('Cancel')),
        KeycapButton.accent(
          onPressed: () => form.currentState!.submit(),
          child: const Text('Save'),
        ),
      ],
    ),
    body: RawForm(
      key: form,
      onSubmitted: _save,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: KeycapSpacing.regular,
        children: [
          KeycapTextField(
            labelText: 'Title',
            controller: title,
            textInputAction: TextInputAction.next,
            validator: (value) =>
                (value ?? '').trim().isEmpty ? 'Enter the title' : null,
          ),
          KeycapTextField(
            labelText: 'Author',
            controller: author,
            validator: (value) =>
                (value ?? '').trim().isEmpty ? 'Enter who wrote it' : null,
          ),
          KeycapSelect<Status>(
            labelText: 'Status',
            value: status,
            onChanged: (value) => setState(() => status = value),
            items: [
              for (final status in Status.values)
                KeycapSelectItem(value: status, label: Text(status.label)),
            ],
          ),
          KeycapDatePicker(
            labelText: 'Started',
            hintText: 'Not yet',
            value: started,
            firstDate: DateTime(1900),
            lastDate: DateTime.now(),
            onChanged: (day) => setState(() => started = day),
          ),
          KeycapField(
            labelText: 'Favourite',
            child: KeycapSwitch(
              value: favourite,
              onChanged: (value) => setState(() => favourite = value),
            ),
          ),
          KeycapTextField(
            labelText: 'Notes',
            controller: notes,
            minLines: 3,
            maxLines: 6,
          ),
        ],
      ),
    ),
  );
}

/// Asks first, then takes [book] off the shelf with [onRemove] and says so;
/// [leave] pops the book's own page after.
Future<void> removeBook(
  BuildContext context,
  Book book,
  ValueChanged<Book> onRemove, {
  bool leave = false,
}) async {
  // A dialog pops with the answer: true to remove, false or null (dismissed) to keep.
  final remove = await showKeycapDialog<bool>(
    context: context,
    builder: (context) => KeycapDialog(
      title: Text('Remove ${book.title}?'),
      content: const Text('It leaves your shelf. You can add it again.'),
      actions: [
        KeycapButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Keep'),
        ),
        KeycapButton.accent(
          isDestructiveAction: true,
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('Remove'),
        ),
      ],
    ),
  );
  if (remove != true || !context.mounted) return;
  onRemove(book);
  if (leave) Navigator.of(context).pop();
  showKeycapToast(context, Text('Removed ${book.title}'));
}

/// One book's page, pushed over the shelf: the way back is in its bar.
class BookPage extends StatelessWidget {
  /// The page of [book]; [onRemove] takes it off the shelf.
  const BookPage({super.key, required this.book, required this.onRemove});

  /// The book shown.
  final Book book;

  /// Takes the book off the shelf.
  final ValueChanged<Book> onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final started = book.started;
    return KeycapScreen(
      topBar: KeycapAppBar(
        title: Text(book.title),
        onBack: () => Navigator.of(context).pop(),
      ),
      maxWidth: pageColumn,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: KeycapSpacing.large,
        children: [
          KeycapCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: KeycapSpacing.small,
              children: [
                Text(book.author, style: theme.textTheme.heading),
                Text(
                  started == null
                      ? 'Not started yet'
                      : 'Started ${KeycapFormat.date(context, started)}',
                  style: theme.textTheme.body,
                ),
                StatusTag(book),
              ],
            ),
          ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: KeycapButton(
              isDestructiveAction: true,
              icon: const Icon(LucideIcons.trash2),
              onPressed: () => removeBook(context, book, onRemove, leave: true),
              child: const Text('Remove from the shelf'),
            ),
          ),
        ],
      ),
    );
  }
}

/// A form for a new book: its fields checked on Save, the first wrong one focused; a saved book clears it for the next.
class AddBookPage extends StatefulWidget {
  /// The form; [onAdd] takes the new book.
  const AddBookPage({super.key, required this.onAdd});

  /// Takes the new book.
  final ValueChanged<Book> onAdd;

  @override
  State<AddBookPage> createState() => _AddBookPageState();
}

class _AddBookPageState extends State<AddBookPage> {
  final form = GlobalKey<RawFormState>();
  final title = TextEditingController(), author = TextEditingController();
  DateTime? started;

  @override
  void dispose() {
    title.dispose();
    author.dispose();
    super.dispose();
  }

  void _save() {
    widget.onAdd(
      Book(
        title.text.trim(),
        author.text.trim(),
        status: started == null ? Status.toRead : Status.reading,
        started: started,
      ),
    );
    showKeycapToast(context, Text('Added ${title.text.trim()}'));
    form.currentState!.reset();
    title.clear();
    author.clear();
    setState(() => started = null);
  }

  @override
  Widget build(BuildContext context) => KeycapScreen(
    topBar: const KeycapAppBar(title: Text('Add a book')),
    maxWidth: pageColumn,
    // The foot's key stands on the form's column, at its end on a desk.
    footer: KeycapButton.accent(
      onPressed: () => form.currentState!.submit(),
      child: const Text('Save'),
    ),
    body: RawForm(
      key: form,
      onSubmitted: _save,
      // Each field brings its label and its help or error: they stack in one column.
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: KeycapSpacing.regular,
        children: [
          KeycapTextField(
            labelText: 'Title',
            controller: title,
            textInputAction: TextInputAction.next,
            validator: (value) =>
                (value ?? '').trim().isEmpty ? 'Enter the title' : null,
          ),
          KeycapTextField(
            labelText: 'Author',
            controller: author,
            validator: (value) =>
                (value ?? '').trim().isEmpty ? 'Enter who wrote it' : null,
          ),
          KeycapDatePicker(
            labelText: 'Started',
            hintText: 'Not yet',
            value: started,
            firstDate: DateTime(1900),
            lastDate: DateTime.now(),
            onChanged: (day) => setState(() => started = day),
          ),
        ],
      ),
    ),
  );
}

/// Settings: the appearance (the platform's, light or dark) and the colourway, one of Keycap's six.
class SettingsPage extends StatelessWidget {
  /// The settings as they stand, and what changes them.
  const SettingsPage({
    super.key,
    required this.mode,
    required this.palette,
    required this.onMode,
    required this.onPalette,
  });

  /// The appearance chosen.
  final Appearance mode;

  /// The colourway chosen.
  final RawNamedPalette palette;

  /// Chooses an appearance.
  final ValueChanged<Appearance> onMode;

  /// Chooses a colourway.
  final ValueChanged<RawNamedPalette> onPalette;

  @override
  Widget build(BuildContext context) => KeycapScreen(
    topBar: const KeycapAppBar(title: Text('Settings')),
    maxWidth: pageColumn,
    body: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: KeycapSpacing.large,
      children: [
        // A row of keys has no label of its own: KeycapField gives it one, read as the group's name.
        KeycapField(
          labelText: 'Appearance',
          child: KeycapSegmentedButton<Appearance>(
            expand: true,
            segments: [
              for (final option in Appearance.values)
                KeycapSegment(value: option, label: Text(option.label)),
            ],
            selected: {mode},
            onSelectionChanged: (chosen) => onMode(chosen.first),
          ),
        ),
        // A row a colourway: its keys' colours, by day or by night, beside its name; the chosen one latched.
        KeycapListGroup(
          header: Text('Colourway'),
          children: [
            for (final option in shelfPalettes)
              KeycapListTile(
                leading: KeycapPaletteSwatch(option),
                title: Text(option.label),
                selected: option.id == palette.id,
                showChevron: false,
                onTap: () => onPalette(option),
              ),
          ],
        ),
      ],
    ),
  );
}

/// Where a book stands: read, being read, or waiting.
class StatusTag extends StatelessWidget {
  /// The tag for [book].
  const StatusTag(this.book, {super.key});

  /// The book.
  final Book book;

  @override
  Widget build(BuildContext context) => book.status == Status.read
      ? const KeycapTag(Text('Read'), tone: KeycapTone.success)
      : book.status == Status.reading
      ? const KeycapTag(Text('Reading'), tone: KeycapTone.info)
      : const KeycapTag(Text('To read'));
}
