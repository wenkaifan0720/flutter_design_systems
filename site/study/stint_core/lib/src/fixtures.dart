import 'package:flutter/painting.dart' show AssetImage;
import 'package:ui_core/ui_core.dart' show RawChatStatus;

import 'models.dart';
import 'projects.dart';

/// A Friday in the studio. A fresh run always reconstructs this same fortnight.
final studyToday = DateTime(2026, 11, 20);
final studyMorning = atMinute(studyToday, 10 * 60);
final seedTimer = (taskId: 'ST-101', start: atMinute(studyToday, 8 * 60 + 18));

DateTime Function() studyClock() {
  final elapsed = Stopwatch()..start();
  return () => studyMorning.add(elapsed.elapsed);
}

const team = <Person>[
  (id: 'maya', name: ('Maya Reed', 'مايا ريد', '玛雅·里德', 'Maya Reed')),
  (id: 'sam', name: ('Sam Okafor', 'سام أوكافور', '萨姆·奥卡福', 'Sam Okafor')),
  (id: 'noor', name: ('Noor Haddad', 'نور حداد', '努尔·哈达德', 'Noor Haddad')),
  (id: 'inez', name: ('Inez Park', 'إينيز بارك', '伊内兹·帕克', 'Inez Park')),
  (id: 'leo', name: ('Leo Silva', 'ليو سيلفا', '利奥·席尔瓦', 'Leo Silva')),
];

const projects = <Project>[
  (
    id: 'studio',
    name: ('Open studio', 'الاستوديو المفتوح', '工作室开放日', 'Estudio abierto'),
  ),
  (
    id: 'guide',
    name: ('Field guide', 'الدليل الميداني', '野外图鉴', 'Guía de campo'),
  ),
  (
    id: 'workshops',
    name: ('Workshop series', 'سلسلة الورش', '系列工作坊', 'Serie de talleres'),
  ),
];

/// Projects the studio has delivered: they hold no open work, so Tasks
/// doesn't offer them.
const deliveredProjects = <Project>[
  (id: 'signs', name: ('Trail signs', 'لافتات المسار', '步道标识', 'Señalización')),
  (
    id: 'fair',
    name: (
      'Summer print fair',
      'معرض الطباعة الصيفي',
      '夏季版画市集',
      'Feria de verano',
    ),
  ),
];

/// Every project, those under way first.
const everyProject = [...projects, ...deliveredProjects];

/// Whom the studio works for: two clients, and the studio itself for its
/// own open day.
const clients = <Client>[
  (
    id: 'centre',
    name: (
      'Northgate Arts Centre',
      'مركز نورثغيت للفنون',
      '诺斯盖特艺术中心',
      'Centro Northgate',
    ),
  ),
  (
    id: 'trust',
    name: (
      'Riverside Nature Trust',
      'صندوق ريفرسايد للطبيعة',
      '里弗赛德基金会',
      'Fundación Riverside',
    ),
  ),
  (
    id: 'own',
    name: (
      'Fieldwork Studio',
      'استوديو فيلدورك',
      '菲尔德沃克工作室',
      'Fieldwork Studio',
    ),
  ),
];

/// What each teammate does in the studio, by ID: a field of work, so the
/// words need no gender.
const teamRoles = <String, TeamText>{
  'maya': ('Studio lead', 'إدارة الاستوديو', '工作室主管', 'Dirección del estudio'),
  'sam': ('Cartography', 'رسم الخرائط', '地图绘制', 'Cartografía'),
  'noor': ('Illustration', 'الرسم التوضيحي', '插画', 'Ilustración'),
  'inez': ('Production', 'الإنتاج', '制作', 'Producción'),
  'leo': (
    'Research and text',
    'البحث والنصوص',
    '研究与撰稿',
    'Investigación y textos',
  ),
};

/// The minutes each teammate has logged this week so far. Maya's own come
/// from her timesheet.
const teammateWeek = <String, int>{
  'sam': 25 * 60 + 30,
  'noor': 21 * 60,
  'inez': 27 * 60 + 45,
  'leo': 17 * 60 + 45,
};

