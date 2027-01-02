import 'package:ui_core/ui_core.dart' show RawWorkState;

import 'crew.dart' show CardKind, Rule, Stage;
import 'assistant_words.dart';
import 'models.dart';
import 'words.dart';

/// [say] in each of Stint's languages. What an agent writes is kept this way,
/// so that a talk follows the reader from one language to the next.
TeamText inEveryLanguage(String Function(StintWords w) say) => (
  say(const StintWords(StintLanguage.en)),
  say(const StintWords(StintLanguage.ar)),
  say(const StintWords(StintLanguage.zh)),
  say(const StintWords(StintLanguage.es)),
);

/// The words of the crew: its people and agents, their talks, what waits for
/// an answer, and a task's stages.
extension CrewWords on StintWords {
  String _w(String en, String ar, String zh, String es) =>
      (en, ar, zh, es).inLanguage(language);

  /// [name] inside a Chinese sentence: a Latin one stands apart from it.
  String _zh(String name, {bool first = false, bool last = false}) => [
    if (!first && name.startsWith(_latin)) ' ',
    name,
    if (!last && name.substring(name.length - 1).startsWith(_latin)) ' ',
  ].join();
  static final _latin = RegExp('[A-Za-z]');

  /// [n] of something in Arabic, whose noun changes with the number.
  String _counted(int n, String one, String two, String few, String many) =>
      switch (n) {
        1 => one,
        2 => two,
        _ when n % 100 >= 3 && n % 100 <= 10 => '${number(n)} $few',
        _ => '${number(n)} $many',
      };

  // Who is there.
  String get people => _w('People', 'الأشخاص', '成员', 'Personas');
  String get agentsTitle => _w('Agents', 'الوكلاء', '助手', 'Agentes');
  String get agentsAndPeople => _w(
    'Agents and people',
    'الوكلاء والأشخاص',
    '助手和成员',
    'Agentes y personas',
  );
  String get everybody => _w('Everybody', 'الجميع', '所有人', 'Todos');
  String peopleCount(int n) => _w(
    '$n people',
    _counted(n, 'شخص واحد', 'شخصان', 'أشخاص', 'شخصًا'),
    '$n 人',
    '$n personas',
  );

  /// What an agent is at.
  String agentState(RawWorkState state) => switch (state) {
    RawWorkState.working => _w('Working', 'يعمل الآن', '工作中', 'Trabajando'),
    RawWorkState.needsYou => _w(
      'Has a question',
      'لديه سؤال',
      '有问题要问',
      'Tiene una pregunta',
    ),
    RawWorkState.paused => _w('Paused', 'متوقّف مؤقتًا', '已暂停', 'En pausa'),
    _ => _w('Free', 'متاح', '空闲', 'Libre'),
  };
  String hasAQuestion(String agent) => _w(
    '$agent has a question',
    'لدى $agent سؤال',
    '$agent 有个问题',
    '$agent tiene una pregunta',
  );
  String isOnIt(String agent) => _w(
    '$agent is on it',
    'يعمل $agent عليها',
    '$agent 正在处理',
    '$agent está en ello',
  );

  /// A task's stages, as the board's columns and a phone's tabs name them.
  String taskStage(Stage stage) => switch (stage) {
    Stage.todo => _w('To do', 'للتنفيذ', '待办', 'Por hacer'),
    Stage.working => _w('In work', 'قيد العمل', '进行中', 'En curso'),
    Stage.needsYou => needsYou,
    Stage.done => _w('Done', 'مكتملة', '已完成', 'Hechas'),
  };

  // What waits for an answer.
  String get nothingNeedsYou => _w(
    'Nothing needs you right now',
    'لا شيء بانتظار ردّك الآن',
    '现在没有要你答复的事',
    'Ahora no hay nada pendiente de ti',
  );
  String get atWorkNow =>
      _w('At work now', 'قيد العمل الآن', '正在工作', 'Trabajando ahora');
  String questionCount(int n) => _w(
    n == 1 ? '1 question' : '$n questions',
    _counted(n, 'سؤال واحد', 'سؤالان', 'أسئلة', 'سؤالًا'),
    '$n 个问题',
    n == 1 ? '1 pregunta' : '$n preguntas',
  );
  String waitingForYou(int n) => _w(
    '$n waiting for you',
    'بانتظار ردّك: ${number(n)}',
    '$n 项等你答复',
    n == 1 ? '1 pendiente de ti' : '$n pendientes de ti',
  );

  /// How many are on a project: the people, then the agents.
  String teamCount(int people, int agents) => [
    if (people > 0)
      _w(
        people == 1 ? '1 person' : '$people people',
        _counted(people, 'شخص واحد', 'شخصان', 'أشخاص', 'شخصًا'),
        '$people 人',
        people == 1 ? '1 persona' : '$people personas',
      ),
    if (agents > 0)
      _w(
        agents == 1 ? '1 agent' : '$agents agents',
        _counted(agents, 'وكيل واحد', 'وكيلان', 'وكلاء', 'وكيلًا'),
        '$agents 个助手',
        agents == 1 ? '1 agente' : '$agents agentes',
      ),
  ].join(listSeparator);
  String get openTheTalk =>
      _w('Open the talk', 'فتح المحادثة', '打开对话', 'Abrir la conversación');
  String openTheTalkIn(String title) => _w(
    'Open the talk in $title',
    'فتح المحادثة في $title',
    '打开“$title”的对话',
    'Abrir la conversación de $title',
  );

