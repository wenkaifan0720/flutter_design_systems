import 'package:streamline_ui/streamline_ui.dart';

/// The gallery's pickers, dates, tables and charts.
class Instruments extends StatefulWidget {
  /// The sections.
  const Instruments({super.key});

  @override
  State<Instruments> createState() => _InstrumentsState();
}

@immutable
class _Train {
  const _Train(this.number, this.to, this.leaves, this.fare, [this.key]);

  final String number;
  final String to;
  final String leaves;
  final double fare;

  /// [to] as it sorts, where its letters have accents.
  final String? key;
}

const _trains = [
  _Train('IC 121', 'Porto', '10:40', 31.5),
  _Train('AP 184', 'Faro', '11:05', 24),
  _Train('IR 803', 'Coimbra', '11:30', 18.25),
  _Train('IC 523', 'Braga', '12:15', 33),
  _Train('IR 611', 'Évora', '13:20', 12.75, 'Evora'),
];

const _week = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

StreamlineChartSeries _series(String label, List<double?> values) =>
    StreamlineChartSeries(
      label: label,
      points: [
        for (final (i, v) in values.indexed)
          StreamlineChartPoint(i.toDouble(), v),
      ],
    );

final _express = StreamlineChartSeries(
  label: 'Express',
  points: [
    for (final (km, late) in const [
      (120.0, 4.0),
      (180.0, 2.0),
      (214.0, 7.0),
      (260.0, 5.0),
      (310.0, 9.0),
      (338.0, 6.0),
      (402.0, 12.0),
      (455.0, 8.0),
    ])
      StreamlineChartPoint(km, late),
  ],
);

final _stopping = StreamlineChartSeries(
  label: 'Stopping',
  points: [
    for (final (km, late) in const [
      (24.0, 3.0),
      (40.0, 6.0),
      (66.0, 5.0),
      (88.0, 11.0),
      (110.0, 9.0),
      (150.0, 14.0),
      (196.0, 13.0),
    ])
      StreamlineChartPoint(km, late),
  ],
);

// Departures from 6 to 21 o'clock, by day.
const _departures = <List<double?>>[
  [2, 6, 9, 7, 4, 3, 4, 5, 4, 4, 6, 9, 8, 5, 3, 1],
  [2, 6, 9, 7, 4, 3, 4, 4, 4, 5, 7, 9, 8, 5, 2, 1],
  [2, 6, 10, 7, 4, 3, 4, 5, 4, 4, 6, 10, 8, 5, 3, 1],
  [2, 6, 9, 7, 4, 3, 5, 5, 4, 5, 7, 9, 9, 6, 3, 2],
  [2, 6, 9, 7, 5, 4, 5, 6, 6, 8, 11, 12, 10, 8, 5, 3],
  [0, 2, 3, 5, 6, 6, 5, 5, 4, 4, 5, 5, 4, 3, 2, 1],
  [0, 0, 1, 3, 4, 5, 5, 4, 4, 5, 6, 7, 5, 4, 2, 0],
];

const _liveries = [
  StreamlineSwatch(color: Color(0xFFA6262B), label: 'Signal red'),
  StreamlineSwatch(color: Color(0xFFC9791A), label: 'Amber'),
  StreamlineSwatch(color: Color(0xFFE9D9A8), label: 'Custard'),
  StreamlineSwatch(color: Color(0xFF2F6B5E), label: 'Coach green'),
  StreamlineSwatch(color: Color(0xFF2E4E8C), label: 'Night blue'),
  StreamlineSwatch(color: Color(0xFF23272E), label: 'Coal'),
];

final _today = DateTime(2026, 11, 20);

