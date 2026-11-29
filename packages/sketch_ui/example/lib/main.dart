// Shelf: a reading list in Sketch, one file to copy as the start of an app.
// SketchHost stands above the navigator (by day, by night or as the device
// is, in one of the six inks), and SketchScaffold.branches holds three
// places. Books is a group of rows, each swiping to remove; a row pushes the
// book's page with MaterialPageRoute (the theme's sketchPageTransitions
// draws Sketch's page change). Removing a book asks first in a dialog and
// offers an undo. Add is a form in a RawForm that says what is missing.
// Settings choose day or night and the ink, each ink a radio with its
// swatches. Run the gallery of every part with
// `flutter run -t lib/gallery.dart`.
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sketch_ui/sketch_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // The faces before the first frame, so the words never show in a
  // fallback face.
  await sketchLoadFonts();
  runApp(const ShelfApp());
}

/// Where a book stands.
enum Status {
  /// Not started.
  toRead('To read', SketchTone.neutral),

  /// Being read.
  reading('Reading', SketchTone.info),

  /// Finished.
  done('Done', SketchTone.success);

  const Status(this.label, this.tone);

  /// Its words.
  final String label;

  /// Its tag's tone.
  final SketchTone tone;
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
  RawNamedPalette palette = SketchThemeData.palettes.first;
  int place = 0;
  final books = <Book>[
    Book(
      'The Left Hand of Darkness',
      'Ursula K. Le Guin',
      status: Status.reading,
      started: DateTime(2026, 11, 3),
    ),
    Book(
      'Piranesi',
      'Susanna Clarke',
      status: Status.done,
      started: DateTime(2026, 9, 2),
      favourite: true,
    ),
    const Book('Middlemarch', 'George Eliot'),
    const Book('Braiding Sweetgrass', 'Robin Wall Kimmerer'),
  ];