  /// The question a card asks, on Today.
  String questionOn(CardKind card) => switch (card) {
    CardKind.names => _w(
      'Keep three new plant names?',
      'اعتماد ثلاثة أسماء جديدة للنباتات؟',
      '保留三个新的植物名称？',
      '¿Conservar tres nombres nuevos de plantas?',
    ),
    CardKind.print => _w(
      'Send the guide to the printer?',
      'إرسال الدليل إلى المطبعة؟',
      '把图鉴发给印刷厂？',
      '¿Enviar la guía a la imprenta?',
    ),
    CardKind.intro => _w(
      'Keep the shorter introduction?',
      'اعتماد المقدمة الأقصر؟',
      '用更短的引言？',
      '¿Conservar la introducción corta?',
    ),
    CardKind.brief => _w(
      'Keep the shorter brief?',
      'اعتماد النبذة الأقصر؟',
      '用更短的简介？',
      '¿Conservar la descripción corta?',
    ),
    CardKind.plan => _w(
      'Add these tasks?',
      'إضافة هذه المهام؟',
      '添加这些任务？',
      '¿Añadir estas tareas?',
    ),
    CardKind.entries => _w(
      'Two entries without a project',
      'تسجيلان بلا مشروع',
      '两条记录没有项目',
      'Dos registros sin proyecto',
    ),
    CardKind.reminder => _w(
      'Send this reminder?',
      'إرسال هذا التذكير؟',
      '发送这条提醒？',
      '¿Enviar este recordatorio?',
    ),
    CardKind.plates || CardKind.hours || CardKind.week => haveALook,
  };
  String get haveALook =>
      _w('Have a look?', 'نظرة سريعة؟', '看一下？', '¿Le echas un vistazo?');

  // The cards.
  String get putBack => _w('Put back', 'استرجاع', '改回去', 'Restaurar');
  String get newNamesStay => _w(
    'The new names stay',
    'اعتُمدت الأسماء الجديدة',
    '已保留新名称',
    'Se quedan los nombres nuevos',
  );
  String get oldNamesBack => _w(
    'The old names are back',
    'عادت الأسماء القديمة',
    '已改回旧名称',
    'Vuelven los nombres antiguos',
  );
  String get cover => _w('Cover', 'الغلاف', '封面', 'Cubierta');
  String plate(int n) =>
      _w('Plate $n', 'اللوحة ${number(n)}', '图版 $n', 'Lámina $n');
  String get inkAndWash =>
      _w('ink and wash', 'حبر مخفّف', '钢笔淡彩', 'tinta y aguada');
  String get pagesAndMap => _w(
    '24 pages and the map',
    '٢٤ صفحة والخريطة',
    '24 页和地图',
    '24 páginas y el mapa',
  );
  String plateApproved({required bool approved}) => approved
      ? _w(
          'Plate 9 is approved',
          'اعتُمدت اللوحة ٩',
          '图版 9 已批准',
          'La lámina 9 está aprobada',
        )
      : _w(
          'Plate 9 isn’t approved yet',
          'لم تُعتمد اللوحة ٩ بعد',
          '图版 9 还没批准',
          'La lámina 9 aún no está aprobada',
        );
  String get sendNow => _w('Send now', 'إرسال الآن', '现在发送', 'Enviar ya');
  String get askTrustFirst => _w(
    'Ask the Trust first',
    'سؤال الصندوق أولًا',
    '先问基金会',
    'Preguntar antes a la Fundación',
  );
  String get goesToThePrinter => _w(
    '24 pages and the map go to Millrace Press. You can’t take this back.',
    'تذهب ٢٤ صفحة والخريطة إلى مطبعة ميلريس. لا يمكن التراجع عن ذلك.',
    '24 页和地图会发给米尔雷斯印刷厂，发出后无法撤回。',
    '24 páginas y el mapa van a Imprenta Millrace. No se puede deshacer.',
  );
  String get slideToSend =>
      _w('Slide to send', 'اسحب للإرسال', '滑动发送', 'Desliza para enviar');
  String get sending => _w('Sending', 'جارٍ الإرسال', '正在发送', 'Enviando');
  String get sent => _w('Sent', 'تم الإرسال', '已发送', 'Enviado');
  String get notYet => _w('Not yet', 'ليس بعد', '先不发', 'Todavía no');
  String get askedTheTrust => _w(
    'Asked the Trust. I come back when they answer.',
    'سألت الصندوق، وأعود إليك حين يصل الرد.',
    '已经问了基金会，有答复就告诉你。',
    'He preguntado a la Fundación. Te aviso cuando respondan.',
  );
  String get sentToThePrinter => _w(
    'Sent to Millrace Press. They confirm by noon.',
    'أُرسل إلى مطبعة ميلريس. يصل التأكيد قبل الظهر.',
    '已发给米尔雷斯印刷厂，中午前会收到确认。',
    'Enviado a Imprenta Millrace. Confirman antes del mediodía.',
  );
  String get introductionTitle =>
      _w('Introduction', 'المقدمة', '引言', 'Introducción');
  String wordsNow(int before, int after) => _w(
    '$before words, now $after',
    'عدد الكلمات ${number(after)} بدلًا من ${number(before)}',
    '原 $before 字，现 $after 字',
    '$before palabras, ahora $after',
  );
  String get shortTextStays => _w(
    'The short text stays',
    'اعتُمد النص القصير',
    '已保留短的版本',
    'Se queda el texto corto',
  );
  String get oldTextBack => _w(
    'The old text is back',
    'عاد النص القديم',
    '已改回原文',
    'Vuelve el texto anterior',
  );
  String get leaveIt =>
      _w('Leave it', 'تركها كما هي', '不改', 'Dejarla como está');
  String get shortBriefStays => _w(
    'The project has the short brief',
    'أصبحت للمشروع النبذة القصيرة',
    '项目已换成短的简介',
    'El proyecto tiene la descripción corta',
  );
  String ofBudget(int budget) => _w(
    'of ${wholeHours(budget)}',
    'من ${wholeHours(budget)}',
    '共 ${wholeHours(budget)}',
    'de ${wholeHours(budget)}',
  );

