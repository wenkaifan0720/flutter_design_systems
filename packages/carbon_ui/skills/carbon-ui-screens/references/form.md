# A form in IBM Carbon

For a page whose answers are sent together. A page of settings is no form: each of its controls counts at once.

- **What is wrong is said at its field**, once somebody has left the field or sent the form, not while they still write.
  From then on check with every change, so that an error goes as soon as it is mended. Keep it in your state.
- **Sent with something wrong**, the form stays, and the first wrong field gets the focus. A text field scrolls into view by
  itself, anything else with `Scrollable.ensureVisible`.
- **While it is sent** no field can be changed, and the button can't be pressed a second time and shows that it works.
- **When sending fails** all that was written stays, and the page says what happened and what to do.
- **An answer that may be left out** says so. All the others are needed, and need no star.
- **Before somebody leaves** with something written and not sent, ask.

## In IBM Carbon

- **The fields are in a `Column`** with `CarbonSpacing.spacing07` between them, on a `CarbonScreen` with `maxWidth: 760`. The
  button is below the last one, at its start.
- **What is wrong** is the `errorText:` of the field. A control that has none, as a `CarbonCheckbox`, stands in a
  `CarbonField`, which has one, and takes `isError:` itself.
- **While it is sent** the `CarbonButton.primary` has `onPressed: null`, a `CarbonWorkMark` as its `icon:` and says what it
  does ("Booking"). The fields have `onChanged: null`, and a `CarbonTextField` has `enabled: false`.
- **The way back** is `Navigator.maybePop` in the `onBack:` of the `CarbonAppBar`: `pop` would leave without asking.

## One, whole

The library is booked for a day.

```dart
import 'package:carbon_ui/carbon_ui.dart';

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

  String? get dayError => tried && day == null ? 'Choose a day.' : null;
  String? get purposeError =>
      tried && purpose.text.trim().isEmpty ? 'Write a few words.' : null;
  String? get agreedError => tried && !agreed ? 'Say yes to book it.' : null;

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
      showCarbonToast(
        context,
        'The library is booked',
        tone: CarbonTone.success,
        lowContrast: true,
      );
      Navigator.of(context).pop();
    } on Exception {
      if (mounted) setState(() => failed = true);
    } finally {
      if (mounted) setState(() => sending = false);
    }
  }

  Future<void> _askToLeave() async {
    final leave = await showCarbonDialog<bool>(
      context: context,
      builder: (context) => CarbonDialog(
        title: const Text('Leave without booking?'),
        content: const Text('What you wrote is not kept.'),
        actions: [
          CarbonButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Stay'),
          ),
          CarbonButton.primary(
            isDestructiveAction: true,
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Leave'),
          ),
        ],
      ),
    );
    if (leave == true && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final fields = [
      CarbonDatePicker(
        key: dayKey,
        labelText: 'Day',
        value: day,
        firstDate: today,
        lastDate: today.add(const Duration(days: 90)),
        errorText: dayError,
        onChanged: sending ? null : (chosen) => setState(() => day = chosen),
      ),
      CarbonTextField(
        controller: purpose,
        focusNode: purposeFocus,
        labelText: 'What is it for?',
        errorText: purposeError,
        enabled: !sending,
        onChanged: (_) => setState(() {}),
      ),
      CarbonField(
        key: agreedKey,
        errorText: agreedError,
        child: CarbonCheckbox(
          label: const Text('I leave the room tidy'),
          value: agreed,
          isError: agreedError != null,
          onChanged: sending
              ? null
              : (chosen) => setState(() => agreed = chosen ?? false),
        ),
      ),
    ];
    return PopScope(
      canPop: !written,
      onPopInvokedWithResult: (left, _) {
        if (!left && !sending) _askToLeave();
      },
      child: CarbonScreen(
        maxWidth: 760,
        topBar: CarbonAppBar(
          title: const Text('Book the library'),
          onBack: () => Navigator.of(context).maybePop(),
        ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: CarbonSpacing.spacing07,
          children: [
            if (failed)
              const CarbonBanner(
                tone: CarbonTone.danger,
                lowContrast: true,
                live: true,
                title: Text('The library could not be booked'),
                message: Text('Your answers are still here. Try again.'),
              ),
            ...fields,
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: CarbonButton.primary(
                onPressed: sending ? null : _send,
                icon: sending
                    ? const CarbonWorkMark(
                        state: RawWorkState.working,
                        size: 16,
                      )
                    : null,
                child: Text(sending ? 'Booking' : 'Book'),
              ),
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
