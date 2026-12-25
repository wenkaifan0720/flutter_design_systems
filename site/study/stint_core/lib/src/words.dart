import 'dart:ui' show Locale;

import 'package:ui_core/ui_core.dart'
    show RawChartValueFormat, RawStatValuePart;

import 'models.dart';
import 'projects.dart';

/// The languages Stint speaks. Its own words, the seed content, dates,
/// durations and digits follow the language; Arabic reads right to left.
enum StintLanguage {
  en('English'),
  ar('العربية'),
  zh('简体中文'),
  es('Español');

  const StintLanguage(this.nativeName);

  /// The language's name in its own words, as a language picker lists it.
  final String nativeName;

  /// Whether the language reads right to left.
  bool get rtl => this == ar;

  /// The locale an app passes to its 'locale'.
  Locale get locale => Locale(name);

  /// Every language's locale, for an app's 'supportedLocales'.
  static const locales = [
    Locale('en'),
    Locale('ar'),
    Locale('zh'),
    Locale('es'),
  ];

  /// The language whose code is [code] (en, ar, zh, es), else English.
  static StintLanguage forCode(String? code) =>
      values.where((l) => l.name == code).firstOrNull ?? en;
}

/// Application copy, fixtures and display formats follow the same language.
class StintWords {
  const StintWords([this.language = StintLanguage.en]);
  final StintLanguage language;

  /// Whether the words are Arabic: right to left, with Arabic-Indic digits.
  bool get arabic => language == StintLanguage.ar;
  static const _arabicDigits = '٠١٢٣٤٥٦٧٨٩';

  /// The same word in English, Arabic, Chinese and Spanish.
  String _w(String en, String ar, String zh, String es) => switch (language) {
    StintLanguage.en => en,
    StintLanguage.ar => ar,
    StintLanguage.zh => zh,
    StintLanguage.es => es,
  };

  String text(TeamText value) => value.inLanguage(language);
  String get today => _w('Today', 'اليوم', '今天', 'Hoy');
  String get tasks => _w('Tasks', 'المهام', '任务', 'Tareas');

  /// The timesheet place. Chinese and Spanish name the hours worked: their
  /// word for time alone reads as time in general.
  String get time => _w('Time', 'الوقت', '工时', 'Horas');

  String get settings => _w('Settings', 'الإعدادات', '设置', 'Ajustes');

  /// [settings] for a navigation slot too narrow for Arabic's 'الإعدادات'.
  String get settingsShort => _w('Settings', 'الضبط', '设置', 'Ajustes');
  String get teamName =>
      _w('Fieldwork Studio', 'استوديو فيلدورك', '菲尔德沃克工作室', 'Fieldwork Studio');
  String get greeting => _w(
    'Good morning, Maya',
    'صباح الخير يا مايا',
    '早上好，玛雅',
    'Buenos días, Maya',
  );
  String get openTasks =>
      _w('Open tasks', 'المهام المفتوحة', '未完成的任务', 'Tareas pendientes');
  String get hoursThisWeek =>
      _w('Hours this week', 'ساعات هذا الأسبوع', '本周工时', 'Horas esta semana');
  String get upNext => _w('Up next', 'المهام القادمة', '接下来', 'A continuación');
  String get runningTimer =>
      _w('Running timer', 'المؤقّت يعمل', '正在计时', 'En curso');
  String get stoppedTimer =>
      _w('Timer stopped', 'المؤقّت متوقّف', '计时已停止', 'Cronómetro detenido');
  String get startTimer =>
      _w('Start a timer', 'بدء مؤقّت', '开始计时', 'Iniciar cronómetro');
  String get stopTimer => _w('Stop', 'إيقاف', '停止', 'Detener');
  String get switchTask =>
      _w('Switch task', 'تبديل المهمة', '切换任务', 'Cambiar de tarea');

  /// What a screen reader hears on a reorderable row's grip.
  String get dragToMove => _w(
    'Drag, or press Alt with the up or down arrow, to move it',
    'اسحبه، أو اضغط Alt مع السهم لأعلى أو لأسفل، لنقله',
    '拖动，或按住 Alt 键并按上下箭头键来移动',
    'Arrastra, o pulsa Alt y la flecha arriba o abajo, para mover la fila',
  );

  /// A timeline step that is over, as a screen reader hears it after the
  /// step's words.
  String get stepDone => _w('done', 'تمّت', '已完成', 'completada');

  /// A timeline step under way.
  String get stepUnderWay => _w('under way', 'جارية', '进行中', 'en curso');

  /// A timeline step still to come.
  String get stepToCome => _w('to come', 'قادمة', '未开始', 'pendiente');

  /// What the bar under a running timer measures.
  String get againstEstimate => _w(
    'Time against estimate',
    'الوقت مقابل التقدير',
    '已用时间与预估时间',
    'Tiempo frente a la estimación',
  );

  /// The running task's [spent] minutes against its [estimate]: "32m of 45m
  /// estimate", or once past it, "17m over the 45m estimate".
  String spentOfEstimate(int spent, int estimate) {
    final all = duration(estimate);
    if (spent <= estimate) {
      final done = duration(spent);
      return _w(
        '$done of $all estimate',
        '$done من تقدير $all',
        '预估 $all，已用 $done',
        '$done de $all estimados',
      );
    }
    final over = duration(spent - estimate);
    return _w(
      '$over over the $all estimate',
      'تجاوز تقدير $all بمقدار $over',
      '预估 $all，已超出 $over',
      '$over más de lo estimado ($all)',
    );
  }

  String get noTimerTasks => _w(
    'No open tasks to track.',
    'لا توجد مهام مفتوحة للتوقيت.',
    '没有可计时的未完成任务。',
    'No hay tareas pendientes que cronometrar.',
  );
  String get todaysPlan =>
      _w('Today’s plan', 'خطة اليوم', '今日计划', 'Plan de hoy');
  String get noTasksToday => _w(
    'No tasks due today.',
    'لا توجد مهام مستحقة اليوم.',
    '今天没有到期的任务。',
    'Hoy no vence ninguna tarea.',
  );
  String get timeBlocks =>
      _w('Time blocks', 'فترات العمل', '工作时段', 'Bloques de tiempo');
  String get noBlocks => _w(
    'No time logged today yet.',
    'لم يُسجَّل وقت اليوم بعد.',
    '今天还没有记录工时。',
    'Aún no hay horas registradas hoy.',
  );
  String get laterThisWeek =>
      _w('Later this week', 'لاحقًا هذا الأسبوع', '本周稍后', 'Resto de la semana');
  String get teamActivity =>
      _w('Team activity', 'نشاط الفريق', '团队动态', 'Actividad del equipo');
  String get recentActivity =>
      _w('Recent activity', 'آخر المستجدات', '最近动态', 'Actividad reciente');
  String get noActivity => _w(
    'No activity yet.',
    'لا يوجد نشاط بعد.',
    '还没有动态。',
    'Aún no hay actividad.',
  );
  String get notTracking => _w(
    'Not tracking a task',
    'لا توجد مهمة قيد التوقيت',
    '没有正在计时的任务',
    'Sin cronómetro activo',
  );
  String since(DateTime start) {
    final at = clock(minuteOfDay(start));
    return _w(
      'Since $at',
      'منذ $at',
      '$at\u00a0开\u2060始',
      start.hour == 1 ? 'Desde la $at' : 'Desde las $at',
    );
  }

  String timeRange(TimeEntry entry) =>
      '\u2066${clock(entry.start)}–${clock(entry.end)}\u2069';

  /// The separator between the parts of a meta line. In Arabic a middle dot
  /// beside Arabic-Indic digits reads as a zero (٠), so the Arabic comma
  /// stands there instead.
  String get dot => arabic ? '\u060c ' : ' · ';

  /// [dot] where the line must not break beside it.
  String get dotInLine => dot.replaceAll(' ', '\u00a0');

  // A day with nothing due says so, not "0 of 0 done".
  String progress(int done, int all) => all == 0
      ? _w(
          'Nothing due today',
          'لا شيء مستحق اليوم',
          '今天没有到期的任务',
          'Hoy no vence nada',
        )
      : _w(
          '$done of $all done',
          '${number(done)} من ${number(all)} مكتملة',
          '已完成 $done/$all',
          '$done de $all completadas',
        );
  String elapsed(Duration value) {
    final seconds = value.isNegative ? 0 : value.inSeconds;
    final zero = number(0);
    return [
      seconds ~/ 3600,
      seconds ~/ 60 % 60,
      seconds % 60,
    ].map((n) => number(n).padLeft(2, zero)).join(':');
  }

