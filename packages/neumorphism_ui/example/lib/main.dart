// Shelf: a small reading list on Neumorphism, the whole app in one file. The host
// over the navigator (light, dark or the platform's, the palette, and the
// toasts), the shell with three places, a list with a pushed detail, a form
// with validation and a date, a dialog popped with its answer, and settings
// with a palette choice. Copy it, rename it, and grow it.

import 'package:neumorphism_ui/neumorphism_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await neumorphicLoadFonts(); // the bundled faces, before the first frame
  runApp(ShelfApp());
}

// The data

enum Status {
  wanted('Want to read'),
  reading('Reading'),
  finished('Finished');

  const Status(this.label);

  final String label;
}

class Book {
  Book({
    required this.title,
    required this.author,
    this.status = Status.wanted,
    this.started,
    this.favourite = false,
    this.notes = '',
  });

  String title;
  String author;
  Status status;
  DateTime? started;
  bool favourite;
  String notes;

  /// The first letters of the title's first two words, for its monogram.
  String get initials => title
      .split(' ')
      .where((word) => word.isNotEmpty)
      .take(2)
      .map((word) => word[0].toUpperCase())
      .join();
}

/// The books, and the app's appearance: what every page reads and changes.
class Library extends ChangeNotifier {
  final List<Book> books = [
    Book(
      title: 'Stoner',
      author: 'John Williams',
      status: Status.finished,
      started: DateTime(2026, 9, 2),
      favourite: true,
      notes: 'A quiet life, told without a wasted word. Lend it to Sam.',
    ),
    Book(
      title: 'The Remains of the Day',
      author: 'Kazuo Ishiguro',
      status: Status.reading,
      started: DateTime(2026, 11, 18),
    ),
    Book(title: 'Middlemarch', author: 'George Eliot'),
    Book(
      title: 'Pachinko',
      author: 'Min Jin Lee',
      status: Status.reading,
      started: DateTime(2026, 11, 3),
    ),
    Book(
      title: 'Piranesi',
      author: 'Susanna Clarke',
      status: Status.finished,
      started: DateTime(2026, 7, 14),
      favourite: true,
    ),
    Book(title: 'The Overstory', author: 'Richard Powers'),
    Book(
      title: 'Beloved',
      author: 'Toni Morrison',
      status: Status.finished,
      started: DateTime(2026, 5, 21),
    ),
    Book(title: 'A Gentleman in Moscow', author: 'Amor Towles'),
    Book(
      title: 'Small Things Like These',
      author: 'Claire Keegan',
      status: Status.reading,
      started: DateTime(2026, 11, 24),
    ),
    Book(title: 'Never Let Me Go', author: 'Kazuo Ishiguro'),
    Book(
      title: 'The Left Hand of Darkness',
      author: 'Ursula K. Le Guin',
      status: Status.finished,
      started: DateTime(2026, 3, 9),
    ),
    Book(title: 'Gilead', author: 'Marilynne Robinson'),
    Book(title: 'The Dispossessed', author: 'Ursula K. Le Guin'),
  ];

  /// The book open beside the list, where the window has room for both.
  Book? selected;

  void select(Book book) {
    selected = book;
    notifyListeners();
  }

  /// The palettes Shelf offers: Neumorphism's own, Porcelain, and Shelf's
  /// sage, every role drawn from a wall colour and an accent
  /// ([NeumorphicThemeData.from]).
  static final List<RawNamedPalette> palettes = [
    _named('porcelain', 'Porcelain', NeumorphicThemeData.porcelain),
    _named('sage', 'Shelf sage', _sage),
  ];

  /// The palette, one of [palettes]; an app would store its id and find it
  /// again in the list.
  RawNamedPalette palette = palettes.first;

  /// The chosen palette's theme in [brightness].
  NeumorphicThemeData theme(Brightness brightness) => palette.id == 'sage'
      ? _sage(brightness)
      : NeumorphicThemeData.porcelain(brightness);

  /// Light or dark; null follows the platform.
  Brightness? brightness;

  void save(Book book) {
    if (!books.contains(book)) books.add(book);
    notifyListeners();
  }

  void delete(Book book) {
    books.remove(book);
    if (selected == book) selected = null;
    notifyListeners();
  }

  void setAppearance({
    RawNamedPalette? palette,
    Brightness? brightness,
    bool system = false,
  }) {
    this.palette = palette ?? this.palette;
    this.brightness = system ? null : brightness ?? this.brightness;
    notifyListeners();
  }
}

