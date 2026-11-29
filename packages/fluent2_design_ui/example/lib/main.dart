// Shelf: a small reading list on Fluent 2, the whole app in one file. The
// host over the navigator (light, dark or the platform's, and the toasts),
// the shell with three places, a list with a pushed detail, a form with
// validation and a date, a dialog popped with its answer, and settings with
// the six palettes. Copy it, rename it, and grow it.
import 'package:material_ui/material_ui.dart';
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await fluent2LoadFonts(); // the bundled faces, before the first frame
  runApp(ShelfApp());
}

// ── The data ────────────────────────────────────────────────────────────────

enum Status {
  wanted('Want to read', Fluent2BadgeColor.informative),
  reading('Reading', Fluent2BadgeColor.brand),
  finished('Finished', Fluent2BadgeColor.success);

  const Status(this.label, this.color);

  final String label;
  final Fluent2BadgeColor color;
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

  /// The palette, one of [Fluent2ThemeData.palettes]; an app would store its
  /// id and find it again in the list.
  RawNamedPalette palette = Fluent2ThemeData.palettes.first;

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

// ── The app ─────────────────────────────────────────────────────────────────

class ShelfApp extends StatelessWidget {
  ShelfApp({super.key});

  final Library library = Library();

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: library,
    builder: (context, _) => MaterialApp(
      title: 'Shelf',
      debugShowCheckedModeBanner: false,
      // Every part's words: the shared labels in 30 languages, Fluent's
      // own, and Material's, Cupertino's and the widgets' (material_ui
      // carries these, so no flutter_localizations dependency).
      localizationsDelegates: const [
        RawWidgetsLocalizations.delegate,
        Fluent2Localizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: RawWidgetsLocalizations.supportedLocales,
      // Fluent's push and pop for the pages the app pushes.
      theme: ThemeData(
        pageTransitionsTheme: const PageTransitionsTheme(
          builders: fluent2PageTransitions,
        ),
      ),
      // The one mount: the theme by day and by night (animating between
      // them and between palettes), and the toasts.
      builder: (context, child) => Fluent2Host(
        palette: library.palette,
        brightness: library.brightness,
        child: child!,
      ),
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
  Widget build(BuildContext context) => Fluent2AppShell.branches(
    header: Text('Shelf', style: context.fluent2Theme.subtitle2),
    destinations: const [
      Fluent2NavItem(Fluent2Icons.book, 'Books'),
      Fluent2NavItem(Fluent2Icons.bookmark, 'Reading'),
      Fluent2NavItem(Fluent2Icons.settings, 'Settings'),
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

// ── A list, and its pushed detail ───────────────────────────────────────────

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
                  parent: title,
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
  ) => Fluent2Scaffold(
    topBar: Fluent2AppBar(
      title: title,
      caption: Fluent2Format.plural(books.length, 'book'),
      actions: [
        Fluent2IconButton(
          Fluent2Icons.add,
          semanticLabel: 'Add a book',
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (context) => BookForm(library: library, parent: title),
            ),
          ),
        ),
      ],
    ),
    body: books.isEmpty
        ? const Fluent2EmptyState(
            icon: Fluent2Icons.book,
            title: 'Nothing here yet',
            body: 'Books you add show up here.',
          )
        : Fluent2ListGroup(
            children: [
              for (final book in books)
                Fluent2ListItem(
                  title: book.title,
                  subtitle: book.author,
                  trailing: Fluent2LabelBadge(
                    label: book.status.label,
                    appearance: Fluent2BadgeAppearance.tint,
                    color: book.status.color,
                  ),
                  chevron: open == null,
                  selected: book == open,
                  onTap: open != null
                      ? () => library.select(book)
                      : () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (context) => BookPage(
                              library: library,
                              book: book,
                              parent: title,
                            ),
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
  final sure = await showFluent2Dialog<bool>(
    context,
    builder: (context) => Fluent2Dialog(
      title: 'Delete "${book.title}"?',
      message: 'It leaves your shelf. This cannot be undone.',
      actions: [
        Fluent2Button(
          'Keep',
          onPressed: () => Navigator.of(context).pop(false),
        ),
        Fluent2Button(
          'Delete',
          appearance: Fluent2ButtonAppearance.primary,
          danger: true,
          onPressed: () => Navigator.of(context).pop(true),
        ),
      ],
    ),
  );
  if (sure != true || !context.mounted) return;
  library.delete(book);
  if (leave) Navigator.of(context).pop();
  showFluent2Toast(context, 'Deleted "${book.title}"');
}

class BookPage extends StatelessWidget {
  const BookPage({
    super.key,
    required this.library,
    required this.book,
    required this.parent,
  });

  final Library library;
  final Book book;
  final String parent;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: library,
    builder: (context, _) {
      final started = book.started;
      return Fluent2Scaffold(
        topBar: Fluent2AppBar(
          title: book.title,
          backLabel: parent,
          actions: [
            Fluent2IconButton(
              Fluent2Icons.edit,
              semanticLabel: 'Edit',
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (context) => BookForm(
                    library: library,
                    book: book,
                    parent: book.title,
                  ),
                ),
              ),
            ),
          ],
        ),
        body: Fluent2DescriptionList(
          properties: [
            Fluent2DescriptionItem(
              'Author',
              book.author,
              icon: Fluent2Icons.person,
            ),
            Fluent2DescriptionItem(
              'Status',
              book.status.label,
              icon: Fluent2Icons.flag,
              child: Fluent2LabelBadge(
                label: book.status.label,
                appearance: Fluent2BadgeAppearance.tint,
                color: book.status.color,
              ),
            ),
            Fluent2DescriptionItem(
              'Started',
              started == null
                  ? 'Not yet'
                  : Fluent2Format.date(started, year: true),
              icon: Fluent2Icons.calendarLtr,
            ),
            Fluent2DescriptionItem(
              'Favourite',
              book.favourite ? 'Yes' : 'No',
              icon: Fluent2Icons.heart,
            ),
          ],
        ),
        footer: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Fluent2Button(
              'Delete',
              danger: true,
              onPressed: () => deleteBook(context, library, book, leave: true),
            ),
          ],
        ),
      );
    },
  );
}

// ── A form ──────────────────────────────────────────────────────────────────

class BookForm extends StatefulWidget {
  const BookForm({
    super.key,
    required this.library,
    this.book,
    required this.parent,
    this.beside = false,
  });

