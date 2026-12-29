import 'package:ledger_ui/ledger_ui.dart';
import 'package:stint_core/stint_core.dart'
    show LookChoice, LookSettings, LookSwitch;

/// What the documentation lets a reader change in Ledger.
final siteSettings = LookSettings<LedgerThemeData>([
  LookChoice(
    id: 'paper',
    name: 'Paper',
    options: const {'plain': 'Plain', 'laid': 'Laid', 'quadrille': 'Squared'},
    read: _paper,
    set: (theme, value) => value == _paper(theme)
        ? theme
        : theme.copyWith(
            marks: theme.marks.copyWith(
              paper: theme.marks.paper.copyWith(
                grain: LedgerPaperGrain.values.byName(value),
              ),
            ),
          ),
  ),
  LookSwitch(
    id: 'margin',
    name: 'Margin line',
    read: (theme) => theme.marks.rules.margin,
    set: (theme, on) => theme.copyWith(
      marks: theme.marks.copyWith(
        rules: theme.marks.rules.copyWith(margin: on),
      ),
    ),
  ),
  LookChoice(
    id: 'leaders',
    name: 'Leaders',
    where: 'Between a name and its sum',
    options: const {'dots': 'Dots', 'rule': 'Line', 'none': 'None'},
    read: _leader,
    set: (theme, value) => value == _leader(theme)
        ? theme
        : theme.copyWith(marks: theme.marks.copyWith(leader: _leaders[value])),
  ),
]);

/// A feint paper's rules lie under the page's own, where no eye finds them.
String _paper(LedgerThemeData theme) => switch (theme.marks.paper.grain) {
  LedgerPaperGrain.feint => 'plain',
  final grain => grain.name,
};

/// Dashes this short are dots.
String _leader(LedgerThemeData theme) => switch (theme.marks.leader.style) {
  LedgerLeaderStyle.dashes => 'dots',
  final style => style.name,
};

const _leaders = {
  'dots': LedgerLeader.dots,
  'rule': LedgerLeader.rule,
  'none': LedgerLeader.none,
};