/// Shelf's sage: a green-grey wall and a malachite accent, by day and by
/// night, each built once.
NeumorphicThemeData _sage(Brightness brightness) =>
    _sageThemes[brightness] ??= NeumorphicThemeData.from(
      ground: const Color(0xFFE3E9E3),
      pigment: const Color(0xFF14694F),
      brightness: brightness,
    );

final Map<Brightness, NeumorphicThemeData> _sageThemes = {};

/// A palette as a palette choice names it: its theme's accent and wall by day
/// and by night, for [NeumorphicPaletteSwatch].
RawNamedPalette _named(
  String id,
  String label,
  NeumorphicThemeData Function(Brightness brightness) theme,
) {
  final day = theme(Brightness.light).colors;
  final night = theme(Brightness.dark).colors;
  return RawNamedPalette(
    id: id,
    label: label,
    swatches: [day.accent, day.ground],
    darkSwatches: [night.accent, night.ground],
  );
}

/// How wide a page's column grows on a wide window.
const double _measure = 760;

// The app

class ShelfApp extends StatelessWidget {
  ShelfApp({super.key});

  final Library library = Library();

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: library,
    // The app: the palette by day and by night (easing between them), the
    // look's page change, its words in ui_core's 30 languages, and the toasts.
    builder: (context, _) => NeumorphicApp(
      title: 'Shelf',
      debugShowCheckedModeBanner: false,
      supportedLocales: RawWidgetsLocalizations.supportedLocales,
      theme: library.theme(Brightness.light),
      darkTheme: library.theme(Brightness.dark),
      brightness: library.brightness,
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
  Widget build(BuildContext context) => NeumorphicAppShell(
    header: const NeumorphicBrandRow(name: Text('Shelf')),
    destinations: const [
      NeumorphicDestination(
        label: Text('Books'),
        icon: Icon(NeumorphicGlyphs.layers),
      ),
      NeumorphicDestination(
        label: Text('Reading'),
        icon: Icon(NeumorphicGlyphs.bookOpen),
      ),
      NeumorphicDestination(
        label: Text('Settings'),
        icon: Icon(NeumorphicGlyphs.settings),
      ),
    ],
    selectedIndex: _place,
    onDestinationSelected: (index) => setState(() => _place = index),
    // Each place keeps its own pages: a book opened in Books stays open
    // while you look at Settings.
    branches: [
      (context) => BooksPage(library: widget.library),
      (context) => BooksPage(library: widget.library, only: Status.reading),
      (context) => SettingsPage(library: widget.library),
    ],
  );
}

// A list, and its pushed detail

class BooksPage extends StatelessWidget {
  const BooksPage({super.key, required this.library, this.only});

  final Library library;
  final Status? only;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: library,
    builder: (context, _) {
      final books = [
        for (final book in library.books)
          if (only == null || book.status == only) book,
      ];
      final title = only?.label ?? 'Books';
      return LayoutBuilder(
        builder: (context, constraints) {
          // Where there is room for both, the list keeps its column and the
          // open book's form stands beside it; on a phone a row pushes the
          // book's page.
          final split = books.isNotEmpty && constraints.maxWidth >= splitWidth;
          final open = !split
              ? null
              : books.contains(library.selected)
              ? library.selected!
              : books.first;
          final list = _list(context, title, books, open);
          if (open == null) return list;
          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(width: listWidth, child: list),
              Expanded(
                child: BookForm(
                  key: ObjectKey(open),
                  library: library,
                  book: open,
                  beside: true,
                ),
              ),
            ],
          );
        },
      );
    },
  );

  /// The width from which the list and the open book stand side by side.
  static const double splitWidth = 720;

  /// The list's column beside the open book.
  static const double listWidth = 440;

  Widget _list(
    BuildContext context,
    String title,
    List<Book> books,
    Book? open,
  ) => NeumorphicScaffold(
    maxWidth: _measure,
    topBar: NeumorphicAppBar(
      title: Text(title),
      subtitle: Text(books.length == 1 ? '1 book' : '${books.length} books'),
      actions: [
        NeumorphicIconButton(
          const Icon(NeumorphicGlyphs.plus),
          semanticLabel: 'Add a book',
          onPressed: () => Navigator.of(context).push(
            NeumorphicPageRoute<void>(
              builder: (context) => BookForm(library: library),
            ),
          ),
        ),
      ],
    ),
    body: books.isEmpty
        ? const NeumorphicEmptyState(
            title: Text('Nothing here yet'),
            body: Text('Books you add show up here.'),
          )
        : NeumorphicListSection(
            children: [
              for (final book in books)
                NeumorphicListTile(
                  leading: NeumorphicMonogram(book.initials),
                  title: Text(book.title),
                  subtitle: Text(book.author),
                  trailing: NeumorphicTag(label: Text(book.status.label)),
                  selected: book == open,
                  onPressed: open != null
                      ? () => library.select(book)
                      : () => Navigator.of(context).push(
                          NeumorphicPageRoute<void>(
                            builder: (context) =>
                                BookPage(library: library, book: book),
                          ),
                        ),
                ),
            ],
          ),
  );
}

