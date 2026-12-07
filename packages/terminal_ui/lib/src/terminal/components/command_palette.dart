/// The command palette, as a fuzzy finder draws one: `>` and what is typed,
/// a count of what matches, then the commands that match, the letters that
/// matched lit and the highlighted one under the cursor.
library;

import 'package:flutter/foundation.dart';
// One line, so a tool that copies this file into an app and reads its
// imports a line at a time keeps it whole.
// dart format off
// dart format on
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../primitives/box.dart';
import '../primitives/control.dart';
import '../primitives/style_slots.dart';

import '../style.dart';
import '../theme.dart';
import '../localizations.dart';
import 'key_hint.dart';
import 'editing.dart';
import 'pane.dart';

/// Where [query] matched [text], as [rawMatchScore] ranks it: the
/// prefix, the word or the run of letters it found, or each letter in
/// order. Ranges are start inclusive, end exclusive; empty when nothing
/// matched.
///
/// ```dart
/// termMatchRanges('deploy to staging', 'dts'); // [(0, 1), (7, 8), (10, 11)]
/// ```
List<(int, int)> termMatchRanges(String text, String query) {
  final t = text.toLowerCase();
  final q = query.trim().toLowerCase();
  if (q.isEmpty) return const [];
  final at = t.indexOf(q);
  if (at >= 0) return [(at, at + q.length)];
  final ranges = <(int, int)>[];
  var i = 0;
  for (var j = 0; j < t.length && i < q.length; j++) {
    if (t.codeUnitAt(j) != q.codeUnitAt(i)) continue;
    i++;
    if (ranges.isNotEmpty && ranges.last.$2 == j) {
      ranges.last = (ranges.last.$1, j + 1);
    } else {
      ranges.add((j, j + 1));
    }
  }
  return i == q.length ? ranges : const [];
}

/// A command palette standing on a page: `>` and a field, then [commands]
/// ranked as the query is typed, grouped under their [RawCommand.group],
/// each with its matched letters lit and its [RawCommand.shortcut] at
/// the end. Up and Down move the highlight (the pointer moves it too),
/// Return runs it. Open one over the screen with [showTermCommandPalette].
///
/// ```dart
/// TermCommandPalette(
///   commands: [
///     RawCommand(label: 'deploy to staging', group: 'deploy', onPressed: deploy),
///     RawCommand(label: 'open the runs', group: 'go', shortcut: 'M-2', onPressed: openRuns),
///   ],
/// )
/// ```
///
/// The behaviour (ranking, keys, focus, what a screen reader hears) is
/// ui_core's `RawCommandPalette`.
class TermCommandPalette extends StatefulWidget {
  /// A palette of [commands].
  const TermCommandPalette({
    super.key,
    required this.commands,
    this.onSelected,
    this.hintText,
    this.emptyText,
    this.title,
    this.maxLines = 10,
    this.controller,
    this.focusNode,
    this.autofocus = false,
    this.raised = false,
    this.style,
  }) : assert(maxLines > 0);

  /// Overrides for the rows, over the theme's [TermComponentThemes.menu]:
  /// `fill` (the cursor on the highlighted row) and `foreground` (the text). The
  /// frame is a [TermPane]'s, styled by [TermComponentThemes.pane].
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `alignment`, `textStyle`, `mouseCursor` and `shadows`.
  final TermStyle? style;

  /// The commands, in the order they list with no query.
  final List<RawCommand> commands;

  /// Takes a chosen command; null runs its own [RawCommand.onPressed].
  final ValueChanged<RawCommand>? onSelected;

  /// The dim text while nothing is typed.
  ///
  /// Null: the reader's text for it ([TermLocalizations.commandHint]),
  /// Arabic or German in an app in either; a string is shown as given.
  final String? hintText;

  /// What it says when nothing matches.
  ///
  /// Null: the reader's text for it ([TermLocalizations.noCommandLabel]),
  /// Arabic or German in an app in either; a string is shown as given.
  final String? emptyText;

  /// Cut into the frame's top line.
  ///
  /// Null: the reader's text for it ([TermLocalizations.commandsLabel]),
  /// Arabic or German in an app in either; a string is shown as given.
  final String? title;

  /// The most lines of results before they scroll.
  final int maxLines;

  /// The query's text: the caller's to dispose; null: the palette's own.
  final TextEditingController? controller;

  /// The field's focus: the caller's to dispose; null: the palette's own.
  final FocusNode? focusNode;

  /// Whether the field takes focus once built: true over a screen, false
  /// standing on a page.
  final bool autofocus;

  /// Whether it stands over the screen: filled and shaded, as
  /// [showTermCommandPalette] shows it.
  final bool raised;

