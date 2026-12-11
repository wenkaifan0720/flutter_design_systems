import 'package:cupertino_ui/cupertino_ui.dart';

class ScheduleCall extends StatefulWidget {
  const ScheduleCall({super.key});
  @override
  State<ScheduleCall> createState() => _ScheduleCallState();
}

class _ScheduleCallState extends State<ScheduleCall> {
  var starts = DateTime(2026, 11, 12, 9);

  void showPicker() => showCupertinoModalPopup<void>(
    context: context,
    builder: (context) => Container(
      height: 216,
      padding: const EdgeInsets.only(top: 6),
      color: CupertinoColors.systemBackground.resolveFrom(context),
      child: SafeArea(
        top: false,
        child: CupertinoDatePicker(
          mode: CupertinoDatePickerMode.dateAndTime,
          initialDateTime: starts,
          minimumDate: DateTime(2026, 11),
          maximumDate: DateTime(2026, 12, 31, 23, 59),
          minuteInterval: 15,
          onDateTimeChanged: (next) => setState(() => starts = next),
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final words = CupertinoLocalizations.of(context);
    final hour = starts.hour % 12 == 0 ? 12 : starts.hour % 12;
    final minute = starts.minute.toString().padLeft(2, '0');
    final half = starts.hour < 12
        ? words.anteMeridiemAbbreviation
        : words.postMeridiemAbbreviation;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CupertinoButton(
          onPressed: showPicker,
          child: const Text('Schedule call'),
        ),
        const SizedBox(height: 12),
        Text(
          'Call starts: ${words.datePickerMonth(starts.month)} ${starts.day}, $hour:$minute $half',
        ),
      ],
    );
  }
}
