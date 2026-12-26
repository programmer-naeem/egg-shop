import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../domain/entities/party_entity.dart';
import 'routes.dart';

/// The steps between the party screens, so each path parameter is filled
/// in one place.
extension PartyNavigation on BuildContext {
  void openPartyCreate(PartyType type) {
    pushNamed(
      Routes.partyCreate.name,
      pathParameters: {Routes.typeParameter: type.name},
    );
  }

  /// In place of the form that just added the party.
  void replaceWithLedger(String partyId) {
    pushReplacementNamed(Routes.ledger.name, pathParameters: _party(partyId));
  }

  void openLedger(String partyId) => _open(Routes.ledger, partyId);
  void openPartyEdit(String partyId) => _open(Routes.partyEdit, partyId);
  void openTrade(String partyId) => _open(Routes.trade, partyId);
  void openPayment(String partyId) => _open(Routes.payment, partyId);

  void openStatement({required String partyId, required String entryId}) {
    pushNamed(Routes.statement.name, pathParameters: _entry(partyId, entryId));
  }

  /// In place of the form that just saved the entry.
  void replaceWithSavedStatement({
    required String partyId,
    required String entryId,
  }) {
    pushReplacementNamed(
      Routes.statement.name,
      pathParameters: _entry(partyId, entryId),
      queryParameters: {Routes.savedQuery: 'true'},
    );
  }

  void openEntryEdit({required String partyId, required String entryId}) {
    pushNamed(Routes.entryEdit.name, pathParameters: _entry(partyId, entryId));
  }

  void _open(Routes route, String partyId) {
    pushNamed(route.name, pathParameters: _party(partyId));
  }

  Map<String, String> _party(String partyId) => {
    Routes.partyIdParameter: partyId,
  };

  Map<String, String> _entry(String partyId, String entryId) => {
    Routes.partyIdParameter: partyId,
    Routes.entryIdParameter: entryId,
  };
}