  String elapsedLabel(String reading) => _w(
    'Elapsed time, $reading',
    'الوقت المنقضي، $reading',
    '已用时间，$reading',
    'Tiempo transcurrido, $reading',
  );

  String timeAgo(DateTime at, DateTime now) {
    final minutes = now.difference(at).inMinutes;
    if (minutes < 1) return _w('Just now', 'الآن', '刚刚', 'Ahora mismo');
    if (minutes >= 1440) return relativeDay(-(minutes ~/ 1440));
    final hours = minutes >= 60;
    final n = hours ? minutes ~/ 60 : minutes;
    switch (language) {
      case StintLanguage.en:
        return '${number(n)}${hours ? 'h' : 'm'} ago';
      case StintLanguage.zh:
        // Where it must break, the number leaves its unit, never "前" its word.
        return '$n ${hours ? '小\u2060时' : '分\u2060钟'}\u2060前';
      case StintLanguage.es:
        return 'Hace $n ${hours ? 'h' : 'min'}';
      case StintLanguage.ar:
        if (n == 1) return hours ? 'قبل ساعة' : 'قبل دقيقة';
        if (n == 2) return hours ? 'قبل ساعتين' : 'قبل دقيقتين';
        final unit = hours
            ? (n <= 10 ? 'ساعات' : 'ساعة')
            : (n <= 10 ? 'دقائق' : 'دقيقة');
        return 'قبل ${number(n)} $unit';
    }
  }

  String eventAction(StudioEvent event, String name) {
    final female = const {'maya', 'noor', 'inez'}.contains(event.person);
    final spent = duration(event.minutes);
    final verb = switch (language) {
      StintLanguage.en => switch (event.kind) {
        ActivityKind.finished => 'finished',
        ActivityKind.started => 'started',
        ActivityKind.commented => 'commented',
        ActivityKind.logged => 'logged $spent',
      },
      StintLanguage.ar => switch (event.kind) {
        ActivityKind.finished => female ? 'أنهت' : 'أنهى',
        ActivityKind.started => female ? 'بدأت' : 'بدأ',
        ActivityKind.commented => female ? 'علّقت' : 'علّق',
        ActivityKind.logged => '${female ? 'سجّلت' : 'سجّل'} $spent',
      },
      StintLanguage.zh => switch (event.kind) {
        ActivityKind.finished => '完成了一个任务',
        ActivityKind.started => '开始了一个任务',
        ActivityKind.commented => '发表了评论',
        ActivityKind.logged => '记录了 $spent',
      },
      StintLanguage.es => switch (event.kind) {
        ActivityKind.finished => 'completó una tarea',
        ActivityKind.started => 'empezó una tarea',
        ActivityKind.commented => 'comentó',
        ActivityKind.logged => 'registró $spent',
      },
    };
    return language == StintLanguage.zh ? '$name$verb' : '$name $verb';
  }

  String get viewTasks =>
      _w('View all tasks', 'عرض كل المهام', '查看所有任务', 'Ver todas las tareas');
  String get byProject =>
      _w('By project', 'حسب المشروع', '按项目', 'Por proyecto');
  String get seeTime =>
      _w('View timesheet', 'عرض سجل الوقت', '查看工时表', 'Ver hoja de horas');
  String get search =>
      _w('Search tasks', 'البحث في المهام', '搜索任务', 'Buscar tareas');

  /// A wide window's buttons that show and hide the sidebar of places.
  String get showSidebar => _w(
    'Show Sidebar',
    'إظهار الشريط الجانبي',
    '显示边栏',
    'Mostrar barra lateral',
  );
  String get hideSidebar => _w(
    'Hide Sidebar',
    'إخفاء الشريط الجانبي',
    '隐藏边栏',
    'Ocultar barra lateral',
  );
  String get filters => _w('Filters', 'تصفية', '筛选', 'Filtros');

  /// [filters] on a key that says how many are on.
  String filtersKey(int count) => _counted(filters, count);

  /// How many filters are on, under Filters where it has gone into a menu.
  String filtersOn(int n) => _w(
    '$n on',
    'عدد المفعّلة: ${number(n)}',
    '已启用 $n 项',
    n == 1 ? '1 activo' : '$n activos',
  );
  String get status => _w('Status', 'الحالة', '状态', 'Estado');
  String get all => _w('All', 'الكل', '全部', 'Todas');
  String get open => _w('Open', 'مفتوحة', '未完成', 'Pendientes');
  String get done => _w('Done', 'مكتملة', '已完成', 'Completada');
  String get project => _w('Project', 'المشروع', '项目', 'Proyecto');
  String get assignee => _w('Assignee', 'المكلّف', '负责人', 'Responsable');

  /// An empty filter of people or labels, which takes them all.
  String get anyone => _w('Anyone', 'أي شخص', '所有人', 'Cualquiera');
  String get anyLabel =>
      _w('Any label', 'أي وسم', '所有标签', 'Cualquier etiqueta');
  String get newTask => _w('New task', 'مهمة جديدة', '新建任务', 'Nueva tarea');

  /// The choice of how Tasks shows on a wide window, and its two ways.
  String get view => _w('View', 'طريقة العرض', '视图', 'Vista');
  String get list => _w('List', 'قائمة', '列表', 'Lista');
  String get table => _w('Table', 'جدول', '表格', 'Tabla');

  /// The estimate's heading in the Tasks table, where minutes read as
  /// hours and minutes.
  String get estimateHeading => _w('Estimate', 'التقدير', '预估时间', 'Estimación');

  /// A pager's name for a screen reader, and its keys.
  String get pages => _w('Pages', 'الصفحات', '分页', 'Páginas');
  String goToPage(int page) => _w(
    'Go to page ${number(page)}',
    'الانتقال إلى الصفحة ${number(page)}',
    '前往第 ${number(page)} 页',
    'Ir a la página ${number(page)}',
  );
  String pageOf(int page, int count) => _w(
    'Page ${number(page)} of ${number(count)}',
    'الصفحة ${number(page)} من ${number(count)}',
    '第 ${number(page)} 页，共 ${number(count)} 页',
    'Página ${number(page)} de ${number(count)}',
  );

  /// A table's box that picks its page's rows.
  String get selectPage => _w(
    'Select every row on this page',
    'تحديد كل صفوف هذه الصفحة',
    '选择此页的所有行',
    'Seleccionar todas las filas de esta página',
  );

  /// A key back to [place], the page a page was opened from.
  String backTo(String place) =>
      _w('Back to $place', 'العودة إلى $place', '返回$place', 'Volver a $place');

