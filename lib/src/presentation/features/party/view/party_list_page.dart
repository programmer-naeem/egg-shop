import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';

import '../../../../core/extensions/localization.dart';
import '../../../../domain/entities/party_account_entity.dart';
import '../../../../domain/entities/party_entity.dart';
import '../../../core/formatting/value_formatter.dart';
import '../../../core/party_type/party_type_ui.dart';
import '../../../core/router/party_navigation.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/amount_line.dart';
import '../../../core/widgets/content_width.dart';
import '../../../core/widgets/empty_view.dart';
import '../../../core/widgets/failure_view.dart';
import '../../../core/widgets/surface_card.dart';
import '../../../core/widgets/text/typography.dart';
import '../../../core/widgets/tone_button.dart';
import '../riverpod/party_accounts_provider.dart';

part '../widgets/party_account_card.dart';

/// The dukan list or the farm list: name, due, and a button for the money.
class PartyListPage extends ConsumerStatefulWidget {
  const PartyListPage({required this.type, super.key});

  final PartyType type;

  @override
  ConsumerState<PartyListPage> createState() => _PartyListPageState();
}

class _PartyListPageState extends ConsumerState<PartyListPage> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final type = widget.type;
    final accounts = ref.watch(partyAccountsProvider(type));

    return Scaffold(
      appBar: AppBar(
        titleSpacing: context.dimensions.space.s16,
        title: HeadingLevel2Text(type.title(context.locale)),
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: type,
        backgroundColor: type.tone(context).strong,
        icon: const Icon(Icons.add),
        label: Text(type.addLabel(context.locale)),
        onPressed: () => context.openPartyCreate(type),
      ),
      body: ContentWidth(
        child: switch (accounts) {
          AsyncData(value: []) => Center(
            child: EmptyView(message: type.emptyText(context.locale)),
          ),
          AsyncData(:final value) => _PartyAccounts(
            type: type,
            accounts: value,
            query: _query,
            onQueryChanged: (query) => setState(() => _query = query),
          ),
          AsyncError(:final error) => FailureView(
            error: error,
            onRetry: () => ref.invalidate(partyAccountsProvider(type)),
          ),
          AsyncLoading() => const Center(child: CircularProgressIndicator()),
        },
      ),
    );
  }
}

class _PartyAccounts extends StatelessWidget {
  const _PartyAccounts({
    required this.type,
    required this.accounts,
    required this.query,
    required this.onQueryChanged,
  });

  final PartyType type;
  final List<PartyAccountEntity> accounts;
  final String query;
  final ValueChanged<String> onQueryChanged;

  @override
  Widget build(BuildContext context) {
    final space = context.dimensions.space;
    final matches = accounts
        .where((account) => account.party.matches(query))
        .toList();

    return Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: space.s16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AmountLine(
                label: BodyText(type.totalDueLabel(context.locale)),
                amount: HeadingLevel2Text(
                  context.format.money(accounts.totalDue),
                  color: type.tone(context).strong,
                ),
              ),
              Gap(space.s12),
              TextField(
                onChanged: onQueryChanged,
                decoration: InputDecoration(
                  hintText: type.searchLabel(context.locale),
                  prefixIcon: const Icon(Icons.search),
                ),
              ),
              Gap(space.s12),
            ],
          ),
        ),
        Expanded(
          child: matches.isEmpty
              ? EmptyView(message: context.locale.searchEmpty)
              : ListView.separated(
                  padding: EdgeInsets.fromLTRB(
                    space.s16,
                    context.dimensions.layout.none,
                    space.s16,
                    context.dimensions.layout.floatingButtonClearance,
                  ),
                  itemCount: matches.length,
                  separatorBuilder: (context, index) => Gap(space.s8),
                  itemBuilder: (context, index) {
                    return _PartyAccountCard(account: matches[index]);
                  },
                ),
        ),
      ],
    );
  }
}
