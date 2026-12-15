/// Folio's words in English and in Arabic: every string its screens show,
/// read from the app's locale, so a link with `lang=ar` (or `dir=rtl`)
/// opens Folio in Arabic, right to left.
library;

import 'package:flutter/widgets.dart';

import 'data.dart';

/// Folio's words for one language.
///
/// Example: final w = FolioWords.of(context); Text(w.library)
@immutable
class FolioWords {
  const FolioWords._(this.arabic);

  /// English.
  static const en = FolioWords._(false);

  /// Arabic.
  static const ar = FolioWords._(true);

  /// The languages Folio speaks.
  static const supportedLocales = [Locale('en'), Locale('ar')];

  /// Whether these are Arabic's words.
  final bool arabic;

  /// The words for the locale above [context].
  static FolioWords of(BuildContext context) =>
      forLocale(Localizations.maybeLocaleOf(context));

  /// Arabic's words for an `ar` [locale], else English's.
  static FolioWords forLocale(Locale? locale) =>
      locale?.languageCode == 'ar' ? ar : en;

  String _pick(String english, String arabic) => this.arabic ? arabic : english;

  static const _arabicDigits = '٠١٢٣٤٥٦٧٨٩';

  // Arabic's counted noun after [count]: the plural from 3 to 10 (and
  // 103 to 110...), the singular in the accusative from 11 to 99, the
  // singular otherwise.
  static String _counted(int count, String one, String few, String many) {
    final r = count % 100;
    if (r >= 3 && r <= 10) return few;
    if (r >= 11) return many;
    return one;
  }

  String _pages(int count) => _counted(count, 'صفحة', 'صفحات', 'صفحةً');

  String _books(int count) => _counted(count, 'كتاب', 'كتب', 'كتابًا');

  /// [value] in this language's digits (Arabic-Indic in Arabic).
  String n(num value) {
    final s = '$value';
    if (!arabic) return s;
    return s.replaceAllMapped(
      RegExp('[0-9]'),
      (m) => _arabicDigits[int.parse(m[0]!)],
    );
  }

  /// A whole number typed in either set of digits, or null.
  static int? parseInt(String text) => int.tryParse(
    text.trim().replaceAllMapped(
      RegExp('[٠-٩]'),
      (m) => '${_arabicDigits.indexOf(m[0]!)}',
    ),
  );

  /// [percent] with its sign (Arabic's ٪).
  String percent(int percent) => arabic ? '${n(percent)}٪' : '$percent%';

  /// An eyebrow's words as shown: capitals in English; Arabic has none.
  String caps(String words) => arabic ? words : words.toUpperCase();

  /// [words] set apart from the sentence around them (a first-strong
  /// isolate), so a title in either script keeps its own order.
  static String isolate(String words) => '\u2068$words\u2069';

  /// [words] isolated in this language's quotation marks.
  String quoted(String words) =>
      arabic ? '«${isolate(words)}»' : '“${isolate(words)}”';

  // The frame.

  /// The app's name.
  String get folio => _pick('Folio', 'فوليو');

  /// The Library place.
  String get library => _pick('Library', 'المكتبة');

  /// The Notes place.
  String get notes => _pick('Notes', 'الملاحظات');

  /// The Settings place.
  String get settings => _pick('Settings', 'الإعدادات');

  /// The About place.
  String get about => _pick('About', 'حول');

  /// The side column's foot.
  String sideFooter(int reading, int all) => _pick(
    '$reading reading · $all in the library',
    '${n(reading)} قيد القراءة · ${n(all)} في المكتبة',
  );

  /// Page [page] of [pages].
  String pageOf(int page, int pages) =>
      _pick('Page $page of $pages', 'الصفحة ${n(page)} من ${n(pages)}');

  /// The toast after reading on.
  String get progressSaved => _pick('Progress saved', 'حُفظ التقدّم');

  /// A toast's undo.
  String get undo => _pick('Undo', 'تراجع');

  /// The remove dialog's question.
  String removeTitle(String title) =>
      _pick('Remove ${quoted(title)}?', 'إزالة ${quoted(title)}؟');

  /// The remove dialog's words.
  String get removeBody => _pick(
    'Its progress and its notes leave the library with it.',
    'سيُزال من المكتبة مع تقدّمه وملاحظاته.',
  );