  /// A chip's key that takes [name] off a field of several choices.
  String remove(String name) =>
      _w('Remove $name', 'إزالة $name', '移除“$name”', 'Quitar $name');
  String get sort => _w('Sort by', 'ترتيب حسب', '排序方式', 'Ordenar por');
  String get dateError => _w(
    'Enter the day, month and year.',
    'أكمل اليوم والشهر والسنة.',
    '请输入年、月、日。',
    'Escribe el día, el mes y el año.',
  );
  String get calendar =>
      _w('Open calendar', 'فتح التقويم', '打开日历', 'Abrir calendario');
  String get due => _w('Due date', 'تاريخ الاستحقاق', '截止日期', 'Fecha límite');
  String get priority => _w('Priority', 'الأولوية', '优先级', 'Prioridad');
  String get title => _w('Title', 'العنوان', '标题', 'Título');
  String get low => _w('Low', 'منخفضة', '低', 'Baja');
  String get normal => _w('Normal', 'عادية', '中', 'Normal');
  String get high => _w('High', 'عالية', '高', 'Alta');
  String get reset =>
      _w('Clear filters', 'مسح التصفية', '清除筛选', 'Borrar filtros');
  String get apply => _w('Apply', 'تطبيق', '应用', 'Aplicar');
  String get select =>
      _w('Select tasks', 'تحديد المهام', '选择任务', 'Seleccionar tareas');
  String get stopSelecting =>
      _w('Cancel selection', 'إلغاء التحديد', '取消选择', 'Cancelar selección');
  String get selectAll => _w(
    'Select all results',
    'تحديد كل النتائج',
    '选择所有结果',
    'Seleccionar todos los resultados',
  );
  String get actions =>
      _w('Task actions', 'إجراءات المهمة', '任务操作', 'Acciones de la tarea');
  String get complete =>
      _w('Mark done', 'تحديد كمكتملة', '标记为已完成', 'Completar');
  String get reopen => _w('Reopen', 'إعادة فتح', '标记为未完成', 'Reabrir');
  String get move =>
      _w('Move to project', 'نقل إلى مشروع', '移到项目', 'Mover a un proyecto');
  String get delete => _w('Delete', 'حذف', '删除', 'Eliminar');
  String get undo => _w('Undo', 'تراجع', '撤销', 'Deshacer');
  String get deleted =>
      _w('Tasks deleted', 'حُذفت المهام', '任务已删除', 'Tareas eliminadas');
  String get refresh => _w('Refresh', 'تحديث', '刷新', 'Actualizar');
  String get loading => _w(
    'Loading workspace',
    'جارٍ تحميل مساحة العمل',
    '正在加载工作区',
    'Cargando el espacio de trabajo',
  );
  String get loadError => _w(
    'Couldn’t load the workspace',
    'تعذر تحميل مساحة العمل',
    '无法加载工作区',
    'No se pudo cargar el espacio de trabajo',
  );
  String get retry => _w('Retry', 'إعادة المحاولة', '重试', 'Reintentar');
  String get retryHelp => _w(
    'Try again to load the team’s latest work.',
    'حاول مجددًا لعرض أحدث أعمال الفريق.',
    '请重试，加载团队的最新内容。',
    'Inténtalo de nuevo para cargar el trabajo más reciente del equipo.',
  );
  String get noTasks =>
      _w('No tasks here', 'لا توجد مهام هنا', '这里没有任务', 'No hay tareas aquí');
  String get allClear => _w(
    'There are no open tasks coming up.',
    'لا توجد مهام مفتوحة قادمة.',
    '接下来没有要做的任务。',
    'No hay tareas pendientes para los próximos días.',
  );
  String get noMatches => _w(
    'No matching tasks',
    'لا توجد مهام مطابقة',
    '没有匹配的任务',
    'No hay tareas que coincidan',
  );
  String get searchHelp => _w(
    'Try a different search or clear your filters.',
    'غيّر عبارة البحث أو امسح عوامل التصفية.',
    '试试其他搜索词，或清除筛选。',
    'Prueba con otra búsqueda o borra los filtros.',
  );
  String get chooseTask =>
      _w('Choose a task', 'اختر مهمة', '选择一个任务', 'Elige una tarea');
  String get chooseTaskHelp => _w(
    'Open a row to see the details and edit it here.',
    'افتح صفًا لعرض تفاصيل المهمة وتعديلها هنا.',
    '选择一行，即可在此处查看和编辑详情。',
    'Abre una fila para ver y editar los detalles aquí.',
  );
  String get taskDetail => _w('Task details', 'تفاصيل المهمة', '任务详情', 'Tarea');
  String get notes => _w('Notes', 'الملاحظات', '备注', 'Notas');
  String get estimate => _w(
    'Estimate (minutes)',
    'التقدير بالدقائق',
    '预估时间（分钟）',
    'Estimación (minutos)',
  );
  String get labels => _w('Labels', 'الوسوم', '标签', 'Etiquetas');
  String get planning => _w('Planning', 'تخطيط', '规划', 'Planificación');
  String get review => _w('Review', 'مراجعة', '审核', 'Revisión');
  String get fieldwork => _w('Fieldwork', 'عمل ميداني', '实地考察', 'En campo');
  String get reminder => _w('Reminder', 'تذكير', '提醒', 'Recordatorio');
  String get reminderTime =>
      _w('Reminder time', 'وقت التذكير', '提醒时间', 'Hora del recordatorio');
  String get save =>
      _w('Save changes', 'حفظ التغييرات', '保存更改', 'Guardar cambios');
  String get saved =>
      _w('Changes saved', 'حُفظت التغييرات', '更改已保存', 'Cambios guardados');
  String get dirty => _w(
    'Unsaved changes',
    'تغييرات غير محفوظة',
    '有未保存的更改',
    'Cambios sin guardar',
  );
  String get leaveMessage => _w(
    'Save your changes before leaving this task?',
    'هل تريد حفظ التغييرات قبل مغادرة المهمة؟',
    '离开此任务前要保存更改吗？',
    '¿Guardar los cambios antes de salir de esta tarea?',
  );
  String get discard => _w('Discard', 'تجاهل', '放弃', 'Descartar');
  // A dialog of two actions asks only whether to throw the edits away:
  // Save stays on the form.
  String get keepEditing =>
      _w('Keep editing', 'متابعة التعديل', '继续编辑', 'Seguir editando');
  String get discardMessage => _w(
    'Leave this task and discard your changes?',
    'هل تريد مغادرة المهمة وتجاهل تغييراتك؟',
    '要离开此任务并放弃更改吗？',
    '¿Salir de esta tarea y descartar los cambios?',
  );
  String get cancel => _w('Cancel', 'إلغاء', '取消', 'Cancelar');
  String get titleError => _w(
    'Enter a title for this task.',
    'أدخل عنوانًا لهذه المهمة.',
    '请输入任务标题。',
    'Escribe un título para esta tarea.',
  );
  String get estimateError => _w(
    'Choose an estimate between 5 and 480 minutes.',
    'اختر تقديرًا بين ٥ و٤٨٠ دقيقة.',
    '预估时间应在 5 到 480 分钟之间。',
    'Elige una estimación de entre 5 y 480 minutos.',
  );
  String get assigneeError => _w(
    'Choose a teammate from the list.',
    'اختر زميلًا من القائمة.',
    '请从列表中选择一位团队成员。',
    'Elige a alguien del equipo en la lista.',
  );
  String get projectError => _w(
    'Choose a project.',
    'اختر مشروعًا.',
    '请选择一个项目。',
    'Elige un proyecto.',
  );
  String get week => _w('Week', 'الأسبوع', '周', 'Semana');
  String get weekTotal =>
      _w('Week total', 'إجمالي الأسبوع', '周合计', 'Total semanal');

  /// [weekTotal] in one word where the language has a long one: a gauge has
  /// no room for two in large text.
  String get weekTotalShort =>
      _w('Week total', 'إجمالي الأسبوع', '周合计', 'Semana');
  String get logged =>
      _w('Hours logged', 'الساعات المسجّلة', '已记录工时', 'Horas registradas');
  String get entries =>
      _w('Time entries', 'سجل الوقت', '工时记录', 'Registros de horas');
  String get addEntry =>
      _w('Add entry', 'إضافة تسجيل', '添加记录', 'Añadir registro');
  String get date => _w('Date', 'التاريخ', '日期', 'Fecha');
  String get timeOfDay => _w('Time', 'الوقت', '时间', 'Hora');

  /// The timesheet's links that unfold every day, and fold them again.
  String get showAllDays =>
      _w('Show all days', 'عرض كل الأيام', '展开所有日期', 'Mostrar todos los días');
  String get hideAllDays => _w(
    'Hide all days',
    'إخفاء كل الأيام',
    '收起所有日期',
    'Ocultar todos los días',
  );
  String get start => _w('Start time', 'وقت البدء', '开始时间', 'Hora de inicio');
  String get end => _w('End time', 'وقت الانتهاء', '结束时间', 'Hora de fin');
  String get note => _w('Work note', 'ملاحظة العمل', '工作备注', 'Nota de trabajo');
  String get noteHint => _w(
    'What did you work on?',
    'على ماذا عملت؟',
    '你做了哪些工作？',
    '¿En qué trabajaste?',
  );
  String get entryError => _w(
    'End time must be later than start time.',
    'يجب أن يكون وقت الانتهاء بعد وقت البدء.',
    '结束时间必须晚于开始时间。',
    'La hora de fin debe ser posterior a la de inicio.',
  );
  String get noteError => _w(
    'Describe the work you logged.',
    'اكتب وصفًا للعمل المسجّل.',
    '请填写工作内容。',
    'Describe el trabajo que registraste.',
  );
  String get entrySaved =>
      _w('Entry added', 'أُضيف التسجيل', '记录已添加', 'Registro añadido');
  String get noEntries => _w(
    'No time logged this week',
    'لا توجد ساعات مسجّلة هذا الأسبوع',
    '本周没有工时记录',
    'No hay horas registradas esta semana',
  );
  String get previousWeek =>
      _w('Previous week', 'الأسبوع السابق', '上一周', 'Semana anterior');
  String get nextWeek =>
      _w('Next week', 'الأسبوع التالي', '下一周', 'Semana siguiente');
  String get appearance => _w('Theme', 'المظهر', '主题', 'Tema');
  String get system => _w('System', 'النظام', '跟随系统', 'Sistema');
  String get day => _w('Light', 'فاتح', '浅色', 'Claro');
  String get night => _w('Dark', 'داكن', '深色', 'Oscuro');
  String get textSize => _w('Text size', 'حجم النص', '文字大小', 'Tamaño de texto');