/// Asks first, then deletes [book] and says so; [leave] pops the book's own
/// page after.
Future<void> deleteBook(
  BuildContext context,
  Library library,
  Book book, {
  bool leave = false,
}) async {
  // The dialog pops with the answer: true to delete, false or null to keep.
  final sure = await showNeumorphicDialog<bool>(
    context,
    builder: (context) => NeumorphicDialog(
      title: Text('Delete "${book.title}"?'),
      message: Text('It leaves your shelf. This cannot be undone.'),
      actions: [
        NeumorphicButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text('Keep'),
        ),
        NeumorphicButton.filled(
          isDestructiveAction: true,
          onPressed: () => Navigator.of(context).pop(true),
          child: Text('Delete'),
        ),
      ],
    ),
  );
  if (sure != true || !context.mounted) return;
  library.delete(book);
  if (leave) Navigator.of(context).pop();
  showNeumorphicSnackBar(context, message: 'Deleted "${book.title}"');
}

class BookPage extends StatelessWidget {
  const BookPage({super.key, required this.library, required this.book});

  final Library library;
  final Book book;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: library,
    builder: (context, _) {
      final started = book.started;
      return NeumorphicScaffold(
        maxWidth: _measure,
        topBar: NeumorphicAppBar(
          title: Text(book.title),
          actions: [
            NeumorphicIconButton(
              const Icon(NeumorphicGlyphs.pencil),
              semanticLabel: 'Edit',
              onPressed: () => Navigator.of(context).push(
                NeumorphicPageRoute<void>(
                  builder: (context) => BookForm(library: library, book: book),
                ),
              ),
            ),
          ],
        ),
        body: NeumorphicDescriptionList([
          NeumorphicDescription(
            term: Text('Author'),
            details: Text(book.author),
          ),
          // What you are reading now is live: it takes the pigment.
          NeumorphicDescription(
            term: Text('Status'),
            details: Text(book.status.label),
            live: book.status == Status.reading,
          ),
          NeumorphicDescription(
            term: Text('Started'),
            details: Text(
              started == null
                  ? 'Not yet'
                  : NeumorphicFormat.mediumDate(context, started),
            ),
          ),
          NeumorphicDescription(
            term: Text('Favourite'),
            details: Text(book.favourite ? 'Yes' : 'No'),
          ),
        ]),
        footer: NeumorphicButton(
          isDestructiveAction: true,
          wide: true,
          onPressed: () => deleteBook(context, library, book, leave: true),
          child: Text('Delete'),
        ),
      );
    },
  );
}

// A form

class BookForm extends StatefulWidget {
  const BookForm({
    super.key,
    required this.library,
    this.book,
    this.beside = false,
  });

  final Library library;

  /// The book to edit; null adds one.
  final Book? book;

  /// Whether the form stands beside the list (saving keeps it open) rather
  /// than on a page of its own (saving goes back).
  final bool beside;

  @override
  State<BookForm> createState() => _BookFormState();
}

class _BookFormState extends State<BookForm> {
  final _form = GlobalKey<FormState>();
  late final Book _draft = Book(
    title: widget.book?.title ?? '',
    author: widget.book?.author ?? '',
    status: widget.book?.status ?? Status.wanted,
    started: widget.book?.started,
    favourite: widget.book?.favourite ?? false,
  );
  late final _notes = TextEditingController(text: widget.book?.notes);

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  void _save() {
    // validate() shows each field's error under it; save() runs onSaved.
    final form = _form.currentState!;
    if (!form.validate()) return;
    form.save();
    final book = widget.book ?? Book(title: '', author: '');
    book
      ..title = _draft.title
      ..author = _draft.author
      ..status = _draft.status
      ..started = _draft.started
      ..favourite = _draft.favourite
      ..notes = _notes.text.trim();
    widget.library.save(book);
    if (!widget.beside) Navigator.of(context).pop();
    showNeumorphicSnackBar(context, message: 'Saved "${book.title}"');
  }

