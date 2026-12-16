import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:typed_data';

/// غلاف Dart حول مقبض مجلد من File System Access API.
class WebDirectoryHandle {
  const WebDirectoryHandle(this._handle);

  final JSObject _handle;

  /// يفتح ملفًا داخل المجلد، وينشئه عند `create`.
  Future<WebFileHandle?> getFileHandle(
    String name, {
    bool create = false,
  }) async {
    try {
      final options = {'create': create}.jsify() as JSObject;
      final promise =
          _handle.callMethod<JSAny?>(
            'getFileHandle'.toJS,
            name.toJS,
            options,
          )
          as JSPromise<JSAny?>?;
      final file = await promise?.toDart;
      return file == null ? null : WebFileHandle(file as JSObject);
    } catch (_) {
      return null;
    }
  }
}

/// غلاف Dart حول مقبض ملف من File System Access API.
class WebFileHandle {
  const WebFileHandle(this._handle);

  final JSObject _handle;

  /// يفتح كاتبًا لكتابة محتوى الملف.
  Future<WebFileWritable?> createWritable() async {
    try {
      final promise =
          _handle.callMethod<JSAny?>('createWritable'.toJS)
              as JSPromise<JSAny?>?;
      final writable = await promise?.toDart;
      return writable == null ? null : WebFileWritable(writable as JSObject);
    } catch (_) {
      return null;
    }
  }
}

/// غلاف Dart حول كاتب ملف قابل للكتابة والإغلاق.
class WebFileWritable {
  const WebFileWritable(this._writable);

  final JSObject _writable;

  /// يكتب بايتات الملف.
  Future<void> write(Uint8List bytes) async {
    final promise =
        _writable.callMethod<JSAny?>('write'.toJS, bytes.toJS)
            as JSPromise<JSAny?>?;
    await promise?.toDart;
  }

  /// يغلق الكاتب ويحفظ المحتوى.
  Future<void> close() async {
    final promise =
        _writable.callMethod<JSAny?>('close'.toJS) as JSPromise<JSAny?>?;
    await promise?.toDart;
  }
}
