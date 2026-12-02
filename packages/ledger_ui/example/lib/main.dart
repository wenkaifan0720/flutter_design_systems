// Shelf, a reading list built on Ledger: one app you can copy. LedgerApp
// (by day, by night or as the device is, in Ledger's own book or the app's
// own colours), LedgerAppShell with three places (a tab bar along a
// phone's foot, a rail from 600 wide, the side bar from 1024), each keeping
// its own pages; the list of books with a pushed page for each, a form that
// checks its answers, a dialog popped with its answer, and the settings.
// Ledger's gallery, every part on a page of its own, is lib/gallery.dart:
// `flutter run -t lib/gallery.dart`.
import 'package:ledger_ui/ledger_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ledgerLoadFonts();
  runApp(ShelfApp(shelf: Shelf.sample()));
}

/// The shelf's count in the app's English: "1 book", "12 books".
String _bookCount(int n) => n == 1 ? '1 book' : '$n books';

/// The app: Ledger over the whole of it, in the reader's appearance and
/// palette.
class ShelfApp extends StatelessWidget {
  const ShelfApp({super.key, required this.shelf});

  final Shelf shelf;

  @override
  Widget build(BuildContext context) => ShelfScope(
    shelf: shelf,
    child: ListenableBuilder(
      listenable: shelf,
      builder: (context, _) => LedgerApp(
        currency: 'USD',
        title: 'Shelf',
        debugShowCheckedModeBanner: false,
        theme: LedgerThemeData.fromPalette(shelf.palette, Brightness.light),
        darkTheme: LedgerThemeData.fromPalette(shelf.palette, Brightness.dark),
        brightness: shelf.appearance.brightness,
        // Ledger's own words in its 30 languages (the app installs the
        // widgets' and the text selection menu's itself).
        supportedLocales: RawWidgetsLocalizations.supportedLocales,
        home: const ShelfShell(),
      ),
    ),
  );
}

/// The app's three places. Each keeps its own pages: a book opened from
/// Books stands beside the rail or the side bar, and back closes it.
class ShelfShell extends StatefulWidget {
  const ShelfShell({super.key});

  @override
  State<ShelfShell> createState() => _ShelfShellState();
}

class _ShelfShellState extends State<ShelfShell> {
  int _place = 0;

  @override
  Widget build(BuildContext context) => LedgerAppShell.branches(
    brand: Text('Shelf'),
    destinations: const [
      LedgerNavItem(Icon(LucideIcons.libraryBig), 'Books'),
      LedgerNavItem(Icon(LucideIcons.plus), 'Add'),
      LedgerNavItem(Icon(LucideIcons.settings), 'Settings'),
    ],
    selectedIndex: _place,
    onDestinationSelected: (place) => setState(() => _place = place),
    branches: [
      (context) => const BooksPage(),
      (context) => AddBookPage(onAdded: () => setState(() => _place = 0)),
      (context) => const SettingsPage(),
    ],
  );
}

/// The reading list: the year's goal, then every book, each opening its
/// own page.
class BooksPage extends StatelessWidget {
  const BooksPage({super.key});

