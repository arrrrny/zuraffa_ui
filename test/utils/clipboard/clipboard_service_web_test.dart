@TestOn('browser')
library;

import 'dart:js_interop';

import 'package:flutter_test/flutter_test.dart';
import 'package:web/web.dart' as web;
import 'package:zuraffa_ui/src/utils/clipboard/clipboard_service.dart';

/// Builds a [web.File] of exactly [byteLength] ASCII bytes (1 char == 1 byte).
web.File _file(
  String name,
  int byteLength, {
  String mime = 'application/octet-stream',
}) {
  final content = List.filled(byteLength, 'x').join();
  return web.File(
    <web.BlobPart>[content.toJS].toJS,
    name,
    web.FilePropertyBag(type: mime),
  );
}

void main() {
  final delivered = <ShadClipboardItem>[];
  Object? capturedError;

  void onFiles(List<ShadClipboardItem> files) => delivered.addAll(files);
  void onError(Object error) => capturedError = error;

  setUp(() {
    delivered.clear();
    capturedError = null;
    setMaxPasteFileSize(defaultMaxPasteFileSizeBytes);
  });

  tearDown(() {
    // Remove everything so the DOM listener detaches and the module starts
    // each test from a clean slate.
    removePasteFilesListener(onFiles);
    removePasteFilesErrorListener(onError);
    setMaxPasteFileSize(defaultMaxPasteFileSizeBytes);
  });

  Future<void> paste(List<web.File> files) async {
    final dataTransfer = web.DataTransfer();
    void addFile(web.File file) => dataTransfer.items.add(file);
    files.forEach(addFile);
    web.document.dispatchEvent(
      web.ClipboardEvent(
        'paste',
        web.ClipboardEventInit(clipboardData: dataTransfer),
      ),
    );
    // Let the async arrayBuffer extraction + listener dispatch settle.
    await Future<void>.delayed(const Duration(milliseconds: 200));
  }

  test(
    'an oversized file is rejected, reported to the error listener, '
    'and not delivered',
    () async {
      const cap = 64;
      setMaxPasteFileSize(cap);
      addPasteFilesListener(onFiles);
      addPasteFilesErrorListener(onError);

      await paste([_file('big.bin', cap + 1), _file('small.txt', 3)]);

      expect(capturedError, isA<PasteFileTooLargeException>());
      final error = capturedError! as PasteFileTooLargeException;
      expect(error.fileName, 'big.bin');
      expect(error.size, cap + 1);
      expect(error.maxSize, cap);
      // Fail closed: an oversized paste is not delivered at all.
      expect(delivered, isEmpty);
    },
  );

  test('a file exactly at the cap is allowed and delivered', () async {
    const cap = 64;
    setMaxPasteFileSize(cap);
    addPasteFilesListener(onFiles);
    addPasteFilesErrorListener(onError);

    await paste([_file('exact.bin', cap)]);

    expect(capturedError, isNull);
    expect(delivered, hasLength(1));
    expect(delivered.single.bytes, hasLength(cap));
  });

  test('a file one byte over the cap is rejected', () async {
    const cap = 64;
    setMaxPasteFileSize(cap);
    addPasteFilesListener(onFiles);
    addPasteFilesErrorListener(onError);

    await paste([_file('over.bin', cap + 1)]);

    expect(capturedError, isA<PasteFileTooLargeException>());
    expect(delivered, isEmpty);
  });

  test(
    'a paste whose files are all under the cap is delivered with no error',
    () async {
      addPasteFilesListener(onFiles);
      addPasteFilesErrorListener(onError);

      await paste([_file('a.txt', 5), _file('b.txt', 6)]);

      expect(capturedError, isNull);
      expect(delivered, hasLength(2));
    },
  );

  test(
    'an error listener with no files listener still receives the error',
    () async {
      const cap = 64;
      setMaxPasteFileSize(cap);
      // Only an error listener — no files listener.
      addPasteFilesErrorListener(onError);

      await paste([_file('big.bin', cap + 1)]);

      expect(capturedError, isA<PasteFileTooLargeException>());
    },
  );

  test(
    'removing every listener and re-attaching still delivers '
    'to the new listener',
    () async {
      final first = <ShadClipboardItem>[];
      final second = <ShadClipboardItem>[];
      void onFirst(List<ShadClipboardItem> files) => first.addAll(files);
      void onSecond(List<ShadClipboardItem> files) => second.addAll(files);

      addPasteFilesListener(onFirst);
      removePasteFilesListener(onFirst); // detaches (both sets empty)
      addPasteFilesListener(onSecond);

      await paste([_file('a.txt', 3)]);

      expect(second, hasLength(1));
      expect(first, isEmpty);
    },
  );
}
