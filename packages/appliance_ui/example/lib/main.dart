// Shelf: a small reading list on Appliance, the whole app in one file. The
// host over the navigator (light, dark or the platform's, and the toasts),
// the frame with three places, a list with a pushed detail, a form that
// checks itself, a dialog popped with its answer, and settings with three
// palettes: Appliance's own and two of the app's. Copy it, rename it, and
// grow it.
import 'package:appliance_ui/appliance_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await applianceLoadFonts(); // Barlow and Lucide's glyphs, before the first frame
  runApp(ShelfApp());
}

// ── The data ────────────────────────────────────────────────────────────────

enum Status {
  wanted('Want to read', ApplianceTagTone.neutral),
  reading('Reading', ApplianceTagTone.signal),
  finished('Finished', ApplianceTagTone.ready);

  const Status(this.label, this.tone);

  final String label;
  final ApplianceTagTone tone;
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

  /// The palette, one of [shelfPalettes]; an app would store its id and find
  /// it again in the list.
  RawNamedPalette palette = ApplianceThemeData.defaultPalette;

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

/// Shelf's palettes: Appliance's own, warm, and two of the app's own, each a
/// signal and a plastic (`ApplianceThemeData.fromPalette`).
const shelfPalettes = [
  ApplianceThemeData.defaultPalette,
  RawNamedPalette(
    id: 'sea',
    label: 'Sea',
    swatches: [Color(0xFF1F6FA8), Color(0xFFE3EEF6)],
    darkSwatches: [Color(0xFF1F6FA8), Color(0xFF32373C)],
  ),
  RawNamedPalette(
    id: 'indigo',
    label: 'Indigo',
    swatches: [Color(0xFF4B4FA8), Color(0xFFE9E8F6)],
    darkSwatches: [Color(0xFF4B4FA8), Color(0xFF35353E)],
  ),
];

class ShelfApp extends StatelessWidget {
  ShelfApp({super.key});

