import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;
import 'package:zuraffa_ui/src/utils/clipboard/clipboard_service.dart';

final _listeners = <PasteFilesCallback>{};
final _errorListeners = <PasteFilesErrorCallback>{};
int maxPasteFileSizeBytes = defaultMaxPasteFileSizeBytes;
JSFunction? _pasteListener;

void _ensureInitialized() {
  final existing = _pasteListener;
  if (existing != null) return;
  final listener = _onPaste.toJS;
  _pasteListener = listener;
  web.document.addEventListener('paste', listener);
}

void _onPaste(web.Event event) {
  if (_listeners.isEmpty && _errorListeners.isEmpty) return;
  final clipboardEvent = event as web.ClipboardEvent;
  final data = clipboardEvent.clipboardData;
  if (data == null) return;

  unawaited(
    _extractFiles(data).then(
      (files) {
        if (files.isNotEmpty) {
          for (final listener in [..._listeners]) {
            listener(files);
          }
        }
      },
      onError: (Object error) {
        for (final listener in [..._errorListeners]) {
          listener(error);
        }
      },
    ),
  );
}

Future<List<ShadClipboardItem>> _extractFiles(web.DataTransfer data) async {
  final results = <ShadClipboardItem>[];
  final items = data.items;
  for (var i = 0; i < items.length; i++) {
    final item = items[i];
    if (item.kind == 'file') {
      final file = item.getAsFile();
      if (file != null) {
        if (file.size > maxPasteFileSizeBytes) {
          throw PasteFileTooLargeException(
            file.name,
            file.size,
            maxPasteFileSizeBytes,
          );
        }
        final buffer = await file.arrayBuffer().toDart;
        results.add((
          mimeType: file.type,
          bytes: buffer.toDart.asUint8List(),
        ));
      }
    }
  }
  return results;
}

void addPasteFilesListener(PasteFilesCallback callback) {
  _ensureInitialized();
  _listeners.add(callback);
}

void removePasteFilesListener(PasteFilesCallback callback) {
  _listeners.remove(callback);
  _maybeDetachListener();
}

void addPasteFilesErrorListener(PasteFilesErrorCallback callback) {
  _ensureInitialized();
  _errorListeners.add(callback);
}

void removePasteFilesErrorListener(PasteFilesErrorCallback callback) {
  _errorListeners.remove(callback);
  _maybeDetachListener();
}

void _maybeDetachListener() {
  if (_listeners.isEmpty && _errorListeners.isEmpty) {
    _detachPasteListener();
  }
}

void _detachPasteListener() {
  final listener = _pasteListener;
  if (listener == null) return;
  web.document.removeEventListener('paste', listener);
  _pasteListener = null;
}

void setMaxPasteFileSize(int bytes) {
  if (bytes < 0) {
    throw ArgumentError.value(bytes, 'bytes', 'must be >= 0');
  }
  maxPasteFileSizeBytes = bytes;
}