  /// How much of a budget is left, or how far it is past it.
  String budgetLeft(int left) {
    final hours = wholeHours(left.abs());
    return left >= 0
        ? _w('$hours left', 'بقي $hours', '还剩 $hours', 'Quedan $hours')
        : _w('$hours over', 'بزيادة $hours', '超出 $hours', '$hours de más');
  }

  /// The entries of a day before the one that runs.
  String get earlierToday =>
      _w('Earlier today', 'في وقت سابق اليوم', '今天早些时候', 'Hoy, antes');

  /// The part of a budget nobody has used.
  String get leftOver => _w('Left', 'المتبقي', '剩余', 'Restante');
  String get thisWeekSoFar => _w(
    'this week so far',
    'هذا الأسبوع حتى الآن',
    '本周至今',
    'esta semana hasta ahora',
  );
  String addTasks(int n) => _w(
    'Add $n tasks',
    'إضافة ${_counted(n, 'مهمة', 'مهمتين', 'مهام', 'مهمة')}',
    '添加 $n 个任务',
    'Añadir $n tareas',
  );
  String tasksAdded(int n) => _w(
    '$n tasks added',
    'أُضيفت ${_counted(n, 'مهمة', 'مهمتان', 'مهام', 'مهمة')}',
    '已添加 $n 个任务',
    '$n tareas añadidas',
  );
  String fromUntil(int start, int end) {
    final a = shortClock(start), b = shortClock(end);
    return _w('$a to $b', 'من $a إلى $b', '$a–$b', 'De $a a $b');
  }

  String projectOf(String entry) => _w(
    'Project of “$entry”',
    'مشروع «$entry»',
    '“$entry”的项目',
    'Proyecto de «$entry»',
  );
  String get saveBoth =>
      _w('Save both', 'حفظ التسجيلين', '保存两条', 'Guardar los dos');
  String get bothSaved => _w(
    'Both are in your timesheet',
    'أصبح التسجيلان في سجل ساعاتك',
    '两条都已记入工时表',
    'Los dos están en tu hoja de horas',
  );
  String get toSam => _w('To Sam', 'إلى سام', '发给萨姆', 'Para Sam');
  String get dontSend => _w('Don’t send', 'عدم الإرسال', '不发送', 'No enviar');
  String get notSent => _w('Not sent', 'لم يُرسل', '未发送', 'No enviado');
  String get reminderSent => _w(
    'Sent. It stands under the task, too.',
    'أُرسل، وهو ظاهر تحت المهمة أيضًا.',
    '已发送，在任务下面也能看到。',
    'Enviado. También está en la tarea.',
  );

  // Talks.
  String get talk => _w('Talk', 'المحادثة', '对话', 'Charla');
  String get chat => _w('Chat', 'المحادثة', '对话', 'Chat');
  String get aboutIt => _w('About', 'حول', '概况', 'Info');
  String get files => _w('Files', 'الملفات', '文件', 'Archivos');
  String messageTo(String title) => _w(
    'Message $title',
    'رسالة إلى $title',
    '发消息给${_zh(title, last: true)}',
    'Mensaje para $title',
  );
  String get writeAMessage =>
      _w('Write a message', 'اكتب رسالة', '写消息', 'Escribe un mensaje');
  String get writeInRoom => _w(
    'Write a message, or type @ to ask an agent',
    'اكتب رسالة، أو اكتب @ لسؤال وكيل',
    '写消息，输入 @ 可以问助手',
    'Escribe un mensaje, o @ para preguntar a un agente',
  );

  /// [writeInRoom] on a phone.
  String get writeInRoomShort => _w(
    'Message, or @ an agent',
    'رسالة، أو @ لوكيل',
    '写消息，或 @ 助手',
    'Mensaje, o @ un agente',
  );
  String get roomIsEmpty => _w(
    'Nobody has written here yet.',
    'لم يكتب أحد هنا بعد.',
    '这里还没有人发言。',
    'Aquí aún no ha escrito nadie.',
  );
  String get chatIsEmpty => _w(
    'Say hello, or ask something.',
    'ألقِ التحية أو اسأل عن شيء.',
    '打个招呼，或者问点什么。',
    'Saluda o pregunta algo.',
  );

