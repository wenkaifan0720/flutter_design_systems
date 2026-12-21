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
  (id: 'maya', name: ('Maya Reed', 'مايا ريد', 'マヤ・リード', 'Maya Reed')),
  (id: 'sam', name: ('Sam Okafor', 'سام أوكافور', 'サム・オカフォー', 'Sam Okafor')),
  (id: 'noor', name: ('Noor Haddad', 'نور حداد', 'ヌール・ハッダード', 'Noor Haddad')),
  (id: 'inez', name: ('Inez Park', 'إينيز بارك', 'イネス・パーク', 'Inez Park')),
  (id: 'leo', name: ('Leo Silva', 'ليو سيلفا', 'レオ・シルバ', 'Leo Silva')),
];

const projects = <Project>[
  (
    id: 'studio',
    name: ('Open studio', 'الاستوديو المفتوح', 'オープンスタジオ', 'Offenes Atelier'),
  ),
  (
    id: 'guide',
    name: ('Field guide', 'الدليل الميداني', 'フィールドガイド', 'Exkursionsführer'),
  ),
  (
    id: 'workshops',
    name: ('Workshop series', 'سلسلة الورش', '連続ワークショップ', 'Workshopreihe'),
  ),
];

/// Projects the studio has delivered: they hold no open work, so Tasks
/// doesn't offer them.
const deliveredProjects = <Project>[
  (
    id: 'signs',
    name: ('Trail signs', 'لافتات المسار', 'トレイルの案内板', 'Wegweiser am Pfad'),
  ),
  (
    id: 'fair',
    name: (
      'Summer print fair',
      'معرض الطباعة الصيفي',
      '夏のプリントフェア',
      'Sommerdruckmesse',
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
      'ノースゲート・アートセンター',
      'Kunstzentrum Northgate',
    ),
  ),
  (
    id: 'trust',
    name: (
      'Riverside Nature Trust',
      'صندوق ريفرسايد للطبيعة',
      'リバーサイド自然保護財団',
      'Naturstiftung Riverside',
    ),
  ),
  (
    id: 'own',
    name: (
      'Fieldwork Studio',
      'استوديو فيلدورك',
      'フィールドワーク・スタジオ',
      'Fieldwork Studio',
    ),
  ),
];

