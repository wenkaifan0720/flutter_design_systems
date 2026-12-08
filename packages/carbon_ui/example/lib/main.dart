// Shelf: a reading list in Carbon, one file to copy as the start of an app.
// CarbonApp is the app (by day, by night or as the device is, in Carbon's
// own ink or a teal of the app's own), and CarbonScaffold.branches
// holds three places. Books is a group of rows, each swiping to remove;
// where there is room for both (720 wide and up: a desktop beside its side
// nav), the open book stands beside the list, and on a phone a row pushes
// the book's page with CarbonPageRoute (Carbon's page change).
// Removing a book asks first in a dialog and offers an undo. Add is a form
// in a RawForm that says what is missing. Settings choose day or night and
// the ink, each ink a radio with its swatches. Run the gallery of every part
// with `flutter run -t lib/gallery.dart`.
import 'package:carbon_ui/carbon_ui.dart';
import 'package:ui_core/ui_core.dart';

void main() => runApp(const ShelfApp());

/// Where a book stands.
enum Status {
  /// Not started.
  toRead('To read', CarbonTone.neutral),

  /// Being read.
  reading('Reading', CarbonTone.info),

  /// Finished.
  done('Done', CarbonTone.success);

  const Status(this.label, this.tone);

  /// Its words.
  final String label;

  /// Its tag's tone.
  final CarbonTone tone;
}

/// A book on the shelf.
@immutable
class Book {
  /// A book called [title], by [author].
  const Book(
    this.title,
    this.author, {
    this.status = Status.toRead,
    this.started,
    this.favourite = false,
  });

  /// Its title.
  final String title;

  /// Who wrote it.
  final String author;

  /// Where it stands.
  final Status status;

  /// The day it was started, if it was.
  final DateTime? started;

  /// Whether it is a favourite.
  final bool favourite;
}

/// An ink a reader can choose: its name and swatches for the choice, and
/// its theme by day and by night.
@immutable
class ShelfInk {
  /// The ink [label] (stored as [id]) on [day]'s and [night]'s colours.
  ShelfInk(String id, String label, CarbonColors day, CarbonColors night)
    : palette = RawNamedPalette(
        id: id,
        label: label,
        swatches: [day.interactive, day.layer01, day.background],
        darkSwatches: [night.interactive, night.layer01, night.background],
      ),
      day = CarbonThemeData(colors: day),
      night = CarbonThemeData(colors: night);

  /// Its name and swatches, for the choice.
  final RawNamedPalette palette;

  /// Its theme by day.
  final CarbonThemeData day;

  /// Its theme by night.
  final CarbonThemeData night;
}

/// Shelf's inks: Carbon's own Blue (White by day, Gray 100 by night), and
/// a teal primary of the app's own on the same themes, built with
/// `CarbonColors.from`.
final shelfInks = [
  ShelfInk('blue', 'Blue', CarbonColors.white, CarbonColors.g100),
  ShelfInk(
    'teal',
    'Teal',
    CarbonColors.from(primary: const Color(0xFF007D79)),
    CarbonColors.from(
      base: CarbonColors.g100,
      primary: const Color(0xFF08BDBA),
    ),
  ),
];

/// The app: day or night, the ink and the shelf, above three places.
class ShelfApp extends StatefulWidget {
  /// Creates the app.
  const ShelfApp({super.key});

  @override
  State<ShelfApp> createState() => _ShelfAppState();
}

class _ShelfAppState extends State<ShelfApp> {
  // Null: as the device is.
  Brightness? brightness;
  ShelfInk ink = shelfInks.first;
  int place = 0;
  // The book open beside the list, where there is room for both; the first
  // when none is chosen.
  Book? open;
  final books = <Book>[
    Book(
      'Middlemarch',
      'George Eliot',
      status: Status.reading,
      started: DateTime(2026, 10, 2),
    ),
    const Book(
      'The Left Hand of Darkness',
      'Ursula K. Le Guin',
      status: Status.done,
      favourite: true,
    ),
    const Book('Pride and Prejudice', 'Jane Austen', status: Status.done),
    const Book('Beloved', 'Toni Morrison'),
    const Book('Things Fall Apart', 'Chinua Achebe'),
    Book(
      'Stoner',
      'John Williams',
      status: Status.done,
      started: DateTime(2026, 9, 2),
      favourite: true,
    ),
    Book(
      'The Remains of the Day',
      'Kazuo Ishiguro',
      status: Status.reading,
      started: DateTime(2026, 11, 18),
    ),
    Book(
      'Pachinko',
      'Min Jin Lee',
      status: Status.reading,
      started: DateTime(2026, 11, 3),
    ),
    Book(
      'Piranesi',
      'Susanna Clarke',
      status: Status.done,
      started: DateTime(2026, 7, 14),
      favourite: true,
    ),
    const Book('The Overstory', 'Richard Powers'),
    const Book('A Gentleman in Moscow', 'Amor Towles'),
    const Book('Never Let Me Go', 'Kazuo Ishiguro'),
    const Book('Gilead', 'Marilynne Robinson'),
  ];

