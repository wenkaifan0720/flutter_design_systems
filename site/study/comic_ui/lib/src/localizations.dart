part of '../stint_comic.dart';

class _StintControls extends LocalizationsDelegate<ComicLocalizations> {
  const _StintControls();
  @override
  bool isSupported(Locale locale) =>
      ['ar', 'zh', 'es'].contains(locale.languageCode);
  @override
  Future<ComicLocalizations> load(Locale locale) =>
      SynchronousFuture(switch (locale.languageCode) {
        'zh' => const _ComicChinese(),
        'es' => const _ComicSpanish(),
        _ => const _ComicArabic(),
      });
  @override
  bool shouldReload(_StintControls old) => false;
}

class _ComicArabic extends ComicLocalizationsEn {
  /// The words, in Arabic.
  const _ComicArabic();

  @override
  String get dismiss => 'إغلاق';
  @override
  String get tryAgain => 'حاول مجددًا';
  @override
  String get send => 'إرسال';
  @override
  String get less => 'أقل';
  @override
  String get more => 'أكثر';
  @override
  String get choose => 'اختر';
  @override
  String get chooseDate => 'اختر تاريخًا';
  @override
  String get chooseTime => 'اختر وقتًا';
  @override
  String get mainNavigation => 'الرئيسية';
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
  String get scanText => 'مسح النص ضوئيًا';
  @override
  String rating(int count, int total) => '$count من $total';
  @override
  String rate(int count, int total) => 'قيّم $count من $total';
  @override
  String page(int page, int total) => 'الصفحة $page من $total';
  @override
  String get breadcrumbs => 'أنت هنا';
  @override
  String get previous => 'السابق';
  @override
  String get next => 'التالي';
  @override
  String get dropFiles => 'أفلت الملفات هنا';
  @override
  String get chooseFiles => 'اختر ملفات';
  @override
  String removeFile(String name) => 'أزل $name';
  @override
  String get noData => 'لا شيء لعرضه بعد';
  @override
  String get stepDone => 'تم';
  @override
  String get stepNow => 'الآن';
  @override
  String get stepUpcoming => 'لاحقًا';
  @override
  String rangeFrom(String label) => '$label، من';
  @override
  String rangeTo(String label) => '$label، إلى';
  @override
  String get searchCommands => 'اكتب أمرًا';
  @override
  String get selectRow => 'حدد الصف';
  @override
  String get selectPage => 'حدد هذه الصفحة';
  @override
  String get resize => 'تغيير الحجم';
  @override
  String get notifications => 'الإشعارات';
  @override
  List<String> get months => const StintWords(StintLanguage.ar).monthNames;
  @override
  List<String> get weekdaysShort => const ['ن', 'ث', 'ر', 'خ', 'ج', 'س', 'ح'];
}

class _ComicChinese extends ComicLocalizationsEn {
  const _ComicChinese();
  static const words = StintWords(StintLanguage.zh);
  @override
  List<String> get months => words.monthNames;
  @override
  List<String> get weekdaysShort => words.weekdayNames;
  @override
  String rating(int count, int total) => '$count/$total';
  @override
  String rate(int count, int total) => '评为 $count/$total';
  @override
  String page(int page, int total) => '第 $page 页，共 $total 页';
  @override
  String removeFile(String name) => '移除“$name”';
  @override
  String rangeFrom(String label) => '$label，开始';
  @override
  String rangeTo(String label) => '$label，结束';
  @override
  String get dismiss => '关闭';
  @override
  String get tryAgain => '重试';
  @override
  String get send => '发送';
  @override
  String get less => '减少';
  @override
  String get more => '增加';
  @override
  String get choose => '选择';
  @override
  String get chooseDate => '选择日期';
  @override
  String get chooseTime => '选择时间';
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
  String get breadcrumbs => '导航路径';
  @override
  String get previous => '上一个';
  @override
  String get next => '下一个';
  @override
  String get dropFiles => '将文件拖放到此处';
  @override
  String get chooseFiles => '选择文件';
  @override
  String get noData => '暂无内容';
  @override
  String get stepDone => '已完成';
  @override
  String get stepNow => '进行中';
  @override
  String get stepUpcoming => '未开始';
  @override
  String get searchCommands => '输入命令';
  @override
  String get selectRow => '选择行';
  @override
  String get selectPage => '选择此页';
  @override
  String get resize => '调整大小';
  @override
  String get notifications => '通知';
}

class _ComicSpanish extends ComicLocalizationsEn {
  const _ComicSpanish();
  static const words = StintWords(StintLanguage.es);
  @override
  List<String> get months => words.monthNames;
  @override
  List<String> get weekdaysShort => words.weekdayNames;
  @override
  String rating(int count, int total) => '$count de $total';
  @override
  String rate(int count, int total) => 'Puntuar con $count de $total';
  @override
  String page(int page, int total) => 'Página $page de $total';
  @override
  String removeFile(String name) => 'Quitar $name';
  @override
  String rangeFrom(String label) => '$label, desde';
  @override
  String rangeTo(String label) => '$label, hasta';
  @override
  String get dismiss => 'Cerrar';
  @override
  String get tryAgain => 'Reintentar';
  @override
  String get send => 'Enviar';
  @override
  String get less => 'Menos';
  @override
  String get more => 'Más';
  @override
  String get choose => 'Elegir';
  @override
  String get chooseDate => 'Elegir fecha';
  @override
  String get chooseTime => 'Elegir hora';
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
  String get breadcrumbs => 'Ruta de navegación';
  @override
  String get previous => 'Anterior';
  @override
  String get next => 'Siguiente';
  @override
  String get dropFiles => 'Suelta los archivos aquí';
  @override
  String get chooseFiles => 'Elegir archivos';
  @override
  String get noData => 'Aún no hay nada que mostrar';
  @override
  String get stepDone => 'Completada';
  @override
  String get stepNow => 'En curso';
  @override
  String get stepUpcoming => 'Pendiente';
  @override
  String get searchCommands => 'Escribe un comando';
  @override
  String get selectRow => 'Seleccionar fila';
  @override
  String get selectPage => 'Seleccionar esta página';
  @override
  String get resize => 'Cambiar tamaño';
  @override
  String get notifications => 'Notificaciones';
}
