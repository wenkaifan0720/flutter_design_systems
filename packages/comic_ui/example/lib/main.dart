// Shelf: a reading list in Comic, one file to copy as the start of an app. ComicApp holds it (light, dark or the
// platform's, in Comic's own palette or one of the app's); ComicAppShell holds three places; the list pushes a
// book's page, which asks before it removes it; the form checks its fields and takes a date; settings choose the
// appearance and the palette. Run the gallery of every part with `flutter run -t lib/gallery.dart`.
import 'package:comic_ui/comic_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Comic's faces and the Lucide icon font its glyphs come from, before the first frame (the README's main).
  await comicLoadFonts();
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

/// How the app is lit: as the platform is, by day or by night.
enum Appearance {
  /// The platform's.
  system(null),

  /// By day.
  light(Brightness.light),

  /// By night.
  dark(Brightness.dark);

  const Appearance(this.brightness);

  /// The brightness it pins; null follows the platform.
  final Brightness? brightness;
}

/// The palettes Settings offers: Comic's own and five of the app's own, each a [RawNamedPalette] whose swatches are its
/// act, its captions, its group ink and its page, by day and by night. [ComicThemeData.fromPalette] makes each theme.
const List<RawNamedPalette> shelfPalettes = [
  ComicThemeData.defaultPalette,
  RawNamedPalette(
    id: 'orange',
    label: 'Orange',
    swatches: [
      Color(0xFFFF7A1F),
      Color(0xFFFFC48A),
      Color(0xFF007C8A),
      Color(0xFFC8E9E3),
    ],
    darkSwatches: [
      Color(0xFFFF8A33),
      Color(0xFFF5E34C),
      Color(0xFF38C2CE),
      Color(0xFF03141A),
    ],
  ),
  RawNamedPalette(
    id: 'red',
    label: 'Red',
    swatches: [
      Color(0xFFFF3B3F),
      Color(0xFF7FD8F2),
      Color(0xFF0B7F43),
      Color(0xFFD8E2E4),
    ],
    darkSwatches: [
      Color(0xFFFF4D52),
      Color(0xFFFFC400),
      Color(0xFF38CC7E),
      Color(0xFF09090C),
    ],
  ),
  RawNamedPalette(
    id: 'brick',
    label: 'Brick',
    swatches: [
      Color(0xFFBE2F1A),
      Color(0xFFF0AE2E),
      Color(0xFF2B5A4C),
      Color(0xFFE6D3A8),
    ],
    darkSwatches: [
      Color(0xFFE8573B),
      Color(0xFFF0AE2E),
      Color(0xFF6DB298),
      Color(0xFF120B06),
    ],
  ),
  RawNamedPalette(
    id: 'mint',
    label: 'Mint',
    swatches: [
      Color(0xFF5CCB8A),
      Color(0xFFFFE26A),
      Color(0xFF5F47C4),
      Color(0xFFCCE2F7),
    ],
    darkSwatches: [
      Color(0xFF74DCA0),
      Color(0xFFFFE26A),
      Color(0xFFA892F4),
      Color(0xFF110F1F),
    ],
  ),
  RawNamedPalette(
    id: 'violet',
    label: 'Violet',
    swatches: [
      Color(0xFF7B3FF2),
      Color(0xFFD9F25A),
      Color(0xFF00A3C4),
      Color(0xFFF0EBF7),
    ],
    darkSwatches: [
      Color(0xFF9C6BFF),
      Color(0xFFD9F25A),
      Color(0xFF33C7E6),
      Color(0xFF0B0717),
    ],
  ),
];

/// The app: its appearance, its palette and the shelf, above the three places.
class ShelfApp extends StatefulWidget {
  /// Creates the app.
  const ShelfApp({super.key});

  @override
  State<ShelfApp> createState() => _ShelfAppState();
}

class _ShelfAppState extends State<ShelfApp> {
  Appearance mode = Appearance.system;
  RawNamedPalette palette = ComicThemeData.defaultPalette;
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
  Widget build(BuildContext context) => ComicApp(
    title: 'Shelf',
    debugShowCheckedModeBanner: false,
    // ui_core's shared words (Cancel, Close, Today) in its 30 languages, right to left in Arabic or Hebrew; ComicApp
    // gives them, and Comic's own words, with no delegate listed.
    supportedLocales: RawWidgetsLocalizations.supportedLocales,
    // The theme by day and by night from the palette, the page's ground and the toasts.
    palette: palette,
    brightness: mode.brightness,
    home: ComicAppShell.branches(
      brand: 'Shelf',
      destinations: const [
        ComicNavItem(
          label: 'Books',
          short: 'Books',
          icon: Icon(ComicGlyphs.book),
        ),
        ComicNavItem(
          label: 'Add a book',
          short: 'Add',
          icon: Icon(ComicGlyphs.add),
        ),
        ComicNavItem(
          label: 'Settings',
          short: 'Settings',
          icon: Icon(ComicGlyphs.settings),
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
          // Choosing another book wipes its page in, as a page turns; a save
          // keeps the pane. A book is known by its title and its author.
          Expanded(
            child: ComicPanelSwitcher(
              child: KeyedSubtree(
                key: ValueKey((open.title, open.author)),
                child: BookForm(
                  key: ObjectKey(open),
                  book: open,
                  onSave: (next) => onSave(open, next),
                  onRemove: onRemove,
                ),
              ),
            ),
          ),
        ],
      );
    },
  );

  Widget _list(BuildContext context, Book? open) => ComicScaffold(
    topBar: const ComicAppBar(title: Text('Books')),
    body: ComicListSection(
      children: [
        for (final (index, book) in books.indexed)
          ComicListTile(
            isFirst: index == 0,
            title: Text(book.title),
            subtitle: Text(book.author),
            // A row's name reads its tag: "Piranesi, Susanna Clarke, Read".
            trailing: statusTag(book),
            selected: book == open,
            onPressed: open != null
                ? () => onSelect(book)
                : () => Navigator.of(context).push(
                    ComicPageRoute<void>(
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
    showComicToast(context, 'Saved ${next.title}', tone: ComicTone.success);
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
  Widget build(BuildContext context) => ComicScaffold(
    topBar: ComicAppBar(
      title: Text(widget.book.title),
      // The open book's Remove stands in its bar; on a phone the book's own
      // page has it.
      actions: [
        ComicIconButton(
          Icon(ComicGlyphs.trash2),
          semanticLabel: 'Remove',
          onPressed: () => removeBook(context, widget.book, widget.onRemove),
        ),
      ],
    ),
    body: RawForm(
      key: form,
      onSubmitted: _save,
      child: ComicColumn(
        gap: ComicSpace.wide,
        children: [
          ComicTextField(
            labelText: 'Title',
            controller: title,
            textInputAction: TextInputAction.next,
            validator: (value) =>
                (value ?? '').trim().isEmpty ? 'Enter the title' : null,
          ),
          ComicTextField(
            labelText: 'Author',
            controller: author,
            validator: (value) =>
                (value ?? '').trim().isEmpty ? 'Enter who wrote it' : null,
          ),
          ComicSelect<Status>(
            labelText: 'Status',
            value: status,
            options: [
              for (final status in Status.values)
                ComicSelectOption(status, status.label),
            ],
            onChanged: (value) => setState(() => status = value),
          ),
          ComicDateField(
            labelText: 'Started',
            hintText: 'Not yet',
            value: started,
            lastDate: DateTime.now(),
            onChanged: (day) => setState(() => started = day),
          ),
          ComicSwitchRow(
            label: Text('Favourite'),
            isFirst: true,
            value: favourite,
            onChanged: (value) => setState(() => favourite = value),
          ),
          ComicTextArea(labelText: 'Notes', controller: notes),
          Row(
            spacing: ComicSpace.gap,
            children: [
              ComicButton.filled(
                onPressed: () => form.currentState!.submit(),
                child: Text('Save'),
              ),
              ComicButton(onPressed: _revert, child: Text('Cancel')),
            ],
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
  final remove = await showComicDialog<bool>(
    context,
    builder: (context) => ComicDialog(
      title: Text('Remove ${book.title}?'),
      message: Text('It leaves your shelf. You can add it again.'),
      actions: [
        ComicButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text('Keep'),
        ),
        ComicButton.filled(
          isDestructiveAction: true,
          onPressed: () => Navigator.of(context).pop(true),
          child: Text('Remove'),
        ),
      ],
    ),
  );
  if (remove != true || !context.mounted) return;
  onRemove(book);
  if (leave) Navigator.of(context).pop();
  showComicToast(context, 'Removed ${book.title}');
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
    final started = book.started;
    return ComicScaffold(
      topBar: ComicAppBar(title: Text(book.title)),
      body: ComicColumn(
        gap: ComicSpace.wide,
        children: [
          ComicPanel(
            caption: Text(book.author),
            // The status stands at the line's end, as it does in the book's row.
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    started == null
                        ? 'Not started yet'
                        : 'Started ${RawWidgetsLocalizations.of(context).formatMediumDate(started)}',
                  ),
                ),
                const SizedBox(width: ComicSpace.close),
                statusTag(book),
              ],
            ),
          ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: ComicButton(
              icon: Icon(ComicGlyphs.delete),
              isDestructiveAction: true,
              onPressed: () => removeBook(context, book, onRemove, leave: true),
              child: Text('Remove from the shelf'),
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

  @override
  Widget build(BuildContext context) => ComicScaffold(
    topBar: const ComicAppBar(title: Text('Add a book')),
    // A form reads in a narrower column on a desk than a list does.
    maxWidth: 640,
    body: RawForm(
      key: form,
      onSubmitted: () {
        widget.onAdd(
          Book(
            title.text.trim(),
            author.text.trim(),
            status: started == null ? Status.toRead : Status.reading,
            started: started,
          ),
        );
        showComicToast(
          context,
          'Added ${title.text.trim()}',
          tone: ComicTone.success,
        );
        form.currentState!.reset();
        title.clear();
        author.clear();
        setState(() => started = null);
      },
      // Fields down a form keep one rhythm: ComicSpace.wide between them.
      child: ComicColumn(
        gap: ComicSpace.wide,
        children: [
          ComicTextField(
            labelText: 'Title',
            controller: title,
            textInputAction: TextInputAction.next,
            validator: (value) =>
                (value ?? '').trim().isEmpty ? 'Enter the title' : null,
          ),
          ComicTextField(
            labelText: 'Author',
            controller: author,
            validator: (value) =>
                (value ?? '').trim().isEmpty ? 'Enter who wrote it' : null,
          ),
          ComicDateField(
            labelText: 'Started',
            hintText: 'Not yet',
            value: started,
            lastDate: DateTime.now(),
            onChanged: (day) => setState(() => started = day),
          ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: ComicButton.filled(
              onPressed: () => form.currentState!.submit(),
              child: Text('Save'),
            ),
          ),
        ],
      ),
    ),
  );
}

/// Settings: the appearance (the platform's, light or dark) and the palette, Comic's own or one of the app's.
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

  /// The palette chosen.
  final RawNamedPalette palette;

  /// Chooses an appearance.
  final ValueChanged<Appearance> onMode;

  /// Chooses a palette.
  final ValueChanged<RawNamedPalette> onPalette;

  @override
  Widget build(BuildContext context) => ComicScaffold(
    topBar: const ComicAppBar(title: Text('Settings')),
    body: ComicColumn(
      gap: ComicSpace.wide,
      children: [
        ComicFormField(
          Text('Appearance'),
          child: ComicSegmentedButton<Appearance>(
            expandedInsets: EdgeInsets.zero,
            segments: const [
              ComicButtonSegment(Appearance.system, 'System'),
              ComicButtonSegment(Appearance.light, 'Light'),
              ComicButtonSegment(Appearance.dark, 'Dark'),
            ],
            value: mode,
            onChanged: onMode,
          ),
        ),
        ComicRadioGroup<RawNamedPalette>(
          labelText: 'Palette',
          options: [
            // Each palette's colours, by day or by night, beside its name.
            for (final option in shelfPalettes)
              ComicRadio(
                option,
                option.label,
                leading: ComicPaletteSwatch(option),
              ),
          ],
          groupValue: palette,
          onChanged: onPalette,
        ),
      ],
    ),
  );
}

/// Where a book stands: read, being read, or waiting. A row reads its word in the row's name.
ComicTag statusTag(Book book) => book.status == Status.read
    ? const ComicTag(Text('Read'), tone: ComicSpeaker.fact)
    : book.status == Status.reading
    ? const ComicTag(Text('Reading'), tone: ComicSpeaker.currentUser)
    : const ComicTag(Text('To read'));
