import 'package:hologram_ui/hologram_ui.dart';

import 'kit.dart';
import 'rows.dart';

/// Row B's pickers and values: the range slider, rating, meter and
/// carousel; the wheel, colour, ruler and dial pickers (`?s=pickers`).
class PickersSheet extends StatefulWidget {
  /// The sheet.
  const PickersSheet({super.key});

  @override
  State<PickersSheet> createState() => _PickersSheetState();
}

class _PickersSheetState extends State<PickersSheet> {
  HologramRangeValues _hours = const HologramRangeValues(8, 17);
  double _stars = 4;
  double _halves = 2.5;
  List<int> _time = const [9, 30];
  List<int> _span = const [1, 45];
  Color _ink = const Color(0xFF2EC9E6);
  double _kg = 72;
  double _heat = 21.5;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final t = theme.textTheme;
    String w(String en, String ar) => say(context, en, ar);
    Widget card(String name, Widget child) => HologramCard(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(name, style: t.bodyStrong),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
    Widget labelled(String name, Widget child, {String? figure}) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                name,
                style: t.caption.copyWith(color: theme.colors.inkMuted),
              ),
            ),
            if (figure != null) Text(figure, style: t.caption),
          ],
        ),
        const SizedBox(height: 4),
        child,
      ],
    );
    String two(int n) => n.toString().padLeft(2, '0');
    final slides = [
      (
        w('Focus this week', 'التركيز هذا الأسبوع'),
        w('14 h 20 m', '١٤ س ٢٠ د'),
      ),
      (w('Longest streak', 'أطول سلسلة'), w('9 days', '٩ أيام')),
      (w('Cards reviewed', 'البطاقات المراجعة'), w('312', '٣١٢')),
    ];
    return SheetPage(
      children: [
        Text(w('Pickers and values', 'المنتقيات والقيم'), style: t.headline),
        const SizedBox(height: 20),
        SheetSection(w('Values', 'القيم'), wrap: false, [
          SheetRows([
            card(
              w('Study hours', 'ساعات الدراسة'),
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  labelled(
                    w('Between', 'بين'),
                    HologramRangeSlider(
                      values: _hours,
                      max: 24,
                      divisions: 24,
                      minGap: 1,
                      startLabel: w('From', 'من'),
                      endLabel: w('To', 'إلى'),
                      onChanged: (v) => setState(() => _hours = v),
                    ),
                    figure: ltr(
                      '${two(_hours.start.round())}:00 – '
                      '${two(_hours.end.round())}:00',
                    ),
                  ),
                  const SizedBox(height: 8),
                  labelled(
                    w('Locked', 'مقفل'),
                    const HologramRangeSlider(
                      values: HologramRangeValues(0.3, 0.7),
                      onChanged: null,
                    ),
                  ),
                ],
              ),
            ),
            card(
              w('Ratings', 'التقييمات'),
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  HologramRating(
                    value: _stars,
                    semanticLabel: w('Your rating', 'تقييمك'),
                    onChanged: (v) => setState(() => _stars = v),
                  ),
                  HologramRating(
                    value: _halves,
                    allowHalf: true,
                    semanticLabel: w('Halves', 'أنصاف'),
                    onChanged: (v) => setState(() => _halves = v),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const HologramRating(
                        value: 3.7,
                        readOnly: true,
                        size: 18,
                        onChanged: null,
                      ),
                      const SizedBox(width: 8),
                      Text(w('3.7 from 212', '٣٫٧ من ٢١٢'), style: t.caption),
                    ],
                  ),
                ],
              ),
            ),
            card(
              w('Meters', 'المقاييس'),
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  labelled(
                    w('Disk used', 'القرص المستخدم'),
                    HologramMeter(
                      value: 0.86,
                      high: 0.8,
                      optimum: 0.2,
                      semanticLabel: w('Disk used', 'القرص المستخدم'),
                    ),
                    figure: ltr('86%'),
                  ),
                  const SizedBox(height: 12),
                  labelled(
                    w('Weekly goal', 'الهدف الأسبوعي'),
                    HologramMeter(
                      value: 0.64,
                      low: 0.5,
                      high: 0.9,
                      optimum: 0.7,
                      semanticLabel: w('Weekly goal', 'الهدف الأسبوعي'),
                    ),
                    figure: ltr('64%'),
                  ),
                  const SizedBox(height: 12),
                  labelled(
                    w('Battery', 'البطارية'),
                    HologramMeter(
                      value: 0.18,
                      low: 0.25,
                      optimum: 0.8,
                      semanticLabel: w('Battery', 'البطارية'),
                    ),
                    figure: ltr('18%'),
                  ),
                  const SizedBox(height: 12),
                  labelled(
                    w('Reading', 'القراءة'),
                    HologramMeter(
                      value: 0.4,
                      semanticLabel: w('Reading', 'القراءة'),
                    ),
                  ),
                ],
              ),
            ),
            card(
              w('Carousel', 'العرض الدوّار'),
              HologramCarousel(
                itemCount: slides.length,
                // A taller frame for larger words.
                aspectRatio: 16 / 9 / MediaQuery.textScalerOf(context).scale(1),
                semanticLabel: w('Highlights', 'أبرز النقاط'),
                itemBuilder: (context, i) => Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(slides[i].$2, style: t.figure),
                      const SizedBox(height: 4),
                      Text(
                        slides[i].$1,
                        style: t.caption.copyWith(color: theme.colors.inkMuted),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ]),
        ]),
        SheetSection(w('Pickers', 'المنتقيات'), wrap: false, [
          SheetRows([
            card(
              w('Wheels', 'العجلات'),
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  labelled(
                    w('Start at', 'البدء عند'),
                    HologramWheelPicker(
                      semanticLabel: w('Start at', 'البدء عند'),
                      visibleItemCount: 3,
                      columns: [
                        HologramWheelColumn(
                          itemCount: 24,
                          itemLabel: two,
                          semanticLabel: w('Hour', 'الساعة'),
                        ),
                        HologramWheelColumn(
                          itemCount: 60,
                          itemLabel: two,
                          semanticLabel: w('Minute', 'الدقيقة'),
                        ),
                      ],
                      selection: _time,
                      onChanged: (s) => setState(() => _time = s),
                    ),
                  ),
                  const SizedBox(height: 12),
                  labelled(
                    w('Session', 'الجلسة'),
                    HologramWheelPicker(
                      semanticLabel: w('Session', 'الجلسة'),
                      visibleItemCount: 3,
                      columns: [
                        HologramWheelColumn(
                          itemCount: 5,
                          itemLabel: (i) => w('$i h', '$i س'),
                          semanticLabel: w('Hours', 'الساعات'),
                        ),
                        HologramWheelColumn(
                          itemCount: 4,
                          itemLabel: (i) => w('${i * 15} m', '${i * 15} د'),
                          semanticLabel: w('Minutes', 'الدقائق'),
                          isItemEnabled: (i) => i != 0 || _span[0] != 0,
                        ),
                      ],
                      selection: [_span[0], _span[1] ~/ 15],
                      onChanged: (s) =>
                          setState(() => _span = [s[0], s[1] * 15]),
                    ),
                  ),
                ],
              ),
            ),
            card(
              w('Colour', 'اللون'),
              HologramColorPicker(
                value: _ink,
                showAlpha: true,
                onChanged: (c) => setState(() => _ink = c),
              ),
            ),
            card(
              w('Ruler', 'المسطرة'),
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  HologramRulerPicker(
                    value: _kg,
                    min: 30,
                    max: 200,
                    semanticLabel: w('Weight', 'الوزن'),
                    format: (v, words) => w(
                      '${words.formatDecimal(v)} kg',
                      '${words.formatDecimal(v)} كغ',
                    ),
                    onChanged: (v) => setState(() => _kg = v),
                  ),
                  const SizedBox(height: 16),
                  HologramRulerPicker(
                    value: 40,
                    semanticLabel: w('Locked', 'مقفل'),
                    onChanged: null,
                  ),
                ],
              ),
            ),
            card(
              w('Dial', 'القرص'),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  HologramDialPicker(
                    value: _heat,
                    min: 10,
                    max: 30,
                    step: 0.5,
                    semanticLabel: w('Room heat', 'حرارة الغرفة'),
                    format: (v, words) => '${words.formatDecimal(v)}°',
                    onChanged: (v) => setState(() => _heat = v),
                  ),
                  HologramDialPicker(
                    value: 40,
                    size: 104,
                    semanticLabel: w('Locked', 'مقفل'),
                    onChanged: null,
                  ),
                ],
              ),
            ),
          ]),
        ]),
      ],
    );
  }
}
