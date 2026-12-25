import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';

import '../../../../core/extensions/localization.dart';
import '../../../../core/extensions/validation.dart';
import '../../../../core/utiliity/validation/validation.dart';
import '../../../../domain/entities/money.dart';
import '../../../../domain/entities/party_entity.dart';
import '../../../core/failure/failure_snack_bar.dart';
import '../../../core/formatting/number_input_formatter.dart';
import '../../../core/formatting/value_formatter.dart';
import '../../../core/party_type/party_type_ui.dart';
import '../../../core/router/party_navigation.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/failure_view.dart';
import '../../../core/widgets/form_scaffold.dart';
import '../../../core/widgets/labelled_field.dart';
import '../../../core/widgets/tone_button.dart';
import '../riverpod/party_form_provider.dart';

/// Adds a dukan or a farm, or changes one.
class PartyFormPage extends ConsumerWidget {
  const PartyFormPage.create({required PartyType this.type, super.key})
    : partyId = null;

  const PartyFormPage.edit({required String this.partyId, super.key})
    : type = null;

  final PartyType? type;
  final String? partyId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (type case final type?) return _PartyForm(type: type);

    final provider = editedPartyProvider(partyId!);

    return switch (ref.watch(provider)) {
      AsyncData(:final value) => _PartyForm(type: value.type, party: value),
      AsyncError(:final error) => Scaffold(
        appBar: AppBar(),
        body: FailureView(
          error: error,
          onRetry: () => ref.invalidate(provider),
        ),
      ),
      AsyncLoading() => const Scaffold(),
    };
  }
}

class _PartyForm extends ConsumerStatefulWidget {
  const _PartyForm({required this.type, this.party});

  final PartyType type;

  /// The party to change, or null to add one.
  final PartyEntity? party;

  @override
  ConsumerState<_PartyForm> createState() => _PartyFormState();
}

class _PartyFormState extends ConsumerState<_PartyForm> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.party?.name);
  late final _phone = TextEditingController(text: widget.party?.phone);
  late final _note = TextEditingController(text: widget.party?.note);
  final _openingDue = TextEditingController();
  bool _isFilled = false;

  @override
  void initState() {
    super.initState();
    ref.listenManual(savedPartyProvider, (previous, next) {
      switch (next) {
        case AsyncData(value: final id?) when widget.party == null:
          context.replaceWithLedger(id);
        case AsyncData(value: _?):
          Navigator.of(context).pop();
        case AsyncError(:final error):
          context.showFailure(error);
        default:
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // WHY here: writing an amount needs the language, which initState does
    // not have.
    if (_isFilled) return;
    _isFilled = true;
    final openingDue = widget.party?.openingDue ?? Money.zero;
    if (!openingDue.isZero) {
      _openingDue.text = context.format.editable(openingDue);
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _note.dispose();
    _openingDue.dispose();
    super.dispose();
  }

  void _onSave() {
    if (!_formKey.currentState!.validate()) return;
    ref
        .read(savedPartyProvider.notifier)
        .save(
          id: widget.party?.id,
          type: widget.type,
          name: _name.text,
          phone: _phone.text,
          note: _note.text,
          openingDue: Money.tryParse(_openingDue.text) ?? Money.zero,
        );
  }

  @override
  Widget build(BuildContext context) {
    final locale = context.locale;
    final type = widget.type;
    final gap = Gap(context.dimensions.space.s16);
    final languageCode = Localizations.localeOf(context).languageCode;

    return FormScaffold(
      formKey: _formKey,
      title: widget.party == null
          ? type.addLabel(locale)
          : type.editLabel(locale),
      action: ToneButton(
        label: locale.save,
        icon: Icons.check,
        tone: type.tone(context),
        isLoading: ref.watch(savedPartyProvider).isLoading,
        onPressed: _onSave,
      ),
      children: [
        LabelledField(
          label: type.nameLabel(locale),
          child: TextFormField(
            controller: _name,
            autofocus: widget.party == null,
            textInputAction: TextInputAction.next,
            textCapitalization: TextCapitalization.words,
            validator: context.validator.apply([RequiredValidation()]),
          ),
        ),
        gap,
        LabelledField(
          label: locale.whatsAppNumber,
          child: TextFormField(
            controller: _phone,
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(hintText: locale.phoneHint),
            validator: context.validator.apply([const PhoneValidation()]),
          ),
        ),
        gap,
        LabelledField(
          label: type.openingDueLabel(locale),
          child: TextFormField(
            controller: _openingDue,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            textInputAction: TextInputAction.next,
            inputFormatters: [
              NumberInputFormatter.money(languageCode: languageCode),
            ],
            decoration: InputDecoration(
              prefixText: locale.takaPrefix,
              hintText: context.format.digits('0'),
            ),
            validator: context.validator.apply([const MoneyValidation()]),
          ),
        ),
        gap,
        LabelledField(
          label: locale.noteOrLocation,
          child: TextFormField(
            controller: _note,
            minLines: 2,
            maxLines: 4,
            textCapitalization: TextCapitalization.sentences,
          ),
        ),
      ],
    );
  }
}