  /// Who said something, before the words: "Sam: I will".
  String said(String who, String text) =>
      language == StintLanguage.zh ? '$who：$text' : '$who: $text';

  /// How an agent is asked for [wish] in a talk of several.
  String askAgent(String agent, String wish) => switch (language) {
    StintLanguage.ar => '@$agent، $wish',
    StintLanguage.zh => '@$agent $wish',
    _ => '@$agent, ${_small(wish)}',
  };

  /// [text] as it stands inside a sentence.
  String _small(String text) => '${text[0].toLowerCase()}${text.substring(1)}';

  String get tryAgain => _w('Try again', 'إعادة المحاولة', '重试', 'Reintentar');
  String get atWork => _w('Working', 'يعمل الآن', '正在处理', 'Trabajando');
  String workedFor(int seconds) {
    final minutes = (seconds / 60).round();
    final length = seconds < 60
        ? _w('$seconds s', '${number(seconds)} ث', '$seconds 秒', '$seconds s')
        : language == StintLanguage.en
        ? '$minutes min'
        : duration(minutes);
    return _w(
      'Worked for $length',
      'استغرق العمل $length',
      '用时 $length',
      'Ha trabajado $length',
    );
  }

  /// How long a voice message is: "0:07".
  String playLength(Duration length) =>
      '${number(length.inMinutes)}:'
      '${number(length.inSeconds % 60).padLeft(2, number(0))}';
  String get noChats =>
      _w('No chats yet', 'لا محادثات بعد', '还没有对话', 'Aún no hay chats');
  String get noChatsHelp => _w(
    'Write to an agent or a teammate.',
    'اكتب إلى وكيل أو زميل.',
    '给助手或同事写点什么。',
    'Escribe a un agente o a alguien del equipo.',
  );
  String get deleteChat =>
      _w('Delete chat', 'حذف المحادثة', '删除对话', 'Eliminar chat');
  String chatDeleted(String title) => _w(
    'Chat with $title deleted',
    'حُذفت المحادثة مع $title',
    '已删除和${_zh(title)}的对话',
    'Chat con $title eliminado',
  );
  String pauseAgent(String agent) =>
      _w('Pause $agent', 'إيقاف $agent مؤقتًا', '暂停 $agent', 'Pausar $agent');
  String letWork(String agent) => _w(
    'Let $agent work',
    'متابعة عمل $agent',
    '让 $agent 继续工作',
    'Dejar que $agent trabaje',
  );
  String get inThisChat =>
      _w('In this chat', 'في هذه المحادثة', '对话成员', 'En este chat');
  String get to => _w('To', 'إلى', '发给', 'Para');
  String get toHint => _w(
    'An agent, a teammate or several',
    'وكيل أو زميل أو أكثر',
    '助手、同事，或几个人',
    'Un agente, alguien del equipo o varios',
  );
  String get toMissing => _w(
    'Choose whom it is for',
    'اختر لمن الرسالة',
    '请选择发给谁',
    'Elige para quién es',
  );

  // An agent.
  String mayDo(String agent) => _w(
    'What $agent may do',
    'ما يُسمح لـ $agent بفعله',
    '$agent 可以做什么',
    'Qué puede hacer $agent',
  );
  String rule(Rule rule) => switch (rule) {
    Rule.always => _w('Always', 'دائمًا', '总是可以', 'Siempre'),
    Rule.ask => _w('Ask me first', 'بعد سؤالي', '先问我', 'Preguntarme antes'),
    Rule.never => _w('Never', 'أبدًا', '从不', 'Nunca'),
  };
  String get startsByItself => _w(
    'Starts by itself',
    'يبدأ من تلقاء نفسه',
    '自动进行',
    'Empieza por su cuenta',
  );
  String get thisWeek => _w('This week', 'هذا الأسبوع', '本周', 'Esta semana');
  String get doneLately =>
      _w('Done lately', 'أُنجز مؤخرًا', '最近完成', 'Hecho hace poco');
  String get work => _w('Work', 'العمل', '工作', 'Trabajo');
  String get now => _w('Now', 'الآن', '现在', 'Ahora');

  // Something new, and the search.
  String get searchOrAsk =>
      _w('Search or ask', 'ابحث أو اسأل', '搜索或提问', 'Busca o pregunta');
  String get startNew => _w('New', 'جديد', '新建', 'Nuevo');
  String get aChat => _w('Chat', 'محادثة', '对话', 'Chat');
  String get aProject => _w('Project', 'مشروع', '项目', 'Proyecto');
  String get aTask => _w('Task', 'مهمة', '任务', 'Tarea');
  String get anEntry =>
      _w('Time entry', 'تسجيل وقت', '工时记录', 'Registro de horas');
  String get newProject =>
      _w('New project', 'مشروع جديد', '新建项目', 'Nuevo proyecto');
  String get allProjects =>
      _w('All projects', 'كل المشاريع', '所有项目', 'Todos los proyectos');
  String get askAnAgent =>
      _w('Ask an agent', 'اسأل وكيلًا', '问助手', 'Preguntar a un agente');
  String get goTo => _w('Go to', 'الانتقال إلى', '前往', 'Ir a');

