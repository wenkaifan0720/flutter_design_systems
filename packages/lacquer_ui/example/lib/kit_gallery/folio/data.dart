/// Folio's library: the books on its shelves and the notes kept in them.
library;

import 'package:flutter/foundation.dart';

/// Where a book stands.
enum FolioShelf {
  /// Being read.
  reading('Reading'),

  /// Read to the end.
  finished('Finished'),

  /// Wanted.
  wishlist('Wishlist');

  const FolioShelf(this.label);

  /// Its name in English (FolioWords.shelf gives it in the app's language).
  final String label;
}

/// A book on a shelf.
@immutable
class FolioBook {
  /// A book.
  const FolioBook({
    required this.id,
    required this.title,
    required this.author,
    required this.shelf,
    required this.pages,
    this.page = 0,
    this.started,
    this.genre = 'Fiction',
    this.club = false,
  });

  /// Its id.
  final String id;

  /// Its title.
  final String title;

  /// Who wrote it.
  final String author;

  /// Where it stands.
  final FolioShelf shelf;

  /// How many pages it has.
  final int pages;

  /// The page reached.
  final int page;

  /// When reading began, in words.
  final String? started;

  /// Its kind.
  final String genre;

  /// Whether it is the book club's pick.
  final bool club;

  /// How far along, 0 to 1.
  double get progress => pages == 0 ? 0 : (page / pages).clamp(0.0, 1.0);

  /// This book on [shelf], at [page].
  FolioBook copyWith({FolioShelf? shelf, int? page}) => FolioBook(
    id: id,
    title: title,
    author: author,
    shelf: shelf ?? this.shelf,
    pages: pages,
    page: page ?? this.page,
    started: started,
    genre: genre,
    club: club,
  );
}

/// The books Folio opens with.
const folioBooks = <FolioBook>[
  FolioBook(
    id: 'gatsby',
    title: 'The Great Gatsby',
    author: 'F. Scott Fitzgerald',
    shelf: FolioShelf.reading,
    pages: 304,
    page: 188,
    started: '9 November',
    genre: 'Novel',
    club: true,
  ),
  FolioBook(
    id: 'dalloway',
    title: 'Mrs Dalloway',
    author: 'Virginia Woolf',
    shelf: FolioShelf.reading,
    pages: 224,
    page: 41,
    started: '20 November',
    genre: 'Novel',
  ),
  FolioBook(
    id: 'thin-man',
    title: 'The Thin Man',
    author: 'Dashiell Hammett',
    shelf: FolioShelf.reading,
    pages: 201,
    page: 12,
    started: '25 November',
    genre: 'Mystery',
  ),
  FolioBook(
    id: 'innocence',
    title: 'The Age of Innocence',
    author: 'Edith Wharton',
    shelf: FolioShelf.finished,
    pages: 368,
    page: 368,
    started: '2 October',
    genre: 'Novel',
  ),
  FolioBook(
    id: 'orlando',
    title: 'Orlando',
    author: 'Virginia Woolf',
    shelf: FolioShelf.finished,
    pages: 333,
    page: 333,
    started: '1 September',
    genre: 'Novel',
  ),
  FolioBook(
    id: 'vile-bodies',
    title: 'Vile Bodies',
    author: 'Evelyn Waugh',
    shelf: FolioShelf.wishlist,
    pages: 256,
    genre: 'Satire',
  ),
  FolioBook(
    id: 'glass-key',
    title: 'The Glass Key',
    author: 'Dashiell Hammett',
    shelf: FolioShelf.wishlist,
    pages: 240,
    genre: 'Mystery',
  ),
];

/// A note kept in a book.
@immutable
class FolioNote {
  /// A note.
  const FolioNote({
    required this.book,
    required this.page,
    required this.text,
    this.quote = false,
  });

  /// The book's id.
  final String book;

  /// The page it was kept on.
  final int page;

  /// Its words.
  final String text;

  /// Whether it copies the book's own words.
  final bool quote;
}

