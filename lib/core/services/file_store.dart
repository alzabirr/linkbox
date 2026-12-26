import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';

/// A backup file in Download/Linkly.
class BackupFileInfo {
  const BackupFileInfo({
    required this.uri,
    required this.name,
    required this.size,
    required this.modified,
  });

  final String uri;
  final String name;

  /// Bytes.
  final int size;
  final DateTime modified;
}

/// Thrown when a file can't be written or read.
class FileStoreException implements Exception {
  const FileStoreException();
}

/// Download/Linkly files (MediaStore: no storage permission on Android 10+)
/// and the system file picker.
class FileStore {
  FileStore();

  static const _channel = MethodChannel('linkbox/files');

  /// Returns the actual name, including any suffix added for a duplicate.
  Future<String> saveToDownloads(String fileName, String content) async {
    try {
      final args = {'name': fileName, 'content': content};
      // Android 7–9 may first need a runtime storage permission.
      final name =
          await _channel.invokeMethod<String>('saveText', args) ??
          await _channel.invokeMethod<String>('saveText', args);
      if (name == null) throw const FileStoreException();
      return name;
    } on PlatformException {
      throw const FileStoreException();
    } on MissingPluginException {
      throw const FileStoreException();
    }
  }

  /// Backups this install wrote, newest first.
  Future<List<BackupFileInfo>> listBackups() async {
    try {
      final rows = await _channel.invokeListMethod<Map>('listBackups') ?? [];
      return [
        for (final r in rows)
          BackupFileInfo(
            uri: r['uri'] as String,
            name: r['name'] as String,
            size: (r['size'] as num).toInt(),
            modified: DateTime.fromMillisecondsSinceEpoch(
              (r['modified'] as num).toInt(),
            ),
          ),
      ];
    } on PlatformException {
      return const [];
    } on MissingPluginException {
      return const [];
    }
  }

  Future<String> readUri(String uri) async {
    try {
      final text = await _channel.invokeMethod<String>('readText', {
        'uri': uri,
      });
      if (text == null) throw const FileStoreException();
      return text;
    } on PlatformException {
      throw const FileStoreException();
    }
  }

  /// Lets the user pick any file; returns its text, or null if cancelled.
  Future<String?> pickText() async {
    final files = await FilePicker.pickFiles();
    if (files.isEmpty) return null;
    try {
      return await files.single.xFile.readAsString();
    } catch (_) {
      throw const FileStoreException();
    }
  }
}
