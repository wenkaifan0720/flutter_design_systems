/// Shelf's books: a reader's notebook of what they are reading, what is
/// next, and what they finished.
library;

import 'package:sketch_ui/sketch_ui.dart';

/// Where a book stands; its name is `ShelfLocalizations.status`'s.
enum ShelfStatus {
  /// Being read.
  reading(SketchTone.info),

  /// Next.
  toRead(SketchTone.neutral),

  /// Read to the end.
  finished(SketchTone.success),

  /// Put down for now.
  paused(SketchTone.warning);

  const ShelfStatus(this.tone);

  /// Its tag's tone.
  final SketchTone tone;
}

/// One book on the shelf.
class ShelfBook {
  /// A book.
  const ShelfBook({
    required this.id,
    required this.title,
    required this.author,
    required this.status,
    required this.pages,
    this.read = 0,
    this.format = 'Paper',
    this.started,
    this.notes = const [],
    this.quotes = const [],
  });

  /// Its id.
  final String id;

  /// Its title.
  final String title;

  /// Who wrote it.
  final String author;

  /// Where it stands.
  final ShelfStatus status;

  /// How many pages it has.
  final int pages;

  /// How many have been read.
  final int read;

  /// Paper, Ebook or Audio: a key `ShelfLocalizations.format` names.
  final String format;

  /// The day it was started, written as a date field writes a day
  /// (`RawWidgetsLocalizations.formatMediumDate`).
  final DateTime? started;

  /// The reader's notes on it.
  final List<String> notes;

  /// Lines copied out of it.
  final List<String> quotes;

  /// How far, 0 to 1.
  double get progress => pages == 0 ? 0 : (read / pages).clamp(0.0, 1.0);

  /// The book with [read] pages read.
  ShelfBook readTo(int read) => ShelfBook(
    id: id,
    title: title,
    author: author,
    status: read >= pages ? ShelfStatus.finished : status,
    pages: pages,
    read: read.clamp(0, pages),
    format: format,
    started: started,
    notes: notes,
    quotes: quotes,
  );
}

/// The shelf as it opens.
final shelfBooks = <ShelfBook>[
  ShelfBook(
    id: 'salt-orchard',
    title: 'The Salt Orchard',
    author: 'Mira Okafor',
    status: ShelfStatus.reading,
    pages: 344,
    read: 213,
    started: DateTime(2026, 11, 12),
    notes: [
      'The orchard is never described from inside; always from the road.',
      'Chapter 9 turns on a letter we never read. Come back to it.',
    ],
    quotes: ['“Salt keeps what it touches, and ruins it a little.”'],
  ),
  ShelfBook(
    id: 'winter-kitchen',
    title: 'Winter Kitchen',
    author: 'Sam Whitlock',
    status: ShelfStatus.reading,
    pages: 212,
    read: 96,
    format: 'Ebook',
    started: DateTime(2026, 11, 20),
    notes: ['Try the barley soup on page 61.'],
  ),
  ShelfBook(
    id: 'small-hours',
    title: 'Small Hours at the Lighthouse',
    author: 'Tomas Ruiz',
    status: ShelfStatus.paused,
    pages: 280,
    read: 51,
    format: 'Audio',
    started: DateTime(2026, 10, 2),
  ),
  ShelfBook(
    id: 'field-guide',
    title: 'A Field Guide to Quiet',
    author: 'Hana Lindqvist',
    status: ShelfStatus.toRead,
    pages: 196,
  ),
  ShelfBook(
    id: 'moss',
    title: 'What the Moss Knows',
    author: 'Inês Duarte',
    status: ShelfStatus.toRead,
    pages: 310,
  ),
  ShelfBook(
    id: 'north-river',
    title: 'North of the River',
    author: 'Ade Bello',
    status: ShelfStatus.finished,
    pages: 402,
    read: 402,
    started: DateTime(2026, 8, 9),
  ),
  ShelfBook(
    id: 'paper-boats',
    title: 'Paper Boats',
    author: 'Lena Fischer',
    status: ShelfStatus.finished,
    pages: 158,
    read: 158,
    format: 'Ebook',
    started: DateTime(2026, 7, 18),
  ),
];

/// How the books can be sorted: keys `ShelfLocalizations.sortName` names.
const shelfSorts = ['Recently opened', 'Title', 'Author', 'Progress'];

/// Today, as the example tells it: a fixed day (a Saturday), so every
/// picture of the app shows the same week and month.
final shelfToday = DateTime(2026, 11, 28);

/// The reader's log: every figure the Overview and the reading log show is
/// read from it (or from the books), so no two of them ever disagree.
class ShelfLog {
  /// A log.
  const ShelfLog({
    required this.todayMinutes,
    required this.weekPages,
    required this.streakDays,
    required this.monthPages,
    required this.monthFinished,
    required this.yearFinishedOffShelf,
    required this.lastYearFinished,
  });

  /// Minutes read today.
  final int todayMinutes;

  /// Pages read each day of this week so far, Monday first; today is the
  /// last.
  final List<int> weekPages;

  /// Days read in a row, today among them.
  final int streakDays;

  /// Pages read this month.
  final int monthPages;

  /// Books finished this month.
  final int monthFinished;

  /// Books finished this year that are no longer on the shelf.
  final int yearFinishedOffShelf;

  /// Books finished last year.
  final int lastYearFinished;

  /// Pages read this week.
  int get weekTotal => weekPages.fold(0, (sum, pages) => sum + pages);

  /// The day of this week with the most pages read ([DateTime.monday] is 1).
  int get busiestWeekday {
    var most = 0;
    for (var i = 1; i < weekPages.length; i++) {
      if (weekPages[i] > weekPages[most]) most = i;
    }
    return most + 1;
  }

  /// Books finished this year, given the [finishedOnShelf] ones.
  int yearFinished(int finishedOnShelf) =>
      yearFinishedOffShelf + finishedOnShelf;

  /// Minutes of [goal] still to read today; 0 once it is met.
  int minutesLeft(double goal) =>
      (goal.round() - todayMinutes).clamp(0, goal.round());
}

/// The log as the example opens, on [shelfToday]: Monday to Saturday read
/// (nine days in a row), ten minutes so far today.
const shelfLog = ShelfLog(
  todayMinutes: 10,
  weekPages: [24, 38, 12, 45, 30, 9],
  streakDays: 9,
  monthPages: 812,
  monthFinished: 1,
  yearFinishedOffShelf: 12,
  lastYearFinished: 11,
);
