// A sample from the package's README or doc/recipes.md, compiled here;
// readme_samples_test.dart checks the docs show it as written.
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// A slider from 0 to 1: the track takes taps and drags, the handle on it
/// takes the keys and carries what a screen reader hears.
class NotesSlider extends StatefulWidget {
  const NotesSlider({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final double value;
  final ValueChanged<double>? onChanged;

  @override
  State<NotesSlider> createState() => _NotesSliderState();
}

class _NotesSliderState extends State<NotesSlider> {
  static const _thumb = 20.0;
  static const _target = 40.0;
  bool _dragging = false;

  @override
  Widget build(BuildContext context) {
    final change = widget.onChanged;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final run = width - _thumb;
        double valueAt(Offset local) {
          final dx = rtl ? width - local.dx : local.dx;
          return ((dx - _thumb / 2) / run).clamp(0.0, 1.0);
        }

        void drag(Offset local) => change?.call(valueAt(local));
        final start = widget.value * run + _thumb / 2 - _target / 2;
        // The track takes taps and drags. One cursor from the slider's
        // state, as Material's Slider resolves one, dragging first: the
        // click cursor over the track, and grabbing for the whole drag,
        // whatever part the pointer crosses (RawRangeSlider's rule). The
        // handle grabs, and is grabbing while dragged.
        return MouseRegion(
          cursor: change == null
              ? MouseCursor.defer
              : _dragging
              ? SystemMouseCursors.grabbing
              : SystemMouseCursors.click,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: change == null ? null : (d) => drag(d.localPosition),
            onHorizontalDragStart: change == null
                ? null
                : (d) {
                    setState(() => _dragging = true);
                    drag(d.localPosition);
                  },
            onHorizontalDragUpdate: change == null
                ? null
                : (d) => drag(d.localPosition),
            onHorizontalDragEnd: (_) => setState(() => _dragging = false),
            onHorizontalDragCancel: () => setState(() => _dragging = false),
            child: SizedBox(
              height: _target,
              child: Stack(
                clipBehavior: Clip.none,
                alignment: AlignmentDirectional.centerStart,
                children: [
                  Container(
                    height: 4,
                    margin: const EdgeInsets.symmetric(horizontal: _thumb / 2),
                    color: const Color(0xFFCBD5E1),
                  ),
                  PositionedDirectional(
                    start: start,
                    child: RawValueHandle(
                      value: widget.value,
                      onChanged: change,
                      dragging: _dragging,
                      semanticLabel: widget.label,
                      builder: (context, states) => Container(
                        width: _thumb,
                        height: _thumb,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: states.contains(WidgetState.disabled)
                              ? const Color(0xFF94A3B8)
                              : const Color(0xFF2563EB),
                          border: states.contains(WidgetState.focused)
                              ? Border.all(
                                  color: const Color(0xFF0F172A),
                                  width: 2,
                                )
                              : null,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