/// What each teammate does in the studio, by ID: a field of work, so the
/// words need no gender.
const teamRoles = <String, TeamText>{
  'maya': ('Studio lead', 'إدارة الاستوديو', 'スタジオ統括', 'Atelierleitung'),
  'sam': ('Cartography', 'رسم الخرائط', '地図制作', 'Kartografie'),
  'noor': ('Illustration', 'الرسم التوضيحي', 'イラスト', 'Illustration'),
  'inez': ('Production', 'الإنتاج', '制作進行', 'Produktion'),
  'leo': (
    'Research and text',
    'البحث والنصوص',
    'リサーチと執筆',
    'Recherche und Text',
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
    'スタジオマップを校正',
    'Atelierplan Korrektur lesen',
  ),
  (
    'Edit the walking route',
    'تحرير مسار المشي',
    '散策ルートを編集',
    'Spazierroute überarbeiten',
  ),
  (
    'Confirm the print workshop',
    'تأكيد ورشة الطباعة',
    '版画ワークショップを確定',
    'Druckworkshop bestätigen',
  ),
  (
    'Frame the entryway prints',
    'تأطير مطبوعات المدخل',
    'エントランスの版画を額装',
    'Drucke für den Eingang rahmen',
  ),
  (
    'Check the specimen captions',
    'تدقيق شروح العينات',
    '標本のキャプションを確認',
    'Bildunterschriften der Exponate prüfen',
  ),
  (
    'Send the materials list',
    'إرسال قائمة المواد',
    '材料リストを送付',
    'Materialliste verschicken',
  ),
  (
    'Hang the courtyard signs',
    'تعليق لافتات الفناء',
    '中庭のサインを設置',
    'Schilder im Innenhof aufhängen',
  ),
  (
    'Sequence the photographs',
    'ترتيب الصور',
    '写真の順番を決める',
    'Fotos in Reihenfolge bringen',
  ),
  (
    'Book the teaching space',
    'حجز مساحة التدريس',
    '講習スペースを予約',
    'Unterrichtsraum buchen',
  ),
  (
    'Pack the welcome table',
    'تجهيز طاولة الاستقبال',
    '受付テーブルを準備',
    'Empfangstisch vorbereiten',
  ),
  (
    'Draw the footbridge detail',
    'رسم تفاصيل الجسر',
    '歩道橋の詳細図を描く',
    'Detailzeichnung der Fußgängerbrücke anfertigen',
  ),
  (
    'Test the clay samples',
    'اختبار عينات الطين',
    '粘土サンプルを試す',
    'Tonproben testen',
  ),
  (
    'Check the evening lighting',
    'فحص الإضاءة المسائية',
    '夜間照明を確認',
    'Abendbeleuchtung prüfen',
  ),
  ('Write the introduction', 'كتابة المقدمة', '序文を書く', 'Einleitung schreiben'),
  (
    'Set the workshop dates',
    'تحديد مواعيد الورش',
    'ワークショップの日程を決める',
    'Workshoptermine festlegen',
  ),
  (
    'Label the display shelves',
    'وضع بطاقات على الرفوف',
    '展示棚にラベルを貼る',
    'Ausstellungsregale beschriften',
  ),
  (
    'Choose the cover stock',
    'اختيار ورق الغلاف',
    '表紙の用紙を選ぶ',
    'Umschlagkarton auswählen',
  ),
  (
    'Prepare the sign-up form',
    'تجهيز استمارة التسجيل',
    '申込フォームを準備',
    'Anmeldeformular vorbereiten',
  ),
  (
    'Plan the room rotation',
    'تخطيط ترتيب الغرف',
    '部屋の割り当てを計画',
    'Raumbelegung planen',
  ),
  (
    'Review the foldout proof',
    'مراجعة نموذج المطوية',
    '折り込みの校正刷りを確認',
    'Korrekturabzug des Faltblatts prüfen',
  ),
  (
    'Reserve the drying racks',
    'حجز رفوف التجفيف',
    '乾燥ラックを予約',
    'Trockengestelle reservieren',
  ),
  (
    'Order clips for the wall',
    'طلب مشابك للحائط',
    '壁用のクリップを注文',
    'Klammern für die Wand bestellen',
  ),
  (
    'Credit the contributors',
    'إضافة أسماء المساهمين',
    '協力者のクレジットを記載',
    'Mitwirkende nennen',
  ),
  (
    'Prepare the tool kits',
    'تجهيز حقائب الأدوات',
    '道具セットを準備',
    'Werkzeugsets vorbereiten',
  ),
  (
    'Mark the accessible route',
    'تحديد المسار الميسّر',
    'バリアフリールートを示す',
    'Barrierefreien Weg markieren',
  ),
  (
    'Index the plant names',
    'فهرسة أسماء النباتات',
    '植物名の索引を作成',
    'Register der Pflanzennamen erstellen',
  ),
  (
    'Invite the guest tutor',
    'دعوة المدرّس الضيف',
    'ゲスト講師を招待',
    'Gastlehrkraft einladen',
  ),
  (
    'Update the visitor list',
    'تحديث قائمة الزوار',
    '来場者リストを更新',
    'Besucherliste aktualisieren',
  ),
  (
    'Scan the notebook pages',
    'مسح صفحات الدفتر',
    'ノートのページをスキャン',
    'Notizbuchseiten scannen',
  ),
  (
    'Cut the paper bundles',
    'قص رزم الورق',
    '紙の束を裁断',
    'Papierstapel zuschneiden',
  ),
  (
    'Collect the loan frames',
    'جمع الإطارات المستعارة',
    '貸出用の額縁を回収',
    'Leihrahmen abholen',
  ),
  (
    'Number the map stops',
    'ترقيم محطات الخريطة',
    'マップの立ち寄り先に番号を振る',
    'Kartenstationen nummerieren',
  ),
  (
    'Count the spare aprons',
    'عدّ المرايل الاحتياطية',
    '予備のエプロンを数える',
    'Ersatzschürzen zählen',
  ),
  (
    'File the installation plan',
    'أرشفة خطة التركيب',
    '設営計画をファイル',
    'Aufbauplan ablegen',
  ),
  (
    'Approve the spine type',
    'اعتماد خط كعب الكتاب',
    '背表紙の書体を承認',
    'Schrift für den Buchrücken freigeben',
  ),
  (
    'Share the class outline',
    'مشاركة مخطط الدرس',
    '講座の概要を共有',
    'Kursübersicht teilen',
  ),
  (
    'Confirm the steward rota',
    'تأكيد مناوبات المشرفين',
    '係員のシフトを確定',
    'Aufsichtsdienstplan bestätigen',
  ),
  (
    'Check the archive dates',
    'مراجعة تواريخ الأرشيف',
    'アーカイブの日付を確認',
    'Archivdaten prüfen',
  ),
  (
    'Print attendance sheets',
    'طباعة أوراق الحضور',
    '出席表を印刷',
    'Anwesenheitslisten drucken',
  ),
  (
    'Return the sample boards',
    'إعادة ألواح العينات',
    'サンプルボードを返却',
    'Musterplatten zurückgeben',
  ),
];
const _notes = <TeamText>[
  (
    'Use the courtyard entrance on the public copy. Check the step-free route with Sam before sending it to print.',
    'أظهر مدخل الفناء في نسخة الزوار. راجع المسار الخالي من الدرج مع سام قبل إرسال الملف للطباعة.',
    '一般向けの版では中庭側の入口を案内してください。印刷に回す前に、段差のないルートをサムさんと確認してください。',
    'Auf der öffentlichen Fassung den Eingang über den Innenhof angeben. Vor dem Druck die stufenlose Route mit Sam prüfen.',
  ),
  (
    'Compare the latest draft with the marked-up copy on the studio table.',
    'قارن المسودة الأخيرة بالنسخة المصححة على طاولة الاستوديو.',
    '最新の原稿を、スタジオの机にある赤字入りの版と照らし合わせてください。',
    'Den neuesten Entwurf mit der korrigierten Fassung auf dem Ateliertisch vergleichen.',
  ),
  (
    'Confirm the details with the teaching team and add them to the shared schedule.',
    'أكّد التفاصيل مع فريق التدريس وأضفها إلى الجدول المشترك.',
    '講師チームと詳細を確認し、共有スケジュールに追加してください。',
    'Die Details mit dem Lehrteam abstimmen und in den gemeinsamen Zeitplan eintragen.',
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
    '週次報告を送る',
    'Wochenbericht verschicken',
  ),
  (
    'Back up the shared drive',
    'نسخ المجلد المشترك احتياطيًا',
    '共有ドライブをバックアップする',
    'Gemeinsames Laufwerk sichern',
  ),
  (
    'Review the timesheets',
    'مراجعة سجلات الوقت',
    'タイムシートを確認する',
    'Stundenzettel prüfen',
  ),
  (
    'Order studio supplies',
    'طلب مستلزمات الاستوديو',
    'スタジオの備品を発注する',
    'Ateliermaterial bestellen',
  ),
  (
    'Check the room bookings',
    'مراجعة حجوزات القاعات',
    '部屋の予約を確認する',
    'Raumbuchungen prüfen',
  ),
  (
    'Tidy the project board',
    'ترتيب لوحة المشروع',
    'プロジェクトボードを整理する',
    'Projektboard aufräumen',
  ),
  (
    'Answer workshop sign-ups',
    'الرد على طلبات التسجيل في الورش',
    'ワークショップの申込みに返信する',
    'Workshop-Anmeldungen beantworten',
  ),
  ('File the receipts', 'حفظ الإيصالات', '領収書を整理する', 'Belege ablegen'),
  (
    'Update the field notes',
    'تحديث الملاحظات الميدانية',
    'フィールドノートを更新する',
    'Feldnotizen aktualisieren',
  ),
  (
    'Plan next week',
    'التخطيط للأسبوع القادم',
    '来週の計画を立てる',
    'Nächste Woche planen',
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
            '段差のないルートを歩いてみました。中庭の入口から始まり、階段の左側を通ります。',
            'Ich bin die stufenlose Route abgelaufen. Sie beginnt an der Hoftür und bleibt links von der Treppe.',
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
            'スタジオにある版に青で印を付けました。',
            'Auf dem Exemplar im Atelier ist sie blau markiert.',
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
            'ありがとう！明日の朝、マップに入れます。',
            'Danke! Ich trage sie morgen früh in den Plan ein.',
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
            '中庭の入口の図面と、階段の踊り場の写真を追加しました。',
            'Ich habe eine Zeichnung der Hoftür und ein Foto vom Treppenabsatz angehängt.',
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
            '第3校も添付しました。ルートは2ページ目です。',
            'Korrektur 3 hängt auch an. Die Route ist auf Seite 2.',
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
            '橋の道は月曜日まで通れません。代わりに運河沿いを歩くルートにできますか？',
            'Der Weg über die Brücke ist bis Montag gesperrt. Kann die Route stattdessen am Kanal entlangführen?',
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
            'シダとコケのキャプションが入れ替わっています。校正紙に書いておきました。',
            'Die Bildunterschriften von Farn und Moos sind vertauscht. Ich habe beide auf dem Korrekturabzug notiert.',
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
            'スタジオマップ_v3.png',
            'atelierplan-v3.png',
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
            '段差のないルート.jpg',
            'stufenlose-route.jpg',
          ),
          2306867,
          'marked_copy',
        ),
        (
          'noor',
          1,
          17 * 60 + 8,
          ('courtyard-door.png', 'باب-الفناء.png', '中庭の入口.png', 'hoftuer.png'),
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
            '階段の踊り場.heic',
            'treppenabsatz.heic',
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
            'スタジオマップ_第3校.pdf',
            'atelierplan-korrektur-3.pdf',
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
