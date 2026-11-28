/// Localized strings for Cyberdeck's Shelf example app (English and Arabic).
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

import 'data.dart';

/// English and Arabic strings for the Shelf example app.
///
/// Register [delegate] beside `GlobalMaterialLocalizations.delegates` and
/// `RawWidgetsLocalizations.delegate` with [supportedLocales].
class ShelfLocalizations {
  /// Creates strings for [locale].
  const ShelfLocalizations(this.locale);

  /// The active locale.
  final Locale locale;

  /// Whether the active locale is Arabic.
  bool get isArabic => locale.languageCode == 'ar';

  /// The locales the Shelf example speaks.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ar'),
  ];

  /// The delegate to install on `MaterialApp.localizationsDelegates`.
  static const LocalizationsDelegate<ShelfLocalizations> delegate =
      _ShelfLocalizationsDelegate();

  /// Reads the nearest [ShelfLocalizations], falling back to [forLocale].
  static ShelfLocalizations of(BuildContext context) =>
      Localizations.of<ShelfLocalizations>(context, ShelfLocalizations) ??
      forLocale(Localizations.maybeLocaleOf(context));

  /// Strings for [locale] (`ar` or English).
  static ShelfLocalizations forLocale(Locale? locale) => ShelfLocalizations(
    locale?.languageCode == 'ar' ? const Locale('ar') : const Locale('en'),
  );

  /// Removes positive tracking on right-to-left scripts so Arabic letters stay
  /// connected.
  TextStyle style(BuildContext context, TextStyle base) =>
      Directionality.of(context) == TextDirection.rtl
      ? base.copyWith(letterSpacing: 0)
      : base;

  /// Formats [date] using ui_core's [RawWidgetsLocalizations.formatMediumDate]
  /// so display dates match date fields across the entire app.
  String formatDate(BuildContext context, DateTime date) =>
      RawWidgetsLocalizations.of(context).formatMediumDate(date);

  /// [value] in the reader's digits: Arabic-Indic (U+0660 to U+0669) in
  /// Arabic, as ui_core writes Arabic dates and numbers
  /// ([RawWidgetsLocalizations.formatDecimal]), ASCII digits otherwise. Every
  /// figure the Shelf shows goes through it, so one card never mixes the two.
  String digits(Object value) {
    final text = '$value';
    if (!isArabic) return text;
    return String.fromCharCodes([
      for (final unit in text.codeUnits)
        unit >= 0x30 && unit <= 0x39 ? unit - 0x30 + 0x0660 : unit,
    ]);
  }

  /// [n] as a two-digit code in the reader's digits (`01`, Arabic `٠١`):
  /// section indices, row numbers and counts.
  String code(int n) => digits('$n'.padLeft(2, '0'));

  /// [percent] as a whole percentage in the reader's digits and sign, as
  /// [RawWidgetsLocalizations.formatPercent] writes it (`62%`, Arabic
  /// `٦٢٪` with its Arabic letter mark).
  String percent(int percent) =>
      isArabic ? '${digits(percent)}\u{66A}\u{61C}' : '$percent%';

  // Shell & navigation
  /// App and brand title.
  String get appTitle => isArabic ? 'الرف' : 'Shelf';

  /// Brand mark in the sidebar header.
  String get brandTitle => isArabic ? 'الرف' : 'SHELF';

  /// Overview destination label.
  String get navDeck => isArabic ? 'الواجهة' : 'Deck';

  /// Books destination label.
  String get navBooks => isArabic ? 'الكتب' : 'Books';

  /// Add destination label.
  String get navAdd => isArabic ? 'إضافة' : 'Add';

  /// Settings destination label.
  String get navSettings => isArabic ? 'الإعدادات' : 'Settings';

  /// Sidebar footer books count label.
  String get readoutBooks => isArabic ? 'الكتب' : 'Books';

  /// Sidebar footer build version label.
  String get readoutBuild => isArabic ? 'الإصدار' : 'Build';

  // Overview
  /// Overview page title.
  String get overviewTitle => isArabic ? 'سايبرديك' : 'Cyberdeck';

  /// Overview kit readout label.
  String get readoutKit => isArabic ? 'النظام' : 'Kit';

  /// Overview kit readout value.
  String get kitValue => isArabic ? 'سايبرديك' : 'DECK';

  /// Overview version readout label.
  String get readoutVer => isArabic ? 'الإصدار' : 'Ver';

  /// Overview palettes count readout label.
  String get readoutPalettes => isArabic ? 'الألوان' : 'Palettes';

  /// Hero display headline.
  String get heroHeadline =>
      isArabic ? 'القطع هو المادة' : 'THE CUT IS THE MATERIAL';

  /// Hero supporting copy.
  String get heroBody => isArabic
      ? 'عناصر مسطّحة بزوايا مشطوفة ٤٥° وتباين عالٍ. ليلية أولاً: حبر للتعبئة، وآخر للإطار، وثالث للتمييز.'
      : 'Flat, boxy controls with 45° corners cut off, set in condensed '
            'capitals. Night first: one ink fills, one outlines, one marks.';

  /// Primary CTA on Overview.
  String get openShelf => isArabic ? 'فتح الرف' : 'Open the shelf';

  /// Secondary CTA on Overview.
  String get stateSheet => isArabic ? 'جدول الحالات' : 'State sheet';

  /// Section 01 title.
  String get sectionThreeMoves => isArabic ? 'ثلاث ركائز' : 'Three moves';

  /// Move 01 title.
  String get move1Title => isArabic ? 'الزاوية المشطوفة' : 'The cut';

  /// Move 01 body.
  String get move1Body => isArabic
      ? 'كل عنصر صندوق مسطّح مشطوف الزوايا بزاوية ٤٥° بما يناسب حجمه.'
      : 'Every part is a box with its corners cut at 45°, sized to the part.';

  /// Move 02 title.
  String get move2Title => isArabic ? 'عكس التحديد' : 'Selection inverts';

  /// Move 02 body.
  String get move2Body => isArabic
      ? 'يتحوّل العنصر المختار إلى كتلة كاملة من حبر التعبئة.'
      : 'A chosen chip, tab or row turns into a block of the fill ink.';

  /// Move 03 title.
  String get move3Title => isArabic ? 'تركيز الزوايا' : 'Focus is corner pips';

  /// Move 03 body.
  String get move3Body => isArabic
      ? 'مثلثات صغيرة عند الزوايا المشطوفة للوحة المفاتيح فقط.'
      : 'Small triangles at the cut corners, for the keyboard only.';

  /// Section 02 title.
  String get sectionCornerOverrides =>
      isArabic ? 'تخصيص الزوايا' : 'Corner overrides';

  /// Corner override card headline.
  String get cornerOverridesHeading =>
      isArabic ? 'أعلى مشطوف · أسفل قائم' : 'TOP CUT · BOTTOM SQUARE';

  /// Corner override card body.
  String get cornerOverridesBody => isArabic
      ? 'تقرأ العناصر style.corners عبر حدود CyberdeckThemeData.shapeLimits. حافظ على التماثل العمودي: زوايا عليا مشطوفة وسفلى قائمة.'
      : 'Parts resolve style.corners through CyberdeckThemeData.shapeLimits '
            '(perCorner, none to extra large). Keep overrides vertically symmetric: '
            'top corners extra large, bottom corners square.';

  /// Overview button to Settings.
  String get tuneEffects => isArabic ? 'ضبط المؤثرات' : 'Tune effects';

  /// Overview button to Books.
  String get browseBooks => isArabic ? 'تصفّح الكتب' : 'Browse books';

  /// Section 03 title.
  String get sectionSixPalettes => isArabic ? 'ست لوحات ألوان' : 'Six palettes';

  /// Section 04 title.
  String get sectionEveryPart => isArabic ? 'كل العناصر' : 'Every part';

  // Books
  /// Index readout label.
  String get readoutIndex => isArabic ? 'الفهرس' : 'Index';

  /// Catalog count readout label.
  String get readoutCatalog => isArabic ? 'السجل' : 'Catalog';

  /// Goal readout label.
  String get readoutGoal => isArabic ? 'الهدف' : 'Goal';

  /// Sort action tooltip and modal title.
  String get sortBooks => isArabic ? 'ترتيب الكتب' : 'Sort books';

  /// Sort option label.
  String sortOption(String key) => switch (key) {
    'author' => isArabic ? 'المؤلف (أ–ي)' : 'Author (A–Z)',
    'progress' => isArabic ? 'تقدّم القراءة' : 'Reading progress',
    _ => isArabic ? 'العنوان (أ–ي)' : 'Title (A–Z)',
  };

  /// Search action tooltip.
  String get searchBooks => isArabic ? 'بحث في الكتب' : 'Search books';

  /// Close search action tooltip.
  String get closeSearch => isArabic ? 'إغلاق البحث' : 'Close search';

  /// Clear search action tooltip.
  String get clearSearch => isArabic ? 'مسح البحث' : 'Clear search';

  /// Search field placeholder.
  String get searchHint =>
      isArabic ? 'ابحث بالعنوان أو المؤلف' : 'Search title or author';

  /// Offline banner title.
  String get syncPausedTitle => isArabic ? 'المزامنة متوقفة' : 'Sync paused';

  /// Offline banner body.
  String get syncPausedBody => isArabic
      ? 'وضع عدم الاتصال مفعّل. يتم عرض سجلات الرف المحلية.'
      : 'Offline mode active. Showing local shelf records.';

  /// Reading goal card caption.
  String get readingGoalCaption =>
      isArabic ? 'هدف القراءة ٢٠٢٦' : 'READING GOAL 2026';

  /// Reading goal figure suffix.
  String ofGoalBooks(int goal) =>
      isArabic ? ' من ${digits(goal)} كتاباً' : ' OF $goal BOOKS';

  /// Reading goal progress bar semantic label.
  String get readingGoalLabel => isArabic ? 'هدف القراءة' : 'Reading goal';

  /// Books filter tab labels.
  List<String> get bookTabs => isArabic
      ? const ['الكل', 'أقرؤها', 'مكتملة', 'للقراءة']
      : const ['All', 'Reading', 'Finished', 'To read'];

  /// Books filter tab bar semantic label.
  String get booksByStatus => isArabic ? 'الكتب حسب الحالة' : 'Books by status';

  /// DataFrame index column label.
  String get colNo => isArabic ? 'م' : 'No.';

  /// DataFrame title column label.
  String get colTitle => isArabic ? 'العنوان' : 'Title';

  /// DataFrame status column label.
  String get colStatus => isArabic ? 'الحالة' : 'Status';

  /// Empty state title (no books).
  String get emptyShelfTitle =>
      isArabic ? 'لا توجد كتب بعد' : 'No books here yet';

  /// Empty state title (no search match).
  String get noMatchTitle =>
      isArabic ? 'لا توجد كتب مطابقة' : 'No matching books';

  /// Empty state message (no books).
  String get emptyShelfBody => isArabic
      ? 'أضف كتاباً لبدء متابعة قائمة قراءتك.'
      : 'Add a book to start tracking your reading list.';

  /// Empty state message (no search match).
  String noMatchBody(String query) => isArabic
      ? 'لا توجد كتب تطابق «$query». امسح التصفية لعرض الرف كاملاً.'
      : 'No books match “$query”. Clear the filter to view the full shelf.';

  /// Empty state action button.
  String get clearFilter => isArabic ? 'مسح التصفية' : 'Clear filter';

  /// Wide detail pane empty selection title.
  String get noBookSelectedTitle =>
      isArabic ? 'لم يُحدَّد كتاب' : 'No book selected';

  /// Wide detail pane empty selection message.
  String get noBookSelectedBody => isArabic
      ? 'اختر كتاباً من القائمة لعرض التقدّم والتفاصيل والملاحظات.'
      : 'Choose a book from the list to view its progress, details, and notes.';

  // Book detail & actions
  /// Delete book icon semantic label.
  String get deleteBookLabel => isArabic ? 'حذف الكتاب' : 'Delete book';

  /// Progress page count readout.
  String pageOf(int read, int pages) => isArabic
      ? 'صفحة ${digits(read)} من ${digits(pages)}'
      : 'PAGE $read OF $pages';

  /// Progress bar semantic label.
  String get readProgressLabel => isArabic ? 'المقروء' : 'Read';

  /// Update progress primary CTA & dialog title.
  String get updateProgress => isArabic ? 'تحديث التقدّم' : 'Update progress';

  /// Quick advance button inside progress dialog.
  String get plus25Pages => isArabic ? '+٢٥ صفحة' : '+25 pages';

  /// Quick finish button inside progress dialog.
  String get markFinished => isArabic ? 'تحديد كمكتمل' : 'Mark finished';

  /// Save action label.
  String get save => isArabic ? 'حفظ' : 'Save';

  /// Cancel action label.
  String get cancel => isArabic ? 'إلغاء' : 'Cancel';

  /// Delete action label.
  String get delete => isArabic ? 'حذف' : 'Delete';

  /// Undo toast action label.
  String get undo => isArabic ? 'تراجع' : 'Undo';

  /// Book detail tabs.
  List<String> get bookDetailTabs =>
      isArabic ? const ['الملاحظات', 'التفاصيل'] : const ['Notes', 'Details'];

  /// Book detail tab bar semantic label.
  String get aboutBook => isArabic ? 'عن الكتاب' : 'About the book';

  /// Spec row label: Shelf.
  String get specShelf => isArabic ? 'الرف' : 'Shelf';

  /// Spec row label: Format.
  String get specFormat => isArabic ? 'النسخة' : 'Format';

  /// Spec row value: Format and page count.
  String formatPages(String format, int pages) =>
      isArabic ? '$format، ${digits(pages)} صفحة' : '$format, $pages pages';

  /// Spec row label: Started.
  String get specStarted => isArabic ? 'تاريخ البدء' : 'Started';

  /// Spec row label: Borrowed from.
  String get specBorrowedFrom => isArabic ? 'مُستعار من' : 'Borrowed from';

  /// Note row title.
  String noteTitle(int index) =>
      isArabic ? 'ملاحظة ${digits(index)}' : 'Note $index';

  /// Note row subtitle.
  String pageNumber(int page) =>
      isArabic ? 'صفحة ${digits(page)}' : 'Page $page';

  /// Delete confirmation dialog title.
  String deleteDialogTitle(String title) =>
      isArabic ? 'حذف «$title»؟' : 'Delete “$title”?';

  /// Delete confirmation dialog body.
  String deleteDialogBody(int notes) => isArabic
      ? 'سيُزال الكتاب وملاحظاته (${digits(notes)}) من رفّك. لا يمكن التراجع عن ذلك.'
      : 'The book and its $notes notes leave your shelf. This can’t be undone.';

  /// Delete confirmation toast message.
  String deletedToast(String title) =>
      isArabic ? 'تم حذف «$title»' : 'Deleted “$title”';

  /// Progress saved toast message.
  String updatedToast(String title) =>
      isArabic ? 'تم تحديث «$title»' : 'Updated “$title”';

  /// Book added toast message.
  String savedToast(String title) =>
      isArabic ? 'تم حفظ «$title»' : 'Saved “$title”';

  /// Book status tag label.
  String bookStatusTag(Book book) => switch (book.status) {
    BookStatus.toRead => isArabic ? 'للقراءة' : 'To read',
    BookStatus.reading =>
      isArabic
          ? 'قراءة ${percent((book.progress * 100).round())}'
          : 'Reading ${(book.progress * 100).round()}%',
    BookStatus.due => isArabic ? 'يُعاد الجمعة' : 'Due Fri',
    BookStatus.overdue => isArabic ? 'متأخر' : 'Overdue',
    BookStatus.finished => isArabic ? 'مكتمل' : 'Finished',
  };

  /// Localized title for built-in sample books, or the book's own title.
  String bookTitle(Book book) {
    if (!isArabic) return book.title;
    return switch (book.id) {
      'left-hand' => 'يد الظلام اليسرى',
      'piranesi' => 'بيرانيسي',
      'dispossessed' => 'المحرومون',
      'empire' => 'ذكرى تُدعى إمبراطورية',
      'sweetgrass' => 'تضفير العشب العطر',
      'middlemarch' => 'ميدلمارش',
      _ => book.title,
    };
  }

  /// Localized author for built-in sample books, or the book's own author.
  String bookAuthor(Book book) {
    if (!isArabic) return book.author;
    return switch (book.id) {
      'left-hand' || 'dispossessed' => 'أورسولا ك. لي غوين',
      'piranesi' => 'سوزانا كلارك',
      'empire' => 'أركادي مارتين',
      'sweetgrass' => 'روبن وول كيمرر',
      'middlemarch' => 'جورج إليوت',
      _ => book.author,
    };
  }

  /// Localized shelf name.
  String shelfName(String key) => switch (key.toLowerCase()) {
    'fiction' => isArabic ? 'روايات' : 'Fiction',
    'essays' => isArabic ? 'مقالات' : 'Essays',
    'poetry' => isArabic ? 'شعر' : 'Poetry',
    _ => key,
  };

  /// Localized format name.
  String bookFormat(Book book) =>
      isArabic && book.format == 'Paperback' ? 'غلاف ورقي' : book.format;

  /// Localized borrower label.
  String? bookBorrowedFrom(Book book) {
    final raw = book.borrowedFrom;
    if (raw == null || !isArabic) return raw;
    return switch (raw) {
      'City Library' => 'مكتبة المدينة',
      'Ana' => 'آنا',
      _ => raw,
    };
  }

  /// Localized note for sample books.
  String? bookNote(Book book) {
    final raw = book.note;
    if (raw == null || !isArabic) return raw;
    if (book.id == 'left-hand') {
      return 'شتاء على كوكب غيثن. يعبر جينلي آي وإسترافن جليد غوبرين؛ '
          'الصداقة هي جوهر الرواية. أعد قراءة الفصل قبل لقاء النادي.';
    }
    return raw;
  }

  // Add book
  /// Add book page title.
  String get addBookTitle => isArabic ? 'إضافة كتاب' : 'Add book';

  /// Save book button label.
  String get saveBook => isArabic ? 'حفظ الكتاب' : 'Save book';

  /// Title field label.
  String get fieldTitle => isArabic ? 'العنوان' : 'Title';

  /// Missing title validation error.
  String get errorTitleRequired =>
      isArabic ? 'أدخل عنواناً لحفظ الكتاب' : 'Enter a title to save the book';

  /// Author field label.
  String get fieldAuthor => isArabic ? 'المؤلف' : 'Author';

  /// Default sample author in Add book form.
  String get defaultAuthor =>
      isArabic ? 'أورسولا ك. لي غوين' : 'Ursula K. Le Guin';

  /// Borrowed checkbox label.
  String get borrowedFromLibrary =>
      isArabic ? 'مُستعار من المكتبة' : 'Borrowed from the library';

  /// Reminder switch label.
  String get remindBeforeDue => isArabic
      ? 'ذكّرني قبل موعد الإعادة بيومين'
      : 'Remind me two days before it’s due';

  /// Due date picker label.
  String get fieldDueBack => isArabic ? 'موعد الإعادة' : 'Due back';

  // Settings
  /// Settings page title.
  String get settingsTitle => isArabic ? 'الإعدادات' : 'Settings';

  /// Mode readout label.
  String get readoutMode => isArabic ? 'الوضع' : 'Mode';

  /// Mode readout value.
  String modeValue(Brightness b) => b == Brightness.dark
      ? (isArabic ? 'ليلي' : 'NIGHT')
      : (isArabic ? 'نهاري' : 'DAY');

  /// Palette readout label.
  String get readoutPalette => isArabic ? 'اللوحة' : 'Palette';

  /// Section 01 title.
  String get sectionAppearance => isArabic ? 'المظهر' : 'Appearance';

  /// Theme label.
  String get labelTheme => isArabic ? 'السمة' : 'Theme';

  /// System brightness segment.
  String get themeSystem => isArabic ? 'النظام' : 'System';

  /// Day brightness segment.
  String get themeDay => isArabic ? 'نهاري' : 'Day';

  /// Night brightness segment.
  String get themeNight => isArabic ? 'ليلي' : 'Night';

  /// Language field label.
  String get labelLanguage => isArabic ? 'اللغة' : 'Language';

  /// Palette field label.
  String get labelPalette => isArabic ? 'لوحة الألوان' : 'Palette';

  /// Palette table column headers.
  String get colId => isArabic ? 'م' : 'ID';

  /// Palette table active header.
  String get colActive => isArabic ? 'نشط' : 'Active';

  /// Localized palette label.
  String paletteName(String id, String fallback) {
    if (!isArabic) return fallback;
    return switch (id) {
      'acid' => 'أسيد',
      'ice' => 'جليد',
      'magenta' => 'ماجنتا',
      'toxic' => 'توكسيك',
      'amber' => 'كهرمان',
      'flare' => 'وهج',
      _ => fallback,
    };
  }

  /// Section 02 title.
  String get sectionEffects => isArabic ? 'المؤثرات' : 'Effects';

  /// Preset label.
  String get labelPreset => isArabic ? 'النمط' : 'Preset';

  /// Preset semantic label.
  String get labelEffectsPreset => isArabic ? 'نمط المؤثرات' : 'Effects preset';

  /// Full preset label.
  String get presetFull => isArabic ? 'كامل' : 'Full';

  /// Quiet preset label.
  String get presetQuiet => isArabic ? 'هادئ' : 'Quiet';

  /// Plain preset label.
  String get presetPlain => isArabic ? 'بسيط' : 'Plain';

  /// Background grid label.
  String get labelBackgroundGrid =>
      isArabic ? 'شبكة الخلفية' : 'Background grid';

  /// Grid on label.
  String get gridOn => isArabic ? 'مفعّل' : 'On';

  /// Grid faint label.
  String get gridFaint => isArabic ? 'خافت' : 'Faint';

  /// Grid off label.
  String get gridOff => isArabic ? 'إيقاف' : 'Off';

  /// Frame brackets switch title.
  String get fxFrameBrackets => isArabic ? 'أقواس الإطار' : 'Frame brackets';

  /// Frame brackets switch subtitle.
  String get fxFrameBracketsSub => isArabic
      ? 'زوايا الشاشة ومشابك البطاقات وتيجان الشريط العلوي'
      : 'Viewport corner brackets, panel clamps, and top crowns';

  /// Bus connectors switch title.
  String get fxBusConnectors => isArabic ? 'خطوط الربط' : 'Bus connectors';

  /// Bus connectors switch subtitle.
  String get fxBusConnectorsSub => isArabic
      ? 'الخط الجانبي ووصلات الأقسام وجسر الشريط الجانبي'
      : 'Start-edge bus spine, block taps, and sidebar bridge';

  /// Hazard stripes switch title.
  String get fxHazardStripes => isArabic ? 'أشرطة التحذير' : 'Hazard stripes';

  /// Hazard stripes switch subtitle.
  String get fxHazardStripesSub => isArabic
      ? 'خطوط مائلة بزاوية ٤٥° على البطاقات الرئيسية ونوافذ الحذف'
      : 'Diagonal 45° warning bands on hero cards and dialogs';

  /// Ruler ticks switch title.
  String get fxRulerTicks => isArabic ? 'تدريجات المسطرة' : 'Ruler ticks';

  /// Ruler ticks switch subtitle.
  String get fxRulerTicksSub => isArabic
      ? 'علامات المعايرة على الأشرطة ومنزلقات التمرير والمقاييس'
      : 'Calibration ticks on bars, sliders, meters, and open bays';

  /// Section indices switch title.
  String get fxSectionIndices => isArabic ? 'أرقام الأقسام' : 'Section indices';

  /// Section indices switch subtitle.
  String get fxSectionIndicesSub => isArabic
      ? 'كتل الترقيم المعكوسة ٠١ و ٠٢ في رؤوس الأقسام'
      : 'Inverted tabular 01, 02 code blocks on section headers';

  /// Readout casing switch title.
  String get fxReadoutCasing => isArabic ? 'إطارات القراءات' : 'Readout casing';

  /// Readout casing switch subtitle.
  String get fxReadoutCasingSub => isArabic
      ? 'صناديق مشطوفة حول قراءات الشريط العلوي والشريط الجانبي'
      : 'Chamfered boxes around top-bar and footer status readouts';

  /// Section 03 title.
  String get sectionReading => isArabic ? 'القراءة' : 'Reading';

  /// Yearly goal label.
  String get labelYearlyGoal => isArabic ? 'الهدف السنوي' : 'Yearly goal';

  /// Yearly goal readout value.
  String yearlyGoalBooks(int count) =>
      isArabic ? '${digits(count)} كتاباً' : '$count BOOKS';

  /// Yearly goal semantic formatter.
  String yearlyGoalValueText(int count) =>
      isArabic ? '${digits(count)} كتاباً' : '$count books';

  /// Reading reminders switch title.
  String get labelReminders => isArabic ? 'تذكير القراءة' : 'Reading reminders';

  /// Reading reminders switch subtitle.
  String get labelRemindersSub => isArabic
      ? 'الساعة ٢١:٠٠ في الأيام التي لم تقرأ فيها'
      : 'At 21:00 on days you have not read';

  /// Show finished switch title.
  String get labelShowFinished =>
      isArabic ? 'عرض الكتب المكتملة' : 'Show finished books';

  /// Default shelf label.
  String get labelDefaultShelf => isArabic ? 'الرف الافتراضي' : 'Default shelf';

  /// Section 04 title.
  String get sectionShelfData => isArabic ? 'بيانات الرف' : 'Shelf data';

  /// Clear shelf button label.
  String get clearShelf => isArabic ? 'مسح الرف' : 'Clear shelf';
}

class _ShelfLocalizationsDelegate
    extends LocalizationsDelegate<ShelfLocalizations> {
  const _ShelfLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<ShelfLocalizations> load(Locale locale) =>
      SynchronousFuture<ShelfLocalizations>(
        ShelfLocalizations.forLocale(locale),
      );

  @override
  bool shouldReload(_ShelfLocalizationsDelegate old) => false;
}
