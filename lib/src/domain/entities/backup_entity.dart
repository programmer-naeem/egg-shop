/// How safe the books are: when they were last copied off this phone, and
/// whether anything has changed since.
final class BackupStatusEntity {
  const BackupStatusEntity({
    required this.isDriveSupported,
    required this.isDriveConnected,
    required this.lastSyncedAt,
    required this.lastExportedAt,
    required this.hasUnsyncedChanges,
    required this.hasRecords,
  });

  static const Duration _autoSyncGap = Duration(hours: 1);
  static const Duration _reminderAge = Duration(days: 3);

  /// Google Drive sign-in works on this kind of device.
  final bool isDriveSupported;

  /// The user has synced to Drive at least once and not turned it off.
  final bool isDriveConnected;
  final DateTime? lastSyncedAt;

  /// When a backup file was last saved or shared by hand.
  final DateTime? lastExportedAt;
  final bool hasUnsyncedChanges;
  final bool hasRecords;

  DateTime? get lastBackupAt {
    final synced = lastSyncedAt;
    final exported = lastExportedAt;
    if (synced == null || exported == null) return synced ?? exported;

    return synced.isAfter(exported) ? synced : exported;
  }

  /// The scheduler syncs when there is something new to send, and at most
  /// once an hour.
  bool isAutoSyncDue(DateTime now) {
    if (!isDriveSupported || !isDriveConnected || !hasUnsyncedChanges) {
      return false;
    }
    final last = lastSyncedAt;

    return last == null || now.difference(last) >= _autoSyncGap;
  }

  /// Whether the home page should ask the user to back up.
  bool needsReminder(DateTime now) {
    if (!hasRecords || !hasUnsyncedChanges) return false;
    final last = lastBackupAt;

    return last == null || now.difference(last) >= _reminderAge;
  }
}

/// What a backup file held when it was brought in.
typedef ImportedBackup = ({int parties, int entries});
