// Shelf: a reading list in Lacquer, one file to copy as the start of an app. LacquerHost stands above the navigator
// (night, day or the device's, in one of the six lacquers); LacquerScaffold holds three places; the list pushes a
// book's page, which asks before it removes it; the form checks its fields on Save and takes a date; settings choose
// the appearance and the lacquer. Run the gallery of every part with `flutter run -t lib/gallery.dart`.
import 'package:lacquer_ui/lacquer_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
// lacquer_ui exports ui_core, not Flutter's widgets: material_ui brings MaterialApp and the widgets with it.
import 'package:material_ui/material_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Marcellus and Jost before the first frame, so no word shows in a fallback face.
  await lacquerLoadFonts();
  runApp(const ShelfApp());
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
  ThemeMode mode = ThemeMode.system;
  RawNamedPalette palette = LacquerThemeData.palettes.first;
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
  Widget build(BuildContext context) => MaterialApp(
    title: 'Shelf',
    debugShowCheckedModeBanner: false,
    // A pushed page slides in on Lacquer's spring.
    theme: ThemeData(
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: lacquerPageTransitions,
      ),
    ),
    // ui_core's 30 languages: a device in one of them hears the parts' shared words (Cancel, Close, Today) in it, and
    // in Arabic or Hebrew the app reads right to left. material_ui gives Material's own words, so the app needs no
    // flutter_localizations.
    supportedLocales: RawWidgetsLocalizations.supportedLocales,
    localizationsDelegates: const [
      RawWidgetsLocalizations.delegate,
      ...GlobalMaterialLocalizations.delegates,
    ],
    // One mount for the whole app: the theme by night and by day, the lacquer, the page's ground and the toasts.
    builder: (context, child) => LacquerHost(
      palette: palette,
      brightness: switch (mode) {
        ThemeMode.light => Brightness.light,
        ThemeMode.dark => Brightness.dark,
        ThemeMode.system => null,
      },
      child: child!,
    ),
    home: LacquerScaffold.branches(
      // The side column's name (from 1024 wide): a plain Text stands in the title's face, on the app bar's line.
      header: const Text('Shelf'),
      destinations: const [
        LacquerDestination(icon: LucideIcons.bookOpen, label: 'Books'),
        LacquerDestination(icon: LucideIcons.plus, label: 'Add'),
        LacquerDestination(icon: LucideIcons.settings, label: 'Settings'),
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
  const BooksPage({super.key, required this.books, required this.onRemove});

  /// The books, in order.
  final List<Book> books;

  /// Takes a book off the shelf.
  final ValueChanged<Book> onRemove;

  @override
  Widget build(BuildContext context) => LacquerScreen(
    topBar: const LacquerAppBar(title: 'Books'),
    body: books.isEmpty
        ? const LacquerStatusView(
            status: LacquerStatus.empty,
            title: 'No books yet',
            message: 'The books you add stand here.',
          )
        : LacquerListGroup(
            children: [
              for (final book in books)
                LacquerListTile(
                  title: book.title,
                  subtitle: book.author,
                  below: StatusTag(book),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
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
        title: 'Remove ${book.title}?',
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
        title: book.title,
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
              LacquerDescription('Author', book.author),
              LacquerDescription(
                'Started',
                // The day as the date field writes it, in the app's language.
                started == null
                    ? 'Not yet'
                    : RawWidgetsLocalizations.of(context)
                          .formatMediumDate(started),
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
    topBar: const LacquerAppBar(title: 'Add a book'),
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
            title: 'Finished',
            subtitle: 'Read to the end',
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

/// Settings: the appearance (the device's, day or night) and the lacquer, one of the six.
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

  /// The lacquer chosen.
  final RawNamedPalette palette;

  /// Chooses an appearance.
  final ValueChanged<ThemeMode> onMode;

  /// Chooses a lacquer.
  final ValueChanged<RawNamedPalette> onPalette;

  @override
  Widget build(BuildContext context) {
    final night = LacquerTheme.of(context).colors.brightness == Brightness.dark;
    return LacquerScreen(
      maxWidth: 640,
      topBar: const LacquerAppBar(title: 'Settings'),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const LacquerSectionHeader('Appearance'),
          LacquerSegmentedButton<ThemeMode>(
            semanticLabel: 'Appearance',
            expand: true,
            segments: const [
              LacquerSegment(value: ThemeMode.system, label: 'Device'),
              LacquerSegment(value: ThemeMode.dark, label: 'Night'),
              LacquerSegment(value: ThemeMode.light, label: 'Day'),
            ],
            selected: mode,
            onChanged: onMode,
          ),
          const SizedBox(height: LacquerSpacing.extraLarge),
          const LacquerSectionHeader('Lacquer'),
          // A row a lacquer: its name, and its colours by night or by day at the row's end.
          LacquerRadioGroup<RawNamedPalette>(
            semanticLabel: 'Lacquer',
            options: LacquerThemeData.palettes,
            groupValue: palette,
            labelOf: (option) => option.label,
            secondaryOf: (option) => Swatches(
              option.swatchesFor(night ? Brightness.dark : Brightness.light),
            ),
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
      ? const LacquerTag('Read', tone: LacquerTagTone.success)
      : book.started != null
      ? const LacquerTag('Reading', tone: LacquerTagTone.info)
      : const LacquerTag('To read');
}

/// A lacquer's colours, each a square strung in brass.
class Swatches extends StatelessWidget {
  /// The squares of [colors].
  const Swatches(this.colors, {super.key});

  /// The lacquer's swatches, the most telling first.
  final List<Color> colors;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: LacquerSpacing.tight,
      children: [
        for (final color in colors)
          DecoratedBox(
            decoration: BoxDecoration(
              color: color,
              border: Border.all(
                color: theme.colors.metal,
                width: theme.stroke,
              ),
            ),
            child: const SizedBox.square(dimension: 16),
          ),
      ],
    );
  }
}
