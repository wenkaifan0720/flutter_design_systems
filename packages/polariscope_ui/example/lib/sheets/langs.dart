import 'package:polariscope_ui/polariscope_ui.dart';

import 'common.dart';

const _langs = [
  ('en', 'English', 'Good morning, Maya. Save'),
  ('de', 'Deutsch', 'Guten Morgen, Maya. Speichern'),
  ('fr', 'Français', 'Bonjour, Maya. Enregistrer'),
  ('es', 'Español', 'Buenos días, Maya. Guardar'),
  ('pt', 'Português', 'Bom dia, Maya. Salvar'),
  ('it', 'Italiano', 'Buongiorno, Maya. Salva'),
  ('nl', 'Nederlands', 'Goedemorgen, Maya. Opslaan'),
  ('sv', 'Svenska', 'God morgon, Maya. Spara'),
  ('da', 'Dansk', 'Godmorgen, Maya. Gem'),
  ('nb', 'Norsk', 'God morgen, Maya. Lagre'),
  ('fi', 'Suomi', 'Hyvää huomenta, Maya. Tallenna'),
  ('pl', 'Polski', 'Dzień dobry, Maju. Zapisz'),
  ('cs', 'Čeština', 'Dobré ráno, Mayo. Uložit'),
  ('hu', 'Magyar', 'Jó reggelt, Maya. Mentés'),
  ('ro', 'Română', 'Bună dimineața, Maya. Salvează'),
  ('tr', 'Türkçe', 'Günaydın, Maya. Kaydet'),
  ('vi', 'Tiếng Việt', 'Chào buổi sáng, Maya. Lưu'),
  ('id', 'Bahasa Indonesia', 'Selamat pagi, Maya. Simpan'),
  ('ru', 'Русский', 'Доброе утро, Майя. Сохранить'),
  ('uk', 'Українська', 'Доброго ранку, Майє. Зберегти'),
  ('el', 'Ελληνικά', 'Καλημέρα, Μάγια. Αποθήκευση'),
  ('ja', '日本語', 'おはようございます、マヤさん。保存'),
  ('zh', '简体中文', '早上好，玛雅。保存'),
  ('zh_Hant', '繁體中文', '早安，瑪雅。儲存'),
  ('ko', '한국어', '좋은 아침이에요, 마야. 저장'),
  ('ar', 'العربية', 'صباح الخير يا مايا. حفظ'),
  ('he', 'עברית', 'בוקר טוב, מאיה. שמירה'),
  ('hi', 'हिन्दी', 'सुप्रभात, माया। सहेजें'),
  ('th', 'ไทย', 'อรุณสวัสดิ์ มายา บันทึก'),
  ('fa', 'فارسی', 'صبح بخیر مایا. ذخیره'),
];

const _rtl = {'ar', 'he', 'fa'};

Locale _locale(String tag) {
  final parts = tag.split('_');
  return parts.length == 1
      ? Locale(parts[0])
      : Locale.fromSubtags(languageCode: parts[0], scriptCode: parts[1]);
}

/// The words a right-to-left panel shows, in its language.
typedef _Words = ({
  String title,
  String project,
  String hint,
  String save,
  String cancel,
  String billable,
  String reminders,
  String day,
  String week,
  String month,
  String task,
  String due,
  String hours,
});

const _arabic = (
  title: 'العنوان',
  project: 'المشروع',
  hint: 'على ماذا تعمل؟',
  save: 'حفظ',
  cancel: 'إلغاء',
  billable: 'قابل للفوترة',
  reminders: 'التذكيرات',
  day: 'يوم',
  week: 'أسبوع',
  month: 'شهر',
  task: 'مراجعة خريطة الاستوديو',
  due: 'مستحقة اليوم، ٤ مهام',
  hours: '١٥ س ٤٥ د',
);

const _hebrew = (
  title: 'כותרת',
  project: 'פרויקט',
  hint: 'על מה את עובדת?',
  save: 'שמירה',
  cancel: 'ביטול',
  billable: 'לחיוב',
  reminders: 'תזכורות',
  day: 'יום',
  week: 'שבוע',
  month: 'חודש',
  task: 'הגהת מפת הסטודיו',
  due: '4 משימות להיום',
  hours: '15 ש׳ 45 ד׳',
);