/// The projects' plans. The open studio's day is a week off and it has run
/// past its budget; the field guide is out in the field; the workshops are
/// still being planned. Two projects from the summer are delivered.
List<ProjectPlan> seedPlans() => [
  ProjectPlan(
    project: 'studio',
    client: 'own',
    stage: ProjectStage.review,
    start: DateTime(2026, 10, 12),
    end: DateTime(2026, 11, 28),
    budget: 80 * 60,
    members: const ['maya', 'inez', 'sam'],
    logged: const [360, 540, 720, 900, 960, 720],
  ),
  ProjectPlan(
    project: 'guide',
    client: 'trust',
    stage: ProjectStage.fieldwork,
    start: DateTime(2026, 9, 7),
    end: DateTime(2026, 12, 18),
    budget: 160 * 60,
    members: const ['sam', 'maya', 'leo', 'noor'],
    logged: const [420, 540, 660, 720, 600, 780, 660, 720, 540, 600, 390],
  ),
  ProjectPlan(
    project: 'workshops',
    client: 'centre',
    stage: ProjectStage.planning,
    start: DateTime(2026, 11, 2),
    end: DateTime(2027, 2, 26),
    budget: 120 * 60,
    members: const ['noor', 'inez', 'maya', 'leo', 'sam'],
    logged: const [300, 360, 255],
  ),
  ProjectPlan(
    project: 'signs',
    client: 'trust',
    stage: ProjectStage.delivered,
    start: DateTime(2026, 6, 1),
    end: DateTime(2026, 8, 28),
    budget: 60 * 60,
    members: const ['leo', 'sam'],
    logged: const [
      180,
      240,
      300,
      300,
      360,
      300,
      240,
      300,
      240,
      300,
      240,
      240,
      180,
    ],
  ),
  ProjectPlan(
    project: 'fair',
    client: 'centre',
    stage: ProjectStage.delivered,
    start: DateTime(2026, 5, 4),
    end: DateTime(2026, 7, 10),
    budget: 100 * 60,
    members: const ['inez', 'noor', 'maya'],
    logged: const [360, 420, 480, 540, 600, 660, 720, 780, 660, 540],
  ),
];