  // A project.
  String get editProject =>
      _w('Edit project', 'تعديل المشروع', '编辑项目', 'Editar proyecto');
  String get noBriefYet => _w(
    'No brief yet.',
    'لا توجد نبذة بعد.',
    '还没有简介。',
    'Aún no hay descripción.',
  );
  String agentsHelped(int minutes) => _w(
    'The agents worked ${duration(minutes)} on it this week. That isn’t in the budget.',
    'عمل الوكلاء عليه ${duration(minutes)} هذا الأسبوع، ولا يُحسب ذلك من الميزانية.',
    '助手本周在这上面用了 ${duration(minutes)}，不计入预算。',
    'Los agentes le han dedicado ${duration(minutes)} esta semana. No cuenta en el presupuesto.',
  );

  /// How long a budget lasts at the pace of the last weeks; [short] when that
  /// is before the project ends.
  String budgetUntil(DateTime day, {required bool short}) {
    final until = shortDate(day);
    return short
        ? _w(
            'At this pace the budget runs out on $until, before the end.',
            'بهذه الوتيرة تنفد الميزانية في $until، قبل موعد الانتهاء.',
            '照这个进度，预算到 $until 就会用完，早于结束日期。',
            'A este ritmo el presupuesto se acaba el $until, antes del final.',
          )
        : _w(
            'At this pace the budget lasts until $until.',
            'بهذه الوتيرة تكفي الميزانية حتى $until.',
            '照这个进度，预算够用到 $until。',
            'A este ritmo el presupuesto llega hasta el $until.',
          );
  }

  /// A project's first and last days without the year: "Sep 7 – Dec 18".
  String daySpan(DateTime start, DateTime end) => language == StintLanguage.zh
      ? '${shortDate(start)}–${shortDate(end)}'
      : '${shortDate(start)} – ${shortDate(end)}';
  String untilDay(DateTime day) => _w(
    'until ${shortDate(day)}',
    'حتى ${shortDate(day)}',
    '截至 ${shortDate(day)}',
    'hasta el ${shortDate(day)}',
  );
  String get noFilesHelp => _w(
    'Files added to the project’s tasks and talk stand here.',
    'تظهر هنا الملفات المضافة إلى مهام المشروع ومحادثته.',
    '项目的任务和对话里添加的文件会出现在这里。',
    'Aquí aparecen los archivos de las tareas y la charla del proyecto.',
  );
  String fileFrom(String person) => _w(
    'Added by $person',
    'الإضافة: $person',
    '由${_zh(person)}添加',
    'Añadido por $person',
  );
  String projectReady(String project) => _w(
    '$project is set up',
    'أصبح «$project» جاهزًا',
    '“$project”已建好',
    '$project está listo',
  );
  String get name => _w('Name', 'الاسم', '名称', 'Nombre');
  String get projectNameHint => _w(
    'River walk leaflet',
    'مطوية ممشى النهر',
    '河边步道折页',
    'Folleto del paseo del río',
  );
  String get projectNameMissing =>
      _w('Give it a name', 'أدخل اسم المشروع', '请填写项目名称', 'Ponle un nombre');
  String get client => _w('Client', 'العميل', '客户', 'Cliente');
  String get choose => _w('Choose', 'اختر', '请选择', 'Elegir');
  String get newClient => _w('New client', 'عميل جديد', '新客户', 'Cliente nuevo');
  String get newClientName => _w(
    'New client’s name',
    'اسم العميل الجديد',
    '新客户的名称',
    'Nombre del cliente nuevo',
  );
  String get clientMissing => _w(
    'Choose whom it is for',
    'اختر العميل',
    '请选择客户',
    'Elige para quién es',
  );
  String get newClientMissing =>
      _w('Whom is it for?', 'أدخل اسم العميل', '请填写客户名称', '¿Para quién es?');
  String get whoIsOnIt =>
      _w('Who is on it', 'العاملون عليه', '参与人员', 'Quién participa');
  String get whoIsOnItHint => _w(
    'Add a person or an agent',
    'أضف شخصًا أو وكيلًا',
    '添加成员或助手',
    'Añade una persona o un agente',
  );
  String get briefHint => _w(
    'What it is about, in a few sentences',
    'موضوع المشروع في بضع جمل',
    '用几句话说说要做什么',
    'De qué trata, en unas frases',
  );
  String letDraft(String agent) => _w(
    'Let $agent draft a plan',
    'خطة أولية من $agent',
    '让 $agent 拟一份计划',
    'Que $agent prepare un plan',
  );
  String get letDraftHelp => _w(
    'Five first tasks, for you to keep or change',
    'خمس مهام أولى، لاعتمادها أو تعديلها',
    '先列五个任务，你可以保留或修改',
    'Cinco primeras tareas, para conservarlas o cambiarlas',
  );
  String get createProject =>
      _w('Create project', 'إنشاء المشروع', '创建项目', 'Crear proyecto');

  // Tasks.
  String get findATask =>
      _w('Find a task', 'ابحث عن مهمة', '查找任务', 'Buscar una tarea');
  String get overdue => _w('Late', 'متأخرة', '已逾期', 'Atrasadas');
  String get dueNextWeek =>
      _w('Next week', 'الأسبوع القادم', '下周', 'La semana que viene');
  String get later => _w('Later', 'لاحقًا', '以后', 'Más adelante');

