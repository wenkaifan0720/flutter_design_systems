import 'package:hologram_ui/hologram_ui.dart';

/// Row B's parts on the first-touch stage (`?part=<name>`): the first at page
/// y 185, a second at y 487, as the stage puts every part.
List<Widget> rowBStage(String part) {
  Widget at(double y, Widget child, {double height = 200}) => Positioned(
    left: 40,
    right: 40,
    top: y - height / 2,
    height: height,
    child: Center(child: child),
  );
  const h = HologramChartValueFormat(suffix: ' h');
  const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'];
  return switch (part) {
    'bar-chart' => [
      at(
        185,
        const HologramBarChart(
          semanticLabel: 'Hours by day',
          labels: days,
          valueFormat: h,
          series: [
            HologramChartSeries('Hours', [6.5, 7.25, 4, 8, 5.5]),
          ],
        ),
      ),
      at(
        487,
        const HologramBarChart(
          semanticLabel: 'Hours by project',
          horizontal: true,
          labels: ['Studio', 'Website', 'Admin'],
          valueFormat: h,
          series: [
            HologramChartSeries('Hours', [14, 9.5, 2]),
          ],
        ),
      ),
    ],
    'line-chart' => [
      at(
        185,
        const HologramLineChart(
          semanticLabel: 'Focus by week',
          labels: days,
          valueFormat: h,
          series: [
            HologramChartSeries('This year', [22, 26, 24, 31, 29]),
            HologramChartSeries('Last year', [18, 21, 25, 22, 24]),
          ],
        ),
      ),
      at(
        487,
        const HologramAreaChart(
          semanticLabel: 'Tracked by day',
          labels: days,
          valueFormat: h,
          series: [
            HologramChartSeries('Hours', [5, 7, 3, 8, 6]),
          ],
        ),
      ),
    ],
    'scatter-chart' => [
      at(
        185,
        const HologramScatterChart(
          semanticLabel: 'Focus by session length',
          series: [
            HologramScatterSeries('Mornings', [
              (0.5, 42),
              (1, 58),
              (2, 74),
              (3, 80),
            ]),
          ],
        ),
      ),
      at(
        487,
        const HologramSparkline(
          values: [3, 5, 4, 8, 7, 9, 8],
          width: 160,
          height: 40,
          area: true,
          semanticLabel: 'Rising this week',
        ),
        height: 60,
      ),
    ],
    'donut-chart' => [
      at(
        185,
        const HologramDonutChart(
          semanticLabel: 'Week by project',
          centerLabel: 'hours',
          legend: false,
          slices: [
            HologramChartSlice('Studio', 14),
            HologramChartSlice('Website', 9.5),
            HologramChartSlice('Admin', 2),
          ],
        ),
      ),
      at(
        487,
        const HologramGauge(
          value: 52,
          max: 60,
          high: 45,
          label: 'Hours',
          semanticLabel: 'Hours this week',
          valueFormat: h,
        ),
      ),
    ],
    'heatmap' => [
      for (final (y, rows) in [(185.0, 5), (487.0, 3)])
        at(
          y,
          HologramHeatmap(
            semanticLabel: 'Focus by hour',
            rowLabels: days.sublist(0, rows),
            columnLabels: const ['8', '9', '10', '11', '12', '13'],
            values: [
              for (var r = 0; r < rows; r++)
                [for (var c = 0; c < 6; c++) ((r * 7 + c * 5) % 9).toDouble()],
            ],
          ),
        ),
    ],
    'stat' => [
      for (final (y, history) in [
        (185.0, const <double>[24, 27, 26, 29, 28, 31]),
        (487.0, null),
      ])
        at(
          y,
          HologramStat(
            label: 'Focus time',
            value: '31 h 20 m',
            change: '8%',
            trend: HologramStatTrend.up,
            history: history,
            onPressed: () {},
          ),
          height: 160,
        ),
    ],
    // A month: a day pressed lights and is chosen; the keys to the next
    // month turn it.
    'calendar' => [at(260, const _Calendar(), height: 420)],
    // A date field opening its calendar under it, and a time field low on
    // the page.
    'date-picker' => [
      at(120, const SizedBox(width: 300, child: _DateField()), height: 90),
      at(700, const SizedBox(width: 300, child: _TimeField()), height: 90),
    ],
    // A date-time field: its window, a day, OK.
    'date-time-picker' => [
      at(120, const SizedBox(width: 300, child: _DateTimeField()), height: 90),
    ],
    // A range slider: a press on the track moves the nearer knob.
    'range-slider' => [
      at(
        185,
        SizedBox(
          width: 300,
          child: _Held<HologramRangeValues>(
            const HologramRangeValues(8, 17),
            (v, set) => HologramRangeSlider(
              values: v,
              max: 24,
              divisions: 24,
              startLabel: 'From',
              endLabel: 'To',
              onChanged: set,
            ),
          ),
        ),
      ),
    ],
    // A rating: a press sets the stars.
    'rating' => [
      at(
        185,
        _Held<double>(
          2,
          (v, set) =>
              HologramRating(value: v, semanticLabel: 'Rating', onChanged: set),
        ),
      ),
    ],
    // A carousel: the next key and a pip turn it.
    'carousel' => [
      at(
        260,
        SizedBox(
          width: 320,
          child: HologramCarousel(
            itemCount: 3,
            semanticLabel: 'Highlights',
            itemBuilder: (context, i) => Center(
              child: Text(
                ['14 h 20 m', '9 days', '312 cards'][i],
                style: HologramTheme.of(context).textTheme.figure,
              ),
            ),
          ),
        ),
        height: 300,
      ),
    ],
    // A wheel: a press on a row turns it to the band; a drag turns it.
    'wheel-picker' => [
      at(
        185,
        SizedBox(
          width: 240,
          child: _Held<List<int>>(
            const [9, 30],
            (v, set) => HologramWheelPicker(
              semanticLabel: 'Start at',
              visibleItemCount: 3,
              columns: [
                HologramWheelColumn(
                  itemCount: 24,
                  itemLabel: (i) => i.toString().padLeft(2, '0'),
                  semanticLabel: 'Hour',
                ),
                HologramWheelColumn(
                  itemCount: 60,
                  itemLabel: (i) => i.toString().padLeft(2, '0'),
                  semanticLabel: 'Minute',
                ),
              ],
              selection: v,
              onChanged: set,
            ),
          ),
        ),
      ),
    ],
    // A colour picker: a press in the field, then on the hue strip.
    'color-picker' => [
      at(
        280,
        SizedBox(
          width: 320,
          child: _Held<Color>(
            const Color(0xFF2EC9E6),
            (v, set) => HologramColorPicker(value: v, onChanged: set),
          ),
        ),
        height: 340,
      ),
    ],
    // A ruler: a drag moves the scale under the beam.
    'ruler-picker' => [
      at(
        185,
        SizedBox(
          width: 340,
          child: _Held<double>(
            72,
            (v, set) => HologramRulerPicker(
              value: v,
              min: 30,
              max: 200,
              semanticLabel: 'Weight',
              onChanged: set,
            ),
          ),
        ),
      ),
    ],
    // A dial: a press on the arc points it there.
    'dial-picker' => [
      at(
        200,
        _Held<double>(
          21,
          (v, set) => HologramDialPicker(
            value: v,
            min: 10,
            max: 30,
            step: 0.5,
            semanticLabel: 'Heat',
            onChanged: set,
          ),
        ),
        height: 220,
      ),
    ],
    // A data table: a press on a name sorts, a press on a row chooses it.
    'data-table' => [
      at(185, const SizedBox(width: 360, child: _Sessions()), height: 300),
    ],
    // A tree: a press on a branch's chevron opens it, on a row chooses it.
    'tree-view' => [
      at(
        200,
        SizedBox(
          width: 320,
          child: HologramTreeView<String>(
            controller: _folders,
            semanticLabel: 'Notes',
            labelOf: (n) => n,
          ),
        ),
        height: 300,
      ),
    ],
    // A reorderable list: a drag on a handle moves an item.
    'reorderable-list' => [
      at(220, const SizedBox(width: 340, child: _Order()), height: 280),
    ],
    // A swipe row: a drag from the end shows its actions.
    'swipe-actions' => [
      at(
        185,
        SizedBox(
          width: 340,
          child: HologramSwipeActions(
            endActions: [
              HologramSwipeAction(label: 'Archive', onPressed: () {}),
              HologramSwipeAction(
                label: 'Delete',
                isDestructiveAction: true,
                onPressed: () {},
              ),
            ],
            child: const HologramListRow(
              title: Text('Lab report'),
              subtitle: Text('Due Friday'),
            ),
          ),
        ),
        height: 90,
      ),
    ],
    _ => const [],
  };
}

