// A reading now and how it runs: one big figure and what it means, the next hours as a strip, then the days as one shape, the
// amounts as bars and the quiet facts. Its star is RetroDesktopFigureHero with RetroDesktopHourStrip under it. Copy it for anything
// measured through time: weather, power, a tide, a dose. Name the sky's kinds with `RetroDesktopSkyCondition`, or leave the strip out.
import 'package:retro_desktop_ui/retro_desktop_ui.dart';
import 'package:retro_desktop_ui/src/retro_desktop/parts/layout.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class ReadingsPage extends StatelessWidget {
  const ReadingsPage({super.key, this.onOpen});
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    return RetroDesktopScaffold(
      appBar: const RetroDesktopAppBar(title: Text('Right now')),
      body: RetroDesktopDesktop(
        active: 'Right now',
        tiles: [
          RetroDesktopWindowColumn(
            span: 3,
            windows: [
              RetroDesktopWindow(
                title: const Text('Places'),
                icon: const Icon(LucideIcons.mapPin),
                info: const Text('2 places'),
                statusAction: RetroDesktopButton(
                  const Text('Add place'),
                  size: RetroDesktopButtonSize.small,
                  icon: const Icon(LucideIcons.plus),
                  onPressed: onOpen,
                ),
                child: RetroDesktopWell(
                  child: RetroDesktopList(
                    share: true,
                    children: [
                      RetroDesktopListTile(
                        title: const Text('First place'),
                        subtitle: const Text('Showers'),
                        figure: const Text('8°'),
                        leading: const Icon(LucideIcons.cloudRain, size: 18),
                        selected: true,
                        onPressed: onOpen,
                      ),
                      RetroDesktopListTile(
                        title: const Text('Second place'),
                        subtitle: const Text('Cloudy'),
                        figure: const Text('10°'),
                        leading: const Icon(LucideIcons.cloud, size: 18),
                        onPressed: onOpen,
                      ),
                    ],
                  ),
                ),
              ),
              const RetroDesktopWindow(
                title: Text('Details'),
                child: RetroDesktopDescriptionList([
                  RetroDesktopFact(
                    'Wind',
                    '24 km/h',
                    icon: Icon(LucideIcons.wind),
                  ),
                  RetroDesktopFact(
                    'Humidity',
                    '81%',
                    icon: Icon(LucideIcons.droplets),
                  ),
                  RetroDesktopFact(
                    'Pressure',
                    '1,004 hPa',
                    icon: Icon(LucideIcons.gauge),
                  ),
                  RetroDesktopFact(
                    'Visibility',
                    '18 km',
                    icon: Icon(LucideIcons.eye),
                  ),
                ], leaders: true),
              ),
              const RetroDesktopWindow(
                title: Text('Air'),
                icon: Icon(LucideIcons.wind),
                child: RetroDesktopSections(
                  children: [
                    RetroDesktopReadingHead(
                      value: '28',
                      title: Text('Good'),
                      subtitle: Text('Nothing to mention today.'),
                    ),
                    RetroDesktopScaleBar(
                      at: .14,
                      bands: [
                        'Good\n0–50',
                        'Fair\n51–100',
                        'Poor\n101–150',
                        'Bad\n151+',
                      ],
                    ),
                    RetroDesktopDivider.etched(),
                    RetroDesktopPartHead(
                      Text('Last 5 days'),
                      subtitle: Text('index'),
                    ),
                    RetroDesktopDayBars(
                      values: [41, 52, 33, 24, 28],
                      labels: [
                        'Sat\n7',
                        'Sun\n8',
                        'Mon\n9',
                        'Tue\n10',
                        'Wed\n11',
                      ],
                      limit: 50,
                      max: 62,
                    ),
                  ],
                ),
              ),
            ],
          ),
          RetroDesktopWindowColumn(
            span: 9,
            windows: [
              RetroDesktopWindow(
                title: const Text('Right now'),
                icon: const Icon(LucideIcons.mapPin),
                info: const Text('Wed 11 March, 09:20'),
                status: const [
                  Text('High 11° at 13:00'),
                  Text('Low 5° by 21:00'),
                ],
                padding: EdgeInsets.zero,
                child: RetroDesktopColumn(
                  children: [
                    const RetroDesktopFigureHero(
                      value: '8',
                      unit: Text('°'),
                      title: Text('Showers'),
                      subtitle: Text('Clearing by 14:00'),
                      reads: [
                        ('High', '11°', null),
                        ('Low', '4°', null),
                        ('Rain', '6.4', 'mm'),
                      ],
                      summary: 'Showers ease by midday, dry until evening, then rain again.',
                    ),
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        t.desk ? 8 : 7,
                        0,
                        t.desk ? 8 : 7,
                        4,
                      ),
                      child: const RetroDesktopColumn(
                        children: [
                          RetroDesktopPartHead(
                            Text('Next 6 hours'),
                            subtitle: Text('sky, °C, rain %'),
                            isExpanded: true,
                          ),
                          RetroDesktopHourStrip(
                            hours: [
                              RetroDesktopHour(
                                label: 'Now',
                                icon: Icon(LucideIcons.cloudRain),
                                value: 8,
                                reading: '8°',
                                kind: RetroDesktopSkyCondition.rain,
                                share: .6,
                              ),
                              RetroDesktopHour(
                                label: '10',
                                icon: Icon(LucideIcons.cloudDrizzle),
                                value: 9,
                                reading: '9°',
                                kind: RetroDesktopSkyCondition.drizzle,
                                share: .5,
                              ),
                              RetroDesktopHour(
                                label: '11',
                                icon: Icon(LucideIcons.cloud),
                                value: 10,
                                reading: '10°',
                                kind: RetroDesktopSkyCondition.cloud,
                                share: .3,
                              ),
                              RetroDesktopHour(
                                label: '12',
                                icon: Icon(LucideIcons.cloudSun),
                                value: 11,
                                reading: '11°',
                                kind: RetroDesktopSkyCondition.partSun,
                                share: .1,
                              ),
                              RetroDesktopHour(
                                label: '13',
                                icon: Icon(LucideIcons.sun),
                                value: 11,
                                reading: '11°',
                                kind: RetroDesktopSkyCondition.sun,
                              ),
                              RetroDesktopHour(
                                label: '14',
                                icon: Icon(LucideIcons.sun),
                                value: 10,
                                reading: '10°',
                                kind: RetroDesktopSkyCondition.sun,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
            under: const [
              RetroDesktopWindowColumn(
                span: 5,
                windows: [
                  RetroDesktopWindow(
                    title: Text('Five days'),
                    icon: Icon(LucideIcons.calendarDays),
                    info: Text('Low to high, °C'),
                    child: RetroDesktopRangeShape(
                      keyLabel: Text('Rain chance, mm'),
                      dry: Text('dry'),
                      wet: Text('wet'),
                      days: [
                        RetroDesktopDayRange(
                          weekday: 'Today',
                          date: '11',
                          icon: Icon(LucideIcons.cloudRain),
                          low: 4,
                          high: 11,
                          share: .8,
                          amount: '6.4',
                        ),
                        RetroDesktopDayRange(
                          weekday: 'Thu',
                          date: '12',
                          icon: Icon(LucideIcons.cloud),
                          low: 6,
                          high: 10,
                          share: .4,
                          amount: '1.2',
                        ),
                        RetroDesktopDayRange(
                          weekday: 'Fri',
                          date: '13',
                          icon: Icon(LucideIcons.sun),
                          low: 3,
                          high: 9,
                          share: .1,
                          amount: '0',
                        ),
                        RetroDesktopDayRange(
                          weekday: 'Sat',
                          date: '14',
                          icon: Icon(LucideIcons.sun),
                          low: 1,
                          high: 8,
                          amount: '0',
                        ),
                        RetroDesktopDayRange(
                          weekday: 'Sun',
                          date: '15',
                          icon: Icon(LucideIcons.cloudSun),
                          low: 2,
                          high: 9,
                          share: .2,
                          amount: '0.2',
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              RetroDesktopWindowColumn(
                span: 4,
                windows: [
                  RetroDesktopWindow(
                    title: Text('Rain'),
                    icon: Icon(LucideIcons.umbrella),
                    info: Text('Next 12 hours, mm'),
                    infoEnd: Text('3.8 mm'),
                    child: RetroDesktopHatchBars(
                      values: [.8, 1.4, .6, .2, 0, 0, 0, .1, .3, .5, .9, 1.2],
                      max: 1.5,
                      axis: ['1.5', '1.0', '0.5', '0'],
                      labels: [
                        '09',
                        '',
                        '',
                        '12',
                        '',
                        '',
                        '15',
                        '',
                        '',
                        '18',
                        '',
                        '',
                      ],
                      notes: [RetroDesktopBarNote(1, '1.4 at 10:00')],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