  /// A text size as a percentage, in the language's digits and sign.
  String percent(double scale) {
    final n = number((scale * 100).round());
    return _w('$n%', '$n٪', '$n%', '$n\u00a0%');
  }

  /// The language setting's label. [language] is the language itself.
  String get languageLabel => _w('Language', 'اللغة', '语言', 'Idioma');
  String get density => _w('Density', 'الكثافة', '显示密度', 'Densidad');
  String get standard => _w('Standard', 'قياسية', '标准', 'Estándar');
  String get compact => _w('Compact', 'مدمجة', '紧凑', 'Compacta');
  String get about =>
      _w('About Stint', 'حول ستنت', '关于 Stint', 'Acerca de Stint');
  String get aboutDetail => _w(
    'A shared task list and timesheet for Fieldwork Studio.',
    'قائمة مهام وسجل وقت مشترك لفريق استوديو فيلدورك.',
    '菲尔德沃克工作室共用的任务列表和工时表。',
    'Lista de tareas y hoja de horas compartidas de Fieldwork Studio.',
  );
  String get signOut => _w('Sign out', 'تسجيل الخروج', '退出登录', 'Cerrar sesión');
  String get signOutMessage => _w(
    'Sign out of Fieldwork Studio?',
    'هل تريد تسجيل الخروج من استوديو فيلدورك؟',
    '要退出菲尔德沃克工作室吗？',
    '¿Cerrar sesión en Fieldwork Studio?',
  );
  String get signedOut =>
      _w('You’re signed out', 'تم تسجيل الخروج', '你已退出登录', 'Sesión cerrada');
  String get returnToStudio => _w(
    'Return to the studio',
    'العودة إلى الاستوديو',
    '返回工作室',
    'Volver al estudio',
  );
  String get commands => _w('Commands', 'الأوامر', '命令', 'Comandos');
  String get findCommand =>
      _w('Find a command', 'ابحث عن أمر', '查找命令', 'Buscar un comando');
  String get noCommands => _w(
    'No matching commands',
    'لا توجد أوامر مطابقة',
    '没有匹配的命令',
    'No hay comandos que coincidan',
  );
  String get back => _w('Back', 'رجوع', '返回', 'Atrás');
  String get minutes => _w('minutes', 'دقيقة', '分钟', 'minutos');
  String get clear => _w('Clear', 'مسح', '清除', 'Borrar');
  String get account => _w('Account', 'الحساب', '账户', 'Cuenta');
  String get workWeek =>
      _w('Work week', 'أسبوع العمل', '工作周', 'Semana laboral');
  String get selectPerson =>
      _w('Find a teammate', 'ابحث عن زميل', '查找团队成员', 'Buscar en el equipo');
  String get noPeople => _w(
    'No matching teammates',
    'لا يوجد زملاء مطابقون',
    '没有匹配的团队成员',
    'Nadie del equipo coincide',
  );
  String get workspace =>
      _w('Workspace', 'مساحة العمل', '工作区', 'Espacio de trabajo');
  String get preferences =>
      _w('Preferences', 'التفضيلات', '偏好设置', 'Preferencias');

  String place(Place value) =>
      [today, tasks, projects, time, settings][value.index];

  /// [place] where five names share a phone's width in a wide face: Arabic
  /// drops the article, all but today's, which needs it.
  String placeShort(Place value) => arabic
      ? ['اليوم', 'مهام', 'مشاريع', 'وقت', 'ضبط'][value.index]
      : place(value);
  String priorityName(Priority p) => [low, normal, high][p.index];
  String labelName(Label l) => [planning, review, fieldwork][l.index];

  /// A filter's word counts several tasks: Spanish has it in the plural,
  /// where [done] is one task's.
  String statusName(TaskStatus s) =>
      [all, open, _w('Done', 'مكتملة', '已完成', 'Completadas')][s.index];
  String sortName(TaskSort s) => [due, priority, title][s.index];
  String layoutName(TaskLayout l) => [list, table][l.index];
  String appearanceName(Appearance a) => [system, day, night][a.index];

  /// [value] in the language's digits: Arabic-Indic in Arabic, and a decimal
  /// comma in Arabic and Spanish.
  String number(num value) {
    final raw = value.toString();
    return switch (language) {
      StintLanguage.ar =>
        raw
            .replaceAllMapped(
              RegExp(r'[0-9]'),
              (m) => _arabicDigits[int.parse(m[0]!)],
            )
            .replaceAll('.', '٫'),
      StintLanguage.es => raw.replaceAll('.', ','),
      _ => raw,
    };
  }

