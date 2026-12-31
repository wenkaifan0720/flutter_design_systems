## In Frosted

- **The fields are the `children:` of a `FrostedFormSection`**, and what sends them is a `FrostedActionBar` as `footer:` of the
  `FrostedScaffold`. With `busy: true` it shows that it works and takes no press.
- **What is wrong** is the `errorText:` of the field. A yes or no gets one as a `FrostedCheckboxGroup` with one option;
  a control that has none, as a `FrostedSlider`, stands in a `FrostedFormField`.
- **Turned off** while it is sent: `onChanged: null`, and `enabled: false` on a `FrostedTextField`.
- **A `FocusTraversalGroup` round the fields** keeps Tab in them to the last one, and only then lets it go to the footer.

## One, whole

The library is booked for a day.

```dart
import 'package:frosted_ui/frosted_ui.dart';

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
      showFrostedSnackBar(context, const Text('The library is booked'));
      Navigator.of(context).pop();
    } on Exception {
      if (mounted) setState(() => failed = true);
    } finally {
      if (mounted) setState(() => sending = false);
    }
  }

  Future<void> _askToLeave() async {
    final leave = await FrostedDialog.show(
      context,
      title: 'Leave without booking?',
      message: 'What you wrote is not kept.',
      confirmLabel: 'Leave',
      cancelLabel: 'Stay',
      isDestructiveAction: true,
    );
    if (leave == true && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final fields = [
      FrostedDateField(
        key: dayKey,
        labelText: 'Day',
        value: day,
        firstDate: today,
        lastDate: today.add(const Duration(days: 90)),
        errorText: dayError,
        onChanged: sending ? null : (chosen) => setState(() => day = chosen),
      ),
      FrostedTextField(
        controller: purpose,
        focusNode: purposeFocus,
        labelText: 'What is it for?',
        errorText: purposeError,
        enabled: !sending,
        onChanged: (_) => setState(() {}),
      ),
      FrostedCheckboxGroup<String>(
        key: agreedKey,
        options: const ['I leave the room tidy'],
        labelOf: (option) => option,
        value: {if (agreed) 'I leave the room tidy'},
        errorText: agreedError,
        onChanged: sending
            ? null
            : (chosen) => setState(() => agreed = chosen.isNotEmpty),
      ),
    ];
    return PopScope(
      canPop: !written,
      onPopInvokedWithResult: (left, _) {
        if (!left && !sending) _askToLeave();
      },
      child: FrostedScaffold(
        maxWidth: 760,
        topBar: const FrostedAppBar(title: Text('Book the library')),
        footer: FrostedActionBar(
          label: const Text('Book'),
          busy: sending,
          onPressed: _send,
        ),
        body: FocusTraversalGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: FrostedBreakpoints.gap(context),
            children: [
              if (failed)
                const FrostedBanner(
                  icon: Icon(FrostedGlyphs.danger),
                  title: Text('The library could not be booked'),
                  body: Text('Your answers are still here. Try again.'),
                ),
              FrostedFormSection(
                title: const Text('Your booking'),
                children: fields,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
```
