import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

/// More parts on one page, as a walking app shows a day out: who is coming, the day's figures, the trails to choose from with
/// the facts and tags of the chosen one, the plan down a line, the group's messages, notes with links, and the keyboard's shortcuts, which
/// work on this page.
class PeoplePage extends StatefulWidget {
  const PeoplePage({
    super.key,
    required this.brightness,
    required this.kind,
    required this.onClose,
  });

  final Brightness brightness;
  final GlassKind kind;
  final VoidCallback onClose;

  @override
  State<PeoplePage> createState() => _PeoplePageState();
}

class _Message {
  _Message(this.words, {this.mine = false, this.sent = true});

  final String words;
  final bool mine;
  bool sent;
}

class _PeoplePageState extends State<PeoplePage> {
  static const _plan = <(String, String, String?)>[
    ('07:30', 'Bus to the trailhead', 'Line 12 from the station'),
    ('08:10', 'Left the hut', null),
    ('11:40', 'Summit', '1,762 m, wind from the west'),
    ('14:00', 'Lake', 'Swim if it is warm'),
    ('16:30', 'Bus home', null),
  ];
  static const _going = <(String?, String, String, Color?)>[
    ('meadow', 'TB', 'Tomás', null),
    ('cliffs', 'IR', 'Ines', null),
    (null, 'JK', 'Jon', Color(0xFF34C759)),
    ('night', 'AL', 'Ana', null),
    (null, 'KS', 'Kai', Color(0xFFFF8D28)),
    (null, 'EV', 'Eva', null),
    (null, 'RN', 'Rui', null),
  ];

  final _messages = [
    _Message('Are you on the ridge yet?'),
    _Message('The others are at the lake already.'),
    _Message('Nearly. The last mile is steep.', mine: true),
    _Message('See you at the lookout.', mine: true),
    _Message('Bring water.', mine: true, sent: false),
  ];
  static const _trails =
      <(String, String, String, String, List<(String, String)>)>[
        (
          'meadow',
          'Ridge path',
          '5.8 km · 2 h 10 min',
          'Along the ridge to the lookout, with a steep last mile.',
          [
            ('Length', '5.8 km'),
            ('Climb', '412 m'),
            ('Surface', 'Earth and boardwalk'),
            ('Dogs', 'On a lead'),
          ],
        ),
        (
          'cliffs',
          'Coast walk',
          '9.2 km · 3 h',
          'Over the cliffs to the cove, and back along the dunes.',
          [
            ('Length', '9.2 km'),
            ('Climb', '180 m'),
            ('Surface', 'Sand and rock'),
            ('Dogs', 'Welcome'),
          ],
        ),
      ];
  static const _allTags = ['Hiking', 'Lakes', 'Family', 'Autumn'];

  final _talk = GlobalKey();
  int _now = 2, _trail = 0;
  var _tags = [..._allTags];

  bool get _dark => widget.brightness == Brightness.dark;
  bool get _apple =>
      defaultTargetPlatform == TargetPlatform.macOS ||
      defaultTargetPlatform == TargetPlatform.iOS;

  // The platform's own modifier: Command on Apple's systems, Control elsewhere.
  SingleActivator _keys(LogicalKeyboardKey key) =>
      SingleActivator(key, meta: _apple, control: !_apple);

  void _next() => setState(() => _now = (_now + 1) % (_plan.length + 1));

  void _sendAgain() => setState(() {
    for (final message in _messages) {
      message.sent = true;
    }
  });

