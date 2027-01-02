import 'package:windows_95_ui/windows_95_ui.dart';

import 'task_bar.dart';

void main() => runApp(const Example());

/// A list of books: a window on a desktop, and a page on a phone.
class Example extends StatelessWidget {
  /// The example.
  const Example({super.key});

  @override
  Widget build(BuildContext context) =>
      const Win95App(title: 'Books', home: Books());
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

  Future<void> _add() async {
    final book = await showWin95Dialog<Book>(
      context: context,
      builder: (context) => const BookDialog(),
    );
    if (book != null) setState(() => _books.add(book));
  }

  Future<void> _remove(Set<Book> books) async {
    final sure = await showWin95Dialog<bool>(
      context: context,
      isAlert: true,
      builder: (context) => Win95MessageBox(
        title: const Text('Remove Book'),
        message: const Text('Do you want to remove it from the list?'),
        actions: [
          Win95Button(
            isDefault: true,
            onPressed: () => Navigator.pop(context, true),
            child: const Win95AccessText('&Yes'),
          ),
          Win95Button(
            onPressed: () => Navigator.pop(context),
            child: const Win95AccessText('&No'),
          ),
        ],
      ),
    );
    if (sure != true) return;
    setState(() {
      _books.removeWhere(books.contains);
      _selected = {};
    });
  }

  void _check(Book book, bool isRead) => setState(() {
    final next = (title: book.title, author: book.author, isRead: isRead);
    _books[_books.indexOf(book)] = next;
    if (_selected.remove(book)) _selected = {..._selected, next};
  });

  String get _read =>
      '${_books.where((book) => book.isRead).length} of ${_books.length} read';

  @override
  Widget build(BuildContext context) =>
      MediaQuery.sizeOf(context).width < 600 ? _page() : _desktop();

  Widget _desktop() => ColoredBox(
    color: Win95Theme.of(context).colors.desktop,
    child: SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Center(
              child: SizedBox.fromSize(
                // The rows are higher for a finger.
                size: Win95Theme.isTouched(context)
                    ? const Size(640, 480)
                    : const Size(420, 300),
                child: _window(),
              ),
            ),
          ),
          TaskBar(windows: const ['Books'], active: 0, onSelected: (window) {}),
        ],
      ),
    ),
  );

  // What the menus and the tool bar do is in the title bar and in a menu of each
  // row, and the two columns are two lines.
  Widget _page() => Column(
    children: [
      Win95AppBar(
        title: const Text('Books'),
        actions: [
          Win95IconButton(
            icon: const Win95Icon(Win95Icons.add),
            semanticLabel: 'Add a book',
            onPressed: _add,
          ),
        ],
      ),
      Expanded(
        child: ListView(
          padding: const EdgeInsets.all(10),
          children: [
            Win95SectionHeader(
              title: const Text('All books'),
              trailing: Text(_read),
            ),
            Win95List(
              semanticLabel: 'Books',
              children: [
                for (final book in _books)
                  Win95ListTile(
                    title: Text(book.title),
                    description: Text(book.author),
                    isSelected: book.isRead,
                    onSelectedChanged: (isRead) => _check(book, isRead),
                    trailing: Win95Menu(
                      entries: [
                        Win95MenuEntry(
                          label: '&Remove...',
                          onPressed: () => _remove({book}),
                        ),
                      ],
                      builder: (context, menu) => Win95IconButton(
                        icon: const Win95Icon(Win95Icons.more),
                        semanticLabel: 'More for ${book.title}',
                        onPressed: menu.toggle,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    ],
  );

  Widget _window() {
    final remove = _selected.isEmpty ? null : () => _remove(_selected);
    return Win95Window(
      title: const Text('Books'),
      menuBar: Win95MenuBar(
        menus: [
          Win95MenuEntry(
            label: '&Book',
            children: [
              Win95MenuEntry(label: '&Add...', onPressed: _add),
              const Win95MenuEntry.divider(),
              Win95MenuEntry(label: '&Remove...', onPressed: remove),
            ],
          ),
        ],
      ),
      toolbar: Win95Toolbar(
        semanticLabel: 'Books',
        children: [
          Win95ToolButton(onPressed: _add, child: const Text('Add')),
          Win95ToolButton(onPressed: remove, child: const Text('Remove')),
        ],
      ),
      statusBar: Win95StatusBar(panes: [Win95StatusPane(Text(_read))]),
      child: Win95Table<Book>(
        semanticLabel: 'Books',
        columns: [
          Win95TableColumn(
            label: 'Title',
            textOf: (book) => book.title,
            width: 200,
          ),
          Win95TableColumn(
            label: 'Author',
            textOf: (book) => book.author,
            width: 180,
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
  Widget build(BuildContext context) => Win95Dialog(
    title: const Text('Add Book'),
    width: 260,
    actions: [
      Win95Button(
        isDefault: true,
        onPressed: _title.trim().isEmpty
            ? null
            : () => Navigator.pop(context, (
                title: _title.trim(),
                author: _author.trim(),
                isRead: _isRead,
              )),
        child: const Text('OK'),
      ),
      Win95Button(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
    ],
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Win95TextField(
          labelText: '&Title:',
          autofocus: true,
          onChanged: (title) => setState(() => _title = title),
        ),
        Win95TextField(
          labelText: '&Author:',
          onChanged: (author) => setState(() => _author = author),
        ),
        Win95Checkbox(
          label: const Win95AccessText('&Read'),
          value: _isRead,
          onChanged: (isRead) => setState(() => _isRead = isRead!),
        ),
      ],
    ),
  );
}
