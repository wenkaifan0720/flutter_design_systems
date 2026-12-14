import 'package:hologram_ui/hologram_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Stint's words on the Today screen, in English or Arabic.
class StintWords {
  /// The words for [context]'s locale.
  factory StintWords.of(BuildContext context) =>
      StintWords._(Localizations.localeOf(context).languageCode == 'ar');

  const StintWords._(this.ar);

  /// Whether they are Arabic.
  final bool ar;

  String _t(String en, String a) => ar ? a : en;

  String get today => _t('Today', 'اليوم');
  String get tasks => _t('Tasks', 'المهام');
  String get time => _t('Time', 'الوقت');
  String get settings => _t('Settings', 'الإعدادات');
  String get team => _t('Fieldwork Studio', 'استوديو فيلدورك');
  String get date => _t('FRI · NOV 20', 'الجمعة، ٢٠ نوفمبر');
  String get greeting => _t('Good morning, Maya', 'صباح الخير يا مايا');
  String get running => _t('RUNNING TIMER', 'المؤقّت يعمل');
  String get task1 => _t('Proof the studio map', 'مراجعة خريطة الاستوديو');
  String get task2 => _t('Edit the walking route', 'تحرير مسار المشي');
  String get task3 => _t('Confirm the print workshop', 'تأكيد ورشة الطباعة');
  String get task4 => _t('Send the materials list', 'إرسال قائمة المواد');
  String get task5 => _t('Hang the courtyard signs', 'تعليق لافتات الفناء');
  String get p1 => _t('Open studio', 'الاستوديو المفتوح');
  String get p2 => _t('Field guide', 'الدليل الميداني');
  String get p3 => _t('Workshop series', 'سلسلة الورش');
  String get sep => ar ? '، ' : ' · ';
  String get since => _t('Since 08:18', 'منذ ٠٨:١٨');
  String get clock => _t('01:42:05', '٠١:٤٢:٠٥');
  String get stop => _t('Stop', 'إيقاف');
  String get switchTask => _t('Switch task', 'تبديل المهمة');
  String get switched => _t(
    'Switched to Edit the walking route',
    'تم التبديل إلى تحرير مسار المشي',
  );
  String get newTask => _t('New task', 'مهمة جديدة');
  String get startTimer => _t('Start timer', 'بدء المؤقّت');
  String get search => _t('Search', 'بحث');
  String get more => _t('More', 'المزيد');
  String get openTasks => _t('Open tasks', 'المهام المفتوحة');
  String get openCount => _t('30', '٣٠');
  String get hours => _t('Hours this week', 'ساعات هذا الأسبوع');
  String get hoursValue => _t('15h 45m', '١٥ س ٤٥ د');
  String get plan => _t("Today's plan", 'خطة اليوم');
  String get viewTasks => _t('View all tasks', 'عرض كل المهام');
  String get progress => _t('1 of 3 done', '١ من ٣ مكتملة');
  String get blocks => _t('Time blocks', 'فترات العمل');
  String get seeTime => _t('View timesheet', 'عرض سجل الوقت');
  String get range1 => _t('08:18–now', '٠٨:١٨–الآن');
  String get range2 => _t('07:30–08:10', '٠٧:٣٠–٠٨:١٠');
  String get teamActivity => _t('Team activity', 'نشاط الفريق');
  String get notTracking =>
      _t('Not tracking a task', 'لا توجد مهمة قيد التوقيت');
  String get recent => _t('Recent activity', 'آخر المستجدات');
  String get commands => _t('Commands', 'الأوامر');
  List<String> get days => ar
      ? const ['ن', 'ث', 'ر', 'خ', 'ج', 'س', 'ح']
      : const ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
  List<(String, String)> get people => ar
      ? const [
          ('مايا ريد', 'م'),
          ('سام أوكافور', 'س'),
          ('نور حداد', 'ن'),
          ('إينيز بارك', 'إ'),
        ]
      : const [
          ('Maya Reed', 'MR'),
          ('Sam Okafor', 'SO'),
          ('Noor Haddad', 'NH'),
          ('Inez Park', 'IP'),
        ];

  /// Each teammate's time on their task today, none while not tracking.
  List<String?> get tracked => ar
      ? const ['١:٤٢', '٠:٣٨', null, '٢:٠٥']
      : const ['1:42', '0:38', null, '2:05'];
  List<(IconData, String, String)> get feed => ar
      ? const [
          (LucideIcons.clock, 'إينيز سجّلت ٢ س', 'قبل ١٠ دقائق'),
          (LucideIcons.messageSquare, 'ليو علّق', 'قبل ٢٥ دقيقة'),
          (LucideIcons.play, 'إينيز بدأت', 'قبل ٣٣ دقيقة'),
          (LucideIcons.check, 'إينيز أنهت', 'قبل ساعة'),
        ]
      : const [
          (LucideIcons.clock, 'Inez logged 2h', '10m ago'),
          (LucideIcons.messageSquare, 'Leo commented', '25m ago'),
          (LucideIcons.play, 'Inez started', '33m ago'),
          (LucideIcons.check, 'Inez finished', '1h ago'),
        ];
}
