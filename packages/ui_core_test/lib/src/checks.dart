/// Checks of what is wrong in any design, so they hold for any Flutter UI:
/// behaviour and accessibility (a checkable control's role, how a radio group
/// answers the keyboard, a field's semantics and the nodes it keeps as its text
/// changes, a label on the middle of its visible box, tap targets, cursors, a
/// text field's name, a tooltip on its control's node, a list opening below
/// while below holds it) and breakage (text clipped or words broken mid-word, a
/// shadow cut off by a clip, content overflowing its box), with contrast
/// measured on request and any check run over named variants ([DesignSweep]).
///
/// Test support, nothing an app runs. Each check reports what it finds as a
/// [DesignReport], and says in its doc whether it reads layout boxes and
/// semantics or, where only they show it, the drawn pixels. A design system's
/// own grid and taste (its rows, keylines, widths and spacing) are not checked
/// here: every design is different.
library;

import 'dart:async' show FutureOr;
import 'dart:convert' show jsonDecode;
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'dart:ui' show CheckedState, SemanticsInputType, Tristate;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart'
    show PointerAddedEvent, PointerDeviceKind, PointerRemovedEvent;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart'
    show
        Description,
        Finder,
        Matcher,
        TestFailure,
        WidgetTester,
        collectAllElementsFrom,
        find;

import 'package:ui_core/ui_core.dart';

import 'internal/drawn_pixels.dart';
import 'internal/label_line.dart';

part 'checks/checkable_check.dart';
part 'checks/contrast_check.dart';
part 'checks/cursor_check.dart';
part 'checks/dialog_actions_check.dart';
part 'checks/drag_cursor_check.dart';
part 'checks/face_inset_check.dart';
part 'checks/field_nodes_check.dart';
part 'checks/field_semantics_check.dart';
part 'checks/field_words_check.dart';
part 'checks/font_manifest.dart';
part 'checks/list_side_check.dart';
part 'checks/node_check.dart';
part 'checks/overflow_check.dart';
part 'checks/overlay_check.dart';
part 'checks/page_dots_check.dart';
part 'checks/radio_group_check.dart';
part 'checks/shadow_clip_check.dart';
part 'checks/shared/reading.dart';
part 'checks/shared/shape.dart';
part 'checks/sweep.dart';
part 'checks/tap_target_check.dart';
part 'checks/tester.dart';
part 'checks/text_field_name_check.dart';
part 'checks/tone_check.dart';
part 'checks/tooltip_node_check.dart';

// Each check's former `look`, a word for a design system that a screen or a
// part checked on its own does not fit.
const String _renamedToLabel =
    'Use label. This was renamed in ui_core_test 2.2.0.';

/// Puts [child] where a page of the app would have it: under the design
/// system's theme and, for a design system built on Material, a `Material`.
/// (1.x's `DesignAlignmentTheme`.)
typedef DesignThemeWrap = Widget Function(BuildContext context, Widget child);

/// What a check found: one line per problem, and the advisories a check
/// reports without failing (a rule still learning its cases, or a reading
/// such as [DesignContrastCheck]'s ratios). Every check returns one, and
/// [DesignSweep] joins one per variant. (1.x's `DesignAlignmentReport`.)
@immutable
class DesignReport {
  /// A report on [label] listing [problems], and [advisories] beside them.
  const DesignReport(this.label, this.problems, {this.advisories = const []});

  /// What the check that made it calls what it checked: the design system,
  /// the screen or the part.
  final String label;

  /// [label]'s former name.
  @Deprecated(_renamedToLabel)
  String get look => label;

  /// One line per problem, each naming the size, the theme, the platform
  /// and the control.
  final List<String> problems;

  /// One line per advisory: reported for a person to look at, never failing
  /// [verify].
  final List<String> advisories;

  /// Whether the check found no problem.
  bool get isClean => problems.isEmpty;

  /// [isClean]'s former name.
  @Deprecated('Use isClean. This was renamed in ui_core_test 2.2.0.')
  bool get isAligned => isClean;

  /// Throws a [DesignCheckError] listing the problems, if there are any.
  /// [advisories] never throw.
  void verify() {
    if (problems.isNotEmpty) throw DesignCheckError(label, problems);
  }
}

/// A check's problems, as [DesignReport.verify] throws them: a test
/// failure, as a failed `expect` is, so a test runner reports it as one.
/// (1.x's `DesignAlignmentError`.)
class DesignCheckError extends Error implements TestFailure {
  /// An error listing [problems] found in [label].
  DesignCheckError(this.label, this.problems);

  /// What the check that found them calls what it checked.
  final String label;

  /// [label]'s former name.
  @Deprecated(_renamedToLabel)
  String get look => label;

  /// One line per problem.
  final List<String> problems;

  @override
  String get message =>
      '${_heading(label, problems.length)}\n${problems.join('\n')}';

  @override
  String toString() => message;
}

