import 'dart:typed_data';

/// An image brought in by a drop, a paste or a read of the clipboard
/// ([ImageDropTarget], [ImagePasteListener], [readClipboardImage]): its
/// file bytes, to give to the crop page (`PickCropImageSourceMemory`).
class PickedImageBytes {
  /// The image file (png, jpeg, webp, gif...).
  final Uint8List bytes;

  /// Its file name (`image.png` when it had none).
  final String name;

  /// Its mime type (`image/png`).
  final String mimeType;

  /// An image file.
  const PickedImageBytes({
    required this.bytes,
    required this.name,
    required this.mimeType,
  });
}

const _imageExtensions = {
  'jpg': 'image/jpeg',
  'jpeg': 'image/jpeg',
  'png': 'image/png',
  'webp': 'image/webp',
  'gif': 'image/gif',
  'bmp': 'image/bmp',
  'avif': 'image/avif',
};

/// The image mime type of a file named [name] of type [mimeType] (either
/// may be missing or empty), null when it is not an image the crop page
/// reads.
String? pickedImageMimeType({String? name, String? mimeType}) {
  var type = mimeType?.trim().toLowerCase() ?? '';
  if (type.startsWith('image/') && _imageExtensions.containsValue(type)) {
    return type;
  }
  var dot = name?.lastIndexOf('.') ?? -1;
  if (dot >= 0) {
    return _imageExtensions[name!.substring(dot + 1).toLowerCase()];
  }
  return null;
}