  @override
  State<TermCommandPalette> createState() => _TermCommandPaletteState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('commands', commands.length))
      ..add(StringProperty('title', title))
      ..add(IntProperty('maxLines', maxLines, defaultValue: 10))
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(FlagProperty('raised', value: raised, ifTrue: 'raised'));
  }
}

class _TermCommandPaletteState extends State<TermCommandPalette> {
  TextEditingController? _own;
  TextEditingController get _text =>
      widget.controller ?? (_own ??= TextEditingController());

  @override
  void initState() {
    super.initState();
    _text.addListener(_typed);
  }

  @override
  void didUpdateWidget(TermCommandPalette oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      (oldWidget.controller ?? _own)?.removeListener(_typed);
      _text.addListener(_typed);
    }
  }

  @override
  void dispose() {
    _text.removeListener(_typed);
    _own?.dispose();
    super.dispose();
  }

  void _typed() => setState(() {});

  int get _matching {
    final q = _text.text;
    if (q.trim().isEmpty) return widget.commands.length;
    var n = 0;
    for (final c in widget.commands) {
      if ([c.label, ...c.keywords].any((w) => rawMatchScore(w, q) != null)) {
        n++;
      }
    }
    return n;
  }

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    final grid = context.termGrid;
    final cw = grid.cellWidth;
    final lh = grid.lineHeight;
    final floor = RawTapTargets.of(context).sizeOn();
    final row = grid.ceil(Size(0, floor.height)).height;
    final layered = TermStyle.layered([widget.style, theme.components.menu]);
    final rest = RawStyleOf([layered], const {});

    final palette = TermPane(
      title: Text(widget.title ?? TermLocalizations.of(context).commandsLabel),
      trailing: Text('$_matching/${widget.commands.length}'),
      footer: termKeysShown(context)
          ? Text(TermLocalizations.of(context).paletteKeysHint)
          : null,
      focused: true,
      raised: widget.raised,
      padding: EdgeInsets.zero,
      // An app's outline, line and shadows for the palette; its rows take
      // the rest.
      style: termSurfaceOf(layered),
      child: RawCommandPalette(
        mouseCursor: termStateCursor([
          widget.style,
          TermTheme.of(context).components.menu,
        ]),
        commands: widget.commands,
        onSelected: widget.onSelected,
        controller: _text,
        focusNode: widget.focusNode,
        autofocus: widget.autofocus,
        maxHeight: lh * widget.maxLines,
        fieldBuilder: (context, field) => _Field(
          field: field,
          hintText:
              widget.hintText ?? TermLocalizations.of(context).commandHint,
        ),
        groupBuilder: (context, group) => SizedBox(
          height: lh,
          child: Padding(
            padding: EdgeInsetsDirectional.only(start: cw * 2, end: cw),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                group,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.dimStyle.merge(rest.textStyle),
              ),
            ),
          ),
        ),
        emptyBuilder: (context) => SizedBox(
          height: lh * 2,
          child: Padding(
            padding: EdgeInsetsDirectional.only(start: cw * 2, end: cw),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                '${widget.emptyText ?? TermLocalizations.of(context).noCommandLabel}: "${_text.text.trim()}"',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.dimStyle.merge(rest.textStyle),
              ),
            ),
          ),
        ),
        layoutBuilder: (context, field, results) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(height: lh * 0.5),
            field,
            SizedBox(
              height: lh,
              child: CustomPaint(
                painter: TermRulePainter(
                  box: theme.box,
                  grid: grid,
                  glyphStyle: theme.textStyle,
                  color: theme.rule,
                  stroke: termStrokeWidth(theme, grid),
                ),
              ),
            ),
            Flexible(child: results),
            SizedBox(height: lh * 0.5),
          ],
        ),
        itemBuilder: (context, command, states) => _Item(
          command: command,
          query: _text.text,
          height: row,
          lit: states.contains(WidgetState.focused),
          enabled: command.enabled,
          own: RawStyleOf([widget.style, theme.components.menu], states),
        ),
      ),
    );
    return termSized(rest, palette);
  }
}

class _Field extends StatelessWidget {
  const _Field({required this.field, required this.hintText});

