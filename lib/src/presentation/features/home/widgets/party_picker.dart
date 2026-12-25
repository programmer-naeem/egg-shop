part of '../view/home_page.dart';

/// Asks which dukan or farm. Pops with the party's id.
class _PartyPicker extends ConsumerWidget {
  const _PartyPicker({required this.type});

  final PartyType type;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final space = context.dimensions.space;
    final maxHeight = MediaQuery.sizeOf(context).height * 0.7;

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: space.s16),
              child: HeadingLevel2Text(type.chooseLabel(context.locale)),
            ),
            Gap(space.s8),
            switch (ref.watch(homeAccountsProvider(type))) {
              AsyncData(value: []) => _NoParties(type: type),
              AsyncData(:final value) => Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: value.length,
                  itemBuilder: (context, index) {
                    return _PartyChoice(account: value[index]);
                  },
                ),
              ),
              AsyncError(:final error) => FailureView(error: error),
              AsyncLoading() => const LinearProgressIndicator(),
            },
          ],
        ),
      ),
    );
  }
}

class _PartyChoice extends StatelessWidget {
  const _PartyChoice({required this.account});

  final PartyAccountEntity account;

  @override
  Widget build(BuildContext context) {
    final party = account.party;

    final space = context.dimensions.space;

    return InkWell(
      onTap: () => Navigator.of(context).pop(party.id),
      child: Padding(
        padding: EdgeInsets.all(space.s16),
        child: Row(
          children: [
            Icon(party.type.icon, color: party.type.tone(context).strong),
            Gap(space.s16),
            Expanded(child: BodyStrongText(party.name)),
            Gap(space.s8),
            RowEnd(
              child: BodySmallText.muted(context.format.money(account.due)),
            ),
          ],
        ),
      ),
    );
  }
}

class _NoParties extends StatelessWidget {
  const _NoParties({required this.type});

  final PartyType type;

  @override
  Widget build(BuildContext context) {
    return EmptyView(
      message: type.emptyText(context.locale),
      action: ToneButton(
        label: type.addLabel(context.locale),
        icon: Icons.add,
        tone: type.tone(context),
        onPressed: () {
          Navigator.of(context).pop();
          context.openPartyCreate(type);
        },
      ),
    );
  }
}
