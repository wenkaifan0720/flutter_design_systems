/// Shelf's words, in English and in Arabic, as an app's generated
/// localizations are.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:sketch_ui/sketch_ui.dart';

import 'data.dart';

/// Shelf's messages in English (`en`) and Arabic (`ar`): each a template
/// with named placeholders, never words glued to numbers, as `flutter
/// gen-l10n` writes them from an ARB file. Its numbers, days and months are
/// written by ui_core's [RawWidgetsLocalizations] for the same locale
/// (Arabic-Indic digits in Arabic), so a figure, a chip and a date field
/// write alike. A filled count is set in its own direction isolate
/// (FSI … PDI), so in a right-to-left page it stays with its words and its
/// punctuation. Arabic separates with its comma, never a middle dot, which
/// reads as its zero (٠).
///
/// Example: Text(ShelfLocalizations.of(context).minutes(30))
class ShelfLocalizations {
  /// The messages for [locale]: Arabic's for `ar`, English's otherwise.
  ShelfLocalizations([this.locale = const Locale('en')])
    : _raw = RawWidgetsLocalizations.forLocale(locale);

  /// The locale they speak.
  final Locale locale;

  final RawWidgetsLocalizations _raw;

  /// Whether they are Arabic's.
  bool get isArabic => locale.languageCode == 'ar';

  /// The locales Shelf speaks.
  static const supportedLocales = <Locale>[Locale('en'), Locale('ar')];

  /// The messages for [context]'s locale; English when none are loaded.
  static ShelfLocalizations of(BuildContext context) =>
      Localizations.of<ShelfLocalizations>(context, ShelfLocalizations) ??
      ShelfLocalizations();

  /// Loads the messages, for `MaterialApp.localizationsDelegates`.
  static const LocalizationsDelegate<ShelfLocalizations> delegate =
      _ShelfLocalizationsDelegate();

  /// First strong isolate: the run takes the direction of its first letter.
  static const isolateStart = '\u2068';

  /// Pop directional isolate.
  static const isolateEnd = '\u2069';

  static final _slot = RegExp(r'\{(\w+)\}');

  String _pick(String english, String arabic) => isArabic ? arabic : english;

