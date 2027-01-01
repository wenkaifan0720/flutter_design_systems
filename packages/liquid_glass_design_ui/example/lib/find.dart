import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:ui_core/ui_core.dart' show RawPlatformScope;

/// A long text with a find bar, as an iPhone's apps have it: words are looked for all over the page, and in the notes under it they can be
/// replaced too. Command F, or Control F, opens it.
class FindPage extends StatelessWidget {
  const FindPage({super.key, this.brightness, this.onClose});

  /// Whether the app was opened at the page's own address, `#/find`. It takes `dark`, `rtl`, `big`, `calm`, `mac` for a Mac's
  /// sizes and `long`, thirty times the text.
  static bool get addressed => Uri.base.fragment.startsWith('/find');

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
              builder: (_) => _Walk(color: color, onClose: onClose),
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

class _Walk extends StatefulWidget {
  const _Walk({required this.color, this.onClose});

  final Color color;
  final VoidCallback? onClose;

  @override
  State<_Walk> createState() => _WalkState();
}

class _WalkState extends State<_Walk> {
  static const _parts = [
    (
      'Round the lake',
      [
        'The trail starts at the boathouse and keeps the lake on its left all day. Allow five hours, and an hour more with children.',
        'Behind the last houses it leaves the road and climbs through beech and hazel. After rain this part of the trail is slippery.',
      ],
    ),
    (
      'To the hut',
      [
        'At the second bridge the path from the village joins the trail. Fill your bottles here: there is no water before the hut.',
        'The wood opens at the old mill. From its wall you see the whole lake, the island and the ferry on its way to the far shore.',
        'Now it goes up in short turns. Take the lower trail when snow lies in the gully, which it often does until May.',
        'The hut stands on a saddle between two hills. It serves soup, bread and coffee from June to October.',
      ],
    ),
    (
      'Down again',
      [
        'Two ways lead down from the hut. The steep one follows the stream and is quicker; the other keeps to the ridge and has the view.',
        'On the ridge the trail is marked in white and red. In fog, stay with the marks and don’t cut the corners.',
        'Below the trees you meet the forest road. It leads past the sawmill and the café to the ferry.',
        'The last ferry leaves at six. If you miss it, the trail along the north shore brings you back in an hour and a half.',
      ],
    ),
    (
      'What to bring',
      [
        'Good shoes, a warm layer and something against the rain. The weather comes over the ridge faster than you think.',
        'A map helps where the trail divides. Phones have no signal between the mill and the hut.',
      ],
    ),
  ];

  final _scroll = ScrollController(),
      _notes = TextEditingController(
        text: 'Trail open again since Monday.\nAsk at the hut about the upper trail.\nTake the early ferry.',
      );
  bool _finds = false, _likes = false;

  @override
  void dispose() {
    _scroll.dispose();
    _notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final desk = GlassDevice.of(context) == GlassDevice.desktop,
        body = desk ? 15.0 : 17.0,
        safe = MediaQuery.viewPaddingOf(context),
        find = GlassButtonGroup(
          items: [
            GlassBarItem(
              icon: const FindIcon(size: 24),
              semanticLabel: 'Find on page',
              onPressed: () => setState(() => _finds = !_finds),
            ),
          ],
        ),
        like = GlassButtonGroup(
          items: [
            GlassBarItem(
              label: Text(_likes ? 'Saved' : 'Save'),
              onPressed: () => setState(() => _likes = !_likes),
            ),
          ],
        );
    return Stack(
      children: [
        Positioned.fill(
          child: GlassBarRoom(
            bar: GlassNavigationBar(
              title: const Text('A walk'),
              controller: _scroll,
              scrollEdgeColor: widget.color,
              leading: [
                if (widget.onClose != null)
                  GlassButtonGroup(
                    items: [GlassBarItem.back(onPressed: widget.onClose)],
                  ),
              ],
              trailing: [if (desk) like, find],
            ),
            builder: (context, top) => GlassFindBar(
              open: _finds,
              onOpenChanged: (open) => setState(() => _finds = open),
              child: SingleChildScrollView(
                controller: _scroll,
                padding: EdgeInsets.fromLTRB(
                  20,
                  top + 10,
                  20,
                  safe.bottom + (desk ? 30 : 70),
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 640),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (
                          var i = FindPage._says('long') ? 30 : 1;
                          i > 0;
                          i--
                        )
                          for (final (title, paragraphs) in _parts) ...[
                            Semantics(
                              header: true,
                              child: Text(
                                title,
                                style: TextStyle(
                                  fontSize: body + 5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            for (final paragraph in paragraphs)
                              Padding(
                                padding: const EdgeInsets.only(top: 10),
                                child: Text(
                                  paragraph,
                                  style: TextStyle(
                                    fontSize: body,
                                    height: 1.45,
                                  ),
                                ),
                              ),
                            const SizedBox(height: 28),
                          ],
                        Text(
                          'My notes',
                          style: TextStyle(
                            fontSize: body + 5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 10),
                        GlassTextField(
                          controller: _notes,
                          semanticLabel: 'My notes',
                          minLines: 3,
                          maxLines: null,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        // The find bar stands there meanwhile.
        if (!desk && !_finds)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: GlassToolbar(
              semanticLabel: 'A walk',
              children: [const GlassBarSpacer(), like],
            ),
          ),
      ],
    );
  }
}

/// A lens, in the page's bar and beside its name in the gallery's menu.
class FindIcon extends StatelessWidget {
  const FindIcon({super.key, this.size = 22});

  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: _LensPainter(
      IconTheme.of(context).color ??
          DefaultTextStyle.of(context).style.color ??
          const Color(0xFF000000),
    ),
  );
}

class _LensPainter extends CustomPainter {
  const _LensPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    canvas
      ..scale(size.shortestSide / 24)
      ..drawCircle(const Offset(10.5, 10.5), 6.5, line)
      ..drawLine(const Offset(15.5, 15.5), const Offset(20, 20), line);
  }

  @override
  bool shouldRepaint(_LensPainter old) => old.color != color;
}