class _InstrumentsState extends State<Instruments> {
  DateTime? day = DateTime(2026, 11, 12);
  StreamlineDateRange? stay = StreamlineDateRange(
    start: DateTime(2026, 11, 10),
    end: DateTime(2026, 11, 19),
  );
  double cabin = 21;
  double volume = 35;
  List<int> time = [10, 40];
  int city = 2;
  double weight = 72;
  Color livery = const Color(0xFF2F6B5E);
  Color glass = const Color(0xB3C9791A);
  DateTime? boards = DateTime(2026, 11, 12, 10, 25);
  StreamlineTimeOfDay? leaves = const StreamlineTimeOfDay(hour: 10, minute: 40);
  DateTime? born = DateTime(1934, 5, 26);
  StreamlineTimeOfDay? wake;
  DateTime? period = DateTime(2026, 11);
  RawTimeRange? shift = const RawTimeRange(
    StreamlineTimeOfDay(hour: 22, minute: 0),
    StreamlineTimeOfDay(hour: 6, minute: 0),
  );
  bool sentAgain = false;

  late final trains =
      StreamlineDataTableController<_Train>(
          rows: _trains,
          rowKey: (t) => t.number,
          columns: [
            const StreamlineDataColumn(id: 'number', label: 'Train'),
            StreamlineDataColumn(
              id: 'to',
              label: 'To',
              sortKey: (t) => t.key ?? t.to,
            ),
            StreamlineDataColumn(
              id: 'leaves',
              label: 'Leaves',
              sortKey: (t) => t.leaves,
            ),
            StreamlineDataColumn(
              id: 'fare',
              label: 'Fare',
              numeric: true,
              sortKey: (t) => t.fare,
            ),
          ],
        )
        ..sort('leaves')
        ..toggle(_trains[1]);

  @override
  void dispose() {
    trains.dispose();
    super.dispose();
  }