  final Library library = Library();

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: library,
    // The app: the theme by day and by night in the palette chosen (easing
    // between them and between palettes), the toasts, Appliance's page
    // change and the shared words in 30 languages.
    builder: (context, _) => ApplianceApp(
      title: 'Shelf',
      debugShowCheckedModeBanner: false,
      palette: library.palette,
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
  Widget build(BuildContext context) => ApplianceScaffold.branches(
    header: Text('Shelf', style: ApplianceTheme.of(context).textTheme.heading),
    destinations: const [
      ApplianceDestination(
        icon: Icon(LucideIcons.libraryBig),
        label: Text('Books'),
      ),
      ApplianceDestination(
        icon: Icon(LucideIcons.bookOpen),
        label: Text('Reading'),
      ),
      ApplianceDestination(
        icon: Icon(LucideIcons.settings),
        label: Text('Settings'),
      ),
    ],
    selectedIndex: _place,
    onSelected: (index) => setState(() => _place = index),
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
  ) => ApplianceScreen(
    topBar: ApplianceAppBar(
      title: Text(title),
      actions: [
        ApplianceIconButton(
          icon: const Icon(LucideIcons.plus),
          semanticLabel: 'Add a book',
          onPressed: () => Navigator.of(context).push(
            AppliancePageRoute<void>(
              builder: (context) => BookForm(library: library),
            ),
          ),
        ),
      ],
    ),
    body: books.isEmpty
        ? const ApplianceEmptyState(
            title: Text('Nothing here yet'),
            message: Text('Books you add stand here.'),
          )
        : ApplianceListGroup(
            children: [
              for (final book in books)
                ApplianceListTile(
                  title: Text(book.title),
                  subtitle: Text(book.author),
                  // A tag at the end is part of the row's name.
                  trailing: ApplianceTag(
                    Text(book.status.label),
                    tone: book.status.tone,
                  ),
                  showChevron: open == null,
                  selected: book == open,
                  onTap: open != null
                      ? () => library.select(book)
                      : () => Navigator.of(context).push(
                          AppliancePageRoute<void>(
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
  // An alert: a screen reader hears it ask, and a stray tap on the scrim
  // answers nothing.
  final sure = await showApplianceDialog<bool>(
    context: context,
    isAlert: true,
    builder: (context) => ApplianceDialog(
      title: Text('Delete "${book.title}"?'),
      content: const Text('It leaves your shelf. This cannot be undone.'),
      actions: [
        ApplianceButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Keep'),
        ),
        ApplianceButton.filled(
          isDestructiveAction: true,
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('Delete'),
        ),
      ],
    ),
  );
  if (sure != true || !context.mounted) return;
  library.delete(book);
  if (leave) Navigator.of(context).pop();
  showApplianceToast(context, 'Deleted "${book.title}"');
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
      return ApplianceScreen(
        topBar: ApplianceAppBar(
          title: Text(book.title),
          leading: ApplianceAppBar.autoLeading(context),
          actions: [
            ApplianceIconButton(
              icon: const Icon(LucideIcons.pencil),
              semanticLabel: 'Edit',
              onPressed: () => Navigator.of(context).push(
                AppliancePageRoute<void>(
                  builder: (context) => BookForm(library: library, book: book),
                ),
              ),
            ),
          ],
        ),
        body: ApplianceDescriptionList(
          items: [
            ('Author', book.author),
            ('Status', book.status.label),
            // One date format: the date field's own.
            (
              'Started',
              started == null
                  ? 'Not yet'
                  : ApplianceFormat.date(context, started),
            ),
            ('Favourite', book.favourite ? 'Yes' : 'No'),
          ],
        ),
        footer: ApplianceButton.filled(
          isDestructiveAction: true,
          onPressed: () => deleteBook(context, library, book, leave: true),
          child: const Text('Delete'),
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
    showApplianceToast(context, 'Saved "${book.title}"');
  }

  /// Puts every field back to the book as saved.
  void _revert(BuildContext context) {
    final book = widget.book!;
    ApplianceForm.reset(context);
    _notes.text = book.notes;
    setState(() {
      _draft
        ..status = book.status
        ..started = book.started
        ..favourite = book.favourite;
    });
  }

  @override
  Widget build(BuildContext context) => ApplianceForm(
    // Called once every field is fine, after each field's onSaved.
    onSubmitted: _save,
    child: ApplianceScreen(
      topBar: ApplianceAppBar(
        title: Text(
          widget.beside
              ? widget.book!.title
              : widget.book == null
              ? 'New book'
              : 'Edit',
        ),
        leading: widget.beside ? null : ApplianceAppBar.autoLeading(context),
        // Beside the list the open book's Delete stands in its bar; on a phone
        // the book's own page has it.
        actions: [
          if (widget.beside)
            ApplianceIconButton(
              icon: const Icon(LucideIcons.trash2),
              semanticLabel: 'Delete',
              onPressed: () =>
                  deleteBook(context, widget.library, widget.book!),
            ),
        ],
      ),
      // The form column: every field at the column's width, 16 apart.
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          ApplianceTextFormField(
            labelText: 'Title',
            initialValue: _draft.title,
            textCapitalization: TextCapitalization.words,
            validator: (value) =>
                (value ?? '').trim().isEmpty ? 'Enter the title' : null,
            onSaved: (value) => _draft.title = value!.trim(),
          ),
          ApplianceTextFormField(
            labelText: 'Author',
            initialValue: _draft.author,
            textCapitalization: TextCapitalization.words,
            onSaved: (value) => _draft.author = value!.trim(),
          ),
          ApplianceSelect<Status>(
            labelText: 'Status',
            value: _draft.status,
            items: [
              for (final status in Status.values)
                ApplianceSelectItem(value: status, label: Text(status.label)),
            ],
            onChanged: (value) => setState(() => _draft.status = value),
          ),
          ApplianceDatePicker(
            labelText: 'Started',
            value: _draft.started,
            hintText: 'Not yet',
            firstDate: DateTime(1900),
            lastDate: DateTime.now(),
            onChanged: (value) => setState(() => _draft.started = value),
          ),
          ApplianceField(
            labelText: 'Favourite',
            child: ApplianceSwitch(
              value: _draft.favourite,
              onChanged: (value) => setState(() => _draft.favourite = value),
            ),
          ),
          ApplianceTextField(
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
                spacing: 8,
                children: [
                  ApplianceButton(
                    onPressed: () => _revert(context),
                    child: const Text('Cancel'),
                  ),
                  ApplianceButton.filled(
                    onPressed: () => ApplianceForm.submit(context),
                    child: const Text('Save'),
                  ),
                ],
              )
            : ApplianceButton.filled(
                onPressed: () => ApplianceForm.submit(context),
                child: const Text('Save'),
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
    builder: (context, _) => ApplianceScreen(
      topBar: const ApplianceAppBar(title: Text('Settings')),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 24,
        children: [
          ApplianceField(
            labelText: 'Appearance',
            child: ApplianceSegmentedButton<String>(
              segments: const [
                ApplianceSegment(value: 'system', label: Text('System')),
                ApplianceSegment(value: 'light', label: Text('Light')),
                ApplianceSegment(value: 'dark', label: Text('Dark')),
              ],
              value: library.brightness?.name ?? 'system',
              onChanged: (value) => value == 'system'
                  ? library.setAppearance(system: true)
                  : library.setAppearance(
                      brightness: Brightness.values.byName(value),
                    ),
            ),
          ),
          ApplianceField(
            labelText: 'Palette',
            mergeSemantics: false,
            child: ApplianceRadioGroup<RawNamedPalette>(
              options: shelfPalettes,
              value: library.palette,
              labelOf: (palette) => palette.label,
              // Each palette's finish sample right beside its name.
              secondaryOf: AppliancePaletteSwatch.new,
              onChanged: (value) => library.setAppearance(palette: value),
            ),
          ),
        ],
      ),
    ),
  );
}
