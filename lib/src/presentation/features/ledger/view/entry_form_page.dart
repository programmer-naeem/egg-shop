import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';

import '../../../../core/extensions/digits.dart';
import '../../../../core/extensions/localization.dart';
import '../../../../core/extensions/validation.dart';
import '../../../../core/utiliity/validation/validation.dart';
import '../../../../domain/entities/ledger_entry_entity.dart';
import '../../../../domain/entities/money.dart';
import '../../../../domain/entities/party_ledger_entity.dart';
import '../../../../domain/failures/business_failure.dart';
import '../../../core/application_state/today_provider/today_provider.dart';
import '../../../core/failure/failure_snack_bar.dart';
import '../../../core/formatting/number_input_formatter.dart';
import '../../../core/formatting/value_formatter.dart';
import '../../../core/party_type/party_type_ui.dart';
import '../../../core/router/party_navigation.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/amount_line.dart';
import '../../../core/widgets/egg_picture.dart';
import '../../../core/widgets/failure_view.dart';
import '../../../core/widgets/form_scaffold.dart';
import '../../../core/widgets/labelled_field.dart';
import '../../../core/widgets/row_end.dart';
import '../../../core/widgets/surface_card.dart';
import '../../../core/widgets/text/typography.dart';
import '../../../core/widgets/tone_button.dart';
import '../riverpod/party_ledger_provider.dart';
import '../riverpod/saved_entry_provider.dart';

part '../widgets/entry_fields.dart';
part '../widgets/payment_form.dart';
part '../widgets/trade_form.dart';

/// Writes down eggs sold or bought, or money received or paid.
class EntryFormPage extends ConsumerStatefulWidget {
  const EntryFormPage.trade({required this.partyId, super.key})
    : entryId = null,
      _isPayment = false;

  const EntryFormPage.payment({required this.partyId, super.key})
    : entryId = null,
      _isPayment = true;

  /// Which form to show follows from the entry.
  const EntryFormPage.edit({
    required this.partyId,
    required String this.entryId,
    super.key,
  }) : _isPayment = false;

  final String partyId;
  final String? entryId;
  final bool _isPayment;

  @override
  ConsumerState<EntryFormPage> createState() => _EntryFormPageState();
}

class _EntryFormPageState extends ConsumerState<EntryFormPage> {
  @override
  void initState() {
    super.initState();
    ref.listenManual(savedEntryProvider, (previous, next) {
      switch (next) {
        case AsyncData(value: final id?) when widget.entryId == null:
          context.replaceWithSavedStatement(
            partyId: widget.partyId,
            entryId: id,
          );
        case AsyncData(value: _?):
          Navigator.of(context).pop();
        case AsyncError(:final error):
          context.showFailure(error);
        default:
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = partyLedgerProvider(widget.partyId);
    final state = ref.watch(provider);
    final ledger = state.value;
    final entryId = widget.entryId;
    final entry = entryId == null ? null : ledger?.entryById(entryId);

    if (state case AsyncError(:final error)) {
      return Scaffold(
        appBar: AppBar(),
        body: FailureView(
          error: error,
          onRetry: () => ref.invalidate(provider),
        ),
      );
    }
    if (state.isLoading) return const Scaffold();
    if (ledger == null || (entryId != null && entry == null)) {
      return Scaffold(
        appBar: AppBar(),
        body: const FailureView(error: BusinessFailure.notFound()),
      );
    }

    return switch (entry) {
      TradeEntity() => _TradeForm(ledger: ledger, trade: entry),
      PaymentEntity() => _PaymentForm(ledger: ledger, payment: entry),
      null when widget._isPayment => _PaymentForm(ledger: ledger),
      null => _TradeForm(ledger: ledger),
    };
  }
}
