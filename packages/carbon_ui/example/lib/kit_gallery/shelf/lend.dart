/// Shelf's page lending a book: who has it, the day it comes back (written
/// as the app's locale writes a day), and a reminder before then.
library;

import 'package:ui_core/ui_core.dart';
import 'package:carbon_ui/carbon_ui.dart';

import 'data.dart';
import 'messages.dart';
import 'shelf.dart';
import 'shelf_state.dart';

/// The page lending book [bookId].
class ShelfLendPage extends StatefulWidget {
  /// The page for book [bookId].
  const ShelfLendPage({super.key, required this.bookId});

  /// The book being lent.
  final String bookId;

  @override
  State<ShelfLendPage> createState() => _ShelfLendPageState();
}

class _ShelfLendPageState extends State<ShelfLendPage> {
  final _who = TextEditingController();
  DateTime? _due = DateTime(2026, 12, 12);
  bool _remind = true;
  bool _tried = false;
  bool _named = false;

  ShelfLocalizations get _words => ShelfLocalizations.of(context);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // The borrower the page opens with, in the app's language.
    if (!_named) {
      _named = true;
      _who.text = _words.borrower;
    }
  }

  @override
  void dispose() {
    _who.dispose();
    super.dispose();
  }

  String? get _whoError =>
      _tried && _who.text.trim().isEmpty ? _words.borrowerMissing : null;

  void _lend() {
    setState(() => _tried = true);
    if (_whoError != null || _due == null) return;
    final day = RawWidgetsLocalizations.of(context).formatMediumDate(_due!);
    final lent = _words.lentUntil(_who.text.trim(), day);
    final frame = ShelfFrame.of(context);
    Navigator.of(context).maybePop();
    showCarbonToast(frame.context, lent);
  }

  @override
  Widget build(BuildContext context) {
    final book = ShelfLibrary.of(context).find(widget.bookId);
    final theme = CarbonTheme.of(context);
    const gap = SizedBox(height: CarbonSpacing.spacing06);
    final l10n = _words;
    return ShelfPage(
      title: l10n.lendABook,
      maxWidth: 560,
      footer: Wrap(
        alignment: WrapAlignment.end,
        spacing: CarbonSpacing.spacing04,
        runSpacing: CarbonSpacing.spacing03,
        children: [
          CarbonButton(
            onPressed: () => Navigator.of(context).maybePop(),
            child: Text(l10n.cancel),
          ),
          CarbonButton.primary(onPressed: _lend, child: Text(l10n.lendIt)),
        ],
      ),
      children: [
        if (book != null) ...[
          Text(book.title, style: theme.textTheme.heading03),
          const SizedBox(height: CarbonSpacing.spacing02),
          Text(
            book.author,
            style: theme.textTheme.helperText01.copyWith(
              color: theme.colors.textSecondary,
            ),
          ),
          gap,
        ],
        CarbonTextField(
          labelText: l10n.lentTo,
          controller: _who,
          errorText: _whoError,
          hintText: l10n.borrowerHint,
          textCapitalization: TextCapitalization.words,
          onChanged: (_) => setState(() {}),
        ),
        gap,
        CarbonDatePicker(
          labelText: l10n.dueBack,
          value: _due,
          firstDate: shelfToday,
          lastDate: DateTime(2027, 12, 31),
          currentDate: shelfToday,
          helperText: l10n.dueBackNote,
          onChanged: (day) => setState(() => _due = day),
        ),
        gap,
        // In a group of its own, as Settings' switches: the row's words
        // stand on the card's inset, not loose beside the fields' edge.
        CarbonListGroup(
          children: [
            CarbonSwitchListTile(
              leading: const CarbonIcon(CarbonIcons.notification),
              title: Text(l10n.remindWeekBefore),
              value: _remind,
              onChanged: (v) => setState(() => _remind = v),
            ),
          ],
        ),
      ],
    );
  }
}