  // Asks first, then removes [book] and offers it back; whether it went.
  Future<bool> _remove(BuildContext context, Book book) async {
    final sure = await showCarbonDialog<bool>(
      context: context,
      builder: (context) => CarbonDialog(
        title: Text('Remove “${book.title}”?'),
        content: const Text('It leaves your shelf.'),
        actions: [
          CarbonButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Keep it'),
          ),
          CarbonButton.primary(
            isDestructiveAction: true,
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (sure != true || !context.mounted) return false;
    final at = books.indexOf(book);
    setState(() => books.remove(book));
    showCarbonToast(
      context,
      'Removed “${book.title}”',
      actionLabel: 'Undo',
      onAction: () => setState(() => books.insert(at, book)),
    );
    return true;
  }

  @override
  Widget build(BuildContext context) => CarbonApp(
    title: 'Shelf',
    debugShowCheckedModeBanner: false,
    theme: ink.day,
    darkTheme: ink.night,
    brightness: brightness,
    supportedLocales: const [Locale('en'), Locale('ar')],
    home: CarbonScaffold.branches(
      destinations: const [
        CarbonDestination(icon: CarbonIcon(CarbonIcons.book), label: 'Books'),
        CarbonDestination(icon: CarbonIcon(CarbonIcons.add), label: 'Add'),
        CarbonDestination(
          icon: CarbonIcon(CarbonIcons.settings),
          label: 'Settings',
        ),
      ],
      selectedIndex: place,
      onDestinationSelected: (i) => setState(() => place = i),
      branches: [
        (context) => _Books(
          books: books,
          open: open,
          onOpen: (book) => setState(() => open = book),
          onRemove: _remove,
        ),
        (context) => _AddBook(
          onSave: (book) => setState(() {
            books.insert(0, book);
            place = 0;
          }),
        ),
        (context) => _Settings(
          brightness: brightness,
          ink: ink,
          onBrightness: (b) => setState(() => brightness = b),
          onInk: (i) => setState(() => ink = i),
        ),
      ],
    ),
  );
}

typedef _Remove = Future<bool> Function(BuildContext context, Book book);

class _Books extends StatelessWidget {
  const _Books({
    required this.books,
    required this.open,
    required this.onOpen,
    required this.onRemove,
  });

  final List<Book> books;
  final Book? open;
  final ValueChanged<Book> onOpen;
  final _Remove onRemove;

  /// The width from which the list and the open book stand side by side.
  static const double splitWidth = 720;

  /// The list's column beside the open book.
  static const double listWidth = 440;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      // Where there is room for both, the list keeps its column and the open
      // book stands beside it; on a phone a row pushes the book's page.
      final split = books.isNotEmpty && constraints.maxWidth >= splitWidth;
      final shown = !split
          ? null
          : books.contains(open)
          ? open!
          : books.first;
      final list = _list(context, shown);
      if (shown == null) return list;
      return Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: listWidth,
            child: CarbonRule(
              color: context.carbonTheme.colors.borderSubtle01,
              side: CarbonSide.end,
              child: list,
            ),
          ),
          Expanded(
            child: _BookPage(
              key: ObjectKey(shown),
              book: shown,
              onRemove: onRemove,
              pushed: false,
            ),
          ),
        ],
      );
    },
  );

  Widget _list(BuildContext context, Book? shown) => CarbonScreen(
    topBar: const CarbonAppBar(title: Text('Books')),
    maxWidth: 640,
    body: books.isEmpty
        ? const Text('No books on the shelf.')
        : CarbonListGroup(
            header: Text('${books.length} books'),
            children: [
              for (final book in books)
                CarbonSwipeRow(
                  key: ObjectKey(book),
                  endActions: [
                    CarbonSwipeAction(
                      label: 'Remove',
                      icon: CarbonIcon(CarbonIcons.trashCan),
                      isDestructiveAction: true,
                      onPressed: () => onRemove(context, book),
                    ),
                  ],
                  child: CarbonListTile(
                    title: Text(book.title),
                    subtitle: Text(book.author),
                    trailing: CarbonTag(
                      label: Text(book.status.label),
                      tone: book.status.tone,
                    ),
                    selected: identical(book, shown),
                    onTap: shown != null
                        ? () => onOpen(book)
                        : () => Navigator.of(context).push(
                            CarbonPageRoute<void>(
                              builder: (context) =>
                                  _BookPage(book: book, onRemove: onRemove),
                            ),
                          ),
                  ),
                ),
            ],
          ),
  );
}

class _BookPage extends StatelessWidget {
  const _BookPage({
    super.key,
    required this.book,
    required this.onRemove,
    this.pushed = true,
  });

  final Book book;
  final _Remove onRemove;