const _titles = <TeamText>[
  (
    'Proof the studio map',
    'مراجعة خريطة الاستوديو',
    '校对工作室地图',
    'Corregir el mapa del estudio',
  ),
  (
    'Edit the walking route',
    'تحرير مسار المشي',
    '修改步行路线',
    'Editar la ruta a pie',
  ),
  (
    'Confirm the print workshop',
    'تأكيد ورشة الطباعة',
    '确认版画工作坊',
    'Confirmar el taller de grabado',
  ),
  (
    'Frame the entryway prints',
    'تأطير مطبوعات المدخل',
    '装裱入口处的版画',
    'Enmarcar los grabados de la entrada',
  ),
  (
    'Check the specimen captions',
    'تدقيق شروح العينات',
    '检查标本说明文字',
    'Revisar leyendas de especímenes',
  ),
  (
    'Send the materials list',
    'إرسال قائمة المواد',
    '发送材料清单',
    'Enviar la lista de materiales',
  ),
  (
    'Hang the courtyard signs',
    'تعليق لافتات الفناء',
    '悬挂庭院标识',
    'Colgar las señales del patio',
  ),
  (
    'Sequence the photographs',
    'ترتيب الصور',
    '排列照片顺序',
    'Ordenar las fotografías',
  ),
  (
    'Book the teaching space',
    'حجز مساحة التدريس',
    '预订教学场地',
    'Reservar el espacio para las clases',
  ),
  (
    'Pack the welcome table',
    'تجهيز طاولة الاستقبال',
    '准备迎宾台',
    'Preparar la mesa de bienvenida',
  ),
  (
    'Draw the footbridge detail',
    'رسم تفاصيل الجسر',
    '绘制人行桥细节图',
    'Dibujar el detalle de la pasarela',
  ),
  (
    'Test the clay samples',
    'اختبار عينات الطين',
    '测试黏土样品',
    'Probar las muestras de arcilla',
  ),
  (
    'Check the evening lighting',
    'فحص الإضاءة المسائية',
    '检查夜间照明',
    'Revisar la iluminación nocturna',
  ),
  (
    'Write the introduction',
    'كتابة المقدمة',
    '撰写引言',
    'Escribir la introducción',
  ),
  (
    'Set the workshop dates',
    'تحديد مواعيد الورش',
    '确定工作坊日期',
    'Fijar las fechas de los talleres',
  ),
  (
    'Label the display shelves',
    'وضع بطاقات على الرفوف',
    '为展示架贴标签',
    'Etiquetar los estantes de exposición',
  ),
  (
    'Choose the cover stock',
    'اختيار ورق الغلاف',
    '选择封面用纸',
    'Elegir el papel de la cubierta',
  ),
  (
    'Prepare the sign-up form',
    'تجهيز استمارة التسجيل',
    '准备报名表',
    'Preparar el formulario de inscripción',
  ),
  (
    'Plan the room rotation',
    'تخطيط ترتيب الغرف',
    '安排房间轮换',
    'Planificar la rotación de salas',
  ),
  (
    'Review the foldout proof',
    'مراجعة نموذج المطوية',
    '审阅折页校样',
    'Revisar la prueba del desplegable',
  ),
  (
    'Reserve the drying racks',
    'حجز رفوف التجفيف',
    '预订晾干架',
    'Reservar las rejillas de secado',
  ),
  (
    'Order clips for the wall',
    'طلب مشابك للحائط',
    '订购墙面夹子',
    'Pedir pinzas para la pared',
  ),
  (
    'Credit the contributors',
    'إضافة أسماء المساهمين',
    '添加贡献者署名',
    'Añadir los créditos de los colaboradores',
  ),
  (
    'Prepare the tool kits',
    'تجهيز حقائب الأدوات',
    '准备工具包',
    'Preparar los kits de herramientas',
  ),
  (
    'Mark the accessible route',
    'تحديد المسار الميسّر',
    '标出无障碍路线',
    'Marcar la ruta accesible',
  ),
  (
    'Index the plant names',
    'فهرسة أسماء النباتات',
    '编制植物名称索引',
    'Hacer el índice de plantas',
  ),
  (
    'Invite the guest tutor',
    'دعوة المدرّس الضيف',
    '邀请客座讲师',
    'Invitar al profesor externo',
  ),
  (
    'Update the visitor list',
    'تحديث قائمة الزوار',
    '更新访客名单',
    'Actualizar la lista de visitantes',
  ),
  (
    'Scan the notebook pages',
    'مسح صفحات الدفتر',
    '扫描笔记本页面',
    'Escanear las páginas del cuaderno',
  ),
  (
    'Cut the paper bundles',
    'قص رزم الورق',
    '裁切成捆的纸张',
    'Cortar los fajos de papel',
  ),
  (
    'Collect the loan frames',
    'جمع الإطارات المستعارة',
    '领取借用的画框',
    'Recoger los marcos prestados',
  ),
  (
    'Number the map stops',
    'ترقيم محطات الخريطة',
    '为地图站点编号',
    'Numerar las paradas del mapa',
  ),
  (
    'Count the spare aprons',
    'عدّ المرايل الاحتياطية',
    '清点备用围裙',
    'Contar los delantales de repuesto',
  ),
  (
    'File the installation plan',
    'أرشفة خطة التركيب',
    '归档布展方案',
    'Archivar el plan de montaje',
  ),
  (
    'Approve the spine type',
    'اعتماد خط كعب الكتاب',
    '审定书脊字体',
    'Aprobar la tipografía del lomo',
  ),
  (
    'Share the class outline',
    'مشاركة مخطط الدرس',
    '分享课程大纲',
    'Compartir el programa de la clase',
  ),
  (
    'Confirm the steward rota',
    'تأكيد مناوبات المشرفين',
    '确认工作人员排班',
    'Confirmar los turnos del personal de sala',
  ),
  (
    'Check the archive dates',
    'مراجعة تواريخ الأرشيف',
    '核对档案日期',
    'Comprobar las fechas del archivo',
  ),
  (
    'Print attendance sheets',
    'طباعة أوراق الحضور',
    '打印签到表',
    'Imprimir hojas de asistencia',
  ),
  (
    'Return the sample boards',
    'إعادة ألواح العينات',
    '归还样品板',
    'Devolver los tableros de muestras',
  ),
];
const _notes = <TeamText>[
  (
    'Use the courtyard entrance on the public copy. Check the step-free route with Sam before sending it to print.',
    'أظهر مدخل الفناء في نسخة الزوار. راجع المسار الخالي من الدرج مع سام قبل إرسال الملف للطباعة.',
    '对外版本请使用庭院入口。送印前，请与萨姆核对无台阶路线。',
    'Usa la entrada del patio en la versión para el público. Revisa la ruta sin escalones con Sam antes de enviarla a imprimir.',
  ),
  (
    'Compare the latest draft with the marked-up copy on the studio table.',
    'قارن المسودة الأخيرة بالنسخة المصححة على طاولة الاستوديو.',
    '将最新草稿与工作室桌上的批注稿进行对照。',
    'Compara el último borrador con la copia anotada que está en la mesa del estudio.',
  ),
  (
    'Confirm the details with the teaching team and add them to the shared schedule.',
    'أكّد التفاصيل مع فريق التدريس وأضفها إلى الجدول المشترك.',
    '与教学团队确认细节，并添加到共享日程中。',
    'Confirma los detalles con el equipo docente y añádelos al calendario compartido.',
  ),
];