/// Whether the text and the icon each control on a screen shows sit on the
/// middle of its visible box, up and down, as they are drawn, and a chosen
/// control's fill fills its cell.
///
/// It needs no list of controls. Every control on the screen (a button, a link,
/// a toggle, a field, or anything with a tap action) that draws a visible box
/// and holds one line of text, an icon, or both on one line is checked, so a
/// control no list names (a split button, a gallery page's own) is checked too.
/// The visible box is the largest box inside the control that paints, not its
/// tap box or a shadow outside it. Left out: a control without a visible box (a
/// text button), one whose text runs to a second line or that holds two lines
/// (a title and a subtitle), one holding a text entry (its text is typed, not
/// placed), a label inside a smaller visible box of its own within the control
/// (a badge), and a label more than a quarter of its box's height from its
/// middle, which is placed there, not centred (a tappable card's title).
///
/// A label is read by its capitals, never the bounds of its drawn pixels, so
/// its descenders ("Spending", "Light") do not count: its baseline where the
/// engine draws it, and their height from the [RawCapCenter] around it, else
/// read from its capitals flat on the cap height (B, E, H; not V or Y, whose
/// middles meet their arms below it), else the height its style shows on the
/// screen (every line in one family, weight, slant and size takes the one
/// height, read from its first line with a flat-topped capital, else a round
/// one, else any), else the usual cap height (0.7 of its font size). A line of
/// figures alone (a day, a count) is read by its figures likewise, which need
/// not stand at the capitals' height. An icon is read by its drawn pixels, and
/// so is a painted mark that starts the row of a control's text (what a custom
/// paint holding no text draws before it: a way back's triangle), which is
/// never placed, however far off: `a button "Back": its painted mark, before
/// its words, is 6 px above the middle of its face as drawn`. Each middle is
/// set against the visible box's (a box drawn as a rule along one side, a list
/// row's foot, lays its content out inside the rule: its middle is that of the
/// band inside it), but for a label beside a text entry of more than one line
/// (a note field, a composer that grows), which stands on the entry's first
/// line: it is set against the capitals of that line, read as a label's are.
/// Text over or under a picture on the visible box (an icon tile's name under
/// its image or painted glyph) is placed there, not centred, and is not read.
/// The engine draws a line's baseline on a whole pixel, which moves it up to
/// half a pixel from where it was laid out; the check holds what was laid out
/// to [tolerance] and names both: `a button "Share": the label "Share" is 0.5
/// px above the middle of its face as laid out, 1 px above as drawn`. A line
/// holding a widget (a shortcut's key) is read from its capitals' pixels, top
/// and bottom, and held as drawn, the engine's rounding allowed.
///
/// A chosen control's background fills the cell a person sees, not a marker
/// behind its label. A control chosen (selected, toggled on or checked) among
/// controls of its kind beside or over it, none of which shows a visible box of
/// its own unchosen (a toggle group's cells in a trough, a drawer's
/// destinations), has for its cell the slot the layout holding them gives it (a
/// drawer's row, however tight its pressable). Its fill is the colour its label
/// stands on (its own, or drawn over it from beside it in the slot), where that
/// differs from what is round the cell, read out to where the colour ends (a
/// gradient or a sheen followed, text and icons gone round). It may stand short
/// of the cell's width or height by a quarter of the cell's height (a thumb's
/// inset in its track), and a mark as wide as it is tall (a calendar day's
/// round mark) is the cell the eye sees: `a switch "Bold": its chosen fill is
/// 61 by 20 px in its cell of 110 by 44; the chosen ground fills the cell, to
/// 11 px short`. Chips and cards, whose unchosen visible boxes are their cells,
/// and a tab's line or a navigation bar's mark beside its label, which no fill
/// holds, are not read.
///
/// Before the check, a test loads every font family the design system ships
/// (each family in the package's FontManifest.json: a family left out is drawn
/// in the test's own font, whose missing glyph stands on the baseline) and lets
/// the screen's images decode, then draws the frame they land in (a check that
/// meets a screen repainted since its last frame says so and stops):
///
/// ```dart
/// await tester.runAsync(() => Future.wait([
///   for (final e in find.byType(Image).evaluate())
///     precacheImage((e.widget as Image).image, e),
/// ]));
/// await tester.pump();
/// ```
///
/// (A `DecorationImage`'s image is decoded the same way.) Only what is painted
/// is read: an [IndexedStack]'s other children, an [Offstage]'s while off
/// stage, a fully transparent [Opacity]'s, a [Transform]'s scaled to nothing, a
/// [Visibility]'s kept state and a list's rows laid out past what it shows (its
/// cache extent, a wheel's hidden items) are laid out but not on screen, and
/// the rest of the screen is read without them. A control whose text is drawn
/// in the test's own font (its letters solid boxes of the text's one colour; a
/// gradient under real text is not that) fails the whole check once, with that
/// reason, instead of with an offset for each.
///
/// A test pumps a screen (a gallery page, an app screen), then:
///
/// ```dart
/// final report = await const DesignLabelCheck(label: 'Mine').check(
///   tester.element(find.byType(SettingsScreen)),
///   runAsync: tester.runAsync,
/// );
/// report.verify();
/// ```
///
/// Run it under every density the design system ships (standard and compact): a
/// control can be centred under one and not the other. A split button whose
/// trailing half keeps a 40 px minimum while compact density takes the leading
/// half's content to 32 sits that label 4 px above the middle of its visible
/// box, and only under compact. [checkDensities] pumps the screen under each
/// and names the density with each problem:
///
/// ```dart
/// final report = await const DesignLabelCheck(label: 'Mine').checkDensities(
///   densities: densities,
///   screen: (context) => const SettingsScreen(),
///   pump: tester.pumpWidget,
///   runAsync: tester.runAsync,
/// );
/// report.verify();
/// ```
///
/// It reads layout boxes, and the drawn pixels where only they show it (the
/// painted edge of a visible box, the pixels of a label and an icon), so it
/// takes the tester's `runAsync`.
@immutable
class DesignLabelCheck implements DesignCheck {
  /// A check whose messages name [label].
  const DesignLabelCheck({
    String? label,
    @Deprecated(_renamedToLabel) String? look,
    this.tolerance = 0.75,
    this.drawnTolerance,
    this.pixelRatio = 3,
    this.faces = const {},
  }) : label = label ?? look ?? '';

  /// The widget types that draw a box their pixels may not show: a box the
  /// colour of the background drawn only by its shadows, a pane of glass, a
  /// picture with marks on it. The check takes each one's bounds as a visible
  /// box whatever it paints, as it takes a `RawKeylineFace` until ui_core
  /// 4.0.0 removes that marker. Empty by default: visible boxes are found by
  /// what they paint.
  final Set<Type> faces;

  /// What the check's messages call what it checks: the design system, the
  /// screen or the part.
  final String label;

  /// [label]'s former name.
  @Deprecated(_renamedToLabel)
  String get look => label;

  @override
  Future<DesignReport> checkOn(WidgetTester tester, {Finder? at}) =>
      check(_testedContext(tester, at), runAsync: tester.runAsync);

  /// How far, in logical pixels, a label's or an icon's drawn pixels may sit
  /// from the middle of its visible box as laid out (the engine's whole-pixel
  /// baseline aside).
  final double tolerance;

