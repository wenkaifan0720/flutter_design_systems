/// Hearth: a small home app built from the look's parts, the gallery's showcase. Home (the room you are in, its dial
/// and its lights, the house), Devices (a list, and the device beside it on a desk), Shop (a lamp and bulbs, to the
/// door), Account and Settings. Its own navigation: a bar on a phone, a rail on a tablet, the pilaster on a desk.
library;

import 'package:neumorphism_ui/neumorphism_ui.dart';
import 'package:neumorphism_ui/neumorphism_host.dart';

import 'kit_words.dart';

/// One of the app's screens: its route id (the `?design=` query, kept from the gallery's pages), the name the app
/// gives it and its glyph in the navigation.
typedef HearthScreen = ({String id, String title, IconData icon});

/// The app's screens, in its navigation's order.
const hearthScreens = <HearthScreen>[
  (id: 'home', title: 'Home', icon: NeumorphicGlyphs.house),
  (id: 'list', title: 'Devices', icon: NeumorphicGlyphs.lamp),
  (id: 'checkout', title: 'Shop', icon: NeumorphicGlyphs.lightbulb),
  (id: 'form', title: 'Account', icon: NeumorphicGlyphs.user),
  (id: 'settings', title: 'Settings', icon: NeumorphicGlyphs.settings),
];

/// Whether [id] is one of the app's screens.
bool isHearthScreen(String id) => hearthScreens.any((s) => s.id == id);

/// Where the app opens past its screen: a search typed, a device open, a dialog or a sheet showing. A link to a state
/// opens with one, and so does each everyday screen. It applies once, when the app first
/// shows its screen.
@immutable
class HearthStart {
  /// The screen as it first stands, or with the named state set.
  const HearthStart({
    this.search = '',
    this.device,
    this.adding = false,
    this.email,
    this.ways = false,
  });

  /// Typed into Devices' search.
  final String search;

  /// The device Devices opens, by its id: its own page on a phone, beside the list from a tablet up.
  final String? device;

  /// Whether Devices opens with Add a device showing.
  final bool adding;

  /// Account's email as typed and then saved, so one that can't be used shows its error.
  final String? email;

  /// Whether the gallery's sheet (day and night, Customize, the way back) opens over the screen on a phone or a
  /// tablet. On a desk those stand at the pilaster's foot already.
  final bool ways;
}

/// A light, a fan or a socket in the house.
class HearthDevice {
  HearthDevice({
    required this.id,
    required this.name,
    required this.room,
    required this.icon,
    this.on = false,
    this.level = 1,
    this.dims = true,
    required this.kind,
    required this.fitted,
    required this.schedule,
    required this.today,
  });

  final String id, name, room, kind, fitted, schedule, today;
  final IconData icon;
  final bool dims;
  bool on;
  double level;

  /// Its state in a few words: 'On · 70%', 'Off'.
  String get state =>
      on ? (dims ? 'On · ${(level * 100).round()}%' : 'On') : 'Off';

  /// [state] in the gallery's language around [context].
  String stateIn(BuildContext context) => on
      ? (dims
            ? kitSayf(context, 'On · {0}%', [(level * 100).round()])
            : kitSay(context, 'On'))
      : kitSay(context, 'Off');
}

/// A room: its name, the warmth it is at and the warmth it is set to.
class HearthRoom {
  HearthRoom(this.name, this.floor, this.now, this.target);
  final String name, floor;
  final double now;
  double target;
}

enum _AddressField {
  street('Street', '14 Harbour Street', 'Enter a street address.'),
  town('Town', 'Bristol', 'Enter a town or city.'),
  postcode('Postcode', 'BS1 4DJ', 'Enter a postcode.');

  const _AddressField(this.label, this.initial, this.error);
  final String label, initial, error;
}

/// The household: what every screen reads and changes, so a lamp turned off on Home is off on Devices.
class HearthHome extends ChangeNotifier {
  final rooms = <HearthRoom>[
    HearthRoom('Living room', 'Ground', 21.0, 21.5),
    HearthRoom('Kitchen', 'Ground', 20.0, 20.0),
    HearthRoom('Hall', 'Ground', 18.5, 18.0),
    HearthRoom('Bedroom', 'Upper', 18.5, 18.0),
    HearthRoom('Study', 'Upper', 19.5, 20.0),
  ];

  final devices = <HearthDevice>[
    HearthDevice(
      id: 'floor-lamp',
      name: 'Floor lamp',
      room: 'Living room',
      icon: NeumorphicGlyphs.lamp,
      on: true,
      level: .7,
      kind: 'Warm white bulb, 2700\u00A0K',
      fitted: '3 March 2026',
      schedule: 'On at sunset, off at 23:30',
      today: '0.3 kWh',
    ),
    HearthDevice(
      id: 'reading-lamp',
      name: 'Reading lamp',
      room: 'Living room',
      icon: NeumorphicGlyphs.lamp,
      level: .4,
      kind: 'Warm white bulb, 2700\u00A0K',
      fitted: '3 March 2026',
      schedule: 'No schedule',
      today: '0.1 kWh',
    ),
    HearthDevice(
      id: 'ceiling',
      name: 'Ceiling light',
      room: 'Living room',
      icon: NeumorphicGlyphs.lightbulb,
      kind: 'Daylight panel, 4000 K',
      fitted: '12 January 2025',
      schedule: 'No schedule',
      today: '0.0 kWh',
    ),
    HearthDevice(
      id: 'pendants',
      name: 'Pendants',
      room: 'Kitchen',
      icon: NeumorphicGlyphs.lightbulb,
      on: true,
      level: .55,
      kind: 'Three warm white bulbs, 2700\u00A0K',
      fitted: '20 June 2025',
      schedule: 'On at 7:00 on weekdays',
      today: '0.4 kWh',
    ),
    HearthDevice(
      id: 'hall-light',
      name: 'Hall light',
      room: 'Hall',
      icon: NeumorphicGlyphs.lightbulb,
      kind: 'Warm white bulb, 2700\u00A0K',
      fitted: '20 June 2025',
      schedule: 'On when the door opens after dark',
      today: '0.1 kWh',
    ),
    HearthDevice(
      id: 'bedside',
      name: 'Bedside lamp',
      room: 'Bedroom',
      icon: NeumorphicGlyphs.lamp,
      level: .3,
      kind: 'Warm white bulb, 2200 K',
      fitted: '3 March 2026',
      schedule: 'Off at 23:00',
      today: '0.0 kWh',
    ),
    HearthDevice(
      id: 'fan',
      name: 'Ceiling fan',
      room: 'Bedroom',
      icon: NeumorphicGlyphs.fan,
      dims: false,
      kind: 'Three speeds, quiet at night',
      fitted: '8 August 2025',
      schedule: 'No schedule',
      today: '0.0 kWh',
    ),
    HearthDevice(
      id: 'desk-lamp',
      name: 'Desk lamp',
      room: 'Study',
      icon: NeumorphicGlyphs.lamp,
      level: .8,
      kind: 'Warm white bulb, 3000 K',
      fitted: '3 March 2026',
      schedule: 'No schedule',
      today: '0.0 kWh',
    ),
  ];