  /// The notice once a task went to another stage.
  String movedTo(String task, Stage stage) =>
      said(quoted(task), taskStage(stage));
  String moveToStage(Stage stage) => _w(
    'Move to “${taskStage(stage)}”',
    'نقل إلى «${taskStage(stage)}»',
    '移到“${taskStage(stage)}”',
    'Mover a «${taskStage(stage)}»',
  );
  String get selectSeveral =>
      _w('Select several', 'تحديد عدة مهام', '多选', 'Seleccionar varias');
  String get nothingHere =>
      _w('Nothing here', 'لا شيء هنا', '这里是空的', 'Aquí no hay nada');
  String get noAgentWaits => _w(
    'No agent waits for you.',
    'لا أحد من الوكلاء بانتظارك.',
    '没有助手在等你。',
    'Ningún agente te espera.',
  );
  String get holdToMove => _w(
    'Hold a task to move it to another stage.',
    'اضغط مطولًا على مهمة لنقلها إلى مرحلة أخرى.',
    '长按任务，可以移到别的阶段。',
    'Mantén pulsada una tarea para moverla a otra etapa.',
  );
  String showAll(int n) => _w(
    'Show all $n',
    'عرض الكل (${number(n)})',
    '显示全部 $n 个',
    'Mostrar las $n',
  );
  String get createTask =>
      _w('Create task', 'إنشاء المهمة', '创建任务', 'Crear tarea');
  String taskCreated(String task) => _w(
    '“$task” is on the list',
    'أُضيفت «$task» إلى القائمة',
    '“$task”已加入列表',
    '«$task» está en la lista',
  );
  String taskDone(String task) => _w(
    '“$task” is done',
    'اكتملت «$task»',
    '“$task”已完成',
    '«$task» está hecha',
  );
  String get giveTo => _w(
    'Give this task to',
    'إسناد هذه المهمة إلى',
    '把任务交给',
    'Pasar esta tarea a',
  );
  String whoDoesIt(String who) => _w(
    '$who does this. Give it to somebody else',
    'المكلّف: $who. إسنادها إلى شخص آخر',
    '由${_zh(who)}负责。交给别人',
    'La hace $who. Pasarla a otra persona',
  );

  // Time and the report.
  String get hoursByDay =>
      _w('Hours by day', 'الساعات حسب اليوم', '每日工时', 'Horas por día');
  String get whoWorkedOnWhat => _w(
    'Who worked on what',
    'من عمل على ماذا',
    '谁做了什么',
    'Quién trabajó en qué',
  );
  String get total => _w('Total', 'المجموع', '合计', 'Total');
  String get tookLonger => _w(
    'Took longer than planned',
    'استغرقت أكثر من المخطط',
    '比计划用时更长',
    'Tardaron más de lo previsto',
  );
  String insteadOf(int took, int planned) => _w(
    '${duration(took)} instead of ${duration(planned)}',
    '${duration(took)} بدلًا من ${duration(planned)}',
    '用了 ${duration(took)}，原计划 ${duration(planned)}',
    '${duration(took)} en lugar de ${duration(planned)}',
  );

  /// Hours on a small chart: "6.5h".
  String chartHours(double hours) {
    final n = number(
      hours % 1 == 0 ? hours.toInt() : (hours * 10).round() / 10,
    );
    return _w('${n}h', '$n\u00a0س', '$n\u00a0小\u2060时', '$n\u00a0h');
  }

  // Settings.
  String get display => _w('Display', 'العرض', '显示', 'Pantalla');
  String get tellMeWhen =>
      _w('Tell me when', 'أبلغني عندما', '何时通知我', 'Avisarme cuando');

  /// What Maya can be told of.
  List<String> get notices => [
    _w(
      'An agent has a question',
      'يكون لدى وكيل سؤال',
      '助手有问题要问',
      'Un agente tenga una pregunta',
    ),
    _w('Somebody mentions me', 'يذكرني أحد', '有人提到我', 'Alguien me mencione'),
    _w(
      'A task I gave away is done',
      'تكتمل مهمة أسندتُها',
      '我交出去的任务完成了',
      'Esté hecha una tarea que encargué',
    ),
    _w(
      // No short word is left alone on a line.
      'The day is over, with what happened in\u00A0it',
      'ينتهي اليوم، مع ملخّص لما جرى فيه',
      '一天结束时，附上当天的小结',
      'Acabe el día, con un resumen',
    ),
  ];
  String get agentsMayDo => _w(
    'What the agents may do',
    'ما يُسمح للوكلاء بفعله',
    '助手可以做什么',
    'Qué pueden hacer los agentes',
  );

  /// Which of the [things] it may do an agent asks about first.
  String asksFirst(List<String> things) {
    final all = things.map(_small).join(listSeparator);
    return things.isEmpty
        ? _w(
            'Never asks first',
            'لا يسأل قبل العمل',
            '不会先问',
            'Nunca pregunta antes',
          )
        : _w(
            'Asks first to $all',
            'يسأل قبل: $all',
            '先问你再做：$all',
            'Pregunta antes de $all',
          );
  }

