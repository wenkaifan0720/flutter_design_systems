// Shelf: a small reading list on Gloss, the whole app in one file. The host
// over the navigator (light, dark or the platform's, the palette, and the
// toasts), the app shell with three places and its one act, a list with a
// pushed detail and its actions (a swipe, and the row's "…" menu for a
// pointer and the keys), a form with validation and a date, a dialog popped
// with its answer, and settings with two palettes, Gloss's own and one of
// Shelf's. Copy it, rename it, and grow it.

import 'package:gloss_ui/gloss_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await glossLoadFonts(); // the bundled face, before the first frame
  runApp(ShelfApp());
}

// The data

enum Status {
  wanted('Want to read', GlossTagTone.neutral),
  reading('Reading', GlossTagTone.accent),
  finished('Finished', GlossTagTone.success);

  const Status(this.label, this.tone);

  final String label;
  final GlossTagTone tone;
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
  /// it again there.
  RawNamedPalette palette = shelfPalettes.first;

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

// The palettes

/// Shelf's gels by palette id: none for Gloss's own (jade), a plum for
/// Shelf's own.
const Map<String, Color> _gels = {'plum': Color(0xFF7A3E8E)};

/// [palette]'s theme in [brightness]: Gloss's own, or one moulded in Shelf's
/// gel.
GlossThemeData shelfTheme(RawNamedPalette palette, Brightness brightness) {
  final gel = _gels[palette.id];
  return gel == null
      ? GlossThemeData.jade(brightness)
      : GlossThemeData.from(gel: gel, brightness: brightness);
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
    // The gel, then the page it stands on: what the swatch draws.
    swatches: [day.jade, day.page],
    darkSwatches: [night.jade, night.page],
  );
}

/// The palettes the settings offer, Gloss's own first.
final List<RawNamedPalette> shelfPalettes = [
  _named('jade', 'Jade'),
  _named('plum', 'Plum'),
];

// The app

class ShelfApp extends StatelessWidget {
  ShelfApp({super.key});

