// Shelf, a reading list built on Material Expressive: one app you can copy.
// ExpressiveApp (by day, by night or as the device is, in Expressive's
// Baseline or the app's own teal), ExpressiveAppShell with three places (the
// navigation bar along a phone's foot, the rail from 600 wide and the
// expanded rail from 1200), each keeping its own pages; the list of books
// with a pushed page for each, a form that checks its answers, a dialog
// popped with its answer, and the settings. The gallery, every component on
// a page of its own, is lib/gallery.dart: `flutter run -t lib/gallery.dart`.
import 'package:material_expressive_ui/material_expressive_ui.dart';
import 'package:material_expressive_ui/material_expressive_host.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await expressiveLoadFonts();
  runApp(ShelfApp(shelf: Shelf.sample()));
}

// The palettes

/// Shelf's seeds by palette id: none for Expressive's own (Baseline), a teal
/// for Shelf's own.
const Map<String, Color> _seeds = {'teal': Color(0xFF00695C)};

/// [palette]'s theme in [brightness]: Expressive's own, or one grown from
/// Shelf's seed (Material's tonal scheme round it).
ExpressiveThemeData shelfTheme(RawNamedPalette palette, Brightness brightness) {
  final seed = _seeds[palette.id];
  return seed == null
      ? ExpressiveThemeData.baseline(brightness)
      : ExpressiveThemeData.from(seed: seed, brightness: brightness);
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
    // The primary, then the surface it stands on: what the swatch draws.
    swatches: [day.primary, day.surface],
    darkSwatches: [night.primary, night.surface],
  );
}

/// The palettes the settings offer, Expressive's own first.
final List<RawNamedPalette> shelfPalettes = [
  _named('baseline', 'Baseline'),
  _named('teal', 'Teal'),
];

/// The app: Expressive over the whole of it, in the reader's appearance and
/// palette.
class ShelfApp extends StatelessWidget {
  const ShelfApp({super.key, required this.shelf});

  final Shelf shelf;

  @override
  Widget build(BuildContext context) => ShelfScope(
    shelf: shelf,
    child: ListenableBuilder(
      listenable: shelf,
      // The one mount: the theme by day and by night (springing between
      // them and between palettes), the ground, the snackbars, Expressive's
      // page route, and every part's words (ui_core's shared labels in 30
      // languages, and Material's pickers and fields in each of them).
      builder: (context, _) => ExpressiveApp(
        title: 'Shelf',
        debugShowCheckedModeBanner: false,
        supportedLocales: RawWidgetsLocalizations.supportedLocales,
        theme: shelfTheme(shelf.palette, Brightness.light),
        darkTheme: shelfTheme(shelf.palette, Brightness.dark),
        brightness: shelf.appearance.brightness,
        home: const ShelfShell(),
      ),
    ),
  );
}

/// The app's three places. Each keeps its own pages: a book opened from
/// Books stands beside the rail, and back closes it.
class ShelfShell extends StatefulWidget {
  const ShelfShell({super.key});

  @override
  State<ShelfShell> createState() => _ShelfShellState();
}

class _ShelfShellState extends State<ShelfShell> {
  int _place = 0;

  @override
  Widget build(BuildContext context) => ExpressiveAppShell.branches(
    destinations: const [
      ExpressiveNavItem(Icon(ExpressiveSymbols.book), Text('Books')),
      ExpressiveNavItem(Icon(ExpressiveSymbols.add), Text('Add')),
      ExpressiveNavItem(Icon(ExpressiveSymbols.settings), Text('Settings')),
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

/// A page's column: the width a list or a form reads at, from the page's
/// start, where the app bar's title stands.
class ShelfColumn extends StatelessWidget {
  const ShelfColumn({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.topStart,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 640),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: ExpressiveSpacing.s24,
        children: children,
      ),
    ),
  );
}

/// A part's name over it, in the title type.
class ShelfHeading extends StatelessWidget {
  const ShelfHeading(this.text, {super.key, this.note});