  String get aboutDemo => _w(
    'This is a demo. The agents follow a script, and nothing you write leaves this page.',
    'هذا عرض تجريبي. يتبع الوكلاء نصًّا مكتوبًا مسبقًا، ولا يغادر هذه الصفحة شيء مما تكتبه.',
    '这是演示。助手按写好的脚本回答，你写的内容不会离开这个页面。',
    'Esto es una demostración. Los agentes siguen un guion y nada de lo que escribes sale de esta página.',
  );

  // What the agents say.
  String roomFor(String project) => _w(
    'This is the room for $project.',
    'هذه غرفة $project.',
    '这里是“$project”的房间。',
    'Esta es la sala de $project.',
  );
  String novemberIsIn(int used, int budget, DateTime end) {
    final done = duration(used), all = duration(budget);
    final left = duration(budget - used), until = shortDate(end);
    return _w(
      'November is added up: $done of $all are used. $left are left until $until.',
      'جُمعت ساعات نوفمبر: استُخدم $done من $all، وبقي $left حتى $until.',
      '11 月已经汇总好：$all 用了 $done，到 $until 还剩 $left。',
      'Noviembre está sumado: se han usado $done de $all. Quedan $left hasta el $until.',
    );
  }

  String get cantYet => _w(
    'I can’t do that yet. Try one of the suggestions below.',
    'لا أستطيع ذلك بعد. جرّب أحد الاقتراحات أدناه.',
    '这个我还不会。试试下面的建议吧。',
    'Eso aún no sé hacerlo. Prueba una de las sugerencias de abajo.',
  );
  String get whichText => _w(
    'Which text is it? Paste it here, or name the file.',
    'أي نص هو؟ ألصقه هنا أو اذكر اسم الملف.',
    '是哪段文字？贴到这里，或者告诉我文件名。',
    '¿Qué texto es? Pégalo aquí o dime el nombre del archivo.',
  );
  String get noHoursMissing => _w(
    'Every entry has a project. Nothing is missing this week.',
    'لكل تسجيل مشروع، ولا ينقص شيء هذا الأسبوع.',
    '每条记录都有项目，这周没有漏的。',
    'Todos los registros tienen proyecto. Esta semana no falta nada.',
  );
  String get hoursMissing => _w(
    'Only Tuesday’s two entries: they still have no project. My guess is in our chat.',
    'تسجيلا الثلاثاء فقط: ما زالا بلا مشروع. تخميني في محادثتنا.',
    '只有周二那两条，还没有项目。我的猜测在我们的对话里。',
    'Solo los dos registros del martes: siguen sin proyecto. Lo que creo está en nuestro chat.',
  );
  String shorterIntroduction(int before, int after) => _w(
    '$after words instead of $before. The route, the map and the boots are still in.',
    'عدد الكلمات ${number(after)} بدلًا من ${number(before)}. ما زال المسار والخريطة والحذاء في النص.',
    '从 $before 个字减到 $after 个字。路线、地图和靴子都还在。',
    '$after palabras en lugar de $before. La ruta, el mapa y las botas siguen ahí.',
  );
  String shorterBrief(int before, int after) => _w(
    '$after words instead of $before. Dates and numbers are unchanged.',
    'عدد الكلمات ${number(after)} بدلًا من ${number(before)}. التواريخ والأرقام كما هي.',
    '从 $before 个字减到 $after 个字，日期和数字没有变。',
    '$after palabras en lugar de $before. Las fechas y los números no cambian.',
  );
  String briefIsShort(int count) => _w(
    'The brief is short already: $count words.',
    'النبذة قصيرة بالفعل، وعدد كلماتها ${number(count)}.',
    '简介已经很短了，只有 $count 个字。',
    'La descripción ya es corta: $count palabras.',
  );
  String get firstPlan => _w(
    'Here is a first plan. You can change everything later.',
    'هذه خطة أولى. يمكن تغيير كل شيء لاحقًا.',
    '这是初步的计划，之后都可以改。',
    'Este es un primer plan. Luego puedes cambiarlo todo.',
  );
  String nextWeekPlan(int count, String project) {
    const en = ['No', 'One', 'Two', 'Three', 'Four', 'Five', 'Six'];
    const es = ['Ninguna', 'Una', 'Dos', 'Tres', 'Cuatro', 'Cinco', 'Seis'];
    return _w(
      '${en[count]} tasks for $project. Nobody has more than two on one day.',
      '${_counted(count, 'مهمة واحدة', 'مهمتان', 'مهام', 'مهمة')} لمشروع «$project». لا أحد لديه أكثر من مهمتين في يوم واحد.',
      '“$project”有 $count 个任务，没有人一天超过两个。',
      '${es[count]} tareas para $project. Nadie tiene más de dos el mismo día.',
    );
  }

