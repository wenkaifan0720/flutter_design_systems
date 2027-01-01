part of '../stint_frosted.dart';

/// The head of a talk: whose it is, and its views.
class _TalkHead extends StatelessWidget {
  const _TalkHead({
    required this.mark,
    required this.title,
    required this.facts,
    required this.tabs,
    this.act,
    this.back,
  });

  final Widget mark;
  final String title;
  final List<String> facts;
  final Widget tabs;

  /// A control at the head's end.
  final Widget? act;

  /// The way back where the page stands over its list.
  final Widget? back;

  @override
  Widget build(BuildContext context) {
    final phone = context.isPhone, wide = FrostedBreakpoints.isWide(context);
    final words = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: phone
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.type.titleLarge,
          ),
        ),
        LayoutBuilder(
          builder: (context, box) {
            final line = facts
                .where((f) => f.isNotEmpty)
                .join(context.words.dot);
            final style = context.kit.text(context).quiet;
            // On a narrow phone the last alone, how things stand now. The others are
            // under About.
            final fits = textWidth(context, line, style) <= box.maxWidth;
            return Facts(fits ? facts : [facts.last], maxLines: 1);
          },
        ),
      ],
    );
    return Padding(
      padding: EdgeInsets.only(
        top: wide ? FrostedChromeMetrics.barTopWide : 8,
        bottom: 8,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Row(
              spacing: 12,
              children: [
                ?back,
                // In large type a low window has the room of it for the tabs.
                if (!phone && !(context.isLow && largeText(context))) mark,
                Expanded(child: words),
                if (!phone) tabs,
                // On a phone the title keeps the middle.
                ?act ?? (phone ? const SizedBox(width: 44) : null),
              ],
            ),
          ),
          if (phone) tabs,
        ],
      ),
    );
  }
}

/// The page's light coming back over the talk, so that it goes out softly at
/// the field, and on a wide window under the page's title. (A mask over the
/// talk itself would take the light from behind its cards' glass.)
class _GoesOut extends StatelessWidget {
  const _GoesOut();

  /// How far it takes.
  static const reach = 24.0;

  @override
  Widget build(BuildContext context) {
    Widget end(bool top) => ClipRect(
      clipper: _End(top: top),
      // As large as the talk, for the light to lie where the page's lies.
      child: ShaderMask(
        blendMode: BlendMode.dstIn,
        shaderCallback: (rect) => RawLinearGradient(
          begin: top ? Alignment.topCenter : Alignment.bottomCenter,
          end: top ? Alignment.bottomCenter : Alignment.topCenter,
          colors: const [Color(0xff000000), Color(0x00000000)],
          stops: [0, reach / rect.height],
        ).createShader(rect),
        child: const FrostedBackdropView(),
      ),
    );
    return IgnorePointer(
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (FrostedBreakpoints.isWide(context)) end(true),
          end(false),
        ],
      ),
    );
  }
}

class _End extends CustomClipper<Rect> {
  const _End({required this.top});

  final bool top;

  @override
  Rect getClip(Size size) => Rect.fromLTWH(
    0,
    top ? 0 : size.height - _GoesOut.reach,
    size.width,
    _GoesOut.reach,
  );

  @override
  bool shouldReclip(_End old) => top != old.top;
}

/// Ends what scrolls over the field where the field begins. Its cards' shadows
/// at the sides stay whole.
class _OverField extends CustomClipper<Rect> {
  const _OverField();

  @override
  Rect getClip(Size size) =>
      Rect.fromLTRB(-100, -100, size.width + 100, size.height);

  @override
  bool shouldReclip(_OverField old) => false;
}
