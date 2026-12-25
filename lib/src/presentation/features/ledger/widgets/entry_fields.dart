part of '../view/entry_form_page.dart';

/// Whose account this goes into. The wrong name here is the costliest
/// mistake, so it heads both forms.
class _PartyHeading extends StatelessWidget {
  const _PartyHeading({required this.ledger, required this.due});

  final PartyLedgerEntity ledger;
  final Money due;

  @override
  Widget build(BuildContext context) {
    final type = ledger.party.type;
    final tone = type.tone(context);

    return SurfaceCard(
      color: tone.tint,
      child: Row(
        children: [
          Icon(type.icon, color: tone.strong),
          Gap(context.dimensions.space.s12),
          Expanded(child: BodyStrongText(ledger.party.name)),
          Gap(context.dimensions.space.s8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              CaptionText(type.dueLabel(context.locale, due)),
              BodyStrongText(context.format.money(due)),
            ],
          ),
        ],
      ),
    );
  }
}

class _DateField extends ConsumerWidget {
  const _DateField({required this.date, required this.onChanged});

  static final _firstDate = DateTime(2020);

  final DateTime date;
  final ValueChanged<DateTime> onChanged;

  Future<void> _pick(BuildContext context, DateTime today) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: date,
      firstDate: date.isBefore(_firstDate) ? date : _firstDate,
      lastDate: date.isAfter(today) ? date : today,
    );
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref.watch(todayProvider);
    final text = date == today
        ? context.locale.todayDate(context.format.date(date))
        : context.format.date(date);

    return LabelledField(
      label: context.locale.date,
      child: Semantics(
        button: true,
        child: InkWell(
          onTap: () => _pick(context, today),
          borderRadius: BorderRadius.circular(context.dimensions.radius.medium),
          child: InputDecorator(
            decoration: const InputDecoration(
              suffixIcon: Icon(Icons.calendar_month),
            ),
            child: BodyText(text),
          ),
        ),
      ),
    );
  }
}

class _MoneyField extends StatelessWidget {
  const _MoneyField({
    required this.label,
    required this.controller,
    required this.validator,
    this.isAutofocused = false,
    this.isLast = false,
  });

  final String label;
  final TextEditingController controller;
  final FormFieldValidator<String> validator;
  final bool isAutofocused;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return LabelledField(
      label: label,
      child: TextFormField(
        controller: controller,
        autofocus: isAutofocused,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        textInputAction: isLast ? TextInputAction.done : TextInputAction.next,
        inputFormatters: [
          NumberInputFormatter.money(
            languageCode: Localizations.localeOf(context).languageCode,
          ),
        ],
        decoration: InputDecoration(
          prefixText: context.locale.takaPrefix,
          hintText: context.format.digits('0'),
        ),
        validator: validator,
      ),
    );
  }
}

/// Fills an amount in one tap.
class _AmountShortcut extends StatelessWidget {
  const _AmountShortcut({
    required this.label,
    required this.amount,
    required this.controller,
  });

  final String label;
  final Money amount;
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: TextButton.icon(
        icon: const Icon(Icons.done_all),
        label: Text(
          context.locale.shortcutAmount(label, context.format.money(amount)),
        ),
        onPressed: () => controller.text = context.format.editable(amount),
      ),
    );
  }
}

/// What the account will say after saving.
class _DuePreview extends StatelessWidget {
  const _DuePreview({required this.due});

  final Money due;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: BodyText(
            due.isNegative
                ? context.locale.advanceWillBe
                : context.locale.dueWillBe,
          ),
        ),
        HeadingLevel2Text(
          context.format.money(due),
          color: due.isPositive
              ? context.color.status.danger
              : context.color.status.success,
        ),
      ],
    );
  }
}