  /// Keep.
  String get keep => _pick('Keep', 'الإبقاء عليه');

  /// Remove.
  String get remove => _pick('Remove', 'إزالة');

  /// The toast after removing [title].
  String removed(String title) =>
      _pick('${quoted(title)} removed', 'أُزيل ${quoted(title)}');

  /// The move sheet's title.
  String get moveToShelf => _pick('Move to shelf', 'نقل إلى رف');

  /// The toast after moving to [shelf].
  String movedTo(FolioShelf shelf) => _pick(
    'Moved to ${this.shelf(shelf)}',
    'نُقل إلى ${quoted(this.shelf(shelf))}',
  );

  /// [shelf]'s name.
  String shelf(FolioShelf shelf) => switch (shelf) {
    FolioShelf.reading => _pick('Reading', 'قيد القراءة'),
    FolioShelf.finished => _pick('Finished', 'مكتملة'),
    FolioShelf.wishlist => _pick('Wishlist', 'أمنيات'),
  };

  // The Library.

  /// The progress page, and the button that opens it.
  String get yourReading => _pick('Your reading', 'قراءتك');

  /// The form, and the button that opens it.
  String get addBook => _pick('Add a book', 'إضافة كتاب');

  /// The shelves' tab bar.
  String get shelves => _pick('Shelves', 'الرفوف');

  /// What a book's monogram is drawn from: its title without its article,
  /// one word in Arabic (its letters join, so one initial).
  String monogramOf(String title) {
    if (!arabic) return title.replaceFirst('The ', '');
    final word = title.trim().split(RegExp(r'\s+')).first;
    return word.startsWith('ال') && word.length > 3 ? word.substring(2) : word;
  }

  /// The club's tag.
  String get bookClub => _pick('Book club', 'نادي الكتاب');

  /// The showpiece's eyebrow.
  String get nowReading => _pick('Now reading', 'أقرأ الآن');

  /// Update progress.
  String get updateProgress => _pick('Update progress', 'تحديث التقدّم');

  /// Open.
  String get open => _pick('Open', 'فتح');

  /// The year's eyebrow.
  String get thisYear => _pick('This year', 'هذا العام');

  /// Beside the year's figure.
  String ofBooks(int goal) =>
      _pick('of $goal books', 'من ${n(goal)} ${_books(goal)}');

  /// The year's bar, spoken.
  String booksThisYear(int done, int goal) => _pick(
    '$done of $goal books this year',
    '${n(done)} من ${n(goal)} ${_books(goal)} هذا العام',
  );

  /// Under the year's bar.
  String toGo(int left) => _pick(
    '$left to go by the end of December',
    'بقي ${n(left)} ${_books(left)} حتى نهاية ديسمبر',
  );

  // A book's page.

  /// The progress card's eyebrow.
  String get progress => _pick('Progress', 'التقدّم');

  /// Beside the page reached.
  String ofPages(int pages) =>
      _pick('of $pages pages', 'من ${n(pages)} ${_pages(pages)}');

  /// The details' header.
  String get details => _pick('Details', 'التفاصيل');

  /// A book's shelf.
  String get shelfWord => _pick('Shelf', 'الرف');

  /// When reading began.
  String get started => _pick('Started', 'تاريخ البدء');

  /// Not begun.
  String get notYet => _pick('Not yet', 'لم يبدأ بعد');

  /// How many pages.
  String get pagesWord => _pick('Pages', 'الصفحات');

  /// A book's kind.
  String get kind => _pick('Kind', 'النوع');

  /// Page [page], under a note.
  String page(int page) => _pick('Page $page', 'الصفحة ${n(page)}');

  /// The remove button.
  String get removeBook => _pick('Remove book', 'إزالة الكتاب');

  // The form.

  /// No title.
  String get titleMissing =>
      _pick('Give the book its title.', 'اكتب عنوان الكتاب.');

  /// Pages not a number.
  String get pagesWhole =>
      _pick('Pages are a whole number.', 'الصفحات عدد صحيح.');

  /// No author.
  String get unknownAuthor => _pick('Unknown author', 'مؤلف مجهول');

  /// A new book's kind.
  String get fiction => _pick('Fiction', 'أدب');

