// Shelf: a reading list in Cyberdeck, one file to copy as the start of an
// app. CyberdeckHost stands above the navigator (night, day or the
// platform's, in one of the six palettes); CyberdeckScaffold.branches holds
// three places; the list pushes a book's page, which asks before it deletes
// it and offers an undo; the form says what is missing; settings choose
// night or day and the palette. Run the gallery of every part with
// `flutter run -t lib/gallery.dart`.
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // The faces before the first frame, so the words never show in a
  // fallback face.
  await cyberdeckLoadFonts();
  runApp(const ShelfApp());
}

/// A book on the shelf.
@immutable
class Book {
  /// A book called [title], by [author], [read] of the way through.
  const Book(this.title, this.author, {this.read = 0});

  /// Its title.
  final String title;

  /// Who wrote it.
  final String author;

  /// How far through it is, from 0 to 1.
  final double read;
}

/// The app: night or day, the palette and the shelf, above three places.
class ShelfApp extends StatefulWidget {
  /// Creates the app.
  const ShelfApp({super.key});

  @override
  State<ShelfApp> createState() => _ShelfAppState();
}

class _ShelfAppState extends State<ShelfApp> {
  Brightness? brightness = Brightness.dark;
  RawNamedPalette palette = CyberdeckThemeData.palettes.first;
  int place = 0;
  final books = <Book>[
    const Book('The Left Hand of Darkness', 'Ursula K. Le Guin', read: .62),
    const Book('Piranesi', 'Susanna Clarke', read: 1),
    const Book('Braiding Sweetgrass', 'Robin Wall Kimmerer', read: .18),
    const Book('Middlemarch', 'George Eliot'),
  ];

  void _delete(BuildContext context, Book book) {
    final at = books.indexOf(book);
    setState(() => books.remove(book));
    showCyberdeckToast(
      context,
      'Deleted “${book.title}”',
      actionLabel: 'Undo',
      onAction: () => setState(() => books.insert(at, book)),
    );
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Shelf',
    theme: ThemeData(
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: cyberdeckPageTransitions,
      ),
    ),
    localizationsDelegates: const [
      ...GlobalMaterialLocalizations.delegates,
      RawWidgetsLocalizations.delegate,
    ],
    supportedLocales: const [Locale('en'), Locale('ar')],
    builder: (context, child) =>
        CyberdeckHost(palette: palette, brightness: brightness, child: child!),
    home: CyberdeckScaffold.branches(
      destinations: const [
        CyberdeckDestination(icon: LucideIcons.library, label: 'Books'),
        CyberdeckDestination(icon: LucideIcons.plus, label: 'Add'),
        CyberdeckDestination(icon: LucideIcons.settings, label: 'Settings'),
      ],
      selectedIndex: place,
      onDestinationSelected: (i) => setState(() => place = i),
      branches: [
        (context) => _Books(books: books, onDelete: _delete),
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
  const _Books({required this.books, required this.onDelete});

  final List<Book> books;
  final void Function(BuildContext context, Book book) onDelete;

  @override
  Widget build(BuildContext context) => CyberdeckScreen(
    topBar: const CyberdeckAppBar(title: 'Shelf'),
    body: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final book in books)
          CyberdeckListTile(
            title: Text(book.title),
            subtitle: Text(book.author),
            trailing: book.read >= 1
                ? const CyberdeckTag(
                    label: 'Finished',
                    tone: CyberdeckTagTone.success,
                  )
                : null,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (context) => _BookPage(book: book, onDelete: onDelete),
              ),
            ),
          ),
      ],
    ),
  );
}

class _BookPage extends StatelessWidget {
  const _BookPage({required this.book, required this.onDelete});

  final Book book;
  final void Function(BuildContext context, Book book) onDelete;

  Future<void> _confirm(BuildContext context) async {
    final yes = await showCyberdeckDialog<bool>(
      context: context,
      builder: (context) => CyberdeckDialog(
        title: 'Delete “${book.title}”?',
        isDestructive: true,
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
    if (yes != true || !context.mounted) return;
    Navigator.of(context).pop();
    onDelete(context, book);
  }

  @override
  Widget build(BuildContext context) => CyberdeckScreen(
    topBar: CyberdeckAppBar(
      title: book.title,
      onBack: () => Navigator.of(context).pop(),
      actions: [
        CyberdeckIconButton(
          icon: const Icon(LucideIcons.trash2),
          semanticLabel: 'Delete book',
          onPressed: () => _confirm(context),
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
    topBar: const CyberdeckAppBar(title: 'Add book'),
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

// A palette's swatches in the current night or day.
class _Swatches extends StatelessWidget {
  const _Swatches(this.palette);

  final RawNamedPalette palette;

  @override
  Widget build(BuildContext context) {
    final colors = context.cyberdeckTheme.colors;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final swatch in palette.swatchesFor(colors.brightness))
          Container(
            width: 14,
            height: 14,
            margin: const EdgeInsetsDirectional.only(end: 4),
            decoration: BoxDecoration(
              color: swatch,
              border: Border.all(color: colors.edge),
            ),
          ),
      ],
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
  Widget build(BuildContext context) => CyberdeckScreen(
    topBar: const CyberdeckAppBar(title: 'Settings'),
    body: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const CyberdeckFieldLabel('Theme'),
        CyberdeckSegmentedButton<Brightness?>(
          segments: const [
            CyberdeckSegment(value: null, label: 'System'),
            CyberdeckSegment(value: Brightness.light, label: 'Day'),
            CyberdeckSegment(value: Brightness.dark, label: 'Night'),
          ],
          selected: brightness,
          semanticLabel: 'Theme',
          onSelectionChanged: onBrightness,
        ),
        const CyberdeckSectionHeader(title: 'Palette'),
        // Each palette by its name, its swatches after it (the first is the
        // fill ink), outlined so a pale one shows on the ground.
        CyberdeckRadioGroup<RawNamedPalette>(
          options: CyberdeckThemeData.palettes,
          groupValue: palette,
          labelOf: (p) => p.label,
          secondaryOf: (p) => _Swatches(p),
          semanticLabel: 'Palette',
          onChanged: onPalette,
        ),
      ],
    ),
  );
}
