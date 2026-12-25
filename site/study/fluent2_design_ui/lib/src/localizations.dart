part of '../stint_fluent2_design.dart';

class _StintControls extends LocalizationsDelegate<Fluent2Localizations> {
  const _StintControls();
  @override
  bool isSupported(Locale locale) =>
      ['ar', 'zh', 'es'].contains(locale.languageCode);
  @override
  Future<Fluent2Localizations> load(Locale locale) =>
      SynchronousFuture(switch (locale.languageCode) {
        'zh' => const _Fluent2Chinese(),
        'es' => const _Fluent2Spanish(),
        _ => const _Fluent2Arabic(),
      });
  @override
  bool shouldReload(_StintControls old) => false;
}

class _Fluent2Arabic extends Fluent2LocalizationsEn {
  @override
  String removeLabel(String label) =>
      const StintWords(StintLanguage.ar).remove(label);
  @override
  String pageNumber(int page) =>
      'الصفحة ${const StintWords(StintLanguage.ar).number(page)}';
  @override
  String currentPage(String label) => '$label، الصفحة الحالية';
  const _Fluent2Arabic();

  @override
  String get previousSlide => 'الشريحة السابقة';
  @override
  String get nextSlide => 'الشريحة التالية';

  @override
  String backTo(String where) => 'العودة إلى $where';
  @override
  String get dismiss => 'تجاهل';
  @override
  String get tryAgain => 'حاول مجددًا';
  @override
  String get send => 'إرسال';
  @override
  String get attachFile => 'إرفاق ملف';
  @override
  String get emoji => 'رموز تعبيرية';
  @override
  String moreOptionsFor(String label) => 'خيارات إضافية لـ $label';
  @override
  String get filters => 'عوامل التصفية';
  @override
  String remove(String label) => 'إزالة $label';
  @override
  String get removeAction => 'إزالة';
  @override
  String get newItem => 'جديد';
  @override
  String get morePlaces => 'أماكن أخرى';
  @override
  String morePlacesCount(int count) =>
      '$morePlaces، ${const StintWords(StintLanguage.ar).number(count)}';
  // A chart line's span, in the reader's language.
  @override
  String fromTo(String from, String to) =>
      RawWidgetsLocalizations.forLocale(const Locale('ar'))
          .chartRangeLabel(from, to);
  @override
  String stepOf(int step, int steps) => 'الخطوة $step من $steps';
  @override
  String get notifications => 'الإشعارات';
  @override
  String accountSettings(String name) => '$name، الملف الشخصي والإعدادات';
  @override
  String get profileAndSettings => 'الملف الشخصي والإعدادات';
  @override
  String pageOf(int page, int count) => 'الصفحة $page من $count';
  @override
  String get chooseTime => 'اختر وقتًا';
  @override
  String get chooseDate => 'اختر تاريخًا';
  @override
  String get chooseDates => 'اختر تواريخ';
  @override
  String get dropFiles => 'اسحب الملفات إلى هنا';
  @override
  String get browseFiles => 'تصفّح الملفات';
  @override
  String get cut => 'قص';
  @override
  String get copy => 'نسخ';
  @override
  String get paste => 'لصق';
  @override
  String get selectAll => 'تحديد الكل';
  @override
  String get share => 'مشاركة';
  @override
  String get other => 'أخرى';
  @override
  String get menu => 'القائمة';
  @override
  String get selectAnOption => 'اختر خيارًا';
  @override
  String get selectADate => 'اختر تاريخًا...';
  @override
  String get addPeople => 'أضف أشخاصًا';
  @override
  String get typeAMessage => 'اكتب رسالة';
  @override
  String get message => 'رسالة';
  @override
  String get create => 'إنشاء';
  @override
  String get expandNavigation => 'توسيع التنقل';
  @override
  String get collapseNavigation => 'طي التنقل';
  @override
  String get gotIt => 'فهمت';
  @override
  String notificationsUnread(int count) => 'الإشعارات، $count غير مقروءة';
  @override
  String get information => 'معلومات';
  @override
  String get success => 'نجاح';
  @override
  String get warning => 'تحذير';
  @override
  String get error => 'خطأ';
  @override
  List<String> get months => const [
    'يناير',
    'فبراير',
    'مارس',
    'أبريل',
    'مايو',
    'يونيو',
    'يوليو',
    'أغسطس',
    'سبتمبر',
    'أكتوبر',
    'نوفمبر',
    'ديسمبر',
  ];
  @override
  List<String> get monthsShort => months;
  @override
  List<String> get weekdaysShort => const ['ن', 'ث', 'ر', 'خ', 'ج', 'س', 'ح'];

