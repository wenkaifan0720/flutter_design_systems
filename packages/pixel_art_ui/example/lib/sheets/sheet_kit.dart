import 'package:pixel_art_ui/pixel_art_ui.dart';

/// A sheet's section: a heading over its specimens, a rule under them.
class SheetSection extends StatelessWidget {
  /// A section reading [title] over [children].
  const SheetSection(this.title, {super.key, required this.children});

  /// The heading.
  final String title;

  /// The specimens, wrapped along the width.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final grid = PixelGrid.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: grid.art(8)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PixelText(
            title,
            style: theme.textTheme.label.copyWith(color: theme.colors.text),
          ),
          const PixelGapY(1),
          const SizedBox(width: double.infinity, child: PixelDivider()),
          const PixelGapY(4),
          Wrap(
            spacing: grid.art(8),
            runSpacing: grid.art(6),
            crossAxisAlignment: WrapCrossAlignment.start,
            children: children,
          ),
        ],
      ),
    );
  }
}

/// A specimen under its caption.
class Spec extends StatelessWidget {
  /// [child] captioned [label], [width] art pixels wide when given.
  const Spec(this.label, this.child, {super.key, this.width});

  /// The caption.
  final String label;

  /// The specimen.
  final Widget child;

  /// Its width in art pixels; its own when null.
  final int? width;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final w = width;
    final column = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PixelText(
          label,
          style: theme.textTheme.caption.copyWith(
            color: theme.colors.textMuted,
          ),
        ),
        const PixelGapY(2),
        child,
      ],
    );
    return w == null
        ? column
        : SizedBox(width: PixelGrid.of(context).art(w), child: column);
  }
}

/// A specimen that keeps a value of its own.
class Live<T> extends StatefulWidget {
  /// Builds with the value and its setter, from [initial].
  const Live({super.key, required this.initial, required this.builder});

  /// The first value.
  final T initial;

  /// Builds the specimen.
  final Widget Function(BuildContext context, T value, ValueChanged<T> set)
  builder;

  @override
  State<Live<T>> createState() => _LiveState<T>();
}

class _LiveState<T> extends State<Live<T>> {
  late T _value = widget.initial;

  @override
  Widget build(BuildContext context) =>
      widget.builder(context, _value, (v) => setState(() => _value = v));
}