  // Whether it is a page of its own (on a phone), which goes once its book
  // does; beside the list, the list's first book takes its place.
  final bool pushed;

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final started = book.started;
    return CarbonScreen(
      topBar: CarbonAppBar(
        title: Text(book.title),
        leading: CarbonAppBar.autoLeading(context),
      ),
      maxWidth: 640,
      footer: CarbonButton(
        isDestructiveAction: true,
        onPressed: () async {
          final navigator = Navigator.of(context);
          if (await onRemove(context, book) && pushed) navigator.pop();
        },
        child: const Text('Remove'),
      ),
      body: CarbonCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(book.author, style: context.carbonTheme.textTheme.heading03),
            const SizedBox(height: CarbonSpacing.spacing03),
            CarbonTag(label: Text(book.status.label), tone: book.status.tone),
            const SizedBox(height: CarbonSpacing.spacing05),
            // A day written as the date field writes it.
            Text(
              started == null
                  ? 'Not started'
                  : 'Started ${words.formatMediumDate(started)}',
            ),
          ],
        ),
      ),
    );
  }
}

class _AddBook extends StatefulWidget {
  const _AddBook({required this.onSave});

  final ValueChanged<Book> onSave;

  @override
  State<_AddBook> createState() => _AddBookState();
}

class _AddBookState extends State<_AddBook> {
  // submit() checks every field that validates itself (the title), shows
  // what is wrong and moves the focus there; when all is well it calls
  // onSubmitted.
  final form = GlobalKey<RawFormState>();
  final title = TextEditingController();
  final author = TextEditingController();
  Status status = Status.toRead;
  DateTime? started;
  bool favourite = false;

  @override
  void dispose() {
    title.dispose();
    author.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(height: CarbonSpacing.spacing06);
    return CarbonScreen(
      topBar: const CarbonAppBar(title: Text('Add a book')),
      maxWidth: 640,
      footer: CarbonButton.primary(
        onPressed: () => form.currentState!.submit(),
        child: const Text('Save book'),
      ),
      body: RawForm(
        key: form,
        onSubmitted: () => widget.onSave(
          Book(
            title.text.trim(),
            author.text.trim(),
            status: status,
            started: started,
            favourite: favourite,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CarbonTextField(
              labelText: 'Title',
              controller: title,
              textInputAction: TextInputAction.next,
              validator: (v) => (v ?? '').trim().isEmpty
                  ? 'Enter a title to save the book'
                  : null,
            ),
            gap,
            CarbonTextField(labelText: 'Author', controller: author),
            gap,
            // A control with no label of its own takes one from CarbonField,
            // which draws the focus rule under it when the focus comes by a key.
            CarbonField(
              labelText: 'Status',
              child: CarbonSegmentedButton<Status>(
                semanticLabel: 'Status',
                segments: [
                  for (final s in Status.values)
                    CarbonSegment(value: s, label: s.label),
                ],
                selected: {status},
                onSelectionChanged: (s) => setState(() => status = s.first),
              ),
            ),
            gap,
            CarbonDatePicker(
              labelText: 'Started on',
              hintText: 'Not started',
              value: started,
              firstDate: DateTime(2000),
              lastDate: DateTime(2100),
              // A Clear key under the calendar takes the day back.
              clearable: true,
              onChanged: (day) => setState(() => started = day),
            ),
            gap,
            CarbonCheckbox(
              value: favourite,
              onChanged: (v) => setState(() => favourite = v ?? false),
              label: const Text('A favourite'),
            ),
          ],
        ),
      ),
    );
  }
}

class _Settings extends StatelessWidget {
  const _Settings({
    required this.brightness,
    required this.ink,
    required this.onBrightness,
    required this.onInk,
  });

  final Brightness? brightness;
  final ShelfInk ink;
  final ValueChanged<Brightness?> onBrightness;
  final ValueChanged<ShelfInk> onInk;

  @override
  Widget build(BuildContext context) => CarbonScreen(
    topBar: const CarbonAppBar(title: Text('Settings')),
    maxWidth: 640,
    body: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CarbonField(
          labelText: 'Theme',
          child: CarbonSegmentedButton<Brightness?>(
            semanticLabel: 'Theme',
            segments: const [
              CarbonSegment(value: null, label: 'System'),
              CarbonSegment(
                value: Brightness.light,
                label: 'Day',
                icon: CarbonIcon(CarbonIcons.light),
              ),
              CarbonSegment(
                value: Brightness.dark,
                label: 'Night',
                icon: CarbonIcon(CarbonIcons.asleep),
              ),
            ],
            selected: {brightness},
            onSelectionChanged: (s) => onBrightness(s.first),
          ),
        ),
        const SizedBox(height: CarbonSpacing.spacing06),
        // The inks, one choice to a screen reader, each by its name and
        // its CarbonPaletteSwatch.
        CarbonField(
          labelText: 'Ink',
          child: CarbonRadioGroup<ShelfInk>(
            semanticLabel: 'Ink',
            options: shelfInks,
            groupValue: ink,
            labelOf: (i) => i.palette.label,
            secondaryOf: (i) => CarbonPaletteSwatch(palette: i.palette),
            onChanged: onInk,
          ),
        ),
      ],
    ),
  );
}
