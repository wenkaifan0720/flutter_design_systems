// Shelf: a small reading list on Minimal, the whole app in one file. The host
// over the navigator (light, dark or the platform's, and the toasts), the
// shell with three places, a list with a pushed detail, a form with
// validation and a date, a dialog popped with its answer, and settings with
// Minimal's palette and one of the app's own. It depends on minimal_ui alone:
// MinimalApp is the app. Copy it, rename it, and grow it.
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:minimal_ui/minimal_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await minimalLoadFonts(); // Geist and Lucide's glyphs, before the first frame
  runApp(ShelfApp());
}

// ── The data ────────────────────────────────────────────────────────────────

enum Status {
  wanted('Want to read', MinimalTone.neutral),
  reading('Reading', MinimalTone.primary),
  finished('Finished', MinimalTone.success);

  const Status(this.label, this.tone);

  final String label;
  final MinimalTone tone;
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

  /// The palettes Shelf offers: Minimal's own and Shelf's green, every role
  /// drawn from one accent and a warm grey ([MinimalThemeData.from]).
  static final List<RawNamedPalette> palettes = [
    _named('standard', 'Minimal', MinimalThemeData.standard),
    _named('shelf', 'Shelf green', _shelfGreen),
  ];

  /// The palette, one of [palettes]; an app would store its id and find it
  /// again in the list.
  RawNamedPalette palette = palettes.first;

  /// The chosen palette's theme in [brightness].
  MinimalThemeData theme(Brightness brightness) => palette.id == 'shelf'
      ? _shelfGreen(brightness)
      : MinimalThemeData.standard(brightness);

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

/// Shelf's own palette: every role drawn from one green and a warm grey.
MinimalThemeData _shelfGreen(Brightness brightness) => MinimalThemeData.from(
  primary: const Color(0xFF2F7D5B),
  neutral: const Color(0xFF8B8378),
  brightness: brightness,
);

/// A palette as a palette choice names it: its theme's accent and ground by
/// day and by night, for [MinimalPaletteSwatch].
RawNamedPalette _named(
  String id,
  String label,
  MinimalThemeData Function(Brightness brightness) theme,
) {
  final day = theme(Brightness.light);
  final night = theme(Brightness.dark);
  return RawNamedPalette(
    id: id,
    label: label,
    swatches: [day.primary, day.background],
    darkSwatches: [night.primary, night.background],
  );
}

// ── The app ─────────────────────────────────────────────────────────────────

class ShelfApp extends StatelessWidget {
  ShelfApp({super.key});