  @override
  Widget build(BuildContext context) {
    final b = widget.brightness;
    final ink = _dark ? const Color(0xFFFFFFFF) : const Color(0xFF000000);
    final second = _dark ? const Color(0x99EBEBF5) : const Color(0x993C3C43);
    final card = _dark ? const Color(0xFF1C1C1E) : const Color(0xFFFFFFFF);
    final green = _dark ? const Color(0xFF30D158) : const Color(0xFF34C759);
    final inset = MediaQuery.paddingOf(context);
    // On a wide screen the page keeps to a width that reads well, as Apple's do.
    final side = math.max(16.0, (MediaQuery.sizeOf(context).width - 680) / 2);

    Widget label(String words, {Key? key}) => Padding(
      key: key,
      padding: const EdgeInsetsDirectional.fromSTEB(16, 28, 16, 8),
      child: Text(
        words.toUpperCase(),
        style: TextStyle(fontSize: 13, color: second, letterSpacing: .2),
      ),
    );

    Widget group(
      Widget child, {
      EdgeInsets padding = const EdgeInsets.all(16),
    }) => DecoratedBox(
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(26),
      ),
      child: Padding(padding: padding, child: child),
    );

    Widget bubble(int i) {
      final message = _messages[i];
      final previous = i > 0 ? _messages[i - 1] : null,
          next = i + 1 < _messages.length ? _messages[i + 1] : null;
      final joinsBefore = previous?.mine == message.mine,
          joinsAfter = next?.mine == message.mine;
      return Padding(
        padding: EdgeInsets.only(top: i == 0 ? 0 : (joinsBefore ? 3 : 9)),
        child: GlassChatBubble(
          side: message.mine ? RawChatSide.outgoing : RawChatSide.incoming,
          text: message.words,
          position: switch ((joinsBefore, joinsAfter)) {
            (false, false) => RawChatRunPosition.single,
            (false, true) => RawChatRunPosition.first,
            (true, true) => RawChatRunPosition.middle,
            (true, false) => RawChatRunPosition.last,
          },
          sender: message.mine ? null : 'Mira',
          status: message.mine
              ? (message.sent ? RawChatStatus.delivered : RawChatStatus.failed)
              : null,
          onRetry: _sendAgain,
          menu: [
            GlassMenuItem(
              label: 'Copy',
              onPressed: () =>
                  Clipboard.setData(ClipboardData(text: message.words)),
            ),
            GlassMenuItem(
              label: 'Delete',
              isDestructiveAction: true,
              onPressed: () => setState(() => _messages.removeAt(i)),
            ),
          ],
          brightness: b,
        ),
      );
    }

