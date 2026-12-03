/// Shelf's one state for its books: the books, the book chosen, and which
/// books the list shows. The list, its chosen row, the open book and every
/// action on a book read it, so they never disagree.
library;

import 'package:flutter/widgets.dart';

import 'data.dart';

/// The books, the book chosen and the list's filter, as one notifier.
///
/// Example: ShelfLibrary.of(context).showFilter(ShelfStatus.finished, 'Recent')
class ShelfLibrary extends ChangeNotifier {
  /// A shelf holding [books] ([shelfBooks] when null), the first one
  /// chosen.
  ShelfLibrary([List<ShelfBook>? books]) : this._(books ?? shelfBooks);

  ShelfLibrary._(List<ShelfBook> books)
    : _books = [...books],
      _chosen = books.isEmpty ? null : books.first.id;

  final List<ShelfBook> _books;
  String? _chosen;
  ShelfStatus? _filter;

  /// Every book, in the shelf's order.
  List<ShelfBook> get books => List.unmodifiable(_books);

  /// Which books the list shows: null for all.
  ShelfStatus? get filter => _filter;

  /// The id of the book last chosen, shown or not.
  String? get chosenId => _chosen;

  /// Book [id], or null when the shelf no longer holds it.
  ShelfBook? find(String id) {
    for (final b in _books) {
      if (b.id == id) return b;
    }
    return null;
  }

  bool _keeps(ShelfBook b) => _filter == null || b.status == _filter;

  /// The books the list shows, in the order [sort] names.
  List<ShelfBook> shown(String sort) {
    final kept = [
      for (final b in _books)
        if (_keeps(b)) b,
    ];
    switch (sort) {
      case 'Title':
        kept.sort((a, b) => a.title.compareTo(b.title));
      case 'Author':
        kept.sort((a, b) => a.author.compareTo(b.author));
      case 'Progress':
        kept.sort((a, b) => b.progress.compareTo(a.progress));
    }
    return kept;
  }

  /// The book open beside the list: the chosen one when [shown] holds it,
  /// else the first [shown] book, else none. Never a book the list hides.
  ShelfBook? openAmong(List<ShelfBook> shown) {
    if (shown.isEmpty) return null;
    for (final b in shown) {
      if (b.id == _chosen) return b;
    }
    return shown.first;
  }

  /// Chooses book [id].
  void choose(String id) {
    if (_chosen == id) return;
    _chosen = id;
    notifyListeners();
  }

  /// Shows the books [status] keeps (all when null). When that hides the
  /// chosen book, the first book the list shows in [sort]'s order is
  /// chosen instead, or none when it shows none.
  void showFilter(ShelfStatus? status, String sort) {
    _filter = status;
    _chosen = openAmong(shown(sort))?.id;
    notifyListeners();
  }

  /// Puts [book] at the top of the shelf.
  void add(ShelfBook book) {
    _books.insert(0, book);
    notifyListeners();
  }

  /// Takes book [id] off the shelf and returns where it stood (-1 when it
  /// wasn't there). The chosen book moves to the first one left.
  int remove(String id) {
    final at = _books.indexWhere((b) => b.id == id);
    if (at < 0) return at;
    _books.removeAt(at);
    if (_chosen == id) _chosen = _books.isEmpty ? null : _books.first.id;
    notifyListeners();
    return at;
  }

  /// Puts [book] back where it stood, [at].
  void restore(int at, ShelfBook book) {
    _books.insert(at.clamp(0, _books.length), book);
    notifyListeners();
  }

  /// Moves book [id] on by [pages]; returns it as it now stands.
  ShelfBook? readOn(String id, int pages) {
    final at = _books.indexWhere((b) => b.id == id);
    if (at < 0) return null;
    _books[at] = _books[at].readTo(_books[at].read + pages);
    notifyListeners();
    return _books[at];
  }

  /// The shelf above [context]; [context] rebuilds when it changes.
  static ShelfLibrary of(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<ShelfLibraryScope>()!
      .notifier!;

  /// The shelf above [context], without rebuilding [context] on a change:
  /// for an action.
  static ShelfLibrary read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<ShelfLibraryScope>()!.notifier!;
}

/// Hands [ShelfLibrary] down to every page, the pushed ones too.
class ShelfLibraryScope extends InheritedNotifier<ShelfLibrary> {
  /// The scope of [library].
  const ShelfLibraryScope({
    super.key,
    required ShelfLibrary library,
    required super.child,
  }) : super(notifier: library);
}