  /// The room on Home's dial.
  var room = 0;

  /// The device open on Devices.
  String? open = 'floor-lamp';

  // Saved profile and delivery details for this household.
  String? firstName, lastName;
  String receiptEmail = 'alex.morgan@hearth.example';
  String phone = '07700 900 412';
  String country = 'United Kingdom';
  final _address = <_AddressField, String>{};
  final _addressFocus = {
    for (final field in _AddressField.values) field: FocusNode(),
  };
  bool _validateAddress = false;

  String _addressValue(BuildContext context, _AddressField field) =>
      _address[field] ?? kitSay(context, field.initial);

  @override
  void dispose() {
    for (final node in _addressFocus.values) {
      node.dispose();
    }
    super.dispose();
  }

  // Shop.
  var bulbs = 2;
  var express = false;
  var pay = 'card';

  // Settings.
  var emailUpdates = true;
  var pushUpdates = true;
  var usageData = false;
  var awayLights = true;
  var volume = 4;

  int get lampPrice => 32;
  int get bulbPrice => 4;
  int get delivery => express ? 6 : 0;
  int get total => lampPrice + bulbs * bulbPrice + delivery;

  List<HearthDevice> inRoom(String room) =>
      devices.where((d) => d.room == room).toList();

  void change(VoidCallback edit) {
    edit();
    notifyListeners();
  }
}

/// Pounds with pence: '£40.00'.
String hearthMoney(int pounds) => '£$pounds.00';

/// Degrees with one place: '21.5°'.
String hearthDegrees(double value) => '${value.toStringAsFixed(1)}°';

/// The app's three layouts, by the window: a phone under 600, a tablet to the desk's 1024, and the desk.
enum HearthSize { phone, tablet, desk }

/// The layout [context]'s window takes.
HearthSize hearthSizeOf(BuildContext context) {
  if (NeumorphicTheme.of(context).desk) return HearthSize.desk;
  return MediaQuery.sizeOf(context).width >= 600
      ? HearthSize.tablet
      : HearthSize.phone;
}

/// The app. [route] is the screen it shows; [onRoute] asks for another. [onGallery] leaves for the gallery;
/// [brightness], [onBrightness], [customizing] and [onCustomize] are the gallery's day and night and its Customize,
/// carried here so a preset can be tried on the app; [panel] is the Customize panel while it is open.
class HearthApp extends StatefulWidget {
  const HearthApp({
    super.key,
    required this.route,
    required this.onRoute,
    required this.onGallery,
    required this.brightness,
    required this.onBrightness,
    required this.customizing,
    required this.onCustomize,
    this.panel,
    this.start = const HearthStart(),
  });

  final String route;
  final ValueChanged<String> onRoute;
  final VoidCallback onGallery;
  final Brightness brightness;
  final ValueChanged<Brightness> onBrightness;
  final bool customizing;
  final VoidCallback onCustomize;
  final Widget? panel;

  /// The state the app first opens in.
  final HearthStart start;

  @override
  State<HearthApp> createState() => _HearthAppState();
}

class _HearthAppState extends State<HearthApp> {
  final _home = HearthHome();

  /// The opening state, until the first frame has shown it: a screen opened later opens plain.
  late var _start = widget.start;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (_start.ways && !NeumorphicTheme.of(context).desk) _showWays(context);
      _start = const HearthStart();
    });
  }

  @override
  void dispose() {
    _home.dispose();
    super.dispose();
  }

  int get _index {
    final i = hearthScreens.indexWhere((s) => s.id == widget.route);
    return i < 0 ? 0 : i;
  }

  List<NeumorphicNavItem> get _nav => [
    for (final s in hearthScreens)
      NeumorphicNavItem(
        label: Text(kitSay(context, s.title)),
        icon: Icon(s.icon),
        key: Key('hearth-nav-${s.id}'),
        onPressed: () => widget.onRoute(s.id),
      ),
  ];

  /// The way back to the gallery on a phone or a tablet: one quiet key at the top, opening a sheet with the
  /// gallery, day and night, and Customize.
  Widget _galleryKey(BuildContext context) => NeumorphicRoundButton(
    const Icon(NeumorphicGlyphs.layoutGrid),
    key: const Key('hearth-gallery'),
    semanticLabel: kitSay(context, 'Gallery'),
    onPressed: () => _showWays(context),
  );

  /// The gallery's ways in a sheet: day and night, Customize, and back to the gallery.
  Future<void> _showWays(BuildContext context) =>
      showNeumorphicBottomSheet<void>(
        context,
        // The sheet's own context: the key's may be gone by the time the sheet rebuilds.
        builder: (sheet) => NeumorphicBottomSheet(
          title: Text(kitSay(sheet, 'Neumorphism gallery')),
          child: _GalleryWays(
            brightness: widget.brightness,
            onBrightness: (b) {
              Navigator.pop(sheet);
              widget.onBrightness(b);
            },
            onCustomize: () {
              Navigator.pop(sheet);
              widget.onCustomize();
            },
            onGallery: () {
              Navigator.pop(sheet);
              widget.onGallery();
            },
            customizing: widget.customizing,
          ),
        ),
      );

  Widget _screen(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final screen = hearthScreens[_index];
    final body = ListenableBuilder(
      listenable: _home,
      builder: (context, _) => switch (screen.id) {
        'list' => _DevicesScreen(home: _home, start: _start),
        'checkout' => _ShopScreen(home: _home),
        'form' => _AccountScreen(home: _home, start: _start),
        'settings' => _SettingsScreen(home: _home),
        _ => _HomeScreen(home: _home),
      },
    );
    return NeumorphicScaffold(
      key: ValueKey('hearth-${screen.id}'),
      actions: [if (!t.desk) _galleryKey(context)],
      // A phone's checkout keeps its total and Pay at the foot in the tab bar's own slab (below).
      railFoot: [
        _GalleryWays(
          brightness: widget.brightness,
          onBrightness: widget.onBrightness,
          onCustomize: widget.onCustomize,
          onGallery: widget.onGallery,
          customizing: widget.customizing,
        ),
      ],
      body: widget.panel == null
          ? body
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              spacing: 28,
              children: [widget.panel!, body],
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final width = MediaQuery.sizeOf(context).width;
    final nav = _nav;
    final scope = NeumorphicChromeScope(
      brand: const NeumorphicBrand(name: Text('Hearth')),
      nav: nav,
      selectedIndex: _index,
      child: Builder(builder: _screen),
    );
    if (t.desk) return scope;
    if (width >= 600) {
      return ColoredBox(
        color: t.colors.ground,
        child: Row(
          children: [
            NeumorphicNavigationRail(
              key: const Key('hearth-rail'),
              semanticLabel: 'Hearth',
              items: nav,
              selectedIndex: _index,
              onDestinationSelected: (i) => widget.onRoute(hearthScreens[i].id),
            ),
            Expanded(
              child: hearthScreens[_index].id == 'checkout'
                  // A tablet's checkout keeps its total and Pay in view at the foot, as a phone's does: under both
                  // sections, stacked, the page's one act stood past the fold.
                  ? Column(
                      children: [
                        Expanded(child: scope),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                          child: NeumorphicCard(
                            children: [
                              ListenableBuilder(
                                listenable: _home,
                                builder: (context, _) => _PayBar(home: _home),
                              ),
                            ],
                          ),
                        ),
                      ],
                    )
                  : scope,
            ),
          ],
        ),
      );
    }
    return ColoredBox(
      color: t.colors.ground,
      child: Column(
        children: [
          Expanded(child: scope),
          NeumorphicNavigationBar(
            key: const Key('hearth-bar'),
            items: nav,
            selectedIndex: _index,
            onDestinationSelected: (i) => widget.onRoute(hearthScreens[i].id),
            // The checkout's total and Pay over the tabs, one slab: a bar of its own stacked on the tab bar.
            header: hearthScreens[_index].id == 'checkout'
                ? ListenableBuilder(
                    listenable: _home,
                    builder: (context, _) => _PayBar(home: _home),
                  )
                : null,
          ),
        ],
      ),
    );
  }
}