  String remindSam(String task) => _w(
    '“$task” is due today. Shall I send Sam this?',
    'موعد «$task» اليوم. هل أرسل هذا إلى سام؟',
    '“$task”今天到期。把这条发给萨姆吗？',
    '«$task» vence hoy. ¿Le envío esto a Sam?',
  );
  String get reminderToSam => _w(
    'Hi Sam, a small reminder: the walking route is due today. Can you send me your version by 3?',
    'مرحبًا سام، تذكير صغير: موعد مسار المشي اليوم. هل يمكنك إرسال نسختك إليّ قبل الثالثة؟',
    '萨姆你好，提醒一下：步行路线今天到期。3 点前能把你的版本发给我吗？',
    'Hola, Sam: un pequeño recordatorio. La ruta a pie vence hoy. ¿Me mandas tu versión antes de las 3?',
  );
  String get thatsAll => _w(
    'Thank you, that’s all for now.',
    'شكرًا، هذا كل شيء الآن.',
    '谢谢，暂时就这些。',
    'Gracias, eso es todo por ahora.',
  );

  /// Maya's week against her goal.
  String weekAgainstGoal(int total, int goal) {
    final all = duration(total), whole = duration(goal);
    final rest = duration((goal - total).abs());
    return total < goal
        ? _w(
            '$all this week. $rest are left to your goal of $whole.',
            '$all هذا الأسبوع. بقي $rest لبلوغ هدفك، وهو $whole.',
            '本周 $all，离 $whole 的目标还差 $rest。',
            '$all esta semana. Quedan $rest para tu objetivo de $whole.',
          )
        : total == goal
        ? _w(
            '$all this week. That is your goal.',
            '$all هذا الأسبوع، وهذا هو هدفك.',
            '本周 $all，正好达到目标。',
            '$all esta semana. Es justo tu objetivo.',
          )
        : _w(
            '$all this week. That is your goal of $whole, and $rest more.',
            '$all هذا الأسبوع، أي هدفك $whole وزيادة $rest.',
            '本周 $all，达到 $whole 的目标，还多了 $rest。',
            '$all esta semana. Es tu objetivo de $whole y $rest más.',
          );
  }

  String overBudgetBy(int used, int budget) {
    final over = duration(used - budget);
    final done = duration(used), all = duration(budget);
    return _w(
      '$over more than planned: $done of $all. A bigger budget needs your word.',
      '$over فوق المخطط: $done من $all. زيادة الميزانية تحتاج إلى موافقتك.',
      '比计划多了 $over：$all 用了 $done。增加预算要你同意。',
      '$over más de lo previsto: $done de $all. Ampliar el presupuesto depende de ti.',
    );
  }

  String budgetUntouched(int budget) => _w(
    'All ${duration(budget)} are left. Nobody has started yet.',
    'بقي ${duration(budget)} كاملًا. لم يبدأ أحد بعد.',
    '${duration(budget)} 都还在，还没有人开始。',
    'Quedan las ${duration(budget)}. Aún no ha empezado nadie.',
  );

  /// How long a budget lasts at this week's pace, and by how many days it
  /// falls [short] of the project's end.
  String budgetLasts(int left, int budget, DateTime last, {int short = 0}) {
    final rest = duration(left), all = duration(budget), day = shortDate(last);
    final lasts = _w(
      '$rest of $all are left. At this week’s pace they last until $day',
      'بقي $rest من $all. بوتيرة هذا الأسبوع تكفي حتى $day',
      '$all 还剩 $rest。照这周的进度，能用到 $day',
      'Quedan $rest de $all. Al ritmo de esta semana llegan hasta el $day',
    );
    if (short <= 0) return _w('$lasts.', '$lasts.', '$lasts。', '$lasts.');
    final weeks = short ~/ 7;
    final span = short < 2
        ? _w('one day', 'يوم واحد', '一天', 'un día')
        : short < 14
        ? _w(
            '$short days',
            _counted(short, 'يوم', 'يومين', 'أيام', 'يومًا'),
            '$short 天',
            '$short días',
          )
        : _w(
            '$weeks weeks',
            _counted(weeks, 'أسبوع', 'أسبوعين', 'أسابيع', 'أسبوعًا'),
            '$weeks 周',
            '$weeks semanas',
          );
    return _w(
      '$lasts, $span before the end.',
      '$lasts، أي قبل موعد الانتهاء بمقدار $span.',
      '$lasts，比结束日期早 $span。',
      '$lasts, $span antes del final.',
    );
  }

  /// What an agent is at with a task of several pictures.
  String pictureOf(int done, int of) => _w(
    'Picture $done of $of',
    'الصورة ${number(done)} من ${number(of)}',
    '第 $done 张，共 $of 张',
    'Imagen $done de $of',
  );

  /// "9:12", as a talk writes the time.
  String shortClock(int minutes) =>
      '${number(minutes ~/ 60)}:'
      '${number(minutes % 60).padLeft(2, number(0))}';

  /// When a message came: "9:12" on [today], "Thu 16:20" in the days before,
  /// else "Nov 13".
  String talkStamp(DateTime at, DateTime today) {
    final time = shortClock(minuteOfDay(at)), day = calendarDay(at);
    if (day == today) return time;
    return today.difference(day).inDays < 6
        ? '${weekday(day)} $time'
        : shortDate(day);
  }

  /// The same in a list of chats, where there is room for one of them: the time
  /// on [today], then the day.
  String talkDay(DateTime at, DateTime today) {
    final day = calendarDay(at);
    return day != today && today.difference(day).inDays < 6
        ? weekday(day)
        : talkStamp(at, today);
  }
}
