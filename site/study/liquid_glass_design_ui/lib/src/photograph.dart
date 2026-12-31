part of '../stint_liquid_glass_design.dart';

/// The photograph that a link lays under the chats (`photo=1`), to see the glass over one.
const _meadow = 'assets/photographs/meadow.webp';

/// The pages of a place in here lie over the photograph ([_Page.overPhotograph]).
class _OverPhotograph extends InheritedWidget {
  const _OverPhotograph({required super.child});

  static bool of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<_OverPhotograph>() != null;

  @override
  bool updateShouldNotify(_OverPhotograph old) => false;
}

/// The photograph as a page's ground: in the light as it was taken, in the dark as in the evening, when light and colour go.
class _Photograph extends StatelessWidget {
  const _Photograph({required this.under});

  /// Whether the timer is in the bar at the top: in the evening its sky is darker then, so that the timer's blue is read over it.
  final bool under;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(end: _dark(context) ? 1 : 0),
    duration: rawReduceMotionOf(context) ? Duration.zero : const Duration(milliseconds: 200),
    builder: (context, evening, photograph) => DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        gradient: GlassLinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.center,
          colors: [Color.fromRGBO(0, 0, 0, under ? .5 * evening : 0), const Color(0x00000000)],
        ),
      ),
      child: ColorFiltered(colorFilter: ColorFilter.matrix(_light(evening)), child: photograph),
    ),
    child: Image.asset(
      _asset(_meadow),
      fit: BoxFit.cover,
      // On a phone the firs, the snow on the mountains and the flowers; a wide window has the slope under its field, not the bright leaves.
      alignment: const Alignment(-.1, -1),
      excludeFromSemantics: true,
    ),
  );

  // How much is left at [evening] of red, green and blue, and of what tells them apart.
  static List<double> _light(double evening) {
    const last = [.29, .31, .36];
    final own = 1 - .5 * evening;
    return [
      for (final (row, left) in last.indexed) ...[
        for (final (column, share) in const [.2126, .7152, .0722].indexed) ((1 - own) * share + (row == column ? own : 0)) * lerpDouble(1, left, evening)!,
        0,
        0,
      ],
      0, 0, 0, 1, 0, //
    ];
  }
}