  /// How far, in device pixels at [pixelRatio], a one-line label's capitals may
  /// be drawn from the middle of its visible box; null (the default): not held.
  ///
  /// The capitals are read as the engine draws them: their baseline where the
  /// engine puts it (rounded to a whole logical pixel below the line's top,
  /// then to the nearest device pixel), their height the `capHeightFactor` of
  /// the [RawCapCenter] around the label or, outside one, read from the pixels
  /// of its capitals flat on the cap height (B, E, H and the like: a round one
  /// overshoots it, a V's or a Y's middle meets its arms below it). Where both
  /// are known and differ by more than twice this plus a device pixel (an
  /// engine that hints snaps the capitals' top to the pixel grid), the factor
  /// is named as wrong. A label is then held by its capitals instead of its
  /// drawn pixels, so its descenders do not count; one with neither (no cap
  /// center, no flat-topped capital) is held by its drawn pixels, as without
  /// this. An icon beside it is held against its capitals: its box's middle,
  /// moved by its own baseline's roundings, to this plus half a device pixel,
  /// as each goes to a whole device pixel on its own.
  ///
  /// A design system turns it on once its controls wrap their labels in
  /// [RawCapCenter], which draws them within half a device pixel: 0.5.
  final double? drawnTolerance;

  /// The scale the screen is drawn at to read its pixels.
  final double pixelRatio;

  /// Checks every control under [context] (on screen, under a repaint
  /// boundary as every route is). A test passes its tester's `runAsync`
  /// (reading pixels takes real time); null reads them directly.
  Future<DesignReport> check(
    BuildContext context, {
    Future<T?> Function<T>(Future<T> Function() work)? runAsync,
  }) async {
    final root = context.findRenderObject();
    if (root == null) return DesignReport(label, const []);
    final marked = _markedFaces(context, faces);
    final (:held, :marks, :entries) = _controlsIn(root);
    final pixels = <RenderRepaintBoundary, DrawnPixels>{};
    final found = <String>[];
    final fallback = <String>[];
    for (final MapEntry(key: control, value: texts) in held.entries) {
      if (entries.contains(control)) continue;
      final chosen = _LabelReader._chosen(control);
      if (texts.isEmpty && !chosen) continue;
      final boundary = _drawnIn(control);
      if (boundary == null) continue;
      final drawn = pixels[boundary] ??= await DrawnPixels.read(
        boundary,
        pixelRatio,
        runAsync,
      );
      final reader = _LabelReader(this, boundary, drawn, marked);
      if (chosen) found.addAll(reader.chosenFill(control));
      if (texts.isNotEmpty) {
        found.addAll(reader.problems(control, texts, marks[control]!));
      }
      fallback.addAll(reader.fallback);
    }
    if (fallback.isNotEmpty) {
      return DesignReport(label, [_testFontProblem(fallback)]);
    }
    return DesignReport(label, found);
  }

  /// Puts [screen] on screen under each of [densities] and checks it as
  /// [check] does, each problem led by the density's name:
  /// `compact · a button "Share": the label "Share" is 4 px above …`.
  ///
  /// [densities] holds the design system's theme as an app's page gets it under
  /// each density the design system ships, by name ("standard", "compact"). A
  /// test passes its tester's `pumpWidget` as [pump] and `runAsync` as
  /// [runAsync] (reading pixels takes real time).
  Future<DesignReport> checkDensities({
    required Map<String, DesignThemeWrap> densities,
    required WidgetBuilder screen,
    required Future<void> Function(Widget widget) pump,
    required Future<T?> Function<T>(Future<T> Function() work) runAsync,
  }) async {
    final found = <String>[if (densities.isEmpty) 'no density to check under'];
    for (final MapEntry(key: name, value: theme) in densities.entries) {
      final key = GlobalKey();
      await pump(
        KeyedSubtree(
          key: ValueKey(name),
          child: _Page(
            theme: theme,
            child: RepaintBoundary(
              key: key,
              child: Builder(builder: screen),
            ),
          ),
        ),
      );
      final report = await check(key.currentContext!, runAsync: runAsync);
      found.addAll([for (final problem in report.problems) '$name · $problem']);
    }
    return DesignReport(label, found);
  }
}

// Each control under [root] that is shown, with the words and icons it holds
// itself (not those of a control inside it); its painted marks (what a
// custom paint holding no words draws in it: a way back's triangle, a
// chevron drawn, not set); and the controls holding a text entry.
({
  Map<RenderBox, List<RenderBox>> held,
  Map<RenderBox, List<RenderBox>> marks,
  Set<RenderBox> entries,
})
_controlsIn(RenderObject root) {
  final held = <RenderBox, List<RenderBox>>{};
  final marks = <RenderBox, List<RenderBox>>{};
  final entries = <RenderBox>{};
  void visit(RenderObject node, RenderBox? owner) {
    if (node is RenderOffstage && node.offstage) return;
    if (node is RenderOpacity && node.opacity == 0) return;
    if (node is RenderAnimatedOpacity && node.opacity.value == 0) return;
    if (_scaledAway(node)) return;
    var mine = owner;
    if (node is RenderBox && node.hasSize && _isControl(node)) {
      mine = node;
      held[node] = [];
      marks[node] = [];
    }
    if (mine != null && node is RenderEditable) entries.add(mine);
    if (mine != null && node is RenderParagraph && node.hasSize) {
      final text = node.text.toPlainText(includeSemanticsLabels: false);
      if (text.trim().isNotEmpty && !node.size.isEmpty) held[mine]!.add(node);
    }
    if (mine != null &&
        node is RenderCustomPaint &&
        (node.painter != null || node.foregroundPainter != null) &&
        node.hasSize &&
        !node.size.isEmpty &&
        _shownIn(node).isEmpty) {
      marks[mine]!.add(node);
    }
    _visitShown(node, (child) => visit(child, mine));
  }

  visit(root, null);
  return (held: held, marks: marks, entries: entries);
}