/// The gallery's day and night, its Customize and the way back to it: at the pilaster's foot on a desk, in a sheet
/// behind the top's key elsewhere.
class _GalleryWays extends StatelessWidget {
  const _GalleryWays({
    required this.brightness,
    required this.onBrightness,
    required this.onCustomize,
    required this.onGallery,
    required this.customizing,
  });

  final Brightness brightness;
  final ValueChanged<Brightness> onBrightness;
  final VoidCallback onCustomize, onGallery;
  final bool customizing;

  // Day and night, Customize and the way back share one width. Past a phone the look holds a wide key to 320 and the
  // day-and-night switch to its own narrower width, so in a tablet's sheet the three stood at two widths; held to
  // 320 together, each takes it.
  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.centerStart,
    heightFactor: 1,
    child: ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth:
            NeumorphicWindow.forWidth(MediaQuery.sizeOf(context).width) ==
                NeumorphicWindow.compact
            ? double.infinity
            : 320,
      ),
      child: _ways(context),
    ),
  );

  Widget _ways(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    spacing: 12,
    children: [
      NeumorphicSegmentedButton<Brightness>(
        key: const Key('hearth-appearance'),
        semanticLabel: kitSay(context, 'Appearance'),
        value: brightness,
        segments: [
          NeumorphicButtonSegment(
            Brightness.light,
            label: Text(kitSay(context, 'Day')),
          ),
          NeumorphicButtonSegment(
            Brightness.dark,
            label: Text(kitSay(context, 'Night')),
          ),
        ],
        onChanged: onBrightness,
      ),
      // Raised keys, as the gallery's own rail's Customize is: flat text keys at the foot read as out of use.
      NeumorphicButton(
        key: const Key('hearth-customize'),
        icon: const Icon(NeumorphicGlyphs.slidersHorizontal),
        wide: true,
        onPressed: onCustomize,
        child: Text(
          kitSay(context, customizing ? 'Close Customize' : 'Customize'),
        ),
      ),
      NeumorphicButton(
        key: const Key('hearth-back-to-gallery'),
        icon: const Icon(NeumorphicGlyphs.layoutGrid),
        wide: true,
        onPressed: onGallery,
        child: Text(kitSay(context, 'Back to the gallery')),
      ),
    ],
  );
}

// ------------------------------------------------------------------------------------------------------------- Home

/// Home: the room you are in, warming to what it is set to; its lights; the house. The dial leads.
class _HomeScreen extends StatelessWidget {
  const _HomeScreen({required this.home});
  final HearthHome home;