List<Task> seedTasks() => [..._planned(), ..._finished()];

List<Task> _planned() => List.generate(_titles.length, (i) {
  final due = i == 38
      ? studyToday
      : addDays(studyToday, i ~/ 3 - (i >= 30 ? 16 : 0));
  // Added a few days before it was planned for, and saved once or twice
  // since.
  final ago = addDays(studyToday, -(3 + i % 6));
  final created = atMinute(
    due.isBefore(ago) ? addDays(due, -2) : ago,
    9 * 60 + (i * 37) % 420,
  );
  final edited = created.add(Duration(days: 1 + i % 3, minutes: 50 * (i % 5)));
  return Task(
    id: 'ST-${101 + i}',
    title: _titles[i],
    notes: _notes[i % 3],
    project: projects[i % 3].id,
    assignee: team[i % 5].id,
    due: due,
    estimate: [45, 90, 30, 60, 120][i % 5],
    priority: [
      Priority.high,
      Priority.normal,
      Priority.low,
      Priority.normal,
    ][i % 4],
    labels: Set.unmodifiable({Label.values[i % 3]}),
    done: i >= 30,
    reminder: i % 4 == 0,
    reminderMinute: 9 * 60 + 30,
    createdBy: team[(i + 2) % 5].id,
    created: created,
    edited: edited.isBefore(studyMorning)
        ? edited
        : created.add(const Duration(hours: 2)),
  );
});

/// The routine work of the six weeks before the study's, all done: done
/// tasks pile up, so Tasks pages them.
List<Task> _finished() => [
  for (var week = 1; week <= 6; week++)
    for (var i = 0; i < _routine.length; i++)
      Task(
        id: 'ST-${41 + (week - 1) * _routine.length + i}',
        title: _routine[i],
        notes: const ('', '', '', ''),
        project: projects[(week + i) % 3].id,
        assignee: team[(week * 2 + i) % 5].id,
        due: addDays(mondayOf(studyToday), -7 * week + i % 5),
        estimate: const [30, 45, 60, 90][(week + i) % 4],
        priority: Priority.values[(week + i) % 3],
        labels: Set.unmodifiable({Label.values[(week + i) % 3]}),
        done: true,
        reminder: false,
        reminderMinute: 9 * 60 + 30,
        createdBy: team[(week + i + 1) % 5].id,
        created: atMinute(
          addDays(mondayOf(studyToday), -7 * week + i % 5 - 3),
          9 * 60 + 30,
        ),
        edited: atMinute(
          addDays(mondayOf(studyToday), -7 * week + i % 5),
          17 * 60,
        ),
      ),
];

const _routine = <TeamText>[
  (
    'Send the weekly update',
    'إرسال التحديث الأسبوعي',
    '发送周报',
    'Enviar el resumen semanal',
  ),
  (
    'Back up the shared drive',
    'نسخ المجلد المشترك احتياطيًا',
    '备份共享硬盘',
    'Hacer copia de seguridad de la unidad compartida',
  ),
  (
    'Review the timesheets',
    'مراجعة سجلات الوقت',
    '审核工时表',
    'Revisar las hojas de horas',
  ),
  (
    'Order studio supplies',
    'طلب مستلزمات الاستوديو',
    '订购工作室用品',
    'Pedir material para el estudio',
  ),
  (
    'Check the room bookings',
    'مراجعة حجوزات القاعات',
    '检查房间预订',
    'Comprobar las reservas de salas',
  ),
  (
    'Tidy the project board',
    'ترتيب لوحة المشروع',
    '整理项目看板',
    'Ordenar el tablero de proyectos',
  ),
  (
    'Answer workshop sign-ups',
    'الرد على طلبات التسجيل في الورش',
    '回复工作坊报名',
    'Responder a las inscripciones de los talleres',
  ),
  ('File the receipts', 'حفظ الإيصالات', '归档收据', 'Archivar los recibos'),
  (
    'Update the field notes',
    'تحديث الملاحظات الميدانية',
    '更新考察笔记',
    'Actualizar las notas de campo',
  ),
  (
    'Plan next week',
    'التخطيط للأسبوع القادم',
    '规划下周工作',
    'Planificar la próxima semana',
  ),
];

