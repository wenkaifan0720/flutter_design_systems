import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

/// The fields on one page: text fields, steppers, and a search field at the foot that filters a list.
class FieldsPage extends StatefulWidget {
  const FieldsPage({
    super.key,
    required this.brightness,
    required this.kind,
    required this.onClose,
  });

  final Brightness brightness;
  final GlassKind kind;
  final VoidCallback onClose;

  @override
  State<FieldsPage> createState() => _FieldsPageState();
}

class _FieldsPageState extends State<FieldsPage> {
  static const _places = [
    'Chefchaouen',
    'Hobart',
    'Kyoto',
    'Lisbon',
    'Lofoten',
    'Matera',
    'Oaxaca',
    'Reykjavík',
    'Tbilisi',
    'Valparaíso',
  ];

  final _name = TextEditingController(text: 'Mira Okafor');
  String _query = '';
  double _guests = 2, _nights = 3;
  bool _loading = true;
  bool _remind = true;
  String _stay = 'Kyoto';
  int _sortBy = 0;
  bool _up = true;
  String? _picked;
  DateTime _when = DateTime(2027, 3, 14, 15, 30);
  int _arrive = 3;
  final _packed = {'Passport': true, 'Charger': false, 'Adapter': false};
  int _room = 1;
  int _step = 2;
  // Files on their way, and how much of each has gone; a timer sends them while any is.
  final _uploads = {'ridge-map.pdf': .5, 'tide-table.csv': 1.0};
  Timer? _sending;
  bool _dragging = false;
  RawDateRange? _trip = RawDateRange(
    DateTime(2027, 3, 12),
    DateTime(2027, 3, 17),
  );
  static const _stays = [
    ('Kyoto', 'Japan', 4),
    ('Lisbon', 'Portugal', 3),
    ('Hobart', 'Australia', 5),
    ('Matera', 'Italy', 3),
    ('Bergen', 'Norway', 2),
  ];

  @override
  void dispose() {
    _sending?.cancel();
    _name.dispose();
    super.dispose();
  }

  bool get _dark => widget.brightness == Brightness.dark;

