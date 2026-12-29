import 'dart:io';

import 'package:file_selector/file_selector.dart';

import 'package:flutter/services.dart';

const androidChannel = MethodChannel('agenda/android');
Future<String?> saveDocument(String name, String text) =>
    androidChannel.invokeMethod<String>('save', {'name': name, 'text': text});

// The picker URI identifies a document across imports. Never use a cache path.
Future<({String name, String source, String data})?> openDocument() async {
  final result = await androidChannel.invokeMapMethod<String, String>('open');
  if (result == null) return null;
  return (
    name: result['name']!,
    source: result['source']!,
    data: result['data']!,
  );
}

class BackupFiles {
  const BackupFiles();
  static const type = XTypeGroup(label: 'Agenda', extensions: ['agenda']);
  Future<String?> save(String suggestedName, String data) async {
    if (Platform.isAndroid) return saveDocument(suggestedName, data);
    final path = await getSaveLocation(
      suggestedName: suggestedName,
      acceptedTypeGroups: [type],
    );
    if (path == null) return null;
    final file = File(
      path.path.toLowerCase().endsWith('.agenda')
          ? path.path
          : '${path.path}.agenda',
    );
    if (await file.exists()) throw StateError('为保留已有备份，请选择新文件名');
    await file.create(exclusive: true);
    await file.writeAsString(data, flush: true);
    if (await file.readAsString() != data) {
      throw const FileSystemException('备份写入不完整');
    }
    return file.path;
  }

  Future<({String name, String data})?> open() async {
    if (Platform.isAndroid) {
      final file = await openDocument();
      return file == null ? null : (name: file.name, data: file.data);
    }
    final file = await openFile(acceptedTypeGroups: [type]);
    if (file == null) return null;
    return (name: file.name, data: await file.readAsString());
  }
}
