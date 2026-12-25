part of '../view/entry_form_page.dart';

class _PaymentForm extends ConsumerStatefulWidget {
  const _PaymentForm({required this.ledger, this.payment});

  final PartyLedgerEntity ledger;

  /// The payment to change, or null to add one.
  final PaymentEntity? payment;

  @override
  ConsumerState<_PaymentForm> createState() => _PaymentFormState();
}

class _PaymentFormState extends ConsumerState<_PaymentForm> {
  final _formKey = GlobalKey<FormState>();
  final _amount = TextEditingController();

  /// WHY kept from the start: saving updates the ledger a moment before
  /// this page closes, and the new amount would be counted twice.
  late final _dueBefore = widget.ledger.dueWithout(widget.payment?.id);
  late DateTime _date = widget.payment?.date ?? ref.read(todayProvider);
  bool _isFilled = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_isFilled) return;
    _isFilled = true;
    if (widget.payment case final payment?) {
      _amount.text = context.format.editable(payment.paid);
    }
  }

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  void _onSave() {
    if (!_formKey.currentState!.validate()) return;
    ref
        .read(savedEntryProvider.notifier)
        .savePayment(
          id: widget.payment?.id,
          partyId: widget.ledger.party.id,
          date: _date,
          amount: Money.tryParse(_amount.text)!,
        );
  }

  @override
  Widget build(BuildContext context) {
    final type = widget.ledger.party.type;
    final gap = Gap(context.dimensions.space.s16);

    return FormScaffold(
      formKey: _formKey,
      title: type.paymentAction(context.locale),
      action: ToneButton(
        label: context.locale.save,
        icon: Icons.check,
        tone: type.tone(context),
        isLoading: ref.watch(savedEntryProvider).isLoading,
        onPressed: _onSave,
      ),
      children: [
        _PartyHeading(ledger: widget.ledger, due: _dueBefore),
        gap,
        _MoneyField(
          label: type.paidNowLabel(context.locale),
          controller: _amount,
          isAutofocused: widget.payment == null,
          isLast: true,
          validator: context.validator.apply([
            RequiredValidation(),
            const MoneyValidation(isZeroAllowed: false),
          ]),
        ),
        if (_dueBefore.isPositive)
          _AmountShortcut(
            label: context.locale.wholeDue,
            amount: _dueBefore,
            controller: _amount,
          ),
        gap,
        _DateField(
          date: _date,
          onChanged: (date) => setState(() => _date = date),
        ),
        gap,
        SurfaceCard(
          child: ValueListenableBuilder(
            valueListenable: _amount,
            builder: (context, value, _) {
              final amount = Money.tryParse(value.text) ?? Money.zero;

              return _DuePreview(due: _dueBefore - amount);
            },
          ),
        ),
      ],
    );
  }
}
