import 'dart:async';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

import 'picked_image_bytes.dart';

/// The clipboard api of the browser.
bool get clipboardImageSupported => true;

Future<Uint8List> _bytes(web.Blob blob) async =>
    (await blob.arrayBuffer().toDart).toDart.asUint8List();

/// The first image of the clipboard (`navigator.clipboard.read()`), null
/// when none, refused or unsupported.
Future<PickedImageBytes?> readClipboardImage() async {
  try {
    var items = (await web.window.navigator.clipboard.read().toDart).toDart;
    for (var item in items) {
      for (var type in item.types.toDart.map((type) => type.toDart)) {
        var mimeType = pickedImageMimeType(mimeType: type);
        if (mimeType != null) {
          var blob = await item.getType(type).toDart;
          var extension = mimeType == 'image/jpeg'
              ? 'jpg'
              : mimeType.substring('image/'.length);
          return PickedImageBytes(
            bytes: await _bytes(blob),
            name: 'image.$extension',
            mimeType: mimeType,
          );
        }
      }
    }
  } catch (_) {
    // Refused (no permission, no focus) or not supported.
  }
  return null;
}

/// Whether [target] takes a text pasted.
bool _isTextField(web.EventTarget? target) =>
    target != null &&
    (target.isA<web.HTMLInputElement>() ||
        target.isA<web.HTMLTextAreaElement>() ||
        (target.isA<web.HTMLElement>() &&
            (target as web.HTMLElement).isContentEditable));

/// Listens to the `paste` events of the page while [isEnabled]: [onImage]
/// with its first image file, the event then cancelled. A text pasted in a
/// text field with its picture (the cells of a spreadsheet) is left to it.
Object? listenPastedImages(
  void Function(PickedImageBytes image) onImage, {
  required bool Function() isEnabled,
}) {
  void onPaste(web.Event event) {
    var data = (event as web.ClipboardEvent).clipboardData;
    if (data == null || !isEnabled()) {
      return;
    }
    if (_isTextField(event.target) && data.getData('text/plain').isNotEmpty) {
      return;
    }
    var files = data.files;
    for (var i = 0; i < files.length; i++) {
      var file = files.item(i);
      if (file == null) {
        continue;
      }
      var mimeType = pickedImageMimeType(name: file.name, mimeType: file.type);
      if (mimeType == null) {
        continue;
      }
      // Before any await: the default (a text field's paste) is stopped
      // now or never.
      event.preventDefault();
      unawaited(() async {
        var bytes = await _bytes(file);
        onImage(
          PickedImageBytes(
            bytes: bytes,
            name: file.name.isEmpty ? 'image.png' : file.name,
            mimeType: mimeType,
          ),
        );
      }());
      return;
    }
  }

  var listener = onPaste.toJS;
  web.document.addEventListener('paste', listener);
  return _PasteSubscription(listener);
}

class _PasteSubscription {
  final JSFunction listener;

  _PasteSubscription(this.listener);
}

/// Stops a [listenPastedImages].
void cancelPastedImages(Object? subscription) {
  if (subscription is _PasteSubscription) {
    web.document.removeEventListener('paste', subscription.listener);
  }
}