/// The notes Folio opens with.
const folioNotes = <FolioNote>[
  FolioNote(
    book: 'gatsby',
    page: 21,
    text: 'The green light again: the whole chapter turns on a lamp across the water.',
  ),
  FolioNote(
    book: 'gatsby',
    page: 112,
    text: 'Every party is described by its sound before its people.',
  ),
  FolioNote(
    book: 'dalloway',
    page: 5,
    quote: true,
    text: 'The morning opens on an errand for flowers, and the city wakes with her.',
  ),
  FolioNote(
    book: 'innocence',
    page: 290,
    text: 'Read the last chapter twice. Restraint does all the work.',
  ),
  FolioNote(
    book: 'thin-man',
    page: 9,
    quote: true,
    text: 'A conversation in a speakeasy, every line a little too quick.',
  ),
];

/// The books Folio opens with, in Arabic: the same shelves, pages and
/// progress, their titles, authors, dates and kinds in Arabic.
const folioBooksArabic = <FolioBook>[
  FolioBook(
    id: 'gatsby',
    title: 'غاتسبي العظيم',
    author: 'ف. سكوت فيتزجيرالد',
    shelf: FolioShelf.reading,
    pages: 304,
    page: 188,
    started: '٩ نوفمبر',
    genre: 'رواية',
    club: true,
  ),
  FolioBook(
    id: 'dalloway',
    title: 'السيدة دالواي',
    author: 'فرجينيا وولف',
    shelf: FolioShelf.reading,
    pages: 224,
    page: 41,
    started: '٢٠ نوفمبر',
    genre: 'رواية',
  ),
  FolioBook(
    id: 'thin-man',
    title: 'الرجل النحيل',
    author: 'داشيل هاميت',
    shelf: FolioShelf.reading,
    pages: 201,
    page: 12,
    started: '٢٥ نوفمبر',
    genre: 'بوليسية',
  ),
  FolioBook(
    id: 'innocence',
    title: 'عصر البراءة',
    author: 'إديث وارتون',
    shelf: FolioShelf.finished,
    pages: 368,
    page: 368,
    started: '٢ أكتوبر',
    genre: 'رواية',
  ),
  FolioBook(
    id: 'orlando',
    title: 'أورلاندو',
    author: 'فرجينيا وولف',
    shelf: FolioShelf.finished,
    pages: 333,
    page: 333,
    started: '١ سبتمبر',
    genre: 'رواية',
  ),
  FolioBook(
    id: 'vile-bodies',
    title: 'أجساد دنيئة',
    author: 'إيفلين وو',
    shelf: FolioShelf.wishlist,
    pages: 256,
    genre: 'هجاء',
  ),
  FolioBook(
    id: 'glass-key',
    title: 'المفتاح الزجاجي',
    author: 'داشيل هاميت',
    shelf: FolioShelf.wishlist,
    pages: 240,
    genre: 'بوليسية',
  ),
];

/// The notes Folio opens with, in Arabic.
const folioNotesArabic = <FolioNote>[
  FolioNote(
    book: 'gatsby',
    page: 21,
    text: 'الضوء الأخضر مرة أخرى: الفصل كله يدور حول مصباح عبر الماء.',
  ),
  FolioNote(book: 'gatsby', page: 112, text: 'كل حفلة تُوصف بصوتها قبل ناسها.'),
  FolioNote(
    book: 'dalloway',
    page: 5,
    quote: true,
    text: 'يبدأ الصباح بمشوار لشراء الزهور، وتستيقظ المدينة معها.',
  ),
  FolioNote(
    book: 'innocence',
    page: 290,
    text: 'قرأت الفصل الأخير مرتين. ضبط النفس يؤدي العمل كله.',
  ),
  FolioNote(
    book: 'thin-man',
    page: 9,
    quote: true,
    text: 'حديث في حانة سرية، كل سطر فيه أسرع مما ينبغي قليلًا.',
  ),
];
