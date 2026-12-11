// Thirty languages in the pixel faces; each line set in its own locale, so
// the theme picks the face, the line height and the fallback for it.
import 'package:pixel_art_ui/pixel_art_ui.dart';

import '../held.dart';

const langs = [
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

Locale _locale(String tag) {
  final parts = tag.split('_');
  return parts.length == 1
      ? Locale(parts[0])
      : Locale.fromSubtags(languageCode: parts[0], scriptCode: parts[1]);
}

const _rtl = {'ar', 'he', 'fa'};

/// The languages sheet.
class LangsSheet extends StatelessWidget {
  /// The sheet.
  const LangsSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final grid = PixelGrid.of(context);
    final c = theme.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SheetTitle(
          'Pixel · 30 languages',
          sub: 'Latin, Greek, Cyrillic, Vietnamese in Pixel Art 10; Arabic, Persian, Hebrew, Thai in the Unifont companion on the same grid; CJK comes as a companion package a locale (here without one, in a platform face); Hindi falls back to a smooth face.',
        ),
        Wrap(
          spacing: grid.art(10),
          runSpacing: grid.art(3),
          children: [
            for (final (tag, name, line) in langs)
              SizedBox(
                width: grid.art(220),
                child: Localizations.override(
                  context: context,
                  locale: _locale(tag),
                  child: Directionality(
                    textDirection: _rtl.contains(tag)
                        ? TextDirection.rtl
                        : TextDirection.ltr,
                    child: PixelTheme(
                      data: theme,
                      child: Builder(
                        builder: (context) {
                          final t = PixelTheme.of(context);
                          return Row(
                            children: [
                              SizedBox(
                                width: grid.art(60),
                                child: PixelText(
                                  name,
                                  style: t.textTheme.caption.copyWith(
                                    color: c.textMuted,
                                  ),
                                  maxLines: 1,
                                ),
                              ),
                              Expanded(
                                child: PixelText(
                                  line,
                                  style: t.textTheme.body.copyWith(
                                    color: c.text,
                                  ),
                                  maxLines: 1,
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
