import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

/// An app with eight places, as an iPhone shows them: four in the bar, the others in a list behind More. A page opened from the list is still
/// open when one comes back to More; pressed once more, More goes back to the list. In a wide window the same tabs stand in a strip.
class MorePage extends StatefulWidget {
  const MorePage({super.key, this.brightness, this.onClose});

  /// Whether the app was opened at the page's own address, `#/more`. It takes `dark`, `rtl`, `big` and `search`, a search tab in the bar.
  static bool get addressed => Uri.base.fragment.startsWith('/more');

  static final _asked = Uri.parse(Uri.base.fragment);
  static bool _says(String what) =>
      addressed && _asked.queryParameters.containsKey(what);

  /// Light or dark at first; the platform's when null.
  final Brightness? brightness;

  /// Called by the back button of the places in the bar.
  final VoidCallback? onClose;

  @override
  State<MorePage> createState() => _MorePageState();
}

class _MorePageState extends State<MorePage> {
  static const _places = [
    ('Today', _Sign.sun, ['Ridge path at nine', 'Bread for the hut']),
    ('Walks', _Sign.path, ['Round the lake', 'Ridge path', 'Coast walk']),
    ('Map', _Sign.pin, ['North shore', 'The old mill']),
    ('Friends', _Sign.person, ['Ines', 'Jon', 'Tomás']),
    ('Photos', _Sign.picture, ['Lake in the morning', 'The hut in snow']),
    ('Weather', _Sign.cloud, ['Sunday: dry, 14°', 'Monday: rain from noon']),
    ('Gear', _Sign.bag, ['Boots', 'Rope', 'Lamp']),
    ('Notes', _Sign.lines, ['Take the early ferry', 'Ask at the hut']),
  ];

  // The place chosen in the bar, whether More is instead, and the page opened behind it, if any: that stays while one is elsewhere.
  int _place = 0;
  bool _more = false;
  int? _opened;

  int get _shown => GlassTabBar.shownOf(_tabs, search: _search != null);

  static final _tabs = [
    for (final (name, sign, _) in _places)
      GlassTab(label: name, icon: _Icon(sign)),
  ];
  static final _search = MorePage._says('search')
      ? const GlassSearchTab()
      : null;

  void _choose(int i) => setState(() {
    _more = i >= _shown && i < _places.length;
    if (_more) {
      _opened = i;
    } else {
      _place = i;
    }
  });

  void _pressMore() => setState(() {
    if (_more) _opened = null;
    _more = true;
  });

  @override
  Widget build(BuildContext context) {
    final brightness = MorePage._says('dark')
            ? Brightness.dark
            : widget.brightness ?? Brightness.light,
        color = brightness == Brightness.dark
            ? const Color(0xFF000000)
            : const Color(0xFFFFFFFF);
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(
        platformBrightness: brightness,
        textScaler: MorePage._says('big') ? const TextScaler.linear(2) : null,
      ),
      child: Directionality(
        textDirection: MorePage._says('rtl')
            ? TextDirection.rtl
            : Directionality.of(context),
        child: GlassHost(
          brightness: brightness,
          pageColor: color,
          textStyle: const TextStyle(fontFamily: 'Plex', height: 1.3),
          child: LayoutBuilder(
            builder: (context, box) => box.maxWidth < 700 ? _phone() : _wide(),
          ),
        ),
      ),
    );
  }

  Widget _phone() => Stack(
    children: [
      Positioned.fill(
        child: IndexedStack(
          index: _more ? 1 : 0,
          children: [
            _page(_place, back: widget.onClose),
            Navigator(
              pages: [
                GlassPage<void>(
                  key: const ValueKey('list'),
                  child: _List(
                    title: 'More',
                    rows: [
                      for (var i = _shown; i < _places.length; i++)
                        GlassListRow(
                          leading: Builder(
                            builder: (context) => IconTheme.merge(
                              data: IconThemeData(
                                color: GlassScope.accentOf(context),
                              ),
                              child: _Icon(_places[i].$2),
                            ),
                          ),
                          title: Text(_places[i].$1),
                          accessory: GlassRowAccessory.chevron,
                          onTap: () => setState(() => _opened = i),
                        ),
                    ],
                  ),
                ),
                if (_opened case final place?)
                  GlassPage<void>(
                    key: ValueKey(place),
                    child: Builder(
                      builder: (context) =>
                          _page(place, back: Navigator.of(context).pop),
                    ),
                  ),
              ],
              onDidRemovePage: (page) {
                if (page.key == ValueKey(_opened)) {
                  setState(() => _opened = null);
                }
              },
            ),
          ],
        ),
      ),
      Positioned(
        left: 21,
        right: 21,
        bottom: 21,
        child: GlassTabBar(
          tabs: _tabs,
          index: _place,
          onChanged: _choose,
          search: _search,
          semanticLabel: 'Places',
          more: GlassMoreTab(open: _more, onPressed: _pressMore),
        ),
      ),
    ],
  );

  Widget _wide() {
    final place = _more ? _opened ?? 0 : _place;
    return Stack(
      children: [
        Positioned.fill(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: _page(place, back: widget.onClose, under: 68),
            ),
          ),
        ),
        Positioned(
          left: 80,
          right: 80,
          top: 16,
          child: Center(
            child: GlassTabBar.strip(
              tabs: _tabs,
              index: place,
              onChanged: _choose,
              search: _search,
              semanticLabel: 'Places',
            ),
          ),
        ),
      ],
    );
  }

  Widget _page(int place, {VoidCallback? back, double under = 0}) {
    final (name, _, rows) = place < _places.length
        ? _places[place]
        : ('Search', _Sign.sun, const ['Nothing looked for yet']);
    return _List(
      key: ValueKey(place),
      title: name,
      back: back,
      under: under,
      rows: [for (final row in rows) GlassListRow(title: Text(row))],
    );
  }
}

