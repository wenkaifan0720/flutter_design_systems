/// Every action of the app found by typing, in Ledger's hand, over ui_core's
/// [RawCommandPalette].
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../editing.dart';
import '../../parts/option_paper.dart';
import '../../theme.dart';
import '../kbd/kbd.dart';
import '../text-field/text_field.dart';
import '../../localizations.dart';

import '../../parts/end_glyph.dart';
import '../../style.dart';
import '../../parts/styled.dart';

/// One action a palette offers: ui_core's [RawCommand] (its label, what it
/// runs, its group, its shortcut's keys).
typedef LedgerCommand = RawCommand;

/// Every action of the app found by typing (New entry, Export October, Go to
/// Budgets): a field on its rule with the search glyph, and under it the
/// actions matching what is typed on the select's raised paper, gathered under
/// their groups' small capitals, each 48 a line with its shortcut's keys at
/// its end. Up and down walk the list, Enter runs the line, Escape closes
/// it; with nothing matching the paper says so, and a screen reader hears
/// how many match. Open it over a page with [LedgerCommandPalette.show], or
/// stand it on a page (a desk's side search).
///
/// ```dart
/// LedgerCommandPalette(commands: const [LedgerCommand(label: 'New entry', group: 'Entries', shortcut: 'N')])
/// ```
class LedgerCommandPalette extends StatelessWidget {
  /// A palette of [commands].
  const LedgerCommandPalette({
    required this.commands,
    this.onSelected,
    this.hintText,
    this.autofocus = false,
    this.style,
    super.key,
  });

  /// The actions it offers.
  final List<LedgerCommand> commands;

  /// Takes the chosen action; null runs its own.
  final ValueChanged<LedgerCommand>? onSelected;

  /// The field's text while it is empty.
  /// Null says `LedgerLocalizations.commandHint` ("Type an action or a place" in English).
  final String? hintText;

  /// {@macro ledger.autofocus}
  final bool autofocus;

