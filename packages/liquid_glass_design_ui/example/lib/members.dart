import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:ui_core/ui_core.dart' show RawPlatformScope;

/// A walking club's members by their surnames, as a phone keeps its contacts: an index of letters at the side goes to any of them, and a search
/// finds one by name.
class MembersPage extends StatelessWidget {
  const MembersPage({super.key, this.brightness, this.onClose});

  /// Whether the app was opened at the page's own address, `#/members`. It takes `dark`, `rtl`, `big`, `calm`, `mac` for a Mac's sizes and
  /// `many`, 5,000 members.
  static bool get addressed => Uri.base.fragment.startsWith('/members');

  static final _asked = Uri.parse(Uri.base.fragment);
  static bool _says(String what) =>
      addressed && _asked.queryParameters.containsKey(what);

  /// Light or dark at first; the platform's when null.
  final Brightness? brightness;

  /// Called by the back button.
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final brightness = _says('dark')
            ? Brightness.dark
            : this.brightness ?? Brightness.light,
        color = brightness == Brightness.dark
            ? const Color(0xFF000000)
            : const Color(0xFFF2F2F7);
    final page = MediaQuery(
      data: MediaQuery.of(context).copyWith(
        platformBrightness: brightness,
        textScaler: _says('big') ? const TextScaler.linear(1.6) : null,
        disableAnimations: _says('calm') ? true : null,
      ),
      child: Directionality(
        textDirection: _says('rtl')
            ? TextDirection.rtl
            : Directionality.of(context),
        child: GlassHost(
          brightness: brightness,
          pageColor: color,
          textStyle: const TextStyle(fontFamily: 'Plex', height: 1.3),
          child: Navigator(
            onGenerateRoute: (_) => GlassPageRoute<void>(
              builder: (_) => _Members(
                members: _club(_says('many') ? 5000 : 170),
                color: color,
                onClose: onClose,
              ),
            ),
          ),
        ),
      ),
    );
    return _says('mac')
        ? RawPlatformScope(
            platform: TargetPlatform.macOS,
            child: GlassDeviceScope(device: GlassDevice.desktop, child: page),
          )
        : page;
  }
}

typedef _Member = ({String given, String surname, String? does, int since});

const _surnames = [
  ...['Abara', 'Almeida', 'Andersen', 'Aoki', 'Baptiste', 'Becker', 'Bianchi'],
  ...['Boateng', 'Castro', 'Chen', 'Conti', 'Costa', 'Dahl', 'Demir', 'Duarte'],
  ...['Eriksen', 'Esposito', 'Fischer', 'Flores', 'Fujita', 'García', 'Greco'],
  ...['Haddad', 'Hansen', 'Horvat', 'Ibarra', 'Ito', 'Jansen', 'Joshi'],
  ...['Kaplan', 'Kowalski', 'Kumar', 'Larsen', 'Lindqvist', 'Lopes', 'Mbeki'],
  ...['Meyer', 'Moreau', 'Mori', 'Nair', 'Novak', 'Nowak', 'Okafor', 'Olsen'],
  ...['Papas', 'Pereira', 'Petrov', 'Quispe', 'Ramos', 'Ricci', 'Rossi'],
  ...['Sato', 'Schmidt', 'Silva', 'Tanaka', 'Torres', 'Umar', 'Vargas'],
  ...['Virtanen', 'Wagner', 'Weber', 'Yamada', 'Yilmaz', 'Zhang', 'Zimmer'],
];
const _given = [
  ...['Ana', 'Ben', 'Carla', 'Daniel', 'Eva', 'Felix', 'Grace', 'Hugo'],
  ...['Ines', 'Jon', 'Kai', 'Lena', 'Mira', 'Noah', 'Olga', 'Paul', 'Rosa'],
  ...['Samir', 'Tomás', 'Uma', 'Victor', 'Wanda', 'Yusuf'],
];
const _tasks = [
  'Leads the Tuesday walks',
  'Keeps the hut’s keys',
  'First aid',
  'Marks the trails between the lake and the hut, and clears them after a storm',
  'Drives the bus',
];

// The same people each time, by surname and then by given name.
List<_Member> _club(int count) =>
    [
      for (var i = 0; i < count; i++)
        (
          surname: _surnames[i * _surnames.length ~/ count],
          given: _given[i * 7 % _given.length],
          does: i % 5 == 2 ? _tasks[i ~/ 5 % _tasks.length] : null,
          since: 1998 + i * 11 % 28,
        ),
    ]..sort(
      (a, b) => switch (a.surname.compareTo(b.surname)) {
        0 => a.given.compareTo(b.given),
        final order => order,
      },
    );

class _Members extends StatefulWidget {
  const _Members({required this.members, required this.color, this.onClose});