  // As if the app's file chooser gave one more file: it goes up a little at a time, with the others.
  void _choose() {
    setState(() => _uploads['harbour-${_uploads.length}.jpg'] = 0);
    _sending ??= Timer.periodic(const Duration(milliseconds: 120), (timer) {
      setState(() => _uploads.updateAll((_, gone) => math.min(1, gone + .04)));
      if (_uploads.values.every((gone) => gone >= 1)) {
        timer.cancel();
        _sending = null;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final ink = _dark ? const Color(0xFFFFFFFF) : const Color(0xFF000000);
    final second = _dark ? const Color(0x99EBEBF5) : const Color(0x993C3C43);
    final card = _dark ? const Color(0xFF1C1C1E) : const Color(0xFFFFFFFF);
    final found = [
      for (final place in _places)
        if (place.toLowerCase().contains(_query.toLowerCase())) place,
    ];
    final inset = MediaQuery.paddingOf(context),
        keys = MediaQuery.viewInsetsOf(context).bottom;

    Widget label(String words) => Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 24, 16, 8),
      child: Text(
        words.toUpperCase(),
        style: TextStyle(fontSize: 13, color: second, letterSpacing: .2),
      ),
    );

    Widget count(
      String name,
      double value,
      ValueChanged<double>? onChanged, {
      double min = 0,
      double max = 12,
    }) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              '$name: ${value.toInt()}',
              style: TextStyle(fontSize: 17, color: ink),
            ),
          ),
          GlassStepper(
            value: value,
            min: min,
            max: max,
            onChanged: onChanged,
            semanticLabel: name,
            brightness: widget.brightness,
          ),
        ],
      ),
    );

    Widget group(List<Widget> children) => DecoratedBox(
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(26),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: Column(children: children),
      ),
    );

    return DefaultTextStyle(
      style: TextStyle(
        fontFamily: 'Plex',
        fontSize: 17,
        height: 1.3,
        color: ink,
      ),
      child: GlassScope(
        child: Overlay.wrap(
          child: ColoredBox(
            color: _dark ? const Color(0xFF000000) : const Color(0xFFF2F2F7),
            child: Stack(
              children: [
                ListView(
                  padding: EdgeInsets.fromLTRB(
                    16,
                    inset.top + 72,
                    16,
                    inset.bottom + 120,
                  ),
                  children: [
                    Text(
                      'Fields',
                      style: TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.w700,
                        color: ink,
                      ),
                    ),
                    label('On glass and on a page'),
                    GlassTextField(
                      controller: _name,
                      hintText: 'Name',
                      semanticLabel: 'Name',
                      brightness: widget.brightness,
                    ),
                    const SizedBox(height: 14),
                    GlassTextField(
                      hintText: 'Password',
                      semanticLabel: 'Password',
                      obscureText: true,
                      brightness: widget.brightness,
                    ),
                    const SizedBox(height: 14),
                    GlassTextField(
                      hintText: 'Notes',
                      semanticLabel: 'Notes',
                      minLines: 3,
                      maxLines: 5,
                      brightness: widget.brightness,
                    ),
                    const SizedBox(height: 14),
                    GlassTextField(
                      hintText: 'Not now',
                      semanticLabel: 'Not now',
                      enabled: false,
                      brightness: widget.brightness,
                    ),
                    label('Bordered'),
                    GlassTextField(
                      hintText: 'Email',
                      semanticLabel: 'Email',
                      fieldStyle: GlassTextFieldStyle.bordered,
                      keyboardType: TextInputType.emailAddress,
                      brightness: widget.brightness,
                    ),
                    label('Steppers'),
                    group([
                      count(
                        'Guests',
                        _guests,
                        (v) => setState(() => _guests = v),
                        min: 1,
                      ),
                      count(
                        'Nights',
                        _nights,
                        (v) => setState(() => _nights = v),
                        min: 1,
                        max: 30,
                      ),
                      count('Rooms', 1, null, min: 1),
                    ]),
                    label('Checkboxes and radio buttons'),
                    group([
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 8,
                          children: [
                            GlassCheckbox(
                              value: _packed.values.every((v) => v)
                                  ? true
                                  : (_packed.values.any((v) => v)
                                        ? null
                                        : false),
                              tristate: true,
                              label: const Text('Pack everything'),
                              onChanged: (all) => setState(
                                () => _packed.updateAll((_, _) => all),
                              ),
                              brightness: widget.brightness,
                            ),
                            for (final thing in _packed.keys)
                              Padding(
                                padding: const EdgeInsetsDirectional.only(
                                  start: 21,
                                ),
                                child: GlassCheckbox(
                                  value: _packed[thing],
                                  label: Text(thing),
                                  onChanged: (v) =>
                                      setState(() => _packed[thing] = v),
                                  brightness: widget.brightness,
                                ),
                              ),
                            const GlassCheckbox(
                              value: true,
                              label: Text('Travel insurance (booked)'),
                              onChanged: null,
                            ),
                            const SizedBox(height: 6),
                            GlassRadioGroup<int>(
                              groupValue: _room,
                              onChanged: (v) =>
                                  setState(() => _room = v ?? _room),
                              label: const Text('Room'),
                              brightness: widget.brightness,
                              children: const [
                                GlassRadio(value: 0, label: Text('Single')),
                                GlassRadio(value: 1, label: Text('Double')),
                                GlassRadio(value: 2, label: Text('Suite')),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ]),
                    label('Progress'),
                    group([
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: GlassProgressBar(
                          value: _guests / 12,
                          label: const Text('Packing'),
                          valueLabel: Text('${(_guests / 12 * 100).round()} %'),
                          brightness: widget.brightness,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: GlassGauge(
                          value: _nights,
                          max: 30,
                          label: const Text('Nights'),
                          valueLabel: Text('${_nights.toInt()}'),
                          minLabel: const Text('0'),
                          maxLabel: const Text('30'),
                          brightness: widget.brightness,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            GlassSpinner(
                              brightness: widget.brightness,
                              label: const Text('Loading'),
                            ),
                            GlassGauge(
                              value: _guests,
                              min: 1,
                              max: 12,
                              label: const Text('Gst'),
                              valueLabel: Text('${_guests.toInt()}'),
                              style: GlassGaugeStyle.accessoryCircular,
                              brightness: widget.brightness,
                            ),
                            GlassGauge(
                              value: _nights,
                              max: 30,
                              valueLabel: Text('${_nights.toInt()}'),
                              semanticLabel: 'Nights',
                              style: GlassGaugeStyle.accessoryCircularCapacity,
                              brightness: widget.brightness,
                            ),
                          ],
                        ),
                      ),
                      // The nights' stepper above moves it into its warning and critical zones.
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: GlassMeter(
                          value: _nights,
                          max: 30,
                          warningValue: 21,
                          criticalValue: 27,
                          label: const Text('Leave'),
                          valueLabel: Text('${_nights.toInt()} of 30 days'),
                          caption: Text(
                            _nights >= 27
                                ? 'Almost all taken'
                                : (_nights >= 21
                                      ? 'Most taken'
                                      : 'Plenty left'),
                          ),
                          brightness: widget.brightness,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: 12,
                          children: [
                            GlassStepProgress(
                              steps: const [
                                'Cart',
                                'Address',
                                'Payment',
                                'Done',
                              ],
                              index: _step,
                              onStepPressed: (step) =>
                                  setState(() => _step = step),
                              brightness: widget.brightness,
                            ),
                            Align(
                              alignment: AlignmentDirectional.centerEnd,
                              child: GlassButton(
                                onPressed: () =>
                                    setState(() => _step = (_step + 1) % 5),
                                size: GlassButtonSize.small,
                                brightness: widget.brightness,
                                child: Text(_step < 4 ? 'Next' : 'Start again'),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ]),
                    label('Files'),
                    group([
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: GlassFileDrop(
                          onChoose: _choose,
                          dragging: _dragging,
                          brightness: widget.brightness,
                        ),
                      ),
                      // Flutter hands an app no files dragged in from the system: the app's drop package sets dragging.
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'A file dragged over',
                              style: TextStyle(fontSize: 15, color: second),
                            ),
                          ),
                          GlassSwitch(
                            value: _dragging,
                            semanticLabel: 'A file dragged over',
                            onChanged: (v) => setState(() => _dragging = v),
                            brightness: widget.brightness,
                          ),
                        ],
                      ),
                      for (final MapEntry(key: name, value: gone)
                          in _uploads.entries)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: GlassUploadRow(
                            name: Text(name),
                            detail: Text(
                              gone < 1
                                  ? '${(2.4 * gone).toStringAsFixed(1)} of 2.4 MB'
                                  : '2.4 MB',
                            ),
                            progress: gone,
                            onCancel: () =>
                                setState(() => _uploads.remove(name)),
                            brightness: widget.brightness,
                          ),
                        ),
                    ]),
                    label('Places to go'),
                    // Edge to edge in its card: the carousel sets its first picture 16 in itself.
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: card,
                        borderRadius: BorderRadius.circular(26),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        child: GlassCarousel(
                          itemCount: 3,
                          itemBuilder: (context, i) => Image.asset(
                            const [
                              'assets/cliffs.jpg',
                              'assets/night.jpg',
                              'assets/meadow.jpg',
                            ][i],
                            fit: BoxFit.cover,
                          ),
                          titleBuilder: (context, i) => Text(
                            const ['Cosmic cliffs', 'Night market', 'Ridge'][i],
                          ),
                          semanticLabel: 'Places to go',
                          brightness: widget.brightness,
                        ),
                      ),
                    ),
                    label('Dates'),
                    group([
                      GlassCalendar(
                        value: _when,
                        firstDate: DateTime(2026),
                        lastDate: DateTime(2028, 12, 31),
                        onChanged: (day) => setState(
                          () => _when = DateTime(
                            day.year,
                            day.month,
                            day.day,
                            _when.hour,
                            _when.minute,
                          ),
                        ),
                        brightness: widget.brightness,
                      ),
                      Center(
                        child: GlassDateWheel(
                          mode: GlassDatePickerMode.time,
                          value: _when,
                          onChanged: (time) => setState(() => _when = time),
                          semanticLabel: 'Check-in time',
                          brightness: widget.brightness,
                        ),
                      ),
                      GlassPicker(
                        items: _places,
                        value: _arrive,
                        onChanged: (i) => setState(() => _arrive = i),
                        semanticLabel: 'Arrive in',
                        brightness: widget.brightness,
                      ),
                    ]),
                    label('A stretch of days'),
                    group([
                      GlassCalendar.range(
                        range: _trip,
                        firstDate: DateTime(2026),
                        lastDate: DateTime(2028, 12, 31),
                        onRangeChanged: (stretch) =>
                            setState(() => _trip = stretch),
                        brightness: widget.brightness,
                      ),
                    ]),
                    // The same stretch as a form puts it, as Apple's Calendar does an event's start and end: two rows of compact pickers, the
                    // second unable to go before the first.
                    label('Check-in and check-out'),
                    group([
                      for (final (words, first) in [
                        ('Check-in', true),
                        ('Check-out', false),
                      ])
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  words,
                                  style: TextStyle(fontSize: 17, color: ink),
                                ),
                              ),
                              GlassDatePicker(
                                mode: GlassDatePickerMode.date,
                                value: first
                                    ? _trip!.start
                                    : (_trip!.end ?? _trip!.start),
                                firstDate: first
                                    ? DateTime(2026)
                                    : _trip!.start,
                                lastDate: DateTime(2028, 12, 31),
                                onChanged: (day) => setState(() {
                                  final end = _trip!.end ?? _trip!.start;
                                  _trip = first
                                      ? RawDateRange(
                                          day,
                                          end.isBefore(day) ? day : end,
                                        )
                                      : RawDateRange(_trip!.start, day);
                                }),
                                semanticLabel: words,
                                brightness: widget.brightness,
                              ),
                            ],
                          ),
                        ),
                    ]),
                    // A small screen of its own: the bar's lens gives way to a search field, and its Commands button (or Command-K) lays a
                    // palette over the screen.
                    label('Search in a bar, and commands'),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(26),
                      child: SizedBox(
                        height: 380,
                        child: MediaQuery(
                          data: MediaQuery.of(context)
                              .removePadding(
                                removeTop: true,
                                removeBottom: true,
                              )
                              .removeViewInsets(removeBottom: true)
                              .copyWith(platformBrightness: widget.brightness),
                          child: Navigator(
                            onGenerateRoute: (settings) =>
                                PageRouteBuilder<void>(
                                  settings: settings,
                                  // The page round it keeps the keyboard.
                                  requestFocus: false,
                                  pageBuilder: (context, _, _) =>
                                      const _PlacesScreen(),
                                ),
                          ),
                        ),
                      ),
                    ),
                    label('Coming in'),
                    MouseRegion(
                      cursor: SystemMouseCursors.click,
                      child: GestureDetector(
                        onTap: () => setState(() => _loading = !_loading),
                        child: group([
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            child: GlassRedacted(
                              redacted: _loading,
                              semanticLabel: 'Loading',
                              brightness: widget.brightness,
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SizedBox.square(
                                    dimension: 44,
                                    child: DecoratedBox(
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF5E8C6A),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      spacing: 4,
                                      children: [
                                        const Text(
                                          'Night market',
                                          style: TextStyle(
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        Text(
                                          'Old town, open until late, with food from every corner.',
                                          style: TextStyle(
                                            fontSize: 15,
                                            color: second,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ]),
                      ),
                    ),
                    GlassListSection(
                      margin: EdgeInsets.zero,
                      header: const Text('Trip'),
                      footer: const Text(
                        'Stops show on the map in this order.',
                      ),
                      brightness: widget.brightness,
                      children: [
                        const GlassListRow(
                          title: Text('Name'),
                          additionalInfo: Text('Mira Okafor'),
                        ),
                        GlassListRow(
                          title: const Text('Places'),
                          badge: const Text('3'),
                          accessory: GlassRowAccessory.chevron,
                          onTap: () {},
                        ),
                        const GlassListRow(
                          title: Text('Night market'),
                          subtitle: Text('Old town, open until late'),
                        ),
                        for (final city in ['Kyoto', 'Osaka'])
                          GlassListRow(
                            title: Text(city),
                            accessory: _stay == city
                                ? GlassRowAccessory.checkmark
                                : GlassRowAccessory.none,
                            onTap: () => setState(() => _stay = city),
                          ),
                        GlassListRow(
                          title: const Text('Add a stop'),
                          role: GlassRowRole.action,
                          onTap: () {},
                        ),
                      ],
                    ),
                    GlassListSection(
                      margin: EdgeInsets.zero,
                      header: const Text('More'),
                      brightness: widget.brightness,
                      children: [
                        const GlassDisclosure(
                          title: Text('Details'),
                          initiallyExpanded: true,
                          children: [
                            GlassListRow(title: Text('Check-in 15:00')),
                            GlassListRow(title: Text('Check-out 11:00')),
                          ],
                        ),
                        GlassListRow(
                          title: const Text('Reminders'),
                          trailing: GlassSwitch(
                            value: _remind,
                            semanticLabel: 'Reminders',
                            onChanged: (v) => setState(() => _remind = v),
                            brightness: widget.brightness,
                          ),
                        ),
                        GlassListRow(
                          title: const Text('Archive'),
                          accessory: GlassRowAccessory.chevron,
                          onTap: () {},
                          enabled: false,
                        ),
                      ],
                    ),
                    GlassListSection(
                      margin: EdgeInsets.zero,
                      brightness: widget.brightness,
                      children: [
                        GlassListRow(
                          title: const Text('Sign out'),
                          role: GlassRowRole.destructive,
                          onTap: () {},
                        ),
                      ],
                    ),
                    SizedBox(
                      height: 320,
                      child: Builder(
                        builder: (context) {
                          final rows = [..._stays]
                            ..sort((a, b) {
                              final c = switch (_sortBy) {
                                1 => a.$2.compareTo(b.$2),
                                2 => a.$3.compareTo(b.$3),
                                _ => a.$1.compareTo(b.$1),
                              };
                              return _up ? c : -c;
                            });
                          void sortBy(int column, bool up) => setState(() {
                            _sortBy = column;
                            _up = up;
                          });
                          return GlassTable(
                            brightness: widget.brightness,
                            sortColumnIndex: _sortBy,
                            sortAscending: _up,
                            columns: [
                              GlassTableColumn(
                                label: const Text('Place'),
                                onSort: sortBy,
                              ),
                              GlassTableColumn(
                                label: const Text('Country'),
                                onSort: sortBy,
                              ),
                              GlassTableColumn(
                                label: const Text('Nights'),
                                onSort: sortBy,
                              ),
                            ],
                            rows: [
                              for (final (place, country, nights) in rows)
                                GlassTableRow(
                                  key: ValueKey(place),
                                  selected: _picked == place,
                                  onSelectChanged: (on) => setState(
                                    () => _picked = on ? place : null,
                                  ),
                                  cells: [
                                    Text(place),
                                    Text(country),
                                    Text('$nights'),
                                  ],
                                ),
                            ],
                          );
                        },
                      ),
                    ),
                    if (found.isEmpty)
                      SizedBox(
                        height: 280,
                        child: GlassEmptyState.search(
                          text: _query,
                          brightness: widget.brightness,
                        ),
                      )
                    else
                      GlassListSection(
                        margin: EdgeInsets.zero,
                        header: const Text('Places'),
                        brightness: widget.brightness,
                        children: [
                          for (final place in found)
                            GlassListRow(
                              title: Text(place),
                              accessory: _stay == place
                                  ? GlassRowAccessory.checkmark
                                  : GlassRowAccessory.none,
                              onTap: () => setState(() => _stay = place),
                            ),
                        ],
                      ),
                  ],
                ),
                PositionedDirectional(
                  start: 16,
                  top: inset.top + 12,
                  child: GlassButton.round(
                    onPressed: widget.onClose,
                    diameter: 48,
                    kind: widget.kind,
                    brightness: widget.brightness,
                    semanticLabel: 'Back',
                    icon: SizedBox.square(
                      dimension: 48,
                      child: CustomPaint(painter: _Back(ink)),
                    ),
                  ),
                ),
                PositionedDirectional(
                  end: 16,
                  top: inset.top + 12,
                  child: GlassBadge(
                    count: _picked == null ? _stays.length : null,
                    brightness: widget.brightness,
                    child: GlassButton.round(
                      onPressed: () => setState(() => _picked = null),
                      diameter: 48,
                      kind: widget.kind,
                      brightness: widget.brightness,
                      semanticLabel: 'Saved',
                      icon: SizedBox.square(
                        dimension: 48,
                        child: CustomPaint(painter: _Mark(ink)),
                      ),
                    ),
                  ),
                ),
                // The search moves inside a layer of its own that covers the page, so the page keeps its layout and its picture while it
                // moves.
                Positioned.fill(
                  child: RepaintBoundary(
                    child: AnimatedPadding(
                      duration: const Duration(milliseconds: 230),
                      curve: Curves.easeOutCubic,
                      // Apple's: 28 from the sides at rest, 8 while the keyboard is up.
                      padding: EdgeInsets.fromLTRB(
                        keys > 0 ? 8 : 28,
                        0,
                        keys > 0 ? 8 : 28,
                        keys > 0 ? keys + 8 : inset.bottom + 28,
                      ),
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: GlassSearchField(
                          kind: widget.kind,
                          brightness: widget.brightness,
                          onChanged: (words) => setState(() => _query = words),
                          onClose: () => setState(() => _query = ''),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Back extends CustomPainter {
  const _Back(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    canvas.drawPath(
      Path()
        ..moveTo(c.dx + 3, c.dy - 8)
        ..lineTo(c.dx - 5, c.dy)
        ..lineTo(c.dx + 3, c.dy + 8),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(_Back old) => old.color != color;
}

// A bookmark, for the saved stays.
class _Mark extends CustomPainter {
  _Mark(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final path = Path()
      ..moveTo(c.dx - 7, c.dy - 9)
      ..lineTo(c.dx + 7, c.dy - 9)
      ..lineTo(c.dx + 7, c.dy + 10)
      ..lineTo(c.dx, c.dy + 5)
      ..lineTo(c.dx - 7, c.dy + 10)
      ..close();
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_Mark old) => old.color != color;
}

/// Places on a screen of their own, with a search in the bar and a command palette.
class _PlacesScreen extends StatefulWidget {
  const _PlacesScreen();

  @override
  State<_PlacesScreen> createState() => _PlacesScreenState();
}

class _PlacesScreenState extends State<_PlacesScreen> {
  static const _all = [
    'Chefchaouen',
    'Hobart',
    'Kyoto',
    'Lisbon',
    'Lofoten',
    'Matera',
    'Oaxaca',
    'Reykjavík',
    'Tbilisi',
    'Valparaíso',
  ];

  final _search = GlobalKey<GlassBarSearchState>();
  bool _backwards = false;
  String? _stay = 'Kyoto';

  List<String> get _places => _backwards ? _all.reversed.toList() : _all;

  void _commands() => showGlassCommandPalette(
    context,
    commands: [
      GlassCommand(
        label: 'Search places',
        keywords: const ['find'],
        shortcut: const SingleActivator(LogicalKeyboardKey.keyF, meta: true),
        onPressed: () => _search.currentState?.open(),
      ),
      GlassCommand(
        label: _backwards ? 'Sort A to Z' : 'Sort Z to A',
        keywords: const ['order'],
        onPressed: () => setState(() => _backwards = !_backwards),
      ),
      for (final place in ['Kyoto', 'Lisbon', 'Hobart'])
        GlassCommand(
          label: 'Stay in $place',
          keywords: const ['choose'],
          onPressed: place == _stay
              ? null
              : () => setState(() => _stay = place),
        ),
      GlassCommand(
        label: 'Forget the stay',
        isDestructiveAction: true,
        onPressed: _stay == null ? null : () => setState(() => _stay = null),
      ),
    ],
  );

  Widget _list(List<String> places) => ListView(
    padding: const EdgeInsets.fromLTRB(0, 56, 0, 16),
    children: [
      GlassListSection(
        children: [
          for (final place in places)
            GlassListRow(
              title: Text(place),
              accessory: _stay == place
                  ? GlassRowAccessory.checkmark
                  : GlassRowAccessory.none,
              onTap: () => setState(() => _stay = place),
            ),
        ],
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final dark = MediaQuery.platformBrightnessOf(context) == Brightness.dark;
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyK, meta: true): _commands,
        const SingleActivator(LogicalKeyboardKey.keyK, control: true):
            _commands,
        const SingleActivator(LogicalKeyboardKey.keyF, meta: true): () =>
            _search.currentState?.open(),
      },
      child: ColoredBox(
        color: dark ? const Color(0xFF000000) : const Color(0xFFF2F2F7),
        child: GlassBarSearch(
          key: _search,
          hintText: 'Search places',
          barBuilder: (context, open) => GlassNavigationBar(
            title: const Text('Places'),
            trailing: [
              GlassButtonGroup(
                items: [
                  GlassBarItem(
                    icon: Builder(
                      builder: (context) => CustomPaint(
                        size: const Size.square(24),
                        painter: _Lens(
                          IconTheme.of(context).color ??
                              const Color(0xFF000000),
                        ),
                      ),
                    ),
                    semanticLabel: 'Search',
                    onPressed: open,
                  ),
                  GlassBarItem(
                    label: const Text('Commands'),
                    onPressed: _commands,
                  ),
                ],
              ),
            ],
          ),
          resultsBuilder: (context, words) {
            final found = [
              for (final place in _places)
                if (place.toLowerCase().contains(words.toLowerCase())) place,
            ];
            return found.isEmpty
                ? Padding(
                    padding: const EdgeInsets.only(top: 56),
                    child: GlassEmptyState.search(text: words),
                  )
                : _list(found);
          },
          child: _list(_places),
        ),
      ),
    );
  }
}

class _Lens extends CustomPainter {
  const _Lens(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide, c = Offset(s * .42, s * .42), r = s * .27;
    final pen = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * .09
      ..strokeCap = StrokeCap.round;
    canvas
      ..drawCircle(c, r, pen)
      ..drawLine(c + Offset(r, r) * .72, Offset(s * .86, s * .86), pen);
  }

  @override
  bool shouldRepaint(_Lens old) => old.color != color;
}