  @override
  Widget build(BuildContext context) {
    final room = home.rooms[home.room];
    final lights = home.inRoom(room.name);
    final on = lights.where((d) => d.on).length;
    final warming = room.target > room.now;
    final head = NeumorphicPageHead(
      overline: Text(kitSay(context, '14 Harbour Street')),
      title: Text(kitSay(context, room.name)),
      subtitle: Text(
        on == 0
            ? kitSay(context, 'The lights are off.')
            : on == 1
            ? kitSay(context, 'One light is on.')
            : kitSayf(context, '{0} lights are on.', [on]),
      ),
    );
    final dial = NeumorphicDial(
      key: const Key('hearth-dial'),
      value: room.target,
      min: 10,
      max: 30,
      now: room.now,
      label: kitSay(context, warming ? 'Warming to' : 'Holding at'),
      labelIcon: Icon(warming ? NeumorphicGlyphs.flame : null),
      figure: hearthDegrees(room.target),
      sub: kitSayf(context, 'Now {0}', [hearthDegrees(room.now)]),
      onDecrease: room.target <= 10
          ? null
          : () => home.change(() => room.target -= .5),
      onIncrease: room.target >= 30
          ? null
          : () => home.change(() => room.target += .5),
    );
    final lightsSet = NeumorphicListSection(
      label: Text(kitSay(context, 'Lights')),
      children: [
        for (final (i, d) in lights.indexed)
          NeumorphicLevelRow(
            key: Key('hearth-light-${d.id}'),
            icon: Icon(d.icon),
            title: Text(kitSay(context, d.name)),
            state: Text(d.stateIn(context)),
            value: d.on,
            level: d.dims ? d.level : null,
            isFirst: i == 0,
            onChanged: (v) => home.change(() => d.on = v),
            onLevelChanged: d.dims
                ? (v) => home.change(() => d.level = v)
                : null,
          ),
      ],
    );
    final house = NeumorphicRelief(
      key: const Key('hearth-house'),
      title: '14',
      subtitle: kitSay(context, 'Harbour Street'),
      count: kitSayf(context, '*{0} of {1}* on', [
        home.devices.where((d) => d.on).length,
        home.devices.length,
      ]),
      courses: [
        for (final floor in ['Upper', 'Ground'])
          NeumorphicCourse(kitSay(context, floor), [
            for (final (i, r) in home.rooms.indexed)
              if (r.floor == floor)
                NeumorphicBay(
                  name: kitSay(context, r.name),
                  figure: hearthDegrees(r.now),
                  note: i == home.room ? kitSay(context, 'Here') : null,
                  lit: _lit(home.inRoom(r.name)),
                  onPressed: () => home.change(() => home.room = i),
                ),
          ]),
      ],
      ground: [
        NeumorphicGroundNote(
          kitSay(context, 'Door locked'),
          icon: const Icon(NeumorphicGlyphs.lock),
        ),
        NeumorphicGroundNote(
          kitSay(context, 'Garden'),
          icon: const Icon(NeumorphicGlyphs.trees),
        ),
      ],
    );
    final rooms = NeumorphicWallSet(
      title: Text(kitSay(context, 'Rooms')),
      subtitle: Text(kitSay(context, 'Press one to set it')),
      child: house,
    );
    // A phone's house would be a thumbnail too small to press: its rooms are a list, the one you are in chosen.
    final roomList = NeumorphicListSection(
      key: const Key('hearth-rooms'),
      label: Text(kitSay(context, 'Rooms')),
      children: [
        for (final (i, r) in home.rooms.indexed)
          NeumorphicListTile(
            key: Key('hearth-room-$i'),
            title: Text(kitSay(context, r.name)),
            subtitle: Text(
              kitSay(context, r.floor == 'Upper' ? 'Upstairs' : 'Ground floor'),
            ),
            trailing: Text(hearthDegrees(r.now)),
            selected: i == home.room,
            isFirst: i == 0,
            onPressed: () => home.change(() => home.room = i),
          ),
      ],
    );
    // The day so far, under the heat it paid for: what the house used and what that cost.
    final used = home.devices.fold<double>(
      0,
      (a, d) => a + (double.tryParse(d.today.split(' ').first) ?? 0),
    );
    final today = NeumorphicStats(key: const Key('hearth-today'), [
      NeumorphicStat(
        label: Text(kitSay(context, 'Outside')),
        value: Text('9°'),
      ),
      NeumorphicStat(
        label: Text(kitSay(context, 'Used today')),
        value: Text(used.toStringAsFixed(1)),
        unit: Text('kWh'),
      ),
      NeumorphicStat(
        label: Text(kitSay(context, 'Cost today')),
        value: Text('£${(used * .28).toStringAsFixed(2)}'),
      ),
    ]);
    return switch (hearthSizeOf(context)) {
      HearthSize.desk => NeumorphicSections(
        children: [
          head,
          NeumorphicRow(
            spans: const [7, 5],
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                spacing: 28,
                children: [dial, today],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                spacing: 28,
                children: [lightsSet, rooms],
              ),
            ],
          ),
        ],
      ),
      // The dial alone on its line; under it the lights beside the house.
      HearthSize.tablet => NeumorphicSections(
        children: [
          head,
          dial,
          today,
          NeumorphicRow(spans: const [1, 1], children: [lightsSet, rooms]),
        ],
      ),
      // What a person does first on a phone is the heat and the lights; the day's figures come last.
      HearthSize.phone => NeumorphicSections(
        children: [head, dial, lightsSet, roomList, today],
      ),
    };
  }

  static double _lit(List<HearthDevice> lights) {
    final on = lights.where((d) => d.on);
    if (on.isEmpty) return 0;
    return on
        .map((d) => d.dims ? d.level : 1.0)
        .reduce((a, b) => a > b ? a : b);
  }
}

// ---------------------------------------------------------------------------------------------------------- Devices

/// Devices: every device in the house, found by name or room; the open one beside the list on a desk, its own page
/// on a phone. What a person scans for, the name, leads each row.
class _DevicesScreen extends StatefulWidget {
  const _DevicesScreen({required this.home, required this.start});
  final HearthHome home;
  final HearthStart start;

  @override
  State<_DevicesScreen> createState() => _DevicesScreenState();
}

/// The add dialog owns its field's controller, so the field keeps it while the dialog's route animates out.
class _AddDevice extends StatefulWidget {
  const _AddDevice({required this.rooms});

  final List<String> rooms;

  @override
  State<_AddDevice> createState() => _AddDeviceState();
}

class _AddDeviceState extends State<_AddDevice> {
  final _name = TextEditingController();
  late var _room = widget.rooms.first;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => NeumorphicDialog(
    title: Text(kitSay(context, 'Add a device')),
    message: Text(
      kitSay(
        context,
        'Switch it on and hold its button for three seconds; it joins your home.',
      ),
    ),
    actions: [
      NeumorphicButton.text(
        onPressed: () => Navigator.pop(context),
        child: Text(kitSay(context, 'Cancel')),
      ),
      NeumorphicButton.filled(
        key: const Key('hearth-add-confirm'),
        onPressed: () => Navigator.pop(context, (_name.text.trim(), _room)),
        child: Text(kitSay(context, 'Add device')),
      ),
    ],
    content: [
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        spacing: 20,
        children: [
          NeumorphicTextField(
            key: const Key('hearth-add-name'),
            labelText: kitSay(context, 'Name'),
            hintText: kitSay(context, 'Hall lamp'),
            controller: _name,
          ),
          NeumorphicSelect<String>(
            labelText: kitSay(context, 'Room'),
            value: _room,
            options: [
              for (final r in widget.rooms)
                NeumorphicMenuItem(r, label: Text(kitSay(context, r))),
            ],
            onChanged: (v) => setState(() => _room = v),
          ),
        ],
      ),
    ],
  );
}

class _DevicesScreenState extends State<_DevicesScreen> {
  late var _query = widget.start.search;
  late final _search = TextEditingController(text: widget.start.search);

  HearthHome get home => widget.home;

