part of '../stint_frosted.dart';

class _WordsDelegate extends LocalizationsDelegate<FrostedLocalizations> {
  const _WordsDelegate();
  @override
  bool isSupported(Locale locale) =>
      ['en', 'ar', 'zh', 'es'].contains(locale.languageCode);
  @override
  Future<FrostedLocalizations> load(Locale locale) async =>
      switch (locale.languageCode) {
        'ar' => const _ArabicGlass(),
        'zh' => const _ChineseGlass(),
        'es' => const _SpanishGlass(),
        _ => const _EnglishGlass(),
      };
  @override
  bool shouldReload(_WordsDelegate old) => false;
}

class _EnglishGlass extends FrostedLocalizationsEn {
  const _EnglishGlass();
  @override
  String get searchCommands => const StintWords().commands;
}

class _ArabicGlass extends FrostedLocalizationsEn {
  const _ArabicGlass();
  // A chart's series, as ui_core says a chart's range and extremes.
  @override
  String seriesSummary({
    required String name,
    required String first,
    required String last,
    required String high,
    required String low,
  }) {
    final say = RawWidgetsLocalizations.forLocale(const Locale('ar'));
    return '$name: ${say.chartRangeLabel(first, last)}'
        '${say.listSeparator}${say.chartExtremesLabel(low, high)}';
  }

  // A project's stage as "Step 2 of 4", in the reader's language.
  @override
  String step(int step, int count) =>
      RawWidgetsLocalizations.forLocale(const Locale('ar'))
          .tourStepLabel(step, count);
  @override
  String get remove => 'إزالة';

  @override
  String get chooseFile => 'اختر ملفًا';
  @override
  String get dropFile => 'أو أفلته هنا';
  static const w = StintWords(StintLanguage.ar);
  @override
  String page(int page, int count) => w.pageOf(page, count);
  @override
  String get reorder => w.dragToMove;
  @override
  String get done => w.done;
  @override
  String get send => w.send;
  @override
  String get tryAgain => 'إعادة المحاولة';
  @override
  String get sections => 'الأقسام';
  @override
  String get profileAndSettings => 'الملف الشخصي والإعدادات';
  @override
  String get notifications => 'الإشعارات';
  @override
  String get filters => w.filters;
  @override
  String get month => 'الشهر';
  @override
  String get selectAll => 'تحديد الكل';
  @override
  String get select => 'اختيار';
  @override
  String get selectDate => 'اختيار التاريخ';
  @override
  String get selectTime => 'اختيار الوقت';
  @override
  String get previous => 'السابق';
  @override
  String get next => 'التالي';
  @override
  String get hour => 'الساعة';
  @override
  String get minute => 'الدقيقة';
  @override
  String get am => 'ص';
  @override
  String get pm => 'م';
  @override
  bool get alwaysUse24HourFormat => true;
  @override
  String monthName(int month) => w.monthNames[month - 1];
  @override
  String fullDate(DateTime date) =>
      '${w.weekday(date)}، ${w.shortDate(date)} ${w.number(date.year)}';
  @override
  String shortDate(DateTime date) => w.shortDate(date);
  @override
  String time(int hour, int minute) => w.clock(hour * 60 + minute);
  @override
  String lower(String what) => w.adjust(what, increase: false);
  @override
  String raise(String what) => w.adjust(what, increase: true);
  @override
  String get searchCommands => w.commands;
  @override
  String get noData => w.noEntries;
}

class _ChineseGlass extends FrostedLocalizationsEn {
  const _ChineseGlass();
  // A chart's series, as ui_core says a chart's range and extremes.
  @override
  String seriesSummary({
    required String name,
    required String first,
    required String last,
    required String high,
    required String low,
  }) {
    final say = RawWidgetsLocalizations.forLocale(const Locale('zh'));
    return '$name: ${say.chartRangeLabel(first, last)}'
        '${say.listSeparator}${say.chartExtremesLabel(low, high)}';
  }

  // A project's stage as "Step 2 of 4", in the reader's language.
  @override
  String step(int step, int count) =>
      RawWidgetsLocalizations.forLocale(const Locale('zh'))
          .tourStepLabel(step, count);
  @override
  String get remove => '移除';