  final Library library = Library();

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: library,
    // The one mount: the theme by day and by night (easing between them and
    // between palettes), the porcelain page, the toasts, Gloss's push for
    // every page, and every part's words (ui_core's shared labels in 30
    // languages: on a device in one of them the parts' words and dates follow
    // it, and Arabic or Hebrew reads right to left).
    builder: (context, _) => GlossApp(
      title: 'Shelf',
      debugShowCheckedModeBanner: false,
      supportedLocales: RawWidgetsLocalizations.supportedLocales,
      theme: shelfTheme(library.palette, Brightness.light),
      darkTheme: shelfTheme(library.palette, Brightness.dark),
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

  // Each place's navigator, so the act can open the form in Books.
  final _navigators = [for (var i = 0; i < 3; i++) GlobalKey<NavigatorState>()];

  void _add() {
    setState(() => _place = 0);
    _navigators.first.currentState?.push(
      GlossPageRoute<void>(
        builder: (context) => BookForm(library: widget.library),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => GlossAppShell(
    header: const GlossBrand('Shelf'),
    // The app's one act: a gel key in the bar, under the name on the rail,
    // a worded key in the sidebar.
    action: GlossActKey(
      icon: const Icon(LucideIcons.plus),
      label: 'Add a book',
      onPressed: _add,
    ),
    destinations: const [
      GlossDestination(
        label: Text('Books'),
        icon: Icon(LucideIcons.libraryBig),
      ),
      GlossDestination(
        label: Text('Reading'),
        icon: Icon(LucideIcons.bookOpen),
      ),
      GlossDestination(
        label: Text('Settings'),
        icon: Icon(LucideIcons.settings),
      ),
    ],
    selectedIndex: _place,
    onDestinationSelected: (index) => setState(() => _place = index),
    navigatorKeys: _navigators,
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
      final theme = GlossTheme.of(context);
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
          final list = _list(context, theme, books, open);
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
    GlossThemeData theme,
    List<Book> books,
    Book? open,
  ) => GlossScreen(
    topBar: GlossTopBar(title: Text(only?.label ?? 'Books'), large: true),
    body: books.isEmpty
        ? Padding(
            padding: const EdgeInsets.symmetric(vertical: GlossSpacing.huge),
            child: Text(
              'Nothing here yet. Books you add show up here.',
              textAlign: TextAlign.center,
              style: theme.textTheme.secondary,
            ),
          )
        : GlossWell(
            header: books.length == 1 ? '1 book' : '${books.length} books',
            children: [
              for (final book in books)
                BookRow(
                  library: library,
                  book: book,
                  beside: open != null,
                  selected: book == open,
                ),
            ],
          ),
  );
}

/// A book's row. Its actions: a swipe is touch's shortcut to Delete, and
/// from the rail's width up, where a pointer is likely and the row has room
/// beside its tag, its "…" menu holds the same for a pointer and the keys.
/// Beside the open book the row keeps to its tag and the open book's top bar
/// holds that menu; on a phone the book's own page has Delete too.
class BookRow extends StatelessWidget {
  const BookRow({
    super.key,
    required this.library,
    required this.book,
    this.beside = false,
    this.selected = false,
  });

  final Library library;
  final Book book;

  /// Whether the book opens beside the list rather than on a page of its own.
  final bool beside;

  /// Whether this is the book open beside the list.
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final tag = GlossTag(Text(book.status.label), tone: book.status.tone);
    final wide =
        MediaQuery.sizeOf(context).width >= GlossMetrics.railBreakpoint;
    return GlossSwipeRow(
      endActions: [
        GlossSwipeAction(
          label: const Text('Delete'),
          isDestructiveAction: true,
          onPressed: () => deleteBook(context, library, book),
        ),
      ],
      child: GlossListTile(
        // A book's glyph, a star on a favourite: an avatar's initials are for
        // people's names.
        leading: book.favourite
            ? const Icon(LucideIcons.star, semanticLabel: 'Favourite')
            : const Icon(LucideIcons.bookOpen),
        title: Text(book.title),
        subtitle: Text(book.author),
        trailing: !wide || beside
            ? tag
            : Row(
                mainAxisSize: MainAxisSize.min,
                spacing: GlossSpacing.small,
                children: [
                  tag,
                  GlossMenu(
                    alignEnd: true,
                    items: [
                      GlossMenuItem(
                        label: const Text('Delete'),
                        icon: const Icon(LucideIcons.trash2),
                        isDestructiveAction: true,
                        onPressed: () => deleteBook(context, library, book),
                      ),
                    ],
                    builder: (context, toggle, open) => GlossIconButton.plain(
                      icon: const Icon(LucideIcons.ellipsis),
                      tooltip: 'More',
                      onPressed: toggle,
                    ),
                  ),
                ],
              ),
        selected: selected,
        onTap: beside
            ? () => library.select(book)
            : () => Navigator.of(context).push(
                GlossPageRoute<void>(
                  builder: (context) => BookPage(library: library, book: book),
                ),
              ),
      ),
    );
  }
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
  final sure = await showGlossDialog<bool>(
    context: context,
    builder: (context) => GlossDialog(
      title: Text('Delete "${book.title}"?'),
      content: const Text('It leaves your shelf. This cannot be undone.'),
      actions: [
        GlossDialogAction(
          label: const Text('Keep'),
          onPressed: () => Navigator.of(context).pop(false),
        ),
        GlossDialogAction(
          label: const Text('Delete'),
          isDestructiveAction: true,
          onPressed: () => Navigator.of(context).pop(true),
        ),
      ],
    ),
  );
  if (sure != true || !context.mounted) return;
  library.delete(book);
  if (leave) Navigator.of(context).pop();
  showGlossToast(context, Text('Deleted "${book.title}"'));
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
      return GlossScreen(
        topBar: GlossTopBar(
          title: Text(book.title),
          leading: GlossTopBar.autoLeading(context),
          actions: [
            GlossIconButton(
              icon: const Icon(LucideIcons.pencil),
              tooltip: 'Edit',
              onPressed: () => Navigator.of(context).push(
                GlossPageRoute<void>(
                  builder: (context) => BookForm(library: library, book: book),
                ),
              ),
            ),
          ],
        ),
        body: GlossWell(
          children: [
            GlossListTile(
              title: const Text('Author'),
              value: Text(book.author),
            ),
            GlossListTile(
              title: const Text('Status'),
              trailing: GlossTag(
                Text(book.status.label),
                tone: book.status.tone,
              ),
            ),
            GlossListTile(
              title: const Text('Started'),
              value: Text(
                started == null
                    ? 'Not yet'
                    : GlossFormat.mediumDate(context, started),
              ),
            ),
            GlossListTile(
              title: const Text('Favourite'),
              value: Text(book.favourite ? 'Yes' : 'No'),
            ),
          ],
        ),
        footer: GlossButton(
          isDestructiveAction: true,
          onPressed: () => deleteBook(context, library, book, leave: true),
          child: const Text('Delete'),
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
  // Quiet until the first save; after a save that fails, each error clears
  // as its field is put right.
  var _check = AutovalidateMode.disabled;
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
    if (!form.validate()) {
      setState(() => _check = AutovalidateMode.onUserInteraction);
      return;
    }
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
    showGlossToast(context, Text('Saved "${book.title}"'));
  }

  /// Puts every field back to the book as saved.
  void _revert() {
    final book = widget.book!;
    _form.currentState!.reset();
    _notes.text = book.notes;
    setState(() {
      _check = AutovalidateMode.disabled;
      _draft
        ..status = book.status
        ..started = book.started
        ..favourite = book.favourite;
    });
  }

  @override
  Widget build(BuildContext context) => GlossScreen(
    topBar: GlossTopBar(
      title: Text(
        widget.beside
            ? widget.book!.title
            : widget.book == null
            ? 'New book'
            : 'Edit',
      ),
      leading: widget.beside ? null : GlossTopBar.autoLeading(context),
      // Beside the list the open book's "…" menu holds Delete for a pointer
      // and the keys; its row keeps to its tag.
      actions: [
        if (widget.beside)
          GlossMenu(
            alignEnd: true,
            items: [
              GlossMenuItem(
                label: const Text('Delete'),
                icon: const Icon(LucideIcons.trash2),
                isDestructiveAction: true,
                onPressed: () =>
                    deleteBook(context, widget.library, widget.book!),
              ),
            ],
            builder: (context, toggle, open) => GlossIconButton.plain(
              icon: const Icon(LucideIcons.ellipsis),
              tooltip: 'More',
              onPressed: toggle,
            ),
          ),
      ],
    ),
    body: Form(
      key: _form,
      autovalidateMode: _check,
      // Every field at the column's width, 16 apart.
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: GlossSpacing.regular,
        children: [
          GlossTextFormField(
            labelText: 'Title',
            initialValue: _draft.title,
            textInputAction: TextInputAction.next,
            validator: (value) =>
                (value ?? '').trim().isEmpty ? 'Enter the title' : null,
            onSaved: (value) => _draft.title = value!.trim(),
          ),
          GlossTextFormField(
            labelText: 'Author',
            initialValue: _draft.author,
            onSaved: (value) => _draft.author = value!.trim(),
          ),
          GlossSelect<Status>(
            labelText: 'Status',
            value: _draft.status,
            items: [
              for (final status in Status.values)
                GlossSelectItem(value: status, label: Text(status.label)),
            ],
            onChanged: (value) => setState(() => _draft.status = value),
          ),
          GlossDatePicker(
            labelText: 'Started',
            hintText: 'Not yet',
            value: _draft.started,
            firstDate: DateTime(1900),
            lastDate: DateTime.now(),
            onChanged: (value) => setState(() => _draft.started = value),
          ),
          GlossWell(
            children: [
              // The row names its switch: one control, as SwitchListTile is.
              GlossListTile(
                title: const Text('Favourite'),
                trailing: GlossSwitch(
                  value: _draft.favourite,
                  onChanged: (value) =>
                      setState(() => _draft.favourite = value),
                ),
              ),
            ],
          ),
          GlossTextArea(labelText: 'Notes', controller: _notes),
        ],
      ),
    ),
    footer: widget.beside
        ? Row(
            mainAxisAlignment: MainAxisAlignment.end,
            spacing: GlossSpacing.small,
            children: [
              GlossButton(onPressed: _revert, child: const Text('Cancel')),
              GlossButton.filled(onPressed: _save, child: const Text('Save')),
            ],
          )
        : GlossButton.filled(onPressed: _save, child: const Text('Save')),
  );
}

// Settings

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key, required this.library});

