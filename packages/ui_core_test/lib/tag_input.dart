/// A test for a design system's tag input. A finger and a mouse must hit the button that removes a tag and not remove the
/// tag beside it, and a screen reader must say which tag it removes. The text of the field must not become higher for a
/// screen reader when there are several lines of tags.
///
/// ```dart
/// testTagInput(
///   app: (home) => PlannerApp(home: home),
///   field: (tags, onChanged) => PlannerTagInput(
///     options: const ['Work', 'Home', 'Travel'],
///     values: tags,
///     onChanged: onChanged,
///   ),
/// );
/// ```
library;

import 'dart:math' as math;
import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

/// Tests that each tag of a tag input can be removed with a finger, a mouse and a screen reader.
///
/// [app] puts a home page in the design system's app. [field] builds the tag input with its tags and the callback for
/// the new list. It gets three tags in a narrow window, so that they stand in more than one line.
///
/// The button must be as large for a press as the design system's own smallest target ([RawTapTargetScope]), or for a
/// finger as [least], as far as the lines above and below it leave space. A press nearer to another tag or to the text
/// must not remove the tag.
///
/// For a screen reader the button must have a name that contains the tag and says more than the tag, such as "Remove
/// Work". A tag whose button a screen reader doesn't find must have an action that removes it.
///
/// It must also find the text as high as in the field without a tag, or as the smallest target if that is higher. More
/// would reach over the space that belongs to the tags above it.
void testTagInput({
  required Widget Function(Widget home) app,
  required Widget Function(
    List<String> tags,
    ValueChanged<List<String>> onChanged,
  )
  field,
  Size? least,
}) {
  for (final MapEntry(key: way, value: (platform, kind)) in _ways.entries) {
    testWidgets('$way removes a tag', (tester) async {
      tester.view
        ..physicalSize = const Size(320, 700)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      List<String>? left;
      await tester.pumpWidget(
        app(Center(child: field(_tags, (tags) => left = tags))),
      );
      await _rest(tester);

      // Whether a press at [spot] removes [tag], and only it.
      Future<bool> removes(String tag, Offset spot) async {
        // As it was before the last press: no focus, and no open list.
        left = null;
        FocusManager.instance.primaryFocus?.unfocus();
        await _rest(tester);
        await tester.tapAt(spot, kind: kind);
        await _rest(tester);
        return left != null &&
            !left!.contains(tag) &&
            left!.length == _tags.length - 1;
      }

      final places = {for (final tag in _tags) tag: tester.getRect(_text(tag))};
      final entry = tester.getRect(find.byType(EditableText).first);
      final need =
          (kind == PointerDeviceKind.touch ? least : null) ??
          RawTapTargets.of(tester.element(_text(_tags.first))).sizeOn();
      final short = <String>[];
      for (final MapEntry(key: tag, value: words) in places.entries) {
        final spot = await _firstWhere([
          for (var x = 4.0; x <= 48; x += 4) words.centerRight + Offset(x, 0),
          words.center,
        ], (spot) => removes(tag, spot));
        if (spot == null) {
          short.add('No press beside "$tag" removes it.');
          continue;
        }
        Future<double> reach(Offset step) =>
            _furthest((distance) => removes(tag, spot + step * distance));
        final size = Size(
          await reach(const Offset(-1, 0)) + await reach(const Offset(1, 0)),
          await reach(const Offset(0, -1)) + await reach(const Offset(0, 1)),
        );
        // What stands free above and below it: half the way to the next line.
        var above = need.height / 2, below = need.height / 2;
        for (final other in places.values) {
          final way = other.center.dy - words.center.dy;
          if (way < -4) above = math.min(above, -way / 2);
          if (way > 4) below = math.min(below, way / 2);
        }
        // The text's own line takes the space up to the tags.
        if (entry.top > words.center.dy) {
          below = math.min(below, words.height / 2);
        }
        final fits = Size(need.width, above + below);
        // Each side is found to half a pixel.
        if (size.width < fits.width - 1.5 || size.height < fits.height - 1.5) {
          short.add(
            'The button that removes "$tag" is ${_words(size)}, under '
            '${_words(fits)}.',
          );
        }
        for (final MapEntry(key: other, value: box) in places.entries) {
          if (other == tag) continue;
          final way = box.center.dy - words.center.dy;
          for (final near in [
            box.centerLeft,
            box.center,
            box.centerRight,
            if (way.abs() > 4 && spot.dx > box.left && spot.dx < box.right)
              Offset(spot.dx, words.center.dy + way / 2 + 2 * way.sign),
          ]) {
            if (await removes(tag, near)) {
              short.add('A press nearer to "$other" removes "$tag".');
            }
          }
        }
        if (await removes(tag, entry.center)) {
          short.add('A press on the text removes "$tag".');
        }
      }
      expect(short, isEmpty);
      await tester.pumpWidget(const SizedBox());
      await _rest(tester);
    }, variant: TargetPlatformVariant({platform}));
  }

  testWidgets('a screen reader finds the text no higher than without a tag', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(320, 700)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final semantics = tester.ensureSemantics();
    // The height of the text, and that of the smallest target.
    Future<(double, double)> heights(List<String> tags) async {
      await tester.pumpWidget(const SizedBox());
      await _rest(tester);
      await tester.pumpWidget(app(Center(child: field(tags, (_) {}))));
      await _rest(tester);
      final text = _nodes(tester).firstWhere(
        (node) => node.getSemanticsData().flagsCollection.isTextField,
        orElse: () => fail('A screen reader finds no text field.'),
      );
      final entry = tester.element(find.byType(EditableText).first);
      return (_placeOf(text).height, RawTapTargets.of(entry).sizeOn().height);
    }

    final (alone, least) = await heights(const []);
    final (under, _) = await heights(_tags);
    expect(
      under,
      lessThanOrEqualTo(math.max(alone, least) + 1),
      reason: 'It is $alone high without a tag',
    );
    await tester.pumpWidget(const SizedBox());
    await _rest(tester);
    semantics.dispose();
  }, variant: TargetPlatformVariant({for (final (at, _) in _ways.values) at}));

  testWidgets('a screen reader removes a tag by its name', (tester) async {
    final semantics = tester.ensureSemantics();
    for (final tag in _tags) {
      List<String>? left;
      await tester.pumpWidget(const SizedBox());
      await _rest(tester);
      await tester.pumpWidget(
        app(Center(child: field(_tags, (tags) => left = tags))),
      );
      await _rest(tester);
      final named = _nodes(tester)
          .where((node) => _saysTag(node.getSemanticsData().label, tag))
          .toList();
      expect(named, isNotEmpty, reason: 'Nothing says "$tag".');
      final button = named.where((node) {
        final data = node.getSemanticsData();
        return data.hasAction(SemanticsAction.tap);
      }).firstOrNull;
      if (button != null) {
        expect(
          button.getSemanticsData().label.trim().toLowerCase(),
          isNot(tag.toLowerCase()),
          reason: 'The button of "$tag" says only the tag, not what it does.',
        );
        button.owner!.performAction(button.id, SemanticsAction.tap);
      } else {
        final node = named.firstWhere(
          (node) => _actions(node).isNotEmpty,
          orElse: () => fail('A screen reader has no way to remove "$tag".'),
        );
        node.owner!.performAction(
          node.id,
          SemanticsAction.customAction,
          _actions(node).first,
        );
      }
      await _rest(tester);
      expect(left, [
        for (final other in _tags)
          if (other != tag) other,
      ], reason: 'The action of "$tag" does not remove it.');
    }
    await tester.pumpWidget(const SizedBox());
    await _rest(tester);
    semantics.dispose();
  });
}

