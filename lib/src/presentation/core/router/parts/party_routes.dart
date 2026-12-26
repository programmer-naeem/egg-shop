part of '../router.dart';

List<GoRoute> _partyRoutes() {
  return [
    GoRoute(
      path: Routes.partyCreate.path,
      name: Routes.partyCreate.name,
      redirect: (context, state) {
        final type = state.pathParameters[Routes.typeParameter];

        return PartyType.values.asNameMap().containsKey(type)
            ? null
            : Routes.home.path;
      },
      pageBuilder: (context, state) => MaterialPage(
        child: PartyFormPage.create(
          type: PartyType.values.byName(
            state.pathParameters[Routes.typeParameter]!,
          ),
        ),
      ),
    ),
    GoRoute(
      path: Routes.ledger.path,
      name: Routes.ledger.name,
      pageBuilder: (context, state) {
        return MaterialPage(child: LedgerPage(partyId: _partyId(state)));
      },
      routes: [
        GoRoute(
          path: Routes.partyEdit.path,
          name: Routes.partyEdit.name,
          pageBuilder: (context, state) =>
              MaterialPage(child: PartyFormPage.edit(partyId: _partyId(state))),
        ),
        GoRoute(
          path: Routes.trade.path,
          name: Routes.trade.name,
          pageBuilder: (context, state) => MaterialPage(
            child: EntryFormPage.trade(partyId: _partyId(state)),
          ),
        ),
        GoRoute(
          path: Routes.payment.path,
          name: Routes.payment.name,
          pageBuilder: (context, state) => MaterialPage(
            child: EntryFormPage.payment(partyId: _partyId(state)),
          ),
        ),
        GoRoute(
          path: Routes.statement.path,
          name: Routes.statement.name,
          pageBuilder: (context, state) => MaterialPage(
            child: StatementPage(
              partyId: _partyId(state),
              entryId: _entryId(state),
              isJustSaved: state.uri.queryParameters.containsKey(
                Routes.savedQuery,
              ),
            ),
          ),
          routes: [
            GoRoute(
              path: Routes.entryEdit.path,
              name: Routes.entryEdit.name,
              pageBuilder: (context, state) => MaterialPage(
                child: EntryFormPage.edit(
                  partyId: _partyId(state),
                  entryId: _entryId(state),
                ),
              ),
            ),
          ],
        ),
      ],
    ),
  ];
}

String _partyId(GoRouterState state) {
  return state.pathParameters[Routes.partyIdParameter]!;
}

String _entryId(GoRouterState state) {
  return state.pathParameters[Routes.entryIdParameter]!;
}
