import 'dart:typed_data';

import 'package:zuraffa_ui/src/utils/clipboard/clipboard_service_stub.dart'
    if (dart.library.js_interop) 'package:zuraffa_ui/src/utils/clipboard/clipboard_service_web.dart'
    as impl;

/// A single item read from the system clipboard.
typedef ShadClipboardItem = ({String mimeType, Uint8List bytes});

/// Callback for receiving pasted file items.
typedef PasteFilesCallback = void Function(List<ShadClipboardItem> files);

/// Callback for receiving errors during paste file extraction.
typedef PasteFilesErrorCallback = void Function(Object error);

/// Default maximum size in bytes of a single pasted file accepted by the web
/// implementation. Files larger than this are not read and are reported to the
/// error listeners instead.
const int defaultMaxPasteFileSizeBytes = 10 * 1024 * 1024; // 10 MiB

/// Reported to the paste-files error listeners when a pasted file exceeds the
/// configured maximum size and is therefore not read.
class PasteFileTooLargeException implements Exception {
  const PasteFileTooLargeException(this.fileName, this.size, this.maxSize);

  /// Name of the oversized file.
  final String fileName;

  /// Size of the oversized file in bytes.
  final int size;

  /// The configured maximum, in bytes.
  final int maxSize;

  @override
  String toString() =>
      'PasteFileTooLargeException: "$fileName" is $size bytes, exceeding the '
      'maximum of $maxSize bytes';
}

/// Configures the maximum size in bytes of a single pasted file accepted by the
/// web implementation. Files larger than [bytes] are not read and a
/// [PasteFileTooLargeException] is reported to the error listeners instead.
/// Defaults to [defaultMaxPasteFileSizeBytes].
void setMaxPasteFileSize(int bytes) => impl.setMaxPasteFileSize(bytes);

/// Registers a listener for paste events containing file data.
///
/// On web, listens to the browser `paste` event and extracts file items
/// from the clipboard data. On other platforms, this is a no-op.
///
/// The [callback] is invoked only when the paste contains file items.
void addPasteFilesListener(PasteFilesCallback callback) =>
    impl.addPasteFilesListener(callback);

/// Removes a previously registered paste files listener.
void removePasteFilesListener(PasteFilesCallback callback) =>
    impl.removePasteFilesListener(callback);

/// Registers a listener for errors that occur during paste file extraction.
void addPasteFilesErrorListener(PasteFilesErrorCallback callback) =>
    impl.addPasteFilesErrorListener(callback);

/// Removes a previously registered paste files error listener.
void removePasteFilesErrorListener(PasteFilesErrorCallback callback) =>
    impl.removePasteFilesErrorListener(callback);