/// Thirty languages in Polariscope's type, and the parts right to left in
/// Arabic and Hebrew (`#/langs`).
class LangsSheet extends StatelessWidget {
  const LangsSheet({super.key});

  @override
  Widget build(BuildContext context) => SheetPage(
    groups: [
      SheetGroup(
        title: 'Thirty languages',
        width: 460,
        children: [
          PolariscopeCard(
            child: Column(
              children: [
                for (final (tag, name, line) in _langs)
                  _Line(tag: tag, name: name, line: line),
              ],
            ),
          ),
        ],
      ),
      const SheetGroup(
        title: 'Arabic, right to left',
        children: [_Panel(tag: 'ar', words: _arabic)],
      ),
      const SheetGroup(
        title: 'Hebrew, right to left',
        children: [_Panel(tag: 'he', words: _hebrew)],
      ),
    ],
  );
}

/// [child] in [tag]'s locale and direction.
Widget _inLocale(BuildContext context, String tag, Widget child) =>
    Localizations.override(
      context: context,
      locale: _locale(tag),
      child: Directionality(
        textDirection: _rtl.contains(tag)
            ? TextDirection.rtl
            : TextDirection.ltr,
        child: child,
      ),
    );

class _Line extends StatelessWidget {
  const _Line({required this.tag, required this.name, required this.line});

  final String tag;
  final String name;
  final String line;

  @override
  Widget build(BuildContext context) {
    final t = PolariscopeTheme.of(context);
    return _inLocale(
      context,
      tag,
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            SizedBox(
              width: 120,
              child: Text(
                name,
                style: t.textTheme.caption.copyWith(color: t.colors.inkSoft),
                maxLines: 1,
              ),
            ),
            Expanded(child: Text(line, style: t.textTheme.body, maxLines: 1)),
          ],
        ),
      ),
    );
  }
}

class _Panel extends StatefulWidget {
  const _Panel({required this.tag, required this.words});

  final String tag;
  final _Words words;

  @override
  State<_Panel> createState() => _PanelState();
}

class _PanelState extends State<_Panel> {
  bool _billable = true;
  bool _reminders = true;
  int _period = 1;
  double _volume = 0.35;

  @override
  Widget build(BuildContext context) {
    final w = widget.words;
    return _inLocale(
      context,
      widget.tag,
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PolariscopeTextField(label: w.title, hintText: w.hint),
          const SizedBox(height: 12),
          PolariscopeSegmentedButton<int>(
            options: [
              PolariscopeToggleOption(value: 0, label: w.day),
              PolariscopeToggleOption(value: 1, label: w.week),
              PolariscopeToggleOption(value: 2, label: w.month),
            ],
            value: _period,
            expanded: true,
            onChanged: (v) => setState(() => _period = v),
          ),
          const SizedBox(height: 12),
          PolariscopeCheckbox(
            value: _billable,
            label: Text(w.billable),
            onChanged: (v) => setState(() => _billable = v ?? false),
          ),
          const SizedBox(height: 8),
          PolariscopeSwitch(
            value: _reminders,
            label: Text(w.reminders),
            onChanged: (v) => setState(() => _reminders = v),
          ),
          const SizedBox(height: 12),
          PolariscopeSlider(
            value: _volume,
            semanticLabel: w.reminders,
            onChanged: (v) => setState(() => _volume = v),
          ),
          const SizedBox(height: 12),
          PolariscopeCard(
            padding: const EdgeInsets.all(6),
            child: Column(
              children: [
                PolariscopeListTile(
                  leading: const PolariscopeIcon(PolariscopeIcons.timer),
                  title: Text(w.task),
                  subtitle: Text(w.project),
                  trailing: Text(w.hours),
                  selected: true,
                  onTap: () {},
                ),
                PolariscopeListTile(
                  leading: const PolariscopeIcon(PolariscopeIcons.list),
                  title: Text(w.due),
                  trailing: const PolariscopeIcon(PolariscopeIcons.chevronEnd),
                  onTap: () {},
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: PolariscopeButton(
                  onPressed: () {},
                  child: Text(w.cancel),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: PolariscopeButton.primary(
                  icon: const PolariscopeIcon(PolariscopeIcons.check),
                  onPressed: () {},
                  child: Text(w.save),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
