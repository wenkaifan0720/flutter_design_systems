import 'dart:ui' show PointMode;

import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

/// Things to hold: messages that show their conversation, cards that are lifted themselves, and squares of photos that show the whole photo.
class PreviewsPage extends StatelessWidget {
  const PreviewsPage({super.key, this.brightness, this.onClose});

  /// Whether the app was opened at the page's own address, `#/previews`. It takes `dark`, `rtl`, `big` and `calm`.
  static bool get addressed => Uri.base.fragment.startsWith('/previews');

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
            : const Color(0xFFFFFFFF);
    return MediaQuery(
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
              builder: (_) => _Things(color: color, onClose: onClose),
            ),
          ),
        ),
      ),
    );
  }
}

typedef _Talk = ({String who, List<String> says});

// A photo: one of the three, and which part of it its square shows.
typedef _Photo = ({int id, String name, double shape, Alignment part});

class _Things extends StatefulWidget {
  const _Things({required this.color, this.onClose});

  final Color color;
  final VoidCallback? onClose;

  @override
  State<_Things> createState() => _ThingsState();
}

class _ThingsState extends State<_Things> {
  final _scroll = ScrollController();
  final _liked = <int>{};

  final List<_Talk> _talks = [
    (
      who: 'Mira Osei',
      says: [
        'Are you still coming on Saturday?',
        'Yes, with the early train.',
        'Good. I bring the map and something to eat.',
        'And I the camera.',
      ],
    ),
    // More than a screen holds.
    (
      who: 'Jonas Weber',
      says: [
        for (var i = 0; i < 6; i++) ...[
          'The hut has two beds left for the night.',
          'Then let’s take them before somebody else does.',
          'Done. Dinner is at seven, breakfast from six on.',
        ],
      ],
    ),
    (who: 'Lena Fuchs', says: ['Thank you for the pictures!']),
  ];