  final RawComboboxField field;
  final String hintText;

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    final grid = context.termGrid;
    final cw = grid.cellWidth;
    final lh = grid.lineHeight;
    final floor = RawTapTargets.of(context).sizeOn();
    final tall = grid.ceil(Size(0, floor.height)).height;
    final pad = (tall - lh) / 2;
    // The field is the whole line, margins and prompt included, so a tap
    // anywhere a screen reader outlines reaches it; the `> ` is drawn over
    // its start and lets taps through.
    return SizedBox(
      height: tall,
      child: Stack(
        children: [
          Positioned.fill(
            child: RawTextField(
              controller: field.controller,
              focusNode: field.focusNode,
              // Return runs the lit command, the palette keeping the
              // focus while none matches: no onSubmitted, whose restarted
              // input would take no more typing in a browser.
              onEditingComplete: field.submit,
              autocorrect: false,
              enableSuggestions: false,
              textInputAction: TextInputAction.go,
              // What Material's field laid under Terminal's words, the words
              // winning (see TermTextField).
              style: _materialBody.merge(theme.textStyle),
              cursorColor: theme.cursorColor,
              cursorWidth: cw,
              cursorHeight: grid.fontSize * 1.25,
              cursorRadius: Radius.zero,
              keyboardAppearance: theme.brightness,
              hintText: hintText,
              contextMenuBuilder: TermTextContextMenu.editable,
              selectionControls: TermTextSelectionControls.of(
                defaultTargetPlatform,
              ),
              magnifierConfiguration: TermTextMagnifier.configuration,
              builder: (context, details) => Padding(
                padding: EdgeInsetsDirectional.fromSTEB(cw * 3, pad, cw, pad),
                child: RawTextFieldHint(
                  field: details,
                  hint: Text(
                    hintText,
                    style: _materialBody
                        .merge(theme.textStyle)
                        .merge(theme.dimStyle),
                  ),
                ),
              ),
            ),
          ),
          PositionedDirectional(
            start: cw,
            top: 0,
            bottom: 0,
            child: IgnorePointer(
              child: ExcludeSemantics(
                child: Align(
                  widthFactor: 1,
                  child: Text(
                    '> ',
                    style: theme.boldStyle.copyWith(color: theme.accent),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Item extends StatelessWidget {
  const _Item({
    required this.command,
    required this.query,
    required this.height,
    required this.lit,
    required this.enabled,
    required this.own,
  });

  final RawStyleOf own;
  final RawCommand command;
  final String query;
  final double height;
  final bool lit;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    final grid = context.termGrid;
    final cw = grid.cellWidth;
    final ink = !enabled
        ? theme.rule
        : lit
        ? theme.onAccent
        : own.foregroundColor ?? theme.foreground;
    final words = theme.textStyle.merge(own.textStyle).copyWith(color: ink);
    // A matched letter: the accent, bold; on the inverse row, bold and
    // underlined in the row's own ink, so it reads on either ground.
    final hit = lit
        ? words.copyWith(
            fontWeight: FontWeight.w700,
            decoration: TextDecoration.underline,
            decorationColor: ink,
          )
        : words.copyWith(fontWeight: FontWeight.w700, color: theme.accent);
    final label = command.label;
    final spans = <TextSpan>[];
    var at = 0;
    for (final (start, end)
        in enabled ? termMatchRanges(label, query) : const <(int, int)>[]) {
      if (start > at) spans.add(TextSpan(text: label.substring(at, start)));
      spans.add(TextSpan(text: label.substring(start, end), style: hit));
      at = end;
    }
    if (at < label.length) spans.add(TextSpan(text: label.substring(at)));

    final shortcut = command.shortcut;
    // A command too long for its row wraps onto whole lines under itself,
    // so two commands that start alike (`deploy atlas-api to staging`, `…
    // to production`) never read the same; the mark and the key keep to
    // its first line.
    final pad = (height - grid.lineHeight) / 2;
    // The highlighted command is the cursor: the row in the accent, a pair
    // of brackets cut out of its end cells. In a framed palette, inside the
    // frame's corners less the inset.
    final nest = termNestOf(context, null);
    final row = CustomPaint(
      painter: TermCursorPainter(
        shape: theme.cursor.shape,
        brackets: theme.brackets.cell,
        glyphStyle: theme.textStyle,
        grid: grid,
        amount: lit ? 1 : 0,
        color: own.backgroundColor ?? theme.cursorColor,
        knockout: theme.onAccent,
        stroke: termStrokeWidth(theme, grid),
      ),
      child: ConstrainedBox(
        // A row a finger's floor tall, or the app's size.
        constraints: BoxConstraints(
          minHeight: termControlSize(own, Size(0, height)).height,
        ),
        child: Padding(
          padding:
              own.padding(Directionality.of(context)) ??
              EdgeInsetsDirectional.fromSTEB(cw, pad, cw, pad),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: cw,
                child: ExcludeSemantics(
                  child: Text(
                    lit ? context.termGlyphs.chevronEnd : ' ',
                    style: words,
                  ),
                ),
              ),
              SizedBox(width: cw),
              Expanded(
                child: Text.rich(
                  TextSpan(style: words, children: spans),
                  semanticsLabel: label,
                ),
              ),
              if (shortcut != null && termKeysShown(context)) ...[
                SizedBox(width: cw),
                TermKey(
                  shortcut,
                  style: TermStyle(
                    foregroundColor: WidgetStatePropertyAll(
                      lit ? theme.onAccent : theme.dim,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
    return nest == null
        ? row
        : ClipPath(
            clipper: ShapeBorderClipper(
              shape: termNested(nest.outline!, nest.inset),
              textDirection: Directionality.of(context),
            ),
            child: row,
          );
  }
}

/// Opens a [TermCommandPalette] of [commands] over the screen, the screen
/// behind dimmed, at most [cols] cells wide, a quarter of the way down. It
/// comes up in place in a very short fade; a chosen command runs once the
/// palette has closed and focus is back where it was. Escape or a tap
/// outside closes it. Pair it with `RawCommandShortcut` for `^K`.
///
/// ```dart
/// RawCommandShortcut(
///   onOpen: () => showTermCommandPalette(context: context, commands: commands),
///   child: app,
/// )
/// ```
Future<void> showTermCommandPalette({
  required BuildContext context,
  required List<RawCommand> commands,
  String? title,
  String? hintText,
  String? emptyText,
  String? initialQuery,
  int cols = 64,
}) async {
  final theme = TermTheme.of(context);
  final grid = context.termGrid;
  final navigator = Navigator.of(context, rootNavigator: true);
  final themes = InheritedTheme.capture(from: context, to: navigator.context);
  final still = rawReduceMotionOf(context);
  final chosen = await navigator.push<RawCommand>(
    RawDialogRoute<RawCommand>(
      barrierDismissible: true,
      barrierLabel: RawWidgetsLocalizations.of(context)
          .commandPaletteBarrierLabel,
      barrierColor: theme.background.withValues(alpha: 0.72),
      transitionDuration: still
          ? Duration.zero
          : context.termTheme.motion.screen,
      transitionBuilder: (context, animation, _, child) => FadeTransition(
        opacity: animation.drive(CurveTween(curve: Curves.easeOut)),
        child: child,
      ),
      pageBuilder: (routeContext, _, _) => themes.wrap(
        SafeArea(
          child: Align(
            alignment: const Alignment(0, -0.5),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: grid.cellWidth),
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: grid.cols(cols)),
                child: Semantics(
                  scopesRoute: true,
                  namesRoute: true,
                  explicitChildNodes: true,
                  label: title ?? TermLocalizations.of(context).commandsLabel,
                  child: _RoutePalette(
                    commands: commands,
                    onSelected: (command) =>
                        Navigator.of(routeContext).pop(command),
                    title: title,
                    hintText: hintText,
                    emptyText: emptyText,
                    initialQuery: initialQuery,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  chosen?.onPressed?.call();
}

// The palette over the screen, owning its query's controller.
class _RoutePalette extends StatefulWidget {
  const _RoutePalette({
    required this.commands,
    required this.onSelected,
    required this.title,
    required this.hintText,
    required this.emptyText,
    required this.initialQuery,
  });

  final List<RawCommand> commands;
  final ValueChanged<RawCommand> onSelected;
  final String? title;
  final String? hintText;
  final String? emptyText;
  final String? initialQuery;

  @override
  State<_RoutePalette> createState() => _RoutePaletteState();
}

class _RoutePaletteState extends State<_RoutePalette> {
  // The caret after the words it opens with, as a prompt has it: typing
  // goes on from them rather than replacing them.
  late final _query = TextEditingController.fromValue(
    TextEditingValue(
      text: widget.initialQuery ?? '',
      selection: TextSelection.collapsed(
        offset: widget.initialQuery?.length ?? 0,
      ),
    ),
  );

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => TermCommandPalette(
    commands: widget.commands,
    onSelected: widget.onSelected,
    title: widget.title,
    hintText: widget.hintText,
    emptyText: widget.emptyText,
    controller: _query,
    autofocus: true,
    raised: true,
  );
}

// What Material's text field laid under a style it was given (its theme's
// body text): every value the given style sets wins over it.
const TextStyle _materialBody = TextStyle(
  inherit: false,
  fontSize: 16,
  fontWeight: FontWeight.w400,
  letterSpacing: .5,
  height: 1.5,
  textBaseline: TextBaseline.alphabetic,
  leadingDistribution: TextLeadingDistribution.even,
  decoration: TextDecoration.none,
);
