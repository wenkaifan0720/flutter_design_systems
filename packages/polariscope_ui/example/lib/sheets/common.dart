import 'package:flutter/widgets.dart';
import 'package:polariscope_ui/polariscope_ui.dart';

/// A titled group of parts on a gallery sheet, [width] wide.
class SheetGroup extends StatelessWidget {
  const SheetGroup({
    super.key,
    required this.title,
    required this.children,
    this.width = 340,
  });

  final String title;
  final List<Widget> children;
  final double width;

  @override
  Widget build(BuildContext context) {
    final t = PolariscopeTheme.of(context);
    return SizedBox(
      width: width,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title.toUpperCase(),
            style: t.textTheme.caption.copyWith(
              color: t.colors.inkSoft,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 12),
          for (final (i, c) in children.indexed) ...[
            if (i > 0) const SizedBox(height: 14),
            c,
          ],
        ],
      ),
    );
  }
}

/// A sheet of [groups] that wrap to the window.
class SheetPage extends StatelessWidget {
  const SheetPage({super.key, required this.groups});

  final List<Widget> groups;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.all(24),
    child: Wrap(spacing: 40, runSpacing: 36, children: groups),
  );
}

/// A stretch of screen, [height] high, for a part that runs past the
/// screen's edges (a sheet): it is cut where the screen would cut it.
class ScreenFrame extends StatelessWidget {
  const ScreenFrame({
    super.key,
    required this.height,
    required this.alignment,
    required this.child,
  });

  final double height;
  final AlignmentGeometry alignment;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = PolariscopeTheme.of(context).colors;
    return Container(
      height: height,
      decoration: BoxDecoration(
        border: Border.all(color: c.rule),
        borderRadius: BorderRadius.circular(16),
      ),
      clipBehavior: Clip.antiAlias,
      child: Align(alignment: alignment, child: child),
    );
  }
}