  @override
  Widget build(BuildContext context) {
    final shelf = ShelfScope.of(context);
    final books = shelf.books;
    return LayoutBuilder(
      builder: (context, constraints) {
        // Where there is room for both, the list keeps its column and the
        // open book's form stands beside it; on a phone a row pushes the
        // book's page.
        final split = books.isNotEmpty && constraints.maxWidth >= splitWidth;
        final open = !split
            ? null
            : shelf.byId(shelf.selected ?? '') ?? books.first;
        final list = _list(context, shelf, books, open);
        if (open == null) return list;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(width: listWidth, child: list),
            Expanded(
              child: LedgerScreen.form(
                // Beside the list the open book's Delete stands in its bar;
                // on a phone the book's own page has it.
                topBar: LedgerTopBar(
                  title: Text(open.title),
                  actions: [
                    LedgerIconButton(
                      const Icon(LucideIcons.trash2),
                      semanticLabel: 'Delete book',
                      onPressed: () => deleteBook(context, open),
                    ),
                  ],
                ),
                body: BookForm(
                  key: ValueKey(open.id),
                  saveLabel: 'Save changes',
                  initial: open,
                  cancellable: true,
                  onSaved: (changed) {
                    shelf.put(changed);
                    LedgerToast.show(context, 'Saved “${changed.title}”');
                  },
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  /// The width from which the list and the open book stand side by side.
  static const double splitWidth = 720;

  /// The list's column beside the open book.
  static const double listWidth = 440;

  Widget _list(
    BuildContext context,
    Shelf shelf,
    List<Book> books,
    Book? open,
  ) {
    return LedgerScreen(
      topBar: const LedgerTopBar(title: Text('Books')),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: LedgerSpacing.s32,
        children: [
          LedgerSection(
            head: LedgerHead(
              Text('Reading goal for 2026'),
              note: Text('${shelf.finished} of ${shelf.goal} finished'),
            ),
            child: LedgerGauge(
              ratio: (shelf.finished / shelf.goal).clamp(0.0, 1.0),
              tick: false,
              startLabel: Text(_bookCount(0)),
              endLabel: Text(_bookCount(shelf.goal)),
              semanticLabel: 'Reading goal',
            ),
          ),
          if (books.isEmpty)
            const LedgerEmptyState(
              title: Text('No books yet'),
              body: Text('Books you add show here.'),
            )
          else
            LedgerSection(
              head: LedgerHead(Text(_bookCount(books.length))),
              child: LedgerRows(
                children: [
                  for (final book in books)
                    LedgerSwipeActions(
                      key: ValueKey(book.id),
                      trailing: [
                        LedgerSwipeAction(
                          'Delete',
                          icon: const Icon(LucideIcons.trash2),
                          tone: LedgerSwipeTone.destructive,
                          onPressed: () => deleteBook(context, book),
                        ),
                      ],
                      child: LedgerRow(
                        title: Text(book.title),
                        subtitle: Text(book.byline),
                        tag: book.status.mark,
                        // A page pushed on the Books place: the rail or the
                        // side bar stays beside it.
                        onTap: open != null
                            ? () => shelf.select(book.id)
                            : () => Navigator.of(context).push(
                                LedgerPageRoute<void>(
                                  builder: (context) => BookPage(id: book.id),
                                ),
                              ),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// One book: what the reader said about it, and the ways to change it or
/// delete it.
class BookPage extends StatelessWidget {
  const BookPage({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context) {
    final book = ShelfScope.of(context).byId(id);
    if (book == null) return const SizedBox.shrink();
    void edit() => Navigator.of(context).push(
      LedgerPageRoute<void>(
        builder: (context) => LedgerScreen.form(
          topBar: const LedgerTopBar(
            title: Text('Change book'),
            backLabel: 'Book',
          ),
          body: BookForm(
            saveLabel: 'Save changes',
            initial: book,
            onSaved: (changed) {
              ShelfScope.read(context).put(changed);
              Navigator.of(context).pop();
            },
          ),
        ),
      ),
    );
    // A record's page stands on the form's column, as its form does.
    return LedgerScreen.form(
      topBar: LedgerTopBar(title: Text(book.title), backLabel: 'Books'),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: LedgerSpacing.s32,
        children: [
          LedgerSection(
            head: const LedgerHead(Text('Details')),
            child: LedgerRows(
              children: [
                LedgerKeyValue(
                  Text('Author'),
                  Text(book.author.isEmpty ? 'Not given' : book.author),
                ),
                LedgerKeyValue(Text('Format'), Text(book.format.label)),
                LedgerKeyValue(Text('Status'), Text(book.status.label)),
                LedgerKeyValue(
                  Text('Favourite'),
                  Text(book.favourite ? 'Yes' : 'No'),
                ),
                LedgerKeyValue(
                  Text('Date started'),
                  Text(
                    book.started == null
                        ? 'Not given'
                        : LedgerFormat.date(
                            context,
                            book.started!,
                            showYear: true,
                          ),
                  ),
                ),
              ],
            ),
          ),
          LedgerButtonRow(
            children: [
              LedgerButton.filled(
                Text('Change book'),
                icon: const Icon(LucideIcons.pencil),
                expand: true,
                onPressed: edit,
              ),
              LedgerButton(
                Text('Delete book'),
                icon: const Icon(LucideIcons.trash2),
                expand: true,
                isDestructiveAction: true,
                onPressed: () async {
                  if (await deleteBook(context, book) && context.mounted) {
                    Navigator.of(context).pop();
                  }
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Asks before deleting [book]: the dialog is popped with the answer. Says
/// so in a toast once it is gone; returns whether it went.
Future<bool> deleteBook(BuildContext context, Book book) async {
  final shelf = ShelfScope.read(context);
  final delete = await LedgerDialog.show(
    context,
    title: 'Delete “${book.title}”?',
    body: 'It comes off your list. You cannot undo this.',
    type: LedgerDialogType.destructive,
    confirmLabel: 'Delete book',
    cancelLabel: 'Keep it',
  );
  if (delete != true) return false;
  shelf.remove(book.id);
  if (context.mounted) LedgerToast.show(context, 'Deleted “${book.title}”');
  return true;
}

/// The Add place: a new book's answers.
class AddBookPage extends StatelessWidget {
  const AddBookPage({super.key, required this.onAdded});

  /// Called once the book is on the list.
  final VoidCallback onAdded;

  @override
  Widget build(BuildContext context) => LedgerScreen.form(
    topBar: const LedgerTopBar(title: Text('Add a book')),
    body: BookForm(
      saveLabel: 'Save book',
      onSaved: (book) {
        ShelfScope.read(context).put(book);
        LedgerToast.show(context, 'Added “${book.title}”');
        onAdded();
      },
    ),
  );
}

/// The answers about a book. Saving checks them: a missing title is said
/// at the field, and the focus goes to it.
class BookForm extends StatefulWidget {
  const BookForm({
    super.key,
    required this.saveLabel,
    required this.onSaved,
    this.initial,
    this.cancellable = false,
  });

  final String saveLabel;

  /// Called with the book once its answers are fine.
  final ValueChanged<Book> onSaved;

  /// The book being changed; null for a new one.
  final Book? initial;

  /// Whether a Cancel stands beside Save, putting every answer back to the
  /// book as saved.
  final bool cancellable;

  @override
  State<BookForm> createState() => _BookFormState();
}

class _BookFormState extends State<BookForm> {
  late final _title = TextEditingController(text: widget.initial?.title);
  late final _author = TextEditingController(text: widget.initial?.author);
  final _titleFocus = FocusNode();
  late BookFormat _format = widget.initial?.format ?? BookFormat.paperback;
  late BookStatus _status = widget.initial?.status ?? BookStatus.toRead;
  late bool _favourite = widget.initial?.favourite ?? false;
  late DateTime? _started = widget.initial?.started;
  String? _titleError;

  @override
  void dispose() {
    _title.dispose();
    _author.dispose();
    _titleFocus.dispose();
    super.dispose();
  }

  // The form's check: each field's error in words, or null.
  String? _checkTitle(String title) =>
      title.trim().isEmpty ? 'Enter the book’s title' : null;

  void _save() {
    setState(() => _titleError = _checkTitle(_title.text));
    if (_titleError != null) {
      _titleFocus.requestFocus();
      return;
    }
    widget.onSaved(
      Book(
        id: widget.initial?.id ?? '${DateTime.now().microsecondsSinceEpoch}',
        title: _title.text.trim(),
        author: _author.text.trim(),
        format: _format,
        status: _status,
        favourite: _favourite,
        started: _started,
      ),
    );
  }

  void _revert() {
    final book = widget.initial;
    _title.text = book?.title ?? '';
    _author.text = book?.author ?? '';
    setState(() {
      _format = book?.format ?? BookFormat.paperback;
      _status = book?.status ?? BookStatus.toRead;
      _favourite = book?.favourite ?? false;
      _started = book?.started;
      _titleError = null;
    });
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: LedgerSpacing.s24,
    children: [
      LedgerTextField(
        labelText: 'Title',
        controller: _title,
        focusNode: _titleFocus,
        errorText: _titleError,
        isRequired: true,
        textInputAction: TextInputAction.next,
        onChanged: (_) {
          if (_titleError != null) setState(() => _titleError = null);
        },
      ),
      LedgerTextField(
        labelText: 'Author',
        helperText: 'Optional',
        controller: _author,
      ),
      LedgerSelect<BookFormat>(
        labelText: 'Format',
        value: _format,
        items: [
          for (final format in BookFormat.values)
            LedgerSelectItem(value: format, label: format.label),
        ],
        onChanged: (format) => setState(() => _format = format),
      ),
      // Labelled as the fields are: a section's rule here would stand under
      // the select's line as a second one.
      LedgerField(
        labelText: 'Status',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final status in BookStatus.values)
              LedgerRadio<BookStatus>(
                value: status,
                groupValue: _status,
                label: Text(status.label),
                onChanged: (status) =>
                    setState(() => _status = status ?? _status),
              ),
          ],
        ),
      ),
      LedgerToggleRow(
        title: Text('Favourite'),
        subtitle: Text('Favourites are marked in your list.'),
        value: _favourite,
        onChanged: (on) => setState(() => _favourite = on),
      ),
      LedgerDatePicker(
        labelText: 'Date started',
        value: _started,
        firstDate: DateTime(1900),
        lastDate: DateTime(2100),
        onChanged: (day) => setState(() => _started = day),
      ),
      if (widget.cancellable)
        Row(
          spacing: LedgerSpacing.s16,
          children: [
            Expanded(
              child: LedgerButton(
                Text('Cancel'),
                expand: true,
                onPressed: _revert,
              ),
            ),
            Expanded(
              child: LedgerButton.filled(
                Text(widget.saveLabel),
                expand: true,
                onPressed: _save,
              ),
            ),
          ],
        )
      else
        LedgerButton.filled(
          Text(widget.saveLabel),
          expand: true,
          onPressed: _save,
        ),
    ],
  );
}

/// The palettes Settings offers: Ledger's own book, and the app's own
/// Harbour (a Prussian seal on buff paper, by day and by lamplight), which
/// [LedgerThemeData.fromPalette] builds from its swatches.
const List<RawNamedPalette> shelfPalettes = [
  LedgerThemeData.defaultPalette,
  RawNamedPalette(
    id: 'harbour',
    label: 'Harbour',
    swatches: [Color(0xFF1F4E86), Color(0xFFECE2C8)],
    darkSwatches: [Color(0xFF6891CE), Color(0xFF0F1E33)],
  ),
];

/// The appearance, the palette and the year's goal.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final shelf = ShelfScope.of(context);
    return LedgerScreen.form(
      topBar: const LedgerTopBar(title: Text('Settings')),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: LedgerSpacing.s32,
        children: [
          LedgerField(
            labelText: 'Appearance',
            note: Text('System follows your device.'),
            child: LedgerToggleGroup<Appearance>(
              semanticLabel: 'Appearance',
              options: Appearance.values,
              selected: {shelf.appearance},
              labelOf: (appearance) => appearance.label,
              onSelectionChanged: (chosen) => shelf.appearance = chosen.first,
            ),
          ),
          // Ledger's own book and the app's own colours, each by its slip
          // (LedgerPaletteSwatch: its seal on its paper, as they show now) and
          // its name; an app stores the id.
          LedgerSection(
            head: const LedgerHead(
              Text('Colour'),
              note: Text('Seal and paper'),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final palette in shelfPalettes)
                  LedgerRadio<String>(
                    value: palette.id,
                    groupValue: shelf.palette.id,
                    label: Text(palette.label),
                    leading: LedgerPaletteSwatch(palette),
                    onChanged: (id) => shelf.palette = shelfPalettes.firstWhere(
                      (palette) => palette.id == id,
                    ),
                  ),
              ],
            ),
          ),
          LedgerSlider(
            label: Text('Books to finish this year'),
            value: shelf.goal.toDouble(),
            min: 4,
            max: 52,
            divisions: 48,
            // The figure in the amount face, its word after it (the goal is
            // never one book).
            format: (goal) => LedgerFormat.count(context, goal.round()),
            unit: 'books',
            onChanged: (goal) => shelf.goal = goal.round(),
          ),
        ],
      ),
    );
  }
}

// The app's state: the books, and how the reader likes the app.

enum BookStatus {
  toRead('To read'),
  reading('Reading'),
  done('Done');

  const BookStatus(this.label);

  final String label;

  /// Its mark in the list, a ringed word: in the green while it is read,
  /// in the faint ink while it waits and once it is done.
  Widget get mark => switch (this) {
    toRead => LedgerTag(Text(label)),
    reading => LedgerTag(Text(label), tone: LedgerTagTone.unread),
    done => LedgerTag(Text(label)),
  };
}

enum BookFormat {
  paperback('Paperback'),
  hardback('Hardback'),
  ebook('Ebook'),
  audiobook('Audiobook');

  const BookFormat(this.label);

  final String label;
}

enum Appearance {
  light('Light', Brightness.light),
  dark('Dark', Brightness.dark),
  system('System', null);

  const Appearance(this.label, this.brightness);

  final String label;

  /// What the host pins; null follows the device.
  final Brightness? brightness;
}

@immutable
class Book {
  const Book({
    required this.id,
    required this.title,
    this.author = '',
    this.format = BookFormat.paperback,
    this.status = BookStatus.toRead,
    this.favourite = false,
    this.started,
  });

  final String id;
  final String title;
  final String author;
  final BookFormat format;
  final BookStatus status;
  final bool favourite;
  final DateTime? started;

  /// The line under the title in the list.
  String get byline => [
    if (author.isEmpty) 'Author not given' else author,
    if (favourite) 'Favourite',
  ].join(' · ');
}

/// The reading list and the reader's settings, kept while the app runs.
class Shelf extends ChangeNotifier {
  Shelf(this._books);

  Shelf.sample()
    : this([
        Book(
          id: '1',
          title: 'Middlemarch',
          author: 'George Eliot',
          status: BookStatus.reading,
          started: DateTime(2026, 10, 2),
        ),
        const Book(
          id: '2',
          title: 'The Left Hand of Darkness',
          author: 'Ursula K. Le Guin',
          status: BookStatus.done,
          favourite: true,
        ),
        const Book(
          id: '3',
          title: 'Pride and Prejudice',
          author: 'Jane Austen',
          format: BookFormat.hardback,
          status: BookStatus.done,
        ),
        const Book(id: '4', title: 'Beloved', author: 'Toni Morrison'),
        const Book(
          id: '5',
          title: 'Things Fall Apart',
          author: 'Chinua Achebe',
          format: BookFormat.audiobook,
        ),
        Book(
          id: '6',
          title: 'Stoner',
          author: 'John Williams',
          status: BookStatus.done,
          favourite: true,
          started: DateTime(2026, 9, 2),
        ),
        Book(
          id: '7',
          title: 'The Remains of the Day',
          author: 'Kazuo Ishiguro',
          format: BookFormat.hardback,
          status: BookStatus.reading,
          started: DateTime(2026, 11, 18),
        ),
        Book(
          id: '8',
          title: 'Pachinko',
          author: 'Min Jin Lee',
          format: BookFormat.ebook,
          status: BookStatus.reading,
          started: DateTime(2026, 11, 3),
        ),
        Book(
          id: '9',
          title: 'Piranesi',
          author: 'Susanna Clarke',
          format: BookFormat.hardback,
          status: BookStatus.done,
          favourite: true,
          started: DateTime(2026, 7, 14),
        ),
        const Book(
          id: '10',
          title: 'The Overstory',
          author: 'Richard Powers',
          format: BookFormat.audiobook,
        ),
        const Book(
          id: '11',
          title: 'A Gentleman in Moscow',
          author: 'Amor Towles',
        ),
        const Book(
          id: '12',
          title: 'Never Let Me Go',
          author: 'Kazuo Ishiguro',
          format: BookFormat.ebook,
        ),
        const Book(
          id: '13',
          title: 'Gilead',
          author: 'Marilynne Robinson',
          format: BookFormat.hardback,
        ),
      ]);

  final List<Book> _books;

  List<Book> get books => List.unmodifiable(_books);

  int get finished => _books.where((b) => b.status == BookStatus.done).length;

  Book? byId(String id) => _books.where((b) => b.id == id).firstOrNull;

  /// Adds [book], or puts it in place of the book with its id.
  void put(Book book) {
    final at = _books.indexWhere((b) => b.id == book.id);
    if (at < 0) {
      _books.insert(0, book);
    } else {
      _books[at] = book;
    }
    notifyListeners();
  }

  /// The id of the book open beside the list, where the window has room for
  /// both; null opens the first.
  String? get selected => _selected;
  String? _selected;

  void select(String id) {
    _selected = id;
    notifyListeners();
  }

  void remove(String id) {
    _books.removeWhere((b) => b.id == id);
    if (_selected == id) _selected = null;
    notifyListeners();
  }

  int get goal => _goal;
  int _goal = 12;
  set goal(int value) {
    _goal = value;
    notifyListeners();
  }

  Appearance get appearance => _appearance;
  Appearance _appearance = Appearance.system;
  set appearance(Appearance value) {
    _appearance = value;
    notifyListeners();
  }

  RawNamedPalette get palette => _palette;
  RawNamedPalette _palette = LedgerThemeData.defaultPalette;
  set palette(RawNamedPalette value) {
    _palette = value;
    notifyListeners();
  }
}

/// Puts the [Shelf] within reach of every page.
class ShelfScope extends InheritedNotifier<Shelf> {
  const ShelfScope({super.key, required Shelf shelf, required super.child})
    : super(notifier: shelf);

  /// The shelf, rebuilding [context] as it changes.
  static Shelf of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ShelfScope>()!.notifier!;

  /// The shelf, to change it from a callback.
  static Shelf read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<ShelfScope>()!.notifier!;
}
