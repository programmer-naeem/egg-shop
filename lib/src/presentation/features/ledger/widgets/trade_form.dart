part of '../view/entry_form_page.dart';

class _TradeForm extends ConsumerStatefulWidget {
  const _TradeForm({required this.ledger, this.trade});

  final PartyLedgerEntity ledger;

  /// The trade to change, or null to add one.
  final TradeEntity? trade;

  @override
  ConsumerState<_TradeForm> createState() => _TradeFormState();
}

class _TradeFormState extends ConsumerState<_TradeForm> {
  final _formKey = GlobalKey<FormState>();
  final _quantity = TextEditingController();
  final _unitPrice = TextEditingController();
  final _paid = TextEditingController();
  late final _amounts = Listenable.merge([_quantity, _unitPrice, _paid]);

  /// WHY kept from the start: saving updates the ledger a moment before
  /// this page closes, and the new trade would be counted twice.
  late final _dueBefore = widget.ledger.dueWithout(widget.trade?.id);
  late DateTime _date = widget.trade?.date ?? ref.read(todayProvider);
  late EggType _eggType = widget.trade?.eggType ?? EggType.hen;

  /// The price this form filled in by itself. Once the user types another
  /// one, a change of egg type leaves it alone.
  String _suggestedPrice = '';
  bool _isFilled = false;

  int get _eggs => int.tryParse(_quantity.text.toAsciiDigits()) ?? 0;
  Money get _total => (Money.tryParse(_unitPrice.text) ?? Money.zero) * _eggs;
  Money get _paidNow => Money.tryParse(_paid.text) ?? Money.zero;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_isFilled) return;
    _isFilled = true;
    final trade = widget.trade;
    if (trade == null) {
      _suggestPrice();

      return;
    }
    _quantity.text = context.format.digits('${trade.quantity}');
    _unitPrice.text = context.format.editable(trade.unitPrice);
    if (!trade.paid.isZero) {
      _paid.text = context.format.editable(trade.paid);
    }
  }

  @override
  void dispose() {
    _quantity.dispose();
    _unitPrice.dispose();
    _paid.dispose();
    super.dispose();
  }

  void _suggestPrice() {
    if (_unitPrice.text != _suggestedPrice) return;
    final price = widget.ledger.lastPriceOf(_eggType);
    _suggestedPrice = price == null ? '' : context.format.editable(price);
    _unitPrice.text = _suggestedPrice;
  }

  void _onEggTypeChanged(EggType eggType) {
    setState(() => _eggType = eggType);
    _suggestPrice();
  }

  void _onSave() {
    if (!_formKey.currentState!.validate()) return;
    ref
        .read(savedEntryProvider.notifier)
        .saveTrade(
          id: widget.trade?.id,
          partyId: widget.ledger.party.id,
          date: _date,
          eggType: _eggType,
          quantity: _eggs,
          unitPrice: Money.tryParse(_unitPrice.text)!,
          paid: _paidNow,
        );
  }

  @override
  Widget build(BuildContext context) {
    final type = widget.ledger.party.type;
    final space = context.dimensions.space;
    final gap = Gap(space.s16);

    return FormScaffold(
      formKey: _formKey,
      title: type.tradeAction(context.locale),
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
        _DateField(
          date: _date,
          onChanged: (date) => setState(() => _date = date),
        ),
        gap,
        _EggTypeField(
          selected: _eggType,
          tone: type.tone(context),
          onChanged: _onEggTypeChanged,
        ),
        gap,
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _QuantityField(controller: _quantity)),
            Gap(space.s12),
            Expanded(
              child: _MoneyField(
                label: context.locale.unitPrice,
                controller: _unitPrice,
                validator: context.validator.apply([
                  RequiredValidation(),
                  const MoneyValidation(isZeroAllowed: false),
                ]),
              ),
            ),
          ],
        ),
        gap,
        ListenableBuilder(
          listenable: _amounts,
          builder: (context, child) => _TotalPrice(total: _total),
        ),
        gap,
        _MoneyField(
          label: type.paidNowLabel(context.locale),
          controller: _paid,
          isLast: true,
          validator: context.validator.apply([const MoneyValidation()]),
        ),
        ListenableBuilder(
          listenable: _amounts,
          builder: (context, child) => _total.isPositive
              ? _AmountShortcut(
                  label: context.locale.wholeAmount,
                  amount: _total,
                  controller: _paid,
                )
              : const SizedBox.shrink(),
        ),
        gap,
        SurfaceCard(
          child: ListenableBuilder(
            listenable: _amounts,
            builder: (context, child) {
              return _DuePreview(due: _dueBefore + _total - _paidNow);
            },
          ),
        ),
      ],
    );
  }
}

class _EggTypeField extends StatelessWidget {
  const _EggTypeField({
    required this.selected,
    required this.tone,
    required this.onChanged,
  });

  final EggType selected;
  final ColorTone tone;
  final ValueChanged<EggType> onChanged;

  @override
  Widget build(BuildContext context) {
    final space = context.dimensions.space;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BodyStrongText(context.locale.eggType),
        Gap(space.s8),
        Row(
          spacing: space.s8,
          children: [
            for (final eggType in EggType.values)
              Expanded(
                child: _EggTypeChoice(
                  eggType: eggType,
                  tone: tone,
                  isSelected: eggType == selected,
                  onTap: () => onChanged(eggType),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _EggTypeChoice extends StatelessWidget {
  const _EggTypeChoice({
    required this.eggType,
    required this.tone,
    required this.isSelected,
    required this.onTap,
  });

  final EggType eggType;
  final ColorTone tone;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final dimensions = context.dimensions;
    final radius = BorderRadius.circular(dimensions.radius.medium);
    final title = eggType.title(context.locale);

    return Semantics(
      inMutuallyExclusiveGroup: true,
      selected: isSelected,
      button: true,
      child: Material(
        color: isSelected ? tone.tint : context.color.background.surface,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(
            color: isSelected ? tone.strong : context.color.border.defaultValue,
            width: isSelected ? dimensions.border.lg : dimensions.border.xs,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: dimensions.space.s12),
            child: Column(
              children: [
                EggPicture(height: dimensions.size.touch, type: eggType),
                Gap(dimensions.space.s8),
                if (isSelected)
                  BodyStrongText(title, color: tone.strong)
                else
                  BodyText(title),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _QuantityField extends StatelessWidget {
  const _QuantityField({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return LabelledField(
      label: context.locale.quantity,
      child: TextFormField(
        controller: controller,
        keyboardType: TextInputType.number,
        textInputAction: TextInputAction.next,
        inputFormatters: [
          NumberInputFormatter.count(
            languageCode: Localizations.localeOf(context).languageCode,
          ),
        ],
        decoration: InputDecoration(hintText: context.format.digits('0')),
        validator: context.validator.apply([const EggCountValidation()]),
      ),
    );
  }
}

class _TotalPrice extends StatelessWidget {
  const _TotalPrice({required this.total});

  final Money total;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      child: Row(
        children: [
          Expanded(child: BodyText(context.locale.totalPrice)),
          HeadingLevel2Text(context.format.money(total)),
        ],
      ),
    );
  }
}