  final List<_Member> members;
  final Color color;
  final VoidCallback? onClose;

  @override
  State<_Members> createState() => _MembersState();
}

class _MembersState extends State<_Members> {
  final _typed = TextEditingController();
  late final _letters = <String, List<_Member>>{};

  @override
  void initState() {
    super.initState();
    for (final member in widget.members) {
      (_letters[member.surname[0]] ??= []).add(member);
    }
  }

  @override
  void dispose() {
    _typed.dispose();
    super.dispose();
  }

  void _show(_Member member) => Navigator.of(context).push(
    GlassPageRoute<void>(
      builder: (_) => _MemberPage(member: member, color: widget.color),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final words = _typed.text.trim().toLowerCase(),
        media = MediaQuery.of(context),
        safe = media.viewPadding.bottom,
        keyboard = media.viewInsets.bottom,
        // On a Mac the rows stay short enough to read in a wide window.
        beside = GlassDevice.of(context) == GlassDevice.desktop
            ? (media.size.width - 720) / 2
            : 0.0,
        side = GlassListSection.marginOf(context).left,
        margin = EdgeInsets.symmetric(
          horizontal: beside > side ? beside : side,
        );
    final found = words.isEmpty
        ? null
        : [
            for (final member in widget.members)
              if ('${member.given} ${member.surname}'.toLowerCase().contains(
                words,
              ))
                member,
          ];
    Widget row(BuildContext context, _Member member) => GlassListRow(
      title: Text.rich(
        TextSpan(
          text: '${member.given} ',
          children: [
            TextSpan(
              text: member.surname,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
      subtitle: switch (member.does) {
        final does? => Text(does),
        null => null,
      },
      onTap: () => _show(member),
    );
    return GlassBarRoom(
      bar: GlassNavigationBar(
        title: const Text('Members'),
        large: true,
        scrollEdgeColor: widget.color,
        leading: [
          if (widget.onClose != null)
            GlassButtonGroup(
              items: [GlassBarItem.back(onPressed: widget.onClose)],
            ),
        ],
        search: GlassToolbarSearch(
          controller: _typed,
          onChanged: (_) => setState(() {}),
        ),
        searchStays: true,
      ),
      builder: (context, top) => GlassListIndex(
        padding: EdgeInsets.only(top: top, bottom: safe),
        child: CustomScrollView(
          slivers: [
            SliverPadding(padding: EdgeInsets.only(top: top)),
            if (found != null && found.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: GlassEmptyState.search(text: _typed.text),
              )
            else if (found != null)
              GlassSliverListSection<_Member>(
                margin: margin,
                items: found,
                itemBuilder: row,
              )
            else
              for (final MapEntry(key: letter, value: members)
                  in _letters.entries)
                GlassSliverListSection<_Member>(
                  key: ValueKey(letter),
                  indexLabel: letter,
                  header: Text(letter),
                  margin: margin,
                  items: members,
                  itemBuilder: row,
                ),
            SliverPadding(
              padding: EdgeInsets.only(
                bottom: (keyboard > safe ? keyboard : safe) + 20,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MemberPage extends StatelessWidget {
  const _MemberPage({required this.member, required this.color});

  final _Member member;
  final Color color;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: color,
    child: GlassBarRoom(
      bar: GlassNavigationBar(
        title: Text('${member.given} ${member.surname}'),
        scrollEdgeColor: color,
        leading: [
          GlassButtonGroup(
            items: [
              GlassBarItem.back(onPressed: () => Navigator.of(context).pop()),
            ],
          ),
        ],
      ),
      builder: (context, top) => Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: GlassList(
            padding: EdgeInsets.only(top: top + 10, bottom: 30),
            children: [
              GlassListSection(
                children: [
                  GlassListRow(
                    title: const Text('Member since'),
                    additionalInfo: Text('${member.since}'),
                  ),
                  if (member.does case final does?)
                    GlassListRow(
                      title: const Text('In the club'),
                      subtitle: Text(does),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Letters under one another at the side of a list.
class MembersIcon extends StatelessWidget {
  const MembersIcon({super.key});

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: const Size.square(22),
    painter: _IndexPainter(
      IconTheme.of(context).color ??
          DefaultTextStyle.of(context).style.color ??
          const Color(0xFF000000),
    ),
  );
}

class _IndexPainter extends CustomPainter {
  const _IndexPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide,
        line = Paint()
          ..color = color
          ..strokeWidth = s * .075
          ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 4; i++) {
      final y = s * (.2 + i * .2);
      canvas
        ..drawLine(Offset(s * .1, y), Offset(s * .66, y), line)
        ..drawCircle(Offset(s * .87, y), s * .055, Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(_IndexPainter old) => old.color != color;
}