  /// Cancel.
  String get cancel => _pick('Cancel', 'إلغاء');

  /// Save.
  String get saveBook => _pick('Save book', 'حفظ الكتاب');

  /// The title field.
  String get title => _pick('Title', 'العنوان');

  /// The author field.
  String get author => _pick('Author', 'المؤلف');

  /// The author field's hint.
  String get asOnCover => _pick('As on the cover', 'كما على الغلاف');

  /// The shelf field's hint.
  String get chooseShelf => _pick('Choose a shelf', 'اختر رفًا');

  /// The date field's hint (and the widest date it reserves for).
  String get startedHint => _pick('27 November', '٢٧ نوفمبر');

  /// The club switch.
  String get clubPick => _pick('Book club pick', 'اختيار نادي الكتاب');

  /// The club switch's second line.
  String get clubShelfToo =>
      _pick('Shows on the club’s shelf too', 'يظهر على رف النادي أيضًا');

  // The Notes.

  /// A passage's mark.
  String get passage => _pick('Passage', 'مقتطف');

  /// The kinds' control.
  String get kindOfNote => _pick('Kind of note', 'نوع الملاحظة');

  /// Every kind.
  String get all => _pick('All', 'الكل');

  /// Passages.
  String get passages => _pick('Passages', 'مقتطفات');

  /// Thoughts.
  String get thoughts => _pick('Thoughts', 'خواطر');

  /// No notes.
  String get noNotes => _pick('No notes here yet', 'لا ملاحظات هنا بعد');

  /// Where notes gather.
  String get notesGather => _pick(
    'Notes kept while reading gather on this page.',
    'تجتمع في هذه الصفحة الملاحظات التي تُدوَّن أثناء القراءة.',
  );

  /// A note's foot: its book and its page, the page's word and number kept
  /// together.
  String noteFoot(String title, int page) =>
      _pick('$title · page\u00a0$page', '$title · الصفحة\u00a0${n(page)}');

  // The progress page.

  /// The week's days, Monday first.
  List<String> get days => arabic
      ? const [
          'الاثنين',
          'الثلاثاء',
          'الأربعاء',
          'الخميس',
          'الجمعة',
          'السبت',
          'الأحد',
        ]
      : const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  /// July to November.
  List<String> get months => arabic
      ? const ['يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر']
      : const ['Jul', 'Aug', 'Sep', 'Oct', 'Nov'];

  /// The week's eyebrow.
  String get thisWeek => _pick('This week', 'هذا الأسبوع');

  /// [pages] pages.
  String pagesCount(int pages) =>
      _pick('$pages pages', '${n(pages)} ${_pages(pages)}');

  /// Under the week's figure.
  String aDay(int perDay, int more) => _pick(
    '$perDay a day, $more more than last week',
    '${n(perDay)} في اليوم، بزيادة ${n(more)} عن الأسبوع الماضي',
  );

  /// The week's charts, spoken.
  String get pagesThisWeek =>
      _pick('Pages a day this week', 'الصفحات في اليوم هذا الأسبوع');

  /// The months' chart, spoken.
  String get booksAMonthSpoken => _pick(
    'Books finished and started a month',
    'الكتب التي أنهيتُها والتي بدأتُها كل شهر',
  );

  /// A series: finished.
  String get finished => _pick('Finished', 'أنهيتُها');

  /// A series: started.
  String get startedSeries => _pick('Started', 'بدأتُها');

  /// The kinds' donut, spoken.
  String get byKindSpoken => _pick(
    'Books finished this year, by kind',
    'الكتب المكتملة هذا العام حسب النوع',
  );

  /// Under the donut's figure.
  String get books => _pick('books', 'كتابًا');

  /// The donut's slices.
  List<String> get kinds => arabic
      ? const ['روايات', 'شعر', 'مقالات', 'مسرحيات']
      : const ['Novels', 'Poetry', 'Essays', 'Plays'];

  /// A header.
  String get pagesADay => _pick('Pages a day', 'الصفحات في اليوم');

  /// A header.
  String get booksAMonth => _pick('Books a month', 'الكتب في الشهر');

  /// A header.
  String get byKind => _pick('By kind', 'حسب النوع');

  /// A header.
  String get theYear => _pick('The year', 'العام');