  @override
  String get opensList => 'يفتح القائمة';
  @override
  String get opensMenu => 'يفتح قائمة إجراءات';
  @override
  String get opensCalendar => 'يفتح التقويم';
  @override
  String get opensSearch => 'يفتح البحث';
  @override
  String get increase => 'زيادة';
  @override
  String get decrease => 'تقليل';
  @override
  String get hour => 'الساعة';
  @override
  String get minute => 'الدقيقة';
  @override
  String get am => 'ص';
  @override
  String get pm => 'م';
  @override
  String get toolbar => 'شريط الأدوات';
  @override
  String get selectAllRows => 'تحديد كل الصفوف';
  @override
  String get lookUp => 'بحث';
  @override
  String get searchWeb => 'بحث في الويب';
  @override
  String get scanText => 'مسح النص';
  @override
  String fullDate(DateTime date) =>
      "${const StintWords(StintLanguage.ar).weekday(date)}، ${shortDate(date)}";
  @override
  String shortDate(DateTime date) =>
      const StintWords(StintLanguage.ar).shortDate(date);
  @override
  String monthYear(DateTime date) =>
      "${months[date.month - 1]} ${const StintWords(StintLanguage.ar).number(date.year)}";
}

class _Fluent2Chinese extends Fluent2LocalizationsEn {
  @override
  String removeLabel(String label) =>
      const StintWords(StintLanguage.zh).remove(label);
  @override
  String pageNumber(int page) => '第 $page 页';
  @override
  String currentPage(String label) => '$label，当前页面';
  const _Fluent2Chinese();

  @override
  String get previousSlide => '上一张幻灯片';
  @override
  String get nextSlide => '下一张幻灯片';
  static const words = StintWords(StintLanguage.zh);
  @override
  String backTo(String where) => '返回$where';
  @override
  String moreOptionsFor(String label) => '$label的更多选项';
  @override
  String remove(String label) => '移除“$label”';
  @override
  String stepOf(int step, int steps) => '第 $step 步，共 $steps 步';
  @override
  String accountSettings(String name) => '$name，个人资料和设置';
  @override
  String pageOf(int page, int count) => '第 $page 页，共 $count 页';
  @override
  String notificationsUnread(int count) => '通知，$count 条未读';
  @override
  List<String> get months => words.monthNames;
  @override
  List<String> get monthsShort => words.monthNames;
  @override
  List<String> get weekdaysShort => words.weekdayNames;
  @override
  String fullDate(DateTime date) =>
      '${words.dueDate(date)} ${words.weekday(date)}';
  @override
  String shortDate(DateTime date) => words.shortDate(date);
  @override
  String monthYear(DateTime date) => '${date.year}年${months[date.month - 1]}';
  @override
  String get dismiss => '关闭';
  @override
  String get tryAgain => '重试';
  @override
  String get send => '发送';
  @override
  String get attachFile => '添加附件';
  @override
  String get emoji => '表情符号';
  @override
  String get filters => '筛选';
  @override
  String get removeAction => '移除';
  @override
  String get newItem => '新建';
  @override
  String get morePlaces => '更多页面';
  @override
  String morePlacesCount(int count) =>
      '$morePlaces，${const StintWords(StintLanguage.zh).number(count)}';
  // A chart line's span, in the reader's language.
  @override
  String fromTo(String from, String to) =>
      RawWidgetsLocalizations.forLocale(const Locale('zh'))
          .chartRangeLabel(from, to);
  @override
  String get notifications => '通知';
  @override
  String get profileAndSettings => '个人资料和设置';
  @override
  String get chooseTime => '选择时间';
  @override
  String get chooseDate => '选择日期';
  @override
  String get chooseDates => '选择日期';
  @override
  String get dropFiles => '将文件拖到此处';
  @override
  String get browseFiles => '浏览文件';
  @override
  String get cut => '剪切';
  @override
  String get copy => '复制';
  @override
  String get paste => '粘贴';
  @override
  String get selectAll => '全选';
  @override
  String get share => '分享';
  @override
  String get other => '其他';
  @override
  String get menu => '菜单';
  @override
  String get selectAnOption => '请选择';
  @override
  String get selectADate => '选择日期';
  @override
  String get addPeople => '添加人员';
  @override
  String get typeAMessage => '输入消息';
  @override
  String get message => '消息';
  @override
  String get create => '创建';
  @override
  String get expandNavigation => '展开导航';
  @override
  String get collapseNavigation => '收起导航';
  @override
  String get gotIt => '知道了';
  @override
  String get information => '信息';
  @override
  String get success => '成功';
  @override
  String get warning => '警告';
  @override
  String get error => '错误';
  @override
  String get opensList => '打开列表';
  @override
  String get opensMenu => '打开菜单';
  @override
  String get opensCalendar => '打开日历';
  @override
  String get opensSearch => '打开搜索';
  @override
  String get increase => '增加';
  @override
  String get decrease => '减少';
  @override
  String get hour => '小时';
  @override
  String get minute => '分钟';
  @override
  String get am => '上午';
  @override
  String get pm => '下午';
  @override
  String get toolbar => '工具栏';
  @override
  String get selectAllRows => '选择所有行';
  @override
  String get lookUp => '查询';
  @override
  String get searchWeb => '搜索网页';
  @override
  String get scanText => '扫描文本';
}