/// The minutes tracked on each finished task, beside its estimate.
const seedTracked = {
  'ST-131': 40,
  'ST-132': 105,
  'ST-133': 35,
  'ST-134': 50,
  'ST-135': 150,
  'ST-136': 45,
  'ST-137': 75,
  'ST-138': 30,
  'ST-139': 80,
  'ST-140': 110,
};

List<TimeEntry> seedEntries() {
  // When each day's two sessions began, Monday first.
  const starts = [
    (9 * 60, 13 * 60 + 30),
    (8 * 60 + 30, 13 * 60),
    (10 * 60, 14 * 60),
    (9 * 60, 14 * 60 + 30),
    (9 * 60, 13 * 60 + 30),
  ];
  final monday = mondayOf(studyToday);
  final entries = <TimeEntry>[];
  for (final offset in [-7, 0]) {
    for (var day = 0; day < 5; day++) {
      for (var shift = 0; shift < 2; shift++) {
        final index = (day * 3 + shift + (offset == 0 ? 0 : 14));
        // Friday's two studio sessions are already on the books at 10:00.
        final start = shift == 0
            ? starts[day].$1
            : offset == 0 && day == 4
            ? 7 * 60
            : starts[day].$2;
        // The week before ran on other lengths, and came out shorter.
        final length = offset == 0 ? index : index + 2;
        entries.add((
          id: 'log-${entries.length + 1}',
          date: addDays(monday, offset + day),
          start: start,
          end: start + [90, 60, 135, 105, 75, 45, 120][length % 7],
          project: projects[index % 3].id,
          note: _titles[index],
        ));
      }
    }
  }
  return entries;
}

/// What the team has written so far. The last two are the comments
/// [seedActivity] reports.
List<Comment> seedComments() => [
  for (final (i, (task, person, daysAgo, minute, text))
      in <(String, String, int, int, TeamText)>[
        (
          'ST-101',
          'sam',
          1,
          15 * 60 + 20,
          (
            'I walked the step-free route. It starts at the courtyard door and keeps left of the stairs.',
            'مشيتُ المسار الخالي من الدرج. يبدأ من باب الفناء ويبقى على يسار السلّم.',
            '我走了一遍无台阶路线。它从庭院门开始，一直沿楼梯左侧走。',
            'Recorrí la ruta sin escalones. Empieza en la puerta del patio y sigue por la izquierda de la escalera.',
          ),
        ),
        (
          'ST-101',
          'sam',
          1,
          15 * 60 + 22,
          (
            'It’s marked in blue on the studio copy.',
            'علّمته بالأزرق على نسخة الاستوديو.',
            '我在工作室那份上用蓝色标出来了。',
            'Está marcada en azul en la copia del estudio.',
          ),
        ),
        (
          'ST-101',
          'maya',
          1,
          15 * 60 + 41,
          (
            'Thanks! I’ll add it to the map tomorrow morning.',
            'شكرًا! سأضيفه إلى الخريطة صباح الغد.',
            '谢谢！我明天上午把它加到地图上。',
            '¡Gracias! La añadiré al mapa mañana por la mañana.',
          ),
        ),
        (
          'ST-101',
          'noor',
          1,
          17 * 60 + 10,
          (
            'I’ve added a drawing of the courtyard door and a photo of the stair landing.',
            'أضفتُ رسمًا لباب الفناء وصورة لبسطة السلّم.',
            '我添加了一张庭院门的图和一张楼梯平台的照片。',
            'Añadí un dibujo de la puerta del patio y una foto del rellano de la escalera.',
          ),
        ),
        (
          'ST-101',
          'sam',
          1,
          17 * 60 + 32,
          (
            'Proof 3 is attached too. The route is on page 2.',
            'أرفقتُ النموذج الثالث أيضًا. المسار في الصفحة الثانية.',
            '第 3 版校样也附上了。路线在第 2 页。',
            'También adjunté la prueba 3. La ruta está en la página 2.',
          ),
        ),
        (
          'ST-102',
          'sam',
          0,
          8 * 60 + 41,
          (
            'The bridge path is closed until Monday. Can the walk follow the canal instead?',
            'طريق الجسر مغلق حتى الاثنين. هل يمكن أن يتبع المسار القناة؟',
            '过桥的路封闭到周一。步行路线可以改成沿运河走吗？',
            'El camino del puente está cerrado hasta el lunes. ¿Puede la ruta ir por el canal en su lugar?',
          ),
        ),
        (
          'ST-105',
          'leo',
          0,
          9 * 60 + 45,
          (
            'The fern and moss captions are swapped. I noted both on the proof.',
            'شرحا السرخس والطحلب معكوسان. دوّنتُ ذلك على النموذج.',
            '蕨类和苔藓的说明文字弄反了。我在校样上都标出来了。',
            'Las leyendas del helecho y del musgo están intercambiadas. Anoté las dos en la prueba.',
          ),
        ),
      ].indexed)
    (
      id: 'comment-${i + 1}',
      task: task,
      person: person,
      text: text,
      at: atMinute(addDays(studyToday, -daysAgo), minute),
      status: person == 'maya' ? RawChatStatus.read : null,
    ),
];

