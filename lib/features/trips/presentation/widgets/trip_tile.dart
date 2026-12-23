import 'package:material_ui/material_ui.dart';

import '../../../../api/models.dart';
import '../../../../core/utils/ist.dart';
import '../../../../l10n/app_localizations.dart';

class TripTile extends StatelessWidget {
  const TripTile({
    super.key,
    required this.trip,
    required this.now,
    required this.onBook,
  });

  final Trip trip;
  final DateTime now;
  final VoidCallback onBook;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final theme = Theme.of(context);
    final departed = trip.hasDeparted(now);
    final bookable = trip.isBookable(now);
    final status = departed
        ? l10n.tripDeparted
        : trip.isFull
        ? l10n.tripFull
        : l10n.seatsLeft(trip.remainingSeats, trip.capacity);
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        key: ValueKey('trip-${trip.id}'),
        enabled: bookable,
        minTileHeight: 64,
        leading: Icon(
          departed ? Icons.history : Icons.directions_bus,
          color: bookable ? theme.colorScheme.primary : null,
        ),
        title: Text(
          Ist.time(trip.departure, locale),
          style: theme.textTheme.titleMedium,
        ),
        subtitle: Text(status),
        trailing: bookable ? const Icon(Icons.chevron_right) : null,
        onTap: bookable ? onBook : null,
      ),
    );
  }
}
