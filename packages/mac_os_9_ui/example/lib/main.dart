import 'package:mac_os_9_ui/mac_os_9_ui.dart';

void main() => runApp(const Example());

/// A list of books in a window.
class Example extends StatelessWidget {
  /// The example.
  const Example({super.key});

  @override
  Widget build(BuildContext context) =>
      const MacOs9App(title: 'Books', home: Books());
}

/// A book, and whether it has been read.
typedef Book = ({String title, String author, bool isRead});

/// The books, and what can be done with them.
class Books extends StatefulWidget {
  /// The books.
  const Books({super.key});

  @override
  State<Books> createState() => _BooksState();
}

class _BooksState extends State<Books> {
  final List<Book> _books = [
    (title: 'Middlemarch', author: 'George Eliot', isRead: true),
    (title: 'The Waves', author: 'Virginia Woolf', isRead: false),
    (title: 'Kindred', author: 'Octavia E. Butler', isRead: false),
  ];
  Set<Book> _selected = {};

  // Where the window is, and how large.
  Rect _place = const Rect.fromLTWH(40, 40, 460, 300);
  bool _isCollapsed = false;

  Future<void> _add() async {
    final book = await showMacOs9Dialog<Book>(
      context: context,
      builder: (context) => const BookDialog(),
    );
    if (book != null) setState(() => _books.add(book));
  }

  Future<void> _remove() async {
    final sure = await showMacOs9Dialog<bool>(
      context: context,
      isAlert: true,
      builder: (context) => MacOs9Alert(
        message: Text('Remove “${_selected.first.title}” from the list?'),
        detail: const Text('You can’t undo this.'),
        actions: [
          MacOs9Button(
            isCancel: true,
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          MacOs9Button(
            isDefault: true,
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (sure != true) return;
    setState(() {
      _books.removeWhere(_selected.contains);
      _selected = {};
    });
  }

  void _check(Book book, bool isRead) => setState(() {
    final next = (title: book.title, author: book.author, isRead: isRead);
    _books[_books.indexOf(book)] = next;
    if (_selected.remove(book)) _selected = {..._selected, next};
  });

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: const Color(0xFF9999CC),
    child: SafeArea(
      child: Column(
        children: [
          MacOs9MenuBar(
            semanticLabel: 'Books',
            menus: [
              MacOs9MenuEntry(
                label: 'Book',
                children: [
                  MacOs9MenuEntry(label: 'Add…', onPressed: _add),
                  const MacOs9MenuEntry.divider(),
                  MacOs9MenuEntry(
                    label: 'Remove…',
                    onPressed: _selected.isEmpty ? null : _remove,
                  ),
                ],
              ),
            ],
          ),
          Expanded(
            child: MediaQuery.sizeOf(context).width < 600
                ? _window()
                : Stack(
                    children: [
                      Positioned.fromRect(
                        rect: _place,
                        child: Align(
                          alignment: Alignment.topLeft,
                          child: _window(isMovable: true),
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    ),
  );

  Widget _window({bool isMovable = false}) {
    final read = _books.where((book) => book.isRead).length;
    return MacOs9Window(
      title: const Text('Books'),
      info: Text('$read of ${_books.length} read'),
      isCollapsed: isMovable && _isCollapsed,
      onCollapsedChanged: isMovable
          ? (isCollapsed) => setState(() => _isCollapsed = isCollapsed)
          : null,
      place: isMovable ? _place : null,
      onPlaceChanged: isMovable
          ? (place) => setState(() => _place = place)
          : null,
      child: MacOs9Table<Book>(
        hasFrame: false,
        semanticLabel: 'Books',
        columns: [
          MacOs9TableColumn(
            label: 'Title',
            textOf: (book) => book.title,
            width: 180,
          ),
          MacOs9TableColumn(
            label: 'Author',
            textOf: (book) => book.author,
            width: 150,
          ),
        ],
        rows: [..._books],
        selected: _selected,
        onSelected: (books) => setState(() => _selected = books),
        isChecked: (book) => book.isRead,
        onChecked: _check,
      ),
    );
  }
}

/// A form for a book; it closes with the book.
class BookDialog extends StatefulWidget {
  /// The form.
  const BookDialog({super.key});

  @override
  State<BookDialog> createState() => _BookDialogState();
}

class _BookDialogState extends State<BookDialog> {
  String _title = '', _author = '';
  bool _isRead = false;

  @override
  Widget build(BuildContext context) => MacOs9Dialog(
    title: const Text('Add Book'),
    width: 300,
    actions: [
      MacOs9Button(
        isCancel: true,
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      MacOs9Button(
        isDefault: true,
        onPressed: _title.trim().isEmpty
            ? null
            : () => Navigator.pop(context, (
                title: _title.trim(),
                author: _author.trim(),
                isRead: _isRead,
              )),
        child: const Text('Add'),
      ),
    ],
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        MacOs9Field(
          labelText: 'Title:',
          labelWidth: 56,
          child: MacOs9TextField(
            autofocus: true,
            onChanged: (title) => setState(() => _title = title),
          ),
        ),
        MacOs9Field(
          labelText: 'Author:',
          labelWidth: 56,
          child: MacOs9TextField(
            onChanged: (author) => setState(() => _author = author),
          ),
        ),
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 56),
          child: MacOs9Checkbox(
            label: const Text('Read'),
            value: _isRead,
            onChanged: (isRead) => setState(() => _isRead = isRead!),
          ),
        ),
      ],
    ),
  );
}
