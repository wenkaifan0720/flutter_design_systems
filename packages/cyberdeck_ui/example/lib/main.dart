// Shelf: a reading list in Cyberdeck, one file to copy as the start of an
// app. CyberdeckApp is the whole app, with no Material (night, day or the
// platform's, in Cyberdeck's palette or one of the app's own); CyberdeckScaffold.branches holds
// three places; the list pushes a book's page, which asks before it deletes
// it and offers an undo; the form says what is missing; settings choose
// night or day and the palette. Run the gallery of every part with
// `flutter run -t lib/gallery.dart`.
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // The faces before the first frame, so the words never show in a
  // fallback face.
  await cyberdeckLoadFonts();
  runApp(const ShelfApp());
}

/// A palette of the app's own, beside Cyberdeck's: its first swatch the
/// fill ink (the primary action, a selection), its second the line ink
/// (outlines, the focus), its third the mark ink, by day and by night.
const RawNamedPalette neon = RawNamedPalette(
  id: 'neon',
  label: 'Neon',
  swatches: [Color(0xFF00A86B), Color(0xFF5B3FC4), Color(0xFFC03A1F)],
  darkSwatches: [Color(0xFF7CFFB2), Color(0xFFB49BFF), Color(0xFFFF5A3D)],
);

/// The palettes Settings offers.
const List<RawNamedPalette> shelfPalettes = [
  CyberdeckThemeData.defaultPalette,
  neon,
];

/// Where a book stands: waiting, being read, or read to the end.
enum Status {
  /// Not begun.
  toRead('To read', CyberdeckTagTone.neutral),

  /// Begun and not yet finished.
  reading('Reading', CyberdeckTagTone.info),

  /// Read to the end.
  finished('Finished', CyberdeckTagTone.success);

  const Status(this.label, this.tone);

  /// Its name on a tag and in the form.
  final String label;

  /// Its tag's tone.
  final CyberdeckTagTone tone;
}

/// A book on the shelf.
@immutable
class Book {
  /// A book called [title], by [author], [read] of the way through.
  const Book(
    this.title,
    this.author, {
    this.status = Status.toRead,
    this.read = 0,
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

  /// How far through it is, from 0 to 1.
  final double read;

  /// When reading began; null while it waits.
  final DateTime? started;

  /// Whether it is one of the reader's favourites.
  final bool favourite;

  /// What the reader wrote about it.
  final String notes;
}

/// The app: night or day, the palette and the shelf, above three places.
class ShelfApp extends StatefulWidget {
  /// Creates the app.
  const ShelfApp({super.key});

  @override
  State<ShelfApp> createState() => _ShelfAppState();
}

class _ShelfAppState extends State<ShelfApp> {
  // Null follows the device, by night or by day.
  Brightness? brightness;
  RawNamedPalette palette = CyberdeckThemeData.defaultPalette;
  int place = 0;
  final books = <Book>[
    Book(
      'Stoner',
      'John Williams',
      status: Status.finished,
      read: 1,
      started: DateTime(2026, 9, 2),
      favourite: true,
      notes: 'A quiet life, told without a wasted word. Lend it to Sam.',
    ),
    Book(
      'The Remains of the Day',
      'Kazuo Ishiguro',
      status: Status.reading,
      read: 0.41,
      started: DateTime(2026, 11, 18),
    ),
    const Book('Middlemarch', 'George Eliot'),
    Book(
      'Pachinko',
      'Min Jin Lee',
      status: Status.reading,
      read: 0.27,
      started: DateTime(2026, 11, 3),
    ),
    Book(
      'Piranesi',
      'Susanna Clarke',
      status: Status.finished,
      read: 1,
      started: DateTime(2026, 7, 14),
      favourite: true,
    ),
    const Book('The Overstory', 'Richard Powers'),
    Book(
      'Beloved',
      'Toni Morrison',
      status: Status.finished,
      read: 1,
      started: DateTime(2026, 5, 21),
    ),
    const Book('A Gentleman in Moscow', 'Amor Towles'),
    Book(
      'Small Things Like These',
      'Claire Keegan',
      status: Status.reading,
      read: 0.62,
      started: DateTime(2026, 11, 24),
    ),
    const Book('Never Let Me Go', 'Kazuo Ishiguro'),
    Book(
      'The Left Hand of Darkness',
      'Ursula K. Le Guin',
      status: Status.finished,
      read: 1,
      started: DateTime(2026, 3, 9),
    ),
    const Book('Gilead', 'Marilynne Robinson'),
    const Book('The Dispossessed', 'Ursula K. Le Guin'),
  ];

  /// The book open beside the list, where the window has room for both.
  Book? selected;

  void _delete(BuildContext context, Book book) {
    final at = books.indexOf(book);
    setState(() => books.remove(book));
    showCyberdeckToast(
      context,
      Text('Deleted “${book.title}”'),
      actionLabel: Text('Undo'),
      onAction: () => setState(() => books.insert(at, book)),
    );
  }

  @override
  Widget build(BuildContext context) => CyberdeckApp(
    title: 'Shelf',
    palette: palette,
    brightness: brightness,
    supportedLocales: const [Locale('en'), Locale('ar')],
    home: CyberdeckScaffold.branches(
      destinations: const [
        CyberdeckDestination(
          icon: Icon(LucideIcons.library),
          label: Text('Books'),
        ),
        CyberdeckDestination(icon: Icon(LucideIcons.plus), label: Text('Add')),
        CyberdeckDestination(
          icon: Icon(LucideIcons.settings),
          label: Text('Settings'),
        ),
      ],
      selectedIndex: place,
      onDestinationSelected: (i) => setState(() => place = i),
      branches: [
        (context) => _Books(
          books: books,
          onDelete: _delete,
          selected: selected,
          onSelect: (book) => setState(() => selected = book),
          onSave: (old, next) => setState(() {
            books[books.indexOf(old)] = next;
            selected = next;
          }),
        ),
        (context) => _AddBook(
          onSave: (book) => setState(() {
            books.insert(0, book);
            place = 0;
          }),
        ),
        (context) => _Settings(
          brightness: brightness,
          palette: palette,
          onBrightness: (b) => setState(() => brightness = b),
          onPalette: (p) => setState(() => palette = p),
        ),
      ],
    ),
  );
}

class _Books extends StatelessWidget {
  const _Books({
    required this.books,
    required this.onDelete,
    required this.onSave,
    this.selected,
    required this.onSelect,
  });

  final List<Book> books;
  final void Function(BuildContext context, Book book) onDelete;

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
            child: _BookForm(
              key: ObjectKey(open),
              book: open,
              onSave: (next) => onSave(open, next),
              onDelete: onDelete,
            ),
          ),
        ],
      );
    },
  );

  Widget _list(BuildContext context, Book? open) => CyberdeckScreen(
    topBar: const CyberdeckAppBar(title: Text('Shelf')),
    body: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final book in books)
          CyberdeckListTile(
            title: Text(book.title),
            subtitle: Text(book.author),
            trailing: CyberdeckTag(
              label: Text(book.status.label),
              tone: book.status.tone,
            ),
            selected: book == open,
            onTap: open != null
                ? () => onSelect(book)
                : () => Navigator.of(context).push(
                    CyberdeckPageRoute<void>(
                      builder: (context) =>
                          _BookPage(book: book, onDelete: onDelete),
                    ),
                  ),
          ),
      ],
    ),
  );
}