/// Whether every word on a screen stands whole on one line: none broken
/// across two.
///
/// A paragraph that wraps breaks its lines between words. A word wider than
/// the box it is given is broken where the box ends, "Groce" over "ries",
/// which a reader takes for two words: a tile squeezed into a measure, a
/// phone preview given the width beside a side bar. Each word (a run of
/// letters and figures between spaces, hyphens, dashes and slashes, where a
/// line may break) is read by its glyphs' boxes, and one drawn on two lines
/// is named: `the words "Spending this month": "Spending" is broken across
/// two lines as "Spendin" and "g" (it needs 71 px, its box is 64)`. A text
/// held to one line breaks none ([DesignClipCheck] reads one cut short), and
/// only what is painted is read.
///
/// A test pumps a screen (a gallery page, an app screen) at each width it
/// runs at, then:
///
/// ```dart
/// const DesignWordBreakCheck(label: 'Mine')
///     .check(tester.element(find.byType(SettingsScreen)))
///     .verify();
/// ```
///
/// It reads each paragraph's laid-out lines, and no pixels.
@immutable
class DesignWordBreakCheck implements DesignCheck {
  /// A check whose messages name [label].
  const DesignWordBreakCheck({
    String? label,
    @Deprecated(_renamedToLabel) String? look,
  }) : label = label ?? look ?? '';

  /// What the check's messages call what it checks: the design system, the
  /// screen or the part.
  final String label;

  /// [label]'s former name.
  @Deprecated(_renamedToLabel)
  String get look => label;

  @override
  Future<DesignReport> checkOn(WidgetTester tester, {Finder? at}) async =>
      check(_testedContext(tester, at));

  /// Checks every paragraph under [context] that is laid out and painted.
  DesignReport check(BuildContext context) {
    final root = context.findRenderObject();
    if (root == null) return DesignReport(label, const []);
    final found = <String>[];
    void visit(RenderObject node) {
      if (node is RenderParagraph && node.hasSize && !node.size.isEmpty) {
        found.addAll(_brokenIn(node));
      }
      _visitShown(node, visit);
    }

    visit(root);
    return DesignReport(label, found);
  }

  // Each word [p] draws on more than one line.
  static List<String> _brokenIn(RenderParagraph p) {
    if (p.maxLines == 1) return const [];
    final text = p.text.toPlainText(includeSemanticsLabels: false);
    if (text.trim().isEmpty || isIconGlyph(text)) return const [];
    // The top of the line the character at [i] is drawn on; null when it
    // draws nothing (past the last line shown).
    double? lineOf(int i) => p
        .getBoxesForSelection(TextSelection(baseOffset: i, extentOffset: i + 1))
        .firstOrNull
        ?.top;
    final found = <String>[];
    for (final word in RegExp(r'[^\s\-‐‑–—/]+').allMatches(text)) {
      // A widget inline is no word.
      if (word[0]!.contains('￼')) continue;
      final boxes = p.getBoxesForSelection(
        TextSelection(baseOffset: word.start, extentOffset: word.end),
      );
      if (boxes.length < 2) continue;
      final first = boxes.first;
      final height = boxes.map((b) => b.bottom - b.top).reduce(math.min);
      if (!boxes.any((b) => (b.top - first.top).abs() > height / 2)) continue;
      final top = lineOf(word.start);
      var at = word.end;
      for (var i = word.start + 1; i < word.end; i++) {
        final line = lineOf(i);
        if (line != null && top != null && (line - top).abs() > height / 2) {
          at = i;
          break;
        }
      }
      final needs = boxes.fold(0.0, (w, b) => w + b.right - b.left);
      final whole = text.replaceAll('\n', ' ').trim();
      found.add(
        'the words "${whole.length > 40 ? '${whole.substring(0, 39)}…' : whole}": '
        '"${word[0]}" is broken across two lines as '
        '"${text.substring(word.start, at)}" and '
        '"${text.substring(at, word.end)}" (it needs ${_px(needs)} px, its '
        'box is ${_px(p.size.width)})',
      );
    }
    return found;
  }
}

/// Whether everything on a screen shows whole: no control and no line of text
/// cut by a clip.
///
/// A box that clips what it holds (a card's rounded clip, a popover's frame, a
/// `ClipRect`, a stack that clips what overflows it, the screen's edge) cuts
/// whatever stands partly past it: a month whose Saturday is cut in a 320 px
/// room, a label whose last letters fall past its button's edge. Each control
/// is read by what it shows (its visible box, else its text and icons) against
/// the clips round it, each line of text by its glyphs against the clips round
/// it and its own: one partly past a clip, by more than [tolerance], is named,
/// `a button "Sat" is cut at its right by 22 px: 26 of its 48 px across show`.
/// A line ends where its last glyph does, not its letter spacing: a glyph's
/// letter spacing follows it on its right, in either direction, and nothing
/// is drawn there. What stands wholly past a clip is hidden, not cut (a
/// closed disclosure's rows). A clip that scrolls (a list, a carousel, a strip
/// scrolled sideways) shows the rest when scrolled, and what it holds is read
/// only against the clips inside it. Text that runs past its last line with
/// no ellipsis is cut short: an ellipsis says it was shortened, and is not
/// read.
///
/// A test pumps a screen (a gallery page, an app screen) at each width it
/// runs at, then:
///
/// ```dart
/// const DesignClipCheck(label: 'Mine')
///     .check(tester.element(find.byType(SettingsScreen)))
///     .verify();
/// ```
///
/// It reads layout boxes and the clips over them, and no pixels.
@immutable
class DesignClipCheck implements DesignCheck {
  /// A check whose messages name [label].
  const DesignClipCheck({
    String? label,
    @Deprecated(_renamedToLabel) String? look,
    this.tolerance = 0.5,
    this.faces = const {},
  }) : label = label ?? look ?? '';

  /// The widget types that draw a box their pixels may not show: a box the
  /// colour of the background drawn only by its shadows, a pane of glass, a
  /// picture with marks on it. The check takes each one's bounds as a visible
  /// box whatever it paints, as it takes a `RawKeylineFace` until ui_core
  /// 4.0.0 removes that marker. Empty by default: visible boxes are found by
  /// what they paint.
  final Set<Type> faces;