  final Library library = Library();

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: library,
    // The app: Minimal over the navigator, its theme by day and by night
    // (blending between them and between palettes), its push for the pages
    // the app pushes, and the toasts.
    builder: (context, _) => MinimalApp(
      title: 'Shelf',
      debugShowCheckedModeBanner: false,
      light: library.theme(Brightness.light),
      dark: library.theme(Brightness.dark),
      brightness: library.brightness,
      // Minimal's own words and Flutter's reading direction, in the 30
      // languages ui_core speaks. MinimalApp adds ui_core's, and Minimal
      // gives the text menu's words itself.
      localizationsDelegates: const [
        MinimalLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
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
  Widget build(BuildContext context) => MinimalAppShell.branches(
    header: Text('Shelf', style: context.minimalTheme.h3),
    destinations: const [
      MinimalNavItem(Icon(LucideIcons.libraryBig), 'Books'),
      MinimalNavItem(Icon(LucideIcons.bookOpen), 'Reading'),
      MinimalNavItem(Icon(LucideIcons.settings), 'Settings'),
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
  ) => MinimalScaffold(
    maxWidth: MinimalLayout.contentWidth(context),
    padding: EdgeInsets.zero,
    topBar: MinimalAppBar(
      title: title,
      subtitle: '${books.length}',
      actions: [
        MinimalIconButton(
          Icon(LucideIcons.plus),
          semanticLabel: 'Add a book',
          onPressed: () => Navigator.of(context).push(
            MinimalPageRoute<void>(
              builder: (context) => BookForm(library: library, parent: title),
            ),
          ),
        ),
      ],
    ),
    body: books.isEmpty
        ? const MinimalEmptyState(
            icon: Icon(LucideIcons.bookOpen),
            title: Text('Nothing here yet'),
            body: Text('Books you add show up here.'),
          )
        : MinimalListSection(
            children: [
              for (final book in books)
                MinimalListTile(
                  title: Text(book.title),
                  subtitle: Text(book.author),
                  trailing: MinimalTag(
                    Text(book.status.label),
                    tone: book.status.tone,
                  ),
                  chevron: open == null,
                  selected: book == open,
                  onTap: open != null
                      ? () => library.select(book)
                      : () => Navigator.of(context).push(
                          MinimalPageRoute<void>(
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
  // An alert: a screen reader hears it ask, and a stray tap on the scrim
  // answers nothing.
  final sure = await showMinimalDialog<bool>(
    context,
    isAlert: true,
    builder: (context) => MinimalDialog(
      title: Text('Delete "${book.title}"?'),
      message: Text('It leaves your shelf. This cannot be undone.'),
      confirmLabel: Text('Delete'),
      cancelLabel: Text('Keep'),
      destructive: true,
    ),
  );
  if (sure != true || !context.mounted) return;
  library.delete(book);
  if (leave) Navigator.of(context).pop();
  showMinimalSnackBar(context, 'Deleted "${book.title}"');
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
      return MinimalScaffold(
        maxWidth: MinimalLayout.contentWidth(context),
        topBar: MinimalAppBar(
          title: book.title,
          parent: parent,
          actions: [
            MinimalIconButton(
              Icon(LucideIcons.pencil),
              semanticLabel: 'Edit',
              onPressed: () => Navigator.of(context).push(
                MinimalPageRoute<void>(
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
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            MinimalProperty(
              icon: Icon(LucideIcons.user),
              label: 'Author',
              value: book.author,
            ),
            MinimalProperty(
              icon: Icon(LucideIcons.circleDot),
              label: 'Status',
              value: book.status.label,
              tone: book.status.tone,
            ),
            MinimalProperty(
              icon: Icon(LucideIcons.calendar),
              label: 'Started',
              value: started == null
                  ? null
                  : RawWidgetsLocalizations.of(context)
                        .formatMediumDate(started),
              placeholder: 'Not yet',
            ),
            MinimalProperty(
              icon: Icon(LucideIcons.heart),
              label: 'Favourite',
              value: book.favourite ? 'Yes' : 'No',
            ),
          ],
        ),
        footer: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            MinimalButton(
              variant: MinimalButtonVariant.destructive,
              onPressed: () => deleteBook(context, library, book, leave: true),
              child: Text('Delete'),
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

  /// Whether the form stands beside the list (saving keeps it open) rather
  /// than on a page of its own (saving goes back).
  final bool beside;
  final String parent;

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
    showMinimalSnackBar(context, 'Saved "${book.title}"');
  }

  /// Puts every field back to the book as saved.
  void _revert(BuildContext context) {
    final book = widget.book!;
    MinimalForm.reset(context);
    _notes.text = book.notes;
    setState(() {
      _draft
        ..status = book.status
        ..started = book.started
        ..favourite = book.favourite;
    });
  }

  @override
  Widget build(BuildContext context) => MinimalForm(
    // Called once every field is fine, after each field's onSaved.
    onSubmitted: _save,
    child: MinimalScaffold(
      maxWidth: MinimalLayout.contentWidth(context),
      topBar: MinimalAppBar(
        title: widget.beside
            ? widget.book!.title
            : widget.book == null
            ? 'New book'
            : 'Edit',
        parent: widget.beside ? null : widget.parent,
        // Beside the list the open book's Delete stands in its bar; on a phone
        // the book's own page has it.
        actions: [
          if (widget.beside)
            MinimalIconButton(
              Icon(LucideIcons.trash2),
              semanticLabel: 'Delete',
              onPressed: () =>
                  deleteBook(context, widget.library, widget.book!),
            ),
        ],
      ),
      // The form column: every field at the column's width, 16 px apart.
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: MinimalSpacing.s16,
        children: [
          MinimalTextFormField(
            labelText: 'Title',
            required: true,
            initialValue: _draft.title,
            textCapitalization: TextCapitalization.words,
            validator: (value) =>
                (value ?? '').trim().isEmpty ? 'Enter the title' : null,
            onSaved: (value) => _draft.title = value!.trim(),
          ),
          MinimalTextFormField(
            labelText: 'Author',
            initialValue: _draft.author,
            textCapitalization: TextCapitalization.words,
            onSaved: (value) => _draft.author = value!.trim(),
          ),
          // Hairline rows stand together, rule to rule, so each row's words
          // stand midway between its rules.
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              MinimalSelect(
                labelText: 'Status',
                value: _draft.status.name,
                options: [
                  for (final status in Status.values)
                    MinimalSelectOption(status.name, status.label),
                ],
                onChanged: (value) =>
                    setState(() => _draft.status = Status.values.byName(value)),
              ),
              MinimalDatePicker(
                labelText: 'Started',
                mode: MinimalDatePickerMode.date,
                value: _draft.started,
                hintText: 'Not yet',
                lastDate: DateTime.now(),
                onChanged: (value) => setState(() => _draft.started = value),
              ),
            ],
          ),
          MinimalSwitch(
            label: Text('Favourite'),
            showLabel: true,
            value: _draft.favourite,
            onChanged: (value) => setState(() => _draft.favourite = value),
          ),
          MinimalTextArea(labelText: 'Notes', controller: _notes),
        ],
      ),
      footer: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        spacing: MinimalSpacing.s8,
        children: [
          if (widget.beside)
            Builder(
              builder: (context) => MinimalButton(
                variant: MinimalButtonVariant.secondary,
                onPressed: () => _revert(context),
                child: Text('Cancel'),
              ),
            ),
          // Under the form: submit checks every field, shows what is wrong
          // and moves focus to the first, or saves.
          Builder(
            builder: (context) => MinimalButton(
              onPressed: () => MinimalForm.submit(context),
              child: Text('Save'),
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
    builder: (context, _) => MinimalScaffold(
      maxWidth: MinimalLayout.contentWidth(context),
      topBar: const MinimalAppBar(title: 'Settings'),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: MinimalSpacing.s24,
        children: [
          MinimalFormField(
            labelText: 'Appearance',
            group: true,
            child: MinimalSegmentedButton<String>(
              segments: const [
                MinimalButtonSegment('system', Text('System')),
                MinimalButtonSegment('light', Text('Light')),
                MinimalButtonSegment('dark', Text('Dark')),
              ],
              value: library.brightness?.name ?? 'system',
              onChanged: (value) => value == 'system'
                  ? library.setAppearance(system: true)
                  : library.setAppearance(
                      brightness: Brightness.values.byName(value),
                    ),
            ),
          ),
          MinimalFormField(
            labelText: 'Palette',
            group: true,
            child: MinimalRadioGroup<RawNamedPalette>(
              value: library.palette,
              onChanged: (value) => library.setAppearance(palette: value),
              options: [
                for (final palette in Library.palettes)
                  MinimalRadioOption(
                    value: palette,
                    label: Text(palette.label),
                    secondary: MinimalPaletteSwatch(palette),
                  ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