    Widget shortcut(String words, Widget keys) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        spacing: 12,
        children: [
          Expanded(child: Text(words)),
          keys,
        ],
      ),
    );

    return CallbackShortcuts(
      bindings: {
        _keys(LogicalKeyboardKey.arrowRight): _next,
        _keys(LogicalKeyboardKey.keyR): _sendAgain,
        const SingleActivator(LogicalKeyboardKey.escape): widget.onClose,
      },
      child: Focus(
        autofocus: true,
        child: DefaultTextStyle(
          style: TextStyle(
            fontFamily: 'Plex',
            fontSize: 17,
            height: 1.3,
            color: ink,
          ),
          child: GlassScope(
            child: Overlay.wrap(
              child: ColoredBox(
                color: _dark
                    ? const Color(0xFF000000)
                    : const Color(0xFFF2F2F7),
                child: Stack(
                  children: [
                    // Built whole, so that her face can take the page to the messages.
                    SingleChildScrollView(
                      padding: EdgeInsets.fromLTRB(
                        side,
                        inset.top + 72,
                        side,
                        inset.bottom + 40,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'Ridge walk',
                            style: TextStyle(
                              fontSize: 34,
                              fontWeight: FontWeight.w700,
                              color: ink,
                            ),
                          ),
                          label('Going'),
                          group(
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              spacing: 16,
                              children: [
                                Row(
                                  spacing: 12,
                                  children: [
                                    // Her face goes to the conversation.
                                    GlassAvatar(
                                      initials: 'MO',
                                      color: const Color(0xFF0088FF),
                                      size: 44,
                                      presenceColor: green,
                                      semanticLabel: 'Mira Okafor, online: go to the messages',
                                      onPressed: () => Scrollable.ensureVisible(
                                        _talk.currentContext!,
                                        duration: const Duration(
                                          milliseconds: 400,
                                        ),
                                        curve: Curves.easeInOutCubic,
                                      ),
                                      brightness: b,
                                    ),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          const Text('Mira Okafor'),
                                          Text(
                                            'Leads the walk · online',
                                            style: TextStyle(
                                              fontSize: 13,
                                              color: second,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                Row(
                                  spacing: 12,
                                  children: [
                                    GlassAvatarGroup(
                                      max: 5,
                                      semanticLabel:
                                          '${_going.take(4).map((who) => who.$3).join(', ')} and ${_going.length - 4} more',
                                      brightness: b,
                                      children: [
                                        for (final (photo, initials, _, colour)
                                            in _going)
                                          GlassAvatar(
                                            image: photo == null
                                                ? null
                                                : AssetImage(
                                                    'assets/$photo.jpg',
                                                  ),
                                            initials: initials,
                                            color: colour,
                                            brightness: b,
                                          ),
                                      ],
                                    ),
                                    Flexible(
                                      child: Text(
                                        '${_going.length} going',
                                        style: TextStyle(
                                          fontSize: 15,
                                          color: second,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          label('Today'),
                          LayoutBuilder(
                            builder: (context, room) {
                              final stats = [
                                GlassStat(
                                  label: 'Steps',
                                  value: '8,412',
                                  change: '12 %',
                                  trend: RawStatTrend.up,
                                  comparison: 'more than last week',
                                  history: const [
                                    5200,
                                    6100,
                                    5800,
                                    7300,
                                    6900,
                                    8100,
                                    8412,
                                  ],
                                  historySummary: 'rising all week',
                                  brightness: b,
                                ),
                                GlassStat(
                                  label: 'Climbed',
                                  value: '412 m',
                                  change: '30 m',
                                  trend: RawStatTrend.down,
                                  comparison: 'less than planned',
                                  footnote: 'Updated 5 min ago',
                                  brightness: b,
                                ),
                              ];
                              // Side by side where both have room, one above the other on a phone.
                              return room.maxWidth < 520
                                  ? Column(spacing: 12, children: stats)
                                  : Row(
                                      spacing: 12,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        for (final stat in stats)
                                          Expanded(child: stat),
                                      ],
                                    );
                            },
                          ),
                          label('Trails'),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            spacing: 12,
                            children: [
                              for (final (i, (photo, name, meta, words, _))
                                  in _trails.indexed)
                                GlassCard(
                                  onPressed: () => setState(() => _trail = i),
                                  brightness: b,
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    spacing: 14,
                                    children: [
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(14),
                                        child: Image.asset(
                                          'assets/$photo.jpg',
                                          width: 64,
                                          height: 64,
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          spacing: 2,
                                          children: [
                                            Text(
                                              name,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                            Text(
                                              i == _trail
                                                  ? '$meta · chosen'
                                                  : meta,
                                              style: TextStyle(
                                                fontSize: 13,
                                                color: second,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              words,
                                              style: const TextStyle(
                                                fontSize: 15,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                          // The section's own header, so that it sits as close to its card as Apple's lists put it.
                          GlassDescriptionList(
                            margin: EdgeInsets.zero,
                            header: Text(_trails[_trail].$2),
                            items: [
                              for (final (term, detail) in _trails[_trail].$5)
                                GlassDescription(
                                  term: Text(term),
                                  detail: Text(detail),
                                ),
                            ],
                            brightness: b,
                          ),
                          label('Tags'),
                          group(
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              spacing: 14,
                              children: [
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: [
                                    for (final tag in _tags)
                                      GlassTag(
                                        label: Text(tag),
                                        deleteLabel: 'Remove $tag',
                                        onDeleted: () =>
                                            setState(() => _tags.remove(tag)),
                                        brightness: b,
                                      ),
                                  ],
                                ),
                                if (_tags.length < _allTags.length)
                                  GlassButton(
                                    onPressed: () =>
                                        setState(() => _tags = [..._allTags]),
                                    brightness: b,
                                    child: const Text('Put them back'),
                                  ),
                              ],
                            ),
                          ),
                          label('Plan'),
                          group(
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              spacing: 18,
                              children: [
                                GlassTimeline(
                                  index: _now == _plan.length ? null : _now,
                                  brightness: b,
                                  entries: [
                                    for (final (time, what, note) in _plan)
                                      GlassTimelineEntry(
                                        time: Text(time),
                                        title: Text(what),
                                        subtitle: note == null
                                            ? null
                                            : Text(note),
                                      ),
                                  ],
                                ),
                                Align(
                                  alignment: AlignmentDirectional.centerStart,
                                  child: GlassButton(
                                    onPressed: _next,
                                    brightness: b,
                                    child: Text(
                                      _now == _plan.length
                                          ? 'Start again'
                                          : 'Next stop',
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          label('Messages', key: _talk),
                          group(
                            padding: const EdgeInsets.all(14),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                for (var i = 0; i < _messages.length; i++)
                                  bubble(i),
                              ],
                            ),
                          ),
                          label('Before you go'),
                          group(
                            Text.rich(
                              TextSpan(
                                children: [
                                  const TextSpan(text: 'Read the '),
                                  GlassLinkSpan(
                                    text: 'trail notes',
                                    onPressed: () {},
                                    brightness: b,
                                  ),
                                  const TextSpan(text: ' and the '),
                                  GlassLinkSpan(
                                    text: 'bus times',
                                    onPressed: () {},
                                    brightness: b,
                                  ),
                                  const TextSpan(
                                    text: '. The car park is on the ',
                                  ),
                                  GlassLinkSpan(
                                    text: 'map',
                                    onPressed: () {},
                                    brightness: b,
                                  ),
                                  const TextSpan(text: '.'),
                                ],
                              ),
                            ),
                          ),
                          label('Keyboard'),
                          group(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 10,
                            ),
                            Column(
                              children: [
                                shortcut(
                                  'Next stop',
                                  GlassShortcut(
                                    activator: _keys(
                                      LogicalKeyboardKey.arrowRight,
                                    ),
                                    brightness: b,
                                  ),
                                ),
                                shortcut(
                                  'Send again',
                                  GlassShortcut(
                                    activator: _keys(LogicalKeyboardKey.keyR),
                                    brightness: b,
                                  ),
                                ),
                                shortcut(
                                  'Back',
                                  GlassShortcut(
                                    activator: const SingleActivator(
                                      LogicalKeyboardKey.escape,
                                    ),
                                    brightness: b,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    PositionedDirectional(
                      start: 16,
                      top: inset.top + 12,
                      child: GlassButton.round(
                        onPressed: widget.onClose,
                        diameter: 48,
                        kind: widget.kind,
                        brightness: b,
                        semanticLabel: 'Back',
                        icon: SizedBox.square(
                          dimension: 48,
                          child: CustomPaint(painter: _Back(ink)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The menu's mark for this page: a speech bubble.
class PeopleIcon extends StatelessWidget {
  const PeopleIcon({super.key});

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 22,
    child: CustomPaint(
      painter: _Bubble(
        DefaultTextStyle.of(context).style.color ?? const Color(0xFF000000),
      ),
    ),
  );
}

class _Bubble extends CustomPainter {
  const _Bubble(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final body = RRect.fromLTRBR(
      s * .1,
      s * .14,
      s * .9,
      s * .72,
      Radius.circular(s * .2),
    );
    final tail = Path()
      ..moveTo(s * .26, s * .64)
      ..lineTo(s * .2, s * .9)
      ..lineTo(s * .5, s * .7)
      ..close();
    canvas.drawPath(
      Path.combine(PathOperation.union, Path()..addRRect(body), tail),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_Bubble old) => old.color != color;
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
