## In One UI

- **The fields are in a `OneCard`**, 20 apart, on a `OneScreen` with `maxWidth: OneScreen.forms`. The button that sends is
  the `OneButton.primary` in the `OneFootButtons`; with `loading: true` it shows that it works and takes no press.
- **What is wrong** is the `errorText:` of the field. A control that has none, as a `OneCheckbox`, stands in a `OneField`,
  which has one, and takes `isError:` itself.
- **Turned off** while it is sent: `onChanged: null`, and `enabled: false` on a `OneTextField`.

## One, whole

The library is booked for a day.

```dart
import 'package:one_design_ui/one_design_ui.dart';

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
      showOneToast(context, const Text('The library is booked'));
      Navigator.of(context).pop();
    } on Exception {
      if (mounted) setState(() => failed = true);
    } finally {
      if (mounted) setState(() => sending = false);
    }
  }

  Future<void> _askToLeave() async {
    final leave = await showOneDialog<bool>(
      context: context,
      builder: (context) => OneDialog(
        title: const Text('Leave without booking?'),
        content: const Text('What you wrote is not kept.'),
        actions: [
          OneButton.text(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Stay'),
          ),
          OneButton.text(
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
      OneDatePicker(
        key: dayKey,
        labelText: 'Day',
        value: day,
        firstDate: today,
        lastDate: today.add(const Duration(days: 90)),
        errorText: dayError,
        onChanged: sending ? null : (chosen) => setState(() => day = chosen),
      ),
      OneTextField(
        controller: purpose,
        focusNode: purposeFocus,
        labelText: 'What is it for?',
        errorText: purposeError,
        enabled: !sending,
        onChanged: (_) => setState(() {}),
      ),
      OneField(
        key: agreedKey,
        errorText: agreedError,
        child: OneCheckbox(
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
      child: OneScreen(
        maxWidth: OneScreen.forms,
        appBar: const OneSliverAppBar(title: Text('Book the library')),
        foot: OneFootButtons(
          children: [
            OneButton.primary(
              loading: sending,
              onPressed: _send,
              child: const Text('Book'),
            ),
          ],
        ),
        slivers: [
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 20,
              children: [
                if (failed)
                  const OneBanner(
                    tone: OneTone.danger,
                    title: Text('The library could not be booked'),
                    message: Text('Your answers are still here. Try again.'),
                  ),
                OneCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 20,
                    children: fields,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
```