  final Library library;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: library,
    builder: (context, _) => GlossScreen(
      topBar: const GlossTopBar(title: Text('Settings'), large: true),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: GlossSpacing.large,
        children: [
          GlossFormField(
            labelText: 'Appearance',
            child: GlossSegmentedButton<String>(
              // On a phone the segments share the column; wider, each takes
              // its words' width.
              expanded:
                  MediaQuery.sizeOf(context).width <
                  GlossMetrics.railBreakpoint,
              segments: const [
                GlossSegment(value: 'system', label: Text('System')),
                GlossSegment(value: 'light', label: Text('Light')),
                GlossSegment(value: 'dark', label: Text('Dark')),
              ],
              selected: library.brightness?.name ?? 'system',
              onChanged: (value) => value == 'system'
                  ? library.setAppearance(system: true)
                  : library.setAppearance(
                      brightness: Brightness.values.byName(value),
                    ),
            ),
          ),
          GlossFormField(
            labelText: 'Palette',
            child: GlossRadioGroup<RawNamedPalette>(
              options: shelfPalettes,
              groupValue: library.palette,
              labelOf: (palette) => palette.label,
              // Each palette by its name and its swatch, as it shows by day
              // or by night.
              trailingOf: (palette) => GlossPaletteSwatch(palette),
              onChanged: (palette) => library.setAppearance(palette: palette),
            ),
          ),
        ],
      ),
    ),
  );
}
