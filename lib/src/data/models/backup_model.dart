import 'package:dart_mappable/dart_mappable.dart';

part 'backup_model.mapper.dart';

/// The backup file. The same shape goes to Google Drive, to a shared file,
/// and can be the body of a sync request to a server later.
@MappableClass()
class BackupModel with BackupModelMappable {
  const BackupModel({
    required this.format,
    required this.version,
    required this.exportedAt,
    required this.parties,
    required this.entries,
  });

  /// Tells this file apart from any other JSON.
  static const String formatName = 'egg-shop-backup';

  /// Raise when a field changes meaning, and teach the mapper the old one.
  static const int currentVersion = 1;

  final String format;
  final int version;
  final String exportedAt;
  final List<PartyBackupModel> parties;
  final List<EntryBackupModel> entries;

  static const fromJson = BackupModelMapper.fromJson;
}

@MappableClass()
class PartyBackupModel with PartyBackupModelMappable {
  const PartyBackupModel({
    required this.id,
    required this.type,
    required this.name,
    required this.phone,
    required this.note,
    required this.openingDue,
    required this.createdAt,
    required this.updatedAt,
    required this.deletedAt,
  });

  final String id;
  final String type;
  final String name;
  final String phone;
  final String note;
  final int openingDue;
  final int createdAt;
  final int updatedAt;
  final int? deletedAt;
}

@MappableClass()
class EntryBackupModel with EntryBackupModelMappable {
  const EntryBackupModel({
    required this.id,
    required this.partyId,
    required this.date,
    required this.eggType,
    required this.quantity,
    required this.unitPrice,
    required this.paid,
    required this.createdAt,
    required this.updatedAt,
    required this.deletedAt,
  });

  final String id;
  final String partyId;
  final String date;
  final String? eggType;
  final int? quantity;
  final int? unitPrice;
  final int paid;
  final int createdAt;
  final int updatedAt;
  final int? deletedAt;
}
