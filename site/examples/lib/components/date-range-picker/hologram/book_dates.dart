import 'package:hologram_ui/hologram_ui.dart';
import 'package:ui_core/ui_core.dart' show RawWidgetsLocalizations;

class BookDates extends StatefulWidget {
  const BookDates({super.key});

  @override
  State<BookDates> createState() => _BookDatesState();
}

class _BookDatesState extends State<BookDates> {
  HologramDateRange? stay;

  String bookingSummary(BuildContext context) {
    final stay = this.stay;
    if (stay == null) return 'Choose your arrival and departure';
    final dates = RawWidgetsLocalizations.of(context);
    return 'Stay: ${dates.formatMediumDate(stay.start)} – ${dates.formatMediumDate(stay.end)}';
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          HologramDateRangePicker(
            labelText: 'Stay',
            firstDate: DateTime(2026, 11),
            lastDate: DateTime(2026, 12, 31),
            value: stay,
            onChanged: (next) => setState(() => stay = next),
          ),
          const SizedBox(height: 12),
          Text(bookingSummary(context)),
        ],
      ),
    ),
  );
}
