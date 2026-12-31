## In Terminal

- **The fields are in a `Column`**, one line apart (`grid.lines(1)`), on a `TermScreen` with `maxCols: TermScreen.formCols`. The
  `TermButton.filled` that sends them is below the last one.
- **What is wrong** is the `errorText:` of the field, in lower case and without a full stop. A control that has none, as a
  `TermCheckbox`, stands in a `TermFieldset`, which has one, and takes `isError:` itself.
- **While it is sent** the `TermButton.filled` has `onPressed: null` and says what it does ("booking…"), with a `TermSpinner`
  beside it. The fields have `onChanged: null`, and a `TermTextField` has `enabled: false`.

## One, whole

The library is booked for a day.

```dart
import 'package:terminal_ui/terminal_ui.dart';

/// Books the library. [onBook] sends the answers and throws when that fails.
class BookingPage extends StatefulWidget {
  const BookingPage({super.key, required this.onBook});

  final Future<void> Function(DateTime day, String purpose) onBook;

  @override
  State<BookingPage> createState() => _BookingPageState();
}

class _BookingPageState extends State<BookingPage> {
  final today = DateTime.now();
  final purpose = TextEditingController();
  final purposeFocus = FocusNode();
  final dayKey = GlobalKey();
  final agreedKey = GlobalKey();
  DateTime? day;
  bool agreed = false;

  // What is wrong is said from the first try to send on.
  bool tried = false;
  bool sending = false;
  bool failed = false;

  bool get written => day != null || purpose.text.isNotEmpty || agreed;

  String? get dayError => tried && day == null ? 'choose a day' : null;
  String? get purposeError =>
      tried && purpose.text.trim().isEmpty ? 'write a few words' : null;
  String? get agreedError => tried && !agreed ? 'say yes to book it' : null;

  @override
  void dispose() {
    purpose.dispose();
    purposeFocus.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    setState(() => tried = true);
    // The first field that is wrong comes into view.
    if (dayError != null) {
      return Scrollable.ensureVisible(dayKey.currentContext!);
    }
    if (purposeError != null) return purposeFocus.requestFocus();
    if (agreedError != null) {
      return Scrollable.ensureVisible(agreedKey.currentContext!);
    }
    setState(() {
      sending = true;
      failed = false;
    });
    try {
      await widget.onBook(day!, purpose.text.trim());
      if (!mounted) return;
      showTermToast(
        context,
        message: 'the library is booked',
        tone: TermTone.success,
      );
      Navigator.of(context).pop();
    } on Exception {
      if (mounted) setState(() => failed = true);
    } finally {
      if (mounted) setState(() => sending = false);
    }
  }

  Future<void> _askToLeave() async {
    final leave = await showTermConfirmDialog(
      context: context,
      title: const Text('leave without booking'),
      message: const Text('what you wrote is not kept.'),
      confirmLabel: 'leave',
      cancelLabel: 'stay',
      isDestructiveAction: true,
    );
    if (leave == true && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final fields = [
      TermDatePicker(
        key: dayKey,
        labelText: 'day',
        value: day,
        firstDate: today,
        lastDate: today.add(const Duration(days: 90)),
        errorText: dayError,
        onChanged: sending ? null : (chosen) => setState(() => day = chosen),
      ),
      TermTextField(
        controller: purpose,
        focusNode: purposeFocus,
        labelText: 'purpose',
        errorText: purposeError,
        enabled: !sending,
        onChanged: (_) => setState(() {}),
      ),
      TermFieldset(
        key: agreedKey,
        errorText: agreedError,
        children: [
          TermCheckbox(
            label: const Text('i tidy up'),
            value: agreed,
            isError: agreedError != null,
            onChanged: sending
                ? null
                : (chosen) => setState(() => agreed = chosen ?? false),
          ),
        ],
      ),
    ];
    return PopScope(
      canPop: !written,
      onPopInvokedWithResult: (left, _) {
        if (!left && !sending) _askToLeave();
      },
      child: TermScreen(
        title: const Text('book the library'),
        maxCols: TermScreen.formCols,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: context.termGrid.lines(1),
          children: [
            if (failed)
              const TermBanner(
                tone: TermTone.error,
                title: Text('not booked'),
                message: Text('your answers are still here. try again.'),
              ),
            ...fields,
            Row(
              spacing: context.termGrid.cols(1),
              children: [
                TermButton.filled(
                  label: Text(sending ? 'booking…' : 'book'),
                  onPressed: sending ? null : _send,
                ),
                if (sending) const TermSpinner(),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
```
