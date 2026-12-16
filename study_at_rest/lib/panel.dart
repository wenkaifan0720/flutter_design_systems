import 'package:flutter/services.dart';
import 'package:polariscope_ui/polariscope_ui.dart';

/// The settings beside the page: plain, so only the page shows the plastic.
class Panel extends StatefulWidget {
  const Panel({
    super.key,
    required this.bands,
    required this.onBands,
    required this.rows,
    required this.code,
  });
  final PolariscopeBands bands;
  final ValueChanged<PolariscopeBands> onBands;
  final List<(String, String, Map<String, String>, ValueChanged<String>)> rows;
  final String Function() code;
  @override
  State<Panel> createState() => _PanelState();
}

class _PanelState extends State<Panel> {
  String? _copied;

  TextStyle _style(Color c, [double size = 13]) => TextStyle(
    fontFamily: 'packages/polariscope_ui/Archivo',
    fontSize: size,
    height: 1.35,
    color: c,
  );

  Widget _chip(String label, bool on, VoidCallback tap) => GestureDetector(
    onTap: tap,
    child: MouseRegion(
      cursor: SystemMouseCursors.click,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: on ? const Color(0xFFF2F2EF) : const Color(0xFF3B3F46),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          label,
          style: _style(on ? const Color(0xFF15171A) : const Color(0xFFE6E8EA)),
        ),
      ),
    ),
  );

  Widget _slider(
    String name,
    String about,
    double value,
    double max,
    ValueChanged<double> set,
  ) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Text(name, style: _style(const Color(0xFFF2F2EF)))),
            Text(
              value.toStringAsFixed(2),
              style: _style(const Color(0xFFF2F2EF)),
            ),
          ],
        ),
        Text(about, style: _style(const Color(0xFFB4B9BF), 12)),
        LayoutBuilder(
          builder: (context, box) {
            void at(double x) => set(
              ((x / box.maxWidth).clamp(0.0, 1.0) * max * 20).round() / 20,
            );
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapDown: (d) => at(d.localPosition.dx),
              onHorizontalDragUpdate: (d) => at(d.localPosition.dx),
              child: SizedBox(
                height: 28,
                child: CustomPaint(painter: _Track(value / max)),
              ),
            );
          },
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final b = widget.bands;
    return ColoredBox(
      color: const Color(0xFF24272B),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (name, value, options, set) in widget.rows)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: _style(const Color(0xFFB4B9BF), 12)),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 4,
                      runSpacing: 4,
                      children: [
                        for (final MapEntry(key: k, value: l)
                            in options.entries)
                          _chip(l, k == value, () => set(k)),
                      ],
                    ),
                  ],
                ),
              ),
            _slider(
              'strength',
              'How strong the colour is',
              b.strength,
              1,
              (v) => widget.onBands(b.copyWith(strength: v)),
            ),
            _slider(
              'cover',
              'How much of a piece it covers',
              b.cover,
              1,
              (v) => widget.onBands(b.copyWith(cover: v)),
            ),
            _slider(
              'width',
              'How wide the bands are',
              b.width,
              2.5,
              (v) => widget.onBands(b.copyWith(width: v)),
            ),
            _slider(
              'colors',
              'How many colours they run through',
              b.colors,
              2,
              (v) => widget.onBands(b.copyWith(colors: v)),
            ),
            _slider(
              'shift',
              'How far they move with the pointer and scroll',
              b.shift,
              3,
              (v) => widget.onBands(b.copyWith(shift: v)),
            ),
            _slider(
              'drift',
              'How fast they wander by themselves, 0 still',
              b.drift,
              3,
              (v) => widget.onBands(b.copyWith(drift: v)),
            ),
            const SizedBox(height: 16),
            Align(
              alignment: Alignment.centerLeft,
              child: _chip('Copy as code', true, () async {
                final text = widget.code();
                await Clipboard.setData(ClipboardData(text: text));
                if (mounted) setState(() => _copied = text);
              }),
            ),
            if (_copied != null && _copied == widget.code()) ...[
              const SizedBox(height: 8),
              Text(
                'Copied:\n$_copied',
                style: _style(const Color(0xFFE6E8EA), 12),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Track extends CustomPainter {
  const _Track(this.t);
  final double t;
  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height / 2;
    final x = 7 + (size.width - 14) * t.clamp(0.0, 1.0);
    final p = Paint()
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    canvas
      ..drawLine(
        Offset(2, y),
        Offset(size.width - 2, y),
        p..color = const Color(0xFF4A4F57),
      )
      ..drawLine(Offset(2, y), Offset(x, y), p..color = const Color(0xFFF2F2EF))
      ..drawCircle(Offset(x, y), 7, p);
  }

  @override
  bool shouldRepaint(_Track old) => old.t != t;
}