  /// Puts every field back to the book as saved.
  void _revert() {
    final book = widget.book!;
    _form.currentState!.reset();
    _notes.text = book.notes;
    setState(() {
      _draft
        ..status = book.status
        ..started = book.started
        ..favourite = book.favourite;
    });
  }

  @override
  Widget build(BuildContext context) => NeumorphicScaffold(
    maxWidth: _measure,
    topBar: NeumorphicAppBar(
      title: Text(
        widget.beside
            ? widget.book!.title
            : widget.book == null
            ? 'New book'
            : 'Edit',
      ),
      // Beside the list the open book's Delete stands in its bar; on a phone
      // the book's own page has it.
      actions: [
        if (widget.beside)
          NeumorphicIconButton(
            const Icon(NeumorphicGlyphs.trash2),
            semanticLabel: 'Delete',
            onPressed: () => deleteBook(context, widget.library, widget.book!),
          ),
      ],
    ),
    body: Form(
      key: _form,
      // Every field at the column's width, 20 apart.
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 20,
        children: [
          NeumorphicTextFormField(
            labelText: 'Title',
            initialValue: _draft.title,
            textInputAction: TextInputAction.next,
            validator: (value) =>
                (value ?? '').trim().isEmpty ? 'Enter the title' : null,
            onSaved: (value) => _draft.title = value!.trim(),
          ),
          NeumorphicTextFormField(
            labelText: 'Author',
            initialValue: _draft.author,
            onSaved: (value) => _draft.author = value!.trim(),
          ),
          NeumorphicSelect<Status>(
            labelText: 'Status',
            value: _draft.status,
            options: [
              for (final status in Status.values)
                NeumorphicMenuItem(status, label: Text(status.label)),
            ],
            onChanged: (value) => setState(() => _draft.status = value),
          ),
          NeumorphicDateField(
            labelText: 'Started',
            value: _draft.started,
            hintText: 'Not yet',
            lastDate: DateTime.now(),
            onChanged: (value) => setState(() => _draft.started = value),
          ),
          NeumorphicSwitchRow(
            label: Text('Favourite'),
            value: _draft.favourite,
            onChanged: (value) => setState(() => _draft.favourite = value),
          ),
          NeumorphicTextArea(labelText: 'Notes', controller: _notes),
        ],
      ),
    ),
    footer: widget.beside
        ? Row(
            spacing: 16,
            children: [
              Expanded(
                child: NeumorphicButton(
                  wide: true,
                  onPressed: _revert,
                  child: Text('Cancel'),
                ),
              ),
              Expanded(
                child: NeumorphicButton.filled(
                  wide: true,
                  onPressed: _save,
                  child: Text('Save'),
                ),
              ),
            ],
          )
        : NeumorphicButton.filled(
            wide: true,
            onPressed: _save,
            child: Text('Save'),
          ),
  );
}

// Settings

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key, required this.library});

  final Library library;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: library,
    builder: (context, _) {
      return NeumorphicScaffold(
        maxWidth: _measure,
        topBar: const NeumorphicAppBar(title: Text('Settings')),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 28,
          children: [
            NeumorphicFormField(
              labelText: 'Appearance',
              child: NeumorphicSegmentedButton<String>(
                semanticLabel: 'Appearance',
                segments: const [
                  NeumorphicButtonSegment('system', label: Text('System')),
                  NeumorphicButtonSegment('light', label: Text('Light')),
                  NeumorphicButtonSegment('dark', label: Text('Dark')),
                ],
                value: library.brightness?.name ?? 'system',
                onChanged: (value) => value == 'system'
                    ? library.setAppearance(system: true)
                    : library.setAppearance(
                        brightness: Brightness.values.byName(value),
                      ),
              ),
            ),
            NeumorphicFormField(
              labelText: 'Palette',
              child: NeumorphicRadioGroup<String>(
                semanticLabel: 'Palette',
                value: library.palette.id,
                onChanged: (id) => library.setAppearance(
                  palette: Library.palettes.firstWhere((p) => p.id == id),
                ),
                // Each palette by its name and its colours, as they show by
                // day or by night.
                options: [
                  for (final palette in Library.palettes)
                    NeumorphicRadio(
                      palette.id,
                      label: Text(palette.label),
                      suffix: NeumorphicPaletteSwatch(palette),
                    ),
                ],
              ),
            ),
          ],
        ),
      );
    },
  );
}