  /// What the check's messages call what it checks: the design system, the
  /// screen or the part.
  final String label;

  /// [label]'s former name.
  @Deprecated(_renamedToLabel)
  String get look => label;

  @override
  Future<DesignReport> checkOn(WidgetTester tester, {Finder? at}) async =>
      check(_testedContext(tester, at));

  /// How far, in logical pixels, what shows may stand past a clip.
  final double tolerance;

  /// Checks every control and every line of text under [context] that is laid
  /// out and painted.
  DesignReport check(BuildContext context) {
    final root = context.findRenderObject();
    if (root == null) return DesignReport(label, const []);
    final reader = _DrawnReader(null, null, _markedFaces(context, faces));
    return DesignReport(label, _cutsUnder(root, reader));
  }

  // Every control and line of words under [root] cut by a clip round it.
  List<String> _cutsUnder(RenderObject root, _DrawnReader reader) {
    final found = <String>[];
    final cut = <RenderBox>{};
    void visit(RenderObject node, RenderBox? control) {
      var mine = control;
      // A control inside one already named is cut with it.
      if (node is RenderBox &&
          node.hasSize &&
          _isControl(node) &&
          (control == null || !cut.contains(control))) {
        mine = node;
        if (_cutAt(reader._shownBy(node), _clipRound(node)) case final sides?) {
          cut.add(node);
          found.add('${_nameOf(node)} is cut $sides');
        }
      }
      if (node is RenderParagraph &&
          node.hasSize &&
          !node.size.isEmpty &&
          (mine == null || !cut.contains(mine))) {
        found.addAll(_textCut(node));
      }
      _visitShown(node, (child) => visit(child, mine));
    }

    visit(root, null);
    return found;
  }

  // Where [shown] stands past [clip], "at its right by 22 px: 26 of its 48
  // px across show" ([its] the possessive); null when it shows whole or not
  // at all. [high] is how far it may stand past the clip's top or bottom.
  String? _cutAt(Rect shown, Rect? clip, {String its = 'its', double? high}) {
    if (clip == null || shown.isEmpty) return null;
    final seen = shown.intersect(clip);
    if (seen.width <= 0 || seen.height <= 0) return null;
    final sides = [
      for (final (side, by, past) in [
        ('left', clip.left - shown.left, tolerance),
        ('top', clip.top - shown.top, high ?? tolerance),
        ('right', shown.right - clip.right, tolerance),
        ('bottom', shown.bottom - clip.bottom, high ?? tolerance),
      ])
        if (by > past) '$side by ${_px(by)} px',
    ];
    if (sides.isEmpty) return null;
    final across = seen.width < shown.width - tolerance;
    final (part, whole, way) = across
        ? (seen.width, shown.width, 'across')
        : (seen.height, shown.height, 'high');
    return 'at $its ${sides.join(' and $its ')}: ${_px(part)} of $its '
        '${_px(whole)} px $way show';
  }

  // A paragraph's words cut by a clip round it, by its own clip (a text
  // that overflows a box it clips to), or short of their end.
  List<String> _textCut(RenderParagraph p) {
    final text = p.text.toPlainText(includeSemanticsLabels: false);
    if (text.trim().isEmpty) return const [];
    final icon = isIconGlyph(text);
    final short = text.replaceAll('\n', ' ').trim();
    final (words, are, its) = icon
        ? ('an icon', 'is', 'its')
        : (
            'the words "${short.length > 24 ? '${short.substring(0, 23)}…' : short}"',
            'are',
            'their',
          );
    final ellipsis = p.overflow == TextOverflow.ellipsis;
    if (p.didExceedMaxLines && !ellipsis && !icon) {
      return ['$words run past their last line and are cut short there'];
    }
    // The words' boxes, each run between spaces: a line keeps the space it
    // broke at, and a right-to-left paragraph sets that space past its start
    // edge (left-to-right words wrapping in it), where nothing is drawn.
    final spaced = _letterSpaced(p.text);
    final boxes = [
      for (final run in RegExp(r'\S+').allMatches(text))
        for (final box in p.getBoxesForSelection(
          TextSelection(baseOffset: run.start, extentOffset: run.end),
        ))
          spaced ? _unspaced(p, text, box, run) : box,
    ];
    if (boxes.isEmpty) return const [];
    final lines = MatrixUtils.transformRect(
      p.getTransformTo(null),
      boxes.map((b) => b.toRect()).reduce((a, b) => a.expandToInclude(b)),
    );
    var clip = _clipRound(p);
    if (!ellipsis && p.overflow != TextOverflow.visible) {
      final own = _global(p);
      clip = clip == null ? own : clip.intersect(own);
    }
    // A line's box stands past its glyphs by its leading: a clip that takes
    // a quarter of a line or less off its top or bottom cuts no ink.
    final line = boxes.map((b) => b.bottom - b.top).reduce(math.min);
    final sides = _cutAt(
      lines,
      clip,
      its: its,
      high: math.max(tolerance, line / 4),
    );
    return sides == null ? const [] : ['$words $are cut $sides'];
  }

  // Whether any span of [text] spaces its letters apart.
  static bool _letterSpaced(InlineSpan text) {
    var spaced = false;
    text.visitChildren((span) {
      spaced = (span.style?.letterSpacing ?? 0) > 0;
      return !spaced;
    });
    return spaced;
  }

