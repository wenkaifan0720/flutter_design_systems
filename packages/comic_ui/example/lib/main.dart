// A first app on Comic: a list of books with a button that adds one. Shelf,
// the reading list in the README's pictures, is lib/shelf.dart
// (`flutter run -t lib/shelf.dart`); lib/gallery.dart
// (`flutter run -t lib/gallery.dart`) has every component on a page of its
// own.
import 'package:comic_ui/comic_ui.dart';

void main() => runApp(const BooksApp());

/// The app, in Comic's own colours by day or by night, as the device is.
class BooksApp extends StatelessWidget {
  const BooksApp({super.key});

  @override
  Widget build(BuildContext context) =>
      const ComicApp(title: 'Books', home: BooksPage());
}

/// The books, and a button that adds one.
class BooksPage extends StatefulWidget {
  const BooksPage({super.key});

  @override
  State<BooksPage> createState() => _BooksPageState();
}

class _BooksPageState extends State<BooksPage> {
  final List<String> _books = ['Stoner', 'Middlemarch', 'Beloved'];

  void _add() {
    setState(() => _books.add('Book ${_books.length + 1}'));
    showComicToast(context, 'Added ${_books.last}');
  }

  @override
  Widget build(BuildContext context) => ComicScaffold(
    topBar: ComicAppBar(
      title: const Text('Books'),
      actions: [
        ComicIconButton(
          const Icon(ComicGlyphs.add),
          semanticLabel: 'Add a book',
          onPressed: _add,
        ),
      ],
    ),
    body: ComicListSection(
      children: [
        for (final book in _books)
          ComicListTile(
            leading: const Icon(ComicGlyphs.book),
            title: Text(book),
            onTap: () {},
          ),
      ],
    ),
  );
}