/// The open book's form, beside the list: Save keeps what the fields say, a
/// missing title said at its field; Cancel puts every field back.
class _BookForm extends StatefulWidget {
  const _BookForm({
    super.key,
    required this.book,
    required this.onSave,
    required this.onDelete,
  });

  final Book book;
  final ValueChanged<Book> onSave;
  final void Function(BuildContext context, Book book) onDelete;

  @override
  State<_BookForm> createState() => _BookFormState();
}

class _BookFormState extends State<_BookForm> {
  late final title = TextEditingController(text: widget.book.title),
      author = TextEditingController(text: widget.book.author),
      notes = TextEditingController(text: widget.book.notes);
  late Status status = widget.book.status;
  late DateTime? started = widget.book.started;
  late bool favourite = widget.book.favourite;
  bool tried = false;

  @override
  void dispose() {
    title.dispose();
    author.dispose();
    notes.dispose();
    super.dispose();
  }

  void _save() {
    if (title.text.trim().isEmpty) {
      setState(() => tried = true);
      return;
    }
    final next = Book(
      title.text.trim(),
      author.text.trim(),
      status: status,
      read: status == Status.finished ? 1 : widget.book.read,
      started: started,
      favourite: favourite,
      notes: notes.text.trim(),
    );
    widget.onSave(next);
    showCyberdeckToast(context, Text('Saved “${next.title}”'));
  }

  void _revert() {
    final book = widget.book;
    title.text = book.title;
    author.text = book.author;
    notes.text = book.notes;
    setState(() {
      status = book.status;
      started = book.started;
      favourite = book.favourite;
      tried = false;
    });
  }

  @override
  Widget build(BuildContext context) => CyberdeckScreen(
    topBar: CyberdeckAppBar(
      title: Text(widget.book.title),
      // The open book's Delete stands in its bar; on a phone the book's own
      // page has it.
      actions: [
        CyberdeckIconButton(
          icon: const Icon(LucideIcons.trash2),
          semanticLabel: 'Delete book',
          onPressed: () async {
            if (!await confirmDelete(context, widget.book) ||
                !context.mounted) {
              return;
            }
            widget.onDelete(context, widget.book);
          },
        ),
      ],
    ),
    footer: Row(
      mainAxisAlignment: MainAxisAlignment.end,
      spacing: CyberdeckSpacing.small,
      children: [
        CyberdeckButton(onPressed: _revert, child: const Text('Cancel')),
        CyberdeckButton.primary(onPressed: _save, child: const Text('Save')),
      ],
    ),
    body: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CyberdeckSpacing.regular,
      children: [
        CyberdeckTextField(
          labelText: 'Title',
          controller: title,
          errorText: tried && title.text.trim().isEmpty
              ? 'Enter a title to save the book'
              : null,
          onChanged: (_) => setState(() {}),
        ),
        CyberdeckTextField(labelText: 'Author', controller: author),
        CyberdeckSelect<Status>(
          labelText: 'Status',
          value: status,
          items: [
            for (final status in Status.values)
              CyberdeckSelectItem(value: status, label: Text(status.label)),
          ],
          onChanged: (value) => setState(() => status = value),
        ),
        CyberdeckDatePicker(
          labelText: 'Started',
          hintText: 'Not yet',
          value: started,
          firstDate: DateTime(1900),
          lastDate: DateTime.now(),
          onChanged: (day) => setState(() => started = day),
        ),
        CyberdeckFormField(
          labelText: 'Favourite',
          child: CyberdeckSwitch(
            value: favourite,
            onChanged: (value) => setState(() => favourite = value),
          ),
        ),
        CyberdeckTextField(
          labelText: 'Notes',
          controller: notes,
          minLines: 3,
          maxLines: 6,
        ),
      ],
    ),
  );
}