  @override
  void initState() {
    super.initState();
    final start = widget.start;
    if (start.device == null && !start.adding) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final device = home.devices.where((d) => d.id == start.device);
      if (device.isNotEmpty) {
        if (hearthSizeOf(context) == HearthSize.phone) {
          _openOnPhone(device.first);
        } else {
          home.change(() => home.open = device.first.id);
        }
      }
      if (start.adding) _add();
    });
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    final added = await showNeumorphicDialog<(String, String)>(
      context,
      builder: (context) =>
          _AddDevice(rooms: [for (final r in home.rooms) r.name]),
    );
    if (added == null || !mounted) return;
    final (words, room) = added;
    final device = HearthDevice(
      id: 'new-${home.devices.length}',
      name: words.isEmpty ? 'New lamp' : words,
      room: room,
      icon: NeumorphicGlyphs.lamp,
      kind: 'Warm white bulb, 2700\u00A0K',
      fitted: 'Today',
      schedule: 'No schedule',
      today: '0.0 kWh',
    );
    home.change(() {
      home.devices.add(device);
      home.open = device.id;
    });
    if (mounted) {
      showNeumorphicSnackBar(
        context,
        message: kitSayf(context, '{0} joined your home.', [
          kitSay(context, device.name),
        ]),
      );
    }
  }

  void _openOnPhone(HearthDevice device) {
    home.change(() => home.open = device.id);
    // An app's own route, pushed with the look's page change on every platform.
    Navigator.of(context).push(
      NeumorphicPageRoute<void>(
        builder: (context) => ListenableBuilder(
          listenable: home,
          builder: (context, _) => NeumorphicScaffold(
            topBar: NeumorphicAppBar(
              title: Text(kitSay(context, device.name)),
              subtitle: Text(kitSay(context, device.room)),
              leading: const NeumorphicBackButton(),
            ),
            body: _DeviceDetail(home: home, device: device, page: true),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final size = hearthSizeOf(context);
    final shown = [
      for (final d in home.devices)
        if (kitFinds(context, d.name, _query) ||
            kitFinds(context, d.room, _query))
          d,
    ];
    final on = home.devices.where((d) => d.on).length;
    // Adding is the screen's second job: a key at the head's end, not the act. Beside the search it stood a round key
    // by a field of another height on a desk, where a field keeps its 48 and a key's face is compact.
    final head = NeumorphicPageHead(
      title: Text(kitSay(context, 'Devices')),
      subtitle: Text(
        kitSayf(context, '{0} in your home, {1} on', [home.devices.length, on]),
      ),
      trailing: NeumorphicRoundButton(
        const Icon(NeumorphicGlyphs.plus),
        key: const Key('hearth-add'),
        semanticLabel: kitSay(context, 'Add a device'),
        onPressed: _add,
      ),
    );
    final find = NeumorphicSearchField(
      key: const Key('hearth-search'),
      labelText: kitSay(context, 'Search devices'),
      hintText: kitSay(context, 'Search by name or room'),
      controller: _search,
      onChanged: (v) => setState(() => _query = v),
    );
    final list = shown.isEmpty
        ? NeumorphicEmptyState(
            icon: const Icon(NeumorphicGlyphs.search),
            title: Text(kitSayf(context, 'Nothing called "{0}"', [_query])),
            body: Text(kitSay(context, 'Try a room: kitchen, hall or study.')),
          )
        : NeumorphicListSection(
            children: [
              for (final (i, d) in shown.indexed)
                NeumorphicListTile(
                  key: Key('hearth-device-${d.id}'),
                  title: Text(kitSay(context, d.name)),
                  subtitle: Text(kitSay(context, d.room)),
                  isFirst: i == 0,
                  leading: Icon(d.icon, size: 22),
                  trailing: Text(
                    d.stateIn(context),
                    style: t.textTheme.caption.copyWith(
                      color: d.on ? t.colors.ink : t.colors.inkTertiary,
                      fontWeight: d.on ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                  // From a tablet up the open device stands beside the list: its row is the chosen one.
                  selected: size != HearthSize.phone && d.id == home.open,
                  onPressed: size == HearthSize.phone
                      ? () => _openOnPhone(d)
                      : () => home.change(() => home.open = d.id),
                ),
            ],
          );
    if (size == HearthSize.phone) {
      return NeumorphicSections(children: [head, find, list]);
    }
    // From a tablet up, the list beside the device it opened, while the search still shows it: a search that hides it
    // closes the pane, and one that finds nothing leaves the list's own word on why, with nothing beside it.
    final open = shown.where((d) => d.id == home.open).firstOrNull;
    return NeumorphicSections(
      children: [
        head,
        NeumorphicRow(
          spans: size == HearthSize.desk ? const [5, 7] : const [1, 1],
          from: NeumorphicWindow.medium,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              spacing: 20,
              children: [find, list],
            ),
            if (shown.isEmpty)
              const SizedBox.shrink()
            else if (open == null)
              NeumorphicEmptyState(
                icon: const Icon(NeumorphicGlyphs.lamp),
                title: Text(kitSay(context, 'No device open')),
                body: Text(kitSay(context, 'Choose one from the list.')),
              )
            else
              _DeviceDetail(home: home, device: open),
          ],
        ),
      ],
    );
  }
}

/// One device: its control first, then what it is, when it runs and what it used; removing it last and quiet.
class _DeviceDetail extends StatelessWidget {
  const _DeviceDetail({
    required this.home,
    required this.device,
    this.page = false,
  });
  final HearthHome home;
  final HearthDevice device;

  /// It is a phone's page, under its own top: no head of its own.
  final bool page;

  Future<void> _remove(BuildContext context) async {
    final gone = await showNeumorphicDialog<bool>(
      context,
      builder: (context) => NeumorphicDialog(
        title: Text(
          kitSayf(context, 'Remove {0}?', [kitSay(context, device.name)]),
        ),
        message: Text(
          kitSay(
            context,
            'It leaves your home and its schedule stops. You can add it again later.',
          ),
        ),
        actions: [
          NeumorphicButton.text(
            onPressed: () => Navigator.pop(context, false),
            child: Text(kitSay(context, 'Keep it')),
          ),
          NeumorphicButton(
            isDestructiveAction: true,
            key: const Key('hearth-remove-confirm'),
            onPressed: () => Navigator.pop(context, true),
            child: Text(kitSay(context, 'Remove')),
          ),
        ],
      ),
    );
    if (gone != true || !context.mounted) return;
    if (page) Navigator.pop(context);
    home.change(() {
      home.devices.remove(device);
      home.open = home.devices.firstOrNull?.id;
    });
  }

  @override
  Widget build(BuildContext context) {
    final card = NeumorphicCard(
      key: Key('hearth-detail-${device.id}'),
      title: page ? null : Text(kitSay(context, device.name)),
      subtitle: page ? null : Text(kitSay(context, device.room)),
      // Ruled rows: the rules space them, so each row's words stand midway between its rules.
      gap: 0,
      children: [
        NeumorphicLevelRow(
          icon: Icon(device.icon),
          title: Text(kitSay(context, device.on ? 'On' : 'Off')),
          state: Text(
            device.dims
                ? kitSayf(context, 'Brightness {0}%', [
                    (device.level * 100).round(),
                  ])
                : kitSay(context, device.kind),
          ),
          value: device.on,
          level: device.dims ? device.level : null,
          isFirst: true,
          onChanged: (v) => home.change(() => device.on = v),
          onLevelChanged: device.dims
              ? (v) => home.change(() => device.level = v)
              : null,
        ),
        NeumorphicKvRow(
          label: Text(kitSay(context, 'Bulb')),
          value: Text(kitSay(context, device.kind)),
        ),
        NeumorphicKvRow(
          label: Text(kitSay(context, 'Schedule')),
          value: Text(kitSay(context, device.schedule)),
        ),
        NeumorphicKvRow(
          label: Text(kitSay(context, 'Used today')),
          value: Text(device.today),
        ),
        NeumorphicKvRow(
          label: Text(kitSay(context, 'Fitted')),
          value: Text(kitSay(context, device.fitted)),
        ),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: 28,
      children: [
        card,
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: NeumorphicButton(
            isDestructiveAction: true,
            key: const Key('hearth-remove'),
            onPressed: () => _remove(context),
            child: Text(kitSay(context, 'Remove from home')),
          ),
        ),
      ],
    );
  }
}

// ------------------------------------------------------------------------------------------------------------- Shop

/// Shop's checkout: a desk lamp and its bulbs, to the door. The total leads; paying is the act.
class _ShopScreen extends StatelessWidget {
  const _ShopScreen({required this.home});
  final HearthHome home;

  Widget _addressField(BuildContext context, _AddressField field) {
    final value = home._addressValue(context, field);
    return NeumorphicTextField(
      key: Key('hearth-${field.name}'),
      labelText: kitSay(context, field.label),
      initialValue: value,
      focusNode: home._addressFocus[field],
      errorText: home._validateAddress && value.trim().isEmpty
          ? kitSay(context, field.error)
          : null,
      onChanged: (text) {
        final wasEmpty = home._addressValue(context, field).trim().isEmpty;
        if (home._validateAddress && wasEmpty != text.trim().isEmpty) {
          home.change(() => home._address[field] = text);
        } else {
          home._address[field] = text;
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final order = _Order(home: home);
    final delivery = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: 20,
      children: [
        NeumorphicSectionHeader(title: Text(kitSay(context, 'Deliver to'))),
        _addressField(context, _AddressField.street),
        NeumorphicRow(
          spans: const [7, 5],
          children: [
            _addressField(context, _AddressField.town),
            _addressField(context, _AddressField.postcode),
          ],
        ),
        NeumorphicRadioGroup<bool>(
          key: const Key('hearth-delivery'),
          semanticLabel: kitSay(context, 'Delivery'),
          value: home.express,
          options: [
            NeumorphicRadio(
              false,
              label: Text(kitSay(context, 'Standard')),
              note: Text(kitSay(context, 'Monday 16 November')),
              trailingText: Text(kitSay(context, 'Free')),
            ),
            NeumorphicRadio(
              true,
              label: Text(kitSay(context, 'Next day')),
              note: Text(kitSay(context, 'Tomorrow by 18:00')),
              trailingText: Text('£6.00'),
            ),
          ],
          onChanged: (v) => home.change(() => home.express = v),
        ),
        NeumorphicFormGroup(
          labelText: kitSay(context, 'Pay with'),
          child: NeumorphicSegmentedButton<String>(
            key: const Key('hearth-pay-with'),
            semanticLabel: kitSay(context, 'Pay with'),
            value: home.pay,
            segments: [
              NeumorphicButtonSegment(
                'card',
                label: Text(kitSay(context, 'Card')),
                icon: const Icon(NeumorphicGlyphs.creditCard),
              ),
              NeumorphicButtonSegment(
                'bank',
                label: Text(kitSay(context, 'Bank')),
              ),
              NeumorphicButtonSegment(
                'later',
                label: Text(kitSay(context, 'Later')),
              ),
            ],
            onChanged: (v) => home.change(() => home.pay = v),
          ),
        ),
      ],
    );
    final head = NeumorphicPageHead(
      title: Text(kitSay(context, 'Checkout')),
      subtitle: Text(kitSay(context, 'A desk lamp for the study, and bulbs.')),
    );
    final size = hearthSizeOf(context);
    if (size == HearthSize.phone) {
      return NeumorphicSections(children: [head, order, delivery]);
    }
    // The order beside the form, the act under the order: on a tablet too, so its width holds both.
    return NeumorphicSections(
      children: [
        head,
        NeumorphicRow(
          spans: size == HearthSize.desk ? const [7, 5] : const [1, 1],
          from: NeumorphicWindow.medium,
          children: [
            delivery,
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              spacing: 20,
              children: [
                order,
                // A tablet's Pay is at its foot (the shell's).
                if (size == HearthSize.desk) _PayButton(home: home),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

/// The order: each line a list row with its price, the bulbs with their count under their words, delivery, the total.
class _Order extends StatelessWidget {
  const _Order({required this.home});
  final HearthHome home;

  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    Widget price(int pounds) => Text(
      hearthMoney(pounds),
      style: t.textTheme.body.copyWith(fontWeight: FontWeight.w700).tabular,
    );
    return NeumorphicCard(
      key: const Key('hearth-order'),
      title: Text(kitSay(context, 'Your order')),
      gap: 0,
      children: [
        NeumorphicListTile(
          isFirst: true,
          leading: const NeumorphicIconWell(Icon(NeumorphicGlyphs.lamp)),
          title: Text(kitSay(context, 'Arc desk lamp')),
          subtitle: Text(kitSay(context, 'Porcelain, 42 cm')),
          trailing: price(home.lampPrice),
        ),
        NeumorphicListTile(
          leading: const NeumorphicIconWell(Icon(NeumorphicGlyphs.lightbulb)),
          title: Text(kitSay(context, 'Bulbs')),
          subtitle: Text(
            kitSayf(context, 'Warm white, {0} each', [
              hearthMoney(home.bulbPrice),
            ]),
          ),
          trailing: price(home.bulbs * home.bulbPrice),
          action: NeumorphicNumberField(
            key: const Key('hearth-bulbs'),
            value: home.bulbs.toDouble(),
            min: 1,
            max: 9,
            labelText: kitSay(context, 'Bulbs'),
            onChanged: (value) =>
                home.change(() => home.bulbs = (value ?? 1).round()),
          ),
        ),
        NeumorphicKvRow(
          label: Text(kitSay(context, 'Delivery')),
          value: Text(
            home.delivery == 0
                ? kitSay(context, 'Free')
                : hearthMoney(home.delivery),
          ),
        ),
        NeumorphicTotalRow(
          label: Text(kitSay(context, 'Total')),
          value: Text(hearthMoney(home.total)),
          key: const Key('hearth-total'),
        ),
      ],
    );
  }
}

Future<void> _pay(BuildContext context, HearthHome home) async {
  for (final field in _AddressField.values) {
    if (home._addressValue(context, field).trim().isEmpty) {
      home.change(() => home._validateAddress = true);
      home._addressFocus[field]!.requestFocus();
      return;
    }
  }
  await showNeumorphicDialog<void>(
    context,
    builder: (context) => NeumorphicDialog(
      title: Text(kitSay(context, 'Order placed')),
      message: Text(
        kitSayf(
          context,
          'Your desk lamp and {0} bulbs arrive {1}. We sent the receipt to {2}.',
          [
            home.bulbs,
            kitSay(
              context,
              home.express ? 'tomorrow by 18:00' : 'on Monday 16 November',
            ),
            home.receiptEmail,
          ],
        ),
      ),
      actions: [
        NeumorphicButton.filled(
          key: const Key('hearth-paid'),
          onPressed: () => Navigator.pop(context),
          child: Text(kitSay(context, 'Done')),
        ),
      ],
    ),
  );
}

class _PayButton extends StatelessWidget {
  const _PayButton({required this.home, this.sum = true});
  final HearthHome home;

  /// Whether the key says the sum: not beside the total, where it said it twice and broke in two at large text.
  final bool sum;
  @override
  // As wide as the order above it: a narrower one flush to its end stood under the card aligned to nothing.
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: NeumorphicButton.filled(
      key: const Key('hearth-pay'),
      wide: true,
      onPressed: () => _pay(context, home),
      child: Text(
        sum
            ? kitSayf(context, 'Pay {0}', [hearthMoney(home.total)])
            : kitSay(context, 'Pay'),
      ),
    ),
  );
}

/// A phone's and a tablet's foot on the checkout: the total beside the act.
class _PayBar extends StatelessWidget {
  const _PayBar({required this.home});
  final HearthHome home;
  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    return Row(
      children: [
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(kitSay(context, 'Total'), style: t.textTheme.caption),
            Text(hearthMoney(home.total), style: t.textTheme.value.tabular),
          ],
        ),
        const SizedBox(width: 20),
        Expanded(child: _PayButton(home: home, sum: false)),
      ],
    );
  }
}

// ---------------------------------------------------------------------------------------------------------- Account

/// Account: who you are to the house. Your name leads; saving is the act.
class _AccountScreen extends StatefulWidget {
  const _AccountScreen({required this.home, required this.start});
  final HearthHome home;
  final HearthStart start;

  @override
  State<_AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<_AccountScreen> {
  // The names in the reader's own script, as a person there would have typed them.
  late final _first = TextEditingController(
    text: widget.home.firstName ?? kitSay(context, 'Alex'),
  );
  late final _last = TextEditingController(
    text: widget.home.lastName ?? kitSay(context, 'Morgan'),
  );
  late final _email = TextEditingController(
    text: widget.start.email ?? widget.home.receiptEmail,
  );
  late final _phone = TextEditingController(text: widget.home.phone);
  late var _country = widget.home.country;

  /// Set when Save finds the email unusable; cleared as the person types.
  String? _emailError;

  @override
  void initState() {
    super.initState();
    // An email the app opened with is one the person typed and saved.
    if (widget.start.email != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _save();
      });
    }
  }

  void _save() {
    final email = _email.text.trim();
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      setState(
        () => _emailError = kitSay(
          context,
          'Enter an email address, like name@example.com.',
        ),
      );
      return;
    }
    widget.home.change(() {
      widget.home
        ..firstName = _first.text.trim()
        ..lastName = _last.text.trim()
        ..receiptEmail = email
        ..phone = _phone.text.trim()
        ..country = _country;
    });
    showNeumorphicSnackBar(
      context,
      message: kitSayf(context, 'Saved. Your receipts go to {0}.', [email]),
    );
  }

  @override
  void dispose() {
    _first.dispose();
    _last.dispose();
    _email.dispose();
    _phone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final initials =
        '${_first.text.characters.firstOrNull ?? ''}'
        '${_last.text.characters.firstOrNull ?? ''}';
    final name = '${_first.text} ${_last.text}'.trim();
    final form = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: 20,
      children: [
        // First and last name side by side wherever the form is a tablet's width.
        NeumorphicRow(
          spans: const [1, 1],
          from: NeumorphicWindow.medium,
          children: [
            NeumorphicTextField(
              key: const Key('hearth-first'),
              labelText: kitSay(context, 'First name'),
              controller: _first,
              autofillHints: const [AutofillHints.givenName],
              onChanged: (_) => setState(() {}),
            ),
            NeumorphicTextField(
              key: const Key('hearth-last'),
              labelText: kitSay(context, 'Last name'),
              controller: _last,
              autofillHints: const [AutofillHints.familyName],
              onChanged: (_) => setState(() {}),
            ),
          ],
        ),
        NeumorphicTextField(
          key: const Key('hearth-email'),
          labelText: kitSay(context, 'Email'),
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          autofillHints: const [AutofillHints.email],
          helperText: kitSay(
            context,
            'Receipts and the weekly summary go here.',
          ),
          errorText: _emailError,
          onChanged: (_) {
            if (_emailError != null) setState(() => _emailError = null);
          },
        ),
        NeumorphicTextField(
          labelText: kitSay(context, 'Phone'),
          controller: _phone,
          keyboardType: TextInputType.phone,
          autofillHints: const [AutofillHints.telephoneNumber],
          helperText: kitSay(
            context,
            'For the courier, on delivery days only.',
          ),
        ),
        NeumorphicSelect<String>(
          key: const Key('hearth-country'),
          labelText: kitSay(context, 'Country'),
          value: _country,
          options: [
            for (final c in const [
              'United Kingdom',
              'Ireland',
              'United States',
            ])
              NeumorphicMenuItem(c, label: Text(kitSay(context, c))),
          ],
          onChanged: (v) => setState(() => _country = v),
        ),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: NeumorphicButton.filled(
            key: const Key('hearth-save'),
            // A phone's act spans the form; with room it stands at the end, on the fields' edge.
            wide: hearthSizeOf(context) == HearthSize.phone,
            onPressed: _save,
            child: Text(kitSay(context, 'Save details')),
          ),
        ),
      ],
    );
    final head = NeumorphicPageHead(title: Text(kitSay(context, 'Account')));
    // Who it is leads: the face and the name, then what they share.
    final identity = Row(
      children: [
        NeumorphicAvatar(initials, size: 56, name: name),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: t.textTheme.value),
              Text(
                kitSay(context, 'Member since March 2024'),
                style: t.textTheme.caption,
              ),
            ],
          ),
        ),
      ],
    );
    final size = hearthSizeOf(context);
    // A phone shows the same card over the form: without it the home, who it is shared with and the plan were gone.
    final who = NeumorphicCard(
      key: const Key('hearth-who'),
      children: [
        identity,
        // The rows in their own list, not on the card's gap: each row's words stand midway between its rules.
        NeumorphicList(
          children: [
            NeumorphicKvRow(
              label: Text(kitSayIn(context, 'Home', 'house')),
              value: Text(kitSay(context, '14 Harbour Street')),
              isFirst: true,
            ),
            NeumorphicKvRow(
              label: Text(kitSay(context, 'Shared with')),
              value: Text(kitSay(context, 'Sam and Jordan')),
            ),
            NeumorphicKvRow(
              label: Text(kitSay(context, 'Plan')),
              value: Text(kitSay(context, 'Hearth Plus, renews 1\u00a0March')),
            ),
          ],
        ),
      ],
    );
    return NeumorphicSections(
      children: [
        head,
        if (size == HearthSize.desk)
          // The card is as tall as what it holds, not the form's height beside it.
          NeumorphicRow(
            spans: const [7, 5],
            children: [
              form,
              Align(alignment: AlignmentDirectional.topStart, child: who),
            ],
          )
        else ...[
          who,
          form,
        ],
      ],
    );
  }
}

