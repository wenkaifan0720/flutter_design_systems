part of '../stint_neumorphism.dart';

class _PlasterWordsDelegate
    extends LocalizationsDelegate<NeumorphicLocalizations> {
  const _PlasterWordsDelegate();
  @override
  bool isSupported(Locale locale) =>
      ['ar', 'en', 'zh', 'es'].contains(locale.languageCode);
  @override
  Future<NeumorphicLocalizations> load(Locale locale) async {
    await initializeDateFormatting(locale.languageCode);
    return switch (locale.languageCode) {
      'ar' => const _ArabicPlasterWords(),
      'zh' => const _ChinesePlasterWords(),
      'es' => const _SpanishPlasterWords(),
      _ => const NeumorphicLocalizationsEn(),
    };
  }

  @override
  bool shouldReload(_PlasterWordsDelegate old) => false;
}

class _ArabicPlasterWords extends NeumorphicLocalizationsEn {
  const _ArabicPlasterWords() : super(localeName: 'ar');
  static const words = StintWords(StintLanguage.ar);
  @override
  String pageOf(int page, int count) => words.pageOf(page, count);
  @override
  String get breadcrumbs => words.breadcrumb;
  @override
  String get chooseFiles => words.addFiles;
  @override
  String get done => words.done;
  @override
  String get reorder => words.dragToMove;
  @override
  String get current => words.stepUnderWay;
  @override
  String get upcoming => words.stepToCome;
  // A project's stage as "Step 2 of 4", in the reader's language.
  @override
  String stepOf(int step, int count) =>
      RawWidgetsLocalizations.forLocale(const Locale('ar'))
          .tourStepLabel(step, count);
  @override
  List<String> get months => words.monthNames;
  @override
  List<String> get weekdaysShort => const ['ن', 'ث', 'ر', 'خ', 'ج', 'س', 'ح'];
  @override
  String get close => 'إغلاق';
  @override
  String get back => 'رجوع';
  @override
  String get dismiss => 'إغلاق';
  @override
  String get loading => 'جارٍ التحميل';
  @override
  String get tryAgain => 'إعادة المحاولة';
  @override
  String get clearSearch => 'مسح البحث';
  @override
  String get choose => 'اختيار';
  @override
  String get cancel => 'إلغاء';
  @override
  String get chooseDate => 'اختر تاريخًا';
  @override
  String get previousMonth => 'الشهر السابق';
  @override
  String get nextMonth => 'الشهر التالي';
  @override
  String get previous => 'السابق';
  @override
  String get next => 'التالي';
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
  String get delete => 'حذف';
  @override
  String get lookUp => 'بحث';
  @override
  String get searchWeb => 'البحث في الويب';
  @override
  String get share => 'مشاركة';
  @override
  String get scanText => 'مسح النص';
  @override
  String get search => 'بحث';
  @override
  String get today => 'اليوم';
  @override
  String get noResults => 'لا توجد نتائج';
  @override
  String get moreOptions => 'المزيد من الخيارات';
  @override
  String get notifications => 'الإشعارات';
  @override
  String get menu => 'القائمة';
  @override
  String get nothingToShow => 'لا توجد بيانات';
  @override
  String get success => 'نجاح';
  @override
  String get information => 'معلومة';
  @override
  String get warning => 'تنبيه';
  @override
  String get error => 'خطأ';
  @override
  String get pullToRefresh => 'اسحب للتحديث';
  @override
  String get releaseToRefresh => 'أفلت للتحديث';
  @override
  String get refreshing => 'جارٍ التحديث';
  @override
  String get refreshed => 'تم التحديث';
}