  /// [template] with each {name} filled from [values] (a whole number in
  /// the locale's digits), in an isolate.
  String fill(String template, Map<String, Object> values) =>
      '$isolateStart${template.replaceAllMapped(_slot, (m) => switch (values[m[1]]) {
        final int n => number(n),
        final other => '$other',
      })}$isolateEnd';

  /// [n] in the locale's digits and separators.
  String number(int n) => _raw.formatDecimal(n);

  /// [percent] (0 to 100) as the locale writes a share ("62%").
  String percent(int percent) => _raw.formatPercent(percent / 100);

  // [n] and its noun: English's one and many; Arabic's one, two, three to
  // ten (each hundred's too) and the rest, each as Arabic counts it.
  String _count(
    int n,
    String one,
    String many, {
    required String arOne,
    required String arTwo,
    required String arFew,
    required String arMany,
  }) {
    if (!isArabic) return '${number(n)} ${n == 1 ? one : many}';
    final rest = n % 100;
    return switch (n) {
      1 => arOne,
      2 => arTwo,
      _ when rest >= 3 && rest <= 10 => '${number(n)} $arFew',
      _ => '${number(n)} $arMany',
    };
  }

  String _books(int n) => _count(
    n,
    'book',
    'books',
    arOne: 'كتاب واحد',
    arTwo: 'كتابان',
    arFew: 'كتب',
    arMany: 'كتاباً',
  );

  String _pages(int n) => _count(
    n,
    'page',
    'pages',
    arOne: 'صفحة واحدة',
    arTwo: 'صفحتان',
    arFew: 'صفحات',
    arMany: 'صفحة',
  );

  String _minutes(int n) => _count(
    n,
    'minute',
    'minutes',
    arOne: 'دقيقة واحدة',
    arTwo: 'دقيقتان',
    arFew: 'دقائق',
    arMany: 'دقيقة',
  );

  String _isolated(String text) => '$isolateStart$text$isolateEnd';

  /// A reader's own words (a note, a quote) in an isolate: an English note
  /// keeps its full stop at its end in an Arabic page, and an Arabic one in
  /// an English page.
  String own(String text) => _isolated(text);

  // The app and its places.

  /// The app's name.
  String get appTitle => _pick('Shelf', 'الرف');

  /// The Overview's place.
  String get overview => _pick('Overview', 'نظرة عامة');

  /// The Books' place.
  String get books => _pick('Books', 'الكتب');

  /// Settings' place.
  String get settings => _pick('Settings', 'الإعدادات');

  /// The main action.
  String get addBook => _pick('Add a book', 'أضف كتاباً');

  /// The side column's foot.
  String shelfCount(int books, int reading) => fill(
    _pick(
      '{books} · {reading} being read',
      '{books}، منها {reading} قيد القراءة',
    ),
    {'books': _books(books), 'reading': reading},
  );

  // Where a book stands, and what it is.

  /// [status]'s name.
  String status(ShelfStatus status) => switch (status) {
    ShelfStatus.reading => _pick('Reading', 'قيد القراءة'),
    ShelfStatus.toRead => _pick('To read', 'للقراءة'),
    ShelfStatus.finished => _pick('Finished', 'مكتمل'),
    ShelfStatus.paused => _pick('Paused', 'متوقف'),
  };

  /// The name of [format], one of Paper, Ebook and Audio.
  String format(String format) => switch (format) {
    'Ebook' => _pick('Ebook', 'إلكتروني'),
    'Audio' => _pick('Audio', 'صوتي'),
    _ => _pick('Paper', 'ورقي'),
  };

  /// The name of [sort], one of [shelfSorts].
  String sortName(String sort) => switch (sort) {
    'Title' => _pick('Title', 'العنوان'),
    'Author' => _pick('Author', 'المؤلف'),
    'Progress' => _pick('Progress', 'التقدّم'),
    _ => _pick('Recently opened', 'آخر ما فُتح'),
  };

  // The Overview.

  /// The greeting.
  String get greeting => _pick('Good evening.', 'مساء الخير.');

  /// Under the greeting: the books open and paused (as their tags say),
  /// and today's minutes still to read ([left] 0 once the goal is met).
  String dayAtAGlance(int open, int paused, int left) {
    if (isArabic) {
      final today = left > 0
          ? 'بقي ${_minutes(left)} من هدف اليوم.'
          : 'تحقّق هدف اليوم.';
      return 'مفتوح الآن: ${_books(open)}، ومتوقف: ${_books(paused)}. '
          '$today';
    }
    final today = left > 0
        ? '${_minutes(left)} left of today’s goal.'
        : 'Today’s goal is met.';
    return '${_books(open)} open, ${number(paused)} paused. $today';
  }

  /// The books being read.
  String get readingNow => _pick('Reading now', 'أقرأ الآن');

  /// To every book.
  String get allBooks => _pick('All books', 'كل الكتب');

  /// The year in figures.
  String get thisYear => _pick('This year', 'هذا العام');

  /// The reading log's page.
  String get readingLog => _pick('Reading log', 'سجل القراءة');

  /// Books finished this year.
  String get booksThisYear => _pick('Books this year', 'كتب هذا العام');

  /// Against last year's books.
  String againstLastYear(int more) => more >= 0
      ? _pick(
          '${number(more)} more than last year',
          'بزيادة ${number(more)} عن العام الماضي',
        )
      : _pick(
          '${number(-more)} fewer than last year',
          'بنقص ${number(-more)} عن العام الماضي',
        );

  /// Pages read this week.
  String get pagesThisWeek => _pick('Pages this week', 'صفحات هذا الأسبوع');

  /// Days read in a row.
  String get readingStreak => _pick('Reading streak', 'أيام القراءة المتتالية');

  /// [n] days.
  String days(int n) => _isolated(
    _count(
      n,
      'day',
      'days',
      arOne: 'يوم واحد',
      arTwo: 'يومان',
      arFew: 'أيام',
      arMany: 'يوماً',
    ),
  );

  /// Today.
  String get today => _pick('Today', 'اليوم');

  /// Today's goal, for a screen reader.
  String get todaysGoal => _pick('Today’s goal', 'هدف اليوم');

  /// An app's own corners.
  String get cornersOfItsOwn => _pick('Corners of its own', 'زوايا خاصة');

  /// The card with its own corners.
  String get aShelfOfItsOwn => _pick('A shelf of its own', 'رفٌّ خاص');

  /// What its corners do.
  String get ownCornersNote => _pick(
    'Its top corners round more than its foot, alike on both sides.',
    'زاويتاه العلويتان أكثر استدارة من أسفله، ومتماثلتان على الجانبين.',
  );

  /// To the shelf.
  String get openTheShelf => _pick('Open the shelf', 'افتح الرف');

  /// The index of the gallery's parts.
  String get everyPart => _pick('Every part', 'كل الأجزاء');

  /// Under the index.
  String get everyPartNote => _pick(
    'Each part on a page of its own, in this palette.',
    'كل جزء في صفحة خاصة به، بهذا الحبر.',
  );

  /// Today's goal so far.
  String goalSoFar(int done, int goal) => isArabic
      ? fill('{done} من {goal}', {'done': done, 'goal': _minutes(goal)})
      : fill('{done} of {goal} minutes', {'done': done, 'goal': goal});

  /// A goal.
  String minutes(int minutes) => _isolated(_minutes(minutes));

  /// How far a book is.
  String pageOf(int read, int pages) => fill(
    _pick('Page {read} of {pages}', 'الصفحة {read} من {pages}'),
    {'read': read, 'pages': pages},
  );

  /// How far a book is, with its share.
  String pageOfPercent(int read, int pages, int percent) => fill(
    _pick(
      'Page {read} of {pages} · {percent}',
      'الصفحة {read} من {pages} ({percent})',
    ),
    {'read': read, 'pages': pages, 'percent': this.percent(percent)},
  );

  /// A reading card's name for a screen reader.
  String percentRead(String title, int percent) => fill(
    _pick('{title}, {percent} read', '{title}، قُرئ منه {percent}'),
    {'title': title, 'percent': this.percent(percent)},
  );

  /// A book's progress bar, for a screen reader.
  String bookRead(String title) => _pick('$title read', 'المقروء من $title');

  // The Books.

  /// Every book, whatever it stands at.
  String get all => _pick('All', 'الكل');

  /// The list, empty.
  String get noBooksYet => _pick('No books here yet.', 'لا كتب هنا بعد.');

  /// Over the list.
  String listCount(int books, String sort) =>
      fill(_pick('{books} · sorted by {sort}', '{books}، الترتيب: {sort}'), {
        'books': _books(books),
        'sort': isArabic ? sortName(sort) : sortName(sort).toLowerCase(),
      });

  /// The key sorting the books.
  String get sortBooks => _pick('Sort books', 'ترتيب الكتب');

  /// The sheet's title, and its radios' name.
  String get sortBooksBy => _pick('Sort books by', 'ترتيب الكتب حسب');

  /// The sheet's key.
  String get done => _pick('Done', 'تم');

  /// Beside the list, with no book open.
  String get noBookOpen => _pick(
    'No book open. Choose one from the list.',
    'لا كتاب مفتوح. اختر واحداً من القائمة.',
  );

  // A book.

  /// A book's page.
  String get book => _pick('Book', 'كتاب');

  /// Who wrote it.
  String byAuthor(String author) => _pick('by $author', 'تأليف $author');

  /// The day it was started, [day] as a date field writes it.
  String started(String day) => _pick('Started $day', 'بدأته في $day');

  /// The notes' tab. In Arabic the count follows the word with no
  /// brackets: the hand's slanted brackets touch Noto's digits (١ reads
  /// ٨), and padded apart they read loose.
  String notesCount(int n) =>
      fill(_pick('Notes ({n})', 'الملاحظات {n}'), {'n': n});

  /// The quotes' tab.
  String quotesCount(int n) =>
      fill(_pick('Quotes ({n})', 'الاقتباسات {n}'), {'n': n});

  /// The tabs' name.
  String get notesAndQuotes =>
      _pick('Notes and quotes', 'الملاحظات والاقتباسات');

  /// No notes.
  String get noNotesYet => _pick('No notes yet.', 'لا ملاحظات بعد.');

  /// No quotes.
  String get noQuotesYet => _pick('No quotes yet.', 'لا اقتباسات بعد.');

  /// Reading on by [n] pages.
  String readOn(int n) =>
      isArabic ? 'اقرأ ${n == 2 ? 'صفحتين' : _pages(n)}' : 'Read ${_pages(n)}';

  /// Lending it.
  String get lend => _pick('Lend', 'إعارة');

  /// Taking it off the shelf.
  String get remove => _pick('Remove', 'إزالة');

  /// The question before removing a book.
  String removeTitle(String title) =>
      fill(_pick('Remove “{title}”?', 'أتُزيل «{title}»؟'), {'title': title});

  /// What goes with it.
  String get removeNote => _pick(
    'Its notes and quotes go with it.',
    'وتذهب معه ملاحظاته واقتباساته.',
  );

  /// Keeping it.
  String get keepIt => _pick('Keep it', 'أبقِه');

  /// After removing it.
  String get bookRemoved => _pick('Book removed', 'أُزيل الكتاب');

  /// Putting it back.
  String get undo => _pick('Undo', 'تراجع');

  /// After reading on.
  String progressSaved(int read, int pages) => fill(
    _pick(
      'Progress saved: page {read} of {pages}',
      'حُفظ التقدّم: الصفحة {read} من {pages}',
    ),
    {'read': read, 'pages': pages},
  );

  // Adding a book.

  /// Leaving a form.
  String get cancel => _pick('Cancel', 'إلغاء');

  /// Saving the book.
  String get saveBook => _pick('Save book', 'احفظ الكتاب');

  /// Its title's field.
  String get title => _pick('Title', 'العنوان');

  /// An example title, never mistaken for one typed in.
  String get titleHint => _pick('e.g. The Salt Orchard', 'مثلاً: بستان الملح');

  /// Its author's field.
  String get author => _pick('Author', 'المؤلف');

  /// Under the author's field.
  String get authorNote => _pick(
    'Leave it empty if you don’t know yet',
    'اتركه فارغاً إن لم تعرفه بعد',
  );

  /// An author left empty.
  String get unknownAuthor => _pick('Unknown', 'مجهول');

  /// Its pages' field.
  String get pages => _pick('Pages', 'الصفحات');

  /// Its format's radios.
  String get formatLabel => _pick('Format', 'النسخة');

  /// Where it stands, chosen.
  String get whereItStands => _pick('Where it stands', 'الحالة');

  /// Lent out already.
  String get lentToAFriend => _pick('Lent to a friend', 'مُعار لصديق');

  /// A title missing.
  String get titleMissing =>
      _pick('Give the book a title', 'اكتب عنوان الكتاب');

  /// Pages missing or wrong.
  String get pagesMissing => _pick(
    'How many pages? A number above 0',
    'كم صفحة فيه؟ عدد أكبر من ${number(0)}',
  );

  /// After adding it.
  String get addedToShelf => _pick('Added to your shelf', 'أُضيف إلى رفّك');

  // Lending a book.

  /// The page's title.
  String get lendABook => _pick('Lend a book', 'إعارة كتاب');

  /// Lending it.
  String get lendIt => _pick('Lend it', 'أعِره');

  /// Who has it.
  String get lentTo => _pick('Lent to', 'المستعير');

  /// The borrower the page opens with.
  String get borrower => _pick('Ana', 'سلمى');

  /// An example borrower.
  String get borrowerHint => _pick('e.g. Ana', 'مثلاً: سلمى');

  /// No borrower.
  String get borrowerMissing => _pick('Say who has it', 'اذكر من معه الكتاب');

  /// The day it comes back.
  String get dueBack => _pick('Due back', 'موعد الإرجاع');

  /// Under the day.
  String get dueBackNote =>
      _pick('The day you would like it back', 'اليوم الذي تريد أن يعود فيه');

  /// A reminder before then.
  String get remindWeekBefore =>
      _pick('Remind me a week before', 'ذكّرني قبله بأسبوع');

  /// After lending it until [day], as a date field writes it.
  String lentUntil(String who, String day) =>
      _pick('Lent to $who until $day', 'أُعير إلى $who حتى $day');

  // The reading log.

  /// This week's chart.
  String get thisWeek => _pick('This week', 'هذا الأسبوع');

  /// The chart's series.
  String get pagesSeries => _pick('Pages', 'الصفحات');

  /// The chart, for a screen reader.
  String get pagesEachDay => _pick(
    'Pages read each day this week',
    'الصفحات المقروءة كل يوم هذا الأسبوع',
  );

  /// The week in a sentence: [total] pages, the most on [weekday]
  /// ([DateTime.monday] is 1).
  String weekSummary(int total, int weekday) {
    final day = isArabic
        ? const [
            'الإثنين',
            'الثلاثاء',
            'الأربعاء',
            'الخميس',
            'الجمعة',
            'السبت',
            'الأحد',
          ][weekday - 1]
        : const [
            'Monday',
            'Tuesday',
            'Wednesday',
            'Thursday',
            'Friday',
            'Saturday',
            'Sunday',
          ][weekday - 1];
    return _pick(
      '${_pages(total)} this week, the most on $day',
      '${_pages(total)} هذا الأسبوع، أكثرها يوم $day',
    );
  }

  /// [weekday]'s short name on the chart ([DateTime.monday] is 1).
  String shortWeekday(int weekday) => _raw.formatShortWeekday(weekday);

  /// The daily goal.
  String get dailyGoal => _pick('Daily goal', 'الهدف اليومي');

  /// [month]'s name, over its figures.
  String month(DateTime month) => _raw.formatMonth(month);

  /// Pages read this month.
  String get pagesRead => _pick('Pages read', 'الصفحات المقروءة');

  /// Books finished this month.
  String get booksFinished => _pick('Books finished', 'الكتب المكتملة');

  // Settings.

  /// How the notebook looks.
  String get appearance => _pick('Appearance', 'المظهر');

  /// Day, night or the system's.
  String get theme => _pick('Theme', 'السمة');

  /// Day.
  String get day => _pick('Day', 'نهار');

  /// Night.
  String get night => _pick('Night', 'ليل');

  /// The system's.
  String get system => _pick('System', 'النظام');

  /// The palette.
  String get ink => _pick('Ink', 'الحبر');

  /// The name of palette [id], whose English name is [label].
  String palette(String id, String label) => isArabic
      ? switch (id) {
          'graphite' => 'رصاصي',
          'indigo' => 'نيلي',
          'sepia' => 'بنّي',
          'forest' => 'أخضر',
          'plum' => 'برقوقي',
          _ => 'أزرق',
        }
      : label;

  /// The controls' density.
  String get density => _pick('Density', 'الكثافة');

  /// Standard density.
  String get standard => _pick('Standard', 'عادية');

  /// Comfortable density.
  String get comfortable => _pick('Comfortable', 'مريحة');

  /// Compact density.
  String get compact => _pick('Compact', 'مضغوطة');

  /// The app's language.
  String get language => _pick('Language', 'اللغة');

  /// The reading direction.
  String get direction => _pick('Direction', 'الاتجاه');

  /// Left to right.
  String get leftToRight => _pick('Left to right', 'من اليسار إلى اليمين');

  /// Right to left.
  String get rightToLeft => _pick('Right to left', 'من اليمين إلى اليسار');

  /// The look's effects.
  String get effects => _pick('Effects', 'المؤثرات');

  /// The effects' preset.
  String get preset => _pick('Preset', 'الضبط الجاهز');

  /// The preset's radios, for a screen reader.
  String get effectsPreset => _pick('Effects preset', 'ضبط المؤثرات الجاهز');

  /// [preset]'s name: full, quiet or plain.
  String presetName(String preset) => switch (preset) {
    'quiet' => _pick('Quiet', 'هادئ'),
    'plain' => _pick('Plain', 'بسيط'),
    _ => _pick('Full', 'كامل'),
  };

  /// The line's wobble.
  String get wobble => _pick('Wobble', 'الارتعاش');

  /// The line past a corner.
  String get pastTheCorners => _pick('Past the corners', 'تجاوز الزوايا');

  /// The second pass of the line.
  String get secondPass => _pick('Second pass', 'الخط الثاني');

  /// Drawn apart.
  String get apart => _pick('Apart', 'متباعد');

  /// Drawn close.
  String get close => _pick('Close', 'متقارب');

  /// Not drawn.
  String get off => _pick('Off', 'بلا');

  /// The hatching.
  String get hatching => _pick('Hatching', 'التظليل');

  /// Dense hatching.
  String get dense => _pick('Dense', 'كثيف');

  /// Sparse hatching.
  String get sparse => _pick('Sparse', 'متفرّق');

  /// Flat, no strokes.
  String get flat => _pick('Flat', 'مسطّح');

  /// The motion's group.
  String get motion => _pick('Motion', 'الحركة');

  /// Focus drawn on.
  String get focusDrawsOn => _pick('Focus draws on', 'التركيز يُرسم تدريجياً');

  /// Pages that travel.
  String get pagesTravel => _pick('Pages travel', 'الصفحات تنتقل');

  /// Dialogs that tilt in.
  String get dialogsTiltIn =>
      _pick('Dialogs tilt in', 'الحوارات تميل عند ظهورها');

  /// The reading's group.
  String get reading => _pick('Reading', 'القراءة');

  /// The evening reminder.
  String get eveningReminder => _pick('Evening reminder', 'تذكير مسائي');

  /// When it comes.
  String get eveningReminderNote => _pick(
    'At 8:30, if you haven’t read yet',
    'عند ${number(8)}:${number(30)} مساءً، إن لم تقرأ بعد',
  );

  /// Progress on the cards.
  String get showProgress =>
      _pick('Show progress on cards', 'أظهر التقدّم على البطاقات');

  /// The goal's group.
  String get goal => _pick('Goal', 'الهدف');

  /// About the app.
  String get about => _pick('About', 'حول التطبيق');

  /// Its version.
  String get version => _pick('Version', 'الإصدار');

  /// Clearing the history.
  String get clearHistory => _pick('Clear reading history', 'امسح سجل القراءة');

  /// After clearing it.
  String get historyCleared => _pick('History cleared', 'مُسح السجل');
}

class _ShelfLocalizationsDelegate
    extends LocalizationsDelegate<ShelfLocalizations> {
  const _ShelfLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<ShelfLocalizations> load(Locale locale) => SynchronousFuture(
    ShelfLocalizations(
      locale.languageCode == 'ar' ? const Locale('ar') : const Locale('en'),
    ),
  );

  @override
  bool shouldReload(_ShelfLocalizationsDelegate old) => false;
}