  /// Its look, over `components.menu`: the search line's space, height, rule,
  /// text and glyph, the group heads' text, and (in [show]) the paper's.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth` and `shadows`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<LedgerCommand>('commands', commands))
      ..add(
        ObjectFlagProperty<ValueChanged<LedgerCommand>>.has(
          'onSelected',
          onSelected,
        ),
      )
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'));
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) => toDesign();

  /// The palette as ui_core's [RawCommandPalette], drawn in Ledger's hand
  /// (what [LedgerCommandPalette.show] opens).
  RawCommandPalette toDesign() => RawCommandPalette(
    commands: commands,
    onSelected: onSelected,
    autofocus: autofocus,
    maxHeight: _paper,
    fieldBuilder: (context, field) {
      final t = context.ledgerTheme;
      final so = LedgerStyleOf([style, t.components.menu], const {});
      final words = so.textStyleOver(LedgerTextField.textStyleOf(t));
      // The line's ground: a press beside the words (the glyph, the line's
      // height) writes in the field, so a tap reaches its whole box.
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTap: field.focusNode.requestFocus,
        child: Container(
          constraints: so.sized(
            BoxConstraints(
              minHeight: ledgerGrownHeight(
                context,
                LedgerTextField.heightOf(t),
              ),
            ),
          ),
          padding:
              so.padding(Directionality.of(context)) ??
              const EdgeInsets.symmetric(horizontal: LedgerSpacing.s16),
          decoration: BoxDecoration(
            border: Border(
              bottom: so.side ?? BorderSide(color: so.sideColor ?? t.headRule),
            ),
          ),
          child: Row(
            spacing: LedgerSpacing.s12,
            children: [
              ExcludeSemantics(
                child: LedgerRoleGlyph(
                  RawGlyph.search,
                  LucideIcons.search,
                  size: so.iconSize ?? _glyph,
                  color: t.textSecondary,
                ),
              ),
              Expanded(
                child: ValueListenableBuilder<TextEditingValue>(
                  valueListenable: field.controller,
                  builder: (context, value, child) => Stack(
                    alignment: AlignmentDirectional.centerStart,
                    children: [
                      if (value.text.isEmpty)
                        ExcludeSemantics(
                          child: Text(
                            (hintText ??
                                LedgerLocalizations.of(context).commandHint),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: words
                                .copyWith(fontWeight: FontWeight.w400)
                                .colored(t.textTertiary),
                          ),
                        ),
                      child!,
                    ],
                  ),
                  child: Semantics(
                    hint:
                        (hintText ??
                        LedgerLocalizations.of(context).commandHint),
                    child: RawTextField(
                      controller: field.controller,
                      focusNode: field.focusNode,
                      maxLines: 1,
                      // What Material's field laid under the look's words, the words winning.
                      style: _materialBody.merge(
                        words.colored(so.foregroundColor ?? t.textPrimary),
                      ),
                      cursorColor: so.foregroundColor ?? t.textPrimary,
                      cursorWidth: 1.5,
                      keyboardAppearance: t.brightness,
                      contextMenuBuilder: LedgerTextContextMenu.editable,
                      selectionControls: LedgerTextSelectionControls.of(
                        RawPlatformScope.of(context),
                      ),
                      magnifierConfiguration: LedgerTextMagnifier.configuration,
                      // Enter runs the lit act and the search keeps the
                      // focus: in onEditingComplete, never onSubmitted,
                      // whose submit restarts the text input of a field
                      // that keeps the focus (a browser's then takes no
                      // typing).
                      onEditingComplete: field.submit,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
    groupBuilder: (context, group) => Padding(
      padding: const EdgeInsets.fromLTRB(
        LedgerSpacing.s16,
        LedgerSpacing.s12,
        LedgerSpacing.s16,
        LedgerSpacing.s4,
      ),
      child: Semantics(
        header: true,
        child: Text(
          upperCaseFor(group, Localizations.maybeLocaleOf(context)),
          semanticsLabel: group,
          style:
              LedgerStyleOf([
                style,
                context.ledgerTheme.components.menu,
              ], const {}).textStyleOver(
                context.ledgerTheme.label.colored(
                  context.ledgerTheme.textTertiary,
                ),
              ),
        ),
      ),
    ),
    itemBuilder: (context, command, states) => Row(
      children: [
        Expanded(
          child: LedgerOptionRow(label: Text(command.label), states: states),
        ),
        if (command.shortcut case final keys?)
          Padding(
            padding: const EdgeInsetsDirectional.only(end: LedgerSpacing.s16),
            child: LedgerKbd(keys.split('+')),
          ),
      ],
    ),
    emptyBuilder: (context) => LedgerNoOption(
      Text(RawWidgetsLocalizations.of(context).noResultsLabel),
    ),
  );

  static const double _paper = 6 * 48 + 8;
  static const double _glyph = 18;

  /// Opens a [LedgerCommandPalette] of [commands] over the page on its raised
  /// paper, 560 wide at most; an action runs once the palette has closed.
  static Future<void> show(
    BuildContext context, {
    required List<LedgerCommand> commands,
    String? hint,
    LedgerStyle? style,
  }) {
    // The theme round the button that opens it, as the look's dialogs take.
    final theme = LedgerTheme.of(context);
    final dark = LedgerTheme.darkOf(context);
    return showRawCommandPalette(
      context: context,
      palette: (run) => LedgerCommandPalette(
        commands: commands,
        hintText: hint,
        autofocus: true,
        onSelected: run,
        style: style,
      ).toDesign(),
      surfaceBuilder: (context, palette) => LedgerTheme(
        data: theme,
        darkData: dark,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: LedgerSpacing.s16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: _paletteMeasure),
            child: Builder(
              builder: (context) =>
                  ledgerOptionPaper(context, palette, style: style),
            ),
          ),
        ),
      ),
    );
  }
}

/// The opened palette's widest.
const double _paletteMeasure = 560;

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