  final Library library;

  /// The book to edit; null adds one.
  final Book? book;
  final String parent;

  /// Whether the form stands beside the list (saving keeps it open) rather
  /// than on a page of its own (saving goes back).
  final bool beside;

  @override
  State<BookForm> createState() => _BookFormState();
}

class _BookFormState extends State<BookForm> {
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
    showFluent2Toast(context, 'Saved "${book.title}"');
  }

  /// Puts every field back to the book as saved; [context] is under the form.
  void _revert(BuildContext context) {
    final book = widget.book!;
    Fluent2Form.reset(context);
    _notes.text = book.notes;
    setState(() {
      _draft
        ..status = book.status
        ..started = book.started
        ..favourite = book.favourite;
    });
  }

  @override
  Widget build(BuildContext context) => Fluent2Form(
    // Called once every field is fine, after each field's onSaved.
    onSubmit: _save,
    child: Fluent2Scaffold(
      topBar: Fluent2AppBar(
        title: widget.beside
            ? widget.book!.title
            : widget.book == null
            ? 'New book'
            : 'Edit',
        backLabel: widget.beside ? null : widget.parent,
        // Beside the list the open book's Delete stands in its bar; on a
        // phone the book's own page has it.
        actions: [
          if (widget.beside)
            Fluent2IconButton(
              Fluent2Icons.delete,
              semanticLabel: 'Delete',
              onPressed: () =>
                  deleteBook(context, widget.library, widget.book!),
            ),
        ],
      ),
      // The form's column: every field at its width, 16 apart, on a 560
      // measure.
      body: Fluent2FormSection(
        children: [
          Fluent2TextFormField(
            labelText: 'Title',
            required: true,
            initialValue: _draft.title,
            validator: (value) =>
                (value ?? '').trim().isEmpty ? 'Enter the title' : null,
            onSaved: (value) => _draft.title = value!.trim(),
          ),
          Fluent2TextFormField(
            labelText: 'Author',
            initialValue: _draft.author,
            onSaved: (value) => _draft.author = value!.trim(),
          ),
          Fluent2FormField(
            labelText: 'Status',
            child: Fluent2Select<Status>(
              value: _draft.status,
              options: [
                for (final status in Status.values)
                  Fluent2Option(status, status.label),
              ],
              onChanged: (value) => setState(() => _draft.status = value),
            ),
          ),
          Fluent2FormField(
            labelText: 'Started',
            child: Fluent2DatePicker(
              value: _draft.started,
              hintText: 'Not yet',
              lastDate: DateTime.now(),
              onChanged: (value) => setState(() => _draft.started = value),
            ),
          ),
          Fluent2Switch(
            label: 'Favourite',
            value: _draft.favourite,
            onChanged: (value) => setState(() => _draft.favourite = value),
          ),
          Fluent2FormField(
            labelText: 'Notes',
            child: Fluent2TextArea(controller: _notes),
          ),
        ],
      ),
      footer: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        spacing: 8,
        children: [
          if (widget.beside)
            Builder(
              builder: (context) =>
                  Fluent2Button('Cancel', onPressed: () => _revert(context)),
            ),
          // Under the form: submit checks every field, shows what is wrong
          // and moves focus to the first, or saves.
          Builder(
            builder: (context) => Fluent2Button(
              'Save',
              appearance: Fluent2ButtonAppearance.primary,
              onPressed: () => Fluent2Form.submit(context),
            ),
          ),
        ],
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
    builder: (context, _) => Fluent2Scaffold(
      topBar: const Fluent2AppBar(title: 'Settings'),
      body: Fluent2FormSection(
        children: [
          Fluent2RadioGroup<String>(
            label: 'Appearance',
            layout: Fluent2RadioLayout.horizontal,
            value: library.brightness?.name ?? 'system',
            onChanged: (value) => value == 'system'
                ? library.setAppearance(system: true)
                : library.setAppearance(
                    brightness: Brightness.values.byName(value),
                  ),
            options: const [
              Fluent2Radio('system', 'System'),
              Fluent2Radio('light', 'Light'),
              Fluent2Radio('dark', 'Dark'),
            ],
          ),
          Fluent2RadioGroup<RawNamedPalette>(
            label: 'Palette',
            value: library.palette,
            onChanged: (value) => library.setAppearance(palette: value),
            options: [
              for (final palette in Fluent2ThemeData.palettes)
                Fluent2Radio(
                  palette,
                  palette.label,
                  secondary: PaletteSwatches(palette),
                ),
            ],
          ),
        ],
      ),
    ),
  );
}

/// [palette]'s colours in the brightness on screen, beside its name in the
/// picker: its accent on a tile of its ground.
class PaletteSwatches extends StatelessWidget {
  /// [palette]'s swatches.
  const PaletteSwatches(this.palette, {super.key});

  /// The palette they show.
  final RawNamedPalette palette;

  @override
  Widget build(BuildContext context) {
    final theme = context.fluent2Theme;
    final swatches = palette.swatchesFor(theme.brightness);
    // The last swatch is the palette's ground: a small tile of it, ringed in
    // the hairline, with the others as dots on it, so a ground as pale as
    // the page reads as a page and not as an empty ring.
    final ground = swatches.length > 1 ? swatches.last : null;
    final dots = ground == null
        ? swatches
        : swatches.sublist(0, swatches.length - 1);
    return Container(
      margin: const EdgeInsetsDirectional.only(start: 4),
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
      decoration: BoxDecoration(
        color: ground,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: theme.colors.neutralStroke1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 3,
        children: [
          for (final color in dots)
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
        ],
      ),
    );
  }
}
