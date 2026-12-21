// Shelf: a reading list in Retro Desktop, one file to copy as the start of an app. RetroDesktopApp is the app (light,
// dark or the platform's, in Retro Desktop's palette or one of Shelf's own); RetroDesktopAppShell.branches holds three
// places, a strip at a phone's foot and the menu bar on a desk; the list pushes a book's page, which asks before it
// removes it; the form checks its fields and takes a date; settings choose the appearance and the palette. Run the
// gallery of every part with `flutter run -t lib/gallery.dart`.
import 'package:retro_desktop_ui/retro_desktop_ui.dart';
import 'package:ui_core/ui_core.dart';

void main() => runApp(const ShelfApp());

/// Day or night: the device's, or one the reader picks.
enum Appearance {
  /// As the device is.
  system('System', null),

  /// Always by day.
  light('Light', Brightness.light),

  /// Always by night.
  dark('Dark', Brightness.dark);

  const Appearance(this.label, this.brightness);

  /// Its name in settings.
  final String label;

  /// The brightness it pins; null follows the device.
  final Brightness? brightness;
}

/// A palette of Shelf's own beside Retro Desktop's: one highlight by day and one by night, the rest derived
/// (`RetroDesktopThemeData.from`). Its swatches are that theme's desk, highlight and platinum, so
/// `RetroDesktopThemeData.fromPalette` builds the same theme back and `RetroDesktopPaletteSwatch` draws it as it is.
RawNamedPalette shelfPalette(
  String id,
  String label, {
  required Color day,
  required Color night,
}) {
  List<Color> swatches(Color highlight, Brightness brightness) {
    final c = RetroDesktopThemeData.from(
      primary: highlight,
      brightness: brightness,
    ).colors;
    return [c.desktop, c.highlight, c.platinum];
  }

  return RawNamedPalette(
    id: id,
    label: label,
    swatches: swatches(day, Brightness.light),
    darkSwatches: swatches(night, Brightness.dark),
  );
}

