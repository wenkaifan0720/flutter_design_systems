import 'package:mac_os_x_ui/mac_os_x_ui.dart';

void main() => runApp(const Example());

/// The settings of a clock.
class Example extends StatelessWidget {
  /// The settings of a clock.
  const Example({super.key});

  @override
  Widget build(BuildContext context) => const MacOsXApp(
    title: 'Clock',
    debugShowCheckedModeBanner: false,
    home: SafeArea(child: ClockSettings()),
  );
}

/// A sound of the clock, and how many seconds long it is.
typedef Sound = ({String name, int length});

/// What can be set, with a menu bar over it and two buttons under it.
class ClockSettings extends StatefulWidget {
  /// What can be set.
  const ClockSettings({super.key});

  @override
  State<ClockSettings> createState() => _ClockSettingsState();
}

class _ClockSettingsState extends State<ClockSettings> {
  int _page = 0;
  bool _hasSeconds = true;
  bool _blinks = false;
  String _face = 'With hands';
  String _city = 'Lisbon';
  double _size = 2;
  double _ahead = 5;
  List<Sound> _sounds = const [
    (name: 'Bell', length: 3),
    (name: 'Bird', length: 7),
    (name: 'Cuckoo', length: 2),
    (name: 'Drum', length: 1),
    (name: 'Flute', length: 8),
    (name: 'Gong', length: 6),
    (name: 'Harp', length: 4),
    (name: 'Horn', length: 3),
    (name: 'Rooster', length: 5),
    (name: 'Tower', length: 12),
    (name: 'Wave', length: 9),
    (name: 'Whistle', length: 2),
  ];
  late Sound _sound = _sounds.first;
  int _sortedBy = 0;
  bool _isAscending = true;
  bool _isSaved = true;

  // The settings, whose window a sheet comes out of.
  final GlobalKey _sheetPlace = GlobalKey();

  void _change(VoidCallback change) => setState(() {
    change();
    _isSaved = false;
  });

  Future<void> _reset() async {
    final resets = await showMacOsXSheet<bool>(
      context: _sheetPlace.currentContext!,
      isAlert: true,
      builder: (context) => MacOsXAlert(
        icon: const MacOsXIcon(MacOsXIcons.warning),
        title: const Text('Do you want to reset the clock?'),
        message: const Text('It goes back to hands, with its seconds shown.'),
        actions: [
          MacOsXButton(
            isCancel: true,
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          MacOsXButton(
            isDefault: true,
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (resets != true || !mounted) return;
    _change(() {
      _hasSeconds = true;
      _blinks = false;
      _face = 'With hands';
    });
  }

  void _save() => setState(() => _isSaved = true);

  void _sort(int column, bool isAscending) => setState(() {
    _sortedBy = column;
    _isAscending = isAscending;
    _sounds = [..._sounds]
      ..sort((a, b) {
        final order = column == 0
            ? a.name.compareTo(b.name)
            : a.length.compareTo(b.length);
        return isAscending ? order : -order;
      });
  });

  Widget _menus() => MacOsXMenuBar(
    menus: [
      MacOsXMenuEntry(
        label: 'Clock',
        isAppMenu: true,
        children: [
          MacOsXMenuEntry(
            label: 'Save',
            shortcut: '⌘S',
            onPressed: _isSaved ? null : _save,
          ),
          MacOsXMenuEntry(label: 'Reset…', onPressed: _reset),
        ],
      ),
      MacOsXMenuEntry(
        label: 'Show',
        children: [
          for (final (page, name) in _pages.indexed)
            MacOsXMenuEntry(
              label: name,
              checked: page == _page,
              onPressed: () => setState(() => _page = page),
            ),
        ],
      ),
    ],
  );

  static const List<String> _pages = ['Clock', 'Place', 'Sound'];

  Widget _clock() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 12,
    children: [
      MacOsXCheckbox(
        value: _hasSeconds,
        onChanged: (value) => _change(() => _hasSeconds = value!),
        label: const Text('Show the seconds'),
      ),
      MacOsXCheckbox(
        value: _blinks,
        onChanged: (value) => _change(() => _blinks = value!),
        label: const Text('Flash the time separators'),
      ),
      MacOsXRadioGroup<String>(
        semanticLabel: 'Face',
        options: const ['With hands', 'In figures'],
        groupValue: _face,
        labelOf: (face) => face,
        onChanged: (value) => _change(() => _face = value),
      ),
      MacOsXSlider(
        semanticLabel: 'Size',
        value: _size,
        max: 4,
        divisions: 4,
        onChanged: (value) => _change(() => _size = value),
      ),
    ],
  );

  Widget _place() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 12,
    children: [
      MacOsXSelect<String>(
        labelText: 'City:',
        labelWidth: 90,
        items: [
          for (final city in const ['Lisbon', 'Nairobi', 'Osaka', 'Quito'])
            MacOsXSelectItem(value: city, label: city),
        ],
        value: _city,
        onChanged: (value) => _change(() => _city = value),
      ),
      const MacOsXTextField(
        labelText: 'Name of the clock',
        hintText: 'Kitchen',
      ),
      SizedBox(
        width: 180,
        child: MacOsXNumberField(
          labelText: 'Minutes ahead',
          value: _ahead,
          min: 0,
          max: 59,
          onChanged: (value) => _change(() => _ahead = value ?? 0),
        ),
      ),
    ],
  );

  Widget _soundList() => SizedBox(
    height: 180,
    child: MacOsXTable<Sound>(
      semanticLabel: 'Sounds',
      columns: [
        MacOsXTableColumn(
          label: 'Name',
          textOf: (sound) => sound.name,
          width: 180,
        ),
        MacOsXTableColumn(
          label: 'Length',
          textOf: (sound) => '${sound.length} s',
        ),
      ],
      rows: _sounds,
      selected: {_sound},
      onSelected: (sounds) => _change(() => _sound = sounds.single),
      sortColumn: _sortedBy,
      isAscending: _isAscending,
      onSort: _sort,
    ),
  );

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _menus(),
      Expanded(
        child: LayoutBuilder(
          builder: (context, room) => room.maxWidth < 600
              ? _settings()
              // A window on a desktop.
              : ColoredBox(
                  color: const Color(0xFF4F74A8),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 24, 24, 40),
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: 520,
                          maxHeight: 400,
                        ),
                        child: MacOsXWindow(
                          title: const Text('Clock'),
                          child: _settings(),
                        ),
                      ),
                    ),
                  ),
                ),
        ),
      ),
    ],
  );

  Widget _settings() => SingleChildScrollView(
    key: _sheetPlace,
    padding: const EdgeInsets.all(20),
    child: Center(child: SizedBox(width: 460, child: _form())),
  );

  Widget _form() => MacOsXDefaults(
    child: Column(
      spacing: 20,
      children: [
        MacOsXTabs(
          tabs: [for (final page in _pages) MacOsXTab(label: page)],
          selectedIndex: _page,
          onChanged: (page) => setState(() => _page = page),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: switch (_page) {
              0 => _clock(),
              1 => _place(),
              _ => _soundList(),
            },
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          spacing: 12,
          children: [
            MacOsXButton(onPressed: _reset, child: const Text('Reset…')),
            MacOsXButton(
              isDefault: true,
              onPressed: _isSaved ? null : _save,
              child: const Text('Save'),
            ),
          ],
        ),
      ],
    ),
  );
}