  @override
  String get chooseFile => '选择文件';
  @override
  String get dropFile => '或拖放到此处';
  static const words = StintWords(StintLanguage.zh);
  @override
  String page(int page, int count) => words.pageOf(page, count);
  @override
  String get reorder => words.dragToMove;
  @override
  String get done => words.done;
  @override
  String get send => words.send;
  @override
  String get filters => words.filters;
  @override
  bool get alwaysUse24HourFormat => true;
  @override
  String monthName(int month) => words.monthNames[month - 1];
  @override
  String fullDate(DateTime date) => words.dueDate(date);
  @override
  String shortDate(DateTime date) => words.shortDate(date);
  @override
  String time(int hour, int minute) => words.clock(hour * 60 + minute);
  @override
  String lower(String what) => words.adjust(what, increase: false);
  @override
  String raise(String what) => words.adjust(what, increase: true);
  @override
  String get searchCommands => words.commands;
  @override
  String get noData => words.noEntries;
  @override
  String get tryAgain => '重试';
  @override
  String get sections => '版块';
  @override
  String get profileAndSettings => '个人资料和设置';
  @override
  String get notifications => '通知';
  @override
  String get month => '月';
  @override
  String get selectAll => '全选';
  @override
  String get select => '选择';
  @override
  String get selectDate => '选择日期';
  @override
  String get selectTime => '选择时间';
  @override
  String get previous => '上一个';
  @override
  String get next => '下一个';
  @override
  String get hour => '小时';
  @override
  String get minute => '分钟';
  @override
  String get am => '上午';
  @override
  String get pm => '下午';
}

class _SpanishGlass extends FrostedLocalizationsEn {
  const _SpanishGlass();
  // A chart's series, as ui_core says a chart's range and extremes.
  @override
  String seriesSummary({
    required String name,
    required String first,
    required String last,
    required String high,
    required String low,
  }) {
    final say = RawWidgetsLocalizations.forLocale(const Locale('es'));
    return '$name: ${say.chartRangeLabel(first, last)}'
        '${say.listSeparator}${say.chartExtremesLabel(low, high)}';
  }

  // A project's stage as "Step 2 of 4", in the reader's language.
  @override
  String step(int step, int count) =>
      RawWidgetsLocalizations.forLocale(const Locale('es'))
          .tourStepLabel(step, count);
  @override
  String get remove => 'Quitar';

  @override
  String get chooseFile => 'Elegir archivo';
  @override
  String get dropFile => 'o suéltalo aquí';
  static const words = StintWords(StintLanguage.es);
  @override
  String page(int page, int count) => words.pageOf(page, count);
  @override
  String get reorder => words.dragToMove;
  @override
  String get done => words.done;
  @override
  String get send => words.send;
  @override
  String get filters => words.filters;
  @override
  bool get alwaysUse24HourFormat => true;
  @override
  String monthName(int month) => words.monthNames[month - 1];
  @override
  String fullDate(DateTime date) => words.dueDate(date);
  @override
  String shortDate(DateTime date) => words.shortDate(date);
  @override
  String time(int hour, int minute) => words.clock(hour * 60 + minute);
  @override
  String lower(String what) => words.adjust(what, increase: false);
  @override
  String raise(String what) => words.adjust(what, increase: true);
  @override
  String get searchCommands => words.commands;
  @override
  String get noData => words.noEntries;
  @override
  String get tryAgain => 'Reintentar';
  @override
  String get sections => 'Secciones';
  @override
  String get profileAndSettings => 'Perfil y ajustes';
  @override
  String get notifications => 'Notificaciones';
  @override
  String get month => 'Mes';
  @override
  String get selectAll => 'Seleccionar todo';
  @override
  String get select => 'Seleccionar';
  @override
  String get selectDate => 'Elegir fecha';
  @override
  String get selectTime => 'Elegir hora';
  @override
  String get previous => 'Anterior';
  @override
  String get next => 'Siguiente';
  @override
  String get hour => 'Hora';
  @override
  String get minute => 'Minuto';
  @override
  String get am => 'a. m.';
  @override
  String get pm => 'p. m.';
}