  /// The goal's meter.
  String booksToward(int goal) =>
      _pick('Books toward $goal', 'الكتب نحو ${n(goal)}');

  /// The goal's meter's value.
  String ofGoal(int done, int goal) =>
      _pick('$done of $goal', '${n(done)} من ${n(goal)}');

  // Settings.

  /// A header.
  String get effects => _pick('Effects', 'المؤثرات');

  /// The presets' field.
  String get preset => _pick('Preset', 'النمط');

  /// A custom mix.
  String get presetCustom => _pick(
    'Your own mix of the layers below.',
    'مزيجك الخاص من الطبقات أدناه.',
  );

  /// What the presets do.
  String get presetHelp => _pick(
    'Full is the look as drawn; Quiet turns its loud layers off; '
        'Plain keeps the brass line, the lacquer and the hardware.',
    'الكامل هو المظهر كما رُسم؛ الهادئ يطفئ طبقاته الصاخبة؛ '
        'البسيط يُبقي خط النحاس والورنيش والمعدن.',
  );

  /// A preset.
  String get full => _pick('Full', 'كامل');

  /// A preset.
  String get quiet => _pick('Quiet', 'هادئ');

  /// A preset.
  String get plainPreset => _pick('Plain', 'بسيط');

  /// The frame's field.
  String get frame => _pick('Frame', 'الإطار');

  /// What the frame dresses.
  String get frameHelp => _pick(
    'Cards, dialogs, sheets and the band under the title.',
    'البطاقات والحوارات واللوحات والشريط تحت العنوان.',
  );

  /// A frame.
  String get ribbed => _pick('Ribbed', 'مضلّع');

  /// A frame.
  String get chevron => _pick('Chevron', 'متعرّج');

  /// A frame.
  String get pearl => _pick('Pearl', 'لؤلؤي');

  /// A frame.
  String get plainFrame => _pick('Plain', 'سادة');

  /// A frame.
  String get meander => _pick('Meander', 'مفتاح يوناني');

  /// A frame.
  String get rope => _pick('Rope', 'حبل');

  /// A frame.
  String get stepped => _pick('Stepped', 'مدرّج');

  /// A frame.
  String get scallop => _pick('Scallop', 'أصداف');
  String get beading => _pick('Beading', 'خرز');
  String get dentil => _pick('Dentil', 'أسنان');
  String get sunburst => _pick('Sunburst', 'شمس مشرقة');

  /// A frame.
  String get diamondChain => _pick('Diamond chain', 'سلسلة معيّنات');

  /// A frame.
  String get cloudScroll => _pick('Cloud scroll', 'لفائف السحاب');

  /// The band's pitch.
  String get pitch => _pick('Pitch', 'تباعد النقش');

  /// A pitch.
  String get openPitch => _pick('Open', 'متباعد');

  /// A pitch.
  String get densePitch => _pick('Dense', 'متقارب');

  /// The corner mount's field.
  String get mount => _pick('Corner mount', 'حلية الزوايا');

  /// What the corner mount dresses.
  String get mountHelp => _pick(
    'Metal at each corner of a card standing alone, a dialog and a sheet.',
    'معدن عند كل زاوية لبطاقة قائمة بذاتها وللحوار واللوحة.',
  );

  /// A corner mount.
  String get palmette => _pick('Palmette', 'سعفة');

  /// A corner mount.
  String get mitredCap => _pick('Mitred cap', 'غطاء مشطوف');

  /// The frame's structure.
  String get structure => _pick('Structure', 'البنية');

  /// A structure.
  String get unbroken => _pick('Unbroken', 'متّصل');

  /// A structure.
  String get splitRail => _pick('Split rail', 'إطار منقسم');

  /// The trim's field.
  String get trim => _pick('Trim', 'الحلية');

  /// What the trim dresses.
  String get trimHelp => _pick(
    'Buttons, fields, chips, tabs, toggles and the rest.',
    'الأزرار والحقول والرقائق وعلامات التبويب والمفاتيح وسواها.',
  );

  /// A trim.
  String get restrained => _pick('Restrained', 'متحفّظة');

  /// A trim.
  String get rich => _pick('Rich', 'غنية');

  /// No trim.
  String get none => _pick('None', 'بدون');