class _Fluent2Spanish extends Fluent2LocalizationsEn {
  @override
  String removeLabel(String label) =>
      const StintWords(StintLanguage.es).remove(label);
  @override
  String pageNumber(int page) => 'Página $page';
  @override
  String currentPage(String label) => '$label, página actual';
  const _Fluent2Spanish();

  @override
  String get previousSlide => 'Diapositiva anterior';
  @override
  String get nextSlide => 'Diapositiva siguiente';
  static const words = StintWords(StintLanguage.es);
  @override
  String backTo(String where) => 'Volver a $where';
  @override
  String moreOptionsFor(String label) => 'Más opciones para $label';
  @override
  String remove(String label) => 'Quitar $label';
  @override
  String stepOf(int step, int steps) => 'Paso $step de $steps';
  @override
  String accountSettings(String name) => '$name, perfil y ajustes';
  @override
  String pageOf(int page, int count) => 'Página $page de $count';
  @override
  String notificationsUnread(int count) => 'Notificaciones, $count sin leer';
  @override
  List<String> get months => words.monthNames;
  @override
  List<String> get monthsShort => words.monthNames;
  @override
  List<String> get weekdaysShort => words.weekdayNames;
  @override
  String fullDate(DateTime date) =>
      '${words.weekday(date)}, ${words.dueDate(date)}';
  @override
  String shortDate(DateTime date) => words.shortDate(date);
  @override
  String monthYear(DateTime date) => '${months[date.month - 1]} ${date.year}';
  @override
  String get dismiss => 'Cerrar';
  @override
  String get tryAgain => 'Reintentar';
  @override
  String get send => 'Enviar';
  @override
  String get attachFile => 'Adjuntar archivo';
  @override
  String get emoji => 'Emojis';
  @override
  String get filters => 'Filtros';
  @override
  String get removeAction => 'Quitar';
  @override
  String get newItem => 'Nuevo';
  @override
  String get morePlaces => 'Más secciones';
  @override
  String morePlacesCount(int count) =>
      '$morePlaces, ${const StintWords(StintLanguage.es).number(count)}';
  // A chart line's span, in the reader's language.
  @override
  String fromTo(String from, String to) =>
      RawWidgetsLocalizations.forLocale(const Locale('es'))
          .chartRangeLabel(from, to);
  @override
  String get notifications => 'Notificaciones';
  @override
  String get profileAndSettings => 'Perfil y ajustes';
  @override
  String get chooseTime => 'Elegir hora';
  @override
  String get chooseDate => 'Elegir fecha';
  @override
  String get chooseDates => 'Elegir fechas';
  @override
  String get dropFiles => 'Arrastra los archivos aquí';
  @override
  String get browseFiles => 'Explorar archivos';
  @override
  String get cut => 'Cortar';
  @override
  String get copy => 'Copiar';
  @override
  String get paste => 'Pegar';
  @override
  String get selectAll => 'Seleccionar todo';
  @override
  String get share => 'Compartir';
  @override
  String get other => 'Otros';
  @override
  String get menu => 'Menú';
  @override
  String get selectAnOption => 'Elige una opción';
  @override
  String get selectADate => 'Elige una fecha';
  @override
  String get addPeople => 'Añadir personas';
  @override
  String get typeAMessage => 'Escribe un mensaje';
  @override
  String get message => 'Mensaje';
  @override
  String get create => 'Crear';
  @override
  String get expandNavigation => 'Expandir navegación';
  @override
  String get collapseNavigation => 'Contraer navegación';
  @override
  String get gotIt => 'Entendido';
  @override
  String get information => 'Información';
  @override
  String get success => 'Correcto';
  @override
  String get warning => 'Advertencia';
  @override
  String get error => 'Error';
  @override
  String get opensList => 'Abre la lista';
  @override
  String get opensMenu => 'Abre un menú';
  @override
  String get opensCalendar => 'Abre el calendario';
  @override
  String get opensSearch => 'Abre la búsqueda';
  @override
  String get increase => 'Aumentar';
  @override
  String get decrease => 'Reducir';
  @override
  String get hour => 'Hora';
  @override
  String get minute => 'Minuto';
  @override
  String get am => 'a. m.';
  @override
  String get pm => 'p. m.';
  @override
  String get toolbar => 'Barra de herramientas';
  @override
  String get selectAllRows => 'Seleccionar todas las filas';
  @override
  String get lookUp => 'Consultar';
  @override
  String get searchWeb => 'Buscar en la web';
  @override
  String get scanText => 'Escanear texto';
}