  // [box], the box of the words [run] of [text] in [p], without the letter
  // spacing of the glyph at its right end. A glyph's letter spacing follows it
  // on its right, in either direction, and nothing is drawn there; and the
  // engine may set a line half its letter spacing to the right in its
  // paragraph (a left-to-right paragraph does), so a spaced line's last box
  // can end that half past the paragraph. The glyph that ends a box is its
  // word's last (left to right) or first (right to left).
  static TextBox _unspaced(
    RenderParagraph p,
    String text,
    TextBox box,
    Match run,
  ) {
    bool low(int at) => (text.codeUnitAt(at) & 0xFC00) == 0xDC00;
    bool high(int at) => (text.codeUnitAt(at) & 0xFC00) == 0xD800;
    final last = run.end - 1 > run.start && low(run.end - 1)
        ? run.end - 2
        : run.end - 1;
    for (final at in {last, run.start}) {
      final end = at + 1 < run.end && high(at) ? at + 2 : at + 1;
      final ends = p
          .getBoxesForSelection(
            TextSelection(baseOffset: at, extentOffset: end),
          )
          .any(
            (g) =>
                (g.right - box.right).abs() < 0.01 &&
                g.top < box.bottom &&
                g.bottom > box.top,
          );
      if (!ends) continue;
      final spacing = _letterSpacingAt(p.text, at) ?? 0;
      if (spacing <= 0) return box;
      return TextBox.fromLTRBD(
        box.left,
        box.top,
        math.max(box.left, box.right - spacing),
        box.bottom,
        box.direction,
      );
    }
    return box;
  }

  // The letter spacing of the character at [offset] in [text]: its span's,
  // else the one it inherits from the spans round it.
  static double? _letterSpacingAt(InlineSpan text, int offset) {
    var at = 0;
    var found = false;
    double? spacing;
    void visit(InlineSpan span, double? round) {
      final style = span.style;
      final own = style == null
          ? round
          : style.letterSpacing ?? (style.inherit ? round : null);
      if (span is TextSpan) {
        final words = span.text;
        if (words != null) {
          if (offset < at + words.length) {
            (found, spacing) = (true, own);
            return;
          }
          at += words.length;
        }
        for (final child in span.children ?? const <InlineSpan>[]) {
          visit(child, own);
          if (found) return;
        }
      } else {
        // A placeholder (a widget in the text) holds one character.
        if (offset < at + 1) {
          found = true;
          return;
        }
        at += 1;
      }
    }

    visit(text, null);
    return spacing;
  }

  // The clips round [node] up to the first that scrolls: what a viewport
  // holds is read only against the clips inside it.
  static Rect? _clipRound(RenderObject node) =>
      _clipOf(node, throughScrolls: false);
}

// Reads one control's labels against its face.
class _LabelReader extends _DrawnReader {
  _LabelReader(this.check, super.boundary, super.pixels, super.marked);

  final DesignLabelCheck check;

  // Each control whose text is drawn in the test's fallback font, by name.
  final fallback = <String>[];

  List<String> problems(
    RenderBox control,
    List<RenderBox> texts, [
    List<RenderBox> marks = const [],
  ]) {
    final face = _face(control);
    if (face == null) return const [];
    final faceRect = face.rect;
    final shown = [
      for (final t in texts)
        if (_onFace(t, faceRect) && !_inBadge(t, control, face.box, faceRect))
          _TextBox(t, icon: isIconGlyph(_plain(t))),
    ];
    if (shown.isEmpty || shown.any((t) => !t.oneLine)) return const [];
    // One line: the texts share a row.
    final boxes = [for (final t in shown) _global(t.box)];
    final top = boxes.map((b) => b.top).reduce(math.max);
    final bottom = boxes.map((b) => b.bottom).reduce(math.min);
    if (bottom <= top) return const [];
    final p = pixels!;
    final faceColour = _faceGround(
      faceRect,
      boxes.reduce((a, b) => a.expandToInclude(b)),
    );
    final name = _nameOf(control);
    // Drawn in the test font, no offset means anything.
    for (final t in shown) {
      if (t.box case final RenderParagraph paragraph
          when _testFontBox(paragraph, faceColour)) {
        fallback.add(name);
        return const [];
      }
    }
    // What the label is held to, in the image's pixels, as drawn and as
    // laid out: its face's middle, or, beside a text entry of more than one
    // line (a note field), the capitals of the entry's first line, which a
    // label beside it stands on.
    var middleDrawn = _toBoundary(_band(face)).center.dy * p.ratio;
    var middleLaid = middleDrawn;
    var against = 'the middle of its face';
    final entry = _growingEntryBeside(
      control,
      boxes.reduce((a, b) => a.expandToInclude(b)),
    );
    if (entry != null) {
      final first = _capitals(entry, faceColour);
      if (first == null) return const [];
      middleDrawn = first.drawn;
      middleLaid = first.laid ?? first.drawn;
      against = 'the capitals of the first line of the text entry beside it';
    }
    final found = <String>[];
    final drawnTolerance = check.drawnTolerance;
    final measured = <_TextBox>{};
    ({_TextBox text, double middle})? caps;
    for (final t in shown) {
      if (t.icon || t.box is! RenderParagraph) continue;
      // Words over or under a picture (an icon tile's name) are placed.
      if (_byPicture(control, _global(t.box))) continue;
      final c = _capitals(t.box as RenderParagraph, faceColour);
      if (c == null) continue;
      measured.add(t);
      caps ??= (text: t, middle: c.drawn);
      final words = '"${_short(_plain(t.box))}"';
      final drawn = c.drawn - middleDrawn;
      // A label told its face's height: its box centred on the face, its
      // line drawn at that box's top. Held however far its capitals stand
      // from the middle, and named with the fix.
      final told =
          t.told &&
          (_toBoundary(_global(t.box)).center.dy * p.ratio - middleLaid)
                  .abs() <=
              (check.tolerance + 0.5) * p.ratio;
      final hint = told
          ? '; its words are laid out in a box '
                '${_px(t.box.size.height)} px high and drawn at its top: let '
                'that box hug their line (a RawControlBox centres it)'
          : '';
      // Far from the middle, it is placed, not centred (a card's title).
      if (!told && drawn.abs() / p.ratio > faceRect.height / 4) continue;
      if (drawnTolerance != null) {
        final (read, given) = (c.read, c.given);
        // A cap height that moves the middle more than the tolerance, beyond
        // the pixel a hinting engine may snap the capitals' top by.
        if (read != null &&
            given != null &&
            (read - given).abs() > 2 * drawnTolerance + 1) {
          found.add(
            '$name: the capitals of $words are drawn '
            '${read.toStringAsFixed(1)} device px high; its RawCapCenter\'s '
            'capHeightFactor gives ${given.toStringAsFixed(1)}',
          );
        }
        if (drawn.abs() > drawnTolerance) {
          found.add(
            '$name: the capitals of $words are drawn ${_devicePx(drawn)} '
            '$against$hint',
          );
        }
        continue;
      }
      final d = drawn / p.ratio;
      final laid = c.laid;
      if (laid == null) {
        // A widget inline: how much of the offset is the engine's rounding
        // (up to half a logical and half a device pixel) is not known.
        if (d.abs() <= check.tolerance + 0.5 + 0.5 / p.ratio) continue;
        found.add(
          '$name: the label $words is ${_px(d, signed: true)} $against as '
          'drawn, more than the engine\'s rounding of a line holding a '
          'widget',
        );
        continue;
      }
      final laidOut = (laid - middleLaid) / p.ratio;
      if (laidOut.abs() <= check.tolerance) continue;
      found.add(
        '$name: the label $words is ${_against(laidOut, against)} as laid '
        'out, '
        '${_zero(d) ? 'on it' : _px(d, signed: true)} as drawn$hint',
      );
    }
    if (drawnTolerance != null && caps != null) {
      for (final t in shown) {
        if (!t.icon || t.box is! RenderParagraph) continue;
        final m = _glyphMiddle(t.box as RenderParagraph);
        if (m == null) continue;
        final off = m - caps.middle;
        if (off.abs() <= drawnTolerance + 0.5) continue;
        found.add(
          '$name: its icon is drawn ${_devicePx(off)} the capitals of '
          '"${_short(_plain(caps.text.box))}"',
        );
      }
    }
    // Icons, and words whose capitals cannot be read, by their ink.
    final toGlobal = boundary!.getTransformTo(null);
    final middle = MatrixUtils.transformPoint(
      toGlobal,
      Offset(0, middleLaid / p.ratio),
    ).dy;
    for (final t in shown) {
      if (measured.contains(t)) continue;
      if (!t.icon && _byPicture(control, _global(t.box))) continue;
      final box = t.box;
      double y(double local) => box.localToGlobal(Offset(0, local)).dy;
      final baseline = t.baseline;
      final rounding = baseline == null
          ? 0.0
          : y((baseline + 0.5).floorToDouble()) - y(baseline);
      final rect = _global(box).shift(Offset(0, rounding));
      final rows = p.inkRows(_toBoundary(rect), over: faceColour);
      if (rows == null) continue;
      final ink = MatrixUtils.transformRect(
        toGlobal,
        Rect.fromLTRB(0, rows.top, 1, rows.bottom),
      );
      final drawn = ink.center.dy - middle;
      final laidOut = drawn - rounding;
      // Far from the middle, it is placed, not centred (a card's title).
      if (laidOut.abs() <= check.tolerance ||
          laidOut.abs() > faceRect.height / 4) {
        continue;
      }
      final what = t.icon ? 'its icon' : 'the label "${_short(_plain(box))}"';
      found.add(
        '$name: $what is ${_against(laidOut, against)} as laid out, '
        '${_zero(drawn) ? 'on it' : _px(drawn, signed: true)} as drawn',
      );
    }
    found.addAll(
      _leadingMarks(
        control,
        face,
        marks,
        shown,
        faceColour,
        middle,
        caps,
        against,
      ),
    );
    return found;
  }