final _first = DateTime(2026);
final _last = DateTime(2027, 12, 31);
final _today = DateTime(2026, 12, 9);

class _Calendar extends StatefulWidget {
  const _Calendar();

  @override
  State<_Calendar> createState() => _CalendarState();
}

class _CalendarState extends State<_Calendar> {
  DateTime _day = DateTime(2026, 12, 11);

  @override
  Widget build(BuildContext context) => HologramCalendar(
    firstDate: _first,
    lastDate: _last,
    currentDate: _today,
    selectedDate: _day,
    onDateChanged: (d) => setState(() => _day = d),
  );
}

class _DateField extends StatefulWidget {
  const _DateField();

  @override
  State<_DateField> createState() => _DateFieldState();
}

class _DateFieldState extends State<_DateField> {
  DateTime? _day = DateTime(2026, 12, 18);

  @override
  Widget build(BuildContext context) => HologramDatePicker(
    labelText: 'Due',
    value: _day,
    firstDate: _first,
    lastDate: _last,
    currentDate: _today,
    onChanged: (d) => setState(() => _day = d),
  );
}

class _TimeField extends StatefulWidget {
  const _TimeField();

  @override
  State<_TimeField> createState() => _TimeFieldState();
}

class _TimeFieldState extends State<_TimeField> {
  HologramTime? _at = const HologramTime(hour: 9, minute: 30);