  // Asks first, then removes [book] and offers it back; whether it went.
  Future<bool> _remove(BuildContext context, Book book) async {
    final sure = await showSketchDialog<bool>(
      context: context,
      builder: (context) => SketchDialog(
        title: 'Remove “${book.title}”?',
        content: const Text('It leaves your shelf.'),
        actions: [
          SketchButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Keep it'),
          ),
          SketchButton.primary(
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
    showSketchToast(
      context,
      'Removed “${book.title}”',
      actionLabel: 'Undo',
      onAction: () => setState(() => books.insert(at, book)),
    );
    return true;
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Shelf',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: sketchPageTransitions,
      ),
    ),
    localizationsDelegates: const [
      ...GlobalMaterialLocalizations.delegates,
      RawWidgetsLocalizations.delegate,
    ],
    supportedLocales: const [Locale('en'), Locale('ar')],
    builder: (context, child) =>
        SketchHost(palette: palette, brightness: brightness, child: child!),
    home: SketchScaffold.branches(
      destinations: const [
        SketchDestination(icon: LucideIcons.bookOpen, label: 'Books'),
        SketchDestination(icon: LucideIcons.plus, label: 'Add'),
        SketchDestination(icon: LucideIcons.settings, label: 'Settings'),
      ],
      selectedIndex: place,
      onDestinationSelected: (i) => setState(() => place = i),
      branches: [
        (context) => _Books(books: books, onRemove: _remove),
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

typedef _Remove = Future<bool> Function(BuildContext context, Book book);

class _Books extends StatelessWidget {
  const _Books({required this.books, required this.onRemove});

  final List<Book> books;
  final _Remove onRemove;

  @override
  Widget build(BuildContext context) => SketchScreen(
    topBar: const SketchAppBar(title: 'Books'),
    maxWidth: 640,
    body: books.isEmpty
        ? const Text('No books on the shelf.')
        : SketchListGroup(
            header: '${books.length} books',
            children: [
              for (final book in books)
                SketchSwipeRow(
                  key: ObjectKey(book),
                  endActions: [
                    SketchSwipeAction(
                      label: 'Remove',
                      icon: LucideIcons.trash2,
                      isDestructiveAction: true,
                      onPressed: () => onRemove(context, book),
                    ),
                  ],
                  child: SketchListTile(
                    title: Text(book.title),
                    subtitle: Text(book.author),
                    trailing: SketchTag(
                      label: book.status.label,
                      tone: book.status.tone,
                    ),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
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
  const _BookPage({required this.book, required this.onRemove});

  final Book book;
  final _Remove onRemove;

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final started = book.started;
    return SketchScreen(
      topBar: SketchAppBar(
        title: book.title,
        leading: SketchAppBar.autoLeading(context),
      ),
      maxWidth: 640,
      footer: SketchButton(
        isDestructiveAction: true,
        onPressed: () async {
          final navigator = Navigator.of(context);
          if (await onRemove(context, book)) navigator.pop();
        },
        child: const Text('Remove'),
      ),
      body: SketchCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(book.author, style: context.sketchTheme.textTheme.title),
            const SizedBox(height: SketchSpacing.small),
            SketchTag(label: book.status.label, tone: book.status.tone),
            const SizedBox(height: SketchSpacing.regular),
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
    const gap = SizedBox(height: SketchSpacing.large);
    return SketchScreen(
      topBar: const SketchAppBar(title: 'Add a book'),
      maxWidth: 640,
      footer: SketchButton.primary(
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
            SketchTextField(
              labelText: 'Title',
              controller: title,
              textInputAction: TextInputAction.next,
              validator: (v) => (v ?? '').trim().isEmpty
                  ? 'Enter a title to save the book'
                  : null,
            ),
            gap,
            SketchTextField(labelText: 'Author', controller: author),
            gap,
            // A control with no label of its own takes one from SketchField,
            // which draws the zigzag under it when the focus comes by a key.
            SketchField(
              labelText: 'Status',
              child: SketchSegmentedButton<Status>(
                semanticLabel: 'Status',
                segments: [
                  for (final s in Status.values)
                    SketchSegment(value: s, label: s.label),
                ],
                selected: {status},
                onSelectionChanged: (s) => setState(() => status = s.first),
              ),
            ),
            gap,
            SketchDatePicker(
              labelText: 'Started on',
              hintText: 'Not started',
              value: started,
              firstDate: DateTime(2000),
              lastDate: DateTime(2100),
              onChanged: (day) => setState(() => started = day),
              // A Clear key under the calendar takes the day back.
              onCleared: () => setState(() => started = null),
            ),
            gap,
            SketchCheckbox(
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
    required this.palette,
    required this.onBrightness,
    required this.onPalette,
  });

  final Brightness? brightness;
  final RawNamedPalette palette;
  final ValueChanged<Brightness?> onBrightness;
  final ValueChanged<RawNamedPalette> onPalette;

  @override
  Widget build(BuildContext context) => SketchScreen(
    topBar: const SketchAppBar(title: 'Settings'),
    maxWidth: 640,
    body: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SketchField(
          labelText: 'Theme',
          child: SketchSegmentedButton<Brightness?>(
            semanticLabel: 'Theme',
            segments: const [
              SketchSegment(value: null, label: 'System'),
              SketchSegment(
                value: Brightness.light,
                label: 'Day',
                icon: LucideIcons.sun,
              ),
              SketchSegment(
                value: Brightness.dark,
                label: 'Night',
                icon: LucideIcons.moon,
              ),
            ],
            selected: {brightness},
            onSelectionChanged: (s) => onBrightness(s.first),
          ),
        ),
        const SizedBox(height: SketchSpacing.large),
        // The six inks, one choice of six to a screen reader, each by its
        // name and its swatches.
        SketchField(
          labelText: 'Ink',
          child: SketchRadioGroup<RawNamedPalette>(
            semanticLabel: 'Ink',
            options: SketchThemeData.palettes,
            groupValue: palette,
            labelOf: (p) => p.label,
            secondaryOf: (p) => _Swatches(palette: p),
            onChanged: onPalette,
          ),
        ),
      ],
    ),
  );
}

// A palette's first three swatches, by day or by night, each a circle drawn
// in pencil.
class _Swatches extends StatelessWidget {
  const _Swatches({required this.palette});

  final RawNamedPalette palette;

  @override
  Widget build(BuildContext context) {
    final c = context.sketchTheme.colors;
    final swatches = c.brightness == Brightness.dark
        ? palette.darkSwatches
        : palette.swatches;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final colour in swatches.take(3))
          Padding(
            padding: const EdgeInsetsDirectional.only(end: SketchSpacing.tight),
            child: SizedBox.square(
              dimension: 16,
              child: SketchFrame(
                ink: SketchInk(
                  round: true,
                  fill: colour,
                  edge: c.pencil,
                  stroke: 1.2,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
