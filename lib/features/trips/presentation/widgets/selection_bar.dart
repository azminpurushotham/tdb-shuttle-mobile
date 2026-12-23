import 'package:material_ui/material_ui.dart';

import '../../../../api/models.dart';
import '../../../../core/utils/ist.dart';
import '../../../../l10n/app_localizations.dart';

/// Route dropdown and the seven-day date picker.
class SelectionBar extends StatelessWidget {
  const SelectionBar({
    super.key,
    required this.routes,
    required this.routeId,
    required this.dates,
    required this.date,
    required this.onRoute,
    required this.onDate,
  });

  final List<ShuttleRoute> routes;
  final String? routeId;
  final List<DateTime> dates;
  final DateTime date;
  final ValueChanged<String> onRoute;
  final ValueChanged<DateTime> onDate;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final known = routes.any((route) => route.id == routeId);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DropdownButtonFormField<String>(
            key: const Key('route-picker'),
            initialValue: known ? routeId : null,
            isExpanded: true,
            decoration: InputDecoration(labelText: l10n.routeLabel),
            hint: Text(l10n.routeHint),
            items: [
              for (final route in routes)
                DropdownMenuItem(value: route.id, child: Text(route.name)),
            ],
            onChanged: (value) {
              if (value != null) onRoute(value);
            },
          ),
          const SizedBox(height: 16),
          Text(l10n.dateLabel, style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (index, day) in dates.indexed)
                ChoiceChip(
                  key: Key('date-${Ist.isoDate(day)}'),
                  // "Today" alone does not say which day it is.
                  label: Text(
                    switch (index) {
                      0 => l10n.today,
                      1 => l10n.tomorrow,
                      _ => Ist.shortDate(day, locale),
                    },
                    semanticsLabel: index < 2
                        ? l10n.dateChipSemantics(
                            index == 0 ? l10n.today : l10n.tomorrow,
                            Ist.date(day, locale),
                          )
                        : Ist.date(day, locale),
                  ),
                  selected: Ist.sameDate(day, date),
                  onSelected: (_) => onDate(day),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
