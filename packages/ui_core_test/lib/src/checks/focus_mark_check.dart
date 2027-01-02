part of '../checks.dart';

/// Finds controls that hardly show that they have the keyboard's focus, or whose focus ring is cut off.
///
/// It presses Tab through the page once, and compares the pixels of each control with and without the focus. The change
/// must be worth a line [line] thick along the control's shorter side, with at least [contrast].
///
/// Put selected, coloured and dark controls on the page too, and check light and dark mode:
///
/// ```dart
/// expect(
///   await tester.runDesignCheck(const DesignFocusMarkCheck()),
///   hasNoDesignProblems,
/// );
/// ```
@immutable
class DesignFocusMarkCheck implements DesignCheck {
  /// Creates the check.
  const DesignFocusMarkCheck({
    this.label = '',
    this.line = 2,
    this.contrast = 3,
    this.most = 300,
  });

  /// The name of what is checked, for the messages.
  final String label;

  /// How thick a line the focus must be worth, in logical pixels.
  final double line;

  /// The smallest contrast of a pixel with the same pixel without the focus.
  final double contrast;

  /// How many controls it checks at most.
  final int most;

  // How far round a control its mark is looked for.
  static const double _round = 14;

  // The same for a field, whose words have the focus: its frame goes round its
  // icons and its keys too.
  static const double _roundField = 64;

  // The longest line it asks for: marks at a large card's corners are seen as
  // well as those at a button's, and so is a ring round a slider's knob.
  static const double _longest = 48;

  @override
  Future<DesignReport> checkOn(WidgetTester tester, {Finder? at}) async {
    final window = _global(
      _testedContext(tester, at).findRenderObject()! as RenderBox,
    );
    final focused = FocusManager.instance.primaryFocus;
    if (focused is! FocusScopeNode) focused?.unfocus();
    await _settle(tester, 2);
    final found = <String>{};
    final met = <FocusNode>{};
    while (met.length < most) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await _settle(tester, 6);
      final node = FocusManager.instance.primaryFocus;
      final box = node?.context?.findRenderObject();
      if (node == null || node is FocusScopeNode || box is! RenderBox) break;
      if (!met.add(node)) break;
      final place = _global(box);
      final isField = _semanticsOf(box).entry;
      final area = place
          .inflate(isField ? _roundField : _round)
          .intersect(window);
      if (area.width < 1 || area.height < 1) continue;
      final name = _nameOf(_controlRound(box));
      final clip = _clipOf(box, throughScrolls: true) ?? window;
      final marked = await _read(tester, area);
      node.unfocus();
      await _settle(tester, 6);
      final plain = await _read(tester, area);
      if (node.context == null) continue;
      node.requestFocus();
      await _settle(tester, 2);
      final worth = marked.changedFrom(plain, contrast);
      final reach = marked.reachPast(place.shift(-area.topLeft), plain, _seen);
      final thick =
          worth / math.min(_longest, math.min(place.width, place.height));
      if (thick < line) {
        found.add(
          '$name hardly shows that it has the focus (a line '
          '${_px(thick)} px thick along its shorter side, in ${_px(contrast)} '
          'to 1; ${_px(line)} is asked for)',
        );
        continue;
      }
      var cuts = _cut(reach, place, clip, isWhole: !isField);
      if (cuts.isNotEmpty && !isField) {
        // A ring round more than the control, such as round a tag and its
        // cross, ends farther out.
        final wide = place.inflate(_roundField).intersect(window);
        final marked = await _read(tester, wide);
        node.unfocus();
        await _settle(tester, 6);
        final plain = await _read(tester, wide);
        if (node.context == null) continue;
        node.requestFocus();
        await _settle(tester, 2);
        final far = marked.reachPast(place.shift(-wide.topLeft), plain, _seen);
        final ends = {
          for (final (i, side) in _sides.indexed) side: far[i] ?? 0,
        };
        cuts = [
          for (final cut in cuts)
            if (ends[cut.$1]! <= _round) cut,
        ];
      }
      for (final (side, shown, whole) in cuts) {
        found.add(
          'the focus\'s mark on $name is cut at its $side (${_px(shown)} of '
          '${_px(whole)} px)',
        );
      }
    }
    FocusManager.instance.primaryFocus?.unfocus();
    await _settle(tester, 2);
    return DesignReport(
      label,
      found.toList(),
      advisories: [
        if (met.isEmpty) 'Tab reaches no control on the page: nothing was read',
      ],
    );
  }

  // The pixels of [area] of the screen, two for each logical one.
  static Future<DrawnPixels> _read(WidgetTester tester, Rect area) async {
    final view = tester.binding.renderViews.first;
    final ratio = view.flutterView.devicePixelRatio;
    final layer = view.debugLayer! as OffsetLayer;
    final pixels = await tester.runAsync(
      () => DrawnPixels.ofLayer(
        layer,
        Rect.fromPoints(area.topLeft * ratio, area.bottomRight * ratio),
        scale: _dots / ratio,
        ratio: _dots,
      ),
    );
    return pixels!;
  }

  static const double _dots = 2;

  // What of a mark is told from what is round it, a glow's edge too.
  static const double _seen = 1.3;

  // In the order of [DrawnPixels.reachPast].
  static const List<String> _sides = ['top', 'foot', 'left', 'right'];

  // The sides at which a mark that stands out of [place] alike is cut, by how far
  // it [reach]es out at each, with how far elsewhere: one side where the other
  // three are alike round a control that [isWhole], or those at which [clip] ends
  // within its reach.
  static List<(String, double, double)> _cut(
    List<double?> reach,
    Rect place,
    Rect clip, {
    required bool isWhole,
  }) {
    final rooms = [
      place.top - clip.top,
      clip.bottom - place.bottom,
      place.left - clip.left,
      clip.right - place.right,
    ];
    final sides = [
      for (final (i, side) in _sides.indexed) (side, reach[i], rooms[i]),
    ];
    final whole = reach.fold(0.0, (most, it) => math.max(most, it ?? 0));
    if (whole < 1.5) return const [];
    // One that stays well inside at a side is whole there, round a part of the
    // control.
    if (sides.any((side) => (side.$2 ?? 0) < -1)) return const [];
    final less = [
      for (final (name, shown, room) in sides)
        if ((shown ?? 0) < whole - 1) (name, math.max(0.0, shown ?? 0), room),
    ];
    final isCut =
        less.length == 1 && isWhole ||
        less.length <= 2 && less.every((side) => side.$3 < whole - 0.5);
    return [
      if (isCut)
        for (final (name, shown, _) in less) (name, shown, whole),
    ];
  }
}