  // A painted mark that starts the row of [control]'s words (a way back's
  // triangle before "Back"), held as an icon there is: its ink's middle on
  // the words' capitals within the drawn tolerance and half a device pixel,
  // else on [middle] (global, as laid out) within the tolerance. However
  // far off, it starts their row and is never placed. A mark as large as
  // half the face is the face, not a mark on it.
  List<String> _leadingMarks(
    RenderBox control,
    ({Rect rect, RenderBox box, bool read}) face,
    List<RenderBox> marks,
    List<_TextBox> shown,
    int faceColour,
    double middle,
    ({_TextBox text, double middle})? caps,
    String against,
  ) {
    final words = [
      for (final t in shown)
        if (!t.icon && t.box is RenderParagraph) t.box as RenderParagraph,
    ];
    if (marks.isEmpty || words.isEmpty) return const [];
    final p = pixels!;
    final rtl = words.first.textDirection == TextDirection.rtl;
    final line = words.map(_global).reduce((a, b) => a.expandToInclude(b));
    final half = face.rect.width * face.rect.height / 2;
    final name = _nameOf(control);
    final found = <String>[];
    for (final mark in marks) {
      if (identical(mark, face.box)) continue;
      final r = _global(mark);
      if (r.width * r.height >= half) continue;
      final leads = rtl
          ? r.left >= line.right - 0.5
          : r.right <= line.left + 0.5;
      if (!leads || !face.rect.inflate(0.5).overlaps(r)) continue;
      final rows = p.inkRows(_toBoundary(r), over: faceColour);
      if (rows == null) continue;
      final drawnTolerance = check.drawnTolerance;
      if (drawnTolerance != null && caps != null) {
        final off = (rows.top + rows.bottom) / 2 * p.ratio - caps.middle;
        if (off.abs() <= drawnTolerance + 0.5) continue;
        found.add(
          '$name: its painted mark, before its words, is drawn '
          '${_devicePx(off)} the capitals of "${_short(_plain(caps.text.box))}"',
        );
        continue;
      }
      final ink = MatrixUtils.transformRect(
        boundary!.getTransformTo(null),
        Rect.fromLTRB(0, rows.top, 1, rows.bottom),
      );
      final off = ink.center.dy - middle;
      if (off.abs() <= check.tolerance) continue;
      found.add(
        '$name: its painted mark, before its words, is '
        '${_px(off, signed: true)} $against as drawn',
      );
    }
    return found;
  }

