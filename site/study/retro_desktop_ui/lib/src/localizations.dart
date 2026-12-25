part of '../stint_retro_desktop.dart';

class _DesktopWordsDelegate
    extends LocalizationsDelegate<RetroDesktopLocalizations> {
  const _DesktopWordsDelegate();
  @override
  bool isSupported(Locale locale) =>
      ['ar', 'en', 'zh', 'es'].contains(locale.languageCode);
  @override
  Future<RetroDesktopLocalizations> load(Locale locale) async {
    await initializeDateFormatting(locale.languageCode);
    return switch (locale.languageCode) {
      'ar' => const _ArabicDesktopWords(),
      'zh' => const _ChineseDesktopWords(),
      'es' => const _SpanishDesktopWords(),
      _ => const RetroDesktopLocalizationsEn(),
    };
  }

  @override
  bool shouldReload(_DesktopWordsDelegate old) => false;
}

class _ArabicDesktopWords extends RetroDesktopLocalizationsEn {
  const _ArabicDesktopWords() : super(localeName: 'ar');
  static const words = StintWords(StintLanguage.ar);
  @override
  String get dropFiles => 'أفلت الملفات هنا';
  @override
  String get chooseFiles => 'اختيار ملفات';
  @override
  String get pages => words.pages;
  @override
  String pageOf(int page, int total) => words.pageOf(page, total);
  @override
  List<String> get months => words.monthNames;
  @override
  List<String> get weekdaysShort => const ['ن', 'ث', 'ر', 'خ', 'ج', 'س', 'ح'];
  @override
  String get noData => words.noEntries;
  @override
  String get tryAgain => 'إعادة المحاولة';
  @override
  String get choose => 'اختيار';
  @override
  String get chooseDate => 'اختر تاريخًا';
  @override
  String get chooseTime => 'اختر وقتًا';
  @override
  String get hour => 'الساعة';
  @override
  String get minute => 'الدقيقة';
  @override
  String get period => 'الفترة';
  @override
  String get am => 'ص';
  @override
  String get pm => 'م';
  @override
  String get mainNavigation => 'التنقل الرئيسي';
  @override
  String get tabs => 'علامات التبويب';
  @override
  String get average => 'المتوسط';
  @override
  String get cut => 'قص';
  @override
  String get copy => 'نسخ';
  @override
  String get paste => 'لصق';
  @override
  String get selectAll => 'تحديد الكل';
  @override
  String get lookUp => 'بحث';
  @override
  String get searchWeb => 'البحث في الويب';
  @override
  String get share => 'مشاركة';
  @override
  String get scanText => 'مسح النص';
  @override
  String get less => 'أقل';
  @override
  String get more => 'أكثر';
  @override
  String get earlierTabs => 'علامات التبويب السابقة';
  @override
  String get laterTabs => 'علامات التبويب التالية';
}

class _ChineseDesktopWords extends RetroDesktopLocalizationsEn {
  const _ChineseDesktopWords() : super(localeName: 'zh');
  static const words = StintWords(StintLanguage.zh);
  @override
  String get dropFiles => '将文件拖放到此处';
  @override
  String get chooseFiles => '选择文件';
  @override
  String get pages => words.pages;
  @override
  String pageOf(int page, int total) => words.pageOf(page, total);
  @override
  List<String> get months => words.monthNames;
  @override
  List<String> get weekdaysShort => words.weekdayNames;
  @override
  String get noData => words.noEntries;
  @override
  String get tryAgain => '重试';
  @override
  String get choose => '选择';
  @override
  String get chooseDate => '选择日期';
  @override
  String get chooseTime => '选择时间';
  @override
  String get hour => '小时';
  @override
  String get minute => '分钟';
  @override
  String get period => '上午或下午';
  @override
  String get am => '上午';
  @override
  String get pm => '下午';
  @override
  String get mainNavigation => '主导航';
  @override
  String get tabs => '标签页';
  @override
  String get average => '平均值';
  @override
  String get cut => '剪切';
  @override
  String get copy => '复制';
  @override
  String get paste => '粘贴';
  @override
  String get selectAll => '全选';
  @override
  String get lookUp => '查询';
  @override
  String get searchWeb => '搜索网页';
  @override
  String get share => '分享';
  @override
  String get scanText => '扫描文本';
  @override
  String get less => '减少';
  @override
  String get more => '增加';
  @override
  String get earlierTabs => '前面的标签页';
  @override
  String get laterTabs => '后面的标签页';
}

class _SpanishDesktopWords extends RetroDesktopLocalizationsEn {
  const _SpanishDesktopWords() : super(localeName: 'es');
  static const words = StintWords(StintLanguage.es);
  @override
  String get dropFiles => 'Suelta los archivos aquí';
  @override
  String get chooseFiles => 'Elegir archivos';
  @override
  String get pages => words.pages;
  @override
  String pageOf(int page, int total) => words.pageOf(page, total);
  @override
  List<String> get months => words.monthNames;
  @override
  List<String> get weekdaysShort => words.weekdayNames;
  @override
  String get noData => words.noEntries;
  @override
  String get tryAgain => 'Reintentar';
  @override
  String get choose => 'Elegir';
  @override
  String get chooseDate => 'Elegir fecha';
  @override
  String get chooseTime => 'Elegir hora';
  @override
  String get hour => 'Hora';
  @override
  String get minute => 'Minuto';
  @override
  String get period => 'a. m. o p. m.';
  @override
  String get am => 'a. m.';
  @override
  String get pm => 'p. m.';
  @override
  String get mainNavigation => 'Navegación principal';
  @override
  String get tabs => 'Pestañas';
  @override
  String get average => 'Promedio';
  @override
  String get cut => 'Cortar';
  @override
  String get copy => 'Copiar';
  @override
  String get paste => 'Pegar';
  @override
  String get selectAll => 'Seleccionar todo';
  @override
  String get lookUp => 'Consultar';
  @override
  String get searchWeb => 'Buscar en la web';
  @override
  String get share => 'Compartir';
  @override
  String get scanText => 'Escanear texto';
  @override
  String get less => 'Menos';
  @override
  String get more => 'Más';
  @override
  String get earlierTabs => 'Pestañas anteriores';
  @override
  String get laterTabs => 'Pestañas siguientes';
}
