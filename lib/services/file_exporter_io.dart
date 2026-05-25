import 'dart:io';
import 'dart:typed_data';

class FileExporter {
  static Future<String> saveText({
    required String fileName,
    required String content,
    required String mimeType,
  }) async {
    final file = File('${Directory.systemTemp.path}/$fileName');
    await file.writeAsString(content);
    return file.path;
  }

  static Future<String> saveBytes({
    required String fileName,
    required Uint8List bytes,
    required String mimeType,
  }) async {
    final file = File('${Directory.systemTemp.path}/$fileName');
    await file.writeAsBytes(bytes);
    return file.path;
  }
}
