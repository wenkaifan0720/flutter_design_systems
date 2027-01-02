import 'package:windows_xp_ui/windows_xp_ui.dart';

void main() => runApp(const Example());

/// A list of books in a window on a desktop, with a task bar.
class Example extends StatelessWidget {
  /// The example.
  const Example({super.key});

  @override
  Widget build(BuildContext context) =>
      const WinXpApp(title: 'Books', home: Books());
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
  bool _isOpen = true;

  void _open(bool isOpen) => setState(() => _isOpen = isOpen);

  Future<void> _add() async {
    final book = await showWinXpDialog<Book>(
      context: context,
      builder: (context) => const BookDialog(),
    );
    if (book != null) setState(() => _books.add(book));
  }

  Future<void> _remove(Set<Book> books) async {
    final sure = await showWinXpDialog<bool>(
      context: context,
      isAlert: true,
      builder: (context) => WinXpMessageBox(
        title: const Text('Remove Book'),
        message: const Text('Do you want to remove it from the list?'),
        actions: [
          WinXpButton(
            isDefault: true,
            onPressed: () => Navigator.pop(context, true),
            child: const WinXpAccessText('&Yes'),
          ),
          WinXpButton(
            onPressed: () => Navigator.pop(context),
            child: const WinXpAccessText('&No'),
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
  Widget build(BuildContext context) => ColoredBox(
    color: WinXpTheme.of(context).colors.sidebar,
    child: SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: 480,
                  maxHeight: 340,
                ),
                child: _isOpen ? _window() : null,
              ),
            ),
          ),
          WinXpTaskbar(
            semanticLabel: 'Task bar',
            start: WinXpStartMenu(
              name: const Text('Reader'),
              pinned: [
                WinXpStartEntry(label: 'Books', onPressed: () => _open(true)),
                WinXpStartEntry(label: 'Add a Book...', onPressed: _add),
              ],
              builder: (context, menu) => WinXpStartButton(
                onPressed: menu.toggle,
                child: const Text('start'),
              ),
            ),
            children: [
              if (_isOpen)
                WinXpTaskButton(
                  isActive: true,
                  onPressed: () => _open(true),
                  child: const Text('Books'),
                ),
            ],
          ),
        ],
      ),
    ),
  );

  Widget _window() {
    final remove = _selected.isEmpty ? null : () => _remove(_selected);
    return WinXpWindow(
      title: const Text('Books'),
      buttons: [WinXpTitleButton.close(onPressed: () => _open(false))],
      menuBar: WinXpMenuBar(
        menus: [
          WinXpMenuEntry(
            label: '&Book',
            children: [
              WinXpMenuEntry(label: '&Add...', onPressed: _add),
              const WinXpMenuEntry.divider(),
              WinXpMenuEntry(label: '&Remove...', onPressed: remove),
            ],
          ),
        ],
      ),
      toolbar: WinXpToolbar(
        semanticLabel: 'Books',
        children: [
          WinXpToolButton(onPressed: _add, child: const Text('Add')),
          WinXpToolButton(onPressed: remove, child: const Text('Remove')),
        ],
      ),
      statusBar: WinXpStatusBar(panes: [WinXpStatusPane(Text(_read))]),
      child: WinXpTable<Book>(
        semanticLabel: 'Books',
        columns: [
          WinXpTableColumn(
            label: 'Title',
            textOf: (book) => book.title,
            width: 200,
          ),
          WinXpTableColumn(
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
  Widget build(BuildContext context) => WinXpDialog(
    title: const Text('Add Book'),
    width: 260,
    actions: [
      WinXpButton(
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
      WinXpButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
    ],
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        WinXpTextField(
          labelText: '&Title:',
          autofocus: true,
          onChanged: (title) => setState(() => _title = title),
        ),
        WinXpTextField(
          labelText: '&Author:',
          onChanged: (author) => setState(() => _author = author),
        ),
        WinXpCheckbox(
          label: const WinXpAccessText('&Read'),
          value: _isRead,
          onChanged: (isRead) => setState(() => _isRead = isRead!),
        ),
      ],
    ),
  );
}
