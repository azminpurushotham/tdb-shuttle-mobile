import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../api/models.dart';
import '../../../../core/l10n/failure_messages.dart';
import '../../../../core/utils/announce.dart';
import '../../../../core/utils/ist.dart';
import '../../../../l10n/app_localizations.dart';
import '../providers/my_bookings_controller.dart';

class BookingCard extends ConsumerWidget {
  const BookingCard({super.key, required this.row, required this.phone});

  final BookingRow row;
  final String phone;

  Future<void> _confirm(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(l10n.cancelPrompt(row.booking.id)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.keepBooking),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.cancelBooking),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final failure = await ref
        .read(myBookingsProvider(phone).notifier)
        .cancel(row.booking.id);
    if (!context.mounted) return;
    if (failure == null) {
      announce(context, l10n.bookingCancelledAnnouncement(row.booking.id));
    } else {
      final message = l10n.cancelFailed(failureMessage(l10n, failure));
      announce(context, message, assertive: true);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final booking = row.booking;
    final departure = booking.trip.departure;
    final cancelled = booking.status == BookingStatus.cancelled;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(booking.trip.route.name, style: theme.textTheme.titleMedium),
            Text(
              '${Ist.date(Ist.dateOf(departure), locale)} · '
              '${Ist.time(departure, locale)}',
            ),
            Text(l10n.bookingSummary(booking.id, booking.seats)),
            const SizedBox(height: 8),
            Text(
              cancelled ? l10n.cancelled : l10n.confirmed,
              style: theme.textTheme.titleSmall,
            ),
            if (row.pending) Text(l10n.cancelPending),
            if (row.failure case final failure?)
              Semantics(
                liveRegion: true,
                child: Text(
                  l10n.cancelFailed(failureMessage(l10n, failure)),
                  style: TextStyle(color: theme.colorScheme.error),
                ),
              ),
            if (!cancelled)
              if (ref.watch(departedProvider(departure)))
                Text(l10n.cannotCancelDeparted)
              else
                OutlinedButton(
                  onPressed: () => _confirm(context, ref),
                  child: Text(l10n.cancelBooking),
                ),
          ],
        ),
      ),
    );
  }
}
