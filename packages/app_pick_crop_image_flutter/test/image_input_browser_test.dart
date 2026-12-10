@TestOn('browser')
library;

import 'dart:js_interop';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tekartik_app_pick_crop_image_flutter/pick_crop_image.dart';
import 'package:web/web.dart' as web;

/// A paste event of the page carrying [file].
web.ClipboardEvent _paste(web.File? file) {
  var data = web.DataTransfer();
  if (file != null) {
    data.items.add(file);
  } else {
    data.setData('text/plain', 'hello');
  }
  return web.ClipboardEvent(
    'paste',
    web.ClipboardEventInit(
      clipboardData: data,
      cancelable: true,
      bubbles: true,
    ),
  );
}

void main() {
  testWidgets('a pasted image, not a pasted text', (tester) async {
    var images = <PickedImageBytes>[];
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: ImagePasteListener(onImage: images.add, child: const Text('x')),
      ),
    );
    expect(clipboardImageSupported, isTrue);

    var text = _paste(null);
    web.document.dispatchEvent(text);
    expect(text.defaultPrevented, isFalse);

    var bytes = Uint8List.fromList([0x89, 0x50, 0x4E, 0x47, 1, 2, 3]);
    var file = web.File(
      [bytes.toJS].toJS,
      'shot.png',
      web.FilePropertyBag(type: 'image/png'),
    );
    var image = _paste(file);
    // Dispatched in a real zone: the file is read by a promise.
    await tester.runAsync(() async {
      web.document.dispatchEvent(image);
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    expect(image.defaultPrevented, isTrue);
    expect(images.single.name, 'shot.png');
    expect(images.single.mimeType, 'image/png');
    expect(images.single.bytes, bytes);

    // Gone with its widget.
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(() async {
      web.document.dispatchEvent(_paste(file));
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    expect(images, hasLength(1));
  });
}
