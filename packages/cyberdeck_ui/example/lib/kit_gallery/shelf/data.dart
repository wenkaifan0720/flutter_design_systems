/// Shelf's books: a reading list to show the look with.
library;

import 'package:cyberdeck_ui/cyberdeck_ui.dart';

/// Where a book stands.
enum BookStatus {
  /// On the list, not begun.
  toRead,

  /// Being read.
  reading,

  /// Due back soon.
  due,

  /// Past its due date.
  overdue,

  /// Read to the end.
  finished,
}

/// A book on the shelf.
class Book {
  /// A book.
  Book({
    required this.id,
    required this.title,
    required this.author,
    required this.status,
    this.pages = 0,
    this.read = 0,
    this.shelf = 'Fiction',
    this.format = 'Paperback',
    this.started,
    this.borrowedFrom,
    this.note,
    this.notes = 0,
  });

  /// Its key.
  final String id;

  /// Its title.
  String title;

  /// Who wrote it.
  String author;

  /// Where it stands.
  BookStatus status;

  /// Its length.
  int pages;

  /// The pages read.
  int read;

  /// Its shelf.
  String shelf;

  /// Paper, ebook or audio.
  String format;

  /// When it was begun.
  DateTime? started;

  /// Whose copy it is.
  String? borrowedFrom;

  /// A note on it.
  String? note;

  /// How many notes it holds.
  int notes;

  /// The share read, from 0 to 1.
  double get progress => pages == 0 ? 0 : read / pages;

  /// Its tag's words in English (localized callers use `ShelfLocalizations`).
  String get tagLabel => switch (status) {
    BookStatus.toRead => 'To read',
    BookStatus.reading => 'Reading ${(progress * 100).round()}%',
    BookStatus.due => 'Due Fri',
    BookStatus.overdue => 'Overdue',
    BookStatus.finished => 'Finished',
  };

  /// Its tag's tone.
  CyberdeckTagTone get tone => switch (status) {
    BookStatus.toRead => CyberdeckTagTone.neutral,
    BookStatus.reading => CyberdeckTagTone.info,
    BookStatus.due => CyberdeckTagTone.warning,
    BookStatus.overdue => CyberdeckTagTone.danger,
    BookStatus.finished => CyberdeckTagTone.success,
  };
}

/// The shelf as the app opens on it.
List<Book> shelfBooks() => [
  Book(
    id: 'left-hand',
    title: 'The Left Hand of Darkness',
    author: 'Ursula K. Le Guin',
    status: BookStatus.reading,
    pages: 304,
    read: 188,
    started: DateTime(2026, 11, 3),
    borrowedFrom: 'City Library',
    note:
        'Winter on Gethen. Genly Ai and Estraven cross the Gobrin ice; the '
        'friendship is the book. Re-read the chapter on shifgrethor before '
        'the club meets.',
    notes: 4,
  ),
  Book(
    id: 'piranesi',
    title: 'Piranesi',
    author: 'Susanna Clarke',
    status: BookStatus.finished,
    pages: 272,
    read: 272,
    started: DateTime(2026, 10, 2),
    notes: 3,
  ),
  Book(
    id: 'dispossessed',
    title: 'The Dispossessed',
    author: 'Ursula K. Le Guin',
    status: BookStatus.due,
    pages: 387,
    read: 120,
    borrowedFrom: 'City Library',
  ),
  Book(
    id: 'empire',
    title: 'A Memory Called Empire',
    author: 'Arkady Martine',
    status: BookStatus.overdue,
    pages: 462,
    read: 300,
    borrowedFrom: 'Ana',
  ),
  Book(
    id: 'sweetgrass',
    title: 'Braiding Sweetgrass',
    author: 'Robin Wall Kimmerer',
    status: BookStatus.reading,
    pages: 391,
    read: 70,
    shelf: 'Essays',
  ),
  Book(
    id: 'middlemarch',
    title: 'Middlemarch',
    author: 'George Eliot',
    status: BookStatus.toRead,
    pages: 880,
  ),
];