/// Asks before [book] leaves the shelf: true once the reader says Delete.
Future<bool> confirmDelete(BuildContext context, Book book) async {
  final yes = await showCyberdeckDialog<bool>(
    context: context,
    builder: (context) => CyberdeckDialog(
      title: Text('Delete “${book.title}”?'),
      isDestructiveAction: true,
      content: const Text('The book leaves your shelf.'),
      actions: [
        CyberdeckButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        CyberdeckButton.primary(
          isDestructiveAction: true,
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('Delete'),
        ),
      ],
    ),
  );
  return yes == true;
}

class _BookPage extends StatelessWidget {
  const _BookPage({required this.book, required this.onDelete});

  final Book book;
  final void Function(BuildContext context, Book book) onDelete;

  @override
  Widget build(BuildContext context) => CyberdeckScreen(
    topBar: CyberdeckAppBar(
      title: Text(book.title),
      onBack: () => Navigator.of(context).pop(),
      actions: [
        CyberdeckIconButton(
          icon: const Icon(LucideIcons.trash2),
          semanticLabel: 'Delete book',
          onPressed: () async {
            if (!await confirmDelete(context, book) || !context.mounted) return;
            Navigator.of(context).pop();
            onDelete(context, book);
          },
        ),
      ],
    ),
    body: CyberdeckCard(
      hero: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(book.author, style: context.cyberdeckTheme.textTheme.heading),
          const SizedBox(height: CyberdeckSpacing.regular),
          CyberdeckProgressBar(value: book.read, semanticLabel: 'Read'),
        ],
      ),
    ),
  );
}

class _AddBook extends StatefulWidget {
  const _AddBook({required this.onSave});

  final ValueChanged<Book> onSave;

  @override
  State<_AddBook> createState() => _AddBookState();
}

class _AddBookState extends State<_AddBook> {
  final title = TextEditingController();
  final author = TextEditingController();
  bool tried = false;

  @override
  void dispose() {
    title.dispose();
    author.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CyberdeckScreen(
    topBar: const CyberdeckAppBar(title: Text('Add book')),
    footer: Align(
      alignment: AlignmentDirectional.centerEnd,
      child: CyberdeckButton.primary(
        onPressed: () {
          if (title.text.trim().isEmpty) {
            setState(() => tried = true);
            return;
          }
          widget.onSave(Book(title.text.trim(), author.text.trim()));
        },
        child: const Text('Save book'),
      ),
    ),
    body: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CyberdeckTextField(
          labelText: 'Title',
          controller: title,
          errorText: tried && title.text.trim().isEmpty
              ? 'Enter a title to save the book'
              : null,
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: CyberdeckSpacing.regular),
        CyberdeckTextField(labelText: 'Author', controller: author),
      ],
    ),
  );
}

class _Settings extends StatelessWidget {
  const _Settings({
    required this.brightness,
    required this.palette,
    required this.onBrightness,
    required this.onPalette,
  });

  final Brightness? brightness;
  final RawNamedPalette palette;
  final ValueChanged<Brightness?> onBrightness;
  final ValueChanged<RawNamedPalette> onPalette;

  @override
  Widget build(BuildContext context) => CyberdeckScreen(
    topBar: const CyberdeckAppBar(title: Text('Settings')),
    body: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const CyberdeckFieldLabel(Text('Theme')),
        CyberdeckSegmentedButton<Brightness?>(
          segments: const [
            CyberdeckSegment(value: null, label: Text('System')),
            CyberdeckSegment(value: Brightness.light, label: Text('Day')),
            CyberdeckSegment(value: Brightness.dark, label: Text('Night')),
          ],
          value: brightness,
          semanticLabel: 'Theme',
          onChanged: onBrightness,
        ),
        const CyberdeckSectionHeader(title: Text('Palette')),
        // Each palette by its name, its inks after it.
        CyberdeckRadioGroup<RawNamedPalette>(
          options: shelfPalettes,
          groupValue: palette,
          labelOf: (p) => p.label,
          secondaryOf: (p) => CyberdeckPaletteSwatch(palette: p),
          semanticLabel: 'Palette',
          onChanged: onPalette,
        ),
      ],
    ),
  );
}