class _List extends StatefulWidget {
  const _List({
    super.key,
    required this.title,
    required this.rows,
    this.back,
    this.under = 0,
  });

  final String title;
  final List<Widget> rows;
  final VoidCallback? back;

  // What a strip takes at the top.
  final double under;

  @override
  State<_List> createState() => _ListState();
}

class _ListState extends State<_List> {
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final back = widget.back;
    return Padding(
      padding: EdgeInsets.only(top: widget.under),
      child: GlassBarRoom(
        bar: GlassNavigationBar(
          title: Text(widget.title),
          large: true,
          titleInRow: true,
          controller: _scroll,
          leading: [
            if (back != null)
              GlassButtonGroup(items: [GlassBarItem.back(onPressed: back)]),
          ],
        ),
        builder: (context, top) => GlassList(
          controller: _scroll,
          style: GlassListStyle.plain,
          padding: EdgeInsets.only(top: top, bottom: 110),
          children: [GlassListSection(children: widget.rows)],
        ),
      ),
    );
  }
}

/// Three dots, beside the page's name in the gallery's menu.
class MoreIcon extends StatelessWidget {
  const MoreIcon({super.key});

  @override
  Widget build(BuildContext context) => IconTheme.merge(
    data: IconThemeData(
      size: 22,
      color: DefaultTextStyle.of(context).style.color,
    ),
    child: const _Icon(_Sign.dots),
  );
}

enum _Sign { sun, path, pin, person, picture, cloud, bag, lines, dots }

class _Icon extends StatelessWidget {
  const _Icon(this.sign);

  final _Sign sign;

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context);
    return CustomPaint(
      size: Size.square(theme.size ?? 24),
      painter: _SignPainter(sign, theme.color ?? const Color(0xFF000000)),
    );
  }
}

class _SignPainter extends CustomPainter {
  const _SignPainter(this.sign, this.color);

  final _Sign sign;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final fill = Paint()..color = color,
        line = Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round;
    canvas.scale(size.shortestSide / 24);
    switch (sign) {
      case _Sign.sun:
        canvas.drawCircle(const Offset(12, 12), 5, fill);
        for (var i = 0; i < 8; i++) {
          final way = Offset.fromDirection(i * 0.7853981633974483);
          canvas.drawLine(
            const Offset(12, 12) + way * 8,
            const Offset(12, 12) + way * 10,
            line,
          );
        }
      case _Sign.path:
        canvas
          ..drawPath(
            Path()
              ..moveTo(6, 19)
              ..cubicTo(20, 19, 4, 6, 18, 5),
            line,
          )
          ..drawCircle(const Offset(6, 19), 2.5, fill)
          ..drawCircle(const Offset(18, 5), 2.5, fill);
      case _Sign.pin:
        canvas.drawPath(
          Path()
            ..fillType = PathFillType.evenOdd
            ..moveTo(12, 22)
            ..cubicTo(2, 11, 5, 2, 12, 2)
            ..cubicTo(19, 2, 22, 11, 12, 22)
            ..addOval(
              Rect.fromCircle(center: const Offset(12, 9), radius: 2.6),
            ),
          fill,
        );
      case _Sign.person:
        canvas
          ..drawCircle(const Offset(12, 7.5), 4.5, fill)
          ..drawPath(
            Path()
              ..moveTo(3.5, 21)
              ..cubicTo(3.5, 11.5, 20.5, 11.5, 20.5, 21)
              ..close(),
            fill,
          );
      case _Sign.picture:
        canvas
          ..drawRRect(
            RRect.fromLTRBR(3, 5, 21, 19, const Radius.circular(3)),
            line,
          )
          ..drawCircle(const Offset(8, 9.5), 1.6, fill)
          ..drawPath(
            Path()
              ..moveTo(4, 18)
              ..lineTo(10, 13)
              ..lineTo(13, 15.5)
              ..lineTo(16, 12)
              ..lineTo(20, 16),
            line,
          );
      case _Sign.cloud:
        canvas
          ..drawCircle(const Offset(8, 14), 4.5, fill)
          ..drawCircle(const Offset(13, 10.5), 5.5, fill)
          ..drawRRect(
            RRect.fromLTRBR(4, 11, 21.5, 18.5, const Radius.circular(3.75)),
            fill,
          );
      case _Sign.bag:
        canvas
          ..drawRRect(
            RRect.fromLTRBR(4, 8, 20, 21, const Radius.circular(3)),
            fill,
          )
          ..drawPath(
            Path()
              ..moveTo(8.5, 8)
              ..cubicTo(8.5, 2, 15.5, 2, 15.5, 8),
            line,
          );
      case _Sign.lines:
        for (final (y, end) in const [
          (6.0, 20.0),
          (12.0, 20.0),
          (18.0, 14.0),
        ]) {
          canvas.drawLine(Offset(4, y), Offset(end, y), line);
        }
      case _Sign.dots:
        for (final x in const [4.0, 12.0, 20.0]) {
          canvas.drawCircle(Offset(x, 12), 2.1, fill);
        }
    }
  }

  @override
  bool shouldRepaint(_SignPainter old) =>
      old.sign != sign || old.color != color;
}
