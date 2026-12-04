// A sample from the package's README or doc/recipes.md, compiled here;
// readme_samples_test.dart checks the docs show it as written.
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

class NotesProgressBar extends StatefulWidget {
  const NotesProgressBar({super.key, required this.label, this.value});

  final String label;

  // How far, 0 to 1; null while the task can't say.
  final double? value;

  @override
  State<NotesProgressBar> createState() => _NotesProgressBarState();
}

class _NotesProgressBarState extends State<NotesProgressBar>
    with SingleTickerProviderStateMixin {
  // A run that sweeps along the track while the value is unknown.
  late final AnimationController _sweep = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _run();
  }

  @override
  void didUpdateWidget(NotesProgressBar old) {
    super.didUpdateWidget(old);
    _run();
  }

  void _run() {
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (widget.value == null && !still) {
      if (!_sweep.isAnimating) _sweep.repeat();
    } else {
      _sweep.stop();
    }
  }

  @override
  void dispose() {
    _sweep.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RawProgress(
      value: widget.value,
      semanticLabel: widget.label,
      // A quick task shows no bar at all; one that shows stays long enough
      // to read.
      delay: const Duration(milliseconds: 150),
      minimumShow: const Duration(milliseconds: 500),
      builder: (context, details) => Container(
        height: 4,
        color: const Color(0xFFCBD5E1),
        alignment: AlignmentDirectional.centerStart,
        child: details.indeterminate
            ? AnimatedBuilder(
                animation: _sweep,
                builder: (context, _) => FractionallySizedBox(
                  widthFactor: 0.3,
                  heightFactor: 1,
                  alignment: AlignmentDirectional(_sweep.value * 2 - 1, 0),
                  child: const ColoredBox(color: Color(0xFF2563EB)),
                ),
              )
            : FractionallySizedBox(
                widthFactor: details.fraction,
                heightFactor: 1,
                child: const ColoredBox(color: Color(0xFF2563EB)),
              ),
      ),
    );
  }
}
