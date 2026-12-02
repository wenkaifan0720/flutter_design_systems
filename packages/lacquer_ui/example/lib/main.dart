// Shelf: a reading list in Lacquer, one file to copy as the start of an app. LacquerApp is the whole app, with no
// Material (night, day or the device's, in Laque noire or a lacquer of the app's own); LacquerScaffold holds three
// places; the list pushes a book's page, which asks before it removes it; the form checks its fields on Save and takes
// a date; settings choose the appearance and the lacquer. Run the gallery of every part with
// `flutter run -t lib/gallery.dart`.
import 'package:lacquer_ui/lacquer_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Marcellus and Jost before the first frame, so no word shows in a fallback face.
  await lacquerLoadFonts();
  runApp(const ShelfApp());
}

/// A lacquer of the app's own, beside Laque noire: its first swatch the page's lacquer, its second the brass, its
/// third the red lacquer of the main action, by day and by night.
const RawNamedPalette indigo = RawNamedPalette(
  id: 'indigo',
  label: 'Indigo',
  swatches: [Color(0xFFE3E7EE), Color(0xFF7A6230), Color(0xFFA8283A)],
  darkSwatches: [Color(0xFF0D1A3A), Color(0xFFCDAE6A), Color(0xFFC23A48)],
);

/// The lacquers Settings offers.
const List<RawNamedPalette> shelfPalettes = [
  LacquerThemeData.defaultPalette,
  indigo,
];

/// Night, day, or as the device is.
enum Appearance {
  /// As the device is.
  device,

  /// By night.
  night,

  /// By day.
  day,
}

/// A book on the shelf.
@immutable
class Book {
  /// A book called [title], by [author], begun on [started] (null: not yet).
  const Book(this.title, this.author, {this.started, this.finished = false});

  /// Its title.
  final String title;

  /// Who wrote it.
  final String author;

  /// When reading began; null while it waits.
  final DateTime? started;

  /// Whether it has been read to the end.
  final bool finished;
}

/// The app: its appearance, its lacquer and the shelf, above the three places.
class ShelfApp extends StatefulWidget {
  /// Creates the app.
  const ShelfApp({super.key});

  @override
  State<ShelfApp> createState() => _ShelfAppState();
}

class _ShelfAppState extends State<ShelfApp> {
  Appearance appearance = Appearance.device;
  RawNamedPalette palette = LacquerThemeData.defaultPalette;
  int place = 0;
  final books = <Book>[
    Book(
      'Piranesi',
      'Susanna Clarke',
      started: DateTime(2026, 10, 2),
      finished: true,
    ),
    Book(
      'The Left Hand of Darkness',
      'Ursula K. Le Guin',
      started: DateTime(2026, 11, 9),
    ),
    const Book('Middlemarch', 'George Eliot'),
  ];