  late final List<_Photo> _photos = [
    for (var i = 0; i < 40; i++)
      (
        id: i,
        name: const ['meadow', 'cliffs', 'night'][i % 3],
        shape: const [1320 / 1900, 1320 / 1700, 1320 / 1800][i % 3],
        part: Alignment((i * 7 % 5) / 2 - 1, (i * 3 % 7) / 3 - 1),
      ),
  ];

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _show(_Photo photo) => Navigator.of(context).push(
    GlassPageRoute<void>(
      builder: (context) => Stack(
        fit: StackFit.expand,
        children: [
          Image.asset('assets/${photo.name}.jpg', fit: BoxFit.contain),
          Align(
            alignment: Alignment.topCenter,
            child: GlassNavigationBar(
              title: Text('Photo ${photo.id + 1}'),
              leading: [
                GlassButtonGroup(
                  items: [
                    GlassBarItem.back(
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  List<GlassMenuItem> _rows(int id, VoidCallback delete) => [
    GlassMenuItem(
      label: _liked.contains(id) ? 'Unlike' : 'Like',
      icon: const _Icon(_Sign.heart),
      onPressed: () => setState(
        () => _liked.contains(id) ? _liked.remove(id) : _liked.add(id),
      ),
    ),
    GlassMenuItem(
      label: 'Share',
      icon: const _Icon(_Sign.share),
      onPressed: () {},
    ),
    GlassMenuItem.submenu(
      label: 'Move to',
      icon: const _Icon(_Sign.folder),
      items: [
        for (final album in const ['Holidays', 'Family', 'Work'])
          GlassMenuItem(label: album, onPressed: () {}),
      ],
    ),
    const GlassMenuItem.divider(),
    GlassMenuItem(
      label: 'Delete',
      icon: const _Icon(_Sign.trash),
      isDestructiveAction: true,
      onPressed: () => setState(delete),
    ),
  ];

  Widget _heading(String words) => SliverToBoxAdapter(
    child: Padding(
      padding: const EdgeInsets.only(top: 26, bottom: 10),
      child: Semantics(
        header: true,
        child: Text(
          words,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
        ),
      ),
    ),
  );

  Widget _talk(BuildContext context, _Talk talk) {
    final words = DefaultTextStyle.of(context).style.color!;
    return GlassContextMenu(
      key: ValueKey(talk.who),
      semanticLabel: talk.who,
      items: _rows(-1 - talk.who.length, () => _talks.remove(talk)),
      preview: _Conversation(talk: talk),
      child: ColoredBox(
        color: widget.color,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                talk.who,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                talk.says.last,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 15,
                  color: words.withValues(alpha: .6),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _photo(_Photo photo) => GlassContextMenu(
    key: ValueKey(photo.id),
    semanticLabel: 'Photo ${photo.id + 1}',
    items: _rows(photo.id, () => _photos.remove(photo)),
    onPreviewTap: () => _show(photo),
    preview: AspectRatio(
      aspectRatio: photo.shape,
      child: Image.asset('assets/${photo.name}.jpg', fit: BoxFit.cover),
    ),
    child: Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(
          'assets/${photo.name}.jpg',
          fit: BoxFit.none,
          alignment: photo.part,
          cacheWidth: 660,
        ),
        if (_liked.contains(photo.id))
          const Align(
            alignment: AlignmentDirectional.bottomStart,
            child: Padding(
              padding: EdgeInsets.all(6),
              child: _Icon(_Sign.heart, color: Color(0xFFFFFFFF)),
            ),
          ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final safe = MediaQuery.viewPaddingOf(context),
        dark = MediaQuery.platformBrightnessOf(context) == Brightness.dark;
    return GlassBarRoom(
      bar: GlassNavigationBar(
        title: Text(
          GlassDevice.of(context) == GlassDevice.desktop
              ? 'Right-click something'
              : 'Hold something',
        ),
        controller: _scroll,
        scrollEdgeColor: widget.color,
        leading: [
          if (widget.onClose != null)
            GlassButtonGroup(
              items: [GlassBarItem.back(onPressed: widget.onClose)],
            ),
        ],
      ),
      builder: (context, top) => CustomScrollView(
        controller: _scroll,
        slivers: [
          SliverPadding(
            padding: EdgeInsets.fromLTRB(20, top, 20, safe.bottom + 30),
            sliver: SliverMainAxisGroup(
              slivers: [
                _heading('Messages'),
                SliverList.list(
                  children: [for (final talk in _talks) _talk(context, talk)],
                ),
                _heading('Albums'),
                SliverToBoxAdapter(
                  child: Row(
                    spacing: 20,
                    children: [
                      for (final (i, name) in const [
                        'Holidays',
                        'Family',
                      ].indexed)
                        Expanded(
                          child: GlassContextMenu(
                            semanticLabel: name,
                            items: _rows(-100 - i, () {}),
                            child: Container(
                              height: 110,
                              alignment: AlignmentDirectional.bottomStart,
                              padding: const EdgeInsets.all(14),
                              decoration: ShapeDecoration(
                                color: dark
                                    ? const Color(0xFF2C2C2E)
                                    : const Color(0xFFE8EEF6),
                                shape: GlassRoundedSuperellipseBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                              ),
                              child: Text(
                                name,
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                _heading('Photos'),
                SliverGrid.builder(
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 150,
                    mainAxisSpacing: 4,
                    crossAxisSpacing: 4,
                  ),
                  itemCount: _photos.length,
                  findChildIndexCallback: (key) {
                    final id = (key as ValueKey<int>).value,
                        at = _photos.indexWhere((photo) => photo.id == id);
                    return at < 0 ? null : at;
                  },
                  itemBuilder: (_, i) => _photo(_photos[i]),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// A conversation from its last message up, as high as it wants to be.
class _Conversation extends StatelessWidget {
  const _Conversation({required this.talk});

  final _Talk talk;

  @override
  Widget build(BuildContext context) => ColoredBox(
    // Off a black page in the dark.
    color: MediaQuery.platformBrightnessOf(context) == Brightness.dark
        ? const Color(0xFF1C1C1E)
        : const Color(0xFFFFFFFF),
    child: SingleChildScrollView(
      reverse: true,
      padding: const EdgeInsets.all(16),
      child: Column(
        spacing: 8,
        children: [
          for (final (i, words) in talk.says.indexed)
            Align(
              alignment: i.isEven
                  ? AlignmentDirectional.centerStart
                  : AlignmentDirectional.centerEnd,
              child: Container(
                constraints: const BoxConstraints(maxWidth: 250),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 9,
                ),
                decoration: ShapeDecoration(
                  color: i.isEven
                      ? const Color(0x24787880)
                      : const Color(0xFF0088FF),
                  shape: const GlassRoundedSuperellipseBorder(
                    borderRadius: BorderRadius.all(Radius.circular(18)),
                  ),
                ),
                child: Text(
                  words,
                  style: TextStyle(
                    fontSize: 16,
                    color: i.isEven ? null : const Color(0xFFFFFFFF),
                  ),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}

enum _Sign { heart, share, folder, trash }

/// Beside the page's name in the gallery's menu.
class PreviewsIcon extends StatelessWidget {
  const PreviewsIcon({super.key});

  @override
  Widget build(BuildContext context) => const _Icon(_Sign.folder);
}

class _Icon extends StatelessWidget {
  const _Icon(this.sign, {this.color});

  final _Sign sign;
  final Color? color;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: const Size.square(22),
    painter: _SignPainter(
      sign,
      color ??
          IconTheme.of(context).color ??
          DefaultTextStyle.of(context).style.color ??
          const Color(0xFF000000),
    ),
  );
}

class _SignPainter extends CustomPainter {
  const _SignPainter(this.sign, this.color);

  final _Sign sign;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.9
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.scale(size.shortestSide / 24);
    switch (sign) {
      case _Sign.heart:
        canvas.drawPath(
          Path()
            ..moveTo(12, 19.5)
            ..cubicTo(4, 14, 3.5, 9.5, 5.5, 7)
            ..cubicTo(7.5, 4.6, 10.6, 5, 12, 8)
            ..cubicTo(13.4, 5, 16.5, 4.6, 18.5, 7)
            ..cubicTo(20.5, 9.5, 20, 14, 12, 19.5)
            ..close(),
          line,
        );
      case _Sign.share:
        canvas
          ..drawLine(const Offset(12, 3.5), const Offset(12, 14), line)
          ..drawPoints(PointMode.polygon, const [
            Offset(8.5, 7),
            Offset(12, 3.5),
            Offset(15.5, 7),
          ], line)
          ..drawPoints(PointMode.polygon, const [
            Offset(9, 10),
            Offset(6, 10),
            Offset(6, 20),
            Offset(18, 20),
            Offset(18, 10),
            Offset(15, 10),
          ], line);
      case _Sign.folder:
        canvas.drawPath(
          Path()
            ..moveTo(4, 18.5)
            ..lineTo(4, 6)
            ..lineTo(9.5, 6)
            ..lineTo(11.5, 8.5)
            ..lineTo(20, 8.5)
            ..lineTo(20, 18.5)
            ..close(),
          line,
        );
      case _Sign.trash:
        canvas
          ..drawLine(const Offset(4.5, 6.5), const Offset(19.5, 6.5), line)
          ..drawLine(const Offset(9.5, 3.8), const Offset(14.5, 3.8), line)
          ..drawRRect(
            RRect.fromLTRBR(6.5, 6.5, 17.5, 20.5, const Radius.circular(2)),
            line,
          );
    }
  }

  @override
  bool shouldRepaint(_SignPainter old) =>
      old.sign != sign || old.color != color;
}