const List<String> _tags = ['Work', 'Home', 'Travel'];

const Map<String, (TargetPlatform, PointerDeviceKind)> _ways = {
  'a finger': (TargetPlatform.android, PointerDeviceKind.touch),
  'a mouse': (TargetPlatform.macOS, PointerDeviceKind.mouse),
};

// Capitals or not: a design system can write its tags in capitals.
Finder _text(String tag) =>
    find.textContaining(RegExp('^$tag\$', caseSensitive: false)).first;

bool _saysTag(String label, String tag) =>
    RegExp('\\b$tag\\b', caseSensitive: false).hasMatch(label);

List<int> _actions(SemanticsNode node) =>
    node.getSemanticsData().customSemanticsActionIds ?? const [];

String _words(Size size) =>
    '${size.width.toStringAsFixed(1)} x ${size.height.toStringAsFixed(1)}';

Future<Offset?> _firstWhere(
  List<Offset> spots,
  Future<bool> Function(Offset spot) test,
) async {
  for (final spot in spots) {
    if (await test(spot)) return spot;
  }
  return null;
}

// How far [test] holds from 0 on, at most 48, to half a pixel.
Future<double> _furthest(Future<bool> Function(double distance) test) async {
  var near = 0.0, far = 48.0;
  while (far - near > .5) {
    final middle = (near + far) / 2;
    if (await test(middle)) {
      near = middle;
    } else {
      far = middle;
    }
  }
  return near;
}

// The nodes a screen reader finds.
List<SemanticsNode> _nodes(WidgetTester tester) {
  final nodes = <SemanticsNode>[];
  void visit(SemanticsNode node) {
    if (!node.isMergedIntoParent &&
        !node.getSemanticsData().flagsCollection.isHidden) {
      nodes.add(node);
    }
    node.visitChildren((child) {
      visit(child);
      return true;
    });
  }

  for (final view in tester.binding.renderViews) {
    final root = view.owner?.semanticsOwner?.rootSemanticsNode;
    if (root != null) visit(root);
  }
  return nodes;
}

// The place of a node in the window.
Rect _placeOf(SemanticsNode node) {
  var place = node.rect;
  for (SemanticsNode? at = node; at != null; at = at.parent) {
    if (at.transform case final to?) {
      place = MatrixUtils.transformRect(to, place);
    }
  }
  return place;
}

Future<void> _rest(WidgetTester tester) async {
  await tester.pump();
  for (var i = 0; i < 3; i++) {
    await tester.pump(const Duration(milliseconds: 400));
  }
}