  // A chosen control's fill behind its words, held to its cell. Among
  // controls of its kind beside or over it none of which, unchosen, shows a
  // face of its own (a toggle group's cells in a trough, a drawer's
  // destinations), the cell a person sees is its slot: the box the layout
  // holding them gives it (a drawer's row, however tight its pressable).
  // The fill is the colour its words stand on (its own, or drawn over it
  // from beside it in the slot) where it differs from what is round the slot,
  // read out to where that colour ends; it may stand short of the slot's
  // width or height by a quarter of its height at most.
  List<String> chosenFill(RenderBox control) {
    if (!_chosen(control)) return const [];
    String kindOf(RenderBox c) => _nameOf(c).split(' "').first;
    final kind = kindOf(control);
    List<RenderBox>? others;
    RenderBox? slot;
    RenderObject below = control;
    for (RenderObject? up = control.parent; up != null; up = up.parent) {
      if (identical(up, boundary)) return const [];
      final under = _controlsUnder(up);
      if (under.length >= 2) {
        others = [
          for (final c in under)
            if (!identical(c, control) && kindOf(c) == kind && !_chosen(c)) c,
        ];
        slot = below is RenderBox && below.hasSize ? below : control;
        break;
      }
      below = up;
    }
    if (others == null || others.isEmpty || slot == null) return const [];
    if (others.any((c) => _face(c) != null)) return const [];
    final words = <Rect>[];
    void visit(RenderObject n) {
      if (!identical(n, control) && _isControl(n)) return;
      if (n is RenderParagraph &&
          n.hasSize &&
          !isIconGlyph(_plain(n)) &&
          _plain(n).trim().isNotEmpty &&
          isOneLine(n)) {
        words.add(_global(n));
      }
      _visitShown(n, visit);
    }

    visit(slot);
    if (words.isEmpty) return const [];
    final p = pixels!;
    final cell = _toBoundary(
      _semanticsOf(control).tab
          ? MatrixUtils.transformRect(
              slot.getTransformTo(null),
              // ignore: deprecated_member_use, the name ui_core 2.x and 3.0 know.
              RenderTapTargetPadding.faceRectOf(slot),
            )
          : _global(slot),
    );
    final on = _toBoundary(words.reduce((a, b) => a.expandToInclude(b)));
    // What the words stand on: the commonest colour in their own box (a
    // marker may be no taller than their line).
    final fill = p.groundIn(on);
    if (DrawnPixels.alike(fill, p.groundAround(cell, 2), by: 16)) {
      return const [];
    }
    final reach = p.fillRound(on, cell, colour: fill);
    if (reach == null) return const [];
    final round = reach.inflate(1);
    if (!round.contains(on.topLeft) || !round.contains(on.bottomRight)) {
      return const [];
    }
    // A mark as wide as it is tall (a calendar day's round mark) is the
    // cell the eye sees in a grid of figures.
    if ((reach.width - reach.height).abs() <= 2) return const [];
    final slack = cell.height / 4;
    if (cell.width - reach.width <= slack &&
        cell.height - reach.height <= slack) {
      return const [];
    }
    return [
      '${_nameOf(control)}: its chosen fill is ${_px(reach.width)} by '
          '${_px(reach.height)} px in its cell of ${_px(cell.width)} by '
          '${_px(cell.height)}; the chosen ground fills the cell, to '
          '${_px(slack)} px short',
    ];
  }

  // Whether [control] says it is chosen: selected, toggled on or checked,
  // on it or a box under it short of another control.
  static bool _chosen(RenderBox control) {
    var chosen = false;
    void visit(RenderObject n) {
      if (chosen) return;
      if (!identical(n, control) && _isControl(n)) return;
      if (n case RenderSemanticsAnnotations(:final properties)
          when properties.selected == true ||
              properties.toggled == true ||
              properties.checked == true) {
        chosen = true;
        return;
      }
      n.visitChildren(visit);
    }

    visit(control);
    return chosen;
  }

  static String _devicePx(double v) {
    final s = v.abs().toStringAsFixed(1);
    return '$s device px ${v > 0 ? 'below' : 'above'}';
  }

  static bool _zero(double v) => _px(v).replaceFirst('-', '') == '0';

  // What the eye centres a label in on [face] (global): its box, less a
  // rule drawn along one side only (a list row's foot), which a box
  // decoration lays its child out inside of and is not part of the band.
  Rect _band(({Rect rect, RenderBox box, bool read}) face) {
    final box = face.box;
    if (face.read || box is! RenderDecoratedBox || !box.hasSize) {
      return face.rect;
    }
    final d = box.decoration;
    if (d is! BoxDecoration || box.position != DecorationPosition.background) {
      return face.rect;
    }
    final edges = d.padding.resolve(TextDirection.ltr);
    if ((edges.top - edges.bottom).abs() < 0.01 || box.size.height <= 0) {
      return face.rect;
    }
    final r = face.rect;
    final s = r.height / box.size.height;
    return Rect.fromLTRB(
      r.left,
      r.top + edges.top * s,
      r.right,
      r.bottom - edges.bottom * s,
    );
  }

  static String _against(double v, String what) =>
      _zero(v) ? 'on $what' : '${_px(v, signed: true)} $what';

  // The text entry of more than one line under [control] beside [label]
  // (global): level with it, to one side. Null without one.
  RenderEditable? _growingEntryBeside(RenderBox control, Rect label) {
    RenderEditable? found;
    void visit(RenderObject n) {
      if (found != null) return;
      if (n is RenderEditable && n.hasSize && n.maxLines != 1) {
        final r = _global(n);
        if (r.top < label.bottom &&
            r.bottom > label.top &&
            (r.left >= label.right || r.right <= label.left)) {
          found = n;
          return;
        }
      }
      _visitShown(n, visit);
    }

    _visitShown(control, visit);
    return found;
  }

  static String _plain(RenderBox b) => b is RenderParagraph
      ? b.text.toPlainText(includeSemanticsLabels: false).trim()
      : '';

  static String _short(String s) =>
      s.length > 24 ? '${s.substring(0, 23)}…' : s;

  // Whether [t]'s middle is on the face.
  bool _onFace(RenderBox t, Rect face) => face.contains(_global(t).center);
}