class _ChinesePlasterWords extends NeumorphicLocalizationsEn {
  const _ChinesePlasterWords() : super(localeName: 'zh');
  static const words = StintWords(StintLanguage.zh);
  @override
  String pageOf(int page, int count) => words.pageOf(page, count);
  @override
  String get breadcrumbs => words.breadcrumb;
  @override
  String get chooseFiles => words.addFiles;
  @override
  String get done => words.done;
  @override
  String get reorder => words.dragToMove;
  @override
  String get current => words.stepUnderWay;
  @override
  String get upcoming => words.stepToCome;
  // A project's stage as "Step 2 of 4", in the reader's language.
  @override
  String stepOf(int step, int count) =>
      RawWidgetsLocalizations.forLocale(const Locale('zh'))
          .tourStepLabel(step, count);
  @override
  List<String> get months => words.monthNames;
  @override
  List<String> get weekdaysShort => words.weekdayNames;
  @override
  String get close => '关闭';
  @override
  String get back => '返回';
  @override
  String get dismiss => '关闭';
  @override
  String get loading => '正在加载';
  @override
  String get tryAgain => '重试';
  @override
  String get clearSearch => '清除搜索';
  @override
  String get choose => '选择';
  @override
  String get cancel => '取消';
  @override
  String get chooseDate => '选择日期';
  @override
  String get previousMonth => '上个月';
  @override
  String get nextMonth => '下个月';
  @override
  String get previous => '上一个';
  @override
  String get next => '下一个';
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
  String get delete => '删除';
  @override
  String get lookUp => '查询';
  @override
  String get searchWeb => '搜索网页';
  @override
  String get share => '分享';
  @override
  String get scanText => '扫描文本';
  @override
  String get search => '搜索';
  @override
  String get today => '今天';
  @override
  String get noResults => '没有结果';
  @override
  String get moreOptions => '更多选项';
  @override
  String get notifications => '通知';
  @override
  String get menu => '菜单';
  @override
  String get nothingToShow => '暂无内容';
  @override
  String get success => '成功';
  @override
  String get information => '提示';
  @override
  String get warning => '警告';
  @override
  String get error => '错误';
  @override
  String get pullToRefresh => '下拉刷新';
  @override
  String get releaseToRefresh => '松开刷新';
  @override
  String get refreshing => '正在刷新';
  @override
  String get refreshed => '已刷新';
}

class _SpanishPlasterWords extends NeumorphicLocalizationsEn {
  const _SpanishPlasterWords() : super(localeName: 'es');
  static const words = StintWords(StintLanguage.es);
  @override
  String pageOf(int page, int count) => words.pageOf(page, count);
  @override
  String get breadcrumbs => words.breadcrumb;
  @override
  String get chooseFiles => words.addFiles;
  @override
  String get done => words.done;
  @override
  String get reorder => words.dragToMove;
  @override
  String get current => words.stepUnderWay;
  @override
  String get upcoming => words.stepToCome;
  // A project's stage as "Step 2 of 4", in the reader's language.
  @override
  String stepOf(int step, int count) =>
      RawWidgetsLocalizations.forLocale(const Locale('es'))
          .tourStepLabel(step, count);
  @override
  List<String> get months => words.monthNames;
  @override
  List<String> get weekdaysShort => words.weekdayNames;
  @override
  String get close => 'Cerrar';
  @override
  String get back => 'Atrás';
  @override
  String get dismiss => 'Cerrar';
  @override
  String get loading => 'Cargando';
  @override
  String get tryAgain => 'Reintentar';
  @override
  String get clearSearch => 'Borrar búsqueda';
  @override
  String get choose => 'Elegir';
  @override
  String get cancel => 'Cancelar';
  @override
  String get chooseDate => 'Elegir fecha';
  @override
  String get previousMonth => 'Mes anterior';
  @override
  String get nextMonth => 'Mes siguiente';
  @override
  String get previous => 'Anterior';
  @override
  String get next => 'Siguiente';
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
  String get delete => 'Eliminar';
  @override
  String get lookUp => 'Consultar';
  @override
  String get searchWeb => 'Buscar en la web';
  @override
  String get share => 'Compartir';
  @override
  String get scanText => 'Escanear texto';
  @override
  String get search => 'Buscar';
  @override
  String get today => 'Hoy';
  @override
  String get noResults => 'Sin resultados';
  @override
  String get moreOptions => 'Más opciones';
  @override
  String get notifications => 'Notificaciones';
  @override
  String get menu => 'Menú';
  @override
  String get nothingToShow => 'Aún no hay nada que mostrar';
  @override
  String get success => 'Correcto';
  @override
  String get information => 'Información';
  @override
  String get warning => 'Advertencia';
  @override
  String get error => 'Error';
  @override
  String get pullToRefresh => 'Desliza para actualizar';
  @override
  String get releaseToRefresh => 'Suelta para actualizar';
  @override
  String get refreshing => 'Actualizando';
  @override
  String get refreshed => 'Actualizado';
}
