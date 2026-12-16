import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

import 'web_file_handles.dart';

WebDirectoryHandle? _cachedDirectory;

Future<void> downloadPdfOnWeb(
  Uint8List pdfBytes,
  String fileName,
  bool useSystemPicker,
) async {
  try {
    if (useSystemPicker) {
      final directory = await _showDirectoryPicker();
      if (directory != null) {
        _cachedDirectory = directory;
        await _saveToDirectory(directory, pdfBytes, fileName);
        return;
      }
      _simpleDownload(pdfBytes, fileName);
      return;
    }
    final cached = _cachedDirectory;
    if (cached != null) {
      await _saveToDirectory(cached, pdfBytes, fileName);
      return;
    }
    final directory = await _showDirectoryPicker();
    if (directory != null) {
      _cachedDirectory = directory;
      await _saveToDirectory(directory, pdfBytes, fileName);
      return;
    }
    _simpleDownload(pdfBytes, fileName);
  } catch (_) {
    _simpleDownload(pdfBytes, fileName);
  }
}

Future<WebDirectoryHandle?> _showDirectoryPicker() async {
  try {
    final promise =
        web.window.callMethod<JSAny?>('showDirectoryPicker'.toJS)
            as JSPromise<JSAny?>?;
    final handle = await promise?.toDart;
    return handle == null ? null : WebDirectoryHandle(handle as JSObject);
  } catch (_) {
    return null;
  }
}

Future<void> _saveToDirectory(
  WebDirectoryHandle directory,
  Uint8List pdfBytes,
  String fileName,
) async {
  final file = await directory.getFileHandle(fileName, create: true);
  final writable = await file?.createWritable();
  if (writable == null) return;
  await writable.write(pdfBytes);
  await writable.close();
}

void _simpleDownload(Uint8List pdfBytes, String fileName) {
  final blob = web.Blob(
    [pdfBytes.toJS].toJS,
    web.BlobPropertyBag(type: 'application/pdf'),
  );
  final url = web.URL.createObjectURL(blob);
  final anchor = web.HTMLAnchorElement()
    ..href = url
    ..download = fileName;
  anchor.click();
  web.URL.revokeObjectURL(url);
}
