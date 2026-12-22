import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

/// A walk's page over its photograph: stars and the word they mean, a place name whose card shows while a pointer rests on it (or a
/// finger holds it), and a tour that points at each in turn.
class Guides extends StatefulWidget {
  const Guides({super.key, required this.brightness, required this.onClose});

  final Brightness brightness;
  final VoidCallback onClose;

  @override
  State<Guides> createState() => _GuidesState();
}

class _GuidesState extends State<Guides> {
  final _rating = GlobalKey(), _place = GlobalKey(), _save = GlobalKey();
  double _stars = 0;
  int? _step;
  bool _saved = false;

  bool get _dark => widget.brightness == Brightness.dark;

  @override
  Widget build(BuildContext context) {
    final ink = _dark ? const Color(0xFFFFFFFF) : const Color(0xFF000000);
    final inset = MediaQuery.paddingOf(context);
    return DefaultTextStyle(
      style: TextStyle(
        fontFamily: 'Plex',
        fontSize: 17,
        height: 1.3,
        color: ink,
      ),
      child: GlassScope(
        child: Overlay.wrap(
          child: GlassTour(
            index: _step,
            onChanged: (step) => setState(() => _step = step),
            brightness: widget.brightness,
            steps: [
              GlassTourStep(
                target: _rating,
                title: 'Rate the walk',
                message: 'Tap a star or slide along them. The word under them says what they mean.',
              ),
              GlassTourStep(
                target: _place,
                title: 'More about a place',
                message: 'Rest the pointer on a name, or hold it, and its card opens.',
              ),
              GlassTourStep(
                target: _save,
                title: 'Keep it',
                message: 'Saved walks open without a connection.',
              ),
            ],
            child: DecoratedBox(
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: AssetImage(
                    _dark ? 'assets/night.jpg' : 'assets/meadow.jpg',
                  ),
                  fit: BoxFit.cover,
                ),
              ),
              child: Stack(
                children: [
                  Column(
                    children: [
                      Padding(
                        padding: EdgeInsetsDirectional.only(
                          start: 16 + inset.left,
                          end: 16 + inset.right,
                          top: inset.top + 12,
                        ),
                        // At large sizes the two go onto two lines rather than touch.
                        child: SizedBox(
                          width: double.infinity,
                          child: Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              GlassButton(
                                onPressed: widget.onClose,
                                brightness: widget.brightness,
                                child: const Text('Done'),
                              ),
                              GlassButton(
                                onPressed: () => setState(() => _step = 0),
                                brightness: widget.brightness,
                                child: const Text('Show me round'),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Expanded(
                        child: ListView(
                          padding: EdgeInsets.fromLTRB(
                            16,
                            20,
                            16,
                            inset.bottom + 120,
                          ),
                          children: [
                            Glass(
                              brightness: widget.brightness,
                              shape: const GlassShape.rounded(26),
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  20,
                                  18,
                                  20,
                                  20,
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Avebury to Ogbourne',
                                      style: TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text.rich(
                                      TextSpan(
                                        children: [
                                          const TextSpan(
                                            text: 'Twelve miles along ',
                                          ),
                                          WidgetSpan(
                                            alignment:
                                                PlaceholderAlignment.baseline,
                                            baseline: TextBaseline.alphabetic,
                                            child: KeyedSubtree(
                                              key: _place,
                                              child: GlassHoverCard(
                                                brightness: widget.brightness,
                                                onPressed: () {},
                                                content: (context) => SizedBox(
                                                  width: 260,
                                                  child: Padding(
                                                    padding:
                                                        const EdgeInsets.fromLTRB(
                                                          18,
                                                          16,
                                                          18,
                                                          18,
                                                        ),
                                                    child: Column(
                                                      mainAxisSize:
                                                          MainAxisSize.min,
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        Text(
                                                          'The Ridgeway',
                                                          style: TextStyle(
                                                            fontSize: 17,
                                                            fontWeight:
                                                                FontWeight.w600,
                                                            color: ink,
                                                          ),
                                                        ),
                                                        const SizedBox(
                                                          height: 4,
                                                        ),
                                                        const DefaultGlassTextTone(
                                                          tone: GlassTextTone
                                                              .secondary,
                                                          child: Text(
                                                            "One of the oldest roads in Britain: 87 miles of chalk downland from Avebury to Ivinghoe Beacon.",
                                                            style: TextStyle(
                                                              fontSize: 15,
                                                            ),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                                // The span already scales what is in it with the text.
                                                child: const Text(
                                                  'the Ridgeway',
                                                  textScaler:
                                                      TextScaler.noScaling,
                                                ),
                                              ),
                                            ),
                                          ),
                                          const TextSpan(
                                            text: ', past Barbury Castle and down to the river at Ogbourne St George.',
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 22),
                                    const Text(
                                      'How was it?',
                                      style: TextStyle(fontSize: 15),
                                    ),
                                    const SizedBox(height: 6),
                                    KeyedSubtree(
                                      key: _rating,
                                      child: GlassRating(
                                        value: _stars,
                                        onChanged: (value) =>
                                            setState(() => _stars = value),
                                        labels: const [
                                          'Poor',
                                          'Fair',
                                          'Good',
                                          'Very good',
                                          'Loved it',
                                        ],
                                        brightness: widget.brightness,
                                        semanticLabel: 'How was it?',
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: inset.bottom + 28,
                    child: Center(
                      child: KeyedSubtree(
                        key: _save,
                        child: GlassButton(
                          onPressed: () => setState(() => _saved = !_saved),
                          brightness: widget.brightness,
                          child: Text(_saved ? 'Saved' : 'Save walk'),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