const teammateTimers = {
  'sam': 'ST-102',
  'noor': 'ST-103',
  'inez': 'ST-104',
  'leo': 'ST-105',
};

List<StudioEvent> seedActivity() => [
  for (final (person, kind, title, time, minutes) in [
    ('inez', ActivityKind.logged, 13, 600, 120),
    ('leo', ActivityKind.commented, 4, 585, 0),
    ('inez', ActivityKind.started, 3, 577, 0),
    ('inez', ActivityKind.finished, 38, 565, 0),
    ('noor', ActivityKind.started, 2, 544, 0),
    ('sam', ActivityKind.commented, 1, 521, 0),
    ('maya', ActivityKind.started, 0, 498, 0),
  ])
    (
      person: person,
      kind: kind,
      subject: _titles[title],
      at: atMinute(studyToday, time),
      minutes: minutes,
    ),
];

/// When Maya last read each task's comments: those written since are
/// unread. She read the map's thread as she answered it.
Map<String, DateTime> seedReadAt() => {
  'ST-101': atMinute(addDays(studyToday, -1), 15 * 60 + 41),
};

/// The files on the tasks so far: the studio map's drawings, photos and
/// proof. Two of them have no picture the app can show: a PDF, and a photo
/// in HEIC, which a browser cannot read.
List<Attachment> seedAttachments() => [
  for (final (i, (person, daysAgo, minute, name, size, picture))
      in <(String, int, int, TeamText, int, String?)>[
        (
          'maya',
          3,
          11 * 60 + 20,
          (
            'studio-map-v3.png',
            'خريطة-الاستوديو-٣.png',
            '工作室地图_v3.png',
            'mapa-del-estudio-v3.png',
          ),
          884736,
          'studio_map',
        ),
        (
          'sam',
          1,
          15 * 60 + 23,
          (
            'step-free-route.jpg',
            'المسار-الخالي-من-الدرج.jpg',
            '无台阶路线.jpg',
            'ruta-sin-escalones.jpg',
          ),
          2306867,
          'marked_copy',
        ),
        (
          'noor',
          1,
          17 * 60 + 8,
          (
            'courtyard-door.png',
            'باب-الفناء.png',
            '庭院门.png',
            'puerta-del-patio.png',
          ),
          1258291,
          'courtyard_door',
        ),
        (
          'noor',
          1,
          17 * 60 + 9,
          (
            'stair-landing.heic',
            'بسطة-السلم.heic',
            '楼梯平台.heic',
            'rellano-de-la-escalera.heic',
          ),
          3250586,
          null,
        ),
        (
          'sam',
          1,
          17 * 60 + 31,
          (
            'studio-map-proof-3.pdf',
            'نموذج-خريطة-الاستوديو-٣.pdf',
            '工作室地图_校样3.pdf',
            'mapa-del-estudio-prueba-3.pdf',
          ),
          2516582,
          null,
        ),
      ].indexed)
    Attachment(
      id: 'file-${i + 1}',
      task: 'ST-101',
      name: name,
      size: size,
      person: person,
      at: atMinute(addDays(studyToday, -daysAgo), minute),
      picture: picture == null
          ? null
          : AssetImage(
              'assets/attachments/$picture.webp',
              package: 'stint_core',
            ),
    ),
];
