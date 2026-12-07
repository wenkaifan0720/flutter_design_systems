// The names ledger_ui 4.1.0 says in plain words: ink is a colour or a text colour, a face a surface or a font family,
// an act an action, words a label or a text style, night dark mode. plain_names.dart calls them as before
// `dart fix --apply`, plain_names.dart.expect as after.
// ignore_for_file: avoid_print, unused_local_variable
import 'package:ledger_ui/ledger_parts.dart';

void theme(LedgerThemeData t, RawStyleOf style, Canvas canvas) {
  print([
    t.sealInk,
    t.hatchInk,
    LedgerThemeData.face,
    LedgerThemeData.serifFace,
    LedgerThemeData.monoFace,
  ]);
  final made = t.copyWith(
    sealInk: const Color(0xFF1F6B4A),
    hatchInk: const Color(0xFF8A8172),
  );
  final own = LedgerThemeData.from(
    paper: const Color(0xFFF7F3EA),
    ink: const Color(0xFF1C1A17),
    accent: const Color(0xFF1F6B4A),
    nightPaper: const Color(0xFF1C1A17),
    nightInk: const Color(0xFFF7F3EA),
    nightAccent: const Color(0xFF5FB58C),
  );
  print([
    LedgerChromeMetrics.sideAct,
    LedgerChromeMetrics.sideActText,
    LedgerChromeMetrics.sideActRingGap,
    LedgerChromeMetrics.sideActRing,
    LedgerChromeMetrics.toastAct,
    LedgerChromeMetrics.toastActPad,
    LedgerChromeMetrics.densityFloor,
    LedgerChromeMetrics.sealTurnInk,
  ]);
  print([
    LedgerTextField.wordsOf(t),
    style.wordsOver(t.rowTitle),
    style.words(t.rowTitle, t.sealInk),
    style.inked(t),
  ]);
  print([ledgerWordsOf(const Text('Save')), ledgerInk(t.sealInk, .5)]);
  ledgerInkedLine(
    canvas,
    const [Offset.zero, Offset(4, 4)],
    t.sealInk,
    t.sealInk,
  );
  final delegates = [ledgerWidgetsWords];
}

Future<void> sheet(BuildContext context) async {
  final sheet = LedgerActionSheet<int>(
    acts: const [LedgerSheetAct('Delete', value: 1)],
    onSelected: (v) {},
  );
  print(sheet.acts);
  await LedgerActionSheet.show<int>(
    context,
    title: 'Receipt',
    acts: const [LedgerSheetAct('Delete', value: 1)],
  );
}

void parts(LedgerThemeData t) {
  const stamp = LedgerStamp(ink: Color(0xFF1F6B4A));
  print(stamp.ink);
  final more = LedgerMoreLink(const Text('All'), onTap: () {});
  print(more.words);
  const delta = LedgerDelta(words: [Text('this month')]);
  print(delta.words);
  const media = LedgerMediaGround(child: SizedBox());
  const item = LedgerNavItem.act(SizedBox(), 'Move', actLabel: 'Move money');
  print(item.actLabel);
  const action = LedgerSheetAct('Delete', value: 1);
  const style = LedgerFaceStyle(
    ink: Color(0xFF1C1A17),
    ground: BoxDecoration(),
  );
  print([style.ink, style.ground]);
  const impression = LedgerImpression(
    ink: Color(0xFF1C1A17),
    depth: .12,
    wash: BorderRadius.zero,
  );
  print([impression.ink, impression.wash]);
  const states = <WidgetState>{};
  const face = LedgerShellFace(index: 0, states: states);
  const surface = LedgerStateFace(
    states: states,
    borderRadius: BorderRadius.zero,
    washes: false,
    child: SizedBox(),
  );
  print(surface.washes);
  final label = LedgerOptionWords(
    const Text('Weekly'),
    states: states,
    style: t.rowTitle,
  );
  final box = LedgerFace(
    style: style,
    builder: (context, s, child) => const SizedBox(),
  );
}