  Widget section(String title, List<Widget> children) {
    final theme = StreamlineTheme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 34),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            theme.textTheme.caps(title, Localizations.maybeLocaleOf(context)),
            style: theme.textTheme.overline,
          ),
          const SizedBox(height: 14),
          Wrap(spacing: 22, runSpacing: 22, children: children),
        ],
      ),
    );
  }

  // [width] at most, or the whole page's on a phone.
  Widget wide(double width, Widget child) => ConstrainedBox(
    constraints: BoxConstraints(
      maxWidth: MediaQuery.sizeOf(context).width < 600
          ? double.infinity
          : width,
    ),
    child: child,
  );

  Widget table() => StreamlineDataTable<_Train>(
    controller: trains,
    flexOf: (c) => c.id == 'to' ? 2 : 1,
    cellBuilder: (context, t, column) => Text(switch (column.id) {
      'number' => t.number,
      'to' => t.to,
      'leaves' => t.leaves,
      _ => '€${t.fare.toStringAsFixed(2)}',
    }),
  );

  StreamlineCalendar calendar({bool on = true}) => StreamlineCalendar(
    firstDate: DateTime(2026),
    lastDate: DateTime(2027, 12, 31),
    currentDate: _today,
    selectedDate: day,
    selectableDayPredicate: (d) => d.weekday != DateTime.sunday,
    onDateChanged: on ? (d) => setState(() => day = d) : null,
  );

  Widget dial(double size, {bool on = true}) => StreamlineDialPicker(
    value: cabin,
    min: 16,
    max: 28,
    step: 0.5,
    size: size,
    format: (v, l) => '${l.formatDecimal(v)}°',
    onChanged: on ? (v) => setState(() => cabin = v) : null,
    semanticLabel: 'Cabin temperature',
  );

  Widget ruler({bool on = true}) => StreamlineRulerPicker(
    value: weight,
    min: 30,
    max: 200,
    format: (v, l) => '${l.formatDecimal(v)} kg',
    onChanged: on ? (v) => setState(() => weight = v) : null,
    semanticLabel: 'Trunk weight',
  );

  String two(int i) => '$i'.padLeft(2, '0');

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      section('Calendar', [
        calendar(),
        StreamlineCalendar.range(
          firstDate: DateTime(2026),
          lastDate: DateTime(2027, 12, 31),
          currentDate: _today,
          selectedRange: stay,
          onRangeChanged: (r) => setState(() => stay = r),
        ),
        calendar(on: false),
      ]),
      section('Data table', [wide(620, table())]),
      section('Bar and line charts', [
        wide(
          470,
          StreamlineBarChart(
            semanticLabel: 'Trains run this week',
            categories: _week,
            highlightedIndex: 4,
            series: [
              _series('Trains', [42, 38, 45, 51, 47, 0, null]),
            ],
          ),
        ),
        wide(
          470,
          StreamlineBarChart(
            semanticLabel: 'Seats sold by class',
            categories: _week,
            series: [
              _series('Economy', [320, 410, 380, 440, 520, 290, 210]),
              _series('First', [80, 120, 95, 130, 180, 60, 40]),
            ],
          ),
        ),
        wide(
          470,
          StreamlineLineChart(
            semanticLabel: 'Passengers this week',
            categories: _week,
            series: [
              _series('Northbound', [320, 410, 380, 440, 520, 390, 310]),
              _series('Southbound', [280, 300, 350, 330, 410, 450, 360]),
              _series('Coast line', [140, 190, 170, 210, 260, 300, 240]),
            ],
          ),
        ),
        wide(
          470,
          StreamlineCard(
            child: StreamlineLineChart(
              semanticLabel: 'Cabin temperature',
              height: 200,
              categories: _week,
              series: [
                _series('Cabin', [19, 20.5, 21, 20, 22.5, 21.5, 21]),
              ],
            ),
          ),
        ),
      ]),
      section('Dial picker', [
        dial(180),
        StreamlineDialPicker(
          value: volume,
          size: 220,
          step: 5,
          tickCount: 10,
          onChanged: (v) => setState(() => volume = v),
          semanticLabel: 'Volume',
        ),
        dial(130),
        dial(180, on: false),
        StreamlineCard(child: dial(180)),
      ]),
      section('Wheel picker', [
        wide(
          240,
          // A clock's hours stand left of its minutes in every language.
          Directionality(
            textDirection: TextDirection.ltr,
            child: StreamlineWheelPicker(
              semanticLabel: 'Departure time',
              columns: [
                StreamlineWheelColumn(
                  itemCount: 24,
                  itemLabel: two,
                  looping: true,
                  semanticLabel: 'Hour',
                ),
                StreamlineWheelColumn(
                  itemCount: 60,
                  itemLabel: two,
                  looping: true,
                  semanticLabel: 'Minute',
                ),
              ],
              selection: time,
              onChanged: (s) => setState(() => time = s),
            ),
          ),
        ),
        wide(
          260,
          StreamlineCard(
            child: StreamlineWheelPicker(
              visibleItemCount: 3,
              semanticLabel: 'City',
              columns: [
                StreamlineWheelColumn(
                  itemCount: 5,
                  itemLabel: (i) => const [
                    'Lisbon',
                    'Porto',
                    'Seville',
                    'Marseille',
                    'Genoa',
                  ][i],
                ),
              ],
              selection: [city],
              onChanged: (s) => setState(() => city = s.single),
            ),
          ),
        ),
        wide(
          200,
          StreamlineWheelPicker(
            semanticLabel: 'Minutes',
            columns: [
              StreamlineWheelColumn(itemCount: 60, itemLabel: (i) => '$i'),
            ],
            selection: const [12],
            onChanged: null,
          ),
        ),
      ]),
      section('Ruler picker', [
        wide(380, ruler()),
        wide(380, StreamlineCard(child: ruler())),
        wide(260, ruler(on: false)),
      ]),
      section('Colour picker', [
        wide(
          340,
          StreamlineCard(
            child: StreamlineColorPicker(
              value: livery,
              swatches: _liveries,
              onChanged: (c) => setState(() => livery = c),
            ),
          ),
        ),
        wide(
          300,
          StreamlineColorPicker(
            value: glass,
            showAlpha: true,
            onChanged: (c) => setState(() => glass = c),
          ),
        ),
      ]),
      section('Date and time pickers', [
        wide(
          280,
          StreamlineDatePicker(
            label: 'Departs',
            value: day,
            hintText: 'Choose a day',
            firstDate: DateTime(2026),
            lastDate: DateTime(2027, 12, 31),
            currentDate: _today,
            clearable: true,
            selectableDayPredicate: (d) => d.weekday != DateTime.sunday,
            onChanged: (d) => setState(() => day = d),
          ),
        ),
        wide(
          340,
          StreamlineDateRangePicker(
            label: 'Stay',
            value: stay,
            firstDate: DateTime(2026),
            lastDate: DateTime(2027, 12, 31),
            currentDate: _today,
            onChanged: (r) => setState(() => stay = r),
          ),
        ),
        wide(
          340,
          StreamlineDateTimePicker(
            label: 'Boards',
            value: boards,
            hintText: 'Day and time',
            firstDate: DateTime(2026),
            lastDate: DateTime(2027, 12, 31),
            currentDate: _today,
            minuteStep: 5,
            onChanged: (d) => setState(() => boards = d),
          ),
        ),
        wide(
          280,
          StreamlineTimePicker(
            label: 'Leaves at',
            value: leaves,
            onChanged: (t) => setState(() => leaves = t),
          ),
        ),
        wide(
          340,
          StreamlineDateField(
            label: 'Date of birth',
            helperText: 'As it is printed on your passport',
            value: born,
            onChanged: (d) => setState(() => born = d),
          ),
        ),
        wide(
          340,
          StreamlineTimeField(
            label: 'Wake me at',
            value: wake,
            onChanged: (t) => setState(() => wake = t),
          ),
        ),
        wide(
          280,
          StreamlineDatePicker(
            label: 'Statement for',
            unit: RawCalendarUnit.month,
            value: period,
            firstDate: DateTime(2024),
            lastDate: DateTime(2027, 12, 31),
            currentDate: _today,
            onChanged: (d) => setState(() => period = d),
          ),
        ),
        wide(
          340,
          StreamlineTimeRangePicker(
            label: 'Night train runs',
            value: shift,
            onChanged: (r) => setState(() => shift = r),
          ),
        ),
        wide(
          280,
          StreamlineDatePicker(
            label: 'Returns',
            value: null,
            hintText: 'Choose a day',
            errorText: 'Choose the day you return',
            firstDate: DateTime(2026),
            lastDate: DateTime(2027, 12, 31),
            currentDate: _today,
            onChanged: (_) {},
          ),
        ),
        wide(
          340,
          StreamlineTimeField(
            label: 'Arrives at',
            value: const StreamlineTimeOfDay(hour: 13, minute: 45),
            onChanged: null,
          ),
        ),
        wide(
          340,
          StreamlineCard(
            child: StreamlineDatePicker(
              label: 'Departs, on a card',
              value: day,
              firstDate: DateTime(2026),
              lastDate: DateTime(2027, 12, 31),
              currentDate: _today,
              onChanged: (d) => setState(() => day = d),
            ),
          ),
        ),
      ]),
      section('Area, scatter and heatmap', [
        wide(
          470,
          StreamlineAreaChart(
            semanticLabel: 'Tickets sold today',
            categories: const [
              '6:00',
              '8:00',
              '10:00',
              '12:00',
              '14:00',
              '16:00',
              '18:00',
            ],
            series: [
              _series('Sold', [40, 310, 220, 180, 240, 390, 120]),
            ],
          ),
        ),
        wide(
          470,
          StreamlineScatterChart(
            semanticLabel: 'Delay by distance',
            formatX: (km) => '${km.round()} km',
            formatY: (minutes) => '${minutes.round()} min',
            series: [_express, _stopping],
          ),
        ),
        wide(
          640,
          StreamlineHeatmap(
            semanticLabel: 'Departures by hour',
            rowLabels: _week,
            columnLabels: [for (var h = 6; h < 22; h++) '$h'],
            values: _departures,
          ),
        ),
        wide(
          470,
          StreamlineCard(
            child: StreamlineHeatmap(
              semanticLabel: 'Seats free by coach',
              rowLabels: const ['First', 'Second'],
              columnLabels: const ['A', 'B', 'C', 'D', 'E', 'F'],
              formatValue: (seats) => '${seats.round()} seats',
              values: const [
                [4, 11, null, 0, 18, 7],
                [22, 0, 31, 15, 9, 40],
              ],
            ),
          ),
        ),
      ]),
      section('Donut', [
        StreamlineDonutChart(
          semanticLabel: 'Cost of the trip',
          slices: _costs,
          formatValue: _euros,
          center: const Text('€297'),
        ),
        StreamlineCard(
          child: StreamlineDonutChart(
            semanticLabel: 'Seats taken by class',
            size: 150,
            center: const Text('412'),
            slices: const [
              StreamlinePieSlice(label: 'Second', value: 0.64),
              StreamlinePieSlice(label: 'First', value: 0.22),
              StreamlinePieSlice(label: 'Sleeper', value: 0.14),
            ],
            formatValue: (v) => '${(v * 100).round()} %',
          ),
        ),
      ]),
      section('Gauge and sparkline', [
        const StreamlineGauge(
          value: 31,
          max: 40,
          valueFormat: StreamlineChartValueFormat(suffix: ' h'),
          label: Text('of 40 h'),
          semanticLabel: 'Hours this week',
        ),
        const StreamlineGauge(
          value: 0.72,
          high: 0.8,
          optimum: 0,
          label: Text('Boiler'),
          semanticLabel: 'Boiler pressure',
        ),
        const StreamlineGauge(
          value: 0.93,
          low: 0.6,
          high: 0.8,
          optimum: 0,
          size: 148,
          label: Text('Brakes'),
          semanticLabel: 'Brake heat',
        ),
        const StreamlineGauge(
          value: 0,
          size: 120,
          semanticLabel: 'Coal loaded',
        ),
        wide(
          340,
          StreamlineCard(
            child: Wrap(
              spacing: 20,
              runSpacing: 12,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: const [
                StreamlineGauge(
                  value: 0.64,
                  size: 130,
                  semanticLabel: 'Seats taken',
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 6,
                  children: [
                    Text('Passengers'),
                    StreamlineSparkline(
                      semanticLabel: 'Passengers, rising',
                      width: 130,
                      values: [3, 4, 2, 5, 4, 6, 7, 6, 9],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const StreamlineSparkline(
          semanticLabel: 'Delays, falling',
          width: 160,
          height: 40,
          values: [9, 7, 8, null, 5, 6, 3, 4, 2],
        ),
      ]),
      section('Table', [
        wide(470, _fares),
        wide(
          470,
          StreamlineCard(
            child: StreamlineTable(
              semanticLabel: 'Luggage',
              columns: const [
                StreamlineTableColumn('Piece', flex: 2),
                StreamlineTableColumn('Weight', numeric: true),
              ],
              rows: const [
                [Text('Cabin trunk'), Text('24 kg')],
                [Text('Hat box'), Text('3 kg')],
              ],
            ),
          ),
        ),
      ]),
      section('Timeline', [
        wide(
          380,
          const StreamlineTimeline(
            entries: [
              StreamlineTimelineEntry(
                title: 'Paris, Gare de Lyon',
                time: '20:05',
              ),
              StreamlineTimelineEntry(
                title: 'Dijon',
                subtitle: 'Two minutes late',
                time: '22:41',
              ),
              StreamlineTimelineEntry(
                title: 'Lausanne',
                subtitle: 'Platform 3, coaches 5 to 9 at the front',
                time: '01:12',
                status: StreamlineTimelineStatus.current,
              ),
              StreamlineTimelineEntry(
                title: 'Milano Centrale',
                time: '05:35',
                status: StreamlineTimelineStatus.upcoming,
              ),
              StreamlineTimelineEntry(
                title: 'Venezia Santa Lucia',
                time: '08:14',
                status: StreamlineTimelineStatus.upcoming,
              ),
            ],
          ),
        ),
        wide(
          380,
          StreamlineCard(
            child: StreamlineTimeline(
              entries: [
                const StreamlineTimelineEntry(
                  title: 'Trunk collected',
                  time: 'Yesterday',
                ),
                StreamlineTimelineEntry(
                  title: 'Held at customs',
                  subtitle: 'A form is missing',
                  time: '09:40',
                  status: StreamlineTimelineStatus.problem,
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: StreamlineButton(
                      onPressed: () {},
                      child: const Text('Fill in the form'),
                    ),
                  ),
                ),
                const StreamlineTimelineEntry(
                  title: 'Delivered',
                  status: StreamlineTimelineStatus.upcoming,
                ),
              ],
            ),
          ),
        ),
      ]),
      section('Chat', [
        wide(470, _thread()),
        wide(380, StreamlineCard(child: _thread(short: true))),
      ]),
    ],
  );

  Widget _thread({bool short = false}) {
    DateTime at(int minute) => DateTime(2026, 11, 12, 18, minute);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        StreamlineChatBubble(
          side: StreamlineChatSide.incoming,
          sender: 'Ana',
          text: 'Are we still on for tonight?',
          position: short
              ? StreamlineChatRunPosition.single
              : StreamlineChatRunPosition.first,
          time: at(1),
        ),
        if (!short)
          StreamlineChatBubble(
            side: StreamlineChatSide.incoming,
            sender: 'Ana',
            text:
                'I booked two berths in the sleeper, coach 7. Bring the '
                'tickets, and the good umbrella.',
            position: StreamlineChatRunPosition.last,
            time: at(2),
          ),
        StreamlineChatBubble(
          side: StreamlineChatSide.outgoing,
          text: 'Yes, see you on the platform',
          time: at(4),
          status: StreamlineChatStatus.read,
        ),
        if (!short)
          StreamlineChatBubble(
            side: StreamlineChatSide.outgoing,
            text: 'Track 12?',
            time: at(9),
            status: StreamlineChatStatus.sending,
          ),
        StreamlineChatBubble(
          side: StreamlineChatSide.outgoing,
          text: 'The umbrella is at the office',
          time: at(11),
          status: sentAgain
              ? StreamlineChatStatus.sent
              : StreamlineChatStatus.failed,
          onRetry: () => setState(() => sentAgain = true),
        ),
      ],
    );
  }
}

String _euros(double v) => '€${v.round()}';

const _costs = [
  StreamlinePieSlice(label: 'Fare', value: 148),
  StreamlinePieSlice(label: 'Sleeper', value: 62),
  StreamlinePieSlice(label: 'Meals', value: 45),
  StreamlinePieSlice(label: 'Hotel', value: 30),
  StreamlinePieSlice(label: 'Porter', value: 12),
];

const _fares = StreamlineTable(
  semanticLabel: 'Fares',
  columns: [
    StreamlineTableColumn('Class', flex: 2),
    StreamlineTableColumn('Berths', numeric: true),
    StreamlineTableColumn('Fare', numeric: true),
  ],
  rows: [
    [Text('First, single'), Text('1'), Text('€210.00')],
    [Text('First, double'), Text('2'), Text('€148.00')],
    [Text('Second, couchette'), Text('6'), Text('€62.50')],
    [Text('Second, seat'), Text('–'), Text('€39.00')],
  ],
);