  @override
  Widget build(BuildContext context) => HologramTimeField(
    labelText: 'Remind me at',
    value: _at,
    onChanged: (t) => setState(() => _at = t),
  );
}

class _DateTimeField extends StatefulWidget {
  const _DateTimeField();

  @override
  State<_DateTimeField> createState() => _DateTimeFieldState();
}

class _DateTimeFieldState extends State<_DateTimeField> {
  DateTime? _at = DateTime(2026, 12, 10, 14);

  @override
  Widget build(BuildContext context) => HologramDateTimePicker(
    labelText: 'Starts',
    value: _at,
    firstDate: _first,
    lastDate: _last,
    currentDate: _today,
    onChanged: (t) => setState(() => _at = t),
  );
}

// A part with its value held, as an app holds it.
class _Held<T> extends StatefulWidget {
  const _Held(this.initial, this.build);

  final T initial;
  final Widget Function(T value, ValueChanged<T> set) build;

  @override
  State<_Held<T>> createState() => _HeldState<T>();
}

class _HeldState<T> extends State<_Held<T>> {
  late T _value = widget.initial;

  @override
  Widget build(BuildContext context) =>
      widget.build(_value, (v) => setState(() => _value = v));
}

final _folders = HologramTreeController<String>(
  roots: const ['Courses', 'Reading list', 'Archive'],
  childrenOf: (n) => switch (n) {
    'Courses' => const ['Biology', 'Chemistry'],
    'Biology' => const ['Cells', 'Genetics'],
    'Archive' => const ['Last term'],
    _ => const [],
  },
  expanded: const ['Courses'],
);

typedef _Row = ({String subject, int minutes});

class _Sessions extends StatefulWidget {
  const _Sessions();

  @override
  State<_Sessions> createState() => _SessionsState();
}

class _SessionsState extends State<_Sessions> {
  final _table = HologramDataTableController<_Row>(
    rows: const [
      (subject: 'Biology', minutes: 50),
      (subject: 'Chemistry', minutes: 25),
      (subject: 'History', minutes: 40),
      (subject: 'Maths', minutes: 65),
    ],
    columns: [
      HologramDataColumn<_Row>(
        id: 'subject',
        label: 'Subject',
        sortKey: (r) => r.subject,
      ),
      HologramDataColumn<_Row>(
        id: 'minutes',
        label: 'Minutes',
        numeric: true,
        sortKey: (r) => r.minutes,
      ),
    ],
  );

  @override
  void dispose() {
    _table.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => HologramDataTable<_Row>(
    controller: _table,
    selectable: true,
    cellBuilder: (context, r, column) =>
        Text(column.id == 'subject' ? r.subject : '${r.minutes}'),
  );
}

class _Order extends StatefulWidget {
  const _Order();

  @override
  State<_Order> createState() => _OrderState();
}

class _OrderState extends State<_Order> {
  var _items = const ['Flashcards', 'Read chapter 4', 'Practice test'];

  @override
  Widget build(BuildContext context) => HologramReorderableList<String>(
    shrinkWrap: true,
    items: _items,
    labelOf: (s) => s,
    onReorder: (from, to) => setState(() {
      final next = [..._items];
      next.insert(to, next.removeAt(from));
      _items = next;
    }),
  );
}
