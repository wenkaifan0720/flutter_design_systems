import 'package:pixel_art_ui/pixel_art_ui.dart';

/// A [WidgetStatesController] holding [states], for a specimen drawn in
/// them (a state sheet's cell).
class Held extends StatefulWidget {
  /// A specimen built in [states].
  const Held({super.key, required this.states, required this.builder});

  /// The states to hold.
  final Set<WidgetState> states;

  /// Builds the specimen with the controller.
  final Widget Function(BuildContext context, WidgetStatesController states)
  builder;

  @override
  State<Held> createState() => _HeldState();
}

class _HeldState extends State<Held> {
  late final WidgetStatesController _states = WidgetStatesController(
    widget.states,
  );

  @override
  void dispose() {
    _states.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _states);
}

/// A sheet's title and the line under it.
class SheetTitle extends StatelessWidget {
  /// A title reading [title].
  const SheetTitle(this.title, {super.key, this.sub});

  /// The title.
  final String title;

  /// The line under it.
  final String? sub;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final line = sub;
    return Padding(
      padding: EdgeInsets.only(bottom: PixelGrid.of(context).art(6)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PixelText(
            title,
            style: theme.textTheme.title.copyWith(color: theme.colors.text),
          ),
          if (line != null)
            PixelText(
              line,
              style: theme.textTheme.caption.copyWith(
                color: theme.colors.textMuted,
              ),
            ),
        ],
      ),
    );
  }
}