// --------------------------------------------------------------------------------------------------------- Settings

/// Settings: each switch applies as it moves; there is nothing to save. Leaving the home is last and quiet.
class _SettingsScreen extends StatelessWidget {
  const _SettingsScreen({required this.home});
  final HearthHome home;

  Future<void> _leave(BuildContext context) => showNeumorphicDialog<void>(
    context,
    builder: (context) => NeumorphicDialog(
      title: Text(kitSay(context, 'Leave 14 Harbour Street?')),
      message: Text(
        kitSay(
          context,
          'Its devices and schedules stay with Sam and Jordan. You can be invited back.',
        ),
      ),
      actions: [
        NeumorphicButton.text(
          onPressed: () => Navigator.pop(context),
          child: Text(kitSay(context, 'Stay')),
        ),
        NeumorphicButton(
          isDestructiveAction: true,
          onPressed: () => Navigator.pop(context),
          child: Text(kitSay(context, 'Leave home')),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final notices = NeumorphicListSection(
      label: Text(kitSay(context, 'Notifications')),
      children: [
        NeumorphicSwitchRow(
          key: const Key('hearth-email-updates'),
          label: Text(kitSay(context, 'Weekly summary')),
          subtitle: Text(
            kitSay(context, 'What your home used, each Monday by email.'),
          ),
          value: home.emailUpdates,
          onChanged: (v) => home.change(() => home.emailUpdates = v),
        ),
        NeumorphicSwitchRow(
          key: const Key('hearth-push'),
          label: Text(kitSay(context, 'Alerts on this phone')),
          subtitle: Text(kitSay(context, 'A door left open, a room too cold.')),
          value: home.pushUpdates,
          onChanged: (v) => home.change(() => home.pushUpdates = v),
        ),
      ],
    );
    final sound = NeumorphicListSection(
      label: Text(kitSay(context, 'Sound')),
      children: [
        NeumorphicDial(
          key: const Key('hearth-volume'),
          value: home.volume.toDouble(),
          min: 0,
          max: 10,
          step: 1,
          compact: true,
          label: kitSay(context, 'Alert volume'),
          figure: '${home.volume}',
          sub: kitSay(context, home.volume == 0 ? 'Silent' : 'Out of 10'),
          onDecrease: home.volume == 0
              ? null
              : () => home.change(() => home.volume--),
          onIncrease: home.volume == 10
              ? null
              : () => home.change(() => home.volume++),
        ),
      ],
    );
    final away = NeumorphicListSection(
      label: Text(kitSay(context, 'While you are away')),
      children: [
        NeumorphicSwitchRow(
          key: const Key('hearth-away'),
          label: Text(kitSay(context, 'Lights on at sunset')),
          subtitle: Text(kitSay(context, 'So the house looks lived in.')),
          value: home.awayLights,
          onChanged: (v) => home.change(() => home.awayLights = v),
        ),
      ],
    );
    final privacy = NeumorphicListSection(
      label: Text(kitSay(context, 'Privacy')),
      children: [
        NeumorphicSwitchRow(
          key: const Key('hearth-usage'),
          label: Text(kitSay(context, 'Share usage, without names')),
          subtitle: Text(
            kitSay(context, 'Helps us make the schedules better.'),
          ),
          value: home.usageData,
          onChanged: (v) => home.change(() => home.usageData = v),
        ),
      ],
    );
    final leave = Align(
      alignment: AlignmentDirectional.centerStart,
      child: NeumorphicButton(
        isDestructiveAction: true,
        key: const Key('hearth-leave'),
        onPressed: () => _leave(context),
        child: Text(kitSay(context, 'Leave this home')),
      ),
    );
    final head = NeumorphicPageHead(title: Text(kitSay(context, 'Settings')));
    if (hearthSizeOf(context) == HearthSize.phone) {
      return NeumorphicSections(
        children: [head, notices, sound, away, privacy, leave],
      );
    }
    // Two columns of groups, every group the same raised list: the switches in one, the dial (as tall as three groups
    // of switches) in the other, so neither column leaves a hole above the way out.
    return NeumorphicSections(
      children: [
        head,
        NeumorphicRow(
          spans: const [1, 1],
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              spacing: 28,
              children: [notices, away, privacy],
            ),
            sound,
          ],
        ),
        leave,
      ],
    );
  }
}
