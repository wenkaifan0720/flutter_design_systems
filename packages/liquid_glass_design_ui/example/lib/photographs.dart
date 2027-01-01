import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:ui_core/ui_core.dart'
    show RawButton, RawListSelection, RawListSelectionItem;

/// Photographs in a grid, chosen by a frame that a mouse draws round them.
class PhotographsTrial extends StatefulWidget {
  /// Shows them.
  const PhotographsTrial({super.key, required this.brightness});

  /// Light or dark.
  final Brightness brightness;

  @override
  State<PhotographsTrial> createState() => _PhotographsTrialState();
}

class _PhotographsTrialState extends State<PhotographsTrial> {
  static final _shots = List.generate(40, (i) => i);
  Set<int> _chosen = const {};

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Text(
          _chosen.isEmpty
              ? '${_shots.length} photographs'
              : '${_chosen.length} of ${_shots.length} chosen',
        ),
      ),
      SizedBox(
        height: 420,
        child: RawListSelection<int>(
          values: _shots,
          selected: _chosen,
          multiple: true,
          grid: true,
          frameBuilder: (context) =>
              GlassSelectionFrame(brightness: widget.brightness),
          onChanged: (now) => setState(() => _chosen = now),
          child: GridView.extent(
            maxCrossAxisExtent: 170,
            mainAxisSpacing: 20,
            crossAxisSpacing: 20,
            childAspectRatio: 4 / 3,
            padding: const EdgeInsets.all(20),
            children: [
              for (final shot in _shots)
                RawListSelectionItem<int>(
                  key: ValueKey(shot),
                  value: shot,
                  builder: (context, card) => RawButton(
                    focusNode: card.focusNode,
                    onPressed: card.press,
                    selected: card.selected,
                    semanticLabel: 'Photograph ${shot + 1}',
                    builder: (context, states, _) => GlassFocusRing(
                      shown: states.contains(WidgetState.focused),
                      shape: const GlassShape.rounded(10),
                      child: Container(
                        clipBehavior: Clip.antiAlias,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        foregroundDecoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          border: card.selected
                              ? Border.all(
                                  color: const Color(0xFF0A7AFF),
                                  width: 3,
                                )
                              : null,
                        ),
                        child: Image.asset(
                          'assets/${const ['meadow', 'cliffs', 'night'][shot % 3]}.jpg',
                          fit: BoxFit.none,
                          scale: 2,
                          alignment: Alignment(
                            -1 + (shot * 7 % 11) / 5,
                            -1 + (shot * 5 % 9) / 4,
                          ),
                          gaplessPlayback: true,
                          excludeFromSemantics: true,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    ],
  );
}