/// The palettes a reader picks from: Retro Desktop's own, then two of Shelf's.
final List<RawNamedPalette> shelfPalettes = [
  RetroDesktopThemeData.defaultPalette,
  shelfPalette(
    'harbour',
    'Harbour',
    day: const Color(0xFF00626F),
    night: const Color(0xFF5FD3E0),
  ),
  shelfPalette(
    'heather',
    'Heather',
    day: const Color(0xFFA81C57),
    night: const Color(0xFFFF8FBC),
  ),
];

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
  Appearance appearance = Appearance.system;
  RawNamedPalette palette = RetroDesktopThemeData.defaultPalette;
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
  Widget build(BuildContext context) => RetroDesktopApp(
    title: 'Shelf',
    debugShowCheckedModeBanner: false,
    // ui_core's 30 languages: a device in one of them hears the parts' shared words (Cancel, Close, Today) in it, and
    // in Arabic or Hebrew the app reads right to left. The app loads those words, Retro Desktop's dates and numbers
    // in the app's locale, and a text field's copy and paste words. No flutter_localizations needed.
    supportedLocales: RawWidgetsLocalizations.supportedLocales,
    // The theme by day and by night in the palette.
    palette: palette,
    brightness: appearance.brightness,
    home: RetroDesktopAppShell.branches(
      brand: 'Shelf',
      destinations: const [
        RetroDesktopNavItem(
          label: 'Books',
          short: 'Books',
          icon: Icon(RetroDesktopGlyphs.book),
        ),
        RetroDesktopNavItem(
          label: 'Add a book',
          short: 'Add',
          icon: Icon(RetroDesktopGlyphs.add),
        ),
        RetroDesktopNavItem(
          label: 'Settings',
          short: 'Settings',
          icon: Icon(RetroDesktopGlyphs.settings),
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
          appearance: appearance,
          palette: palette,
          onAppearance: (next) => setState(() => appearance = next),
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

  Widget _list(BuildContext context, Book? open) => RetroDesktopScaffold(
    appBar: const RetroDesktopAppBar(title: Text('Books')),
    body: besideWindow(
      context,
      'Books',
      beside: open != null,
      RetroDesktopListSection(
        children: [
          for (final (index, book) in books.indexed)
            RetroDesktopListTile(
              isFirst: index == 0,
              title: Text(book.title),
              subtitle: Text(book.author),
              // A row's name reads its tag: "Piranesi, Susanna Clarke, Read".
              trailing: statusTag(book),
              selected: book == open,
              onPressed: open != null
                  ? () => onSelect(book)
                  : () => Navigator.of(context).push(
                      RetroDesktopPageRoute<void>(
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

/// On a desk, [child] beside another window: one window across its whole column, where a page's own window would
/// span eight of twelve and leave a list's rows too narrow for their tags. Elsewhere [child] as it is.
Widget besideWindow(
  BuildContext context,
  String title,
  Widget child, {
  bool beside = true,
}) => beside && RetroDesktopTheme.of(context).desk
    ? RetroDesktopDesktop(
        tiles: [
          RetroDesktopWindowColumn(
            span: 12,
            windows: [RetroDesktopWindow(title: Text(title), child: child)],
          ),
        ],
      )
    : child;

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
    showRetroDesktopSnackBar(context, 'Saved ${next.title}');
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
  Widget build(BuildContext context) => RetroDesktopScaffold(
    appBar: RetroDesktopAppBar(
      title: Text(widget.book.title),
      // The open book's Remove stands in its bar; on a phone the book's own
      // page has it.
      actions: [
        RetroDesktopIconButton(
          const Icon(RetroDesktopGlyphs.delete),
          semanticLabel: 'Remove',
          onPressed: () => removeBook(context, widget.book, widget.onRemove),
        ),
      ],
    ),
    footer: Row(
      mainAxisAlignment: MainAxisAlignment.end,
      spacing: RetroDesktopSpacing.s8,
      children: [
        RetroDesktopButton(Text('Cancel'), onPressed: _revert),
        RetroDesktopButton(
          Text('Save'),
          isDefaultAction: true,
          onPressed: () => form.currentState!.submit(),
        ),
      ],
    ),
    body: besideWindow(
      context,
      widget.book.title,
      RawForm(
        key: form,
        onSubmitted: _save,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: RetroDesktopSpacing.s16,
          children: [
            RetroDesktopTextField(
              labelText: 'Title',
              controller: title,
              textInputAction: TextInputAction.next,
              validator: (value) =>
                  (value ?? '').trim().isEmpty ? 'Enter the title' : null,
            ),
            RetroDesktopTextField(
              labelText: 'Author',
              controller: author,
              validator: (value) =>
                  (value ?? '').trim().isEmpty ? 'Enter who wrote it' : null,
            ),
            RetroDesktopSelect<Status>(
              labelText: 'Status',
              value: status,
              options: [
                for (final status in Status.values)
                  RetroDesktopOption(status, status.label),
              ],
              onChanged: (value) => setState(() => status = value),
            ),
            RetroDesktopDateField(
              labelText: 'Started',
              hintText: 'Not yet',
              value: started,
              firstDate: DateTime(1900),
              lastDate: DateTime.now(),
              onChanged: (day) => setState(() => started = day),
            ),
            RetroDesktopCheckRow(
              label: Text('Favourite'),
              value: favourite,
              onChanged: (value) => setState(() => favourite = value),
            ),
            RetroDesktopTextArea(labelText: 'Notes', controller: notes),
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
  final remove = await showRetroDesktopDialog<bool>(
    context,
    builder: (context) => RetroDesktopDialog(
      title: Text('Remove ${book.title}?'),
      message: Text('It leaves your shelf. You can add it again.'),
      actions: const [
        RetroDesktopDialogAction(Text('Keep'), value: false),
        RetroDesktopDialogAction(
          Text('Remove'),
          value: true,
          isDestructiveAction: true,
        ),
      ],
    ),
  );
  if (remove != true || !context.mounted) return;
  onRemove(book);
  if (leave) Navigator.of(context).pop();
  showRetroDesktopSnackBar(context, 'Removed ${book.title}');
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
    return RetroDesktopScaffold(
      appBar: RetroDesktopAppBar(title: Text(book.title)),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: RetroDesktopSpacing.s16,
        children: [
          RetroDesktopCard(
            title: Text(book.author),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: RetroDesktopSpacing.s8,
              children: [
                Text(
                  started == null
                      ? 'Not started yet'
                      : 'Started ${RetroDesktopFormat.mediumDate(context, started)}',
                ),
                statusTag(book),
              ],
            ),
          ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: RetroDesktopButton(
              Text('Remove book'),
              icon: const Icon(RetroDesktopGlyphs.delete),
              isDestructiveAction: true,
              onPressed: () => removeBook(context, book, onRemove, leave: true),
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
  RawDateRange? loan;
  RetroDesktopTime? reminder;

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
    showRetroDesktopSnackBar(
      context,
      'Added ${title.text.trim()}',
      tone: RetroDesktopTone.success,
    );
    form.currentState!.reset();
    title.clear();
    author.clear();
    setState(() => started = null);
  }

  @override
  Widget build(BuildContext context) => RetroDesktopScaffold(
    appBar: const RetroDesktopAppBar(title: Text('Add a book')),
    // The foot's default button ends where the page's column ends.
    footer: RetroDesktopButton(
      Text('Save'),
      isDefaultAction: true,
      onPressed: () => form.currentState!.submit(),
    ),
    body: RawForm(
      key: form,
      onSubmitted: _save,
      // Each field brings its label and its help or error: they stack in one column.
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: RetroDesktopSpacing.s16,
        children: [
          RetroDesktopTextField(
            labelText: 'Title',
            controller: title,
            textInputAction: TextInputAction.next,
            validator: (value) =>
                (value ?? '').trim().isEmpty ? 'Enter the title' : null,
          ),
          RetroDesktopTextField(
            labelText: 'Author',
            controller: author,
            validator: (value) =>
                (value ?? '').trim().isEmpty ? 'Enter who wrote it' : null,
          ),
          RetroDesktopDateField(
            labelText: 'Started',
            hintText: 'Not yet',
            value: started,
            firstDate: DateTime(1900),
            lastDate: DateTime.now(),
            onChanged: (day) => setState(() => started = day),
          ),
          RetroDesktopDateRangeField(
            labelText: 'On loan',
            hintText: 'Not lent',
            value: loan,
            firstDate: DateTime(2020),
            lastDate: DateTime(2030, 12, 31),
            onChanged: (span) => setState(() => loan = span),
          ),
          RetroDesktopTimeField(
            labelText: 'Reminder',
            hintText: 'None',
            value: reminder,
            onChanged: (time) => setState(() => reminder = time),
          ),
        ],
      ),
    ),
  );
}

/// Settings: the appearance (the platform's, light or dark) and the palette, Retro Desktop's own or one of Shelf's.
class SettingsPage extends StatelessWidget {
  /// The settings as they stand, and what changes them.
  const SettingsPage({
    super.key,
    required this.appearance,
    required this.palette,
    required this.onAppearance,
    required this.onPalette,
  });

  /// The appearance chosen.
  final Appearance appearance;

  /// The palette chosen.
  final RawNamedPalette palette;

  /// Chooses an appearance.
  final ValueChanged<Appearance> onAppearance;

  /// Chooses a palette.
  final ValueChanged<RawNamedPalette> onPalette;

  @override
  Widget build(BuildContext context) => RetroDesktopScaffold(
    appBar: const RetroDesktopAppBar(title: Text('Settings')),
    body: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: RetroDesktopSpacing.s24,
      children: [
        RetroDesktopSegmentedButton<Appearance>(
          label: Text('Appearance'),
          segments: [
            for (final option in Appearance.values)
              RetroDesktopButtonSegment(option, option.label),
          ],
          value: appearance,
          onChanged: onAppearance,
        ),
        // A row a palette: a little desk in its colours, by day or by night, beside its name; the chosen one selected.
        RetroDesktopListSection(
          title: Text('Palette'),
          children: [
            for (final (index, option) in shelfPalettes.indexed)
              RetroDesktopListTile(
                isFirst: index == 0,
                leading: RetroDesktopPaletteSwatch(option),
                title: Text(option.label),
                selected: option.id == palette.id,
                onPressed: () => onPalette(option),
              ),
          ],
        ),
      ],
    ),
  );
}

/// Where a book stands: read, being read, or waiting, its glyph saying it as well as its words. A `RetroDesktopTag`
/// itself, not a widget around one, so a row takes it for a tag and reads its words in the row's name.
RetroDesktopTag statusTag(Book book) => book.status == Status.read
    ? const RetroDesktopTag(Text('Read'), icon: Icon(RetroDesktopGlyphs.check))
    : book.status == Status.reading
    ? const RetroDesktopTag(
        Text('Reading'),
        icon: Icon(RetroDesktopGlyphs.book),
      )
    : const RetroDesktopTag(
        Text('To read'),
        icon: Icon(RetroDesktopGlyphs.clock),
      );