  /// The polish slider.
  String get pressPolish => _pick('Press polish', 'لمعان الضغط');

  /// What the polish does.
  String get pressPolishHelp => _pick(
    'How far a press polishes toward brass.',
    'إلى أي حدّ يلمّع الضغط نحو النحاس.',
  );

  /// A switch.
  String get sectionRules => _pick('Section rules', 'خطوط الأقسام');

  /// Its second line.
  String get sectionRulesHelp => _pick(
    'Speed lines after each section’s title',
    'خطوط سرعة بعد عنوان كل قسم',
  );

  /// A switch.
  String get grain => _pick('Grain', 'التعريق');

  /// Its second line.
  String get grainHelp => _pick(
    'The switch’s ebony grain and its shagreen',
    'تعريق الأبنوس في المفتاح وجلده المحبّب',
  );

  /// A header.
  String get appearance => _pick('Appearance', 'المظهر');

  /// Day or night.
  String get light => _pick('Light', 'الإضاءة');

  /// Day.
  String get day => _pick('Day', 'نهار');

  /// Night.
  String get night => _pick('Night', 'ليل');

  /// The system's.
  String get system => _pick('System', 'النظام');

  /// The lacquer's select.
  String get lacquer => _pick('Lacquer', 'الورنيش');

  /// Its helper.
  String get lacquerHelp => _pick(
    'Each lacquer is set by day and by night.',
    'لكل ورنيش ضبطٌ للنهار وآخر لليل.',
  );

  static const _lacquers = {
    'noire': 'ورنيش أسود',
    'rouge': 'ورنيش أحمر',
    'coquille': 'قشر البيض',
    'galuchat': 'شاغرين',
    'macassar': 'أبنوس مكاسر',
    'lapis': 'لازورد',
    'indigo': 'نيلي',
  };

  /// Lacquer [id]'s name, [english] in English.
  String lacquerName(String id, String english) =>
      arabic ? _lacquers[id] ?? english : english;

  /// The words' size.
  String get textSize => _pick('Text size', 'حجم النص');

  /// A header.
  String get reading => _pick('Reading', 'القراءة');

  /// A switch.
  String get eveningReminder => _pick('Evening reminder', 'تذكير مسائي');

  /// Its second line.
  String get eveningReminderHelp => _pick(
    'A note at 21:00 when no page was read',
    'تنبيه في ${n(21)}:${n(0)}${n(0)} إن لم تُقرأ صفحة',
  );

  /// A switch.
  String get progressOnShelves =>
      _pick('Progress on the shelves', 'التقدّم على الرفوف');

  /// Its second line.
  String get progressOnShelvesHelp =>
      _pick('How far along, on each book’s row', 'مدى التقدّم في صف كل كتاب');

  /// A checkbox.
  String get audiobooks =>
      _pick('Count audiobooks as read', 'احتساب الكتب الصوتية مقروءة');

  /// The week's start.
  String get weekStarts =>
      _pick('A reading week starts on', 'يبدأ أسبوع القراءة يوم');

  /// [day] (Monday, Saturday or Sunday) by name.
  String weekday(String day) => switch (day) {
    'Monday' => _pick('Monday', 'الاثنين'),
    'Saturday' => _pick('Saturday', 'السبت'),
    'Sunday' => _pick('Sunday', 'الأحد'),
    _ => day,
  };

  /// A header.
  String get week => _pick('Week', 'الأسبوع');

  /// A row.
  String get exportLibrary => _pick('Export the library', 'تصدير المكتبة');

  /// The export's toast.
  String exportReady(String file) =>
      _pick('$file is ready', 'الملف ${isolate(file)} جاهز');

  /// Its title.
  String get exported => _pick('Exported', 'تمّ التصدير');

  /// A row.
  String get version => _pick('Version', 'الإصدار');

  /// A header.
  String get account => _pick('Account', 'الحساب');

  /// The reader.
  String get reader => _pick('Iris Vale', 'آيريس فيل');

  /// The reader's initials.
  String get readerInitials => _pick('IV', 'آف');

  /// Sign out.
  String get signOut => _pick('Sign out', 'تسجيل الخروج');

  // About.

  /// The pitch's eyebrow.
  String get luxury => _pick('Luxury as a material', 'الفخامة مادّةً');

