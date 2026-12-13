import 'dart:math' as math;

import 'package:hologram_ui/hologram_ui.dart';

import 'kit.dart';
import 'rows.dart';

/// Row B's charts, each in its states: `?s=charts` (with `day`, `preset`,
/// `lang=ar`, `ts=2` as the gallery takes them).
class ChartsSheet extends StatelessWidget {
  /// The sheet.
  const ChartsSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final t = HologramTheme.of(context).textTheme;
    String w(String en, String ar) => say(context, en, ar);
    // A figure in the reader's digits.
    String digits(String s) => w(
      s,
      String.fromCharCodes([
        for (final d in s.codeUnits)
          d == 0x2E ? 0x066B : (d >= 0x30 && d <= 0x39 ? 0x0660 + d - 0x30 : d),
      ]),
    );
    String n(int i) => digits('$i');
    // Under a week's bars, the days as short as the room asks: three
    // letters in English, the one-letter forms in Arabic.
    final days = [
      w('Mon', 'ن'),
      w('Tue', 'ث'),
      w('Wed', 'ر'),
      w('Thu', 'خ'),
      w('Fri', 'ج'),
      w('Sat', 'س'),
      w('Sun', 'ح'),
    ];
    final weekdays = [
      w('Mon', 'الإثنين'),
      w('Tue', 'الثلاثاء'),
      w('Wed', 'الأربعاء'),
      w('Thu', 'الخميس'),
      w('Fri', 'الجمعة'),
    ];
    final h = HologramChartValueFormat(suffix: w(' h', ' س'));
    Widget card(String name, Widget child) => HologramCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(name, style: t.heading),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
    // A row of the sparklines card: what it follows, its figure, its week.
    Widget trend(
      String name,
      String figure,
      List<double> week,
      String said, {
      bool area = false,
    }) => Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: t.caption),
              Text(figure, style: t.bodyStrong),
            ],
          ),
        ),
        const SizedBox(width: 12),
        HologramSparkline(
          values: week,
          width: 96,
          height: 28,
          area: area,
          semanticLabel: said,
        ),
      ],
    );
    return SheetPage(
      children: [
        Text(w('Charts', 'الرسوم البيانية'), style: t.headline),
        const SizedBox(height: 20),
        SheetSection(w('Bars and lines', 'الأعمدة والخطوط'), wrap: false, [
          SheetRows([
            card(
              w('Hours by day', 'الساعات حسب اليوم'),
              HologramBarChart(
                semanticLabel: w('Hours by day', 'الساعات حسب اليوم'),
                labels: days,
                valueFormat: h,
                series: [
                  HologramChartSeries(w('Hours', 'الساعات'), const [
                    6.5,
                    7.25,
                    4,
                    8,
                    5.5,
                    0,
                    null,
                  ]),
                ],
              ),
            ),
            card(
              w('Billable and not', 'المفوترة وغيرها'),
              HologramBarChart(
                semanticLabel: w(
                  'Billable hours by day',
                  'الساعات المفوترة حسب اليوم',
                ),
                labels: weekdays,
                valueFormat: h,
                series: [
                  HologramChartSeries(w('Billable', 'مفوترة'), const [
                    5,
                    6,
                    2.5,
                    7,
                    4,
                  ]),
                  HologramChartSeries(w('Internal', 'داخلية'), const [
                    1.5,
                    1.25,
                    1.5,
                    1,
                    1.5,
                  ]),
                ],
              ),
            ),
            card(
              w('Focus by week', 'التركيز حسب الأسبوع'),
              HologramLineChart(
                semanticLabel: w(
                  'Focus hours by week',
                  'ساعات التركيز أسبوعيًا',
                ),
                labels: [for (var i = 1; i <= 8; i++) w('W$i', 'أ${n(i)}')],
                valueFormat: h,
                series: [
                  HologramChartSeries(w('This year', 'هذا العام'), const [
                    22,
                    26,
                    24,
                    31,
                    29,
                    34,
                    31,
                    36,
                  ]),
                  HologramChartSeries(w('Last year', 'العام الماضي'), const [
                    18,
                    21,
                    25,
                    22,
                    24,
                    23,
                    null,
                    27,
                  ]),
                ],
              ),
            ),
            card(
              w('Tracked this month', 'المسجّل هذا الشهر'),
              HologramAreaChart(
                semanticLabel: w(
                  'Hours tracked by day this month',
                  'الساعات المسجّلة يوميًا هذا الشهر',
                ),
                labels: [for (var i = 1; i <= 30; i++) n(i)],
                valueFormat: h,
                series: [
                  HologramChartSeries(w('Hours', 'الساعات'), [
                    for (var i = 0; i < 30; i++)
                      i % 7 > 4
                          ? 0.5 + (i % 3) * 0.4
                          // Tenths of an hour, as a tracker keeps them.
                          : ((5 + 2.5 * math.sin(i / 3) + (i % 4) * 0.5) * 10)
                                    .round() /
                                10,
                  ]),
                ],
              ),
            ),
            card(
              w('Hours by project', 'الساعات حسب المشروع'),
              HologramBarChart(
                semanticLabel: w('Hours by project', 'الساعات حسب المشروع'),
                horizontal: true,
                labels: [
                  w('Studio', 'الاستوديو'),
                  w('Website', 'الموقع'),
                  w('Mobile app', 'تطبيق الجوال'),
                  w('Admin', 'الإدارة'),
                ],
                valueFormat: h,
                series: [
                  HologramChartSeries(w('Hours', 'الساعات'), const [
                    14,
                    9.5,
                    6,
                    2,
                  ]),
                ],
              ),
            ),
            card(
              w('Session length and focus', 'طول الجلسة والتركيز'),
              HologramScatterChart(
                semanticLabel: w(
                  'Focus score by session length',
                  'درجة التركيز حسب طول الجلسة',
                ),
                series: [
                  HologramScatterSeries(w('Mornings', 'الصباح'), const [
                    (0.5, 42),
                    (1, 58),
                    (1.5, 66),
                    (2, 74),
                    (2.5, 71),
                    (3, 80),
                  ]),
                  HologramScatterSeries(w('Afternoons', 'بعد الظهر'), const [
                    (0.5, 35),
                    (1, 44),
                    (1.25, 52),
                    (2, 55),
                    (2.75, 61),
                    (3.5, 57),
                  ]),
                ],
                formatX: (x) => w('${_trim(x)} h', '${digits(_trim(x))} س'),
                valueFormat: const HologramChartValueFormat(
                  suffix: '%',
                  fractionDigits: 0,
                ),
              ),
            ),
          ]),
        ]),
        SheetSection(w('Shares and goals', 'الحصص والأهداف'), wrap: false, [
          SheetRows([
            card(
              w('Week by project', 'الأسبوع حسب المشروع'),
              HologramDonutChart(
                semanticLabel: w(
                  'Hours this week by project',
                  'ساعات هذا الأسبوع حسب المشروع',
                ),
                centerLabel: w('this week', 'هذا الأسبوع'),
                valueFormat: h,
                slices: [
                  HologramChartSlice(w('Studio', 'الاستوديو'), 14),
                  HologramChartSlice(w('Website', 'الموقع'), 9.5),
                  HologramChartSlice(w('Mobile app', 'تطبيق الجوال'), 6),
                  HologramChartSlice(w('Admin', 'الإدارة'), 2),
                ],
              ),
            ),
            card(
              w('Goals', 'الأهداف'),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  HologramGauge(
                    value: 78,
                    max: 100,
                    label: w('Week goal', 'هدف الأسبوع'),
                    semanticLabel: w('Week goal', 'هدف الأسبوع'),
                    valueFormat: const HologramChartValueFormat(
                      suffix: '%',
                      fractionDigits: 0,
                    ),
                  ),
                  HologramGauge(
                    value: 52,
                    max: 60,
                    high: 45,
                    optimum: 30,
                    label: w('Hours', 'الساعات'),
                    semanticLabel: w('Hours this week', 'ساعات هذا الأسبوع'),
                    valueFormat: h,
                  ),
                ],
              ),
            ),
            card(
              w('Focus hours', 'ساعات التركيز'),
              HologramHeatmap(
                semanticLabel: w(
                  'Focus minutes by weekday and hour',
                  'دقائق التركيز حسب اليوم والساعة',
                ),
                rowLabels: weekdays,
                columnLabels: [for (var i = 8; i < 18; i++) n(i)],
                valueFormat: HologramChartValueFormat(suffix: w(' min', ' د')),
                values: [
                  for (var r = 0; r < 5; r++)
                    [
                      for (var col = 0; col < 10; col++)
                        r == 4 && col > 7
                            ? null
                            : ((math.sin(r * 1.7 + col * 0.9) + 1) * 30)
                                  .roundToDouble(),
                    ],
                ],
              ),
            ),
          ]),
        ]),
        SheetSection(w('Figures', 'الأرقام'), wrap: false, [
          SheetRows([
            HologramStat(
              label: w('Focus time', 'وقت التركيز'),
              value: w(ltr('31 h 20 m'), '٣١ س ٢٠ د'),
              change: w('8%', '٨٪'),
              trend: HologramStatTrend.up,
              comparison: w('vs last week', 'عن الأسبوع الماضي'),
              history: const [24, 27, 26, 29, 28, 31],
            ),
            HologramStat(
              label: w('Overtime', 'العمل الإضافي'),
              value: w(ltr('3 h 5 m'), '٣ س ٥ د'),
              change: w(ltr('40 m'), '٤٠ د'),
              trend: HologramStatTrend.up,
              increaseIsPositive: false,
              comparison: w('vs last week', 'عن الأسبوع الماضي'),
              footnote: w(
                'Over 40 h counts as overtime',
                'ما زاد على ٤٠ ساعة يُحسب عملًا إضافيًا',
              ),
            ),
            card(
              w('Sparklines', 'خطوط مصغّرة'),
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  trend(
                    w('Deep work', 'العمل العميق'),
                    w(ltr('5.2 h a day'), '٥٫٢ س يوميًا'),
                    const [3, 5, 4, 8, 7, 9, 8],
                    w(
                      'Deep work rising this week',
                      'العمل العميق يرتفع هذا الأسبوع',
                    ),
                  ),
                  const SizedBox(height: 14),
                  trend(
                    w('Meetings', 'الاجتماعات'),
                    w(ltr('1.4 h a day'), '١٫٤ س يوميًا'),
                    const [9, 7, 8, 5, 6, 4, 3],
                    w(
                      'Meetings falling this week',
                      'الاجتماعات تنخفض هذا الأسبوع',
                    ),
                    area: true,
                  ),
                  const SizedBox(height: 14),
                  trend(
                    w('Breaks', 'الاستراحات'),
                    w(ltr('35 m a day'), '٣٥ د يوميًا'),
                    const [4, 4, 5, 4, 5, 5, 4],
                    w(
                      'Breaks steady this week',
                      'الاستراحات ثابتة هذا الأسبوع',
                    ),
                  ),
                ],
              ),
            ),
            card(
              w('Nothing yet', 'لا شيء بعد'),
              HologramLineChart(
                semanticLabel: w('Hours by day', 'الساعات حسب اليوم'),
                labels: days,
                height: 140,
                emptyLabel: w('No hours tracked', 'لم تُسجَّل ساعات بعد'),
                series: [
                  HologramChartSeries(w('Hours', 'الساعات'), const [
                    null,
                    null,
                    null,
                    null,
                    null,
                    null,
                    null,
                  ]),
                ],
              ),
            ),
          ]),
        ]),
      ],
    );
  }
}

// A figure with no trailing zeros: 1.5, 2, 2.75.
String _trim(double x) => x == x.roundToDouble()
    ? '${x.round()}'
    : '$x'.replaceFirst(RegExp(r'0+$'), '');
