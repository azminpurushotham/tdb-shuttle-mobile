import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../api/models.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/l10n/failure_messages.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/utils/announce.dart';
import '../../../../core/utils/ist.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../../../l10n/app_localizations.dart';
import '../booking_input_formatters.dart';
import '../booking_validators.dart';
import '../providers/booking_controller.dart';

class BookingPage extends ConsumerStatefulWidget {
  const BookingPage({super.key, required this.trip});

  final Trip trip;

  @override
  ConsumerState<BookingPage> createState() => _BookingPageState();
}

class _BookingPageState extends ConsumerState<BookingPage> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _seats = TextEditingController(text: '1');

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _seats.dispose();
    super.dispose();
  }

  /// The latest known state of the trip.
  Trip get _trip =>
      ref.read(bookingControllerProvider).freshTrip ?? widget.trip;

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    ref
        .read(bookingControllerProvider.notifier)
        .submit(
          _trip,
          BookingRequest(
            tripId: widget.trip.id,
            name: _name.text.trim(),
            phone: BookingValidators.normalisePhone(_phone.text)!,
            seats: int.parse(_seats.text.trim()),
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(bookingControllerProvider);
    ref.listen(bookingControllerProvider, (previous, next) {
      final booking = next.booking;
      final failure = next.failure;
      if (booking != null && previous?.booking == null) {
        announce(
          context,
          l10n.bookingConfirmedAnnouncement(booking.id, booking.seats),
        );
      } else if (failure != null && previous?.submitting == true) {
        announce(context, failureMessage(l10n, failure), assertive: true);
      }
    });
    final booking = state.booking;
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            PageHeading(l10n.bookTitle),
            const SizedBox(height: 12),
            _TripSummary(trip: booking?.trip ?? state.freshTrip ?? widget.trip),
            const SizedBox(height: 16),
            if (booking != null)
              _Confirmation(booking: booking, onDone: () => context.pop())
            else
              _form(l10n, state),
          ],
        ),
      ),
    );
  }

  Widget _form(AppLocalizations l10n, BookingState state) {
    final now = ref.watch(clockProvider)();
    final trip = state.freshTrip ?? widget.trip;
    final bookable = trip.isBookable(now);
    final failure = state.failure;
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LabeledField(
            label: l10n.nameLabel,
            child: TextFormField(
              key: const Key('name-field'),
              controller: _name,
              enabled: !state.submitting,
              decoration: const InputDecoration(),
              keyboardType: TextInputType.name,
              inputFormatters: BookingInputFormatters.name,
              autocorrect: false,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.name],
              validator: (value) => BookingValidators.name(l10n, value),
            ),
          ),
          const SizedBox(height: 16),
          LabeledField(
            label: l10n.phoneLabel,
            child: TextFormField(
              key: const Key('phone-field'),
              controller: _phone,
              enabled: !state.submitting,
              decoration: const InputDecoration(prefixText: '+91 '),
              keyboardType: TextInputType.phone,
              inputFormatters: [BookingInputFormatters.phone],
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.telephoneNumber],
              validator: (value) => BookingValidators.phone(l10n, value),
            ),
          ),
          const SizedBox(height: 16),
          LabeledField(
            label: l10n.seatsLabel,
            child: TextFormField(
              key: const Key('seats-field'),
              controller: _seats,
              enabled: !state.submitting,
              decoration: const InputDecoration(),
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.done,
              inputFormatters: [BookingInputFormatters.seats],
              autovalidateMode: AutovalidateMode.onUserInteraction,
              validator: (value) =>
                  BookingValidators.seats(l10n, value, trip.remainingSeats),
              onFieldSubmitted: (_) => _submit(),
            ),
          ),
          if (failure != null) ...[
            const SizedBox(height: 16),
            // Read out by announce() in the listener above; not also a live
            // region, or TalkBack says it twice.
            Text(
              failureMessage(l10n, failure),
              key: const Key('booking-error'),
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
            if (failure is NetworkFailure) ...[
              const SizedBox(height: 4),
              Text(l10n.bookingRetryHint),
            ],
          ],
          if (!bookable) ...[
            const SizedBox(height: 16),
            Text(l10n.tripNotBookable),
          ],
          const SizedBox(height: 24),
          FilledButton(
            key: const Key('book-button'),
            onPressed: state.submitting || !bookable ? null : _submit,
            child: state.submitting
                ? const SizedBox.square(
                    dimension: 24,
                    child: CircularProgressIndicator(strokeWidth: 3),
                  )
                : Text(l10n.bookButton),
          ),
        ],
      ),
    );
  }
}

class _TripSummary extends StatelessWidget {
  const _TripSummary({required this.trip});

  final Trip trip;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(trip.route.name, style: theme.textTheme.titleLarge),
            const SizedBox(height: 4),
            Text(
              '${Ist.date(Ist.dateOf(trip.departure), locale)} · '
              '${Ist.time(trip.departure, locale)}',
            ),
            const SizedBox(height: 4),
            Text(
              trip.isFull
                  ? l10n.tripFull
                  : l10n.seatsLeft(trip.remainingSeats, trip.capacity),
            ),
          ],
        ),
      ),
    );
  }
}

class _Confirmation extends StatelessWidget {
  const _Confirmation({required this.booking, required this.onDone});

  final Booking booking;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Icon(Icons.check_circle, size: 56, color: theme.colorScheme.primary),
        const SizedBox(height: 8),
        // The form that had focus is gone; focus lands on the result.
        Semantics(
          container: true,
          header: true,
          child: Focus(
            key: const Key('confirmation-heading'),
            autofocus: true,
            child: Text(
              l10n.bookingConfirmed,
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          l10n.bookingSummary(booking.id, booking.seats),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        FilledButton(onPressed: onDone, child: Text(l10n.done)),
        const SizedBox(height: 8),
        OutlinedButton(
          onPressed: () =>
              context.pushReplacement(AppRoutes.bookings, extra: booking.phone),
          child: Text(l10n.myBookings),
        ),
      ],
    );
  }
}