  /// The pitch.
  String get pitchTitle =>
      _pick('Lacquer, eggshell and brass', 'ورنيش وقشر بيض ونحاس');

  /// The pitch's words.
  String get pitchBody => _pick(
    'Black and red lacquer strung with brass, eggshell and '
        'shagreen, and Deco pattern kept to edges and bands. For any '
        'app that should feel made rather than printed.',
    'ورنيش أسود وأحمر مطعّم بالنحاس، وقشر بيض وشاغرين، ونقش آرت ديكو '
        'يلزم الحواف والأشرطة. لكل تطبيق يُراد له أن يبدو مصنوعًا لا مطبوعًا.',
  );

  /// A button.
  String get openLibrary => _pick('Open the library', 'افتح المكتبة');

  /// A button.
  String get lacquersTitle => _pick('Lacquers', 'ألوان الورنيش');

  /// A header.
  String get threeMoves => _pick('Three moves', 'ثلاث حركات');

  /// The moves' numbers.
  List<String> get moveNumbers =>
      arabic ? const ['١', '٢', '٣'] : const ['I', 'II', 'III'];

  /// The moves' titles.
  List<String> get moveTitles => arabic
      ? const ['مدرّجة ومشدودة', 'ورنيش، قشر بيض، شاغرين', 'الزخرفة في الحافة']
      : const [
          'Stepped and strung',
          'Lacquer, eggshell, shagreen',
          'Ornament in the border',
        ];

  /// The moves' words.
  List<String> get moveBodies => arabic
      ? const [
          'تتدرّج البطاقات والحوارات مرّتين عند كل زاوية، متماثلةً في الأربع، '
              'ويشدّها خطّان من النحاس. وتبقى الأزرار والرقائق والحقول مربّعة.',
          'النحاس هو الخط الوحيد. الورنيش الأحمر يميّز التبويب المختار، وقشر '
              'البيض بلاطة الصف المختار، والشاغرين المفتاح المشغَّل.',
          'نقش البطاقة والحوار يسكن حافته، والنقش نفسه في الشريط تحت الشريط '
              'العلوي، وحلية نحاسية على كل جزء صغير، وخطوط سرعة بعد كل عنوان. '
              'لا شيء خلف الكلمات.',
        ]
      : const [
          'Cards and dialogs step twice at each corner, alike on all four, '
              'strung twice in brass. Buttons, chips and fields stay square.',
          'Brass is the only line. Red lacquer marks the chosen tab, eggshell '
              'a chosen row’s tile, shagreen a switch turned on.',
          'A card’s and a dialog’s pattern lives in its border, the same '
              'pattern in the band under the bar, a brass trim on each small '
              'part, speed lines after a heading. Never behind words.',
        ];

  /// A header.
  String get cornersOpened => _pick('Corners, opened', 'الزوايا، مفتوحة');

  /// A header.
  String get inPlainFace => _pick('In a plain face', 'بخطّ بسيط');

  /// A header.
  String get everyPart => _pick('Every part', 'كل الأجزاء');

  /// The plain tile's title.
  String get tonightsChapter => _pick('Tonight’s chapter', 'فصل الليلة');

  /// Its second line.
  String get chapterSeven => _pick(
    'Chapter seven · about half an hour',
    'الفصل السابع · نحو نصف ساعة',
  );

  /// Its switch.
  String get remindAtNine => _pick('Remind me at nine', 'ذكّرني في التاسعة');

  /// The corners card's eyebrow.
  String get oneStep =>
      _pick('One step, all four corners', 'درجة واحدة، الزوايا الأربع');

  /// The corners card's words.
  String get cornersBody => _pick(
    'An app may set a part’s corners, the same on all four: square, '
        'or rounded up to the medium step. This card is cut at the small '
        'step, its button rounded at the medium.',
    'للتطبيق أن يضبط زوايا الجزء، واحدةً في الأربع: مربّعة، أو مدوّرة حتى '
        'الدرجة المتوسطة. هذه البطاقة مقطوعة عند الدرجة الصغيرة، وزرّها مدوّر '
        'عند المتوسطة.',
  );

  /// The corners card's button.
  String get rounded => _pick('Rounded', 'مدوّر');
}
