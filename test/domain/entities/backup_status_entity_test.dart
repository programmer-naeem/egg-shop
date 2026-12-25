import 'package:egg_shop/src/domain/entities/backup_entity.dart';
import 'package:flutter_test/flutter_test.dart';

final _now = DateTime(2026, 12, 25, 12);

BackupStatusEntity _status({
  bool isDriveSupported = true,
  bool isDriveConnected = true,
  Duration? sinceSync,
  Duration? sinceExport,
  bool hasUnsyncedChanges = true,
  bool hasRecords = true,
}) {
  return BackupStatusEntity(
    isDriveSupported: isDriveSupported,
    isDriveConnected: isDriveConnected,
    lastSyncedAt: sinceSync == null ? null : _now.subtract(sinceSync),
    lastExportedAt: sinceExport == null ? null : _now.subtract(sinceExport),
    hasUnsyncedChanges: hasUnsyncedChanges,
    hasRecords: hasRecords,
  );
}

void main() {
  group('isAutoSyncDue', () {
    test('an hour after the last sync, when something changed', () {
      const hour = Duration(hours: 1);
      const minutes = Duration(minutes: 59);

      expect(_status(sinceSync: hour).isAutoSyncDue(_now), isTrue);
      expect(_status(sinceSync: minutes).isAutoSyncDue(_now), isFalse);
      expect(
        _status(sinceSync: hour, hasUnsyncedChanges: false).isAutoSyncDue(_now),
        isFalse,
      );
    });

    test('never before the user turned Drive on, or where it cannot work', () {
      expect(_status(isDriveConnected: false).isAutoSyncDue(_now), isFalse);
      expect(_status(isDriveSupported: false).isAutoSyncDue(_now), isFalse);
    });
  });

  group('needsReminder', () {
    const old = Duration(days: 3);
    const recent = Duration(days: 2);

    test('when there are records and no recent copy of them', () {
      expect(_status().needsReminder(_now), isTrue);
      expect(_status(sinceSync: old).needsReminder(_now), isTrue);
      expect(_status(hasRecords: false).needsReminder(_now), isFalse);
      expect(
        _status(sinceSync: old, hasUnsyncedChanges: false).needsReminder(_now),
        isFalse,
      );
    });

    test('a file saved by hand counts as a copy', () {
      expect(
        _status(sinceSync: old, sinceExport: recent).needsReminder(_now),
        isFalse,
      );
    });
  });
}
