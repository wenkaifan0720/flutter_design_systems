// Shelf: a reading list in Brutal, one file to copy as the start of an app. BrutalHost stands above the navigator
// (light, dark or the platform's, in one of the six palettes); BrutalAppShell holds three places; the list pushes a
// book's page, which asks before it removes it; the form checks its fields and takes a date; settings choose the
// appearance and the palette. Run the gallery of every part with `flutter run -t lib/gallery.dart`.
import 'package:brutal_ui/brutal_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Space Grotesk and Lucide before the first frame, so no word shows in a fallback face and no glyph as an empty box.
  await brutalLoadFonts();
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

/// The app: its appearance, its palette and the shelf, above the three places.
class ShelfApp extends StatefulWidget {
  /// Creates the app.
  const ShelfApp({super.key});

  @override
  State<ShelfApp> createState() => _ShelfAppState();
}

class _ShelfAppState extends State<ShelfApp> {
  ThemeMode mode = ThemeMode.system;
  RawNamedPalette palette = BrutalThemeData.palettes.first;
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
  Widget build(BuildContext context) => MaterialApp(
    title: 'Shelf',
    debugShowCheckedModeBanner: false,
    // ui_core's 30 languages: a device in one of them hears the parts' shared words (Cancel, Close, Today) in it, and
    // in Arabic or Hebrew the app reads right to left. material_ui gives Material's own words, so the app needs no
    // flutter_localizations.
    supportedLocales: RawWidgetsLocalizations.supportedLocales,
    localizationsDelegates: const [
      RawWidgetsLocalizations.delegate,
      ...GlobalMaterialLocalizations.delegates,
    ],
    // One mount for the whole app: the theme by day and by night, the palette, the page's ground and the toasts.
    builder: (context, child) => BrutalHost(
      palette: palette,
      brightness: switch (mode) {
        ThemeMode.light => Brightness.light,
        ThemeMode.dark => Brightness.dark,
        ThemeMode.system => null,
      },
      child: child!,
    ),
    home: BrutalAppShell.branches(
      brand: 'Shelf',
      tabs: const [
        BrutalTab(LucideIcons.bookOpen, 'Books'),
        BrutalTab(LucideIcons.plus, 'Add a book'),
        BrutalTab(LucideIcons.settings, 'Settings'),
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

  Widget _list(BuildContext context, Book? open) => BrutalScreen(
    topBar: const BrutalAppBar(title: 'Books'),
    body: PageColumn(
      child: BrutalListGroup(
        children: [
          for (final book in books)
            BrutalListTile(
              title: book.title,
              subtitle: book.author,
              // A row's name reads its tag: "Piranesi, Susanna Clarke, Read".
              trailing: StatusTag(book),
              selected: book == open,
              onTap: open != null
                  ? () => onSelect(book)
                  : () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (context) =>
                            BookPage(book: book, onRemove: onRemove),
                      ),
                    ),
            ),
        ],
      ),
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
    showBrutalToast(context, 'Saved ${next.title}');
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
  Widget build(BuildContext context) => BrutalScreen(
    topBar: BrutalAppBar(
      title: widget.book.title,
      // The open book's Remove stands in its bar; on a phone the book's own
      // page has it.
      actions: [
        BrutalIconButton(
          icon: const Icon(LucideIcons.trash2),
          tooltip: 'Remove',
          onPressed: () => removeBook(context, widget.book, widget.onRemove),
        ),
      ],
    ),
    body: PageColumn(
      child: RawForm(
        key: form,
        onSubmitted: _save,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: BrutalSpacing.large,
          children: [
            BrutalTextField(
              labelText: 'Title',
              controller: title,
              textInputAction: TextInputAction.next,
              validator: (value) =>
                  (value ?? '').trim().isEmpty ? 'Enter the title' : null,
            ),
            BrutalTextField(
              labelText: 'Author',
              controller: author,
              validator: (value) =>
                  (value ?? '').trim().isEmpty ? 'Enter who wrote it' : null,
            ),
            BrutalSelect<Status>(
              labelText: 'Status',
              value: status,
              items: [
                for (final status in Status.values)
                  BrutalSelectItem(value: status, label: status.label),
              ],
              onChanged: (value) => setState(() => status = value),
            ),
            BrutalDatePicker(
              labelText: 'Started',
              hintText: 'Not yet',
              value: started,
              firstDate: DateTime(1900),
              lastDate: DateTime.now(),
              onChanged: (day) => setState(() => started = day),
            ),
            BrutalFormField(
              labelText: 'Favourite',
              child: BrutalSwitch(
                value: favourite,
                onChanged: (value) => setState(() => favourite = value),
              ),
            ),
            BrutalTextField(
              labelText: 'Notes',
              controller: notes,
              minLines: 3,
              maxLines: 6,
            ),
            Row(
              spacing: BrutalSpacing.small,
              children: [
                BrutalButton.filled(
                  'Save',
                  onPressed: () => form.currentState!.submit(),
                ),
                BrutalButton('Cancel', onPressed: _revert),
              ],
            ),
          ],
        ),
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
  final remove = await showBrutalDialog<bool>(
    context: context,
    builder: (context) => BrutalDialog(
      title: 'Remove ${book.title}?',
      content: const Text('It leaves your shelf. You can add it again.'),
      actions: [
        BrutalDialogAction(
          label: 'Keep',
          onPressed: () => Navigator.of(context).pop(false),
        ),
        BrutalDialogAction(
          label: 'Remove',
          isDestructiveAction: true,
          onPressed: () => Navigator.of(context).pop(true),
        ),
      ],
    ),
  );
  if (remove != true || !context.mounted) return;
  onRemove(book);
  if (leave) Navigator.of(context).pop();
  showBrutalToast(context, 'Removed ${book.title}');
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
    return BrutalScreen(
      topBar: BrutalAppBar(
        title: book.title,
        leading: BrutalAppBar.autoLeading(context),
      ),
      body: PageColumn(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: BrutalSpacing.large,
          children: [
            BrutalBlock(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: BrutalSpacing.small,
                children: [
                  Text(
                    book.author,
                    style: BrutalTheme.of(context).textTheme.title,
                  ),
                  Text(
                    started == null
                        ? 'Not started yet'
                        : 'Started ${RawWidgetsLocalizations.of(context).formatMediumDate(started)}',
                  ),
                  StatusTag(book),
                ],
              ),
            ),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: BrutalButton(
                'Remove from the shelf',
                icon: const Icon(LucideIcons.trash2),
                isDestructiveAction: true,
                onPressed: () =>
                    removeBook(context, book, onRemove, leave: true),
              ),
            ),
          ],
        ),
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
  Widget build(BuildContext context) => BrutalScreen(
    topBar: const BrutalAppBar(title: 'Add a book'),
    body: PageColumn(
      child: RawForm(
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
          showBrutalToast(context, 'Added ${title.text.trim()}');
          form.currentState!.reset();
          title.clear();
          author.clear();
          setState(() => started = null);
        },
        // Fields down a form keep one rhythm: BrutalSpacing.large between them.
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: BrutalSpacing.large,
          children: [
            BrutalTextField(
              labelText: 'Title',
              controller: title,
              textInputAction: TextInputAction.next,
              validator: (value) =>
                  (value ?? '').trim().isEmpty ? 'Enter the title' : null,
            ),
            BrutalTextField(
              labelText: 'Author',
              controller: author,
              validator: (value) =>
                  (value ?? '').trim().isEmpty ? 'Enter who wrote it' : null,
            ),
            BrutalDatePicker(
              labelText: 'Started',
              hintText: 'Not yet',
              value: started,
              firstDate: DateTime(1900),
              lastDate: DateTime.now(),
              onChanged: (day) => setState(() => started = day),
            ),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: BrutalButton.filled(
                'Save',
                onPressed: () => form.currentState!.submit(),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Settings: the appearance (the platform's, light or dark) and the palette, one of Brutal's six.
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
  final ThemeMode mode;

  /// The palette chosen.
  final RawNamedPalette palette;

  /// Chooses an appearance.
  final ValueChanged<ThemeMode> onMode;

  /// Chooses a palette.
  final ValueChanged<RawNamedPalette> onPalette;

  @override
  Widget build(BuildContext context) => BrutalScreen(
    topBar: const BrutalAppBar(title: 'Settings'),
    body: PageColumn(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: BrutalSpacing.large,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const BrutalFieldLabel('Appearance'),
              // It spans the column, as the select under it does.
              BrutalSegmentedButton<ThemeMode>(
                semanticLabel: 'Appearance',
                expand: true,
                segments: const [
                  BrutalSegment(value: ThemeMode.system, label: 'System'),
                  BrutalSegment(value: ThemeMode.light, label: 'Light'),
                  BrutalSegment(value: ThemeMode.dark, label: 'Dark'),
                ],
                value: mode,
                onChanged: onMode,
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const BrutalFieldLabel('Palette'),
              // A row a palette: its colours, by day or by night, beside its name; the chosen one inked.
              BrutalListGroup(
                children: [
                  for (final option in BrutalThemeData.palettes)
                    BrutalListTile(
                      leading: Swatches(
                        option.swatchesFor(
                          BrutalTheme.of(context).colors.brightness,
                        ),
                      ),
                      title: option.label,
                      selected: option.id == palette.id,
                      showChevron: false,
                      onTap: () => onPalette(option),
                    ),
                ],
              ),
            ],
          ),
        ],
      ),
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
      ? const BrutalTag('Read', tone: BrutalTagTone.strong)
      : book.status == Status.reading
      ? const BrutalTag('Reading', tone: BrutalTagTone.signal)
      : const BrutalTag('To read');
}

/// A palette's colours side by side in one square, ruled in the row's ink (paper on the chosen, inked row).
class Swatches extends StatelessWidget {
  /// A square of [colors].
  const Swatches(this.colors, {super.key});

  /// The palette's swatches, the most telling first.
  final List<Color> colors;

  @override
  Widget build(BuildContext context) {
    final glyph = IconTheme.of(context);
    // A glyph's square: the row's leading slot centres what it holds.
    return SizedBox.square(
      dimension: glyph.size ?? 24,
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          border: Border.all(color: glyph.color!, width: 2),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final color in colors)
              Expanded(child: ColoredBox(color: color)),
          ],
        ),
      ),
    );
  }
}

/// A page's column: on a desk a list, a book's page or a form reads in one column at the page's start, at most 720 wide
/// (a form's measure), rather than across the window; on a phone it is the page's width.
class PageColumn extends StatelessWidget {
  /// Holds [child] to the column.
  const PageColumn({super.key, required this.child});

  /// The page's content.
  final Widget child;

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.topStart,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 720),
      child: child,
    ),
  );
}
