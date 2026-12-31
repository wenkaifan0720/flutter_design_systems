# A form in Terminal

For a page whose answers are sent together. A page of settings is no form: each of its controls counts at once.

- **What is wrong is said at its field**, once somebody has left the field or sent the form, not while they still write.
  From then on check with every change, so that an error goes as soon as it is mended. Keep it in your state.
- **Sent with something wrong**, the form stays, and the first wrong field gets the focus. A text field scrolls into view by
  itself, anything else with `Scrollable.ensureVisible`.
- **While it is sent** no field can be changed, and the button can't be pressed a second time and shows that it works.
- **When sending fails** all that was written stays, and the page says what happened and what to do.
- **An answer that may be left out** says so. All the others are needed, and need no star.
- **Before somebody leaves** with something written and not sent, ask.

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

## Check it

- [ ] Leave one answer out: the form isn't sent, and one sees which is missing.
- [ ] Write something wrong and send it: the error is at its field, and the focus is in it. Mend it: the error goes.
- [ ] Send it filled in: nothing can be pressed or written while it works.
- [ ] Let sending fail once: every answer is still there.
- [ ] With text at 200 % and the keyboard on the screen, the field that has the focus can be seen.