  /// [value] in the language's digits ([number]), its thousands grouped:
  /// "9,999", Arabic "٩٬٩٩٩". Spanish groups from five digits up, with a
  /// space: "9999", "12 000".
  String grouped(int value) {
    final digits = number(value.abs());
    final mark = switch (language) {
      StintLanguage.ar => '٬',
      StintLanguage.es => digits.length > 4 ? '\u00a0' : '',
      _ => ',',
    };
    final out = StringBuffer(value < 0 ? '-' : '');
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) out.write(mark);
      out.write(digits[i]);
    }
    return out.toString();
  }

  /// Minutes typed in the digits these languages' keyboards give: ASCII,
  /// Arabic-Indic, or full width from a Chinese input method.
  int? parseMinutes(String input) {
    final normalized = input.replaceAllMapped(RegExp('[٠-٩０-９]'), (match) {
      final c = match[0]!;
      final arabicDigit = _arabicDigits.indexOf(c);
      return arabicDigit >= 0 ? '$arabicDigit' : '${c.codeUnitAt(0) - 0xff10}';
    });
    return int.tryParse(normalized);
  }

  String duration(int minutes) {
    final h = minutes ~/ 60;
    final m = minutes % 60;
    final hours = h != 0 || m == 0, mins = m != 0;
    return switch (language) {
      StintLanguage.en => [if (hours) '${h}h', if (mins) '${m}m'].join(' '),
      StintLanguage.ar => [
        if (hours) '${number(h)}\u00a0س',
        if (mins) '${number(m)}\u00a0د',
      ].join(' '),
      // Chinese may break a line between any two characters: a word joiner
      // keeps "小时" and "分钟" whole, so a narrow label breaks between the
      // hours and the minutes, never inside them.
      StintLanguage.zh => [
        if (hours) '$h\u00a0小\u2060时',
        if (mins) '$m\u00a0分\u2060钟',
      ].join(' '),
      StintLanguage.es => [
        if (hours) '$h\u00a0h',
        if (mins) '$m\u00a0min',
      ].join(' '),
    };
  }

  /// [duration] as runs of figures and units, for a figure that sets its
  /// units smaller: "15", "h", " 45", "m".
  List<RawStatValuePart> durationParts(int minutes) => [
    for (final run in RegExp(
      '( ?[0-9٠-٩]+)|[^ 0-9٠-٩]+',
    ).allMatches(duration(minutes)))
      RawStatValuePart(run[0]!, isUnit: run[1] == null),
  ];

  /// Minutes on a part's scale, written as [duration].
  RawChartValueFormat get minutesFormat =>
      RawChartValueFormat.custom((minutes, _, _) => duration(minutes.round()));

  /// Hours on a part's scale, written as [duration].
  RawChartValueFormat get hoursFormat => RawChartValueFormat.custom(
    (hours, _, _) => duration((hours * 60).round()),
  );

  /// [duration] with each part on a line of its own, for a narrow column:
  /// "2h", "30m".
  String durationLines(int minutes) => duration(minutes).replaceAll(' ', '\n');

  /// [minutes] as hours and minutes, h:mm, in the language's digits:
  /// "2:45", Arabic "٢:٤٥". A chart whose full readings ([duration]) don't
  /// fit shows these, its caption naming what they count ([logged]).
  String hours(int minutes) =>
      '${number(minutes ~/ 60)}:${number(minutes % 60).padLeft(2, number(0))}';

  String clock(int minutes) {
    final zero = number(0);
    final hour = number(minutes ~/ 60).padLeft(2, zero);
    final minute = number(minutes % 60).padLeft(2, zero);
    return '$hour:$minute';
  }

  List<String> get weekdayNames => switch (language) {
    StintLanguage.en => const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
    StintLanguage.ar => const [
      'الاثنين',
      'الثلاثاء',
      'الأربعاء',
      'الخميس',
      'الجمعة',
      'السبت',
      'الأحد',
    ],
    StintLanguage.zh => const ['周一', '周二', '周三', '周四', '周五', '周六', '周日'],
    StintLanguage.es => const ['lun', 'mar', 'mié', 'jue', 'vie', 'sáb', 'dom'],
  };
  String weekday(DateTime day) => weekdayNames[day.weekday - 1];
  String weekdayShort(DateTime day) => arabic
      ? const ['ن', 'ث', 'ر', 'خ', 'ج', 'س', 'ح'][day.weekday - 1]
      : weekday(day);
  String weekdayNarrow(DateTime day) => switch (language) {
    // The day alone: every name begins with 周, week.
    StintLanguage.zh => weekday(day)[1],
    _ => weekdayShort(day)[0].toUpperCase(),
  };

  /// The shortest weekday names that stay apart, Monday first, for a chart
  /// too narrow for [weekdayNames]: "Tu" and "Th", "Sa" and "Su".
  List<String> get weekdayLetters => switch (language) {
    StintLanguage.en => const ['M', 'Tu', 'W', 'Th', 'F', 'Sa', 'Su'],
    StintLanguage.ar => weekdayNames,
    StintLanguage.zh => const ['一', '二', '三', '四', '五', '六', '日'],
    StintLanguage.es => const ['Lu', 'Ma', 'Mi', 'Ju', 'Vi', 'Sá', 'Do'],
  };
  List<String> get monthNames => switch (language) {
    StintLanguage.en => const [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ],
    StintLanguage.ar => const [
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
    ],
    StintLanguage.zh => const [
      '1月',
      '2月',
      '3月',
      '4月',
      '5月',
      '6月',
      '7月',
      '8月',
      '9月',
      '10月',
      '11月',
      '12月',
    ],
    StintLanguage.es => const [
      'ene',
      'feb',
      'mar',
      'abr',
      'may',
      'jun',
      'jul',
      'ago',
      'sep',
      'oct',
      'nov',
      'dic',
    ],
  };

  String shortDate(DateTime day) {
    final month = monthNames[day.month - 1];
    // The date's parts hold together: a line never breaks inside it.
    return switch (language) {
      StintLanguage.en => '$month\u00a0${day.day}',
      StintLanguage.ar => '${number(day.day)}\u00a0$month',
      StintLanguage.zh => '${day.month}\u2060月\u2060${day.day}\u2060日',
      StintLanguage.es => '${day.day}\u00a0$month',
    };
  }

  /// A due day with its year: Nov 20, 2026.
  String dueDate(DateTime day) => switch (language) {
    StintLanguage.en => '${shortDate(day)}, ${day.year}',
    StintLanguage.ar => '${shortDate(day)} ${number(day.year)}',
    StintLanguage.zh => '${day.year}\u2060年\u2060${shortDate(day)}',
    StintLanguage.es => '${shortDate(day)} ${day.year}',
  };

  /// The seven-day interval beginning on [start], in the workspace language.
  /// A compact range shares the month only when both endpoints belong to it.
  String weekRange(DateTime start, {bool compact = false}) {
    final end = addDays(start, 6);
    final month = monthNames[end.month - 1];
    if (compact && start.month == end.month) {
      return switch (language) {
        StintLanguage.zh => '${shortDate(start)}–${end.day}\u2060日',
        _ => '${number(start.day)}–${number(end.day)}\u00a0$month',
      };
    }
    return language == StintLanguage.zh
        ? '${shortDate(start)}–${shortDate(end)}'
        : '${shortDate(start)} – ${shortDate(end)}';
  }

  String get dayPart => _w('Day', 'اليوم', '日', 'Día');
  String get monthPart => _w('Month', 'الشهر', '月', 'Mes');
  String get yearPart => _w('Year', 'السنة', '年', 'Año');
  String get increase => _w('Increase', 'زيادة', '增加', 'Aumentar');
  String get decrease => _w('Decrease', 'تقليل', '减少', 'Reducir');

  /// A stepper button's name for [field]: "Increase Estimate", "增加预估时间".
  String adjust(String field, {required bool increase}) => switch (language) {
    StintLanguage.zh => '${increase ? this.increase : decrease}$field',
    // The field's name follows a verb, in small letters.
    StintLanguage.es =>
      '${increase ? this.increase : decrease} '
          '${field[0].toLowerCase()}${field.substring(1)}',
    _ => '${increase ? this.increase : decrease} $field',
  };
  String relativeDay(int offset) {
    final n = offset.abs();
    return switch (language) {
      StintLanguage.en => switch (offset) {
        -1 => 'Yesterday',
        0 => today,
        1 => 'Tomorrow',
        _ => offset < 0 ? '$n days ago' : 'In $n days',
      },
      StintLanguage.ar => switch (offset) {
        -1 => 'أمس',
        0 => today,
        1 => 'غدًا',
        -2 => 'قبل يومين',
        2 => 'بعد يومين',
        _ =>
          '${offset < 0 ? 'قبل' : 'بعد'} ${number(n)} ${n % 100 >= 3 && n % 100 <= 10 ? 'أيام' : 'يومًا'}',
      },
      StintLanguage.zh => switch (offset) {
        -1 => '昨天',
        0 => today,
        1 => '明天',
        -2 => '前天',
        2 => '后天',
        _ => offset < 0 ? '$n 天前' : '$n 天后',
      },
      StintLanguage.es => switch (offset) {
        -1 => 'Ayer',
        0 => today,
        1 => 'Mañana',
        _ => offset < 0 ? 'Hace $n días' : 'En $n días',
      },
    };
  }

  String get timesheet =>
      _w('Timesheet', 'سجل الساعات', '工时表', 'Hoja de horas');
  String get report => _w('Report', 'التقرير', '报表', 'Informe');
  String timeView(TimeView view) => [timesheet, report][view.index];

  /// The setting that says how many hours a week should hold.
  String get weekTarget =>
      _w('Weekly target', 'الهدف الأسبوعي', '每周目标', 'Objetivo semanal');

  /// How far a week's [minutes] stand from its [target].
  String toTarget(int minutes, int target) {
    if (minutes == target) {
      return _w('Target reached', 'بلغت هدفك', '已达成目标', 'Objetivo cumplido');
    }
    final rest = duration((target - minutes).abs());
    return minutes < target
        ? _w(
            '$rest to your target',
            'بقي $rest لبلوغ هدفك',
            '距目标还差 $rest',
            'A $rest de tu objetivo',
          )
        : _w(
            '$rest over your target',
            'تجاوزت هدفك بمقدار $rest',
            '超出目标 $rest',
            '$rest por encima de tu objetivo',
          );
  }

  /// A reading against the whole it counts towards: "15h 45m of 20h".
  String ofTarget(int minutes, int target) {
    final done = duration(minutes), all = duration(target);
    return _w(
      '$done of $all',
      '$done من $all',
      '$done\u00a0/\u00a0$all',
      '$done de\u00a0$all',
    );
  }

  /// A day's heading over its time entries: "Fri, Nov 20".
  String dayHeading(DateTime day) => switch (language) {
    StintLanguage.zh => '${shortDate(day)} ${weekday(day)}',
    StintLanguage.ar => '${weekday(day)}، ${shortDate(day)}',
    _ => '${weekday(day)}, ${shortDate(day)}',
  };

  /// What a week's figure is measured against.
  String get weekBefore => _w(
    'vs the week before',
    'مقارنة بالأسبوع السابق',
    '与前一周相比',
    'frente a la semana anterior',
  );
  String get averageDay =>
      _w('Average day', 'متوسط اليوم', '日均工时', 'Promedio diario');

  /// How many days a span of dates holds: "102 days".
  String spanDays(int days) => _w(
    days == 1 ? '1 day' : '$days days',
    'عدد الأيام: ${number(days)}',
    '$days 天',
    days == 1 ? '1 día' : '$days días',
  );

  /// What an average day is taken over.
  String overDays(int days) => _w(
    days == 1 ? 'over 1 day' : 'over $days days',
    'عدد أيام العمل: ${number(days)}',
    '按 $days 天计算',
    days == 1 ? 'en 1 día' : 'en $days días',
  );
  String get withinEstimate =>
      _w('Within estimate', 'ضمن التقدير', '在预估时间内', 'Dentro de lo estimado');

  /// [part] of [all]: "6 of 10".
  String countOf(int part, int all) => _w(
    '$part of $all',
    '${number(part)} من ${number(all)}',
    '$part/$all',
    '$part de $all',
  );
  String get finishedTasks => _w(
    'finished tasks',
    'من المهام المكتملة',
    '已完成的任务',
    'tareas completadas',
  );
  String get hoursWorked =>
      _w('When you worked', 'أوقات عملك', '工作时间分布', 'Cuándo trabajaste');
  String get estimateAndActual => _w(
    'Estimate and actual time',
    'الوقت المقدّر والفعلي',
    '预估时间与实际用时',
    'Tiempo estimado y real',
  );

  /// How to read the chart of [estimateAndActual].
  String get estimateAndActualHelp => _w(
    'Each mark is a finished task: its estimate across, the time it took up.',
    'كل علامة مهمة مكتملة: التقدير أفقيًا والوقت الفعلي عموديًا.',
    '每个标记代表一个已完成的任务：横轴是预估时间，纵轴是实际用时。',
    'Cada marca es una tarea completada: en horizontal, la estimación; en vertical, el tiempo real.',
  );
  String get noMeasuredTasks => _w(
    'Finish a task you tracked time on to compare it here.',
    'أكمل مهمة سجّلت وقتًا عليها لتقارنها هنا.',
    '完成一个计过时的任务后，即可在此处比较。',
    'Completa una tarea con tiempo registrado para compararla aquí.',
  );

  /// The tab over an open task's fields, beside [comments].
  String get details => _w('Details', 'التفاصيل', '详情', 'Detalles');
  String get comments => _w('Comments', 'التعليقات', '评论', 'Comentarios');

  /// [comments] on a tab that says how many there are.
  String commentsTab(int count) =>
      count == 0 ? comments : _counted(comments, count);

  // A name with a count after it, in Chinese in its own wide brackets.
  String _counted(String name, int count) => language == StintLanguage.zh
      ? '$name（${number(count)}）'
      : '$name (${number(count)})';
  String get writeComment =>
      _w('Write a comment', 'اكتب تعليقًا', '写评论', 'Escribe un comentario');
  String get send => _w('Send', 'إرسال', '发送', 'Enviar');

  /// Who wrote a comment of the reader's own, and that it was read.
  String get you => _w('You', 'أنت', '你', 'Tú');
  String get read => _w('Read', 'تمت القراءة', '已读', 'Leído');
  String get noComments => _w(
    'No comments on this task yet.',
    'لا تعليقات على هذه المهمة بعد.',
    '此任务还没有评论。',
    'Esta tarea aún no tiene comentarios.',
  );

  /// The badge on the Comments tab: how many Maya hasn't read.
  String unreadCount(int count) => _w(
    '${number(count)} unread',
    '${number(count)} غير مقروءة',
    '${number(count)} 条未读',
    '${number(count)} sin leer',
  );

  /// What the Comments tab's badge adds to its name: ", 2 unread".
  String unreadSuffix(int count) => '$listSeparator${unreadCount(count)}';

  /// What the badge counts, for a screen reader: "unread comment".
  String unreadNoun({required bool many}) => many
      ? _w(
          'unread comments',
          'تعليقات غير مقروءة',
          '条未读评论',
          'comentarios sin leer',
        )
      : _w('unread comment', 'تعليق غير مقروء', '条未读评论', 'comentario sin leer');

  /// How many files a task has: "5 files".
  String fileCount(int count) => switch (language) {
    StintLanguage.en => count == 1 ? '1 file' : '${number(count)} files',
    StintLanguage.ar => switch (count) {
      1 => 'ملف واحد',
      2 => 'ملفان',
      _ when count % 100 >= 3 && count % 100 <= 10 => '${number(count)} ملفات',
      _ => '${number(count)} ملفًا',
    },
    StintLanguage.zh => '${number(count)} 个文件',
    StintLanguage.es => count == 1 ? '1 archivo' : '${number(count)} archivos',
  };

  /// The heading over a task's files.
  String get attachments =>
      _w('Attachments', 'المرفقات', '附件', 'Archivos adjuntos');

  /// What a file upload says while a task has none.
  String get noAttachments =>
      _w('No files yet', 'لا ملفات بعد', '还没有文件', 'Aún no hay archivos');

  /// The key that opens the file chooser.
  String get addFiles =>
      _w('Add files', 'إضافة ملفات', '添加文件', 'Añadir archivos');

  /// What a drop zone says where files can be let go on it.
  String get dropFiles => _w(
    'Drop files here, or add them from your device.',
    'أفلت الملفات هنا أو أضفها من جهازك.',
    '将文件拖放到此处，或从设备中添加。',
    'Suelta los archivos aquí o añádelos desde tu dispositivo.',
  );

  /// What it says where they can't: a phone.
  String get attachHelp => _w(
    'Proofs and photos from the site.',
    'نماذج وصور من الموقع.',
    '校样和现场照片。',
    'Pruebas y fotos del lugar.',
  );

  /// A file on its way, and how far it has got.
  String uploading(double sent) => _w(
    'Uploading, ${percent(sent)}',
    'جارٍ الرفع، ${percent(sent)}',
    '正在上传，${percent(sent)}',
    'Subiendo, ${percent(sent)}',
  );
  String get cancelUpload =>
      _w('Cancel upload', 'إلغاء الرفع', '取消上传', 'Cancelar subida');

  /// In place of the picture of a file the app can't show.
  String get noPreview =>
      _w('No preview', 'لا توجد معاينة', '无预览', 'Sin vista previa');

  /// A file's size: "864 KB", "2.4 MB".
  String fileSize(int bytes) {
    final kb = bytes / 1024, mb = kb / 1024;
    final (value, unit) = mb >= 1
        ? (mb < 10 ? (mb * 10).round() / 10 : mb.round(), 'MB')
        : (kb < 1 ? 1 : kb.round(), 'KB');
    // 2 MB, not 2.0.
    final n = number(value == value.roundToDouble() ? value.round() : value);
    return _w(
      '$n $unit',
      '$n ${unit == 'MB' ? 'ميغابايت' : 'كيلوبايت'}',
      '$n $unit',
      '$n $unit',
    );
  }

  /// When something happened: "Yesterday, 17:32"; a date further back.
  /// Too long for a line, it breaks between the day and the time, and nowhere
  /// else; in a longer line it is [stampInLine].
  String stamp(DateTime at, DateTime now) {
    final days = calendarDay(at).difference(calendarDay(now)).inDays;
    final day = (days.abs() > 1 ? shortDate(at) : relativeDay(days)).replaceAll(
      ' ',
      '\u00a0',
    );
    final time = clock(minuteOfDay(at));
    return _w('$day, $time', '$day، $time', '$day $time', '$day, $time');
  }

  /// [stamp] among other words: the day and its time stay together.
  String stampInLine(DateTime at, DateTime now) =>
      stamp(at, now).replaceAll(' ', '\u00a0');

  /// A file's name as a row's title: too long for a line, it breaks before
  /// its ending ('.png') rather than inside it. The mark that lets it is no
  /// letter of the name: a screen reader is given [text].
  String fileTitle(TeamText name) =>
      text(name).replaceFirst(RegExp(r'\.(?=[^.]*$)'), '\u200b.');

  /// Who added a file and when.
  String addedBy(String name, DateTime at, DateTime now) =>
      '$name$dot${stampInLine(at, now)}';

  /// [parts] on one line between dots; where it wraps, it breaks before a
  /// dot rather than after it, so no line ends on one.
  String metaLine(List<String> parts) => parts.join(arabic ? dot : ' ·\u00a0');

  /// The viewer's place among a task's files.
  String fileOf(int index, int count) => _w(
    'File ${number(index)} of ${number(count)}',
    'الملف ${number(index)} من ${number(count)}',
    '第 ${number(index)} 个文件，共 ${number(count)} 个',
    'Archivo ${number(index)} de ${number(count)}',
  );
  String get previousFile =>
      _w('Previous file', 'الملف السابق', '上一个文件', 'Archivo anterior');
  String get nextFile =>
      _w('Next file', 'الملف التالي', '下一个文件', 'Archivo siguiente');
  String get close => _w('Close', 'إغلاق', '关闭', 'Cerrar');
  String get removeFile =>
      _w('Remove file', 'إزالة الملف', '移除文件', 'Quitar archivo');

  /// The notice once a file is off its task, with Undo.
  String fileRemoved(String name) =>
      _w('Removed $name', 'أُزيل $name', '已移除“$name”', 'Se quitó $name');

  /// The facts of a task, under its fields.
  String get createdBy => _w('Created by', 'أنشأها', '创建者', 'Creada por');
  String get created => _w('Created', 'تاريخ الإنشاء', '创建时间', 'Creada');
  String get lastEdited =>
      _w('Last edited', 'آخر تعديل', '上次编辑', 'Última edición');
  String get timeTracked =>
      _w('Time tracked', 'الوقت المسجّل', '累计用时', 'Tiempo registrado');

  /// [timeTracked] on a task with none yet.
  String get noTimeYet => _w('None yet', 'لا شيء بعد', '暂无', 'Nada todavía');

  /// What a screen reader calls the trail above an open task.
  String get breadcrumb =>
      _w('Breadcrumb', 'مسار التنقل', '导航路径', 'Ruta de navegación');

  /// What a screen reader adds to the trail's last step: the page it is on.
  String get currentPage =>
      _w('Current page', 'الصفحة الحالية', '当前页面', 'Página actual');

  /// The heading over a day's comments: "Yesterday", "Today", else its date.
  String commentDay(DateTime at, DateTime now) {
    final days = calendarDay(at).difference(calendarDay(now)).inDays;
    return days.abs() > 1 ? shortDate(at) : relativeDay(days);
  }

  /// A time entry's start, its day and time in one field.
  String get starts => _w('Starts', 'يبدأ', '开始', 'Empieza');
  String get ends => _w('Ends', 'ينتهي', '结束', 'Termina');
  String get startError => _w(
    'Enter the day and the time the work started.',
    'أدخل يوم بدء العمل ووقته.',
    '请输入开始工作的日期和时间。',
    'Escribe el día y la hora en que empezó el trabajo.',
  );

  /// The control that holds a toolbar's commands that don't fit.
  String get more => _w('More', 'المزيد', '更多', 'Más');
  String get takeTour =>
      _w('Take the tour', 'بدء الجولة', '开始导览', 'Hacer el recorrido');

  /// The tour's steps over Today, a title and a line each: the timer, the
  /// day's plan, the week and the commands key.
  List<(String, String)> get tour => [
    (
      _w('Track your time', 'سجّل وقتك', '记录工时', 'Registra tu tiempo'),
      _w(
        'Stop the timer or switch task here. Each session goes to your timesheet.',
        'أوقف المؤقّت أو بدّل المهمة من هنا. تُضاف كل جلسة إلى سجل ساعاتك.',
        '在这里停止计时或切换任务。每次计时都会记入你的工时表。',
        'Detén el cronómetro o cambia de tarea aquí. Cada sesión pasa a tu hoja de horas.',
      ),
    ),
    (
      todaysPlan,
      _w(
        'Check a task off when it’s done. Open it from Tasks to edit it or read its comments.',
        'ضع علامة على المهمة عند إكمالها. افتحها من «المهام» لتعديلها أو قراءة تعليقاتها.',
        '任务完成后，勾选即可。在“任务”中打开它，可编辑任务或查看评论。',
        'Marca una tarea como completada cuando la termines. Ábrela desde Tareas para editarla o leer sus comentarios.',
      ),
    ),
    (
      _w('Your week', 'أسبوعك', '你的一周', 'Tu semana'),
      _w(
        'Open tasks and logged hours so far. Press one to see what’s behind it.',
        'المهام المفتوحة والساعات المسجّلة حتى الآن. اضغط على أي منهما لعرض التفاصيل.',
        '这里是目前未完成的任务和已记录的工时。点按任意一项，可查看详情。',
        'Tareas pendientes y horas registradas hasta ahora. Pulsa una de las cifras para ver los detalles.',
      ),
    ),
    (
      _w('Go anywhere', 'انتقل إلى أي مكان', '快速跳转', 'Ve a donde quieras'),
      _w(
        'This key lists every place and command. The tour is there too, should you want it again.',
        'يعرض هذا الزر كل الأماكن والأوامر، ومنها هذه الجولة إن أردتها مجددًا.',
        '这个按钮列出所有页面和命令。想再看一遍导览，也可以从这里开始。',
        'Este botón muestra todas las secciones y todos los comandos. El recorrido también está ahí, por si quieres repetirlo.',
      ),
    ),
  ];

  /// A third density some looks offer between standard and compact.
  String get comfortable => _w('Comfortable', 'مريحة', '宽松', 'Cómoda');

  /// The signed-in teammate's initials, as an avatar shows them.
  String get mayaInitials => _w('MR', 'مر', '玛', 'MR');

  /// [name] as an avatar takes it: in Chinese its first character, as two do
  /// not stand in the disc; else the whole name, whose first letters it takes.
  String avatarName(String name) => language == StintLanguage.zh
      ? String.fromCharCode(name.runes.first)
      : name;

  /// What joins the items of a short list: "Planning, Review".
  String get listSeparator => _w(', ', '، ', '、', ', ');

  /// A menu bar's first menu.
  String get file => _w('File', 'ملف', '文件', 'Archivo');

  /// A skip link's words, the first stop of the keyboard.
  String get skipToContent => _w(
    'Skip to main content',
    'انتقل إلى المحتوى',
    '跳到主要内容',
    'Ir al contenido principal',
  );

  /// The heading of a form's error summary.
  String get thereIsAProblem =>
      _w('There is a problem', 'توجد مشكلة', '填写有误', 'Hay un problema');

  /// A search field's hint that finds a task by its title or ID.
  String get titleOrId =>
      _w('Title or ID', 'العنوان أو الرقم', '标题或 ID', 'Título o ID');

  /// Help under the switch-task search while a timer runs on [title].
  String timeSavedBeforeSwitch(String title) => _w(
    'Your time on $title is saved before you switch.',
    'يُحفظ وقتك على «$title» قبل التبديل.',
    '切换前会保存你在“$title”上的用时。',
    'Tu tiempo en “$title” se guarda antes de cambiar.',
  );

  /// How many rows a table holds.
  String rowCount(int n) => _w(
    n == 1 ? '1 row' : '$n rows',
    'عدد الصفوف: ${number(n)}',
    '$n 行',
    n == 1 ? '1 fila' : '$n filas',
  );

  String selected(int n) => _w(
    '$n selected',
    'عدد المحدد: ${number(n)}',
    '已选择 $n 项',
    n == 1 ? '1 seleccionada' : '$n seleccionadas',
  );
  String totalTasks(int n) => _w(
    n == 1 ? '1 task' : '$n tasks',
    'عدد المهام: ${number(n)}',
    '$n 个任务',
    n == 1 ? '1 tarea' : '$n tareas',
  );

  /// The place of the studio's projects and the people on them.
  String get projects => _w('Projects', 'المشاريع', '项目', 'Proyectos');

  /// The view of the people on the projects.
  String get team => _w('Team', 'الفريق', '团队', 'Equipo');

  /// Whom the projects are for, as a screen reader calls their list.
  String get clients => _w('Clients', 'العملاء', '客户', 'Clientes');

  /// What a list of the projects, by client, is called.
  String get projectsByClient => _w(
    'Projects by client',
    'المشاريع حسب العميل',
    '按客户查看项目',
    'Proyectos por cliente',
  );
  String get delivered => _w('Delivered', 'تم التسليم', '已交付', 'Entregado');
  String stageName(ProjectStage stage) =>
      [planning, fieldwork, review, delivered][stage.index];

  /// What a project's steps are called.
  String get stage => _w('Stage', 'المرحلة', '阶段', 'Etapa');

  /// The key that moves a project on to its [next] stage.
  String moveTo(ProjectStage next) => next == ProjectStage.delivered
      ? _w(
          'Mark as delivered',
          'تحديد كمُسلَّم',
          '标记为已交付',
          'Marcar como entregado',
        )
      : _w(
          'Move to ${stageName(next)}',
          'الانتقال إلى «${stageName(next)}»',
          '进入“${stageName(next)}”阶段',
          'Pasar a ${stageName(next)}',
        );

  /// A project's place among its stages, as a screen reader hears it.
  String stageOf(ProjectStage current) => _w(
    'Stage ${current.index + 1} of 4, ${stageName(current)}',
    'المرحلة ${number(current.index + 1)} من ${number(4)}، ${stageName(current)}',
    '第 ${current.index + 1} 阶段，共 4 个阶段，${stageName(current)}',
    'Etapa ${current.index + 1} de 4, ${stageName(current)}',
  );
  String get budget => _w('Budget', 'الميزانية', '预算', 'Presupuesto');

  /// The unit after a budget's figure.
  String get hoursUnit => _w('h', 'ساعة', '小时', 'h');

  /// What a budget field holds, as a screen reader hears its unit.
  String get budgetInHours => _w(
    'Budget in hours',
    'الميزانية بالساعات',
    '预算（小时）',
    'Presupuesto en horas',
  );

  /// A budget field's error: the whole hours it takes, from 1 to 9,999, in
  /// the language's digits.
  String get budgetError {
    final least = number(1), most = grouped(9999);
    return _w(
      'Enter whole hours, from $least to $most.',
      'أدخل ساعات كاملة، من $least إلى $most.',
      '请输入 $least 到 $most 之间的整数。',
      'Escribe horas enteras, de $least a $most.',
    );
  }

  /// [minutes] in whole hours, as a budget counts them: "118h".
  String wholeHours(int minutes) => duration((minutes / 60).round() * 60);

  /// Hours on a project's chart, in whole hours: "118h".
  RawChartValueFormat get wholeHoursFormat => RawChartValueFormat.custom(
    (hours, _, _) => wholeHours((hours * 60).round()),
  );

  /// What a meter of a project's hours measures.
  String get hoursUsed =>
      _w('Hours used', 'الساعات المستخدمة', '已用工时', 'Horas usadas');

  /// The hours used of a budget: "118h of 160h", or once past it, "86h of
  /// 80h, 6h over".
  String usedOfBudget(int used, int budget) {
    final u = wholeHours(used), b = wholeHours(budget);
    // Chinese and Spanish give the unit once, after the budget.
    final n = grouped((used / 60).round());
    if (used <= budget) {
      return _w(
        '$u of $b',
        '$u من $b',
        '$n\u00a0/\u00a0$b',
        '$n\u00a0de\u00a0$b',
      );
    }
    final over = wholeHours(used - budget);
    return _w(
      '$u of $b, $over over',
      '$u من $b، بزيادة $over',
      '$n\u00a0/\u00a0$b，超\u2060出\u00a0$over',
      '$n\u00a0de\u00a0$b, $over\u00a0de\u00a0más',
    );
  }

  /// A project's first and last days.
  String get dates => _w('Dates', 'التواريخ', '起止日期', 'Fechas');

  /// The first day of a span, where its two ends are set one at a time.
  String get startDate =>
      _w('Start date', 'تاريخ البدء', '开始日期', 'Fecha de inicio');

  /// The last day of a span, where its two ends are set one at a time.
  String get endDate =>
      _w('End date', 'تاريخ الانتهاء', '结束日期', 'Fecha de fin');

  /// A project's dates in words: "Sep 7 – Dec 18, 2026".
  String dateRange(DateTime start, DateTime end) =>
      '${start.year == end.year ? shortDate(start) : dueDate(start)}\u2009–\u2009${dueDate(end)}';

  /// The chart of a project's hours, week by week.
  String get hoursToDate =>
      _w('Hours to date', 'الساعات حتى الآن', '累计工时', 'Horas acumuladas');

  /// The series of a project's hours on its chart.
  String get hoursSeries => _w('Hours', 'الساعات', '工时', 'Horas');

  /// What a project's chart says in a sentence, for a screen reader.
  String hoursChartSummary(int used, int budget, int weeks) => _w(
    '${wholeHours(used)} in ${weeks == 1 ? '1 week' : '$weeks weeks'}, against a budget of ${wholeHours(budget)}',
    '${wholeHours(used)} خلال ${number(weeks)} أسابيع، مقابل ميزانية ${wholeHours(budget)}',
    '$weeks 周内共 ${wholeHours(used)}，预算为 ${wholeHours(budget)}',
    '${wholeHours(used)} en ${weeks == 1 ? '1 semana' : '$weeks semanas'}, con un presupuesto de ${wholeHours(budget)}',
  );

  /// A week on a project's chart, by its Monday.
  String weekOf(DateTime monday) => shortDate(monday);

  /// The open tasks of a project.
  String openTaskCount(int n) => _w(
    n == 0
        ? 'No open tasks'
        : n == 1
        ? '1 open task'
        : '$n open tasks',
    n == 0 ? 'لا مهام مفتوحة' : 'المهام المفتوحة: ${number(n)}',
    n == 0 ? '没有未完成的任务' : '$n 个未完成的任务',
    n == 0
        ? 'Sin tareas pendientes'
        : n == 1
        ? '1 tarea pendiente'
        : '$n tareas pendientes',
  );

  /// The key that shows a project's tasks in Tasks.
  String get showTasks => _w('Show tasks', 'عرض المهام', '查看任务', 'Ver tareas');

  /// What a wide window's empty project pane asks for.
  String get chooseProject =>
      _w('Choose a project', 'اختر مشروعًا', '选择一个项目', 'Elige un proyecto');
  String get chooseProjectHelp => _w(
    'Its stage, budget and hours show here.',
    'تظهر هنا مرحلته وميزانيته وساعاته.',
    '此处会显示项目的阶段、预算和工时。',
    'Aquí se muestran su etapa, su presupuesto y sus horas.',
  );

  /// The project's lead, beside their name.
  String get lead => _w('Lead', 'المسؤول', '项目主管', 'Líder');

  /// What a teammate is working on now.
  String nowOn(String title) =>
      _w('Now: $title', 'الآن: $title', '正在进行：$title', 'Ahora: $title');

  /// A teammate with no timer running.
  String get noTimerRunning =>
      _w('No timer running', 'لا مؤقّت يعمل', '未在计时', 'Sin cronómetro activo');

  /// A teammate's hours this week: "25h 30m this week".
  String weekHours(int minutes) => _w(
    '${duration(minutes)} this week',
    '${duration(minutes)} هذا الأسبوع',
    '本周 ${duration(minutes)}',
    '${duration(minutes)} esta semana',
  );

  /// The people on a project, as a screen reader hears its avatars.
  String peopleOn(List<String> names) => _w(
    'People on it: ${names.join(listSeparator)}',
    'العاملون عليه: ${names.join(listSeparator)}',
    '参与人员：${names.join(listSeparator)}',
    'Participantes: ${names.join(listSeparator)}',
  );

  /// The projects a teammate is on.
  String onProjects(List<String> names) => _w(
    'On ${names.join(listSeparator)}',
    'يعمل على ${names.join(listSeparator)}',
    '参与项目：${names.join(listSeparator)}',
    'En ${names.join(listSeparator)}',
  );
}