  @override
  Widget build(BuildContext context) => LacquerApp(
    title: 'Shelf',
    debugShowCheckedModeBanner: false,
    // The theme by night and by day in the lacquer chosen, Lacquer's page change, the toasts and ui_core's words.
    palette: palette,
    brightness: switch (appearance) {
      Appearance.device => null,
      Appearance.night => Brightness.dark,
      Appearance.day => Brightness.light,
    },
    // ui_core's 30 languages: a device in one of them hears the parts' shared words (Cancel, Close, Today) in it, and
    // in Arabic or Hebrew the app reads right to left.
    supportedLocales: RawWidgetsLocalizations.supportedLocales,
    home: LacquerScaffold.branches(
      // The side column's name (from 1024 wide): a plain Text stands in the title's face, on the app bar's line.
      header: const Text('Shelf'),
      destinations: const [
        LacquerDestination(
          icon: Icon(LucideIcons.bookOpen),
          label: Text('Books'),
        ),
        LacquerDestination(icon: Icon(LucideIcons.plus), label: Text('Add')),
        LacquerDestination(
          icon: Icon(LucideIcons.settings),
          label: Text('Settings'),
        ),
      ],
      selectedIndex: place,
      onDestinationSelected: (index) => setState(() => place = index),
      branches: [
        (context) => BooksPage(
          books: books,
          onRemove: (book) => setState(() => books.remove(book)),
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
  const BooksPage({super.key, required this.books, required this.onRemove});

  /// The books, in order.
  final List<Book> books;

  /// Takes a book off the shelf.
  final ValueChanged<Book> onRemove;

  @override
  Widget build(BuildContext context) => LacquerScreen(
    topBar: const LacquerAppBar(title: Text('Books')),
    body: books.isEmpty
        ? const LacquerStatusView(
            status: LacquerStatus.empty,
            title: Text('No books yet'),
            message: Text('The books you add stand here.'),
          )
        : LacquerListGroup(
            children: [
              for (final book in books)
                LacquerListTile(
                  title: Text(book.title),
                  subtitle: Text(book.author),
                  below: StatusTag(book),
                  onTap: () => Navigator.of(context).push(
                    LacquerPageRoute<void>(
                      builder: (context) =>
                          BookPage(book: book, onRemove: onRemove),
                    ),
                  ),
                ),
            ],
          ),
  );
}

/// One book's page, pushed over the shelf: the way back is in its bar.
class BookPage extends StatelessWidget {
  /// The page of [book]; [onRemove] takes it off the shelf.
  const BookPage({super.key, required this.book, required this.onRemove});

  /// The book shown.
  final Book book;

  /// Takes the book off the shelf.
  final ValueChanged<Book> onRemove;

  Future<void> _remove(BuildContext context) async {
    // A dialog pops with the answer: true to remove, false or null (dismissed) to keep.
    final remove = await showLacquerDialog<bool>(
      context: context,
      builder: (context) => LacquerDialog(
        title: Text('Remove ${book.title}?'),
        content: const Text('It leaves your shelf. You can add it again.'),
        actions: [
          LacquerButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Keep'),
          ),
          LacquerButton.primary(
            isDestructiveAction: true,
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (remove != true || !context.mounted) return;
    onRemove(book);
    Navigator.of(context).pop();
    showLacquerToast(context, 'Removed ${book.title}');
  }

  @override
  Widget build(BuildContext context) {
    final started = book.started;
    return LacquerScreen(
      // A page of words reads in a column, not across a desk.
      maxWidth: 640,
      topBar: LacquerAppBar(
        title: Text(book.title),
        onBack: () => Navigator.of(context).maybePop(),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: LacquerSpacing.large,
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: StatusTag(book),
          ),
          LacquerDescriptionList(
            entries: [
              LacquerDescription(Text('Author'), Text(book.author)),
              LacquerDescription(
                Text('Started'),
                // The day as the date field writes it, in the app's language.
                Text(
                  started == null
                      ? 'Not yet'
                      : RawWidgetsLocalizations.of(context)
                            .formatMediumDate(started),
                ),
              ),
            ],
          ),
        ],
      ),
      footer: LacquerButton(
        icon: const Icon(LucideIcons.trash2),
        isDestructiveAction: true,
        onPressed: () => _remove(context),
        child: const Text('Remove from the shelf'),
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
  // The form's key reaches its state from the button; under a Builder, RawForm.of(context) does the same.
  final form = GlobalKey<RawFormState>();
  final title = TextEditingController(), author = TextEditingController();
  DateTime? started;
  bool finished = false;

  @override
  void dispose() {
    title.dispose();
    author.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LacquerScreen(
    // A form on a desk reads about a line of text wide.
    maxWidth: 640,
    topBar: const LacquerAppBar(title: Text('Add a book')),
    body: RawForm(
      key: form,
      // Called by submit() once every field is valid; otherwise the first wrong one takes the focus.
      onSubmitted: () {
        widget.onAdd(
          Book(
            title.text.trim(),
            author.text.trim(),
            started: started,
            finished: finished,
          ),
        );
        showLacquerToast(context, 'Added ${title.text.trim()}');
        form.currentState!.reset();
        title.clear();
        author.clear();
        setState(() {
          started = null;
          finished = false;
        });
      },
      // Fields down a form keep one rhythm: LacquerSpacing.large between them.
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: LacquerSpacing.large,
        children: [
          LacquerTextField(
            labelText: 'Title',
            controller: title,
            textInputAction: TextInputAction.next,
            validator: (value) =>
                (value ?? '').trim().isEmpty ? 'Give the book a title.' : null,
          ),
          LacquerTextField(
            labelText: 'Author',
            controller: author,
            validator: (value) =>
                (value ?? '').trim().isEmpty ? 'Say who wrote it.' : null,
          ),
          LacquerDatePicker(
            labelText: 'Started on',
            hintText: 'Not yet',
            value: started,
            firstDate: DateTime(1900),
            lastDate: DateTime.now(),
            onChanged: (day) => setState(() => started = day),
          ),
          // On the form's edge, as the labels above it are; in a list group it keeps a row's inset.
          LacquerSwitchListTile(
            title: const Text('Finished'),
            subtitle: const Text('Read to the end'),
            contentPadding: EdgeInsets.zero,
            value: finished,
            onChanged: (value) => setState(() => finished = value),
          ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: LacquerButton.primary(
              onPressed: () => form.currentState!.submit(),
              child: const Text('Save'),
            ),
          ),
        ],
      ),
    ),
  );
}

/// Settings: the appearance (the device's, day or night) and the lacquer, Laque noire or the app's own.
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

  /// The lacquer chosen.
  final RawNamedPalette palette;

  /// Chooses an appearance.
  final ValueChanged<Appearance> onAppearance;

  /// Chooses a lacquer.
  final ValueChanged<RawNamedPalette> onPalette;

  @override
  Widget build(BuildContext context) {
    return LacquerScreen(
      maxWidth: 640,
      topBar: const LacquerAppBar(title: Text('Settings')),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const LacquerSectionHeader(Text('Appearance')),
          LacquerSegmentedButton<Appearance>(
            semanticLabel: 'Appearance',
            expand: true,
            segments: const [
              LacquerSegment(value: Appearance.device, label: Text('Device')),
              LacquerSegment(value: Appearance.night, label: Text('Night')),
              LacquerSegment(value: Appearance.day, label: Text('Day')),
            ],
            value: appearance,
            onChanged: onAppearance,
          ),
          const SizedBox(height: LacquerSpacing.extraLarge),
          const LacquerSectionHeader(Text('Lacquer')),
          // A row a lacquer: its name, and its swatch by night or by day at the row's end.
          LacquerRadioGroup<RawNamedPalette>(
            semanticLabel: 'Lacquer',
            options: shelfPalettes,
            groupValue: palette,
            labelOf: (option) => option.label,
            secondaryOf: (option) => LacquerPaletteSwatch(palette: option),
            onChanged: onPalette,
          ),
        ],
      ),
    );
  }
}

/// Where a book stands: read, being read, or waiting.
class StatusTag extends StatelessWidget {
  /// The tag for [book].
  const StatusTag(this.book, {super.key});

  /// The book.
  final Book book;

  @override
  Widget build(BuildContext context) => book.finished
      ? const LacquerTag(Text('Read'), tone: LacquerTone.success)
      : book.started != null
      ? const LacquerTag(Text('Reading'), tone: LacquerTone.info)
      : const LacquerTag(Text('To read'));
}