  final String text;

  /// A line under the name.
  final String? note;

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: ExpressiveSpacing.s4,
      children: [
        Semantics(
          header: true,
          child: Text(
            text,
            style: t.type.titleMedium.copyWith(color: t.colors.onSurface),
          ),
        ),
        if (note case final note?)
          Text(
            note,
            style: t.type.bodyMedium.copyWith(color: t.colors.onSurfaceVariant),
          ),
      ],
    );
  }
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
              child: ExpressiveScaffold(
                // Beside the list the open book's Delete stands in its bar;
                // on a phone the book's own page has it.
                topBar: ExpressiveAppBar(
                  title: Text(open.title),
                  actions: [
                    ExpressiveIconButton(
                      Icon(ExpressiveSymbols.delete),
                      tooltip: 'Delete book',
                      onPressed: () => deleteBook(context, open),
                    ),
                  ],
                ),
                body: ShelfColumn(
                  children: [
                    BookForm(
                      key: ValueKey(open.id),
                      saveLabel: 'Save changes',
                      initial: open,
                      cancellable: true,
                      onSaved: (changed) {
                        shelf.put(changed);
                        showExpressiveSnackBar(
                          context,
                          'Saved “${changed.title}”',
                        );
                      },
                    ),
                  ],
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
    return ExpressiveScaffold(
      topBar: const ExpressiveAppBar(title: Text('Books')),
      body: ShelfColumn(
        children: [
          ShelfHeading(
            'Reading goal for 2026',
            note: '${shelf.finished} of ${shelf.goal} finished',
          ),
          ExpressiveLinearProgressIndicator(
            value: (shelf.finished / shelf.goal).clamp(0.0, 1.0),
            expand: true,
            semanticLabel: 'Reading goal',
          ),
          if (books.isEmpty)
            const ExpressiveEmptyState(
              icon: Icon(ExpressiveSymbols.book),
              title: Text('No books yet'),
              body: Text('Books you add show here.'),
            )
          else
            ExpressiveListSection(
              header: Text(
                books.length == 1 ? '1 book' : '${books.length} books',
              ),
              children: [
                for (final book in books)
                  if (open != null)
                    ExpressiveListTile.selectable(
                      key: ValueKey(book.id),
                      title: Text(book.title),
                      subtitle: Text(book.byline),
                      trailing: book.status.tag,
                      selected: book.id == open.id,
                      onTap: () => shelf.select(book.id),
                    )
                  else
                    ExpressiveListTile(
                      key: ValueKey(book.id),
                      title: Text(book.title),
                      subtitle: Text(book.byline),
                      trailing: book.status.tag,
                      // A page pushed on the Books place: the rail stays
                      // beside it.
                      onTap: open != null
                          ? () => shelf.select(book.id)
                          : () => Navigator.of(context).push(
                              ExpressivePageRoute<void>(
                                builder: (context) => BookPage(id: book.id),
                              ),
                            ),
                    ),
              ],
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
    final colors = context.expressiveTheme.colors;
    void edit() => Navigator.of(context).push(
      ExpressivePageRoute<void>(
        builder: (context) => ExpressiveScaffold(
          topBar: const ExpressiveAppBar(title: Text('Change book')),
          body: ShelfColumn(
            children: [
              BookForm(
                saveLabel: 'Save changes',
                initial: book,
                onSaved: (changed) {
                  ShelfScope.read(context).put(changed);
                  Navigator.of(context).pop();
                },
              ),
            ],
          ),
        ),
      ),
    );
    return ExpressiveScaffold(
      topBar: ExpressiveAppBar(title: Text(book.title)),
      body: ShelfColumn(
        children: [
          ExpressiveDescriptionList(
            items: [
              ExpressiveDescriptionItem(
                Text('Author'),
                Text(book.author.isEmpty ? 'Not given' : book.author),
              ),
              ExpressiveDescriptionItem(
                Text('Format'),
                Text(book.format.label),
              ),
              ExpressiveDescriptionItem(
                Text('Status'),
                Text(book.status.label),
              ),
              ExpressiveDescriptionItem(
                Text('Favourite'),
                Text(book.favourite ? 'Yes' : 'No'),
              ),
              ExpressiveDescriptionItem(
                Text('Date started'),
                Text(
                  book.started == null
                      ? 'Not given'
                      : RawWidgetsLocalizations.of(context)
                            .formatMediumDate(book.started!),
                ),
              ),
            ],
          ),
          Wrap(
            spacing: ExpressiveSpacing.s12,
            runSpacing: ExpressiveSpacing.s12,
            children: [
              ExpressiveFilledButton(
                icon: Icon(ExpressiveSymbols.edit),
                onPressed: edit,
                child: Text('Change book'),
              ),
              // A destructive act in the error container (Material's
              // guidance), apart from the primary act beside it.
              ExpressiveFilledButton.tonal(
                icon: Icon(ExpressiveSymbols.delete),
                style: ExpressiveFilledButton.styleFrom(
                  backgroundColor: colors.errorContainer,
                  foregroundColor: colors.onErrorContainer,
                ),
                onPressed: () async {
                  if (await deleteBook(context, book) && context.mounted) {
                    Navigator.of(context).pop();
                  }
                },
                child: Text('Delete book'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Asks before deleting [book]: the dialog is popped with the answer. Says
/// so in a snackbar once it is gone; returns whether it went.
Future<bool> deleteBook(BuildContext context, Book book) async {
  final shelf = ShelfScope.read(context);
  final delete = await showExpressiveDialog<bool>(
    context: context,
    builder: (context) => ExpressiveDialog(
      title: Text('Delete “${book.title}”?'),
      text: Text('It comes off your list. You cannot undo this.'),
      actions: const [
        ExpressiveDialogAction(Text('Keep it'), value: false),
        ExpressiveDialogAction(
          Text('Delete book'),
          value: true,
          isDestructiveAction: true,
        ),
      ],
    ),
  );
  if (delete != true) return false;
  shelf.remove(book.id);
  if (context.mounted) {
    showExpressiveSnackBar(context, 'Deleted “${book.title}”');
  }
  return true;
}

/// The Add place: a new book's answers.
class AddBookPage extends StatelessWidget {
  const AddBookPage({super.key, required this.onAdded});

  /// Called once the book is on the list.
  final VoidCallback onAdded;

  @override
  Widget build(BuildContext context) => ExpressiveScaffold(
    topBar: const ExpressiveAppBar(title: Text('Add a book')),
    body: ShelfColumn(
      children: [
        BookForm(
          saveLabel: 'Save book',
          onSaved: (book) {
            ShelfScope.read(context).put(book);
            showExpressiveSnackBar(context, 'Added “${book.title}”');
            onAdded();
          },
        ),
      ],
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
  final ValueChanged<Book> onSaved;

  /// The book being changed; null adds one.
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
    spacing: ExpressiveSpacing.s24,
    children: [
      ExpressiveTextField(
        labelText: 'Title',
        controller: _title,
        focusNode: _titleFocus,
        errorText: _titleError,
        textInputAction: TextInputAction.next,
        onChanged: (_) {
          if (_titleError != null) setState(() => _titleError = null);
        },
      ),
      ExpressiveTextField(
        labelText: 'Author',
        helperText: 'Optional',
        controller: _author,
      ),
      ExpressiveSelect<BookFormat>(
        labelText: 'Format',
        value: _format,
        options: [
          for (final format in BookFormat.values)
            ExpressiveSelectOption(format, format.label),
        ],
        onChanged: (format) => setState(() => _format = format),
      ),
      ShelfPart(
        heading: const ShelfHeading('Status'),
        child: ExpressiveRadioGroup<BookStatus>(
          semanticLabel: 'Status',
          contentPadding: EdgeInsets.zero,
          value: _status,
          options: [
            for (final status in BookStatus.values)
              ExpressiveRadioOption(value: status, label: Text(status.label)),
          ],
          onChanged: (status) => setState(() => _status = status),
        ),
      ),
      ExpressiveSwitchRow(
        label: Text('Favourite'),
        supportingText: Text('Favourites are marked in your list.'),
        contentPadding: EdgeInsets.zero,
        value: _favourite,
        onChanged: (on) => setState(() => _favourite = on),
      ),
      ExpressiveDockedDatePicker(
        label: 'Date started',
        value: _started,
        firstDate: DateTime(1900),
        lastDate: DateTime(2100),
        onChanged: (day) => setState(() => _started = day),
      ),
      if (widget.cancellable)
        Row(
          spacing: ExpressiveSpacing.s16,
          children: [
            Expanded(
              child: ExpressiveOutlinedButton(
                expand: true,
                onPressed: _revert,
                child: Text('Cancel'),
              ),
            ),
            Expanded(
              child: ExpressiveFilledButton(
                expand: true,
                onPressed: _save,
                child: Text(widget.saveLabel),
              ),
            ),
          ],
        )
      else
        ExpressiveFilledButton(
          expand: true,
          onPressed: _save,
          child: Text(widget.saveLabel),
        ),
    ],
  );
}

/// The appearance, the palette and the year's goal.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final shelf = ShelfScope.of(context);
    return ExpressiveScaffold(
      topBar: const ExpressiveAppBar(title: Text('Settings')),
      body: ShelfColumn(
        children: [
          // Each heading stands with its control, the parts 24 apart.
          ShelfPart(
            heading: const ShelfHeading(
              'Appearance',
              note: 'System follows your device.',
            ),
            child: ExpressiveSegmentedButton<Appearance>(
              segments: [
                for (final appearance in Appearance.values)
                  ExpressiveButtonSegment(appearance, Text(appearance.label)),
              ],
              value: shelf.appearance,
              onChanged: (appearance) => shelf.appearance = appearance,
            ),
          ),
          // The app's palettes, Expressive's own first, each by its swatch as
          // it shows now and its name; an app stores the id.
          ShelfPart(
            heading: const ShelfHeading('Colour'),
            child: ExpressiveRadioGroup<String>(
              semanticLabel: 'Colour',
              contentPadding: EdgeInsets.zero,
              value: shelf.palette.id,
              options: [
                for (final palette in shelfPalettes)
                  ExpressiveRadioOption(
                    value: palette.id,
                    label: Text(palette.label),
                    leading: ExpressivePaletteSwatch(palette),
                  ),
              ],
              onChanged: (id) => shelf.palette = shelfPalettes.firstWhere(
                (palette) => palette.id == id,
              ),
            ),
          ),
          ShelfPart(
            heading: ShelfHeading(
              'Books to finish this year',
              note: '${shelf.goal} books',
            ),
            child: ExpressiveSlider(
              value: shelf.goal.toDouble(),
              min: 4,
              max: 52,
              semanticLabel: 'Books to finish this year',
              onChanged: (goal) => shelf.goal = goal.round(),
            ),
          ),
        ],
      ),
    );
  }
}

/// A heading over its control, 8 apart.
class ShelfPart extends StatelessWidget {
  const ShelfPart({super.key, required this.heading, required this.child});

  final Widget heading;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: ExpressiveSpacing.s8,
    children: [heading, child],
  );
}

// The app's state: the books, and how the reader likes the app.

enum BookStatus {
  toRead('To read'),
  reading('Reading'),
  done('Done');

  const BookStatus(this.label);

  final String label;

  /// Its tag in the list: the palette's own while it is read; outlined while
  /// it waits and once it is done, statuses at rest.
  Widget get tag => switch (this) {
    reading => ExpressiveTag(Text(label), tone: ExpressiveTone.primary),
    toRead || done => ExpressiveTag(Text(label)),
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
  RawNamedPalette _palette = shelfPalettes.first;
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
