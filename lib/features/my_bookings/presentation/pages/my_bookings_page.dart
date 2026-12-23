import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../../../core/widgets/status_views.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../booking/presentation/booking_input_formatters.dart';
import '../../../booking/presentation/booking_validators.dart';
import '../providers/my_bookings_controller.dart';
import '../widgets/booking_card.dart';

class MyBookingsPage extends ConsumerStatefulWidget {
  const MyBookingsPage({super.key, this.phone});

  final String? phone;

  @override
  ConsumerState<MyBookingsPage> createState() => _MyBookingsPageState();
}

class _MyBookingsPageState extends ConsumerState<MyBookingsPage> {
  final _form = GlobalKey<FormState>();
  late String _input = widget.phone ?? '';
  late String? _phone = widget.phone;

  void _showBookings() {
    if (!_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final number = BookingValidators.normalisePhone(_input)!;
    if (_phone == number) {
      ref.invalidate(myBookingsProvider(number));
    } else {
      setState(() => _phone = number);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final phone = _phone;
    final results = phone == null ? null : ref.watch(myBookingsProvider(phone));
    final pending = results?.valueOrNull?.any((row) => row.pending) ?? false;
    return PopScope(
      canPop: !pending,
      child: Scaffold(
        appBar: AppBar(),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              PageHeading(l10n.myBookings),
              const SizedBox(height: 12),
              Form(
                key: _form,
                child: LabeledField(
                  label: l10n.phoneLabel,
                  child: TextFormField(
                    initialValue: _input,
                    enabled: !pending,
                    decoration: const InputDecoration(),
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.search,
                    inputFormatters: [BookingInputFormatters.phone],
                    autofillHints: const [AutofillHints.telephoneNumber],
                    validator: (value) => BookingValidators.phone(l10n, value),
                    onChanged: (value) {
                      _input = value;
                      if (_phone != null) setState(() => _phone = null);
                    },
                    onFieldSubmitted: (_) => _showBookings(),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: pending || results?.isLoading == true
                    ? null
                    : _showBookings,
                child: Text(l10n.showBookings),
              ),
              const SizedBox(height: 16),
              if (results != null && phone != null)
                ...results.when<List<Widget>>(
                  skipLoadingOnRefresh: false,
                  loading: () => [const LoadingView()],
                  error: (error, _) => [
                    ErrorView(
                      failure: error is Failure
                          ? error
                          : ServerFailure(error.toString()),
                      onRetry: _showBookings,
                    ),
                  ],
                  data: (rows) => [
                    if (rows.isEmpty) EmptyView(title: l10n.noBookings),
                    for (final row in rows)
                      BookingCard(
                        key: ValueKey(row.booking.id),
                        row: row,
                        phone: phone,
                      ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
