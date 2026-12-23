import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/router/deep_links.dart';
import '../../../../core/utils/ist.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../../../core/widgets/language_button.dart';
import '../../../../core/widgets/status_views.dart';
import '../../../../l10n/app_localizations.dart';
import '../providers/trips_providers.dart';
import '../widgets/selection_bar.dart';
import '../widgets/trip_tile.dart';

class TripsPage extends ConsumerStatefulWidget {
  const TripsPage({super.key, this.link});

  /// Route and date from a deep link, applied once.
  final TripLink? link;

  @override
  ConsumerState<TripsPage> createState() => _TripsPageState();
}

class _TripsPageState extends ConsumerState<TripsPage> {
  @override
  void initState() {
    super.initState();
    _openLink();
  }

  @override
  void didUpdateWidget(TripsPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.link != oldWidget.link) _openLink();
  }

  /// Providers cannot change while the tree builds, so the link is applied
  /// after this frame, then dropped from the location so going back to
  /// this page later does not re-apply it.
  void _openLink() {
    final link = widget.link;
    if (link == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref
          .read(tripSelectionProvider.notifier)
          .openLink(link.routeId, link.date);
      context.go(AppRoutes.trips);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final routes = ref.watch(routesProvider);
    final selection = ref.watch(tripSelectionProvider);
    final controller = ref.read(tripSelectionProvider.notifier);

    return PopScope(
      canPop: !ref.watch(canGoBackInSelectionProvider),
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) controller.back();
      },
      child: Scaffold(
        appBar: titleBar(context, l10n.appTitle),
        body: ListView(
          children: [
            // Outside routes.when, so the language and My bookings stay
            // reachable while routes load or fail. In the page, not the app
            // bar, so they wrap at large font sizes.
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.end,
                children: [
                  const LanguageButton(),
                  OutlinedButton.icon(
                    onPressed: () => context.push(AppRoutes.bookings),
                    icon: const Icon(Icons.confirmation_number_outlined),
                    label: Text(l10n.myBookings),
                  ),
                ],
              ),
            ),
            ...routes.when(
              loading: () => const [LoadingView()],
              error: (error, _) => [
                ErrorView(
                  failure: _asFailure(error),
                  onRetry: () => ref.invalidate(routesProvider),
                ),
              ],
              data: (routes) => [
                SelectionBar(
                  routes: routes,
                  routeId: selection.routeId,
                  dates: ref.watch(selectableDatesProvider),
                  date: selection.date,
                  onRoute: controller.selectRoute,
                  onDate: controller.selectDate,
                ),
                const Divider(height: 24),
                _TripList(selection: selection),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TripList extends ConsumerWidget {
  const _TripList({required this.selection});

  final TripSelection selection;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final routeId = selection.routeId;
    if (routeId == null) {
      return EmptyView(title: l10n.chooseRoutePrompt, icon: Icons.alt_route);
    }
    final key = (routeId: routeId, date: selection.date);
    final trips = ref.watch(tripsProvider(key));
    final now = ref.watch(clockProvider)();
    return trips.when(
      skipLoadingOnRefresh: false,
      loading: () => const LoadingView(),
      error: (error, _) => ErrorView(
        failure: _asFailure(error),
        onRetry: () => ref.invalidate(tripsProvider(key)),
      ),
      data: (trips) {
        if (trips.isEmpty) {
          return EmptyView(title: l10n.noTrips, message: l10n.noTripsHint);
        }
        return Column(
          key: ValueKey('trips-$routeId-${Ist.isoDate(selection.date)}'),
          children: [
            for (final trip in trips)
              TripTile(
                trip: trip,
                now: now,
                onBook: () => context.push(AppRoutes.book, extra: trip),
              ),
            const SizedBox(height: 16),
          ],
        );
      },
    );
  }
}

Failure _asFailure(Object error) =>
    error is Failure ? error : ServerFailure(error.toString());
