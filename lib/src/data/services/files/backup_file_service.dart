import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:share_plus/share_plus.dart';

/// Moves a file between the app and the rest of the phone.
abstract interface class BackupFileService {
  /// False when the user cancels.
  Future<bool> save({required String name, required Uint8List bytes});

  /// False when the user cancels.
  Future<bool> share({required String name, required Uint8List bytes});

  /// The content of a file the user picks, or null when they cancel.
  Future<Uint8List?> pick();
}

class DeviceBackupFileService implements BackupFileService {
  const DeviceBackupFileService();

  static const _mimeType = 'application/json';

  @override
  Future<bool> save({required String name, required Uint8List bytes}) async {
    final uri = await FilePicker.saveFile(
      fileName: name,
      bytes: bytes,
      mimeType: _mimeType,
    );

    // WHY: a browser downloads the file and never says where it went.
    return kIsWeb || uri != null;
  }

  @override
  Future<bool> share({required String name, required Uint8List bytes}) async {
    final result = await SharePlus.instance.share(
      ShareParams(
        files: [XFile.fromData(bytes, mimeType: _mimeType, name: name)],
        fileNameOverrides: [name],
      ),
    );

    return result.status != ShareResultStatus.dismissed;
  }

  /// WHY: any file type can be picked. Some Android file apps do not know
  /// `.json` and would grey the backup out; the content is checked instead.
  @override
  Future<Uint8List?> pick() async {
    final file = await FilePicker.pickFile();

    return file?.xFile.readAsBytes();
  }
}
